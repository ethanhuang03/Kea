// Top of the peripherals' bench: the three devices behind your demux, at their SoC addresses.
module tb_periph_uvm;
  import uvm_pkg::*;
  import axi_pkg::*;

  // TODO 1: Clock, reset, the three interfaces, the Lite structs.

  // TODO 2: axil_m2p, the demux with 3 slaves, clint (PRESCALE 4), plic, uart16550.

  // TODO 3: Config database: "vif" for uvm_test_top.env.bus, "uart" and "pins" for uvm_test_top.env.
  //   run_test().
endmodule
