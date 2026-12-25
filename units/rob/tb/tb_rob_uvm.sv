// Top of the ROB's UVM bench.
module tb_rob_uvm;
  import uvm_pkg::*;

  // TODO 1: Clock, a reset of 3 cycles, and the interface rob_if v (clk, rst_n).

  // TODO 2: The DUT: connect every port to v.<name>. Tie sq_v and sq_idx to 0 and leave the Phase 6 and 7
  //   outputs open.
  //   Syntax: .cm_fflags()   is an output that you leave open on purpose

  // TODO 3: Put the virtual interface into the config database under "vif" and call run_test().
endmodule
