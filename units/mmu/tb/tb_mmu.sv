// Bench for walker and both TLBs: random page tables with every kind of broken PTE, and a reference walk.
// Practises: building a data structure in memory, a reference model that is one readable function.
module tb_mmu;
  import cpu_pkg::*;
  import mmu_pkg::*;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  // TODO 1: Counters and the error task.

  // TODO 2: Page table memory: 64 pages of 512 entries at 8010_0000. function mem(address): a PTE, or a
  //   scramble of the address outside. An array of 64 virtual addresses that lead somewhere.

  // TODO 3: function leaf(level): a random leaf PTE, sometimes invalid, without A or D, misaligned, with a
  //   reserved bit. function ptr(page): a pointer, sometimes to nowhere, sometimes with A or U set.

  // TODO 4: task build(): fill the tables so that each of the 64 addresses has a path. Page 0 is the root, 1
  //   to 7 level 1, the rest level 0.

  // TODO 5: function walk(...): the reference, straight from the specification: page fault, access fault or
  //   physical address.

  // TODO 6: Signals and the instances: immu, ptw, and a second tlb that stands for the LSU's.

  // TODO 7: function rva(): one of the 64 addresses with a random offset, rarely a broken one. Queues for
  //   expected answers and memory.

  // TODO 8: Per cycle at the falling edge: random flushes; every 2000 cycles new tables together with
  //   tlb_flush and a new mode; memory answers; a fetch request that is held until accepted; a data access
  //   that is held until answered.

      // TODO 9: The data side: hit: compare permission and address with the reference. Remembered fault:
      //   must match too. Else keep asking.

    // TODO 10: The fetch side: compare each answer with the expected queue, push the reference's result for
    //   each accepted request, serve both memories, and handle flushes (answers that are still on their way
    //   are to be ignored).

    // TODO 11: Print the counts; every kind of fault must have happened. PASS or FAIL.
endmodule
