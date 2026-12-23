// gpio: Lab 5.6. The ports are the ones on the lab page; everything inside is yours.
module gpio
  import axi_pkg::*;
(
  input  logic        clk, rst_n,
  input  axil_req_t   req,
  output axil_resp_t  resp,
  input  logic [31:0] pin_i,
  output logic [31:0] pin_o, pin_oe,
  output logic        irq
);
  // TODO
endmodule
