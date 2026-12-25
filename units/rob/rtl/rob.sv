// Reorder buffer: instructions finish in any order, but leave here in program order, up to two per cycle.
// Because architectural state changes only at the head, a wrong branch or an exception is undone by simply
// emptying everything. Entry life: dispatched at the tail -> marked complete by a result port -> committed at
// the head. Write the trap and interrupt parts now as well: in Phase 3 only the bench drives them, in Phase 5
// the CSR unit does. [Phase 6] fflags. [Phase 7] sq_v (squash), early branches, predictor repair. Until then
// drive those outputs with 0. Practises: a wide packed struct in an array, one big commit decision in
// always_comb, wrap-bit pointers.
`default_nettype none
module rob
  import cpu_pkg::*;
  import ooo_pkg::*;
#(
  parameter int NWB = 4,
  parameter xlen_t RESET_PC = 64'h8000_0000
) (
  input  logic       clk,
  input  logic       rst_n,
  // dispatch
  input  logic [1:0] dp_valid,          // slots dispatched this cycle (in order)
  input  ruop_t      dp_u [2],
  input  logic [1:0] dp_done,           // complete at dispatch (FU_SYS, exceptions)
  output rob_idx_t   tail_idx [2],      // indices the two slots would get
  output logic [1:0] space,             // [0] room for one, [1] room for two
  output logic       empty,
  output rob_idx_t   head_idx,
  // completion
  input  wb_t        wb [NWB],
  input  br_res_t    br,
  input  logic       st_done,           // store address/data written into the SQ
  input  rob_idx_t   st_rob,
  input  exc_t       xc,                // exception found during execution (LSU)
  input  exc_t       xc2,               // exception found during execution (CSR access, port 0)
  // memory state needed by special commits
  input  logic       sq_empty,
  output logic       fencei_req,        // FENCE.I at the head, stores drained: clean D$, invalidate I$
  input  logic       fencei_ack,
  // commit outputs
  output logic [1:0] cm_valid,
  output logic [1:0] cm_rd_we,
  output logic [5:0] cm_rd [2],         // [5]: an f register
  output fpu_pkg::fflags_t cm_fflags,   // Lab 6: flags raised by what commits now
  output logic       cm_fpdirty,        // FP state changes: mstatus.FS becomes dirty
  output preg_t      cm_prd [2],
  output preg_t      cm_old_prd [2],
  output logic [1:0] cm_store,
  output xlen_t      cm_pc [2],
  output logic [31:0] cm_instr [2],
  output xlen_t      cm_wdata [2],      // simulation trace only
  output bp_upd_t    bp_upd,
  // early recovery (Lab 7.3): drop everything younger than sq_idx (never with a dispatch)
  input  logic       sq_v,
  input  rob_idx_t   sq_idx,
  output bpfix_t     bp_fix,            // predictor repair for a flush caused by a branch
  output logic       cm_cond, cm_misp,  // events: conditional branch / mispredicted branch commits
  output logic       flush,
  output xlen_t      redirect_pc,
  // privileged state from the CSR unit
  input  logic [1:0] priv,
  input  logic       mret_ok, sret_ok, wfi_ok, sfence_ok,
  input  logic       irq_pending,
  input  logic [4:0] irq_cause,
  input  xlen_t      trap_vector,
  input  xlen_t      ret_pc,
  // requests to the CSR unit (applied at the end of this cycle)
  output logic       trap_valid,
  output logic       trap_irq,
  output logic [4:0] trap_cause,
  output xlen_t      trap_tval,
  output xlen_t      trap_epc,
  output logic       do_mret,
  output logic       do_sret,
  output logic       do_sfence
);
  localparam int RW = $clog2(ROB_DEPTH);

  // TODO 1: The entry struct ent_t: complete, pc, fu, sys, rd, rd_we, fd, prd, old_prd, exc, exc_cause, xtval
  //   (the trap value came from an execution unit), btype, is_cond, mispredict, taken, target, is_c. [Phase 6]
  //   fl. [Phase 7] early, bp.

  // TODO 2: The storage: e[ROB_DEPTH], and two arrays kept apart because only the trace and traps read them:
  //   wdat (result or trap value) and inst (instruction bits). Pointers hd_q and tl_q with one wrap bit.
  // - cnt, empty, head_idx. space[0]: room for one more, space[1]: for two.
  // - tail_idx[0] is the tail; tail_idx[1] is one further if slot 0 dispatches.
  //   Watch out: compare cnt + 2 in int, not in RW bits.

  // TODO 3: The two oldest entries: indices h0 and h1, entries e0 and e1.

  // TODO 4: The trap value sources: x_instr = inst[h0] for illegal instructions, x_tval = wdat[h0].

  // ------------------------------------------------ commit decision

  // TODO 5: The signals of the commit decision: c0, c1 (slot commits), flush_after0, flush_after1, rpc
  //   (redirect PC). And a function seq(entry): the address after it, pc + 4. [Phase 7] pc + 2 if is_c. cnpc
  //   is the PC of the next instruction that will commit; an interrupt returns there.

  // TODO 6: The commit decision, one always_comb. Give every output a default first. Then the cases in this
  //   order:
  // - ROB empty: with irq_pending take the interrupt (trap_valid, trap_irq, trap_cause = irq_cause, trap_epc =
  //   cnpc). The core stops dispatch while one is pending, so the ROB always runs empty.
  // - Head complete with exc: trap_cause from the entry. trap_tval = the instruction for cause 2, x_tval if
  //   xtval, else the PC.

      // TODO 7: Head is FU_SYS (same always_comb). Look at sys:
      // - FENCE commits when sq_empty. FENCEI needs sq_empty and fencei_ack, then flushes to pc + 4.
      // - ECALL traps with cause 8 + priv, EBREAK with 3 and tval = pc.
      // - MRET and SRET: if allowed commit, set do_mret or do_sret, flush to ret_pc. WFI: commits if
      //   allowed.
      // - SFENCE: if allowed wait for sq_empty, then commit, do_sfence, flush to pc + 4.
      // - Whatever is not allowed, and default: illegal instruction, cause 2, tval = the instruction.

    // TODO 8: FU_CSR commits and always flushes to pc + 4 (what follows must see the new CSR state). Any
    //   other complete head commits; if it was mispredicted it flushes to its target.

  // TODO 9: Slot 1 may commit too if slot 0 commits without a flush, cnt >= 2, the entry is complete, has no
  //   exception, is not FU_SYS or FU_CSR, and not both are branches (there is one predictor update port). Its
  //   misprediction flushes as well. Last: a trap redirects to trap_vector. End of the always_comb.

  // TODO 10: Drive the simple outputs.
  // - fencei_req: the head is a complete FENCEI and the store queue is empty. flush: either flush_after or a
  //   trap.
  // - cm_valid, cm_rd_we (only for slots that commit), cm_rd = {fd, rd}, cm_prd, cm_old_prd, cm_store, and the
  //   trace: cm_pc, cm_instr, cm_wdata. [Phase 6] cm_fflags is the OR of the committing entries' flags,
  //   cm_fpdirty.

  // TODO 11: bp_upd: at most one branch commits per cycle. Its pc, taken, target, btype and is_cond train the
  //   predictor. [Phase 7] ghr, and no update for a branch that recovered early.

  // TODO 12: [Phase 7] bp_fix tells the front end how to repair history and RAS; cm_cond and cm_misp count
  //   events. Drive 0 until then.

  // TODO 13: The register cnpc: RESET_PC at reset; after a trap trap_vector; after MRET or SRET ret_pc; else
  //   the address after the last instruction that committed (a branch: its target). dp_seq[s] is the address
  //   after each dispatching instruction.

  // TODO 14: The entries. A flush and a reset only clear the pointers. Otherwise, in one always_ff: the head
  //   advances by the number of commits; each valid wb port marks its entry complete. The next TODOs continue
  //   inside this always_ff.

      // TODO 15: More completions: br stores mispredict, taken and target; st_done marks a store complete;
      //   xc and xc2 mark an entry complete with exc, cause and xtval.

  // TODO 16: Dispatch: write the entry of each valid slot. is_cond: a branch that is neither JAL nor JALR. A
  //   subtle one: an instruction that is no branch but was predicted taken (a stale BTB entry) gets mispredict
  //   = 1 and target = dp_seq, so it repairs the fetch path at commit. The tail advances by the number of
  //   dispatched slots.
  //   Syntax: e[i] <= '{complete: ..., pc: ..., default: '0};

  // TODO 17: The arrays wdat and inst: result data and trap values go into wdat, the instruction word into
  //   inst at dispatch.
endmodule
`default_nettype wire
