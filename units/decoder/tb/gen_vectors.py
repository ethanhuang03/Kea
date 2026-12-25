#!/usr/bin/env python3
"""Expected values for tb_decoder. The encodings come from the GNU assembler and the expected fields from
the table below, written from the ISA manual, so nothing here is derived from the decoder.
  python3 gen_vectors.py [--fp] > vectors.txt
One line per instruction: instr fu alu_op is_w a_sel b_imm imm f3 rd_we use1 use2 rs1 rs2 rd btype ser sys exc
(decimal, imm and instr in hex, -1 or x = do not check)."""
import subprocess, sys, tempfile, os
FP = "--fp" in sys.argv
ALU, BR, MD, LD, ST, AMO, SYS, CSR = range(8)
OPS = "add sub sll slt sltu xor srl sra or and".split()
out = []        # (asm line, fields)
M64 = (1 << 64) - 1
def e(asm, fu, op=-1, w=0, a=0, bi=-1, imm=None, f3=-1, we=1, s1=0, s2=0, rd=0, bt=-1, ser=0, sys_=-1, exc=0):
    we = int(we and rd != 0)
    out.append((asm, [fu, op, w if fu in (ALU, MD) and not exc else -1, a if fu == ALU else -1, bi, "x" if imm is None else f"{imm & M64:x}", f3, we,
                      int(s1 is not None and s1 >= 0 and s1 != "n"), int(s2 is not None and s2 >= 0), max(s1, 0), max(s2, 0), rd, bt, ser, sys_, exc]))
N = -1
RD, A, B = 5, 6, 7
for i, m in enumerate(OPS):
    e(f"{m} x{RD},x{A},x{B}", ALU, i, bi=0, s1=A, s2=B, rd=RD)
    if m != "sub":
        imm = 45 if m in ("sll", "srl", "sra") else -1234
        n = {"sll": "slli", "srl": "srli", "sra": "srai", "sltu": "sltiu"}.get(m, m + "i")
        e(f"{n} x{RD},x{A},{imm}", ALU, i, bi=1, imm=None if imm == 45 else imm, s1=A, s2=N, rd=RD)
    if m in ("add", "sub", "sll", "srl", "sra"):
        e(f"{m}w x{RD},x{A},x{B}", ALU, i, w=1, bi=0, s1=A, s2=B, rd=RD)
        if m != "sub": e(f"{m}iw x{RD},x{A},{17}", ALU, i, w=1, bi=1, s1=A, s2=N, rd=RD)
e("add x0,x1,x2", ALU, 0, bi=0, s1=1, s2=2, rd=0)
e("lui x9,0x80000", ALU, 0, a=2, bi=1, imm=-(1 << 31), s1=N, s2=N, rd=9)
e("auipc x9,0x12345", ALU, 0, a=1, bi=1, imm=0x12345000, s1=N, s2=N, rd=9)
for i, m in ((0, "beq"), (1, "bne"), (4, "blt"), (5, "bge"), (6, "bltu"), (7, "bgeu")):
    e(f"{m} x{A},x{B},.+{8 + 4 * i}", BR, imm=8 + 4 * i, f3=i, we=0, s1=A, s2=B, bt=0)
e("beq x1,x2,.-4096", BR, imm=-4096, f3=0, we=0, s1=1, s2=2, bt=0)
COND, JUMP, CALL, RET = range(4)
e("jal x0,.+2048", BR, imm=2048, s1=N, s2=N, bt=JUMP); e("jal x1,.-1048576", BR, imm=-1048576, s1=N, s2=N, rd=1, bt=CALL)
e("jal x5,.+16", BR, imm=16, s1=N, s2=N, rd=5, bt=CALL); e("jal x6,.+16", BR, imm=16, s1=N, s2=N, rd=6, bt=JUMP)
e("jalr x1,-8(x10)", BR, imm=-8, s1=10, s2=N, rd=1, bt=CALL); e("jalr x0,0(x1)", BR, imm=0, s1=1, s2=N, bt=RET)
e("jalr x0,0(x5)", BR, imm=0, s1=5, s2=N, bt=RET); e("jalr x0,4(x7)", BR, imm=4, s1=7, s2=N, bt=JUMP); e("jalr x5,0(x1)", BR, imm=0, s1=1, s2=N, rd=5, bt=CALL)
for i, m in enumerate("lb lh lw ld lbu lhu lwu".split()): e(f"{m} x{RD},-{8 * i}(x{A})", LD, imm=-8 * i, f3=i, s1=A, s2=N, rd=RD)
for i, m in enumerate("sb sh sw sd".split()): e(f"{m} x{B},{100 + 8 * i}(x{A})", ST, imm=100 + 8 * i, f3=i, we=0, s1=A, s2=B)
for i, m in enumerate("mul mulh mulhsu mulhu div divu rem remu".split()): e(f"{m} x{RD},x{A},x{B}", MD, f3=i, s1=A, s2=B, rd=RD)
for i, m in ((0, "mulw"), (4, "divw"), (5, "divuw"), (6, "remw"), (7, "remuw")): e(f"{m} x{RD},x{A},x{B}", MD, w=1, f3=i, s1=A, s2=B, rd=RD)
for m in "swap add xor and or min max minu maxu".split():
    for s, f in (("w", 2), ("d", 3)): e(f"amo{m}.{s}.aqrl x{RD},x{B},(x{A})", AMO, f3=f, s1=A, s2=B, rd=RD, ser=1)
