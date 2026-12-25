// Bench for pipe_reg, rr_arbiter and uart_tx. Practises: queues as a scoreboard, checks in an always block,
// several processes at once, wait and event control.
module tb_l2;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;
  int errors = 0;

  // ---------------- pipe_reg ----------------

  // TODO 1: pipe_reg: declare its signals (flush, iv, ir, id, ov, ordy, od), instantiate it with T = logic
  //   [63:0], and declare a queue sent of expected data and a counter n_out.
  //   Syntax: logic [63:0] sent [$];

  // TODO 2: A checker that runs on every posedge clk, outside reset.
  // - Protocol: if the output was valid and not ready one cycle ago (and there was no flush), it must still be
  //   valid with the same data. Keep last cycle's values in your own registers.
  // - On an accepted input (and no flush) push the data into the queue.
  // - On an output transfer pop the queue and compare. Empty queue: an unexpected output.
  //   Syntax: sent.push_back(x);  e = sent.pop_front();  sent.size()

  // ---------------- rr_arbiter ----------------

  // TODO 3: rr_arbiter: req, gnt, adv, an instance with N = 4, and int wait_cnt[4] for the fairness check.

  // ---------------- uart_tx ----------------

  // TODO 4: uart_tx: use CLK_HZ 1_000_000 and BAUD 100_000 so that a bit lasts 10 cycles. Signals ud, uv,
  //   urdy, tx, and a queue u_sent of bytes that were handed to it.

  // TODO 5: A UART receiver, a named initial block with a forever loop.
  // - Wait for the falling edge of tx, go half a bit further, check that the start bit is still 0.
  // - Eight times: wait one bit time and sample tx into b[k]. Then check the stop bit.
  // - Compare the byte with the front of u_sent.
  //   Syntax: @(negedge tx);  repeat (DIV) @(posedge clk);

  initial begin
    // TODO 6: Release reset. pipe_reg part 1: 100 items with ordy always high. All 100 must have come out.

    // TODO 7: pipe_reg part 2: 2000 cycles of random iv and ordy (keep iv and id stable while iv is high and
    //   ir is low). In the middle, one flush: it drops the held item, so empty the queue too. At the end
    //   drain, and check that nothing is left.

    // TODO 8: rr_arbiter.
    // - All four requesting: grants rotate 0, 1, 2, 3, 0 and so on, one per cycle.
    // - Only 1 and 3: they alternate.
    // - 1000 random cycles where a request stays until granted: nobody waits more than 3 grants.

    // TODO 9: uart_tx: send 0x00, 0xFF, 0x55, 0xA5 and 20 random bytes back to back (hold uv until urdy).
    //   All 24 must arrive.

    // TODO 10: PASS or FAIL.

    $finish;
  end

  // TODO 11: One more check in an always block: tx is never X after reset.
  //   Syntax: $isunknown(tx)
endmodule
