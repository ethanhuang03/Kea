// Top of the CPU's UVM bench.
module tb_cpu_uvm;
  import uvm_pkg::*;
  import cpu_pkg::*;
  import axi_pkg::*;

  // TODO 1: Clock, reset, four axi_if (mem, io, ic, dc), one retire_if, the AXI structs.

  // TODO 2: The CPU with its trace connected to the retire_if. axi_p2s for the outside ports, axi_tap for the
  //   cache ports (dut.c_req[0] and [1]), an axi_checker on each of the four.

  // TODO 3: The stores that the core sends to the D-cache: st_valid, st_addr, st_data by hierarchical names.

  // TODO 4: Config database: the four interfaces and "retire", all for uvm_test_top.env. run_test().
endmodule