for s, f in (("w", 2), ("d", 3)):
    e(f"lr.{s} x{RD},(x{A})", AMO, f3=f, s1=A, s2=N, rd=RD, ser=1); e(f"sc.{s} x{RD},x{B},(x{A})", AMO, f3=f, s1=A, s2=B, rd=RD, ser=1)
NONE, FENCE, FENCEI, ECALL, EBREAK, SCSR, MRET, SRET, WFI, SFENCE = range(10)
for m, s in (("fence", FENCE), ("fence rw,w", FENCE), ("fence.i", FENCEI), ("ecall", ECALL), ("ebreak", EBREAK), ("mret", MRET), ("sret", SRET), ("wfi", WFI)):
    e(m, SYS, we=0, s1=N, s2=N, ser=1, sys_=s)
e("sfence.vma x6,x7", SYS, we=0, s1=6, s2=7, ser=1, sys_=SFENCE)
for i, m in ((1, "csrrw"), (2, "csrrs"), (3, "csrrc")):
    e(f"{m} x{RD},mscratch,x{A}", CSR, imm=0x340, f3=i, s1=A, s2=N, rd=RD, ser=1)
    e(f"{m}i x{RD},satp,21", CSR, imm=0x180, f3=i + 4, s1=N, s2=N, rd=RD, ser=1)
# illegal encodings: cause 2, no sources, no destination
def bad(x): e(f".word {x:#x}", SYS, we=0, s1=N, s2=N, ser=1, sys_=NONE, exc=1)
def r(op, rd, f3, rs1, rs2, f7): return op | rd << 7 | f3 << 12 | rs1 << 15 | rs2 << 20 | f7 << 25
for x in [0, 0xffffffff, r(0x13, 5, 1, 6, 5, 0x20), r(0x13, 5, 1, 6, 5, 0x02), r(0x13, 5, 5, 6, 5, 0x04), r(0x1b, 5, 1, 6, 5, 1), r(0x1b, 5, 5, 6, 5, 1),
          r(0x1b, 5, 2, 6, 5, 0), r(0x33, 5, 1, 6, 7, 0x20), r(0x33, 5, 0, 6, 7, 2), r(0x3b, 5, 2, 6, 7, 0), r(0x3b, 5, 1, 6, 7, 1), r(0x63, 8, 2, 6, 7, 0), r(0x63, 8, 3, 6, 7, 0),
          r(0x67, 1, 1, 6, 0, 0), r(0x03, 5, 7, 6, 0, 0), r(0x23, 5, 4, 6, 7, 0), r(0x23, 5, 7, 6, 7, 0), r(0x2f, 5, 2, 6, 7, 0x08), r(0x2f, 5, 0, 6, 7, 0), r(0x2f, 5, 1, 6, 7, 0),
          r(0x2f, 5, 4, 6, 7, 0), r(0x2f, 5, 2, 6, 7, 0x14), r(0x0f, 0, 2, 0, 0, 0), r(0x73, 0, 4, 0, 0, 0), r(0x73, 0, 0, 0, 2, 0), r(0x73, 1, 0, 0, 0, 0), r(0x73, 0, 0, 1, 2, 8), r(0x0b, 5, 0, 6, 7, 0)]:
    bad(x)
if not FP:
    for x in (r(0x07, 5, 3, 6, 0, 0), r(0x27, 5, 2, 6, 7, 0), r(0x53, 5, 0, 6, 7, 0), r(0x43, 5, 0, 6, 7, 0)): bad(x)
d = tempfile.mkdtemp()
open(f"{d}/v.s", "w").write(".option norvc\n.option norelax\n" + "\n".join(a for a, _ in out) + "\n")
subprocess.run(["riscv64-unknown-elf-as", "-march=rv64ima_zicsr_zifencei", "-o", f"{d}/v.o", f"{d}/v.s"], check=True)
subprocess.run(["riscv64-unknown-elf-ld", "-Ttext=0x80200000", "-e", "0", "-o", f"{d}/v.elf", f"{d}/v.o"], check=True)
subprocess.run(["riscv64-unknown-elf-objcopy", "-O", "binary", f"{d}/v.elf", f"{d}/v.bin"], check=True)
b = open(f"{d}/v.bin", "rb").read(); assert len(b) == 4 * len(out), (len(b), len(out))
for i, (a, f) in enumerate(out): print(f"{int.from_bytes(b[4*i:4*i+4], 'little'):08x}", *["0" if x == "x" else x for x in f], int(f[5] != "x"), "#", a)
