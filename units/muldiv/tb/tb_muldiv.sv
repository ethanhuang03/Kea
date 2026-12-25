// Bench for muldiv: the reference is the simulator's own arithmetic. Half of the operands are corner values.
// Practises: 128-bit signed arithmetic, functions with corner cases, a handshake driver.
module tb_muldiv;
  import cpu_pkg::*;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  // TODO 1: An error counter err and an operation counter n1.

  // TODO 2: An array of corner values (0, 1, -1, the smallest and largest 64-bit and 32-bit numbers) and a
  //   function opnd() that returns one of them half the time, a small number a quarter of the time, and 64
  //   random bits otherwise.

  // TODO 3: function ref_md(op, w, a, b): the expected result. For MULH variants compute in 128 bits and
  //   return the top half. Handle a divisor of 0 and of -1 yourself. For W cut the operands to 32 bits first
  //   and sign-extend the result.
  //   Watch out: one unsigned operand makes a whole expression unsigned, ?: included. Use if and else.

  // TODO 4: function void bad(...): count an error and print operation, operands, result and expected value.

  // TODO 5: The signals v, kill, rdy, op, w, a, b, y and the DUT.

  // TODO 6: 6000 random operations (W only for MUL and the divisions): drive at the falling edge, wait for a
  //   rising edge with ready, compare.

  // TODO 7: Print the counts, PASS or FAIL. Then add 200 divisions that you kill halfway, each followed by a
  //   normal operation.
  initial begin
    $finish;
  end
endmodule
