# Kea boot ROM (Phase 5), at 0x1000. Passes the hart ID in a0 and the device tree
# address in a1, then jumps to OpenSBI at the start of DRAM (OpenSBI's "previous stage" ABI).
    .section .text
    .globl _start
_start:
    csrr  a0, mhartid
    la    a1, dtb
    li    t0, 0x80000000
    jr    t0
    .balign 64
dtb:
    .incbin "kea.dtb"
