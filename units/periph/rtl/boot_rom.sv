// boot_rom: Lab 5.4. The ports are the ones on the lab page; everything inside is yours.
module boot_rom
  import axi_pkg::*;
#(parameter string INIT = "boot_rom.hex") (
  input  logic       clk, rst_n,
  input  axil_req_t  req,
  output axil_resp_t resp
);
  // TODO
endmodule
