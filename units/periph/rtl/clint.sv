// CLINT: the timer and the software interrupt of one hart. msip at 0x0, mtimecmp at 0x4000, mtime at 0xbff8.
// Practises: byte strobes, a prescaler.
`default_nettype none
module clint
  import axi_pkg::*;
#(
  parameter int PRESCALE = 100
) (
  input  logic       clk,
  input  logic       rst_n,
  input  axil_req_t  req,
  output axil_resp_t resp,
  output logic       mtip,
  output logic       msip
);

  // TODO 1: mtime, mtimecmp, the prescaler counter, the two "answer waiting" bits, the read data. function
  //   merge(old, new, strobes): only bytes with a strobe change.

  // TODO 2: The bus answers as in boot_rom, but writes are OKAY. mtip = mtime >= mtimecmp.

  // TODO 3: Reset (mtimecmp to all ones, so that no interrupt comes) and the time: mtime counts once every
  //   PRESCALE clocks.

    // TODO 4: Writes and reads, selected by address bits 15:3. Unknown addresses: write nothing, read 0.
endmodule
`default_nettype wire
