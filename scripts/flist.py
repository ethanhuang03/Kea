#!/usr/bin/env python3
"""Print the source files of one or more file lists, following -f, each file once."""
import sys


def files(path, seen):
    for l in open(path):
        l = l.split("//")[0].strip()
        if l.startswith("-f"):
            yield from files(l[2:].strip(), seen)
        elif l and l not in seen:
            seen.add(l)
            yield l


if __name__ == "__main__":
    seen = set()
    for p in sys.argv[1:]:
        print("\n".join(files(p, seen)))
