// Interrupt inputs and outputs of the peripherals. Given.
interface periph_pin_if (input logic clk, input logic rst_n);
  logic [31:1] src = '0; logic [1:0] eip; logic mtip, msip, uirq;
endinterface
