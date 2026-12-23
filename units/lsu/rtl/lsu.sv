// lsu: Lab 3.6. The ports are the ones on the lab page; everything inside is yours.
module lsu
  import cpu_pkg::*, ooo_pkg::*;
(
  input  logic        clk, rst_n, flush,
  input  rob_idx_t    rob_head,
  input  logic [1:0]  sq_alloc,
  output sq_ptr_t     sq_tail_ptr [2],
  output logic [1:0]  sq_space,
  output logic        sq_empty,
  input  logic [1:0]  cm_store,
  input  logic        in_valid,
  input  ruop_t       in_u,
  input  xlen_t       in_a, in_b,
  input  logic [2:0]  in_slot,
  output logic        rel_valid, rpl_valid,
  output logic [2:0]  rel_slot, rpl_slot,
  output logic        st_done,
  output rob_idx_t    st_rob,
  output exc_t        xc,
  output wb_t         wb,
  output logic        dm_req_valid,
  input  logic        dm_req_ready,
  output logic        dm_req_we,
  output xlen_t       dm_req_addr,
  output logic [63:0] dm_req_wdata,
  output logic [7:0]  dm_req_wstrb,
  output logic [1:0]  dm_req_size,
  input  logic        dm_resp_valid,
  input  logic [63:0] dm_resp_data
);
  // TODO
endmodule
