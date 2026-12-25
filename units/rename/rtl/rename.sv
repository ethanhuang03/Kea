// Register renaming: gives every result a fresh physical register, so that only true dependencies are left.
// - rmt: the speculative map, architectural to physical, as of the newest dispatched instruction.
// - cmt: the committed map, as of the oldest instruction still in the ROB.
// - fl: the free list, a circular FIFO. The write pointer advances when a commit frees a register, the read
//   pointer when one is handed out, and a second read pointer fl_crp follows at commit.
// - busy: 1 while a register's value has not been produced yet. A flush copies cmt to rmt and fl_crp to fl_rp:
//   every register that squashed instructions took is free again, at once. [Phase 6] FP = 1 makes the instance
//   for the f registers. [Phase 7] ck_* are checkpoints. Until then prs3 = 0, rdy3 = 1, and ck_* are unused.
//   Practises: arrays of packed values, 2-wide logic with a dependency inside the group, wrap-bit arithmetic.
`default_nettype none
module rename
  import cpu_pkg::*;
  import ooo_pkg::*;
#(
  parameter int NWAKE = 4,
  parameter bit FP    = 0,
  parameter int NPR   = NUM_PREGS
) (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       flush,
  // lookup for the decode pair (combinational)
  input  uop_t       in_u [2],
  input  logic [1:0] in_valid,
  output preg_t      prs1 [2],
  output preg_t      prs2 [2],
  output preg_t      prs3 [2],      // FP only
  output preg_t      prd  [2],
  output preg_t      old_prd [2],
  output logic       rdy1 [2],      // source operand ready (not busy, or woken this cycle)
  output logic       rdy2 [2],
  output logic       rdy3 [2],
  output logic [1:0] can_alloc,     // free registers available for slot 0 / slots 0 and 1
  input  logic [1:0] fire,          // slots actually dispatched this cycle (in order)
  // wakeup broadcasts (clear busy)
  input  logic       wk_valid [NWAKE],
  input  preg_t      wk_preg  [NWAKE],
  // checkpoints: a slot that fires with ck_take saves the map as it is after that slot
  input  logic [1:0] ck_take,
  input  ckid_t      ck_id [2],
  input  logic       ck_restore,       // no slot fires in this cycle
  input  ckid_t      ck_rid,
  // commit
  input  logic [1:0] cm_valid,
  input  logic [1:0] cm_rd_we,
  input  logic [5:0] cm_rd      [2],      // [5]: an f register
  input  preg_t      cm_prd     [2],
  input  preg_t      cm_old_prd [2]
);

  // TODO 1: Sizes and state. FL = NPR - 32 entries, FW = $clog2(FL). rmt[32], cmt[32], fl[FL], three pointers
  //   of FW+1 bits, busy (one bit per register). P0 = the number of this class's register 0 (0 here; NUM_PREGS
  //   for the FP instance).

  // TODO 2: Which operands and commits concern this instance: us1[s] = slot s uses rs1 and rs1 is of this
  //   class (in_u[s].f1 == FP); the same for us2 and, only for FP, us3. cwe[c] = commit c writes a register of
  //   this class (cm_rd[c][5] == FP).

  // TODO 3: n_free = fl_wp - fl_rp. need0 and need1: the slot is valid and writes a register of this class.
  //   can_alloc[0]: one register is enough or none is needed. can_alloc[1]: enough for both together.

  // TODO 4: The registers on offer: the head of the free list for slot 0. Slot 1 gets the second entry only if
  //   slot 0 needs one.

  // TODO 5: function woken(p): some wakeup port broadcasts p in this cycle. Pass the arrays as arguments, so
  //   that always_comb sees them.

  // TODO 6: The lookup, in one always_comb.
  // - Per slot: prs1 = rmt[rs1] if used, else 0. The same for prs2 and prs3. old_prd = rmt[rd]. prd = the new
  //   register, or 0.
  // - Then the case that makes renaming 2 wide: if slot 0 writes the register that slot 1 reads, slot 1 must
  //   get prd[0], not the map's old answer. The same for old_prd[1] when both write the same rd.

  // TODO 7: Readiness, same always_comb: a source is ready if its busy bit is 0 or it is woken in this very
  //   cycle. A slot 1 source that comes from slot 0 is never ready.

  // TODO 8: [Phase 7] Checkpoints: per branch a copy of rmt and fl_rp as they are after its slot. Leave empty
  //   for now.

  // TODO 9: The sequential block. Reset: rmt[i] = cmt[i] = P0 + i, the free list holds P0 + 32 and up, read
  //   pointers 0, write pointer = FL, nothing busy. The next TODOs continue inside this always_ff.

      // TODO 10: Commit, up to two per cycle in order: cmt[rd] = prd, the old mapping goes into the free
      //   list, and both fl_wp and fl_crp advance. Use local pointers, because two commits need two
      //   entries. If both write the same rd, slot 1 must win.

      // TODO 11: Flush: rmt = cmt including this cycle's commits, fl_rp = the new fl_crp, busy = 0.

  // TODO 12: No flush: wakeups clear busy bits, then dispatched slots (fire) write rmt, set busy and advance
  //   fl_rp. The order matters when a register is freed and taken again. [Phase 7] ck_restore overrides rmt
  //   and fl_rp.

`ifndef SYNTHESIS

  // TODO 13: Two assertions: n_free never exceeds FL, and fl_rp is never more than FL ahead of fl_crp.
  //   Syntax: cast before comparing: (FW+1)'(fl_rp - fl_crp) <= FL, or the subtraction is done in 32 bits and
  //   never wraps.

`endif
endmodule
`default_nettype wire
