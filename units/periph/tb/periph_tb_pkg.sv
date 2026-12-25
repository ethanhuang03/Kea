// UVM environment for CLINT, PLIC and UART: one AXI4-Lite agent, one serial agent, the register model with a
// predictor, two scoreboards, and sequences that work with register names.
package periph_tb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import axil_agent_pkg::*;
  import uart_agent_pkg::*;
  import periph_ral_pkg::*;
  typedef virtual periph_pin_if pin_vif_t;
  localparam logic [31:0] PLIC = 32'h0c00_0000, UART = 32'h1000_0000;

  // ------------------------------------------------------------------ PLIC: gateway model
  // Priorities, enables and thresholds are read from the register model's mirror. Sources only move
  // while the bus is quiet, so the model needs no clock-exact timing.
  class plic_sb extends uvm_scoreboard;
    `uvm_component_utils(plic_sb)
    uvm_analysis_imp #(axil_item, plic_sb) imp;

    // TODO 1: PLIC scoreboard: handles to the register model, the pins and the bus monitor; model bits pend
    //   and busy; counters.

    // TODO 2: Coverage of claims: context, claimed number in ranges, how many others were waiting, a tie in
    //   priority; context x number. Then the constructor: it creates the imp and the covergroup.
    function new(string name, uvm_component parent); super.new(name, parent); /* create imp and cg here */ endfunction

    // TODO 3: function best(context): the same rule as in the RTL, but with priorities, enables and
    //   thresholds from the mirror.
    //   Syntax: r.thr[c].get_mirrored_value()

    function void write(axil_item t);

      // TODO 4: write(bus item): a claim must return best(c), then update pend and busy. A write to claim
      //   ends the service. A read of pending must equal the model.
    endfunction

    // TODO 5: run_phase: per clock: lines that are high become pending. When the bus was quiet for a few
    //   clocks compare eip with the model. report_phase: counts and coverage. No claims at all is an error
    //   only in the PLIC test, so just print nothing then.
  endclass

  // ------------------------------------------------------------------ UART: bus side against the wires
  `uvm_analysis_imp_decl(_bus)
  `uvm_analysis_imp_decl(_tx)
  `uvm_analysis_imp_decl(_rx)
  class uart_sb extends uvm_scoreboard;
    `uvm_component_utils(uart_sb)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 6: UART scoreboard: three imps (bus, tx, rx; the macros above name their write functions), the
    //   register model, two queues of expected bytes, counters. The constructor creates the imps.

    // TODO 7: write_bus: only offset 0 with DLAB = 0 matters. A written byte must appear on tx (in loopback:
    //   come back). A read byte must be the oldest received one.

    // TODO 8: write_tx: compare with the expected queue. write_rx: a good frame is expected on the bus, a
    //   broken one must vanish.

    // TODO 9: check_phase: nothing left over. report_phase: counts.
  endclass

  // ------------------------------------------------------------------ sequences
  class periph_vseq extends uvm_reg_sequence;            // base: handles and helpers
    `uvm_object_utils(periph_vseq)

    // TODO 10: Handles: the register model, pins, serial cfg, both sequencers; and st, the status of the
    //   last access.

    function new(string name = "periph_vseq"); super.new(name); endfunction

    // TODO 11: Helpers: clks(n); put(register, value) and get(register, value) with a check of the status;
    //   expect_eq.
    //   Syntax: g.write(st, v, .parent(this));   g.read(st, v, .parent(this));

    // TODO 12: raw_wb(address, byte): an item sent past the register model. set_divisor(d): DLAB on, two raw
    //   bytes, DLAB off, tell the serial agent the new bit time.
  endclass

  // every register: reset value, then every bit walked, both with the library's sequences
  class reg_vseq extends periph_vseq;
    `uvm_object_utils(reg_vseq)
    function new(string name = "reg_vseq"); super.new(name); endfunction

    // TODO 13: function skip(register, test name): exclude a register from one of the library's sequences.
    //   Syntax: uvm_resource_db#(bit)::set({"REG::", g.get_full_name()}, test, 1);

    // TODO 14: body: run the library's uvm_reg_hw_reset_seq and uvm_reg_bit_bash_seq over the whole model.
    //   Exclude every register with a side effect, each with a reason in a comment.
  endclass

  class plic_vseq extends periph_vseq;
    `uvm_object_utils(plic_vseq)

    // TODO 15: n = 1500 steps.

    function new(string name = "plic_vseq"); super.new(name); endfunction

    // TODO 16: body: random priorities and enables. Then n steps: move a few source lines while the bus is
    //   quiet, then with randcase claim, complete one of the held interrupts, or change a priority, enable
    //   or threshold, or read back.
    //   Syntax: randcase 40: begin ... end 30: ... endcase
  endclass

  class uart_data_vseq extends periph_vseq;               // both directions at once, several rates
    `uvm_object_utils(uart_data_vseq)

    // TODO 17: rounds = 6.

    function new(string name = "uart_data_vseq"); super.new(name); endfunction

    // TODO 18: task drain(n): read received bytes until LSR said "nothing" n times in a row.

    // TODO 19: body: per round a new divisor, serial frames in the background while the bus sends 30 bytes
    //   and reads what arrives. The last round uses loopback.
  endclass

  class irq_vseq extends periph_vseq;                     // the interrupt rules, step by step
    `uvm_object_utils(irq_vseq)
    function new(string name = "irq_vseq"); super.new(name); endfunction

    // TODO 20: task iir(what, expected): read IIR and compare its low 4 bits.

    // TODO 21: body, directed: mtime advances at the right rate; mtip rises at mtimecmp and falls when it
    //   moves away; msip. Then the THRE interrupt: raised when enabled while empty, cleared by reading IIR,
    //   raised again when the FIFO drains.

    // TODO 22: The receive interrupt; the overrun after 17 bytes that nobody reads; its order of priority;
    //   how each is cleared.

    // TODO 23: The scoreboard handle and a small function that removes the lost byte from the expected
    //   queue.
  endclass

  // ------------------------------------------------------------------ env
  class periph_env extends uvm_env;
    `uvm_component_utils(periph_env)

    // TODO 24: Handles: both agents, the serial cfg, pins, register model, adapter, predictor, both
    //   scoreboards.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 25: build_phase: get the interfaces, create everything, build and reset the register model, hand
    //   it to the scoreboards.

    // TODO 26: connect_phase: the map gets sequencer and adapter; auto prediction off; the predictor listens
    //   to the bus monitor, and so do the scoreboards; the serial monitors go to the UART scoreboard.
    //   Syntax: regs.default_map.set_sequencer(bus.sqr, ad);   pred.map = regs.default_map; pred.adapter =
    //   ad;
  endclass

  // ------------------------------------------------------------------ tests
  class periph_base_test extends uvm_test;
    `uvm_component_utils(periph_base_test)

    // TODO 27: env.

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 28: build_phase creates env. A virtual function pick() returns the sequence; here null.

    // TODO 29: run_phase: get the sequence from pick(), wait for reset, fill in its handles, start it.
    //   report_phase as always.
  endclass
  class periph_reg_test extends periph_base_test;
    `uvm_component_utils(periph_reg_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 30: pick returns a reg_vseq.
  endclass
  class periph_plic_test extends periph_base_test;
    `uvm_component_utils(periph_plic_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 31: pick returns a plic_vseq.
  endclass
  class periph_uart_test extends periph_base_test;
    `uvm_component_utils(periph_uart_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 32: pick returns a uart_data_vseq.
  endclass
  class periph_irq_test extends periph_base_test;
    `uvm_component_utils(periph_irq_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    // TODO 33: pick returns an irq_vseq with its scoreboard handle set.
  endclass
endpackage
