// Find first set: the index of the lowest 1 in req. Combinational. The free list, the issue queues and the
// arbiter all use it. Practises: for loops in always_comb, part selects, defaults.
`default_nettype none
module ffs #(
  parameter int unsigned N = 16
) (
  input  logic [N-1:0]         req,
  output logic [$clog2(N)-1:0] idx,
  output logic                 valid
);

  // TODO 1: One always_comb block.
  // - Give idx and valid their defaults first (0 and 0).
  // - Loop over all N bits. When req[i] is set, write idx and set valid.
  // - The last write wins, so choose the loop direction that makes the lowest bit win.
  //   Syntax: for (int i = ...; ...; ...) begin ... end; i is 32 bits, so cut it to size: i[$clog2(N)-1:0].
endmodule
`default_nettype wire
