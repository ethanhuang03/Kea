// frontend: Lab 3.1. The ports are the ones on the lab page; everything inside is yours.
module frontend
  import cpu_pkg::*, ooo_pkg::*;
#(parameter xlen_t RESET_PC = 64'h8000_0000) (
  input  logic        clk, rst_n,
  input  logic        redirect,
  input  xlen_t       redirect_pc,
  input  bp_upd_t     bp_upd,
  output logic        imem_req_valid,
  input  logic        imem_req_ready,
  output xlen_t       imem_req_addr,
  input  logic        imem_resp_valid,
  input  logic [63:0] imem_resp_data,
  input  logic        imem_resp_fault,
  output logic [1:0]  out_valid,
  output fetch_pkt_t  out_pkt [2],
  input  logic [1:0]  out_ready
);
  // TODO
endmodule
