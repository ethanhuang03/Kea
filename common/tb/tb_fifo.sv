// Top of the FIFO bench. The same top tests the skid buffer when it is compiled with +define+DUT_SKID.
// Practises: SVA in a checker module, connecting interfaces to a DUT, config_db from a module, run_test.
module vr_checker #(parameter int W = 64) (
  input logic clk, rst_n, valid, ready, input logic [W-1:0] data, input logic flush);

  // TODO 1: The protocol checker. Three assertions and two covers:
  // - valid without ready: at the next clock valid is still high and data unchanged (not across a flush).
  // - valid is never X outside reset; data is not X while valid is high.
  // - cover a stall followed by a transfer, and three stalled cycles in a row.
  //   Syntax: a |=> b (next cycle), a |-> b (same cycle), $stable(x), seq [*3], cover property (@(posedge clk)
  //   ...)
endmodule

module tb_fifo;
  import uvm_pkg::*;
  import vr_pkg::*;
  import fifo_tb_pkg::*;
  `include "uvm_macros.svh"

  // TODO 2: DEPTH = 8, the clock, and the reset (released after 5 clocks).

  // TODO 3: Two vr_if #(VR_W) (in_if, out_if), the side interface with DEPTH, and flush = 0 at the start.

  // TODO 4: The DUT. With DUT_SKID defined: a skid_buffer, plus a small occupancy counter that drives
  //   side.count. Else: the fifo.
  //   Syntax: `ifdef DUT_SKID ... `else ... `endif;   fifo #(.T(logic [VR_W-1:0]), .DEPTH(DEPTH)) dut (...)

  // TODO 5: At every clock copy flush, push, pop, output valid and ready, and count into the _q signals of the
  //   side interface.

  // TODO 6: One checker instance on the input channel and one on the output channel.

  // TODO 7: Only for the skid buffer: prove that in_ready does not react to out_ready within a cycle. The sink
  //   changes out_ready at the falling edge in that test: store in_ready at the falling edge, wait #1, and
  //   report an error if it moved.

  // TODO 8: One initial block: put in_vif, out_vif, side and depth (2 for the skid buffer) into the config
  //   database, then run_test().
  //   Syntax: uvm_config_db#(vr_vif_t)::set(null, "uvm_test_top", "in_vif", in_if);
endmodule
