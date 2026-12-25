// Bench for branch_unit against a reference written differently. Boundary values on every condition. Practises:
// tasks that build a struct, foreach over constants, wide $sformatf messages.
module tb_branch_unit;
  import cpu_pkg::*;
  import ooo_pkg::*;

  // TODO 1: The uop u, the operands, the outputs, and the DUT.

  // TODO 2: Six boundary values and two counters.

  // TODO 3: task check(f3, jal, jalr): compute taken, target and next PC yourself, wait #1, compare all four
  //   outputs, and print everything you need for debugging on a mismatch.

  // TODO 4: task run(f3, jal, jalr): fill u with a random word-aligned pc and a random even immediate, then
  //   call check three times: with pred_npc = pc + 4, = the target, and = random. So both "predicted right"
  //   and "wrong" happen.

  initial begin
    // TODO 5: All pairs of boundary values with all six conditions.

    // TODO 6: 20,000 random rounds: all conditions (operands equal a quarter of the time), JAL, and JALR
    //   with an odd base address.

    // TODO 7: Print the counts, PASS or FAIL.

    $finish;
  end
endmodule
