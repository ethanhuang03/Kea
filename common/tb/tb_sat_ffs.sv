// Bench for sat_counter and ffs. The smallest useful bench: a clock, a task that drives one step and checks it,
// PASS or FAIL. Practises: tasks, integer reference models, !== against ===, $urandom_range, $display.
module tb_sat_ffs;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;
  int errors = 0;

  // ---------------- sat_counter ----------------
  logic inc, dec;

  // TODO 1: Declare c2 (2 bits) and c8 (8 bits), instantiate the counter twice (WIDTH 2 and 8, same inputs),
  //   and declare two int models m2 and m8.
  //   Syntax: .clk alone connects a port to a signal with the same name.

  // ---------------- ffs ----------------

  // TODO 2: The same for ffs: one instance with N = 16 (r16, i16, v16) and one with N = 8 (r8, i8, v8).

  task automatic step(bit i, bit d);

    // TODO 3: One step: drive inc and dec, wait for the clock edge and then #1, update both models with
    //   saturation, and compare. On a mismatch print the inputs, both counts and both models, and count the
    //   error.
    //   Syntax: compare with !== so that an X is an error and not "unknown, therefore false".
  endtask

  initial begin
    // TODO 4: sat_counter stimulus. Zero everything, hold reset for 2 clocks, release it. Then: 5 times dec
    //   (stay at 0), 300 times inc (stick at the top of both widths), a few both and neither, then 2000
    //   random steps.

    // ffs directed

    // TODO 5: ffs. Directed on N = 16: all zero, bit 0 alone, bit 15 alone, several bits, all ones. Then all
    //   256 inputs of N = 8 against a reference you compute another way (scan from the top and keep the last
    //   hit).

    // TODO 6: Print TEST PASSED if errors is 0, else TEST FAILED with the count. The log checker looks for
    //   exactly these words.

    $finish;
  end
endmodule
