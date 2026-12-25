// Page table walker for Sv39: up to three memory reads turn a virtual page into a TLB entry. Data TLB first,
// then instruction TLB. Practises: a small state machine with a loop over levels, dropping answers of killed
// requests.
`default_nettype none
module ptw
  import cpu_pkg::*;
  import mmu_pkg::*;
(
  input  logic        clk,
  input  logic        rst_n,
  input  logic        kill,             // pipeline flush: abandon the walk (its response is dropped)
  input  logic        kill_i,           // early branch recovery: abandon an instruction walk only
  input  xlen_t       satp,
  // requests
  input  logic [1:0]  req_valid,
  input  xlen_t       req_va [2],
  output logic [1:0]  req_ready,
  // results (one cycle pulse, to the requester that asked)
  output ptw_res_t    res [2],
  // memory read port
  output logic        mem_req_valid,
  input  logic        mem_req_ready,
  output xlen_t       mem_req_addr,
  input  logic        mem_resp_valid,
  input  logic [63:0] mem_resp_data
);

  // TODO 1: The states W_IDLE, W_REQ, W_WAIT; who asked, the address, the level (2, 1, 0), the PTE address,
  //   and drop (the answer on its way belongs to a killed walk). req_ready: the data side has priority. The
  //   memory request.

  // TODO 2: function vpn_i(va, level): the 9 bits that index this level. Then the fields of the PTE in the
  //   answer: V 0, R 1, W 2, X 3; it is a leaf if R or X; reserved bits 63:54; a superpage whose low PPN bits
  //   are not 0 is misaligned.

  // TODO 3: The TLB entry that a leaf makes: permissions, u, g, a, d, ppn = pte[53:10], level, vpn.

  // TODO 4: The sequential block: reset, results are one-cycle pulses, drop ends with the next answer. kill
  //   stops any walk, kill_i only one for the instruction side. If a read is on its way, set drop.

        // TODO 5: W_IDLE: take a request, start at the root (satp[43:0] is the page number). Not
        //   canonical: page fault at once. W_REQ: a PTE address outside DRAM is an access fault; else
        //   wait until the read is accepted.

  // TODO 6: W_WAIT, check the PTE in this order: not valid, W without R, reserved bits: page fault. A leaf:
  //   done (page fault if misaligned). A pointer at level 0 or with D, A or U set: page fault. Otherwise go
  //   down one level.
endmodule
`default_nettype wire
