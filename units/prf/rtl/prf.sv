// prf: Lab 3.4. The ports are the ones on the lab page; everything inside is yours.
module prf
  import cpu_pkg::*, ooo_pkg::*;
#(parameter int NR = 8, NW = 4) (
  input  logic  clk,
  input  preg_t raddr [NR],
  output xlen_t rdata [NR],
  input  logic  we [NW],
  input  preg_t waddr [NW],
  input  xlen_t wdata [NW]
);
  // TODO
endmodule
