// Boot ROM: 4 KB on AXI4-Lite, filled from a hex file. The smallest Lite slave; all other peripherals have the
// same bus side. Practises: the two-register pattern of a Lite slave, $readmemh in a module.
`default_nettype none
module boot_rom
  import axi_pkg::*;
#(
  parameter string INIT = "boot_rom.hex"
) (
  input  logic       clk,
  input  logic       rst_n,
  input  axil_req_t  req,
  output axil_resp_t resp
);

  // TODO 1: The array rom[512], loaded with $readmemh(INIT, rom); one bit "write answer waiting", one bit
  //   "read answer waiting", the read data.

  // TODO 2: The answers. A write is accepted when address and data are both there and no answer waits:
  //   aw_ready and w_ready together. A ROM answers a write with SLVERR.

  // TODO 3: The registers: set the waiting bit on acceptance, clear it on b_ready or r_ready. Read the word at
  //   ar_addr[11:3].
endmodule
`default_nettype wire
