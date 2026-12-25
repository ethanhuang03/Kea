# Self-modifying code: patch an instruction, fence.i, execute it (no C extension needed).
  .section .text.init
  .globl _start
_start:
  li    s0, 0
  la    t0, patch
  la    t1, newinsn
  lw    t2, 0(t1)
  li    s1, 3
1:
  jal   ra, patch            # first run executes the old instruction (loaded into the fetch path)
  add   s0, s0, a0
  sw    t2, 0(t0)            # overwrite: li a0, 7 -> li a0, 100
  fence.i
  addi  s1, s1, -1
  bnez  s1, 1b
  li    t3, 205              # 5 + 100 + 100
  bne   s0, t3, fail
  li    a0, 1
  j     done
fail:
  li    a0, 3
done:
  la    t0, tohost
  sd    a0, 0(t0)
2: j 2b
patch:
  li    a0, 5
  ret
newinsn:
  li    a0, 100
  .section .tohost,"aw",@progbits
  .align 6
  .globl tohost
tohost: .dword 0
  .globl fromhost
fromhost: .dword 0
