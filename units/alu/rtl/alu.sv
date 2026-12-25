// RV64I ALU. is_w selects the 32-bit "W" operations (ADDW, SUBW, SLLW, SRLW, SRAW). Combinational. Practises:
// signed arithmetic, casts, shifts, unique case. Two of these work in parallel in the out-of-order core.
`default_nettype none
module alu
  import cpu_pkg::*;
(
  input  xlen_t   a,
  input  xlen_t   b,
  input  alu_op_e op,
  input  logic    is_w,
  output xlen_t   y
);

  // TODO 1: Declare shamt (6 bits), a32 and r32 (32 bits, for the W results) and r64 (xlen_t).

  // TODO 2: shamt = b[5:0], or b[4:0] with a 0 on top for a W operation. a32 = the low half of a.

  // TODO 3: The operation, in one always_comb.
  // - Defaults: r64 = 0, r32 = 0.
  // - unique case (op): compute the 64-bit result, and for ADD, SUB, SLL, SRL, SRA the 32-bit one from a32 as
  //   well.
  // - SLT compares signed, SLTU unsigned; both give 0 or 1.
  // - SRA must fill with the sign: the operand has to be signed AND the operator >>>.
  //   Syntax: $signed(a) >>> shamt;   xlen_t'(expr) casts. An unsigned operand anywhere in the expression
  //   makes it all unsigned.

  // TODO 4: y = r64, or for is_w r32 sign-extended from bit 31.
endmodule
`default_nettype wire
