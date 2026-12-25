// Fully associative TLB: N entries, compared all at once. One is in the LSU, one in front of instruction memory.
// It also remembers the page of the last failed walk, so the access that asked can see the fault when it tries
// again. Practises: a CAM, round-robin replacement.
`default_nettype none
module tlb
  import cpu_pkg::*;
  import mmu_pkg::*;
#(
  parameter int N = 8
) (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        flush_all,      // SFENCE.VMA or satp write
  input  logic        pipe_flush,     // pipeline flush: forget the remembered fault
  // lookup
  input  xlen_t       va,
  output logic        hit,
  output tlb_e_t      hit_e,
  output logic        fault_hit,      // the last walk for this page faulted
  output logic        fault_af,       // ... with an access fault (else page fault)
  // fill from the walker
  input  ptw_res_t    fill
);

  // TODO 1: The entries e[N] (tlb_e_t), a round-robin pointer, and the remembered fault: valid, access fault
  //   or page fault, page number.

  // TODO 2: The lookup, combinational: an entry hits if it is valid and vpn_match(entry, va[38:12]) is true
  //   (the function handles superpages). fault_hit: the remembered fault is for this page.

  // TODO 3: Fill from the walker: a fault is remembered, a good entry goes to rr. pipe_flush forgets the
  //   fault, flush_all clears all.

endmodule
`default_nettype wire
