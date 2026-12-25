// Physical register file: the one place where values live in an out-of-order core. Rename only hands out its
// numbers. NR read ports, NW write ports. Write-through: a read in the same cycle as the write sees the new
// value, which saves one bypass path in the core. Register 0 reads as zero. In Phase 6 a second instance holds
// the f registers. Practises: unpacked array ports, nested loops, overriding defaults inside always_comb.
module prf
  import cpu_pkg::*;
  import ooo_pkg::*;
#(parameter int NR = 8, parameter int NW = 4, parameter int N = NUM_PREGS)   // the FP file is a second instance (Lab 6)
(
  input  logic  clk,
  input  preg_t raddr [NR],
  output xlen_t rdata [NR],
  input  logic  we    [NW],
  input  preg_t waddr [NW],
  input  xlen_t wdata [NW]
);

  // TODO 1: localparam BW = $clog2(NUM_PREGS), the storage mem (N entries of xlen_t), and the read ports in
  //   one always_comb: for every port start with mem[...], then let any write port with the same number
  //   override it, then force 0 for register 0. Index mem with the low BW bits only (Phase 6 adds a class bit
  //   on top).

  // TODO 2: The write ports: one always_ff, no reset, a loop over NW.

`ifndef SYNTHESIS

  // TODO 3: An assertion that no two write ports write the same register (other than p0) in one cycle. In a
  //   correct core each physical register has exactly one producer, so this check finds rename bugs early.
  //   Syntax: assert (cond) else $error("format", args);   inside always @(posedge clk)

`endif
endmodule
