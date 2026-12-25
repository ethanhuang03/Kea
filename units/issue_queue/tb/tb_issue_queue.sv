// Bench for the issue queue: a model with the same number of entries that predicts which slot must issue, every
// cycle. Run in two configurations: the integer queue (2 ports, port 1 ALU only) and the memory queue (1 port,
// KEEP). Practises: a parameterized bench module used twice, per-slot model arrays, constrained stimulus by
// hand.
module iq_env #(parameter int NPORT = 2, parameter bit KEEP = 0, parameter bit P1 = 1,
                parameter int CYCLES = 100000, parameter string NAME = "int")
               (input logic clk, output bit done, output int errors);
  import cpu_pkg::*;
  import ooo_pkg::*;

  // TODO 1: Signals for all ports (squash ports tied to 0, ext_ok all ones) and the DUT.
  localparam int D = 8, NW = 4;

  // TODO 2: The model per slot: valid, issued, ready1, ready2, the uop, and its insert time. Counters. A
  //   function age(slot) and an error task.

  // TODO 3: Everything to 0, then release reset.

    // TODO 4: Stimulus per cycle, at the falling edge: move rob_head forward, but never past the oldest
    //   valid entry; flush with probability 1/300; insert 0 to 2 uops with increasing rob_idx, only if they
    //   fit, and at most 24 in flight.

      // TODO 5: Fill the uops: random fu, random sources, random readiness. Wakeups: often the source of a
      //   waiting entry, sometimes random. [Phase 7] Random squashes.

      // TODO 6: Random port_en. For KEEP: release or replay some entries that were issued earlier, each
      //   slot at most once.

      // TODO 7: After #1 compute which slot each port must issue (oldest ready one, not taken by port 0,
      //   ALU rule for port 1) and compare iss_valid, iss_slot and rob_idx.

      // TODO 8: Check ins_space. Starvation check: a waiting entry older than 200 cycles is an error.

      // TODO 9: After the rising edge update the model: flush, or wakeups, issues, releases, replays and
      //   inserts (into the lowest entries that were free before the edge).

    // TODO 10: Print the counts, and hand the result to the top.

endmodule

module tb_issue_queue;
  logic clk = 0;
  always #5 clk = ~clk;
  bit d0, d1; int e0, e1;
  iq_env #(.NPORT(2), .KEEP(0), .P1(1), .NAME("int")) u_int (.clk, .done(d0), .errors(e0));
  iq_env #(.NPORT(1), .KEEP(1), .P1(0), .NAME("mem")) u_mem (.clk, .done(d1), .errors(e1));
  initial begin
    wait (d0 && d1);
    if (e0 + e1 == 0) $display("TEST PASSED");
    $finish;
  end
endmodule
