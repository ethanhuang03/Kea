// issue_queue: Lab 3.3. The ports are the ones on the lab page; everything inside is yours.
module issue_queue
  import cpu_pkg::*, ooo_pkg::*;
#(
  parameter int DEPTH = 8, NPORT = 2, NWAKE = 4,
  parameter bit KEEP = 0, P1_ALU_ONLY = 0
) (
  input  logic       clk, rst_n, flush,
  input  rob_idx_t   rob_head,
  input  logic [1:0] ins_valid,
  input  ruop_t      ins_u [2],
  input  logic       ins_rdy1 [2], ins_rdy2 [2],
  output logic [1:0] ins_space,
  input  logic       wk_valid [NWAKE],
  input  preg_t      wk_preg [NWAKE],
  input  logic       port_en [NPORT],
  output logic       iss_valid [NPORT],
  output ruop_t      iss_u [NPORT],
  output logic [$clog2(DEPTH)-1:0] iss_slot [NPORT],
  input  logic       rel_valid, rpl_valid,
  input  logic [$clog2(DEPTH)-1:0] rel_slot, rpl_slot,
  input  logic [DEPTH-1:0] ext_ok
);
  // TODO
endmodule
