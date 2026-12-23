// icache: Lab 4.2. The ports are the ones on the lab page; everything inside is yours.
module icache
  import cpu_pkg::*, axi_pkg::*;
#(parameter id_t AXI_ID = 0) (
  input  logic        clk, rst_n,
  input  logic        req_valid,
  output logic        req_ready,
  input  xlen_t       req_addr,
  output logic        resp_valid,
  output logic [63:0] resp_data,
  output logic        resp_fault,
  input  logic        inv_req,
  output logic        inv_ack,
  output axi_req_t    axi_req,
  input  axi_resp_t   axi_resp
);
  // TODO
endmodule
