#!/usr/bin/env python3
"""Random RV64IMA program generator for Kea core stress tests (compare against Spike).
Usage: rand_prog.py <seed> <n_instr> > prog.S
Data region of 256 bytes so loads and stores alias often; forward branches, small counted
loops, calls/returns (RAS), MUL/DIV with corner operands, AMOs and LR/SC, fence.i."""
import random, sys

seed, n = int(sys.argv[1]), int(sys.argv[2])
# "wide": six 256-byte windows 4 KB apart, so they map to the same cache sets (forces evictions)
WIDE = "wide" in sys.argv[3:]
# "fp": mix in F and D instructions, rounding modes, fcsr accesses and special values (Lab 6)
FP = "fp" in sys.argv[3:]
r = random.Random(seed)
R = [f"x{i}" for i in range(5, 16)]          # working registers (x1=ra, x2=sp untouched)
BASES = ["x20", "x23", "x24", "x25", "x26", "x27"] if WIDE else ["x20"]
out = []
lbl = 0


def reg():
    return r.choice(R)


def newlbl():
    global lbl
    lbl += 1
    return f"L{lbl}"


ALU_RR = ["add", "sub", "sll", "slt", "sltu", "xor", "srl", "sra", "or", "and",
          "addw", "subw", "sllw", "srlw", "sraw"]
ALU_RI = ["addi", "slti", "sltiu", "xori", "ori", "andi", "addiw"]
SH_I = ["slli", "srli", "srai"]
SH_IW = ["slliw", "srliw", "sraiw"]
MD = ["mul", "mulh", "mulhsu", "mulhu", "div", "divu", "rem", "remu",
      "mulw", "divw", "divuw", "remw", "remuw"]
LD = [("lb", 1), ("lbu", 1), ("lh", 2), ("lhu", 2), ("lw", 4), ("lwu", 4), ("ld", 8)]
ST = [("sb", 1), ("sh", 2), ("sw", 4), ("sd", 8)]
BR = ["beq", "bne", "blt", "bge", "bltu", "bgeu"]
AMO = ["amoswap", "amoadd", "amoxor", "amoand", "amoor", "amomin", "amomax", "amominu", "amomaxu"]


FR = [f"f{i}" for i in range(12)]
RM = ["rne", "rtz", "rdn", "rup", "rmm", "dyn", "dyn", "dyn"]
SPECIAL = {"s": [0, 1 << 31, 0x3f800000, 0x7f800000, 0xff800000, 0x7fc00000, 0x7f800001, 1, 0x7fffff, 0x800000, 0x7f7fffff, 0x4f000000, 0x5f000000],
           "d": [0, 1 << 63, 0x3ff << 52, 0x7ff << 52, 0xfff << 52, 0x7ff8 << 48, (0x7ff << 52) | 1, 1, (1 << 52) - 1, 1 << 52, (0x7ff << 52) - 1, 0x41e << 52, 0x43e << 52]}


def fp():
    t, k = r.choice("sd"), r.random()
    a, b, c, d = (r.choice(FR) for _ in range(4))
    rm = r.choice(RM)
    if k < 0.30:
        out.append(f"  {r.choice(['fadd', 'fsub', 'fmul'])}.{t} {d}, {a}, {b}, {rm}")
    elif k < 0.45:
        out.append(f"  {r.choice(['fmadd', 'fmsub', 'fnmsub', 'fnmadd'])}.{t} {d}, {a}, {b}, {c}, {rm}")
    elif k < 0.50:
        out.append(f"  fdiv.{t} {d}, {a}, {b}, {rm}" if r.random() < 0.6 else f"  fsqrt.{t} {d}, {a}, {rm}")
    elif k < 0.56:
        out.append(f"  {r.choice(['fsgnj', 'fsgnjn', 'fsgnjx', 'fmin', 'fmax'])}.{t} {d}, {a}, {b}")
    elif k < 0.62:
        out.append(f"  {r.choice(['feq', 'flt', 'fle'])}.{t} {reg()}, {a}, {b}")
        if r.random() < 0.5:                # a branch that waits for an FP result: speculation past it
            x, l = reg(), newlbl()
            out.append(f"  flt.{t} {x}, {b}, {a}\n  beqz {x}, {l}")
            for _ in range(r.randint(1, 3)):
                fp()
            out.append(f"{l}:")
    elif k < 0.65:
        out.append(f"  fclass.{t} {reg()}, {a}")
    elif k < 0.70:
        out.append(f"  fcvt.{r.choice(['w', 'wu', 'l', 'lu'])}.{t} {reg()}, {a}, {rm}")
    elif k < 0.75:
        i = r.choice(["w", "wu", "l", "lu"])
        out.append(f"  fcvt.{t}.{i} {d}, {reg()}" + ("" if t == "d" and i[0] == "w" else f", {rm}"))
    elif k < 0.79:
        out.append(f"  fcvt.s.d {d}, {a}, {rm}" if r.random() < 0.5 else f"  fcvt.d.s {d}, {a}")
    elif k < 0.82:
        i = "w" if t == "s" else "d"
        out.append(f"  fmv.x.{i} {reg()}, {a}" if r.random() < 0.5 else f"  fmv.{i}.x {d}, {reg()}")
    elif k < 0.86:
        x = reg()
        out.append(f"  li {x}, {r.choice(SPECIAL[t]):#x}\n  fmv.{'w' if t == 's' else 'd'}.x {d}, {x}")
    elif k < 0.95:
        w, sz = ("w", 4) if t == "s" else ("d", 8)
        out.append(f"  {r.choice(['fl', 'fs'])}{w} {a}, {r.randrange(0, 256, sz)}({r.choice(BASES)})")
    elif k < 0.98:
        out.append(f"  {r.choice(['frflags', 'frcsr', 'frrm'])} {reg()}")
    elif k < 0.99:
        out.append(f"  fsrmi {r.randint(0, 4)}")
    else:
        out.append(f"  fsflagsi {r.randint(0, 31)}")


