// AXI4 crossbar: NM masters, NS slaves, reads and writes independent. One write at a time; up to NRD reads if
// they go to the same slave (NRD = 1 until Phase 7). An address that no slave owns gets a DECERR answer from
// inside. The grant is stored in a register, so a slave never sees AxVALID fall before the handshake. Practises:
// arrays of struct ports, routing in always_comb with defaults, two independent state machines.
`default_nettype none
module axi_xbar
  import axi_pkg::*;
#(
  parameter int NM = 2,
  parameter int NS = 2,
  parameter int NRD = 1,
  parameter logic [NS-1:0][31:0] BASE = '0,
  parameter logic [NS-1:0][31:0] MASK = '0      // slave s matches when (addr & MASK[s]) == BASE[s]
) (
  input  logic      clk,
  input  logic      rst_n,
  input  axi_req_t  m_req  [NM],
  output axi_resp_t m_resp [NM],
  output axi_req_t  s_req  [NS],
  input  axi_resp_t s_resp [NS]
);

  // TODO 1: Index widths MW and SW (one value more than NS: the error responder). function decode(address):
  //   the first slave s with (a & MASK[s]) == BASE[s], else NS.

  // TODO 2: State of the read side: ar_act (an address is waiting for its handshake), its master rm and slave
  //   rsl; a small queue q_m of the masters whose reads were accepted, with pointers and count; the
  //   round-robin priority; the beat counter and ID of the error answer.

  // TODO 3: State of the write side: an enum W_IDLE, W_AW, W_DATA, W_RESP; master, slave, priority; two flags
  //   for "AW done" and "last W done".

  // TODO 4: function pick(requests, priority): round robin, returns {found, master}. Collect the ar_valid and
  //   aw_valid bits in vectors.

  // TODO 5: Routing, reads, one always_comb. First all outputs to 0. The granted AR goes to its slave and AR
  //   ready comes back. The master of the oldest accepted read gets R. For the error slave: answer yourself,
  //   with the right number of beats and last at the end.
  //   Syntax: for (int m = 0; m < NM; m++) m_resp[m] = '0;

  // TODO 6: Routing, writes: AW while in W_AW; W in W_AW and W_DATA until the last beat; B in W_RESP. The
  //   error slave accepts everything and answers DECERR.

  // TODO 7: The read registers: grant a new address if none is active and there is room; on the AR handshake
  //   push the master into the queue; on the last R beat pop it.

  // TODO 8: The write machine. AW and W are separate channels: W may finish before AW does, so wait for both
  //   before W_RESP.
endmodule
`default_nettype wire
