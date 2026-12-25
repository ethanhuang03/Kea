// Issue queue: where execution stops following program order. An entry waits until both sources are ready, then
// the oldest ready entry goes.
// - Wakeup: every result's register number is broadcast; each entry compares it with its two sources.
// - Select: among the ready entries the oldest wins, measured as distance from the ROB head.
// - KEEP = 1 (memory queue): an issued entry stays until the LSU releases it or asks for a replay. Practises:
//   per-entry loops, functions that return {found, index}, comparing ages that wrap. sq_v and sq_idx belong to
//   Phase 7.
`default_nettype none
module issue_queue
  import cpu_pkg::*;
  import ooo_pkg::*;
#(
  parameter int DEPTH = 8,
  parameter int NPORT = 1,
  parameter int NWAKE = 4,
  parameter bit KEEP  = 0,
  parameter bit P1_ALU_ONLY = 0          // port 1 takes FU_ALU only (integer queue)
) (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       flush,
  input  rob_idx_t   rob_head,
  input  logic       sq_v,               // Lab 7.3: squash entries younger than sq_idx (no inserts this cycle)
  input  rob_idx_t   sq_idx,
  // insert
  input  logic [1:0] ins_valid,
  input  ruop_t      ins_u   [2],
  input  logic       ins_rdy1 [2],
  input  logic       ins_rdy2 [2],
  output logic [1:0] ins_space,          // [0]: room for one, [1]: room for two
  // wakeup
  input  logic       wk_valid [NWAKE],
  input  preg_t      wk_preg  [NWAKE],
  // select
  input  logic       port_en  [NPORT],   // port can accept this cycle
  output logic       iss_valid [NPORT],
  output ruop_t      iss_u     [NPORT],
  output logic [$clog2(DEPTH)-1:0] iss_slot [NPORT],
  // KEEP mode: release (done with the queue) or replay (retry later), by slot; two of each
  input  logic       rel_valid [2],
  input  logic [$clog2(DEPTH)-1:0] rel_slot [2],
  input  logic       rpl_valid [2],
  input  logic [$clog2(DEPTH)-1:0] rpl_slot [2],
  // extra readiness condition from outside, per slot (e.g. load ordering); 1 = may issue
  input  logic [DEPTH-1:0] ext_ok,
  output ruop_t      ent_u [DEPTH],      // entries visible to the outside
  output logic [DEPTH-1:0] ent_valid
);

  // TODO 1: State per entry: v_q (valid), iss_q (issued, only for KEEP), r1_q and r2_q (source ready), and the
  //   uop e_q. ent_u and ent_valid show them to the outside.

  // TODO 2: Find the first two free entries fs0 and fs1. ins_space[0]: at least one is free, [1]: two.

  // TODO 3: function hit(p): one of the wakeup ports broadcasts p.

  // TODO 4: ready[i]: valid, not issued, both sources ready, and ext_ok[i]. It uses the registered bits, so a
  //   wakeup in this cycle makes an entry ready in the next.

  // TODO 5: function oldest(candidates) returns {found, slot}. age = rob_idx - rob_head in 5 bits: the
  //   subtraction wraps exactly as the ROB does, so a smaller age is always older.

  // TODO 6: Select, port by port: port 0 takes the oldest candidate, port 1 the oldest of the rest. With
  //   P1_ALU_ONLY port 1 considers only FU_ALU. An entry counts as issued only if port_en is high for its
  //   port.

  // TODO 7: The sequential block. Reset clears everything; flush clears v_q and iss_q. The next TODOs continue
  //   inside this always_ff.

    // TODO 8: Per cycle: matching wakeups set r1_q and r2_q; an issued entry is freed (or with KEEP marked
    //   issued); release frees an entry; replay clears its issued mark.

  // TODO 9: Insert up to two uops with the readiness that rename reported. Slot 1 uses fs1 only if slot 0
  //   inserts too. [Phase 7] sq_v: drop all entries younger than sq_idx (function younger in ooo_pkg). Think
  //   about it: a wakeup in the insert cycle is already included in ins_rdy, so nothing is lost.
endmodule
`default_nettype wire
