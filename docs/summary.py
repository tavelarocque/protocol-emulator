#!/usr/bin/env python3
"""The one table of numbers, docs/metrics.md's summary, copied into the README
and docs/submission.md, and checked against what can be counted.

    python3 docs/summary.py            # copy the table
    python3 docs/summary.py --check    # fail if a copy or a count is wrong
"""
import ast
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
BEGIN, END = "<!-- summary:begin -->\n", "<!-- summary:end -->\n"
# Tests whose decoder is handed an undamaged recording only.
NO_FAULT = {"test_ds1307_clock", "test_pwm", "test_onchip_capture"}


def read(path):
    with open(os.path.join(ROOT, path), encoding="utf-8") as f:
        return f.read()


def block(text):
    return text[text.index(BEGIN) + len(BEGIN):text.index(END)]


def chip_tests():
    """Every cocotb test, and those that hand a recording to a decoder of
    sigrok's library, themselves or through a helper."""
    tree = ast.parse(read("test/test.py"))
    funcs = {n.name: n for n in tree.body if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef))}
    uses = {k: {x.id for x in ast.walk(n) if isinstance(x, ast.Name)}
            | {x.attr for x in ast.walk(n) if isinstance(x, ast.Attribute)}
            for k, n in funcs.items()}
    tests = [k for k, n in funcs.items() if n.decorator_list and k.startswith("test_")]

    def reach(name):
        seen, todo = set(), [name]
        while todo:
            k = todo.pop()
            if k not in seen:
                seen.add(k)
                todo += [u for u in uses[k] if u in funcs]
        return set().union(*(uses[k] for k in seen))

    used = {k: reach(k) for k in tests}
    judged = {k for k in tests if "sigrok" in used[k] and used[k] & {"decode", "ps2_frames"}}
    return tests, judged


def check(table):
    errors = []

    def want(number, where, pattern):
        m = re.search(pattern, table)
        got = m and m.group(1).replace(",", "")
        if got != str(number):
            errors.append("metrics.md says %s, %s has %s" % (got, where, number))

    tests, judged = chip_tests()
    want(len(tests), "test/test.py", r"on the RTL \| (\d+) \|")
    want(len(judged), "test/test.py", r"did not write \| (\d+),")
    if not NO_FAULT <= judged:
        errors.append("NO_FAULT names a test that no decoder judges")
    want(len(judged - NO_FAULT), "test/test.py", r"and in (\d+) a fault")
    m = re.search(r"all caught \| (\d+): (\d+) hardware, (\d+) spec\w+, (\d+) driver, (\d+)", table)
    total, *parts = map(int, m.groups())
    report = read("docs/design-and-verification.md")
    rows = report[report.index("### Planted bugs"):report.index("The driver bugs are planted by")]
    listed = sum(int(n) for n in re.findall(r"^\|[^|]+\| (\d+) \|", rows, re.M))
    if not total == sum(parts) == listed:
        errors.append("planted bugs: %d said, parts add to %d, the report lists %d"
                      % (total, sum(parts), listed))
    layouts = read("docs/metrics.md").split("## Every layout")[1]
    for text in ("2,772 signals", "168 of 168", "36 of 36", "+3.73 ", "+0.060 "):
        if text not in table or text not in layouts:
            errors.append("%r is not in both the summary and the layout tables" % text)
    errors += planted_by_file(rows)
    errors += census(table)
    errors += first_blind()
    return errors


def planted_by_file(rows):
    """Each model test file's planted bugs, counted from the file's own
    expected output (a line naming the bug, then "caught"), must be the number
    the report's table gives that file. Files that print their verdicts
    another way are not counted here; the table's total is checked above."""
    errors, table = [], {}
    for row in rows.splitlines():
        cells = row.split("|")
        if len(cells) != 5 or not cells[2].strip().isdigit():
            continue
        layer, n, where = cells[1].strip(), int(cells[2]), cells[3]
        files = re.findall(r"(test_\w+)\.ml", where)
        each = re.search(r"\(([\d, ]+)\)$", layer)
        if len(files) == 1:
            table[files[0]] = n
        elif each and len(each.group(1).split(",")) == len(files):
            table.update(zip(files, map(int, each.group(1).split(","))))
    for name, n in sorted(table.items()):
        lines = read("sim/%s.ml" % name).splitlines()
        found = sum(1 for l in lines if re.match(r"^\s{3,}[^\s,].*\scaught\s*$", l))
        if found and found != n:
            errors.append("planted bugs: the report gives %s.ml %d, the file prints %d" % (name, n, found))
    return errors


def first_blind():
    """How many of the catalogues' protocols were first written blind, where
    the documents say it, against the evidence column of flex/COVERAGE.md."""
    rows = read("flex/COVERAGE.md").split("| Protocol (decoder id)")[1].splitlines()
    ran = [r for r in rows if re.search(r"\| (chip-level test|round \d|pilot)", r)]
    first = sum("| chip-level test" not in r for r in ran)
    errors = []
    for path in ("README.md", "docs/submission.md", "tour/page.html"):
        text = " ".join(read(path).split())
        said = re.findall(r"(\d+) (?:of the 68 (?:catalogue protocols )?were |of them were )?first written blind"
                          r"(?: \(\d+ in the census|;| \(many|, by AI)", text)
        if not said or any(int(n) != first for n in said):
            errors.append("%s says %s catalogue protocols were first written blind, COVERAGE.md %d of %d"
                          % (path, said, first, len(ran)))
    return errors


def census(table):
    """The census rows against the programs CI runs on the RTL
    (flex/run_on_chip.py's CASES: every passing hand-in, and the pilot's)."""
    import importlib.util
    spec = importlib.util.spec_from_file_location("run_on_chip", os.path.join(ROOT, "flex/run_on_chip.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    cases = module.CASES
    pilot = sum(1 for case in cases.values() if case[0].startswith("flex/pilot/"))
    errors = []
    m = re.search(r"judged by an outside decoder \| (\d+) of (\d+) \|", table)
    if not m or int(m.group(1)) != len(cases) - pilot:
        errors.append("census: the table's passing hand-ins are not run_on_chip.py's %d" % (len(cases) - pilot))
    if "(`census_rtl`) | %d of %d |" % (len(cases), len(cases)) not in table:
        errors.append("census: the table's census_rtl row is not %d of %d" % (len(cases), len(cases)))
    tour = read("tour/page.html")
    for text in (m.group(0).split("| ")[1].strip(" |") if m else "?", "%d of %d" % (len(cases), len(cases))):
        if text not in tour:
            errors.append("census: tour/page.html does not say %r" % text)
    return errors


def main():
    table = block(read("docs/metrics.md"))
    errors = check(table)
    for path in ("docs/submission.md", "README.md"):
        text = read(path)
        copy = table
        if path == "README.md":  # links are relative to docs/
            copy = re.sub(r"\]\((?!\.\./)", "](docs/", table).replace("](../", "](")
        new = text[:text.index(BEGIN) + len(BEGIN)] + copy + text[text.index(END):]
        if new != text:
            if "--check" in sys.argv:
                errors.append("%s's table is not metrics.md's (run docs/summary.py)" % path)
            else:
                with open(os.path.join(ROOT, path), "w", encoding="utf-8") as f:
                    f.write(new)
    if errors:
        sys.exit("\n".join(errors))


if __name__ == "__main__":
    main()
