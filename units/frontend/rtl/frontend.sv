// Front end: predicts the next PC, requests 8-byte blocks from instruction memory, cuts the answers into packets
// and buffers them. An out-of-order core looks far ahead, so it must guess past branches without waiting for
// them. Three structures guess: the BTB (is there a taken branch at this PC, and where to), the BHT (does this
// conditional branch go), the RAS (returns). Each cycle looks at two slots: slot 0 at the 8-byte block address,
// slot 1 at +4. Practises: structs in arrays, functions, queues in hardware with wrap-bit pointers, one
// always_ff with priorities. redirect_fix belongs to Phase 7: leave it unused until then.
`default_nettype none
module frontend
  import cpu_pkg::*;
  import ooo_pkg::*;
#(
  parameter xlen_t RESET_PC = 64'h8000_0000
) (
  input  logic        clk,
  input  logic        rst_n,
  // redirect from commit (misprediction, trap, fence.i)
  input  logic        redirect,
  input  xlen_t       redirect_pc,
  input  bpfix_t      redirect_fix,         // Labs 7.2, 7.3: repair of history and return stack
  // predictor update from commit
  input  bp_upd_t     bp_upd,
  // instruction memory: in-order responses, any latency >= 1
  output logic        imem_req_valid,
  input  logic        imem_req_ready,
  output xlen_t       imem_req_addr,        // 8-byte aligned
  input  logic        imem_resp_valid,
  input  logic [63:0] imem_resp_data,
  input  logic        imem_resp_fault,
  input  logic        imem_resp_pf,
  // to decode
  output logic [1:0]  out_valid,            // out_valid[1] only if out_valid[0]
  output fetch_pkt_t  out_pkt [2],
  input  logic [1:0]  out_ready             // decode takes slots in order: 00, 01 or 11
);
  localparam int MAXQ = 4;                  // max in-flight requests

  // TODO 1: Predictor state.
  // - btb: BTB_SETS entries of a struct (valid, 12-bit tag, target, btype). Indexed by pc[7:2], tag =
  //   pc[19:8].
  // - bht: BHT_SIZE 2-bit counters, indexed by pc[2 +: BW]. Put the index into a function bidx(pc, history):
  //   [Phase 7] gshare XORs the history into it, and only this function changes.
  // - ras: RAS_DEPTH return addresses and ras_top_q, the index of the newest one.

  // TODO 2: The fetch PC pc_q, and blk = pc_q with the low 3 bits cleared.

  // TODO 3: Look up both slots, in one always_comb with a loop. For slot s:
  // - its pc is blk + 4s; read the BTB entry; hit = valid and tag equal.
  // - taken = hit, and either not conditional or the counter's top bit is 1.
  // - target = the RAS top for a return, else the BTB's target.
  // - Slot 0 is valid only if pc_q[2] is 0. Slot 1 is not valid if slot 0 is valid and taken. [Phase 7] Also
  //   build the snapshot s_bp per slot: history, hit bit, RAS top. Until then set it to 0.

  // TODO 4: The next fetch PC: the target of the first valid slot that is predicted taken, else blk + 8.
  //   Remember which slot it was.

  // TODO 5: The queue of requests that are on their way: a struct (block address, valid slots, taken slots,
  //   predicted next PC per slot, snapshots), an array of MAXQ, and wrap-bit pointers inf_wp and inf_rp.
  //   Memory answers in order, so a FIFO is enough. drop_q counts answers that belong to an abandoned path.

  // TODO 6: The fetch buffer: FB_DEPTH packets, two wrap-bit pointers, and the count.

  // TODO 7: When may you request? Only if the buffer has room for two packets from every request in flight and
  //   from this one, and the queue is not full, and there is no redirect. imem_req_addr = blk. req_fire = the
  //   handshake. Without this rule an answer could arrive with nowhere to go, because memory does not wait.

  // TODO 8: An answer belongs to the oldest request, rh. Use it unless drop_q says to discard it or a redirect
  //   happens now. Build two fetch_pkt_t: pc, the 32 bits of its slot, prediction, fault flags; is_c = 0.
  //   Valid slots come from rh.

  // TODO 9: Outputs: out_valid[0] when the buffer holds at least one packet, out_valid[1] at least two. n_pop
  //   = 0, 1 or 2 packets taken (decode takes them in order).

  // TODO 10: The BHT index that this cycle's update trains.

  // TODO 11: The sequential block starts: asynchronous reset. pc = RESET_PC, pointers 0, BTB entries
  //   completely 0, counters 1. The next TODOs continue inside this always_ff.
      // TODO 12: Training, from bp_upd (one committed branch per cycle): a taken branch writes its BTB
      //   entry; a conditional one moves its counter up or down with saturation.

      // TODO 13: Every answer advances inf_rp, also a dropped one; that one counts drop_q down.

      // TODO 14: Redirect, with priority over everything below: pc = redirect_pc, empty the buffer, and
      //   drop_q = the requests that are still in flight after this cycle (an answer that arrives right
      //   now is already accounted for). [Phase 7] Restore history and RAS top from redirect_fix.

      // TODO 15: Otherwise, on req_fire: push the request into the queue, pc = next_pc, and update the RAS
      //   for the slots that will run: a predicted call pushes its return address (pc + 4), a return pops.
      //   [Phase 7] Shift the history.

  // TODO 16: Push the valid packets of an answer (0, 1 or 2) into the buffer and advance fb_rp by n_pop. Use a
  //   local variable as the running write pointer.
  //   Syntax: begin logic [3:0] wp; wp = fb_wp; ... wp = wp + 1'b1; ... fb_wp <= wp; end   (blocking for the
  //   local, <= for the register)
endmodule
`default_nettype wire
