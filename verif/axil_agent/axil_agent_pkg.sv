// AXI4-Lite master agent, and the adapter that lets a UVM register model drive it.
package axil_agent_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  typedef virtual axil_if axil_vif_t;

  class axil_item extends uvm_sequence_item;
    `uvm_object_utils(axil_item)

    // TODO 1: The item: rand write, addr, size (log2 of bytes), data (right-aligned), gap; resp.
    //   Constraints: aligned, gap mostly 0.

    function new(string name = "axil_item"); super.new(name); endfunction

    // TODO 2: convert2string.
  endclass
  typedef uvm_sequencer #(axil_item) axil_sequencer;

  class axil_driver extends uvm_driver #(axil_item);
    `uvm_component_utils(axil_driver)

    // TODO 3: The virtual interface.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 4: run_phase: idle outputs, wait for reset, then get an item, wait gap clocks, wr or rd,
    //   item_done.

    // TODO 5: task wr: put data and strobes into the right byte lanes; AW and W each until their own ready;
    //   then wait for B.

    // TODO 6: task rd: AR, then R; move the data down to bit 0 and cut it to the size.
  endclass

  class axil_monitor extends uvm_monitor;
    `uvm_component_utils(axil_monitor)

    // TODO 7: The virtual interface.

    uvm_analysis_port #(axil_item) ap;

    // TODO 8: A bit busy: something is on the bus (the PLIC scoreboard wants to know).

    function new(string name, uvm_component parent); super.new(name, parent); ap = new("ap", this); endfunction

    // TODO 9: run_phase: rebuild writes and reads and send them to ap.
  endclass

  class axil_agent extends uvm_agent;
    `uvm_component_utils(axil_agent)

    // TODO 10: vif, sqr, drv, mon.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 11: build_phase (interface "vif", monitor always, the rest if active) and connect_phase.
  endclass

  // register operation <-> bus item
  class axil_reg_adapter extends uvm_reg_adapter;
    `uvm_object_utils(axil_reg_adapter)
    function new(string name = "axil_reg_adapter");
      super.new(name); supports_byte_enable = 0; provides_responses = 0;
    endfunction
    virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);

      // TODO 12: reg2bus: make an axil_item from the register operation: kind, address, size from n_bits,
      //   data.
    endfunction
    virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);

      // TODO 13: bus2reg: the other direction: kind, address, data, and status from resp.
      //   Syntax: rw.status = (t.resp == 0) ? UVM_IS_OK : UVM_NOT_OK;
    endfunction
  endclass
endpackage
