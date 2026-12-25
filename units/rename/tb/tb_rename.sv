// Bench for rename: a model of the same algorithm in software, and one invariant that catches almost every
// rename bug: every physical register is in exactly one place (free list, speculative map, or old_prd of an
// instruction in flight). Practises: a cycle-based model, a queue of structs as the "ROB", hierarchical access
// to the DUT's state.
module tb_rename;
  import cpu_pkg::*;
  import ooo_pkg::*;
  localparam bit FP = 0;          // Phase 6: a second bench instance with FP = 1, NPR = NUM_FPREGS
  localparam int NPR = NUM_PREGS, P0 = 0;
  localparam int NW = 4, FL = NPR - 32;
  logic clk = 0, rst_n = 0, flush = 0;
  always #5 clk = ~clk;

  // TODO 1: Signals for all ports (checkpoint ports tied to 0, f1, f2, fd and rs3 of the uops 0) and the DUT.

  // TODO 2: The model: arrays m_rmt, m_cmt, m_fl, integer pointers m_rp, m_crp, m_wp, bits m_busy; a queue q
  //   of {rd, we, prd, old} for the instructions in flight; counters.

  // TODO 3: task chk(name, got, expected), and a function that returns a random register number, mostly x1 to
  //   x4, so that dependencies inside a pair are common.

  initial begin
    // TODO 4: Initialise the model like the DUT's reset, all inputs to 0, release reset.

    // TODO 5: Per cycle, at the falling edge: a flush with probability 1/200; two random uops (rd = x0 only
    //   with rd_we = 0); random in_valid; up to two commits from the front of q; wakeups of registers that
    //   are in flight.

      // TODO 6: [Phase 7] Random checkpoints and restores.

      // TODO 7: After #1 compute what the combinational outputs must be, from the model: new registers,
      //   sources, old_prd, the dependencies inside the pair, readiness with this cycle's wakeups, and
      //   can_alloc.

        // TODO 8: Compare the outputs of valid slots. Then choose fire: in order, only what can_alloc
        //   allows, never with a flush.

      // TODO 9: After the rising edge update the model: commits, then either the flush or wakeups and
      //   dispatches.

      // TODO 10: The invariant, on the DUT's own state: count how often each number appears in dut.fl
      //   between the pointers, in dut.rmt, and as old in q. Every count must be 1. After a flush dut.rmt
      //   must equal dut.cmt.
    end

    // TODO 11: Print cycles, dispatches, commits, flushes and dependencies inside a pair, then PASS or FAIL.
endmodule
