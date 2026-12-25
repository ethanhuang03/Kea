// The "bad master": +case=0 is legal traffic, every other case breaks one rule. The script runs all of them and
// expects exactly the matching assertion to fire. Writing illegal traffic on purpose is how you know that a
// checker works. Practises: tasks with default arguments, a case per scenario.
module tb_axi_checker;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;
  axi_if a (clk, rst_n);
  axi_checker #(.MAXOUT(2)) u_chk (a);

  // TODO 1: The case number c.

  // TODO 2: task idle: every signal to a legal idle value. task tick(n): wait n falling edges.

  // TODO 3: One task per channel: ar(len, address, burst, size), aw(...), r(last), w(last), b(). Each raises
  //   valid, waits one cycle without ready, then one with ready.
  //   Syntax: task automatic ar(int len, logic [31:0] ad = 32'h8000_0000, logic [1:0] b = 1, logic [2:0] sz =
  //   3);

  initial begin
    // TODO 4: Read +case, reset. Case 0, legal traffic: a read and a write of 4 beats; write data before the
    //   address; the address in the middle of the data; a WRAP burst; the last word of a 4 KB page; two open
    //   reads.

    // TODO 5: Cases 1 to 5 change or drop a payload on AW, W, B, AR, R while waiting. 6 and 7: size 4. 8 and
    //   9: WRAP with 3 beats. 10 and 11: across 4 KB. 12: rlast missing or early. 13: the same for wlast,
    //   14: with the data first. 15: R without a read. 16: B without a write. 17: B before the last beat.
    //   18: three open reads with MAXOUT = 2.

    // TODO 6: Wait a little, print "CASE n DONE", $finish.
  end
endmodule
