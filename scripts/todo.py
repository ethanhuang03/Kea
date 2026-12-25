#!/usr/bin/env python3
"""TODO steps left in each file:  python3 scripts/todo.py [phase]   (or make todo PHASE=3)
A step counts as done when you delete its TODO comment. Steps marked [Phase 6] count in that phase."""
import os, re, sys

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
want = sys.argv[1] if len(sys.argv) > 1 else ""
total = left = 0
for line in open("scripts/phases.txt"):                 # phase, steps at the start, own or later, file
    phase, n, kind, path = line.split()
    if want and phase != want:
        continue
    now = 0
    for t in re.findall(r"// TODO \d+:(.*)", open(path).read()) if os.path.exists(path) else []:
        later = re.search(r"\[Phase (\d)\]", t)
        now += (later is not None and later[1] == phase) if kind == "later" else (later is None)
    n = int(n)
    total += n
    left += min(now, n)
    print(f"  Phase {phase}   {'done' if now == 0 else f'{now} of {n} left':14} {path}")
print(f"{total - left} of {total} steps done")
