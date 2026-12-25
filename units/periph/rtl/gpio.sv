// 32 GPIO pins with edge interrupts.
//   0x00 DIR (1 = output)   0x04 DAT (read pins, write outputs)   0x08 RISE_IE   0x0c FALL_IE   0x10 PEND (write
//   1 to clear) Practises: synchronizers, edge detection, write-1-to-clear.
`default_nettype none
module gpio
  import axi_pkg::*;
(
  input  logic        clk,
  input  logic        rst_n,
  input  axil_req_t   req,
  output axil_resp_t  resp,
  input  logic [31:0] pin_i,
  output logic [31:0] pin_o,
  output logic [31:0] pin_oe,
  output logic        irq
);

  // TODO 1: Registers, and the write decoding for a 32-bit register on a 64-bit bus: half by address bit 2,
  //   the byte strobes as a bit mask wm, clr = the bits to clear in PEND.

  // TODO 2: The bus answers.

  // TODO 3: Reset; three flip-flops per pin (two to synchronize, one for the edge); pend: a new edge wins over
  //   a clear in the same cycle.

    // TODO 4: Register writes through the mask, and reads.
endmodule
`default_nettype wire
