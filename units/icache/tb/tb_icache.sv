// Bench for the I-cache, a plain module: random fetch streams over more memory than the cache holds, random
// invalidations, bus errors. Practises: changing a struct on its way, a scoreboard queue, reading into a memory
// model by hierarchy.
module tb_icache;
  import cpu_pkg::*;
  import axi_pkg::*;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  // TODO 1: Signals, the DUT, and axi_mem_model with 128 KB behind it. Its answers go into pm, not directly to
  //   the DUT.

  // TODO 2: Error injection: one refill in 16 gets RESP_SLVERR and wrong data on one random beat. p = pm,
  //   changed in that beat. Then two wires: this is the last beat of a refill, and this refill had an error.

  // TODO 3: function refused(address): below 8000_0000. An axi_tap and an axi_checker on the port.

  // TODO 4: The scoreboard queue exp_q, counters, the fetch address pc, and function mw(address): 8 bytes
  //   straight from the model's array.

  // TODO 5: At every accepted request: push the address; choose the next one: mostly pc + 8, sometimes a jump
  //   inside 48 KB, rarely an address that must be refused. Refills of refused addresses are an error.

  // TODO 6: At every response: compare with the memory, or expect resp_fault (refused address, failed refill).

  // TODO 7: At the falling edge drive the request, idle in 10% of the cycles, and now and then an
  //   invalidation. After one, change 4096 random bytes in memory: the cache must not return old ones.

  // TODO 8: Fill the memory with random bytes, reset, wait for n = 50000 responses (+n=), print hit rate and
  //   counts, PASS or FAIL.
endmodule
