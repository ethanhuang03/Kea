#!/usr/bin/env python3
"""Run regress.list: build every block once, then run all tests and seeds in parallel.
  python3 scripts/regress.py [-j 4] [--sim xrun] [-k block]"""
import argparse, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, "scripts")
from check_log import verdict

ap = argparse.ArgumentParser()
ap.add_argument("-j", type=int, default=4)
ap.add_argument("--sim", default="xrun")
ap.add_argument("-k", default="")
A = ap.parse_args()

jobs = []
for line in open("regress.list"):
    f = line.split("#")[0].split()
    if f and A.k in f[0]:
        jobs += [(f[0], "" if f[1] == "-" else f[1], s, " ".join(f[3:])) for s in range(1, int(f[2]) + 1)]
if not jobs:
    sys.exit("regress.list has no matching line yet")


def make(*args):
    return subprocess.run(["make", "--no-print-directory", f"SIM={A.sim}", *args], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)


bad = 0
broken = set()
for b in dict.fromkeys(j[0] for j in jobs):
    if make("build", f"BLOCK={b}").returncode:
        print(f"BUILD FAILED  {b}: see build/{A.sim}/{b}/build.log")
        broken.add(b)
        bad += 1


def run(j):
    b, t, s, plus = j
    prog = [x for x in plus.split() if x.startswith("PROG=")]
    plus = " ".join(x for x in plus.split() if not x.startswith("PROG="))
    make("run", f"BLOCK={b}", f"TEST={t}", f"SEED={s}", f"PLUS={plus}", *prog)
    return j, verdict(f"build/{A.sim}/{b}/{t or 'run'}_{s}.log")


with ThreadPoolExecutor(A.j) as ex:
    for (b, t, s, plus), (ok, why) in ex.map(run, [j for j in jobs if j[0] not in broken]):
        bad += not ok
        print(f"{'pass' if ok else 'FAIL'}  {b:12} {t:20} seed {s}" + ("" if ok else f"  {why[0][:120]}"), flush=True)
print("ALL PASSED" if not bad else f"{bad} FAILED")
sys.exit(bool(bad))
