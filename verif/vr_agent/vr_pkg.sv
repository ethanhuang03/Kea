// Reusable valid/ready UVM agent. One agent class plays both roles: SOURCE drives valid and data, SINK drives
// ready. Class headers, factory macros and constructors are given; write the rest. Lectures L5 and L6 show each
// part. Practises: the whole agent, once, by hand.
package vr_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  localparam int VR_W = 64;
  typedef virtual vr_if #(VR_W) vr_vif_t;
  typedef enum {VR_SOURCE, VR_SINK} vr_role_e;

  // ------------------------------------------------------------------ item
  class vr_item extends uvm_sequence_item;
    `uvm_object_utils(vr_item)

    // TODO 1: The item's fields: rand data (logic [VR_W-1:0]) and rand delay (int unsigned, idle cycles
    //   before the item). A constraint that makes delay mostly 0, sometimes 1 to 3, rarely 4 to 10.
    //   Syntax: constraint c { x dist { 0 := 6, [1:3] := 3 }; }

    function new(string name = "vr_item"); super.new(name); endfunction

    // TODO 2: The three methods every item should have.
    // - do_copy(uvm_object rhs): cast rhs to vr_item, call super.do_copy, copy both fields.
    // - do_compare(uvm_object rhs, uvm_comparer comparer): 1 if data is equal. delay is stimulus, so it does
    //   not count.
    // - convert2string: data and delay in one line, for messages.
    //   Syntax: if (!$cast(r, rhs)) `uvm_fatal("CAST", "...")
  endclass

  // ------------------------------------------------------------------ config
  class vr_agent_cfg extends uvm_object;
    `uvm_object_utils(vr_agent_cfg)

    // TODO 3: The knobs: vif (vr_vif_t), is_active (uvm_active_passive_enum, default UVM_ACTIVE), role
    //   (default VR_SOURCE), ready_pct (sink: percent of cycles with ready, default 100), stall_pct (sink:
    //   chance per cycle to start a long stall, default 0), sink_on_negedge (default 0, needed for one skid
    //   buffer test).

    function new(string name = "vr_agent_cfg"); super.new(name); endfunction
  endclass

  typedef uvm_sequencer #(vr_item) vr_sequencer;

  // ------------------------------------------------------------------ driver
  class vr_driver extends uvm_driver #(vr_item);
    `uvm_component_utils(vr_driver)

    // TODO 4: The driver's handle to its configuration, cfg.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 5: run_phase: call run_source or run_sink, depending on the role.

    // TODO 6: task run_source. Drive valid low, wait for reset to end, then forever:
    // - get_next_item(req). If delay is not 0, valid goes low for that many clocks.
    // - Drive valid = 1 and data. Hold both until a clock edge where ready is 1. Then item_done().
    // - For back-to-back traffic ask for the next item with try_next_item: if there is one, go on without
    //   lowering valid.
    //   Syntax: do @(posedge vif.clk); while (vif.ready !== 1'b1);   drive with <=

    // TODO 7: task run_sink. ready starts low. Every clock (falling edge if sink_on_negedge): continue a
    //   stall if one is running, else start one of 5 to 30 cycles with stall_pct percent, else ready is high
    //   in ready_pct percent of the cycles.
  endclass

  // ------------------------------------------------------------------ monitor
  class vr_monitor extends uvm_monitor;
    `uvm_component_utils(vr_monitor)

    // TODO 8: The monitor's cfg handle and its analysis port ap, typed by vr_item.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 9: build_phase creates the port. run_phase: at every clock edge outside reset where valid and
    //   ready are both 1, create an item, fill in data and write it to the port. The monitor never drives
    //   anything.
    //   Syntax: ap = new("ap", this);   vr_item it = vr_item::type_id::create("it");
  endclass

  // ------------------------------------------------------------------ agent
  class vr_agent extends uvm_agent;
    `uvm_component_utils(vr_agent)

    // TODO 10: Handles: cfg, sqr, drv, mon.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 11: build_phase.
    // - Get cfg from uvm_config_db; `uvm_fatal if it is missing.
    // - Always create the monitor and hand it cfg. Create sequencer and driver only when cfg.is_active is
    //   UVM_ACTIVE.
    //   Syntax: if (!uvm_config_db#(vr_agent_cfg)::get(this, "", "cfg", cfg)) `uvm_fatal("NOCFG",
    //   get_full_name())

    // TODO 12: connect_phase: an active source connects the driver's seq_item_port to the sequencer's
    //   seq_item_export.
  endclass

  // ------------------------------------------------------------------ sequences
  class vr_rand_seq extends uvm_sequence #(vr_item);
    `uvm_object_utils(vr_rand_seq)

    // TODO 13: Two knobs: n (number of items, 100) and max_delay (10).

    function new(string name = "vr_rand_seq"); super.new(name); endfunction

    // TODO 14: task body: n times create an item, start_item, randomize with delay <= max_delay,
    //   finish_item. Check that randomize succeeded: a failed constraint is silent otherwise.
    //   Syntax: it.randomize() with { delay <= max_delay; }
  endclass
endpackage
