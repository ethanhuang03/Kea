# Lab 5.1 directed test: machine timer interrupts arriving at random times (raised by the
# testbench, +irq_gap) while a loop of dependent branches, loads and stores runs. The handler
# acknowledges each one by storing to irq_ack and counts it. Any wrong mepc (a skipped or
# repeated instruction) corrupts the checksum.
  .section .text.init
  .globl _start
_start:
  la    t0, handler
  csrw  mtvec, t0
  li    t0, 0x80             # MTIE
  csrw  mie, t0
  csrsi mstatus, 8           # MIE
  li    s0, 0                # checksum
  li    s1, 0                # i
  li    s2, 20000            # iterations
  la    s3, buf
loop:
  andi  t1, s1, 63
  slli  t1, t1, 3
  add   t1, t1, s3
  ld    t2, 0(t1)
  add   t2, t2, s1
  sd    t2, 0(t1)
  andi  t3, s1, 3
  beqz  t3, 1f
  xor   s0, s0, t2
  j     2f
1:add   s0, s0, t2
2:addi  s1, s1, 1
  blt   s1, s2, loop
  csrci mstatus, 8
  # reference: the same loop with interrupts off
  li    s4, 0
  li    s1, 0
  la    s3, buf2
3:andi  t1, s1, 63
  slli  t1, t1, 3
  add   t1, t1, s3
  ld    t2, 0(t1)
  add   t2, t2, s1
  sd    t2, 0(t1)
  andi  t3, s1, 3
  beqz  t3, 4f
  xor   s4, s4, t2
  j     5f
4:add   s4, s4, t2
5:addi  s1, s1, 1
  blt   s1, s2, 3b
  bne   s0, s4, fail
  la    t0, count
  ld    t0, 0(t0)
  li    t1, 10
  blt   t0, t1, fail
  li    a0, 1
  j     done
fail:
  li    a0, 3
done:
  la    t0, tohost
  sd    a0, 0(t0)
6:j     6b

  .balign 4
handler:                     # uses only t5, t6 (saved in mscratch)
  csrw  mscratch, t6
  la    t6, irq_ack
  sd    zero, 0(t6)          # lowers the line
  fence                      # ... before MRET re-enables interrupts
  la    t6, count
  ld    t5, 0(t6)
  addi  t5, t5, 1
  sd    t5, 0(t6)
  csrr  t6, mcause
  bgez  t6, fail             # must be an interrupt
  csrr  t6, mscratch
  mret

  .data
  .balign 64
buf:   .zero 512
buf2:  .zero 512
count: .dword 0
irq_ack: .dword 0
  .section .tohost, "aw"
  .globl tohost
  .balign 64
tohost: .dword 0