def one(depth=0):
    if FP and r.random() < 0.6:
        return fp()
    k = r.random()
    if k < 0.30:
        out.append(f"  {r.choice(ALU_RR)} {reg()}, {reg()}, {reg()}")
    elif k < 0.42:
        out.append(f"  {r.choice(ALU_RI)} {reg()}, {reg()}, {r.randint(-2048, 2047)}")
    elif k < 0.46:
        out.append(f"  {r.choice(SH_I)} {reg()}, {reg()}, {r.randint(0, 63)}")
        out.append(f"  {r.choice(SH_IW)} {reg()}, {reg()}, {r.randint(0, 31)}")
    elif k < 0.49:
        out.append(f"  lui {reg()}, {r.randint(0, 0xfffff)}")
    elif k < 0.56:
        if r.random() < 0.3:      # corner operands for divide
            out.append(f"  li {reg()}, {r.choice([0, -1, 1, -(1 << 63), (1 << 31), -(1 << 31)])}")
        out.append(f"  {r.choice(MD)} {reg()}, {reg()}, {reg()}")
    elif k < 0.70:
        op, sz = r.choice(LD)
        out.append(f"  {op} {reg()}, {r.randrange(0, 256, sz)}({r.choice(BASES)})")
    elif k < 0.82:
        op, sz = r.choice(ST)
        out.append(f"  {op} {reg()}, {r.randrange(0, 256, sz)}({r.choice(BASES)})")
    elif k < 0.90 and depth < 2:
        l = newlbl()
        out.append(f"  {r.choice(BR)} {reg()}, {reg()}, {l}")
        for _ in range(r.randint(1, 4)):
            one(depth + 1)
        out.append(f"{l}:")
    elif k < 0.93 and depth < 1:
        l = newlbl()
        out.append(f"  li x21, {r.randint(1, 5)}")
        out.append(f"{l}:")
        for _ in range(r.randint(1, 5)):
            one(depth + 1)
        out.append(f"  addi x21, x21, -1")
        out.append(f"  bnez x21, {l}")
    elif k < 0.95 and depth == 0:
        out.append(f"  call fn{r.randint(0, 3)}")
    elif k < 0.98:
        w = r.choice(["w", "d"])
        off = r.randrange(0, 256, 8 if w == "d" else 4)
        out.append(f"  addi x22, {r.choice(BASES)}, {off}")
        if r.random() < 0.3:
            out.append(f"  lr.{w} {reg()}, (x22)")
            if r.random() < 0.7:
                out.append(f"  sc.{w} {reg()}, {reg()}, (x22)")
        else:
            out.append(f"  {r.choice(AMO)}.{w} {reg()}, {reg()}, (x22)")
    else:
        out.append("  fence")


for _ in range(n):
    one()

print("""  .section .text.init
  .globl _start
_start:
  la x20, data""")
for i, b in enumerate(BASES[1:], 1):
    print(f"  li x22, {i * 4096}\n  add {b}, x20, x22")
for i, x in enumerate(R):
    print(f"  li {x}, {r.randint(-(1 << 63), (1 << 63) - 1)}")
if FP:
    print("  li x22, 0x2000\n  csrs mstatus, x22\n  csrw fcsr, x0")
    for x in range(32):
        print(f"  fcvt.d.l f{x}, x0" if x > 11 else f"  fld f{x}, {8 * x}(x20)")
print("\n".join(out))
if FP:
    print("  frcsr x5\n  csrr x6, mstatus")
print("""  li a0, 1
  la t0, tohost
  sd a0, 0(t0)
1: j 1b""")
for i in range(4):
    print(f"fn{i}:")
    for _ in range(r.randint(1, 4)):
        out.clear(); one(2); print("\n".join(out))
    print("  ret")
print("""  .data
  .align 6
data:""")
for k in range(len(BASES)):
    for _ in range(32):
        print(f"  .dword {r.randint(0, (1 << 64) - 1)}")
    if k < len(BASES) - 1:
        print("  .space 4096 - 256")
print("""  .section .tohost,"aw",@progbits
  .align 6
  .globl tohost
tohost: .dword 0
  .globl fromhost
fromhost: .dword 0""")
