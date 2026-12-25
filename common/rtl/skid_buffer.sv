// Two-entry skid buffer: full throughput although in_ready comes straight from a flop. Draw the states first:
// empty; one item in the output register; output and skid both full. Practises: control and data in separate
// always_ff blocks, priority of conditions.
`default_nettype none
module skid_buffer #(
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

  // TODO 1: Two valid bits, out_v_q and skid_v_q, and two registers of type T, out_q and skid_q.

  // TODO 2: out_valid and out_data come from the output register. in_ready = the skid register is empty, and
  //   nothing else.

  // TODO 3: in_fire and out_fire: the two handshakes.

  // TODO 4: The valid bits, with asynchronous reset. Reset and flush clear both.
  // - When the output register is free, or is being emptied now: refill it from the skid register if that
  //   holds an item (and free the skid), else from the input.
  // - Otherwise, if an item arrives: it goes into the skid register.

  // TODO 5: The data registers without reset, under the same conditions as the valid bits. Convince yourself
  //   why "skid full and a new item arrives" cannot happen.
endmodule
`default_nettype wire
