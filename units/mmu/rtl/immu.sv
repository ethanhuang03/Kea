// Translation between the front end and instruction memory. The front end expects its answers in order, so a
// fault must wait until all earlier requests have been answered. Practises: a pass-through with backpressure,
// injecting an answer into a stream.
`default_nettype none
module immu
  import cpu_pkg::*;
  import mmu_pkg::*;
(
  input  logic        clk,
  input  logic        rst_n,
  input  logic        flush,
  input  logic        it_en,            // satp.MODE = Sv39 and priv below M
  input  logic [1:0]  priv,
  input  logic        tlb_flush,
  // from the front end
  input  logic        f_req_valid,
  output logic        f_req_ready,
  input  xlen_t       f_req_addr,
  output logic        f_resp_valid,
  output logic [63:0] f_resp_data,
  output logic        f_resp_fault,
  output logic        f_resp_pf,        // page fault (else access fault)
  // to instruction memory
  output logic        m_req_valid,
  input  logic        m_req_ready,
  output xlen_t       m_req_addr,
  input  logic        m_resp_valid,
  input  logic [63:0] m_resp_data,
  input  logic        m_resp_fault,
  // walker
  output logic        ptw_req,
  output xlen_t       ptw_va,
  input  ptw_res_t    ptw_res
);

  // TODO 1: The TLB instance (8 entries), n_out (requests that wait for an answer), inj and inj_pf (answer
  //   with a fault in this cycle).

  // TODO 2: With translation on: fault if not canonical, no permission for ACC_FETCH, or a remembered fault.
  //   Otherwise miss if no hit.

  // TODO 3: Requests go through on a hit. A faulting request is accepted only when nothing is outstanding. A
  //   miss asks the walker and holds the request. Answers: from memory, or injected.

  // TODO 4: The registers: n_out up and down, inj one cycle after a faulting request was accepted.

endmodule
`default_nettype wire
