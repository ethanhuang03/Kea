#!/usr/bin/env python3
"""Verdict of one run, from its log: PASS needs "TEST PASSED" and no error line.
An exit code is not enough: a bench that hangs or stops early must count as a failure."""
import re, sys

BAD = [r"UVM_(ERROR|FATAL)\s+(?!:\s*0\b|reports\b)\S", r"UVM_(ERROR|FATAL)\s*:\s*[1-9]", r"(?<![A-Z_])ERROR\b", r"%Error",
       r"\*[EF],", r"Error-\[", r"TEST FAILED", r"Assertion .*fail"]


def verdict(path):
    try:
        text = open(path, errors="replace").read()
    except OSError:
        return False, ["no log: the run did not start"]
    bad = [l.strip() for l in text.splitlines() if any(re.search(p, l) for p in BAD)]
    if not bad and "TEST PASSED" not in text:
        bad = ["the log has no TEST PASSED line"]
    return not bad, bad


if __name__ == "__main__":
    ok, why = verdict(sys.argv[1])
    print(("PASS  " if ok else "FAIL  ") + sys.argv[1])
    for l in why[:5]:
        print("      " + l[:200])
    sys.exit(not ok)
