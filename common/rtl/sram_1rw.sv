// Single-port synchronous SRAM model for the cache arrays: one read or write per cycle, read data one cycle
// later. Practises: indexed part selects, inferred memory.
`default_nettype none
module sram_1rw #(
  parameter int DEPTH = 512,
  parameter int WIDTH = 64,
  parameter int NBE   = WIDTH / 8     // byte enables (WIDTH must be a multiple of 8 when NBE > 1)
) (
  input  logic                     clk,
  input  logic                     en,
  input  logic                     we,
  input  logic [$clog2(DEPTH)-1:0] addr,
  input  logic [WIDTH-1:0]         wdata,
  input  logic [NBE-1:0]           wbe,
  output logic [WIDTH-1:0]         rdata
);

  // TODO 1: localparam BW = bits per byte enable, and the storage mem with DEPTH words of WIDTH bits.

  // TODO 2: One always_ff without reset. When en is high: a write updates only the lanes whose wbe bit is set;
  //   a read loads rdata. rdata keeps its value on a write or when en is low.
  //   Syntax: x[b*BW +: BW] is the lane of BW bits that starts at b*BW.
endmodule
`default_nettype wire
