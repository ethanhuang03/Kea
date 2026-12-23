// tlb: Lab 5.2. The ports are the ones on the lab page; everything inside is yours.
module tlb
  import cpu_pkg::*, mmu_pkg::*;
(
  input  logic     clk, rst_n,
  input  logic     flush_all, pipe_flush,
  input  xlen_t    va,
  output logic     hit,
  output tlb_e_t   hit_e,
  output logic     fault_hit, fault_af,
  input  ptw_res_t fill
);
  // TODO
endmodule
