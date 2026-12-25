// AXI4 protocol checker: put one next to every AXI port. The rules come from the AXI specification (lecture
// L14). Practises: concurrent assertions, default clocking and disable, |-> and |=>, immediate assertions with
// messages. Name the assertions as given below: tb_axi_checker breaks each rule once and looks for exactly that
// name.
module axi_checker #(parameter int MAXOUT = 4) (axi_if a);

  // TODO 1: Default clocking on the clock and default disable while rst_n is low, so that the assertions below
  //   stay short.
  //   Syntax: default clocking cb @(posedge a.clk); endclocking   default disable iff (!a.rst_n);

  // TODO 2: The handshake rule, once per channel: valid without ready means that in the next cycle valid is
  //   still high and all payload signals are stable: a_aw_stable, a_w_stable, a_b_stable, a_ar_stable,
  //   a_r_stable. a_no_x: no valid or ready is ever X.

  // TODO 3: Legal bursts. a_aw_size, a_ar_size: size at most 3 (8 bytes). a_ar_wrap, a_aw_wrap: WRAP bursts
  //   have 2, 4, 8 or 16 beats. a_ar_4k, a_aw_4k: an INCR burst never crosses a 4 KB boundary.

  // TODO 4: For the counting rules keep a small model: queues r_len (accepted reads), w_len (accepted write
  //   addresses), w_early (write data that finished before its address came), and counters r_beat, w_beat,
  //   b_owed.

  // TODO 5: At every clock, answers first (they may only belong to earlier requests):
  // - a_b_unexp: a B needs a finished write. a_r_unexp: an R beat needs an accepted read.
  // - a_rlast: rlast is high exactly on beat number arlen.
  //   Syntax: a_rlast: assert (cond) else $error("a_rlast: beat %0d", r_beat);

    // TODO 6: Then requests: a_rout: at most MAXOUT reads are open. Match write data with addresses in both
    //   orders, and check a_wlast (or a_wlast_early when the data came first).
endmodule
