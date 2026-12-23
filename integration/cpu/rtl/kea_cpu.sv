// kea_cpu: Lab 4.3. The ports are the ones on the lab page; everything inside is yours.
module kea_cpu
  import cpu_pkg::*, axi_pkg::*;
#(parameter xlen_t RESET_PC = 64'h8000_0000) (
  input  logic        clk, rst_n,
  output axi_req_t    mem_req,
  input  axi_resp_t   mem_resp,
  output axi_req_t    io_req,
  input  axi_resp_t   io_resp,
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
