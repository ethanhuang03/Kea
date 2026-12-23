// dcache: Lab 4.3. The ports are the ones on the lab page; everything inside is yours.
module dcache
  import cpu_pkg::*, axi_pkg::*;
#(parameter id_t AXI_ID = 1) (
  input  logic        clk, rst_n,
  input  logic        req_valid,
  output logic        req_ready,
  input  logic        req_we,
  input  xlen_t       req_addr,
  input  logic [63:0] req_wdata,
  input  logic [7:0]  req_wstrb,
  input  logic [1:0]  req_size,
  output logic        resp_valid,
  output logic [63:0] resp_data,
  output logic        resp_err,
  input  logic        flush_req,
  output logic        flush_ack,
  output axi_req_t    axi_req,
  input  axi_resp_t   axi_resp
);
  // TODO
endmodule
