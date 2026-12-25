// Front end for 16- and 32-bit instructions. The ports are those of frontend, but an instruction may start at
// any halfword, so:
// - The BTB is looked up per 8-byte block (32 sets, 2 ways). An entry says at which halfword the branch ENDS,
//   because the block is complete only when that halfword has been fetched.
// - An aligner cuts every block into up to 4 instructions and keeps a half one for the next block.
// - A BTB entry that points into the middle of an instruction is wrong. The aligner finds it, removes it, and
//   fetches again. Practises: a loop with state in always_comb, structs in flight, repairing your own mistakes.
`default_nettype none
module frontend_c
  import cpu_pkg::*;
  import ooo_pkg::*;
#(
  parameter xlen_t RESET_PC = 64'h8000_0000
) (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        redirect,
  input  xlen_t       redirect_pc,
  input  bpfix_t      redirect_fix,
  input  bp_upd_t     bp_upd,
  output logic        imem_req_valid,
  input  logic        imem_req_ready,
  output xlen_t       imem_req_addr,        // 8-byte aligned
  input  logic        imem_resp_valid,
  input  logic [63:0] imem_resp_data,
  input  logic        imem_resp_fault,
  input  logic        imem_resp_pf,
  output logic [1:0]  out_valid,
  output fetch_pkt_t  out_pkt [2],
  input  logic [1:0]  out_ready
);

  // TODO 1: Sizes: 4 requests in flight, a buffer of 16, 32 sets, the counter table.

  // TODO 2: Predictor state: the BTB entry with off (the halfword where the branch ends), the bit rr per set
  //   (way to replace), counters, history, RAS. function bidx(address, history), with the address of the
  //   branch's last halfword.

  // TODO 3: The fetch PC, its block and start halfword; a struct pt_t for a predicted branch point; the
  //   signals of the lookup.

  pt_t        pa, pb;

  // TODO 4: The prediction for one block: match both ways (tag equal, and the branch does not end before the
  //   start). Sort the two so that a ends before b. The first one that is taken wins. Compute the target (RAS
  //   for returns), the next PC, and the history after the block.

  // TODO 5: Requests in flight: block, start, both branch points, taken, where, target, and the predictor
  //   state before the block. The fetch buffer.

  // TODO 6: The aligner's own redirect (fix_v and its PC and state). A request needs room for 4 instructions
  //   per block in flight.

  // TODO 7: The oldest request rh; rsp_use; the half instruction from the block before (c_v, c_hw, c_pc); the
  //   four halfwords.

  // TODO 8: function snap(request, end): the predictor state as seen by the instruction that ends at this
  //   halfword.

  // TODO 9: The aligner, one always_comb: signals and defaults. A faulting block makes one packet with the
  //   fault; if it held a second half, the instruction starts in the block before (instr[0] tells the ROB).

  // TODO 10: The loop over up to 4 instructions. The first one may complete the carried half. Low bits 11: 32
  //   bits long. The last halfword alone starts an instruction that continues in the next block: carry it. If
  //   the predicted end lies inside an instruction, the entry is bad: stop and fetch again from here.
  //   Otherwise make the packet.

  // TODO 11: The outputs to decode, and n_pop, as in frontend.

  // TODO 12: Training: which way holds this branch, or which one is replaced. The counter's index.

  // TODO 13: The sequential block: reset; training of BTB and counters.

      // TODO 14: Answers advance the queue. A redirect, from outside or from the aligner: new PC, drop
      //   what is in flight, repair history and RAS. An internal one keeps the instructions that are
      //   already in the buffer.

      // TODO 15: A new request: queue, PC, history, RAS.

  // TODO 16: The aligned instructions go into the buffer; remember a half one; start the aligner's redirect
  //   and remove the bad entry.
endmodule
`default_nettype wire
