// sram_1rw: Lab 4.2. The ports are the ones on the lab page; everything inside is yours.
module sram_1rw #(parameter int DEPTH = 64, WIDTH = 64, NBE = 8) (
  input  logic                     clk, en, we,
  input  logic [$clog2(DEPTH)-1:0] addr,
  input  logic [WIDTH-1:0]         wdata,
  input  logic [NBE-1:0]           wbe,
  output logic [WIDTH-1:0]         rdata
);
  // TODO
endmodule
