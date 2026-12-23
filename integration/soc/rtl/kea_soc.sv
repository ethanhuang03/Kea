// kea_soc: Lab 5.4. The ports are the ones on the lab page; everything inside is yours.
module kea_soc
  import cpu_pkg::*, axi_pkg::*;
#(
  parameter string ROM_INIT = "boot_rom.hex",
  parameter int    MTIME_PRESCALE = 100
) (
  input  logic        clk, rst_n,
  output axi_req_t    mem_req,
  input  axi_resp_t   mem_resp,
  output logic        uart_tx,
  input  logic        uart_rx,
  output logic [1:0]  tr_valid,
  output xlen_t       tr_pc [2],
  output logic [31:0] tr_instr [2],
  output logic [1:0]  tr_rd_we,
  output logic [4:0]  tr_rd [2],
  output xlen_t       tr_wdata [2],
  output logic [1:0]  priv
);
  // TODO
endmodule
