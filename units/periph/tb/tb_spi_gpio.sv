// Bench for SPI and GPIO: the SPI master against a slave model in all four modes, polled and with interrupts as
// Linux does it; GPIO data, directions, edges. Practises: bus tasks with default arguments, measuring time
// between edges, a real driver's sequence as a test.
module tb_spi_gpio;
  import axi_pkg::*;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  // TODO 1: Lite structs for both devices, pins, the two DUTs, the slave model with its mode, counters, and a
  //   check task.

  // TODO 2: Tasks wr(device, address, value, strobes) and rd(device, address, value) on the 64-bit bus: the
  //   half by address bit 2.

  // TODO 3: At every SCK edge inside a byte: the time since the last edge must be at least one half period.

  // TODO 4: task xfer(n bytes, baud, use_irq): set baud and mode, fill the slave's answer queue with random
  //   bytes, select the slave.

    // TODO 5: Two ways to run it. With interrupts: the order of tiny_spi_irq() in Linux: write a byte or
    //   two, enable TXR, on every interrupt read one byte and write the next. Polled: write a byte, wait for
    //   STATUS bit 0, read it.

  // TODO 6: With interrupts there must be no gaps between bytes. Then compare what the slave received with
  //   what you sent.

  // TODO 7: Reset values. Then per mode five transfers of different length, rate and style.

    // TODO 8: GPIO: directions, outputs, a single byte strobe, inputs, no interrupt without an enable,
    //   rising and falling edges, write 1 to clear.

  // TODO 9: Add the slave's own errors, print the counts, PASS or FAIL.

  // TODO 10: A second initial block stops a hanging test after 5 ms.
endmodule
