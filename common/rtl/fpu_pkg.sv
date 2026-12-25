// Floating-point types and unpack(), shared by the FPU, the decoder and the FP issue queue (Phase 6). Given.
package fpu_pkg;
  typedef enum logic [4:0] {
    F_MADD, F_MSUB, F_NMSUB, F_NMADD, F_ADD, F_SUB, F_MUL, F_DIV, F_SQRT,
    F_SGNJ, F_MINMAX, F_CMP, F_CLASS, F_MVXF, F_MVFX, F_I2F, F_F2I, F_F2F
  } fop_e;
  typedef struct packed {
    fop_e       op;
    logic       d;           // 1 = double, 0 = single (for F2F: the destination format)
    logic [2:0] rm;          // rounding mode, already resolved; funct3 for SGNJ/MINMAX/CMP
    logic [1:0] ity;         // integer type of a conversion: {64-bit, unsigned}
  } fctl_t;
  typedef logic [4:0] fflags_t;   // NV DZ OF UF NX

  localparam logic [63:0] QNAN_D = 64'h7ff8_0000_0000_0000;
  localparam logic [63:0] QNAN_S = 64'hffff_ffff_7fc0_0000;

  // an operand taken apart: value = (-1)^s * sig/2^52 * 2^e, sig[52] = 1 unless zero
  typedef struct packed {
    logic               s;
    logic signed [12:0] e;
    logic [52:0]        sig;
    logic               zero, inf, nan, snan;
  } fnum_t;

  function automatic logic [5:0] lzc53(logic [52:0] x);
    for (int i = 52; i >= 0; i--) if (x[i]) return 6'(52 - i);
    return 6'd53;
  endfunction

  function automatic fnum_t unpack(logic [63:0] v, logic d);
    fnum_t       u;
    logic [10:0] be;
    logic [51:0] f;
    logic        boxed;
    logic [5:0]  lz;
    boxed = d || v[63:32] == '1;
    if (d) begin u.s = v[63]; be = v[62:52]; f = v[51:0]; end
    else   begin u.s = v[31]; be = {3'b0, v[30:23]}; f = {v[22:0], 29'b0}; end
    u.zero = boxed && be == 0 && f == 0;
    u.inf  = boxed && be == (d ? 11'h7ff : 11'h0ff) && f == 0;
    u.nan  = !boxed || (be == (d ? 11'h7ff : 11'h0ff) && f != 0);   // a badly boxed single is a quiet NaN
    u.snan = boxed && u.nan && !f[51];
    u.sig  = {be != 0, f};
    u.e    = signed'({2'b0, be}) - (d ? 13'sd1023 : 13'sd127);
    if (be == 0) begin                                    // subnormal: normalize
      lz    = lzc53(u.sig);
      u.sig = u.sig << lz;
      u.e   = (d ? -13'sd1022 : -13'sd126) - signed'({7'b0, lz});
    end
    if (!boxed) u.s = 1'b0;
    return u;
  endfunction
endpackage
