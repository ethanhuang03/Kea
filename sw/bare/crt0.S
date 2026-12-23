    .section .text.init
    .globl _start
_start:
    la    sp, _stack_top
    call  main
    bnez  a0, 1f
    li    a0, 1
    j     2f
1:  slli  a0, a0, 1
    ori   a0, a0, 1
2:  la    t0, tohost
    sd    a0, 0(t0)
3:  j     3b
    .section .tohost,"aw",@progbits
    .align 6
    .globl tohost
tohost: .dword 0
    .globl fromhost
fromhost: .dword 0
