#!/usr/bin/env python3
"""Exhaustive check of rvc_expand against binutils (Lab 7.5).
First: make sim BLOCK=rvc_expand   which writes build/rvc_dump.txt.
Every 16-bit encoding is disassembled as RV64C, rewritten by hand-independent rules into the 32-bit
instruction the manual says it stands for, assembled without C, and compared with the RTL's output."""
import os, re, subprocess, sys
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
P = "riscv64-unknown-elf-"
rtl = {}
for l in open("build/rvc_dump.txt"):
    c, x, i = l.split(); rtl[int(c, 16)] = (int(x, 16), int(i))
W = "build/rvc_"
codes = sorted(rtl)
open(W + "a.bin", "wb").write(b"".join(c.to_bytes(2, "little") for c in codes))
dis = subprocess.run([P + "objdump", "-D", "-b", "binary", "-mriscv:rv64", "-Mno-aliases", W + "a.bin"], capture_output=True, text=True).stdout
want, asm = {}, []
for l in dis.splitlines():
    m = re.match(r"\s+([0-9a-f]+):\s+([0-9a-f]{4})\s+(\S+)\s*(.*)", l)
    if not m: continue
    pc, c, op, a = int(m[1], 16), int(m[2], 16), m[3], m[4].split("#")[0].split("<")[0].strip()
    a = [x.strip() for x in a.split(",")] if a else []
    if not op.startswith("c."): want[c] = None; continue          # .insn / unimp: illegal
    o = op[2:]
    if o == "unimp": want[c] = None; continue
    t = {"addi4spn": lambda: f"addi {a[0]},{a[1]},{a[2]}", "addi16sp": lambda: f"addi sp,sp,{a[1]}",
         "nop": lambda: f"addi x0,x0,{a[0] if a else 0}", "li": lambda: f"addi {a[0]},x0,{a[1]}",
         "lui": lambda: f"lui {a[0]},{a[1]}", "mv": lambda: f"add {a[0]},x0,{a[1]}",
         "j": lambda: f"jal x0,.+({int(a[0], 16) - pc})", "jr": lambda: f"jalr x0,0({a[0]})", "jalr": lambda: f"jalr x1,0({a[0]})",
         "beqz": lambda: f"beq {a[0]},x0,.+({int(a[1], 16) - pc})", "bnez": lambda: f"bne {a[0]},x0,.+({int(a[1], 16) - pc})",
         "ebreak": lambda: "ebreak"}
    if o in t: s = t[o]()
    elif o in ("addi", "addiw", "slli", "srli", "srai", "andi"): s = f"{o} {a[0]},{a[0]},{a[1]}"
    elif o in ("add", "sub", "xor", "or", "and", "addw", "subw"): s = f"{o} {a[0]},{a[0]},{a[1]}"
    elif o.endswith("sp"): s = f"{o[:-2]} {a[0]},{a[1]}"
    elif o in ("lw", "ld", "sw", "sd", "fld", "fsd"): s = f"{o} {a[0]},{a[1]}"
    elif o in ("slli64", "srli64", "srai64"): s = f"{o[:-2]} {a[0]},{a[0]},0"        # shift by 0: a HINT, legal
    else: sys.exit(f"no rule for {op} {a}")
    asm.append((c, s))
open(W + "b.s", "w").write(".option norvc\n.option norelax\n" + "".join(s + "\n" for _, s in asm))
subprocess.run([P + "as", "-march=rv64imafd", W + "b.s", "-o", W + "b.o"], check=True)
subprocess.run([P + "objcopy", "-O", "binary", W + "b.o", W + "b.bin"], check=True)
raw = open(W + "b.bin", "rb").read()
assert len(raw) == 4 * len(asm), (len(raw), len(asm))
for i, (c, s) in enumerate(asm): want[c] = (int.from_bytes(raw[4*i:4*i+4], "little"), s)
want[0x6101] = None       # c.addi16sp with a zero immediate is reserved (manual); binutils prints it anyway
bad = 0
for c in codes:
    x, ill = rtl[c]; w = want.get(c)
    if (w is None) != bool(ill) or (w and x != w[0]):
        bad += 1
        if bad <= 12: print(f"{c:04x}: rtl {'illegal' if ill else hex(x)}, binutils {'illegal' if w is None else (hex(w[0]), w[1])}")
print(f"rvc_expand: {len(codes)} encodings, {sum(1 for c in codes if want.get(c))} legal, {bad} differences")
sys.exit(bool(bad))
