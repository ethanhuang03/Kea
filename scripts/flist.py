#!/usr/bin/env python3
"""Print the source files of a file list, following -f, each once (for sv2v, which has no -f)."""
import sys
 
 
def files(path, seen):
    for l in open(path):
        l = l.split("//")[0].strip()
        if l.startswith("-f"):
            yield from files(l[2:].strip(), seen)
        elif l and not l.startswith(("+", "-")) and l not in seen:
            seen.add(l)
            yield l
 
 
print(" ".join(files(sys.argv[1], set())))
