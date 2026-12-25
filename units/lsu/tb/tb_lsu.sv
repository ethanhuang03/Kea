// Bench for the LSU: a tiny core around it. It dispatches a random program, issues it in random order, commits
// in order and flushes at random. Expected values come from executing the same program in order on a byte array.
// Practises: a queue of structs as a program, ref arguments, three copies of memory with different meaning.
module tb_lsu;
  import cpu_pkg::*;
  import ooo_pkg::*;
  import mmu_pkg::*;

  // TODO 1: DRAM and IO base addresses, all signals (translation and squash inputs tied to 0), the DUT with .*

  // TODO 2: The bench's data:
  // - struct op_s: uop, base, store data, address, expected value, size, misaligned flag, queue slot, ready,
  //   issued, done, exception.
  // - q: the operations in flight. slot_used[8]: a model of the memory queue's slots.
  // - mem (what the DUT wrote), cm (committed state), sp (speculative state), 128 bytes each. wq: writes the
  //   DUT still owes, in order. rs: memory answers with their time. A reservation model. Counters.

  // TODO 3: ix(address): index into the arrays (64 bytes of DRAM, 64 of IO). rdm(array, address, size,
  //   unsigned): read like a load would.
  //   Syntax: function automatic xlen_t rdm(ref logic [7:0] m [128], input xlen_t a, ...);

  // TODO 4: task e(string): count and print an error. function amo(funct5, size, old, b): the new value,
  //   computed with int and longint.

  // TODO 5: function expwr(op, value): apply a committed write to cm and append it to wq.

  // TODO 6: function gen(slot): one random operation. About 50% loads, 44% stores, the rest AMOs (only when
  //   nothing else is in flight). Few addresses, so that overlaps are common. 5% device accesses, 0.5%
  //   misaligned. SC mostly to the reserved address.

  // TODO 7: Still in gen: the expected value. Loads read sp, stores write sp, AMOs compute on cm.

  // TODO 8: Start: number of operations from +ops=, everything idle, the same random contents in mem, cm and
  //   sp, reset.

    // TODO 9: The main loop, once per clock. At the falling edge: random memory readiness and answers that
    //   are due; commit up to two finished operations from the front; flush for an exception at the front,
    //   and at random.

      // TODO 10: [Phase 7] Random squashes.

      // TODO 11: Dispatch up to two new operations if there is room (store queue, slots, at most 30 in
      //   flight). Issue one ready operation, picked at random.

      // TODO 12: After #1: note the store queue pointers. Check that a device load goes out only if it is
      //   the oldest operation and all older stores are in memory.

      // TODO 13: Coverage from inside the DUT: forwards per store size and load size, and the reasons for
      //   replays.
      //   Syntax: dut.ld_fwd   reads a signal inside the instance

      // TODO 14: At the rising edge: a write must equal the front of wq; a read gets its answer after 1 to
      //   6 cycles.

      // TODO 15: Results: wb must belong to an issued operation and carry the expected value. st_done, xc,
      //   releases and replays by slot.

      // TODO 16: [Phase 7: squash.] Then the model's commit (expwr), flush (sp = cm) or dispatch.

    // TODO 17: At the end mem must equal cm. Every counter that is 0 is a coverage hole and an error.

    // TODO 18: Print the counts, PASS or FAIL.
endmodule
