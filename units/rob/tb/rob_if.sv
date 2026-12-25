// Everything around the ROB in one interface. The driver only says what it wants to dispatch; what the core's
// dispatch stage would hold back (no space, interrupt pending) is held back here. Given.
interface rob_if (input logic clk, input logic rst_n);
  import cpu_pkg::*;
  import ooo_pkg::*;
  logic [1:0] want, dp_valid, dp_done, space; int dp_id [2]; ruop_t dp_u [2]; rob_idx_t tail_idx [2], head_idx; logic empty;
  wb_t wb [4]; br_res_t br; exc_t xc, xc2; logic st_done; rob_idx_t st_rob;
  logic sq_empty, fencei_req, fencei_ack, mret_ok, sret_ok, wfi_ok, sfence_ok, irq_pending; logic [1:0] priv; logic [4:0] irq_cause;
  assign dp_valid[0] = want[0] && space[0] && !irq_pending;
  assign dp_valid[1] = want[1] && dp_valid[0] && space[1];
  xlen_t trap_vector, ret_pc;
  logic [1:0] cm_valid, cm_rd_we, cm_store; logic [5:0] cm_rd [2]; preg_t cm_prd [2], cm_old_prd [2];
  xlen_t cm_pc [2], cm_wdata [2]; logic [31:0] cm_instr [2]; bp_upd_t bp_upd;
  logic flush, trap_valid, trap_irq, do_mret, do_sret, do_sfence; logic [4:0] trap_cause; xlen_t redirect_pc, trap_tval, trap_epc;
endinterface
