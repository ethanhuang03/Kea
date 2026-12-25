// Bench for the CSR unit against a model written from the specification. The model keeps whole 64-bit registers,
// the RTL keeps fields, so the same mistake twice is unlikely. Practises: case inside with ranges, ref
// arguments, an associative array for coverage.
module tb_csr;
  import cpu_pkg::*;
  import ooo_pkg::*;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  // TODO 1: Counters, hit[address] as coverage, and the error task.

  // TODO 2: All signals, ev, cm_fflags and cm_fpdirty at 0 for now, the DUT.

  // TODO 3: The model's registers, the masks, a constant array LIST of CSR addresses to test (a few that do
  //   not exist too), and two helpers: mstatus with its constant bits, and the interrupt lines as mip bits.
  //   Syntax: localparam logic [11:0] LIST [] = '{12'h100, ...};

  // TODO 4: function read(address, output value): returns 1 if the CSR exists.
  //   Syntax: case (a) inside [12'h323 : 12'h33f]: ...

  // TODO 5: function legal(address, is_write). task setf(ref register, value, mask): change only the masked
  //   bits.

  // TODO 6: task write(address, value): the write masks of every register.

  // TODO 7: function irq(): the number of the interrupt to take, or -1.

  // TODO 8: function rv(): interesting random values: 0, all ones, one bit, random.

  // TODO 9: The main loop, 300,000 times. Per cycle one of: exception, MRET, SRET, a CSR access (most of the
  //   time). Random interrupt lines.

      // TODO 10: Random epc and tval; a random address from LIST (sometimes any); operation and source.

      // TODO 11: Compare the combinational outputs with the model: interrupt, permissions, mode, satp,
      //   status bits. Take interrupts half of the time.

      // TODO 12: After #1 update the model: counters, then the CSR access (compare ex_illegal, ex_rdata,
      //   tlb_flush, then write).

    // TODO 13: Traps and returns in the model: compare the vector and the return PC, then move the bits.

    // TODO 14: Every address in LIST must have been used at least 100 times. Print the counts, PASS or FAIL.
endmodule
