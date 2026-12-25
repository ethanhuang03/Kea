// Agent for a serial line. The driver sends frames, some of them broken on purpose; two monitors listen, one per
// wire.
package uart_agent_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  typedef virtual uart_if uart_vif_t;
  typedef enum {U_GOOD, U_BAD_STOP, U_GLITCH} uart_kind_e;

  class uart_item extends uvm_sequence_item;
    `uvm_object_utils(uart_item)

    // TODO 1: The item: data, kind (good, bad stop bit, glitch), idle (bit times after the frame).
    //   Constraints: 80% good; idle at most 3, and at least 1 after a bad stop bit.

    function new(string name = "uart_item"); super.new(name); endfunction
  endclass
  typedef uvm_sequencer #(uart_item) uart_sequencer;

  class uart_cfg extends uvm_object;
    `uvm_object_utils(uart_cfg)

    // TODO 2: vif and bit_clks (clocks per bit, 16).

    function new(string name = "uart_cfg"); super.new(name); endfunction
  endclass

  class uart_driver extends uvm_driver #(uart_item);
    `uvm_component_utils(uart_driver)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 3: cfg, and a task hold(value, n): drive rx for n clocks.

    // TODO 4: run_phase: glitch: low for a quarter of a bit. Else start bit, 8 data bits (lowest first), and
    //   a stop bit, or for a bad frame a low line at its middle. Then the line goes high for one bit plus
    //   idle bits.
  endclass

  class uart_monitor extends uvm_monitor;
    `uvm_component_utils(uart_monitor)

    // TODO 5: cfg, and a bit on_tx: which wire.

    uvm_analysis_port #(uart_item) ap;
    function new(string name, uvm_component parent); super.new(name, parent); ap = new("ap", this); endfunction

    // TODO 6: function line(): the wire. task clks(n).

    // TODO 7: run_phase: wait for 0, look again in the middle of the start bit, sample 8 bits, look at the
    //   stop bit, write the item, wait for 1.
  endclass

  class uart_agent extends uvm_agent;
    `uvm_component_utils(uart_agent)

    // TODO 8: Handles: cfg, sqr, drv, and two monitors.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 9: build_phase and connect_phase.
  endclass

  class uart_rand_seq extends uvm_sequence #(uart_item);
    `uvm_object_utils(uart_rand_seq)
    function new(string name = "uart_rand_seq"); super.new(name); endfunction

    // TODO 10: n = 20 random items.
  endclass
endpackage
