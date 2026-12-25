// UVM environment for the D-cache. The core side has its own driver; the AXI side reuses your slave agent. The
// scoreboard runs every access in order on a reference memory: a cache must be invisible.
package dc_tb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import axi_agent_pkg::*;

  typedef virtual dc_if dc_vif_t;
  typedef enum {DC_LD, DC_ST, DC_FLUSH} dc_kind_e;

  class dc_item extends uvm_sequence_item;
    `uvm_object_utils(dc_item)

    // TODO 1: The item: kind (load, store, flush), win (which memory window), off (offset in it), size,
    //   data, gap, and the computed addr.

    // TODO 2: Constraints: 50% loads, 48% stores, 2% flushes; window 0 to 6; the offset aligned to the size;
    //   gap mostly 0.

    function new(string name = "dc_item"); super.new(name); endfunction

    // TODO 3: post_randomize: windows 0 to 5 are 4 KB apart in DRAM, so they fall into the same sets and
    //   fight for the ways. Window 6 is a device at 1000_0000 (not with +no_uc).

    // TODO 4: convert2string.
  endclass

  typedef uvm_sequencer #(dc_item) dc_sequencer;

  class dc_rand_seq extends uvm_sequence #(dc_item);
    `uvm_object_utils(dc_rand_seq)
    function new(string name = "dc_rand_seq"); super.new(name); endfunction

    // TODO 5: n = 2000 items: create, start, randomize, finish.
  endclass

  // TODO 6: lane_mask and lane_data, as in the LSU.

  // ------------------------------------------------------------------ driver
  class dc_driver extends uvm_driver #(dc_item);
    `uvm_component_utils(dc_driver)

    // TODO 7: The virtual interface.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 8: run_phase: a flush holds flush_req until flush_ack; loads and stores hold the request until
    //   req_ready, then wait gap cycles.
  endclass

  // ------------------------------------------------------------------ scoreboard (also the CPU-side monitor)
  class dc_scoreboard extends uvm_component;
    `uvm_component_utils(dc_scoreboard)

    // TODO 9: The virtual interface.

    axi_mem  refm;                       // reference: what memory would hold with no cache

    // TODO 10: Queues of expected data and addresses, counters.

    uvm_analysis_imp #(axi_txn, dc_scoreboard) axi_imp;
    int unsigned n_refill, n_wb, n_single;
    function new(string name, uvm_component parent);
      super.new(name, parent);
      axi_imp = new("axi_imp", this);
      refm = axi_mem::type_id::create("refm");
    endfunction
    function void write(axi_txn t);

      // TODO 11: write(AXI transaction): count refills, write-backs and single accesses. A write-back must
      //   carry the reference value in every beat. [Phase 7] The non-blocking cache may legally differ
      //   here; skip the check if CFG_NBDC.
    endfunction

    // TODO 12: run_phase, monitor and scoreboard in one: a response must equal the front of the expected
    //   queue. Then the accepted request: a load pushes what refm holds now, a store writes refm. Think
    //   about it: why must responses be handled before requests in the same cycle?
  endclass

  class dc_seq_one extends uvm_sequence #(dc_item);
    `uvm_object_utils(dc_seq_one)
    function new(string name = "dc_seq_one"); super.new(name); endfunction

    // TODO 13: body: one item with kind == DC_FLUSH.
  endclass

  // ------------------------------------------------------------------ env and test
  class dc_env extends uvm_env;
    `uvm_component_utils(dc_env)

    // TODO 14: Handles: sqr, drv, sb, axi (your slave agent), acfg.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 15: build_phase: get "dc_vif", create sequencer, driver and scoreboard and give them the
    //   interface. Create the agent's cfg with "axi_vif", a memory and the knobs from plusargs (+ready_pct,
    //   +max_lat, +rgap_pct, +max_rd), publish it, create the agent.

    // TODO 16: connect_phase: driver to sequencer, the agent's monitor to the scoreboard.
  endclass

  class dc_rand_test extends uvm_test;
    `uvm_component_utils(dc_rand_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 17: env, and build_phase that creates it.

    // TODO 18: run_phase: the random sequence (n from +n), one flush at the end, then compare every byte
    //   that the reference knows with the slave's memory.
    //   Syntax: foreach (env.sb.refm.m[a]) ...   iterates over the keys of an associative array

    // TODO 19: report_phase: the counts, PASS or FAIL.
  endclass

endpackage
