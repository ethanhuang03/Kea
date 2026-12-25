// Bench for the FPU against Berkeley SoftFloat, which the simulator calls through DPI (fpu_ref.cpp is given).
//   +n=N vectors per combination   +level1=<path to testfloat_gen>   +only=<operation>   +part=K +parts=M
//   +kills Practises: DPI-C imports, tags for results out of order, squashing in the middle of a stream.
module tb_fpu;
  import fpu_pkg::*;

  // TODO 1: Import the two C functions: ref_open(op, d, rm, ity, seed, generator) and ref_next(a, b, c,
  //   result, flags), which returns 0 at the end.
  //   Syntax: import "DPI-C" function int ref_next(output longint unsigned a, b, c, y, output int fl);

  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  // TODO 2: The signals (tags of 10 bits), and the DUT with TW = 10.

  // TODO 3: The expected results, an array indexed by tag: operands, result, flags, valid. Counters and the
  //   settings from plusargs.

  // TODO 4: At every result: is this tag expected? Compare the result and all five flags. Print the operation
  //   by name, format, mode, operands.

  // TODO 5: task run(op, d, rm, ity): open the reference, send vectors one after another, store what is
  //   expected under the tag. At most about 30 operations from the oldest to the youngest, as in the ROB. At
  //   the end wait for the rest; missing results are an error.

  // TODO 6: function oldest(): the ROB index of the oldest operation in flight. task squash(): kill
  //   everything, or everything younger than a random one, and forget those results.

  // TODO 7: Read the plusargs, reset. For both formats and all five rounding modes: multiply-adds, add,
  //   subtract, multiply, divide, square root, conversions.

  // TODO 8: Operations without rounding: compares, sign injection, minimum and maximum, class, moves. Print
  //   the counts, PASS or FAIL.
endmodule
