// RV64M: multiply in one cycle, divide one bit per cycle (restoring). op is the instruction's funct3: 0 MUL, 1
// MULH, 2 MULHSU, 3 MULHU, 4 DIV, 5 DIVU, 6 REM, 7 REMU. is_w selects the 32-bit form. Protocol: valid, op, a
// and b stay stable until ready is high; result is valid in that cycle. kill abandons a division. Practises:
// signed multiplication with one extra bit, an FSM with a data path, long case lists of corner cases.
`default_nettype none
module muldiv
  import cpu_pkg::*;
(
  input  logic       clk,
  input  logic       rst_n,
  input  logic       kill,      // abandon a division in progress
  input  logic       valid,
  input  logic [2:0] op,
  input  logic       is_w,
  input  xlen_t      a,
  input  xlen_t      b,
  output logic       ready,
  output xlen_t      result
);

  // TODO 1: Operand preparation. is_div = op[2]. sgn = a signed division (DIV or REM). ea and eb are the
  //   operands: for a W operation the low 32 bits, sign- or zero-extended depending on sgn; otherwise a and b.

  // TODO 2: The multiplier. Extend both operands to 65 bits signed: the extra bit is the sign for MULH (both)
  //   and MULHSU (a only), else 0. Then one 130-bit signed product covers all four operations.
  //   Syntax: logic signed [64:0] ma, mb;   the assignment prod = ma * mb is signed only if every operand is
  //   signed.

  // TODO 3: mul_res: MULW is the low 32 bits sign-extended, MUL the low half, the other three the high half
  //   (bits 127:64).

  // TODO 4: The divider's state: an enum D_IDLE, D_RUN, D_DONE; a 7-bit counter; a 65-bit remainder; quotient
  //   and divisor; and two flags that remember whether to negate the quotient and the remainder at the end.

  // TODO 5: Magnitudes and special cases. Negate negative operands of a signed division. div_zero: the divisor
  //   is 0. ovf: the most negative number divided by -1. Both special cases answer at once, without the loop.

  // TODO 6: One division step, combinational: shift the next dividend bit into the remainder (rem_sh), and
  //   subtract the divisor (rem_sub, 65 bits). If the subtraction did not go negative, this quotient bit is 1.

  // TODO 7: The state register block with asynchronous reset. kill returns to D_IDLE.
  // - D_IDLE: on a division that is not a special case load the registers and count 64.
  // - D_RUN: take one step. The quotient register shifts left; its top bits are the dividend bits still to
  //   come.
  // - D_DONE: one cycle, then back to D_IDLE.

  // TODO 8: The division result: apply the stored signs. The remainder has the sign of the dividend. By zero:
  //   DIV gives all ones, REM the dividend. Overflow: DIV gives the dividend, REM 0. For W operations
  //   sign-extend bit 31.

  // TODO 9: ready: every multiplication, every special case, or D_DONE. result: the division's or the
  //   multiplication's.
endmodule
`default_nettype wire
