// rob: Lab 3.5. The ports are the ones on the lab page; everything inside is yours.
module rob
  import cpu_pkg::*, ooo_pkg::*;
(
  input  logic        clk, rst_n,
  input  logic [1:0]  dp_valid,
  input  ruop_t       dp_u [2],
  input  logic [1:0]  dp_done,
  output rob_idx_t    tail_idx [2],
  output logic [1:0]  space,
  output logic        empty,
  output rob_idx_t    head_idx,
  input  wb_t         wb [4],
  input  br_res_t     br,
  input  logic        st_done,
  input  rob_idx_t    st_rob,
  input  exc_t        xc,
  input  logic        sq_empty,
  output logic        cm_valid [2], cm_rd_we [2],
  output logic [4:0]  cm_rd [2],
  output preg_t       cm_prd [2], cm_old_prd [2],
  output logic [1:0]  cm_store,
  output xlen_t       cm_pc [2],
  output logic [31:0] cm_instr [2],
  output xlen_t       cm_wdata [2],
  output bp_upd_t     bp_upd,
  output logic        flush,
  output xlen_t       redirect_pc,
  output logic        exc_valid,
  output logic [4:0]  exc_cause,
  output xlen_t       exc_pc
);
  // TODO
endmodule
