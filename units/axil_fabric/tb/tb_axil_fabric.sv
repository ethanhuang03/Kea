// Bench for bridge and demux together: random bursts from one master, three slaves with random timing, one
// address without a slave. Practises: processes in a generate loop, driving a protocol without UVM.
module tb_axil_fabric;
  import axi_pkg::*;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  // TODO 1: Three slaves with BASE and MASK, the structs, both DUTs, an axi_tap and axi_checker on the AXI
  //   side, counters, the error task.

  // TODO 2: The slaves, one initial block each in a generate loop: 512 words, random ready and answer time.
  //   Slave 0 refuses writes with SLVERR, like a boot ROM. Check that only its own addresses arrive.

  // TODO 3: The reference memory, function slave(address), function beat(address, size, k, fixed).

  // TODO 4: 6000 transactions: random slave (or none), size, length, INCR or FIXED; sometimes a write and a
  //   read are offered together.

      // TODO 5: A write: hand over AW, then the beats with legal strobes (update the reference), then
      //   check ID and response of B.

    // TODO 6: A read: check data in the addressed lanes, last, ID and response.

  // TODO 7: Print the counts, coverage holes, PASS or FAIL. A second initial block stops the test after 50 ms.
endmodule
