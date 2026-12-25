// SPI master, all four modes, 8 bits per frame. The register map is the one that Linux's spi-oc-tiny driver
// expects.
//   0x00 RXDATA   0x04 TXDATA   0x08 STATUS (bit 0 all idle, bit 1 TXDATA empty; write: interrupt enables)
//   0x0c CONTROL (bit 0 CPHA, bit 1 CPOL)   0x10 BAUD: SCK = clk / (2 (BAUD + 1)) Practises: a shifter
//   controlled by half periods, one byte of buffering for gap-free transfers.
`default_nettype none
module tiny_spi
  import axi_pkg::*;
#(parameter int BW = 16) (
  input  logic       clk,
  input  logic       rst_n,
  input  axil_req_t  req,
  output axil_resp_t resp,
  output logic       sck,
  output logic       mosi,
  input  logic       miso,
  output logic       irq
);

  // TODO 1: Registers: holding register, shifter, received byte, flags, divider, half (0 to 15, half periods
  //   done). Status, irq, SCK = CPOL xor (busy and (half[0] xor CPHA)), MOSI = the shifter's top bit.

  // TODO 2: The bus side as in gpio.

  // TODO 3: tick: a half period ends. last: the 16th one. Then the sequential block with reset.

      // TODO 4: Register writes and reads.

    // TODO 5: The shifter. An even half period ends: sample MISO. An odd one ends: shift the sampled bit in.
    //   After the last one store the byte. Load the next byte in the same cycle if there is one, so that SCK
    //   has no gap.
endmodule
`default_nettype wire
