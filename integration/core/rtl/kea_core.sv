// kea_core: Lab 3.7. The ports are the ones on the lab page; everything inside is yours.
module kea_core
  import cpu_pkg::*, ooo_pkg::*;
#(parameter xlen_t RESET_PC = 64'h8000_0000) (
  input  logic        clk, rst_n,
  output logic        im_req_valid,
  input  logic        im_req_ready,
  output xlen_t       im_req_addr,
  input  logic        im_resp_valid,
  input  logic [63:0] im_resp_data,
  input  logic        im_resp_fault,
  output logic        dm_req_valid,
  input  logic        dm_req_ready,
  output logic        dm_req_we,
  output xlen_t       dm_req_addr,
  output logic [63:0] dm_req_wdata,
  output logic [7:0]  dm_req_wstrb,
  output logic [1:0]  dm_req_size,
  input  logic        dm_resp_valid,
  input  logic [63:0] dm_resp_data,
  output logic [1:0]  tr_valid,
  output xlen_t       tr_pc [2],
  output logic [31:0] tr_instr [2],
  output logic [1:0]  tr_rd_we,
  output logic [4:0]  tr_rd [2],
  output xlen_t       tr_wdata [2],
  output logic        halt,
  output logic [4:0]  halt_cause,
  output xlen_t       halt_pc
);
  // TODO
endmodule
