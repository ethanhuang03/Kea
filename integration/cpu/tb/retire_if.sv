// Commit trace, accepted stores and interrupt pins as one interface. Given.
interface retire_if (input logic clk, input logic rst_n);
  logic [1:0] valid, rd_we; logic [63:0] pc [2], wdata [2]; logic [31:0] instr [2]; logic [5:0] rd [2];
  logic halt; logic [4:0] halt_cause; logic [63:0] halt_pc;
  logic st_valid; logic [63:0] st_addr, st_data;       // stores accepted by the D-cache
  logic mtip = 0, msip = 0, meip = 0, seip = 0;
endinterface
