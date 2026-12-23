// ptw: Lab 5.2. The ports are the ones on the lab page; everything inside is yours.
module ptw
  import cpu_pkg::*, mmu_pkg::*;
(
  input  logic        clk, rst_n, kill,
  input  xlen_t       satp,
  input  logic [1:0]  req_valid,       // 0: ITLB, 1: DTLB (wins)
  input  xlen_t       req_va [2],
  output logic [1:0]  req_ready,
  output ptw_res_t    res [2],
  output logic        mem_req_valid,
  input  logic        mem_req_ready,
  output xlen_t       mem_req_addr,
  input  logic        mem_resp_valid,
  input  logic [63:0] mem_resp_data
);
  // TODO
endmodule
