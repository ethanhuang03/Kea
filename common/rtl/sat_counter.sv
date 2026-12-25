// Saturating up/down counter. A 2-bit one is a branch predictor entry in Phase 3 (its top bit means "predict
// taken"). Practises: parameters, always_comb with a default, always_ff with asynchronous reset, the _d/_q pair.
`default_nettype none
module sat_counter #(
  parameter int unsigned WIDTH     = 2,
  parameter int unsigned RESET_VAL = 0
) (
  input  logic             clk,
  input  logic             rst_n,
  input  logic             inc,
  input  logic             dec,
  output logic [WIDTH-1:0] count
);

  // TODO 1: Declare the register and its next value, WIDTH bits wide: cnt_q and cnt_d.
  //   Syntax: logic [WIDTH-1:0] a, b;

  // TODO 2: Next state, in an always_comb block.
  // - Start with cnt_d = cnt_q (the default). Without it you infer a latch.
  // - inc alone adds 1, unless the counter is already all ones.
  // - dec alone subtracts 1, unless it is already 0.
  // - Both together, or neither: hold.
  //   Syntax: always_comb begin ... end; '1 means all ones at any width.

  // TODO 3: The register, in an always_ff block: posedge clk or negedge rst_n.
  // - In reset load RESET_VAL, cast to WIDTH bits; otherwise load cnt_d. Use <= here and nowhere else.
  //   Syntax: WIDTH'(RESET_VAL) is a size cast.

  // TODO 4: Drive the output count from the register with an assign.
endmodule
`default_nettype wire
