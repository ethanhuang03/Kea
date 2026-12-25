// AXI4-Lite demux: one master, N slaves chosen by address. The master holds its address until the answer, so no
// state is needed for routing. Addresses without a slave get DECERR. Practises: unpacked struct arrays, a loop
// as a decoder.
`default_nettype none
module axil_demux
  import axi_pkg::*;
#(
  parameter int N = 4,
  parameter logic [31:0] BASE [N] = '{default: '0},
  parameter logic [31:0] MASK [N] = '{default: '1}
) (
  input  logic       clk,
  input  logic       rst_n,
  input  axil_req_t  s_req,
  output axil_resp_t s_resp,
  output axil_req_t  m_req  [N],
  input  axil_resp_t m_resp [N]
);

  // TODO 1: function sel(address): the slave's number, or N. The select for writes and for reads.

  // TODO 2: The error responder: eb and er say that an error answer is due.

  // TODO 3: The routing: every slave sees the request, but valid and ready only if it is selected. The answers
  //   of the selected slave go back.
endmodule
`default_nettype wire
