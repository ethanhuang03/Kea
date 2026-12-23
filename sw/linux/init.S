# Kea Phase 5 : the whole of userspace. A static, libc-free /init that proves the kernel
# reached user mode: it prints a line through write(2) to the console, then idles in user mode.
    .globl _start
    .text
_start:
    li   a0, 1                  # fd 1 (the kernel opened /dev/console as 0, 1, 2)
    la   a1, msg
    li   a2, 35                 # length of msg
    li   a7, 64                 # __NR_write
    ecall
1:  li   a0, 0
    li   a7, 124                # __NR_sched_yield: stay in user mode, let the kernel run
    ecall
    j    1b
    .section .rodata
msg:
    .ascii "\nKEA: hello from user mode (/init)\n"
msg_end:
