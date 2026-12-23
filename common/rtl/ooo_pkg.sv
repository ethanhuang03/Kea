// Out-of-order core: parameters and stage-to-stage types. The Core specification page is the reference.
// Lab 3.0 is yours: complete uop_t, ruop_t and fetch_pkt_t before Lab 3.1.
package ooo_pkg;
  import cpu_pkg::*;
 
  localparam int NUM_PREGS = 64;
  localparam int ROB_DEPTH = 32;
  localparam int IQ_INT    = 8;
  localparam int IQ_MD     = 4;
  localparam int IQ_MEM    = 8;
  localparam int SQ_DEPTH  = 8;
  localparam int FB_DEPTH  = 8;
  localparam int BTB_SETS  = 64;
  localparam int BHT_SIZE  = 512;
  localparam int RAS_DEPTH = 8;
 
  typedef logic [$clog2(NUM_PREGS)-1:0] preg_t;
  typedef logic [$clog2(ROB_DEPTH)-1:0] rob_idx_t;
  typedef logic [$clog2(SQ_DEPTH):0]    sq_ptr_t;     // with a wrap bit
 
  typedef enum logic [2:0] {FU_ALU, FU_BR, FU_MD, FU_LD, FU_ST, FU_AMO, FU_SYS, FU_CSR} fu_e;
  typedef enum logic [1:0] {BT_COND, BT_JUMP, BT_CALL, BT_RET} btype_e;
  typedef enum logic [3:0] {SYS_NONE, SYS_FENCE, SYS_FENCEI, SYS_ECALL, SYS_EBREAK, SYS_CSR,
                            SYS_MRET, SYS_SRET, SYS_WFI, SYS_SFENCE} sys_e;
 
  typedef struct packed {
    xlen_t       pc;
    logic [31:0] instr;
    // TODO: the prediction this instruction was fetched with, and the fault flag
  } fetch_pkt_t;
 
  typedef struct packed {
    xlen_t pc;
    fu_e   fu;
    // TODO: everything the later stages need (spec page, "Key internal types")
  } uop_t;
 
  typedef struct packed {
    uop_t     u;
    rob_idx_t rob_idx;
    // TODO: renamed registers and the store queue pointer
  } ruop_t;
 
  typedef struct packed {
    logic     valid;
    preg_t    prd;
    logic     rd_we;
    xlen_t    data;
    rob_idx_t rob_idx;
  } wb_t;
 
  typedef struct packed {
    logic     valid;
    rob_idx_t rob_idx;
    logic     mispredict;
    logic     taken;
    xlen_t    target;        // the actual next PC
  } br_res_t;
 
  typedef struct packed {
    logic   valid;
    xlen_t  pc;
    logic   taken;
    xlen_t  target;
    btype_e btype;
    logic   is_cond;
  } bp_upd_t;
 
  typedef struct packed {
    logic       valid;
    rob_idx_t   rob_idx;
    logic [4:0] cause;
    xlen_t      tval;
  } exc_t;
endpackage
