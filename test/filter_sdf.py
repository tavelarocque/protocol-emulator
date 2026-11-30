#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Filter OpenSTA post-layout SDF files and patch IHP stdcell delayed_* wires
for Icarus Verilog (-gspecify) timing-annotated gate-level simulation.

Icarus Verilog supports SDF IOPATH cell delays, but:
  1. It does not support $setuphold/$recrem timing checks, so stdcell models
     that route flip-flop clocks/data through `wire delayed_CLK;` leave those
     wires undriven (X). Patching `wire delayed_X;` -> `wire delayed_X = X;`
     keeps all `specify` IOPATH cell delays active while avoiding X clocks.
  2. Its SDF parser rejects OpenSTA's (INTERCONNECT ...), (TIMINGCHECK ...),
     and (COND ... (IOPATH ...)) constructs.

Usage:
  python3 test/filter_sdf.py --patch-stdcell pdk/.../sg13cmos5l_stdcell.v
  python3 test/filter_sdf.py --sdf in.sdf --out out.sdf [--netlist gl.v]
"""

import argparse
import re
import sys


def patch_stdcell(path):
    with open(path) as f:
        text = f.read()
    patched, count = re.subn(
        r"\bwire\s+delayed_([A-Za-z0-9_]+)\s*;",
        r"wire delayed_\1 = \1;",
        text,
    )
    if count:
        with open(path, "w") as f:
            f.write(patched)
    print(f"filter_sdf: patched {count} delayed_* wires in {path}")


def tokenize_sdf(text):
    tokens = []
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if c in " \t\r\n":
            i += 1
        elif c == "/" and i + 1 < n and text[i + 1] == "/":
            nl = text.find("\n", i)
            i = n if nl == -1 else nl + 1
        elif c == "/" and i + 1 < n and text[i + 1] == "*":
            end = text.find("*/", i + 2)
            i = n if end == -1 else end + 2
        elif c in "()":
            tokens.append(c)
            i += 1
        elif c == '"':
            j = i + 1
            while j < n and text[j] != '"':
                if text[j] == "\\":
                    j += 2
                else:
                    j += 1
            tokens.append(text[i : j + 1])
            i = j + 1
        else:
            j = i
            while j < n and text[j] not in " \t\r\n()":
                if text[j] == "\\" and j + 1 < n:
                    j += 2
                else:
                    j += 1
            tokens.append(text[i:j])
            i = j
    return tokens


def parse_sexp(tokens):
    stack = [[]]
    for tok in tokens:
        if tok == "(":
            node = []
            stack[-1].append(node)
            stack.append(node)
        elif tok == ")":
            if len(stack) == 1:
                raise ValueError("unexpected ')' in SDF")
            stack.pop()
        else:
            stack[-1].append(tok)
    if len(stack) != 1 or len(stack[0]) != 1:
        raise ValueError("malformed top-level SDF structure")
    return stack[0][0]


def format_sexp(node, indent=0):
    if isinstance(node, str):
        return node
    if not node:
        return "()"
    if all(isinstance(x, str) for x in node):
        return "(" + " ".join(node) + ")"
    pad = " " * indent
    head = node[0]
    if isinstance(head, str) and head in ("IOPATH", "ABSOLUTE", "DELAY", "CELL", "DELAYFILE"):
        parts = [format_sexp(x, indent + 2) for x in node[1:]]
        if head == "IOPATH":
            return "(" + head + " " + " ".join(parts) + ")"
        inner = ("\n" + pad + "  ").join(parts)
        return f"({head}\n{pad}  {inner}\n{pad})"
    return "(" + " ".join(format_sexp(x, indent + 2) for x in node) + ")"


def netlist_instances(netlist_path):
    """Extract instantiated cell instance names from the flattened gate netlist."""
    if not netlist_path:
        return None
    insts = set()
    with open(netlist_path) as f:
        text = f.read()
    # Matches: sg13cmos5l_xxx inst_name ( or RM_IHPSG13_xxx \escaped_name (
    for m in re.finditer(
        r"^\s*(?:sg13cmos5l_\w+|RM_IHPSG13_\w+)\s+(\\[^\s]+|[A-Za-z_][A-Za-z0-9_$]*)\s*\(",
        text,
        re.MULTILINE,
    ):
        insts.add(m.group(1))
    return insts


def resolve_instance(sdf_inst, insts):
    """Map an SDF INSTANCE name to the form Icarus Verilog expects."""
    if insts is None:
        return sdf_inst
    if sdf_inst in insts:
        return sdf_inst
    # OpenSTA escapes special chars with backslashes (e.g. a\.b or a\[0\]).
    unescaped = re.sub(r"\\(.)", r"\1", sdf_inst)
    if unescaped in insts:
        return unescaped
    if ("\\" + unescaped) in insts:
        # In SDF, an escaped Verilog identifier starts with backslash-escaped chars
        # or matches the unescaped flat name when DIVIDER is '/'.
        return sdf_inst
    return None


def extract_iopaths(delay_node):
    """Collect plain (IOPATH ...) entries from a DELAY block, unwrapping COND."""
    iopaths = []
    seen = set()

    def walk(node):
        if not isinstance(node, list) or not node:
            return
        head = node[0]
        if head == "IOPATH":
            # Deduplicate by (src, dst) to avoid conflicting COND branches.
            if len(node) >= 3:
                key = (format_sexp(node[1]), format_sexp(node[2]))
                if key not in seen:
                    seen.add(key)
                    iopaths.append(node)
        elif head in ("DELAY", "ABSOLUTE", "INCREMENT"):
            for child in node[1:]:
                walk(child)
        elif head in ("COND", "CONDELSE"):
            for child in node[1:]:
                if isinstance(child, list) and child and child[0] in ("IOPATH", "COND", "CONDELSE"):
                    walk(child)

    walk(delay_node)
    return iopaths


def filter_sdf(in_path, out_path, netlist_path=None):
    with open(in_path) as f:
        text = f.read()
    tree = parse_sexp(tokenize_sdf(text))
    if not isinstance(tree, list) or not tree or tree[0] != "DELAYFILE":
        raise ValueError("input is not an SDF DELAYFILE")

    insts = netlist_instances(netlist_path)
    out_nodes = ["DELAYFILE"]
    kept_cells = 0
    dropped_cells = 0
    kept_iopaths = 0

    for child in tree[1:]:
        if not isinstance(child, list) or not child:
            continue
        if child[0] != "CELL":
            out_nodes.append(child)
            continue

        celltype = None
        instance = None
        iopaths = []
        for item in child[1:]:
            if not isinstance(item, list) or not item:
                continue
            if item[0] == "CELLTYPE":
                celltype = item
            elif item[0] == "INSTANCE":
                instance = item
            elif item[0] == "DELAY":
                iopaths.extend(extract_iopaths(item))
            # TIMINGCHECK and anything else is omitted for Icarus Verilog.

        if not instance or len(instance) < 2 or not iopaths:
            dropped_cells += 1
            continue

        resolved = resolve_instance(instance[1], insts)
        if resolved is None:
            dropped_cells += 1
            continue

        kept_cells += 1
        kept_iopaths += len(iopaths)
        new_cell = ["CELL"]
        if celltype:
            new_cell.append(celltype)
        new_cell.append(["INSTANCE", resolved])
        new_cell.append(["DELAY", ["ABSOLUTE"] + iopaths])
        out_nodes.append(new_cell)

    with open(out_path, "w") as f:
        f.write(format_sexp(out_nodes) + "\n")
    print(
        f"filter_sdf: {in_path} -> {out_path}: "
        f"kept {kept_cells} cells, {kept_iopaths} IOPATHs (dropped {dropped_cells} cells)"
    )
    if kept_cells == 0 or kept_iopaths == 0:
        raise RuntimeError("filtered SDF has zero annotated cells/IOPATHs")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--patch-stdcell", help="Patch delayed_* wires in sg13cmos5l_stdcell.v")
    ap.add_argument("--sdf", help="Input OpenSTA SDF file")
    ap.add_argument("--out", help="Output filtered SDF file")
    ap.add_argument("--netlist", help="Optional gate-level netlist to validate instance names")
    args = ap.parse_args()

    if args.patch_stdcell:
        patch_stdcell(args.patch_stdcell)
    if args.sdf:
        if not args.out:
            sys.exit("--out is required with --sdf")
        filter_sdf(args.sdf, args.out, args.netlist)


if __name__ == "__main__":
    main()
