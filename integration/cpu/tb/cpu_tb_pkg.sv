// UVM bench for the whole CPU. The program is the stimulus. Your AXI agents are active on the outside ports and
// passive on the cache ports inside. The scoreboard compares every committed instruction with Spike's log while
// the simulation runs.
package cpu_tb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import axi_agent_pkg::*;
  typedef virtual retire_if retire_vif_t;

  class retire_item extends uvm_sequence_item;
    `uvm_object_utils(retire_item)
    function new(string name = "retire_item"); super.new(name); endfunction

    // TODO 1: The item: pc, wdata, instr, rd (6 bits), rd_we, slot. convert2string.
  endclass

  class retire_monitor extends uvm_monitor;
    `uvm_component_utils(retire_monitor)

    // TODO 2: The monitor's handles and counters: v, cycles, n, idle, and the event halted.
    uvm_analysis_port #(retire_item) ap;

    function new(string name, uvm_component parent); super.new(name, parent); ap = new("ap", this); endfunction

    // TODO 3: run_phase: per clock write one item per valid slot (rd_we only if rd is not x0). 5000 cycles
    //   without a commit: `uvm_fatal.
  endclass

  // ------------------------------------------------------------------ scoreboard: Spike's log, read as we go
  class spike_sb extends uvm_subscriber #(retire_item);
    `uvm_component_utils(spike_sb)

    // TODO 4: File handle, number of compared instructions, a queue with the last few lines for the error
    //   message, and active.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 5: build_phase: open the file given by +spike. Without it the scoreboard stays inactive.

    // TODO 6: function next(...): the next instruction from the log. Lines look like
    //   core   0: 3 0x0000000080000004 (0x00500093) x5  0x0000000000000005 mem ... Skip all other lines and
    //   Spike's boot ROM. f registers count from 32. Return 0 at the end of the file.
    //   Syntax: $fgets(l, fd)   $sscanf(l, "core %d: %d 0x%h (0x%h)", h, p, pc, ins) != 4

    function void write(retire_item t);

      // TODO 7: write(item): compare pc, instruction (16-bit ones: only the low half), register and value.
      //   On the first difference print the last five good instructions and stop with `uvm_fatal:
      //   everything after it would be noise.
    endfunction
  endclass

  // ------------------------------------------------------------------ coverage of what the programs did
  class cpu_cov extends uvm_subscriber #(retire_item);
    `uvm_component_utils(cpu_cov)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 8: Coverage of instruction pairs: class of this instruction, class of the one before, does this
    //   one use its result, slot, and whether a branch jumped. Two crosses.

    function void write(retire_item t);

      // TODO 9: Sample with the previous item, then remember this one.
    endfunction
  endclass

  // ------------------------------------------------------------------ env
  class cpu_env extends uvm_env;
    `uvm_component_utils(cpu_env)

    // TODO 10: Handles: four slave agents and configurations (memory, I/O, I-cache, D-cache), v, ret, sb,
    //   cov.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 11: build_phase: per agent a cfg with its interface and a memory that reads 0 where nothing was
    //   written; agents 0 and 1 are active, 2 and 3 passive. connect_phase: the retire monitor to scoreboard
    //   and coverage.
    //   Syntax: uvm_config_db#(uvm_active_passive_enum)::set(this, "ic", "is_active", UVM_PASSIVE);
  endclass

  // ------------------------------------------------------------------ tests
  class cpu_prog_test extends uvm_test;                    // +hex= +tohost= [+spike=]
    `uvm_component_utils(cpu_prog_test)

    // TODO 12: env, tohost, verdict = -1.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 13: build_phase; start_of_simulation_phase: read +hex and +tohost, load the program into agent
    //   0's memory; an empty virtual task background().

    // TODO 14: run_phase: start background() without waiting for it. Watch the accepted stores: a store to
    //   tohost ends the test with its value.

    // TODO 15: check_phase: the verdict must be 1. report_phase: instructions, cycles, IPC, compared, cache
    //   traffic, PASS or FAIL.
  endclass

  class cpu_irq_test extends cpu_prog_test;                // timer interrupts at random times, +irq_ack=<address of the handler's store>
    `uvm_component_utils(cpu_irq_test)

    // TODO 16: gap = 400, a counter, ack (the address that the interrupt handler writes).

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 17: [Phase 5] background: raise mtip after a random time, lower it when the store to ack is seen,
    //   forever.
  endclass
endpackage
