# Lab 7.1 directed test: the programmable counters, read by software.
#   mhpmcounter3 counts committed conditional branches: exact. 4 counts mispredictions: bounded.
#   mhpmevent is WARL, mcountinhibit stops a counter, and hpmcounter3 needs mcounteren in U-mode.
  .section .text.init
  .globl _start
_start:
  la    t0, trap
  csrw  mtvec, t0
  li    t0, 8                 # EV_BR_COND
  csrw  mhpmevent3, t0
  li    t0, 9                 # EV_BR_MISP
  csrw  mhpmevent4, t0
  li    t0, 0x7ff             # only 4 bits are implemented
  csrw  mhpmevent5, t0
  csrr  t1, mhpmevent5
  li    t2, 15
  li    a0, 3
  bne   t1, t2, done
  csrw  mhpmcounter3, zero
  csrw  mhpmcounter4, zero
  li    t0, 500
1:addi  t0, t0, -1
  bnez  t0, 1b                # 500 conditional branches, one of them not taken
  csrr  t1, mhpmcounter3
  csrr  t2, mhpmcounter4
  li    t3, 500
  li    a0, 5
  bne   t1, t3, done
  li    a0, 7
  beqz  t2, done              # at least the loop exit is mispredicted
  li    t3, 20
  bgtu  t2, t3, done
  # inhibit counter 3
  csrsi mcountinhibit, 8
  csrw  mhpmcounter3, zero
  li    t0, 10
2:addi  t0, t0, -1
  bnez  t0, 2b
  csrr  t1, mhpmcounter3
  li    a0, 9
  bnez  t1, done
  csrci mcountinhibit, 8
  # U-mode: hpmcounter3 traps until both enables are set
  li    s1, 0                 # traps seen
  csrw  mcounteren, zero
  la    t0, user
  csrw  mepc, t0
  mret                        # mstatus.MPP is U after reset
user:
  csrr  t1, hpmcounter3       # illegal: handler sets the enables and skips it
  csrr  t1, hpmcounter3       # legal now
  li    a0, 11
  li    t2, 1
  bne   s1, t2, done
  li    a0, 1
done:
  la    t0, tohost
  sd    a0, 0(t0)
3:j     3b
  .balign 4
trap:
  addi  s1, s1, 1
  csrwi mcounteren, 8
  csrwi scounteren, 8
  csrr  t0, mepc
  addi  t0, t0, 4
  csrw  mepc, t0
  mret
  .section .tohost, "aw"
  .globl tohost
  .balign 64
tohost: .dword 0
