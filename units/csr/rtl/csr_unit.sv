// csr_unit: Lab 5.1. The ports are the ones on the lab page; everything inside is yours.
module csr_unit
  import cpu_pkg::*;
(
  input  logic        clk, rst_n,
  input  logic        ex_valid,
  input  logic [11:0] ex_addr,
  input  logic [2:0]  ex_op,
  input  xlen_t       ex_src,
  input  logic        ex_src_zero,
  output xlen_t       ex_rdata,
  output logic        ex_illegal,
  input  logic [1:0]  cm_count,
  input  logic        trap_valid, trap_irq,
  input  logic [4:0]  trap_cause,
  input  xlen_t       trap_tval, trap_epc,
  output xlen_t       trap_vector,
  input  logic        mret, sret,
  output xlen_t       ret_pc,
  output logic        mret_ok, sret_ok, wfi_ok, sfence_ok,
  input  logic        irq_mtip, irq_msip, irq_meip, irq_seip,
  output logic        irq_pending,
  output logic [4:0]  irq_cause,
  output logic [1:0]  priv,
  output xlen_t       satp,
  output logic        mprv, sum, mxr,
  output logic [1:0]  mpp,
  output logic        tlb_flush
);
  // TODO
endmodule
