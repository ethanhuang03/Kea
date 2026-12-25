// Synchronous FIFO with a type parameter. First-word fall-through: pop_data shows the oldest entry without a
// request. Practises: unpacked arrays, wrap-bit pointers, generic types, an embedded assertion.
`default_nettype none
module fifo #(
  parameter type         T     = logic [63:0],
  parameter int unsigned DEPTH = 8
) (
  input  logic                   clk,
  input  logic                   rst_n,
  input  logic                   flush,
  input  logic                   push_valid,
  output logic                   push_ready,
  input  T                       push_data,
  output logic                   pop_valid,
  input  logic                   pop_ready,
  output T                       pop_data,
  output logic [$clog2(DEPTH):0] count
);

  // TODO 1: Declarations.
  // - localparam AW = address width. Storage mem: DEPTH entries of type T.
  // - Pointers wptr_q, rptr_q are AW+1 bits: the extra top bit tells full from empty. Then push, pop, full,
  //   empty.
  //   Syntax: T mem [DEPTH];

  // TODO 2: The combinational outputs, one assign each.
  // - empty: the pointers are equal. full: the addresses are equal and the wrap bits differ.
  // - push_ready = not full. It must not depend on pop_ready. pop_valid = not empty.
  // - push and pop are the two handshakes. pop_data reads the storage at rptr. count = wptr - rptr.

  // TODO 3: The pointers, in one always_ff with asynchronous reset. Reset and flush set both to 0 (flush wins
  //   over push and pop). Otherwise each advances on its own handshake.

  // TODO 4: The storage write, in a separate always_ff without reset: on a push, and not during a flush.

`ifndef SYNTHESIS

  // TODO 5: One assertion: count never exceeds DEPTH.

`endif
endmodule
`default_nettype wire
