// Round and pack, combinational: the one place where results are rounded, used by every operation. Input: the
// exact value sig / 2^55 x 2^e with sig[55] = 1; st says that there are more nonzero bits below sig. Practises:
// guard and sticky bits, corner cases of a standard.
`default_nettype none
module fp_round
  import fpu_pkg::*;
(
  input  logic               s,
  input  logic signed [13:0] e,
  input  logic [55:0]        sig,
  input  logic               st,
  input  logic               d,
  input  logic [2:0]         rm,
  output logic [63:0]        y,
  output fflags_t            fl
);

  // TODO 1: function inc(mode, sign, lsb, guard, sticky): add one? 0 RNE: guard and (sticky or lsb). 1 RTZ:
  //   never. 2 RDN: negative and inexact. 3 RUP: positive and inexact. 4 RMM: guard.

  // TODO 2: The working signals. emin = the smallest normal exponent, dn = how far e lies below it.

  // TODO 3: In one always_comb: a result below the smallest normal is shifted right by dn first (at most 57);
  //   what falls out is sticky.
  //   Syntax: w = {sig, 56'b0} >> sh;   the lower half collects the lost bits

    // TODO 4: Per format: guard and sticky at the right place, the packed value {0, exponent, fraction}, and
    //   add inc to it. A carry out of the fraction then bumps the exponent all by itself. (Double: 52
    //   fraction bits from q[54:3]. Single: 23 from q[54:32].)

    // TODO 5: nx = inexact. Overflow: the exponent is too large before or after rounding. Tiny is judged
    //   after rounding, as if the exponent had no lower limit: so a value just below the smallest normal
    //   that rounds up to it is not tiny.

  // TODO 6: Overflow gives infinity, or the largest finite number if the mode rounds towards zero for this
  //   sign. Flags {NV, DZ, OF, UF, NX}. A single gets 32 ones above it (NaN boxing).
endmodule
`default_nettype wire
