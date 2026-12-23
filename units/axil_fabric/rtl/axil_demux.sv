// axil_demux: Lab 5.4. The ports are the ones on the lab page; everything inside is yours.
module axil_demux
  import axi_pkg::*;
#(
  parameter int N = 4,
  parameter logic [31:0] BASE [N] = '{32'h0000_1000, 32'h0200_0000, 32'h0C00_0000, 32'h1000_0000},
  parameter logic [31:0] MASK [N] = '{32'hFFFF_F000, 32'hFFFF_0000, 32'hFC00_0000, 32'hFFFF_F000}
) (
  input  logic       clk, rst_n,
  input  axil_req_t  s_req,
  output axil_resp_t s_resp,
  output axil_req_t  m_req  [N],
  input  axil_resp_t m_resp [N]
);
  // TODO
endmodule
