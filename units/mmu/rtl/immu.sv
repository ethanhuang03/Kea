// immu: Lab 5.2. The ports are the ones on the lab page; everything inside is yours.
module immu
  import cpu_pkg::*, mmu_pkg::*;
(
  input  logic        clk, rst_n, flush, tlb_flush,
  input  logic        it_en,
  input  logic [1:0]  priv,
  input  logic        f_req_valid,
  output logic        f_req_ready,
  input  xlen_t       f_req_addr,
  output logic        f_resp_valid,
  output logic [63:0] f_resp_data,
  output logic        f_resp_fault, f_resp_pf,
  output logic        m_req_valid,
  input  logic        m_req_ready,
  output xlen_t       m_req_addr,
  input  logic        m_resp_valid,
  input  logic [63:0] m_resp_data,
  input  logic        m_resp_fault,
  output logic        ptw_req,
  output xlen_t       ptw_va,
  input  ptw_res_t    ptw_res
);
  // TODO
endmodule
