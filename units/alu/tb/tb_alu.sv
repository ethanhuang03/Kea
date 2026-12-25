// Bench for alu: a reference function, then edges x edges x operations, then random. Practises: functions,
// foreach, inside, arrays with initial values, enum casts.
module tb_alu;
  import cpu_pkg::*;

  // TODO 1: Signals, an error counter, the DUT.

  // TODO 2: function model(a, b, op, w): the expected result. Do not copy the RTL's expressions. Use longint
  //   and int variables, so that the simulator's own signed arithmetic is the reference.
  //   Syntax: function automatic xlen_t model(...); ... return x; endfunction

  // TODO 3: task chk: drive the inputs, wait #1, compare with !==, print the operation's name and both
  //   operands on an error.

  // TODO 4: Two constant arrays: six edge operands (0, 1, all ones, the smallest and largest signed 64-bit
  //   values, the sign-extended 32-bit minimum) and the shift amounts 0, 1, 31, 32, 63.
  //   Syntax: xlen_t edges [6] = '{64'h0, 64'h1, ...};

  initial begin
    // TODO 5: Five checks from the spec:
    // - SLT(-1, 1) = 1 and SLTU(-1, 1) = 0
    // - SRLW of 64'hFFFF_FFFF_8000_0000 by 4 = 64'h0000_0000_0800_0000, and SRAW gives
    //   64'hFFFF_FFFF_F800_0000
    // - ADDW of 32'h7FFF_FFFF and 1 = 64'hFFFF_FFFF_8000_0000

    // TODO 6: All edges against all edges for every operation, and all shift amounts for the shifts, in both
    //   widths.
    //   Syntax: foreach (edges[i]) foreach (edges[j]) ...;   alu_op_e'(o) turns an int into the enum;   op
    //   inside {A, B}

    // TODO 7: 20,000 random operations, W only where a W version exists.

    // TODO 8: PASS or FAIL.

    $finish;
  end
endmodule
