// Top of the crossbar's UVM bench.
module tb_axi_xbar_uvm;
  import uvm_pkg::*;
  import axi_pkg::*;

  // TODO 1: Clock, reset, the struct arrays between adapters and DUT, four axi_if. NRD = 1 (3 when CFG_NBDC is
  //   on).

  // TODO 2: The DUT with slave 0 at 8000_0000 and slave 1 at 1000_0000, 64 KB each. An adapter per port
  //   (axi_m2p, axi_p2s) and an axi_checker per port.

  // TODO 3: Fairness: while a master waits, count how often the other one is served. More than twice is an
  //   error. Reads and writes separately.

  // TODO 4: Put the four interfaces into the config database for uvm_test_top.env, run_test().
endmodule
