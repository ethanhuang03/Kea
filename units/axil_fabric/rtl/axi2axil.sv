// Bridge from AXI4 to AXI4-Lite, one transaction at a time. Bursts become single accesses. Practises: a state
// machine that speaks two protocols.
`default_nettype none
module axi2axil
  import axi_pkg::*;
(
  input  logic       clk,
  input  logic       rst_n,
  input  axi_req_t   s_req,
  output axi_resp_t  s_resp,
  output axil_req_t  m_req,
  input  axil_resp_t m_resp
);

  // TODO 1: The states IDLE, R_ADDR, R_DATA, R_OUT, W_DATA, W_ADDR, W_RESP, B_OUT; the stored burst, beat
  //   counter, address, data, worst error, "AW done", "W done". last_beat. function next_addr(burst, address):
  //   FIXED stays, INCR adds the beat size to the aligned address.

  // TODO 2: The outputs, each a function of the state. In IDLE a write goes first if both wait.

  // TODO 3: Reads: for every beat address, data, and pass it on with ID and last.

  // TODO 4: Writes: for every beat take the data, send AW and W (each until its own ready), wait for the
  //   answer and remember an error. One B at the end.
endmodule
`default_nettype wire
