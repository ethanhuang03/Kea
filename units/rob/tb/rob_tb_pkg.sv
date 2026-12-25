// ROB UVM environment. Idea: an item is one instruction that carries its own fate (when it completes, on which
// port, what goes wrong). The dispatch driver sends items in order, the responder completes them out of order,
// and one model checks every cycle. This is the main UVM lab: item with constraints, two active components,
// monitor, model, coverage, sequences, factory overrides. Class headers, macros and constructors are given.
package rob_tb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import cpu_pkg::*;
  import ooo_pkg::*;
  typedef virtual rob_if rob_vif_t;
  typedef enum {K_ALU, K_BR, K_JAL, K_LD, K_ST, K_AMO, K_MD, K_CSR, K_SYS, K_EXC} kind_e;

  // ------------------------------------------------------------------ item
  class rob_txn extends uvm_sequence_item;
    `uvm_object_utils(rob_txn)

    // TODO 1: The random fields: kind (kind_e), gap (idle cycles before it is offered), lat (cycles from
    //   dispatch to completion), mis and taken (branches), fault (load, AMO, CSR), btb_alias, rd_we, sys (4
    //   bits), ifault. And the plain ones: r (ruop_t), data, target, done0 (complete at dispatch), idx, left
    //   (countdown).

    // TODO 2: Constraints. kind: about 45% ALU, 20% branches, 10% stores, 8% system, a few of the others.
    //   gap: 0 in 8 of 10, else 1 to 3. lat: mostly 1 to 3, sometimes up to 12, rarely up to 40. mis 1 in 6,
    //   fault 1 in 12, btb_alias 1 in 40. sys in 1 to 9.

    function new(string name = "rob_txn"); super.new(name); endfunction

    // TODO 3: post_randomize builds r from the fields: random word-aligned pc, random instr, rd, prd,
    //   old_prd; pred_npc = pc + 4; then fu and its details by kind. K_EXC is an ALU operation with exc = 1
    //   and cause 12 or 2. done0 for K_SYS and K_EXC. An alias gets a pred_npc that is not pc + 4.

    // TODO 4: convert2string: kind, pc, ROB index, latency, mis and fault.
    //   Syntax: kind.name() gives the enum's text
  endclass
  typedef uvm_sequencer #(rob_txn) rob_sequencer;

  class rob_cfg extends uvm_object;
    `uvm_object_utils(rob_cfg)

    // TODO 5: The knobs: vif, irq_every (mean cycles between interrupts, 500, 0 = none), ok_pct = 75,
    //   sq_empty_pct = 66, and book, an associative array from an instruction number to its item, shared by
    //   driver and responder.

    function new(string name = "rob_cfg"); super.new(name); endfunction
  endclass

  // ------------------------------------------------------------------ dispatch driver: in order, up to two per cycle
  class rob_dp_driver extends uvm_driver #(rob_txn);
    `uvm_component_utils(rob_dp_driver)

    // TODO 6: cfg and the running instruction number next_id.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 7: run_phase: a driver that offers two items per cycle, so it must hold two at once. After reset,
    //   every clock:
    // - Remove from your local queue the items that dp_valid accepted.
    // - Refill it to two with try_next_item and item_done at once. Give each a number and enter it into
    //   cfg.book.
    // - Count down the gap of the first item that has one. Then drive want, dp_u, dp_done and dp_id for both
    //   slots.
  endclass

  // ------------------------------------------------------------------ responder: completes in fate order, one result per port and cycle
  class rob_responder extends uvm_component;
    `uvm_component_utils(rob_responder)

    // TODO 8: cfg and two counters: completions, and completions ahead of an older instruction.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 9: run_phase, the out-of-order part. Keep a queue of accepted items. Every clock:
    // - For each accepted slot take the item out of cfg.book, note its ROB index, start its countdown (not
    //   if done0).
    // - On flush throw the queue away. Then set all result signals to idle (quiet).
    // - Decrement all countdowns. Every item at 0 completes if its port is free in this cycle: stores on
    //   st_done; branches on wb[0] plus br; faulting loads and AMOs on xc (cause 4); faulting CSR on xc2
    //   (cause 2, uses wb[0]'s slot); all others on wb[1] to wb[3].

    // TODO 10: function quiet: all result signals of the interface to 0.
  endclass

  // ------------------------------------------------------------------ the rest of the machine: store queue, CSR unit, interrupts
  class rob_ambient extends uvm_component;
    `uvm_component_utils(rob_ambient)

    // TODO 11: cfg.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 12: function ok(): 1 in ok_pct percent. run_phase, the rest of the machine: every clock new
    //   random values for sq_empty, fencei_ack, priv, the four permission bits, trap_vector and ret_pc.
    //   Raise irq_pending now and then with a random cause; lower it when the ROB has taken the interrupt
    //   (trap_valid and trap_irq).
  endclass

  // ------------------------------------------------------------------ monitor: one object per clock with all the pins
  class rob_obs extends uvm_sequence_item;
    `uvm_object_utils(rob_obs)

    // TODO 13: One field for every signal of the interface that the model needs. This is dull, but it keeps
    //   the model free of pins.

    function new(string name = "rob_obs"); super.new(name); endfunction
  endclass
  class rob_monitor extends uvm_monitor;
    `uvm_component_utils(rob_monitor)

    // TODO 14: The virtual interface v.
    uvm_analysis_port #(rob_obs) ap;

    function new(string name, uvm_component parent); super.new(name, parent); ap = new("ap", this); endfunction

    // TODO 15: run_phase: at every clock outside reset create a rob_obs, copy all signals, write it.
  endclass

  // ------------------------------------------------------------------ model and scoreboard
  class rob_sb extends uvm_subscriber #(rob_obs);
    `uvm_component_utils(rob_sb)
    // One entry of the model's queue.

    // TODO 16: The model: a queue q of ent_s, npc (next PC to commit), and counters for commits, pairs,
    //   flushes, traps, interrupts.

    // TODO 17: The covergroup: number of commits, fill level (empty, some, almost full, full), which slot
    //   caused a flush, trap causes, interrupt or not, all nine system instructions at the head, and the
    //   head waiting for something. Then the constructor, which creates it.
    //   Syntax: coverpoint slot iff (fl && !tv) { bins slot0 = {0}; bins slot1 = {1}; }
    function new(string name, uvm_component parent); super.new(name, parent); /* create cg here */ endfunction

    // TODO 18: function eq(name, got, expected): `uvm_error on a difference.

    function void write(rob_obs t);

      // TODO 19: write(t) is called once per clock and does everything in zero time. First predict this
      //   cycle. Queue empty: interrupt if pending. The next steps are all inside this function.

      // TODO 20: The head is done and has an exception, or is a system instruction: the same rules as in
      //   the RTL's comments, but written from the specification and not copied from your RTL.

      // TODO 21: CSR, normal instructions, mispredictions, the second commit, and the redirect of a trap.

      // TODO 22: Compare: cm_valid, flush, trap outputs, xRET and SFENCE requests, redirect_pc (only if
      //   there is a flush), fencei_req, space, empty, and for each committing slot pc, instruction, rd,
      //   prd, old_prd, store flag and data.

      // TODO 23: Compare the predictor update (at most one branch), sample the coverage, count.

      // TODO 24: Now the clock edge in the model: new npc; a flush empties the queue; results mark entries
      //   done; committed entries leave.

      // TODO 25: Append what was dispatched. Check that no ROB index is given twice. End of write.
    endfunction

    // TODO 26: check_phase: the queue must be empty at the end and something must have committed.
    //   report_phase: counters and coverage.
  endclass

  // ------------------------------------------------------------------ sequences: same item, different constraints
  class rob_rand_seq extends uvm_sequence #(rob_txn);
    `uvm_object_utils(rob_rand_seq)
    function new(string name = "rob_rand_seq"); super.new(name); endfunction

    // TODO 27: n = 6000 items. A virtual function shape(item, i) randomizes one item; body creates n items
    //   and calls it. The sequences below only override shape.
  endclass
  class rob_full_seq extends rob_rand_seq;                // every 50th is slow and everything behind it is fast: the ROB fills
    `uvm_object_utils(rob_full_seq)
    function new(string name = "rob_full_seq"); super.new(name); endfunction

    // TODO 28: Every 50th item: a load with a latency of 40 to 80. All others fast, without faults. The ROB
    //   fills up behind the slow one.
    //   Syntax: t.randomize() with { kind == K_LD; lat inside {[40:80]}; }
  endclass
  class rob_branch_seq extends rob_rand_seq;              // mostly branches, a third of them wrong
    `uvm_object_utils(rob_branch_seq)
    function new(string name = "rob_branch_seq"); super.new(name); endfunction

    // TODO 29: Mostly branches, a third of them mispredicted. Switch the two default constraints off first.
    //   Syntax: t.c_kind.constraint_mode(0);
  endclass
  class rob_priv_seq extends rob_rand_seq;                // system instructions, faults and fences
    `uvm_object_utils(rob_priv_seq)
    function new(string name = "rob_priv_seq"); super.new(name); endfunction

    // TODO 30: System instructions, faults and fences.
  endclass

  // ------------------------------------------------------------------ env and tests
  class rob_env extends uvm_env;
    `uvm_component_utils(rob_env)

    // TODO 31: Handles: cfg, sqr, drv, rsp, amb, mon, sb.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 32: build_phase: get cfg from the config database, create all six components, hand cfg (or
    //   cfg.vif) to them.

    // TODO 33: connect_phase: driver to sequencer, monitor to scoreboard.
  endclass

  class rob_rand_test extends uvm_test;
    `uvm_component_utils(rob_rand_test)

    // TODO 34: Handles: env and cfg.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 35: An empty virtual function configure(). build_phase: create cfg, get "vif", call configure(),
    //   publish cfg to "env", create env.

    // TODO 36: run_phase: raise the objection, take the item count from +n=, run a rob_rand_seq, then stop
    //   new interrupts, wait 300 clocks so that everything commits, drop the objection.

    // TODO 37: report_phase: completions and how many were out of order; TEST PASSED if there was no error.
  endclass
  class rob_full_test extends rob_rand_test;
    `uvm_component_utils(rob_full_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 38: configure: replace rob_rand_seq by rob_full_seq in the factory.
    //   Syntax: rob_rand_seq::type_id::set_type_override(rob_full_seq::get_type());
  endclass
  class rob_branch_test extends rob_rand_test;
    `uvm_component_utils(rob_branch_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 39: The same with rob_branch_seq.
  endclass
  class rob_priv_test extends rob_rand_test;
    `uvm_component_utils(rob_priv_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 40: The same with rob_priv_seq, and an interrupt every 60 cycles on average.
  endclass
endpackage
