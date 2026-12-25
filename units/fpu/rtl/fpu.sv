// The unit for F and D. One 4-stage pipeline takes an operation per cycle; divide and square root iterate beside
// it.
//   S1 unpack, special cases, one-cycle operations   S2 multiply, align the addend; integer conversions
//   S3 add, count leading zeros                      S4 normalize, round, pack Every operation carries a tag;
//   tag[4:0] is its ROB index, so squashing by age works inside the unit. Lecture L18 explains the arithmetic.
//   fpu_pkg gives fnum_t and unpack(). Practises: a pipeline with a common payload struct, wide arithmetic,
//   valid bits with kill.
`default_nettype none
module fpu
  import fpu_pkg::*;
#(parameter int TW = 5)
(
  input  logic          clk,
  input  logic          rst_n,
  input  logic          kill,
  input  logic          sq_v,        // squash ops younger than sq_idx (ages from head)
  input  logic [4:0]    sq_idx,
  input  logic [4:0]    head,
  input  logic          in_valid,
  output logic          in_ready,    // low only for a divide/sqrt while one is running
  input  fctl_t         ctl,
  input  logic [63:0]   a,           // FP rs1, or the integer rs1 for F_MVFX and F_I2F
  input  logic [63:0]   b,
  input  logic [63:0]   c,
  input  logic [TW-1:0] in_tag,
  output logic          out_valid,
  output logic [63:0]   result,
  output fflags_t       fflags,
  output logic [TW-1:0] out_tag
);

  // TODO 1: Helpers: yng(tag): younger than the squashing branch (only with sq_v). qnan(d), inf_of(sign, d),
  //   zero_of(sign, d) for both formats.

  // ================================================================ S1: unpack and special cases

  // TODO 2: The unpacked operands ua, ub, uc and the ones for multiply-add ma, mb, mc; is_ds (divide or square
  //   root), is_fma (all adds and multiplies), sfmt (source format: for F2F the other one).

  // TODO 3: S1, one always_comb. Every add and multiply is x * y + z: ADD and SUB are a * 1 + b, MUL is a * b
  //   + 0. ps and ss are the signs of the product and of the addend after the operation's negations. A badly
  //   boxed single counts as a NaN.

    // TODO 4: Special cases of multiply-add; spec = 1 means that the result is already known. In order:
    //   infinity x 0 or a signalling NaN is invalid; any NaN gives the quiet NaN; infinities (opposite
    //   signs: invalid); zeros (x - x is +0, but -0 when rounding down).

      // TODO 5: Special cases of divide (0/0, inf/inf invalid; x/0 sets DZ) and square root (negative
      //   invalid, -0 stays -0).

      // TODO 6: Sign injection, minimum and maximum (one NaN: the other operand; -0 is less than +0),
      //   compare (FEQ is quiet, FLT and FLE signal on every NaN).

  // TODO 7: FCLASS, moves, and the special cases of format conversion. Conversions with integers are not
  //   special: they go to S2.

  // TODO 8: in_ready is low only for a divide or square root while one runs. The struct com_t that travels
  //   with every operation: which kind, format, rounding mode, integer type, tag, special result and its
  //   flags. Valid bits v1 to v3.

  // TODO 9: S2: the 106-bit product and its exponent. Align the addend in a 161-bit frame: sh says how far its
  //   leading one lies below the top; bits that fall out are sticky (al_st).

  // TODO 10: Integer to FP: make it positive, count leading zeros, normalize. ity: bit 1 = 64 bits, bit 0 =
  //   unsigned.

  // TODO 11: FP to integer: shift so that the integer part is above bit 53, round with guard and sticky, check
  //   the range. Out of range: the nearest limit and NV. 32-bit results are sign-extended, also the unsigned
  //   ones.

  // TODO 12: S3: add or subtract the product and the aligned addend. A borrow for the sticky part when
  //   subtracting. Negative: negate. Count the leading zeros of the result.

  // TODO 13: S4's registers, and the normalizing shift.

  // TODO 14: Choose what is rounded: the adder, a conversion, or (if no operation is in S4) a finished divide.
  //   A quotient below 1 needs one more shift. Then the fp_round instance.

  // TODO 15: Divide and square root, 2 bits per cycle: function step(...) does one bit; chain it twice.
  //   Division compares the remainder with the divisor; the square root compares with {q, 01} and takes two
  //   radicand bits per step. A remainder at the end is sticky.

  // TODO 16: The valid bits with kill and yng, out_valid, and the state of the divider (D_IDLE, D_RUN,
  //   D_DONE).

  // TODO 17: The data registers S1 to S2 to S3 (no reset needed). Results of FP to integer and integer zero
  //   become special here.

    // TODO 18: S3 to S4 (an exact cancellation gives +0, or -0 when rounding down), and the output
    //   registers.

  // TODO 19: Start and steps of the divider: 28 steps for 56 bits. The square root needs an even exponent:
  //   shift the radicand by one if it is odd.
endmodule
`default_nettype wire
