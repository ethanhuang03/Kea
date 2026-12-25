// One pipeline stage with a valid/ready handshake, one item deep, full throughput. Practises: a type parameter,
// separating control (reset) from payload (no reset).
`default_nettype none
module pipe_reg #(
  parameter type T = logic [63:0]
) (
  input  logic clk,
  input  logic rst_n,
  input  logic flush,
  input  logic in_valid,
  output logic in_ready,
  input  T     in_data,
  output logic out_valid,
  input  logic out_ready,
  output T     out_data
);

  // TODO 1: in_ready: the stage can take an item when it is empty, or when its item leaves in this same cycle.

  // TODO 2: The valid flop out_valid, with asynchronous reset.
  // - Priority: reset, then flush (clears it, and wins over an accept in the same cycle), then load in_valid
  //   when in_ready.
  //   Syntax: always_ff @(posedge clk or negedge rst_n) if (!rst_n) ... else if ... else if ...

  // TODO 3: The payload flop out_data in its own always_ff @(posedge clk), without reset: load in_data on an
  //   accepted item.
  //   Why its own block: mixing reset and non-reset registers in one async-reset block does not synthesize
  //   cleanly.
endmodule
`default_nettype wire
