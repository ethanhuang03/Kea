// AXI4-Lite interface and its adapter to the struct ports. Given.
interface axil_if (input logic clk, input logic rst_n);
  logic awvalid, awready; logic [31:0] awaddr;
  logic wvalid, wready;   logic [63:0] wdata; logic [7:0] wstrb;
  logic bvalid, bready;   logic [1:0] bresp;
  logic arvalid, arready; logic [31:0] araddr;
  logic rvalid, rready;   logic [63:0] rdata; logic [1:0] rresp;
endinterface
module axil_m2p import axi_pkg::*; (axil_if a, output axil_req_t q, input axil_resp_t p);
  assign q = '{aw_addr: a.awaddr, aw_valid: a.awvalid, w_data: a.wdata, w_strb: a.wstrb, w_valid: a.wvalid, b_ready: a.bready,
               ar_addr: a.araddr, ar_valid: a.arvalid, r_ready: a.rready};
  assign a.awready = p.aw_ready; assign a.wready = p.w_ready; assign a.bvalid = p.b_valid; assign a.bresp = p.b_resp;
  assign a.arready = p.ar_ready; assign a.rvalid = p.r_valid; assign a.rdata = p.r_data; assign a.rresp = p.r_resp;
endmodule
