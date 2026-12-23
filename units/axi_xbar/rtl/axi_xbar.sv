// axi_xbar: Lab 4.1. The ports are the ones on the lab page; everything inside is yours.
module axi_xbar
  import axi_pkg::*;
#(
  parameter int NM = 2, NS = 2,
  parameter logic [31:0] BASE [NS] = '{32'h8000_0000, 32'h0000_0000},
  parameter logic [31:0] MASK [NS] = '{32'hF800_0000, 32'h8000_0000}
) (
  input  logic      clk, rst_n,
  input  axi_req_t  m_req  [NM],
  output axi_resp_t m_resp [NM],
  output axi_req_t  s_req  [NS],
  input  axi_resp_t s_resp [NS]
);
  // TODO
endmodule
