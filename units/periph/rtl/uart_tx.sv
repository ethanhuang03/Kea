// UART transmitter, 8N1: start bit 0, eight data bits LSB first, stop bit 1. The line idles high. Practises:
// enum state types, the two-block FSM (always_comb next state, always_ff registers), unique case.
`default_nettype none
module uart_tx #(
  parameter int unsigned CLK_HZ = 50_000_000,
  parameter int unsigned BAUD   = 115_200
) (
  input  logic       clk,
  input  logic       rst_n,
  input  logic [7:0] data,
  input  logic       valid,
  output logic       ready,
  output logic       tx
);

  // TODO 1: localparams: DIV = clock cycles per bit (CLK_HZ / BAUD) and CW = bits needed to count to DIV.

  // TODO 2: The state type and the registers.
  // - An enum state_e of 2 bits: S_IDLE, S_START, S_DATA, S_STOP. Then state_q/_d of that type.
  // - cnt (CW bits, cycles in this bit), bit (3 bits, which data bit), sh (8 bits, shift register), each as _q
  //   and _d. And tick.
  //   Syntax: typedef enum logic [1:0] {A, B, C} name_e;

  // TODO 3: tick is high in the last cycle of a bit time. ready is high only in S_IDLE.

  // TODO 4: Next state and output, in one always_comb.
  // - Defaults first: every _d keeps its _q, tx = 1. cnt goes back to 0 in idle or on tick, else counts up.
  // - S_IDLE: on valid, take data into the shift register and go to S_START.
  // - S_START: tx = 0. On tick go to S_DATA and clear the bit counter.
  // - S_DATA: tx = bit 0 of the shift register. On tick shift right and count; after bit 7 go to S_STOP.
  // - S_STOP: tx = 1. On tick go back to S_IDLE.
  //   Syntax: unique case (state_q) S_IDLE: ...; default: ...; endcase

  // TODO 5: All registers in one always_ff with asynchronous reset: state to S_IDLE, the rest to 0.
endmodule
`default_nettype wire
