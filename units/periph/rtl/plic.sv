// plic: Lab 5.3. The ports are the ones on the lab page; everything inside is yours.
module plic
  import axi_pkg::*;
(
  input  logic        clk, rst_n,
  input  axil_req_t   req,
  output axil_resp_t  resp,
  input  logic [31:1] src,
  output logic [1:0]  eip                // 0: M-mode, 1: S-mode
);
  // TODO
endmodule
