// Reusable AXI4 agents: a slave that answers from a sparse memory, a pipelined master driven by sequences, and
// one monitor that puts whole transactions together. You use them again for the D-cache and the whole CPU. Class
// headers, macros and constructors are given.
package axi_agent_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import axi_pkg::*;

  typedef virtual axi_if axi_vif_t;

  // ------------------------------------------------------------------ sparse byte memory
  class axi_mem extends uvm_object;
    `uvm_object_utils(axi_mem)

    // TODO 1: The memory: an associative array of bytes, indexed by a 32-bit address, and the flag zero
    //   (unwritten bytes read as 0).

    function new(string name = "axi_mem"); super.new(name); endfunction

    // TODO 2: rd(address): an unwritten byte gets a value computed from its address (or 0 with the flag) and
    //   is stored. wr(address, byte).
    //   Syntax: if (!m.exists(a)) ...

    // TODO 3: load_hex(file, base): read an objcopy hex file. A word that starts with @ is an address, all
    //   others are bytes.
    //   Syntax: while ($fscanf(fd, "%s", w) == 1)   w.substr(1, w.len() - 1).atohex()

    // TODO 4: rd64(address): the aligned 8 bytes.
  endclass

  // TODO 5: function beat_addr(address, len, size, burst, n): the address of beat n. FIXED: always the same.
  //   INCR: aligned start plus n times the beat size. WRAP: wraps inside a block of (len + 1) beats.

  // ------------------------------------------------------------------ transaction
  class axi_txn extends uvm_sequence_item;
    `uvm_object_utils(axi_txn)

    // TODO 6: The transaction. rand: write, id, addr, len, size, burst, aw_delay. Not random: queues data
    //   and strb (one entry per beat), resp, and src (which monitor saw it, -1 at first).

    // TODO 7: Constraints that make every transaction legal: size at most 3, address aligned to the size,
    //   burst 0 to 2, at most 16 beats, WRAP lengths, no INCR burst across 4 KB. aw_delay is mostly 0.
    //   Syntax: constraint c { burst == 2 -> len inside {1, 3, 7, 15}; }   compute sums in 32 bits, or they
    //   wrap

    function new(string name = "axi_txn"); super.new(name); endfunction

    // TODO 8: post_randomize: for a write, random data per beat and strobes only in the byte lanes that the
    //   beat addresses.

    // TODO 9: do_compare over all fields and both queues. convert2string: one line with everything but the
    //   data.
  endclass

  // ------------------------------------------------------------------ config
  class axi_slave_cfg extends uvm_object;
    `uvm_object_utils(axi_slave_cfg)

    // TODO 10: The slave's knobs: vif, mem, ready_pct = 100, max_lat = 0, rgap_pct = 0 (bubbles between R
    //   beats), src, max_rd = 1, and an address range err_lo to err_hi that answers SLVERR (empty by
    //   default).

    function new(string name = "axi_slave_cfg"); super.new(name); endfunction
  endclass

  // ------------------------------------------------------------------ slave driver (responder)
  class axi_slave_driver extends uvm_component;
    `uvm_component_utils(axi_slave_driver)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 11: cfg, and is_err(address).

    // TODO 12: run_phase: all outputs to 0, wait for reset, then run the read and the write side in
    //   parallel.
    //   Syntax: fork read_loop(); write_loop(); join

    // TODO 13: The read side: a queue of accepted requests (typedef struct). read_loop runs two loops in
    //   parallel. ar_loop: random arready while fewer than max_rd reads are open; on a handshake put the
    //   request into the queue.

    // TODO 14: r_loop: take the oldest request, wait 0 to max_lat cycles, then send len + 1 beats with
    //   random gaps. Hold rvalid and data until rready.

    // TODO 15: write_loop: accept an address, accept len + 1 data beats (write each strobed byte, unless it
    //   is in the error range), wait, answer on B.
  endclass

  // ------------------------------------------------------------------ monitor
  class axi_monitor extends uvm_component;
    `uvm_component_utils(axi_monitor)

    // TODO 16: vif, src, and counters of reads and writes.
    uvm_analysis_port #(axi_txn) ap;

    function new(string name, uvm_component parent); super.new(name, parent); ap = new("ap", this); endfunction

    // TODO 17: run_phase, one loop over all five channels. Collect reads in a queue: rlast completes the
    //   oldest. For writes keep AW, finished W bursts, and the burst being collected apart, because W may
    //   come first; B completes the oldest pair. Write each complete axi_txn to ap.
  endclass

  // ------------------------------------------------------------------ agent
  class axi_slave_agent extends uvm_agent;
    `uvm_component_utils(axi_slave_agent)

    // TODO 18: cfg, drv, mon.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 19: build_phase: get cfg, always create the monitor (give it vif and src), create the driver only
    //   if the agent is active.
    //   Syntax: if (get_is_active() == UVM_ACTIVE) ...   super.build_phase(phase) reads is_active from the
    //   config database
  endclass

  // ------------------------------------------------------------------ master
  // Pipelined: one read and one write can be in flight, so item_done() is called when a channel
  // takes the item and the result goes back later through put(), matched by the item's sequence ID.
  class axi_master_cfg extends uvm_object;
    `uvm_object_utils(axi_master_cfg)

    // TODO 20: The master's knobs: vif, src, ready_pct = 70 (R and B), wgap_pct = 20 (bubbles between W
    //   beats).

    function new(string name = "axi_master_cfg"); super.new(name); endfunction
  endclass

  typedef uvm_sequencer #(axi_txn) axi_sequencer;

  class axi_master_driver extends uvm_driver #(axi_txn);
    `uvm_component_utils(axi_master_driver)

    // TODO 21: cfg. The two mailboxes are there: one for reads and one for writes. (The constructor creates
    //   them with room for one.)

    mailbox #(axi_txn) rd_mb, wr_mb;
    function new(string name, uvm_component parent);
      super.new(name, parent); rd_mb = new(1); wr_mb = new(1);
    endfunction

    // TODO 22: run_phase: idle outputs, wait for reset, then three processes in parallel. One takes items
    //   from the sequencer and puts them into the right mailbox, then calls item_done at once. The other two
    //   take from their mailbox, do the transfer, and send the response. That is what makes the driver
    //   pipelined: a read and a write can overlap.

    // TODO 23: task respond(item): a new item with the same sequence ID and the results, sent back with put.
    //   Syntax: r.set_id_info(t);   seq_item_port.put(r);

    // TODO 24: task do_read: drive AR until arready, then collect beats with random rready until rlast.

    // TODO 25: task do_write: AW (after aw_delay cycles) and W in parallel, then wait for B.
  endclass

  class axi_master_agent extends uvm_agent;
    `uvm_component_utils(axi_master_agent)

    // TODO 26: cfg, sqr, drv, mon.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 27: build_phase like in the slave agent, plus the sequencer. connect_phase: driver to sequencer,
    //   only if active.
  endclass

  // N random transactions. Responses come back through the response queue, possibly out of order.
  class axi_rand_seq extends uvm_sequence #(axi_txn);
    `uvm_object_utils(axi_rand_seq)
    function new(string name = "axi_rand_seq"); super.new(name); endfunction

    // TODO 28: n = 100 items, n_err counts bad responses, and a virtual function rand_item(item) that just
    //   randomizes: a hook for subclasses.

    // TODO 29: body: two processes in parallel. One sends n items, the other collects n responses.
    //   Syntax: axi_txn r; get_response(r);
  endclass
endpackage
