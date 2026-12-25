// A second kind of issue queue, for floating point. Two differences to your first one:
// - An age matrix instead of comparing ROB indices: older_q[i][j] = 1 if entry j is older than entry i. Select
//   then needs no subtractors.
// - The payload is a word of PW bits that the queue does not look into, and there is a third source. Practises:
//   one-hot logic, a matrix of bits, $bits() of a struct as a parameter.
`default_nettype none
module issue_queue_am
  import cpu_pkg::*;
  import ooo_pkg::*;
#(
  parameter int DEPTH = 8,
  parameter int NPORT = 1,
  parameter int NWAKE = 4,
  parameter int PW    = 32,
  parameter bit KEEP  = 0,
  parameter bit P1_ALU_ONLY = 0,
  parameter bit SRC3  = 0                // a third source (Lab 6); otherwise tie ins_rdy3 to 1
) (
  input  logic          clk,
  input  logic          rst_n,
  input  logic          flush,
  input  rob_idx_t      rob_head,
  input  logic          sq_v,              // Lab 7.3: squash entries younger than sq_idx (no inserts this cycle)
  input  rob_idx_t      sq_idx,
  input  logic [1:0]    ins_valid,
  input  logic [PW-1:0] ins_pay  [2],
  input  rob_idx_t      ins_rob  [2],
  input  preg_t         ins_prs1 [2],
  input  preg_t         ins_prs2 [2],
  input  preg_t         ins_prs3 [2],
  input  logic          ins_alu  [2],      // may use port 1
  input  logic          ins_rdy1 [2],
  input  logic          ins_rdy2 [2],
  input  logic          ins_rdy3 [2],
  output logic [1:0]    ins_space,
  input  logic          wk_valid [NWAKE],
  input  preg_t         wk_preg  [NWAKE],
  input  logic          port_en  [NPORT],
  output logic          iss_valid [NPORT],
  output logic [PW-1:0] iss_pay   [NPORT],
  output logic [$clog2(DEPTH)-1:0] iss_slot [NPORT],
  input  logic          rel_valid [2],
  input  logic [$clog2(DEPTH)-1:0] rel_slot [2],
  input  logic          rpl_valid [2],
  input  logic [$clog2(DEPTH)-1:0] rpl_slot [2]
);

  // TODO 1: State per entry: valid, issued, three ready bits, "may use port 1"; tags p1 to p3, payload, ROB
  //   index (for squashing only), and the matrix older_q[DEPTH].

  // TODO 2: The lowest free slot, one-hot, without a loop: free & (~free + 1). The second lowest the same way.
  //   ins_space, and the write masks w0 and w1 for the two inputs.

  // TODO 3: Select, per port: an entry wins if it is a candidate and no candidate is older: (c & older_q[i])
  //   == 0. The payload is an OR over all granted entries, because at most one is granted.

  // TODO 4: function hit(tag). The valid and issued bits: grants, release and replay (KEEP), inserts, squash.

  // TODO 5: Payload, tags, ready bits, ages: they need no reset. A new entry sees everything that is there as
  //   older, also slot 0 of the same pair. All other entries clear the newcomers' columns: they are younger.
endmodule
`default_nettype wire
