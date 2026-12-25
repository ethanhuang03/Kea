// UART, compatible with the 16550 that every Linux knows. Registers one byte apart, 16-byte FIFOs, 8 data bits,
// 1 stop bit. Lab 5.3 has the register table. Register reads have side effects, so the exact byte address
// matters. Practises: a transmitter and a receiver with oversampling, a small interrupt controller.
`default_nettype none
module uart16550
  import axi_pkg::*;
(
  input  logic       clk,
  input  logic       rst_n,
  input  axil_req_t  req,
  output axil_resp_t resp,
  output logic       tx,
  input  logic       rx,
  output logic       irq
);

  // TODO 1: The registers ier, lcr, mcr, scr, dll, dlm; the flags fifo_en, oe (overrun), thre_ip; dlab =
  //   lcr[7]. Two FIFOs of 16 bytes with read pointer and count.

  // TODO 2: The baud tick: 16 ticks per bit. The divisor is {dlm, dll}; 0 counts as 1.

  // TODO 3: The transmitter: take a byte from the FIFO, shift {stop, data, start} out, 16 ticks per bit. In
  //   loopback (mcr[4]) the pin stays 1.

  // TODO 4: The receiver's input: two synchronizer flip-flops, or the transmitter in loopback.

  // TODO 5: The receiver: a 0 starts a frame. Sample every bit in its middle. Start bit gone in the middle: a
  //   glitch, forget it. No stop bit: drop the byte.

  // TODO 6: Bus decoding for single bytes. The interrupt source by priority: 6 overrun, 4 data received, 2
  //   transmitter empty, 1 none. irq. The status registers lsr and msr.

  // TODO 7: The read multiplexer with DLAB, the bus answers (repeat the byte in all lanes), and three events:
  //   THR written, RBR read, IIR read.

  // TODO 8: The sequential block with reset. FIFOs: push and pop may happen in the same cycle, so count with
  //   local variables.

      // TODO 9: The THRE interrupt is an event, not a level: set when the FIFO becomes empty or when it is
      //   enabled while empty; cleared by writing THR or by reading IIR while it is the reported source.

    // TODO 10: Register writes (FCR can clear the FIFOs), reading LSR clears oe, then the bus bits.
endmodule
`default_nettype wire
