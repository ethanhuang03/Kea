// AXI4 interface for testbenches, with the signal names of the AXI specification. Given.
interface axi_if (input logic clk, input logic rst_n);
  import axi_pkg::*;
  // AW
  logic       awvalid, awready;  id_t awid; addr_t awaddr; logic [7:0] awlen; logic [2:0] awsize; logic [1:0] awburst;
  // W
  logic       wvalid, wready;    data_t wdata; strb_t wstrb; logic wlast;
  // B
  logic       bvalid, bready;    id_t bid; logic [1:0] bresp;
  // AR
  logic       arvalid, arready;  id_t arid; addr_t araddr; logic [7:0] arlen; logic [2:0] arsize; logic [1:0] arburst;
  // R
  logic       rvalid, rready;    id_t rid; data_t rdata; logic [1:0] rresp; logic rlast;
endinterface
