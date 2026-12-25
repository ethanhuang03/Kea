// The environment around the FIFO (and later the skid buffer): scoreboard, coverage, env, five tests. Practises:
// analysis FIFOs, a queue model, covergroups with cross and ignore_bins, config_db, overriding virtual methods.
package fifo_tb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import vr_pkg::*;

  typedef virtual fifo_side_if fifo_side_vif_t;

  // ---------------------------------------------------------------- scoreboard
  // Cycle-ordered model: at each clock edge, outputs pop first, then flush clears
  // everything (and discards that cycle's pushes), otherwise pushes append.
  class fifo_sb extends uvm_scoreboard;
    `uvm_component_utils(fifo_sb)

    // TODO 1: Fields: two uvm_tlm_analysis_fifo #(vr_item), in_f and out_f; the side interface handle; a
    //   queue expected of vr_item; counters n_match and n_flushed.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 2: build_phase: construct both analysis FIFOs, get "side" from the config database.

    // TODO 3: run_phase, the model. Once per clock, at the falling edge (then both monitors have delivered
    //   this edge's items):
    // - First every output item: pop the front of expected and compare. An empty queue here means an
    //   unexpected output.
    // - Then, if flush was high at this edge: throw away expected and this edge's inputs. Otherwise append
    //   the inputs.
    // - Last: the size of the queue must equal the DUT's count.
    //   Syntax: while (out_f.try_get(it)) ...   if (!it.compare(exp)) `uvm_error("SB", $sformatf(...))

    // TODO 4: check_phase: leftovers are an error, and so is n_match = 0 (a scoreboard that saw nothing).
    //   report_phase: print both counters.
  endclass

  // ---------------------------------------------------------------- coverage
  class fifo_cov extends uvm_component;
    `uvm_component_utils(fifo_cov)

    // TODO 5: Fields: side, depth, and stall (length of the current stall).

    // level: 0 empty, 1 partly full, 2 full (computed by the caller, so bins are constant for any depth)

    // TODO 6: Two covergroups with their own sample function.
    // - cg(lvl, push, pop, fl): coverpoints for the level (0 empty, 1 in between, 2 full) and for {push,
    //   pop}, their cross without the impossible pairs (pop when empty, push when full), and the level
    //   during a flush.
    // - stall_cg(len): stall lengths 1, 2 to 5, more.
    //   Syntax: covergroup cg with function sample(int unsigned lvl, bit push, ...);   ignore_bins b =
    //   binsof(cp) intersect {1};

    function new(string name, uvm_component parent);
      super.new(name, parent);

      // TODO 7: In the constructor: get "depth" from the config database (default 8), then construct both
      //   covergroups. A covergroup can only be constructed in new().
    endfunction

    // TODO 8: build_phase: get "side". run_phase: at every clock outside reset sample cg with last edge's
    //   values; count cycles with valid and without ready, and sample stall_cg when such a stall ends.

    // TODO 9: report_phase: print both coverage numbers.
    //   Syntax: cg.get_coverage()
  endclass

  // ---------------------------------------------------------------- env
  class fifo_env extends uvm_env;
    `uvm_component_utils(fifo_env)

    // TODO 10: Handles: in_agt, out_agt, sb, cov.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 11: build_phase creates the four with the factory. connect_phase connects both monitors' ports to
    //   the scoreboard's FIFOs.
    //   Syntax: in_agt.mon.ap.connect(sb.in_f.analysis_export);
  endclass

  // ---------------------------------------------------------------- tests
  class fifo_base_test extends uvm_test;
    `uvm_component_utils(fifo_base_test)

    // TODO 12: Fields: env, two vr_agent_cfg (in_cfg, out_cfg), side, and the knobs n_items = 20 and
    //   max_delay = 10.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual function void configure();  endfunction   // tests override knobs here

    // TODO 13: build_phase.
    // - Get "in_vif", "out_vif" and "side" from the config database.
    // - Create both configurations: input agent is a source, output agent a sink. Then call configure(), so
    //   that a test can change them.
    // - Set each cfg for its agent's path, then create env.

    // TODO 14: task stimulus (virtual): run a vr_rand_seq with n_items and max_delay on the input agent's
    //   sequencer.

    // TODO 15: run_phase: raise the objection, call stimulus(), open the sink fully so that everything
    //   drains, wait 40 clocks, drop it.

    // TODO 16: report_phase: TEST PASSED when the report server counted no UVM_ERROR and no UVM_FATAL, else
    //   TEST FAILED.
    //   Syntax: uvm_report_server rs = uvm_report_server::get_server();   rs.get_severity_count(UVM_ERROR)
  endclass

  class fifo_smoke_test extends fifo_base_test;
    `uvm_component_utils(fifo_smoke_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 17: configure: 20 items, sink always ready.
  endclass

  class fifo_rand_test extends fifo_base_test;
    `uvm_component_utils(fifo_rand_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 18: configure: 5000 items, max_delay 3, ready 50 percent, 2 percent long stalls.
  endclass

  class fifo_b2b_test extends fifo_base_test;
    `uvm_component_utils(fifo_b2b_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 19: configure: 1000 items, no delay, always ready. stimulus: run the parent's stimulus and, in
    //   parallel, check that at least 990 transfers happen within 1000 clocks after the first push.
    //   Syntax: fork super.stimulus(); begin ... end join
  endclass

  class fifo_full_test extends fifo_base_test;
    `uvm_component_utils(fifo_full_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 20: Five rounds: sink closed, push exactly depth items, check count and that push_ready is low,
    //   open the sink, check it drains.
  endclass

  class fifo_flush_test extends fifo_base_test;
    `uvm_component_utils(fifo_flush_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 21: 3000 items at 40 percent ready, while a second process raises side.flush for one clock every
    //   20 to 200 clocks.
    //   Syntax: fork A(); forever begin ... end join_any disable fork;
  endclass
endpackage
