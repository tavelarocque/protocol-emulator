# SPDX-FileCopyrightText: © 2026 Tave La Rocque
# SPDX-License-Identifier: Apache-2.0
"""Judge round 2's Part B hand-ins again from the files in this folder.

Usage: python3 flex/census2/partB/rejudge.py PE_SIM [NAME ...]

PE_SIM is the simulator built from commit 771319c (the frozen kit; its
SHA-256 starts 82b00ea2). Ten of the hidden tests use decoders that
sigrok-cli 0.7.2 does not ship; build them first with
test/extra_decoders.sh, which puts them in test/extra_decoders/ (the folder
it builds is the one the hidden tests used, file for file). The other ten
use sigrok-cli 0.7.2's packaged decoders. Each hidden test is used exactly
as it ran: the only change, made in a temporary copy, is the one line
naming the extra decoders' folder, which pointed into the organiser's
workspace. Each hand-in is put in a temporary kit with its TASK.md, the
frozen isa.md and PE_SIM, as the programmer had it, and the hidden test's
last line is printed.
"""
import hashlib, os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
OLD = "/tmp/claude-0/-home-claude/2c77ffdf-e166-586f-82c8-96f140f92ea4/scratchpad/flexB/decoders_extra"
NAMES = ["jtag", "dshot", "usb_ls", "spacewire", "dht", "can", "i2c_ctrl", "cec",
         "pjon", "tlc5620", "arinc429", "xy2_100", "wiegand", "ltc", "caliper",
         "sbus", "i2c_target", "sent", "lfast", "dmx512"]


def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


def main():
    pe_sim = os.path.abspath(sys.argv[1])
    names = sys.argv[2:] or NAMES
    extra = os.path.join(REPO, "test", "extra_decoders")
    if not os.path.isdir(os.path.join(extra, "xy2-100")):
        sys.exit("run test/extra_decoders.sh first")
    if not sha(pe_sim).startswith("82b00ea2"):
        print("warning: this pe_sim is not the frozen kit's (82b00ea2...)")
    isa = os.path.join(os.path.dirname(HERE), "isa.md")
    bad = 0
    for n in names:
        tmp = tempfile.mkdtemp(prefix=f"census2b-{n}-")
        hidden, kit = os.path.join(tmp, "hidden"), os.path.join(tmp, "kit")
        shutil.copytree(os.path.join(HERE, n, "hidden"), hidden)
        acc = os.path.join(hidden, "accept.py")
        src = open(acc).read()
        if OLD in src:
            open(acc, "w").write(src.replace(OLD, extra))
        os.makedirs(kit)
        for f in os.listdir(os.path.join(HERE, n, "handin")):
            shutil.copy(os.path.join(HERE, n, "handin", f), kit)
        shutil.copy(os.path.join(HERE, n, "TASK.md"), kit)
        shutil.copy(isa, kit)
        shutil.copy(pe_sim, os.path.join(kit, "pe_sim"))
        r = subprocess.run([sys.executable, "accept.py", kit], cwd=hidden,
                           capture_output=True, text=True)
        last = (r.stdout.strip().splitlines() or ["(no output)"])[-1]
        print(f"{n:10} {last}")
        bad += r.returncode != 0
        shutil.rmtree(tmp)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
