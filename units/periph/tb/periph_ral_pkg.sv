// The register model (RAL): one uvm_reg per register, a block per peripheral, one top block with the SoC
// addresses. UVM can then read and write registers by name, and it keeps a mirror of what each should contain.
// UVM clinic 3 explains it.
package periph_ral_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // a register of N bits with one named field; more can be added
  class kreg #(int N = 32) extends uvm_reg;
    `uvm_object_param_utils(kreg #(N))

    // TODO 1: This is a helper class for all registers. f = its first field.

    function new(string name = "kreg"); super.new(name, N, UVM_NO_COVERAGE); endfunction

    // TODO 2: function field(name, access, lsb, width, reset value, volatile): create a uvm_reg_field,
    //   configure it, remember the first, return it.
    //   Syntax: x.configure(this, w, lsb, access, vol, rst, 1, 0, 0);
  endclass
  typedef kreg #(32) reg32; typedef kreg #(8) reg8; typedef kreg #(64) reg64;

  class clint_regs extends uvm_reg_block;
    `uvm_object_utils(clint_regs)

    // TODO 3: The three CLINT registers: msip (reg32), mtimecmp and mtime (reg64).

    function new(string name = "clint_regs"); super.new(name, UVM_NO_COVERAGE); endfunction

    // TODO 4: build: create the map (8 bytes wide, little endian). Per register: create, configure(this),
    //   add its field, add it to the map with its offset. mtimecmp resets to all ones; mtime is volatile.
    //   Syntax: default_map = create_map("map", 0, 8, UVM_LITTLE_ENDIAN);   default_map.add_reg(msip, 'h0,
    //   "RW");
  endclass

  class plic_regs extends uvm_reg_block;
    `uvm_object_utils(plic_regs)

    // TODO 5: The PLIC registers: prio[1:31], pending, and en, thr, claim for two contexts.

    function new(string name = "plic_regs"); super.new(name, UVM_NO_COVERAGE); endfunction

    // TODO 6: build: priorities at 4i; pending at 1000 (read-only, volatile); enables at 2000 + 80c (bit 0
    //   does not exist); thresholds at 200000 + 1000c; claims at 200004 + 1000c (volatile).
  endclass

  // Offsets 0 and 2 hold two registers each: one read-only, one write-only. The divisor latches
  // behind LCR.DLAB are not modelled; the sequence that writes them rewrites IER afterwards.
  class uart_regs extends uvm_reg_block;
    `uvm_object_utils(uart_regs)

    // TODO 7: The UART registers (reg8) and the four fields that the sequences need by name: dlab, loop, dr,
    //   thre.

    function new(string name = "uart_regs"); super.new(name, UVM_NO_COVERAGE); endfunction

    // TODO 8: A helper that creates one register, and build. Offsets 0 and 2 hold two registers each, one
    //   read-only and one write-only.
  endclass

  class periph_regs extends uvm_reg_block;
    `uvm_object_utils(periph_regs)

    // TODO 9: The three blocks.

    function new(string name = "periph_regs"); super.new(name, UVM_NO_COVERAGE); endfunction

    // TODO 10: build: create and build the three blocks, add their maps at 0200_0000, 0c00_0000 and
    //   1000_0000, then lock_model().
  endclass
endpackage
