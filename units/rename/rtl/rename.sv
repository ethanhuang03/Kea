// rename: Lab 3.2. The ports are the ones on the lab page; everything inside is yours.
module rename
  import cpu_pkg::*, ooo_pkg::*;
#(parameter int NWAKE = 4) (
  input  logic       clk, rst_n, flush,
  input  uop_t       in_u [2],
  input  logic [1:0] in_valid,
  output preg_t      prs1 [2], prs2 [2], prd [2], old_prd [2],
  output logic       rdy1 [2], rdy2 [2],
  output logic [1:0] can_alloc,
  input  logic [1:0] fire,
  input  logic       wk_valid [NWAKE],
  input  preg_t      wk_preg [NWAKE],
  input  logic       cm_valid [2], cm_rd_we [2],
  input  logic [4:0] cm_rd [2],
  input  preg_t      cm_prd [2], cm_old_prd [2]
);
  // TODO
endmodule
