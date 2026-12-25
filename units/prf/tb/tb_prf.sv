// Bench for prf with 8 read and 4 write ports, against an array model. Practises: arrays of ports, automatic
// variables in loops, do-while.
module tb_prf;
  import cpu_pkg::*;
  import ooo_pkg::*;
  logic clk = 0;
  always #5 clk = ~clk;

  // TODO 1: The port arrays (ra, rd, we, wa, wd) and the DUT with NR = 8, NW = 4.

  // TODO 2: The model: an array of xlen_t. Counters for checks, errors and write-through hits.

  initial begin
    // TODO 3: Write every register once through port 0, so that the model has no unknown entries.

    // TODO 4: 50,000 random cycles.
    // - Up to four writes, with different numbers (redraw a duplicate). Eight random reads; often read a
    //   number written right now.
    // - After #1 compare every read port: p0 is 0, a register written in this cycle gives the new value,
    //   else the model's.
    // - After the clock edge copy the writes into the model.

    // TODO 5: Print the number of reads and of write-through hits (0 hits means the bench missed the point),
    //   then PASS or FAIL.

    $finish;
  end
endmodule
