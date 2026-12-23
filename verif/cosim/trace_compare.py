#!/usr/bin/env python3
"""Compare a Kea commit trace with a Spike --log-commits log.
 
Kea line:  <pc> <instr> [x<rd> <value>]
Spike line:    core   0: 3 0x<pc> (0x<instr>) [x<rd> 0x<value>] [mem ...]
Spike lines before the first pc >= 0x80000000 (its boot ROM) are skipped. Comparison stops when the
Kea trace ends (the testbench stops at the tohost store)."""
import re, sys
 
SPIKE_RE = re.compile(r"core\s+\d+:\s+\d+\s+0x([0-9a-f]+)\s+\(0x([0-9a-f]+)\)(.*)")
REG_RE = re.compile(r"\b([xf])\s*(\d+)\s+0x([0-9a-f]+)")   # f registers are numbered 32 to 63 here
 
 
def spike_records(path):
    booted = False
    for line in open(path, errors="replace"):
        m = SPIKE_RE.search(line)
        if not m:
            continue
        pc = int(m.group(1), 16)
        if not booted and pc < 0x80000000:
            continue
        booted = True
        instr = int(m.group(2), 16)
        r = REG_RE.search(m.group(3))
        wr = (32 * (r.group(1) == "f") + int(r.group(2)), int(r.group(3), 16)) if r else None
        if wr and wr[0] == 0:
            wr = None
        yield pc, instr, wr
 
 
def kea_records(path):
    for line in open(path):
        f = line.split()
        if len(f) < 2:
            continue
        wr = (32 * (f[2][0] == "f") + int(f[2][1:]), int(f[3], 16)) if len(f) >= 4 else None
        if wr and wr[0] == 0:
            wr = None
        yield int(f[0], 16), int(f[1], 16), wr
 
 
def fmt(r):
    pc, ins, wr = r
    s = f"{pc:016x} {ins:08x}"
    return s + (f" {'xf'[wr[0] // 32]}{wr[0] % 32}={wr[1]:016x}" if wr else "")
 
 
def main(kpath, spath, tail=0, pc_only=False):
    """tail: number of extra core commits allowed after Spike's log ends (an OoO core
    keeps committing for a few cycles after the tohost store until it drains)."""
    hist = []
    sp = spike_records(spath)
    n = 0
    for k in kea_records(kpath):
        s = next(sp, None)
        if s is None:
            if tail > 0:
                tail -= 1
                continue
            print(f"MISMATCH after {n} instructions: Spike trace ended, core committed {fmt(k)}")
            return 1
        if pc_only:      # gates: the silicon build carries no instruction bits and no write data
            k = (k[0], s[1], s[2] if (k[2] and k[2][0]) == (s[2] and s[2][0]) else k[2])
        # compressed instructions: Spike prints 16-bit encodings; Kea reports what it fetched
        if k[0] != s[0] or (k[1] & 0xffff if s[1] < 0x10000 else k[1]) != s[1] or k[2] != s[2]:
            for h in hist[-5:]:
                print("  ok   ", h)
            print(f"MISMATCH at instruction {n}:\n  core  {fmt(k)}\n  spike {fmt(s)}")
            return 1
        hist.append(fmt(k))
        n += 1
    print(f"TRACE MATCH ({n} instructions)")
    return 0
 
 
if __name__ == "__main__":
    sys.exit(main(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 0, "pc" in sys.argv[4:]))
