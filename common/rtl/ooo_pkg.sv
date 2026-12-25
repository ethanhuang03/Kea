// The core's parameters and the types that travel between its stages. Given; read it with Lab 3.0. Fields for
// Phases 6 and 7 are here from the start, so that no port changes later: drive them with zero until then.
package ooo_pkg;
  import cpu_pkg::*;

  // Switches for the later phases. Change 0 to 1 when a lab tells you to. The programs script reads
  // CFG_FPU and CFG_RVC here and builds its programs for the same instruction set.
  localparam bit CFG_FPU   = 0;    // Lab 6:   F and D
  localparam bit CFG_PERF  = 0;    // Lab 7.1: event counters mhpmcounter3..10
  localparam bit CFG_GSH   = 0;    // Lab 7.2: gshare branch prediction
  localparam bit CFG_EARLY = 0;    // Lab 7.3: recovery as soon as the branch executes
  localparam bit CFG_NBDC  = 0;    // Lab 7.4: non-blocking D-cache
  localparam bit CFG_RVC   = 0;    // Lab 7.5: compressed instructions

  // Hardware performance counters: event numbers for mhpmevent3..10
  localparam int NEV = 16;
  typedef enum logic [3:0] {EV_NONE, EV_ROB_FULL, EV_INTQ_FULL, EV_MDQ_FULL, EV_MEMQ_FULL, EV_SQ_FULL, EV_NO_PREG,
                            EV_FE_EMPTY, EV_BR_COND, EV_BR_MISP, EV_IC_MISS, EV_DC_MISS, EV_LD_REPLAY, EV_FLUSH,
                            EV_EARLY, EV_NO_CKPT} ev_e;

  localparam int GHR_W     = 12;
  localparam int N_CKPT    = 4;
  typedef logic [GHR_W-1:0] ghr_t;
  typedef logic [1:0]       ckid_t;
  // predictor state seen by an instruction when it was fetched; needed to train and to repair
  typedef struct packed {
    ghr_t       ghr;             // history before this instruction
    logic       hit;             // the BTB knew it as a conditional branch, so it shifted the history
    logic [2:0] rtop;            // return-address stack top before this instruction
  } bpsnap_t;
  // what a redirect tells the front end about the instruction that caused it
  typedef struct packed {
    logic       v;               // 0: not a branch, leave history and stack alone
    ghr_t       ghr;             // history after it
    logic [2:0] rtop;            // stack top before it
    logic       call, ret;
    xlen_t      link;            // return address if it is a call
  } bpfix_t;

  localparam int NUM_PREGS = 64;
  localparam int NUM_FPREGS = 48;      // Lab 6
  localparam int ROB_DEPTH = 32;
  localparam int IQ_INT    = 8;
  localparam int IQ_MD     = 4;
  localparam int IQ_MEM    = 8;
  localparam int IQ_FP     = 6;
  localparam int SQ_DEPTH  = 8;
  localparam int FB_DEPTH  = 8;
  localparam int BTB_SETS  = 64;
  localparam int BHT_SIZE  = 512;
  localparam int RAS_DEPTH = 8;

  // physical register number; with an FPU the top bit is the class (1 = floating point)
  localparam int PREG_W = $clog2(NUM_PREGS) + (CFG_FPU ? 1 : 0);
  typedef logic [PREG_W-1:0] preg_t;
  function automatic logic is_fp(preg_t p);
    return CFG_FPU && p[PREG_W-1];
  endfunction
  typedef logic [$clog2(ROB_DEPTH)-1:0] rob_idx_t;
  typedef logic [$clog2(SQ_DEPTH):0]    sq_ptr_t;   // with wrap bit

  typedef enum logic [3:0] {FU_ALU, FU_BR, FU_MD, FU_LD, FU_ST, FU_AMO, FU_SYS, FU_CSR, FU_FP} fu_e;
  typedef enum logic [1:0] {A_RS1, A_PC, A_ZERO} asel_e;
  typedef enum logic [1:0] {BT_COND, BT_JUMP, BT_CALL, BT_RET} btype_e;
  // FU_SYS sub-operations (Phase 3 handles only NOP-like fences and exceptions; CSRs in Phase 5)
  typedef enum logic [3:0] {SYS_NONE, SYS_FENCE, SYS_FENCEI, SYS_ECALL, SYS_EBREAK, SYS_CSR,
                            SYS_MRET, SYS_SRET, SYS_WFI, SYS_SFENCE} sys_e;

  typedef struct packed {
    xlen_t       pc;
    logic [31:0] instr;
    logic        pred_taken;
    xlen_t       pred_npc;      // predicted next PC of this instruction
    logic        fault;         // instruction fetch fault (Phase 5)
    logic        pf;            // ... and it is a page fault (else an access fault)
    logic        is_c;          // 16-bit instruction (Lab 7.5)
    bpsnap_t     bp;            // predictor snapshot (Labs 7.2, 7.3)
  } fetch_pkt_t;

  typedef struct packed {
    xlen_t       pc;
    logic [31:0] instr;
    fu_e         fu;
    alu_op_e     alu_op;
    logic        is_w;
    asel_e       a_sel;
    logic        b_imm;
    xlen_t       imm;
    logic [2:0]  f3;            // branch condition / memory size+sign / md op / csr op
    logic        is_jal;
    logic        is_jalr;
    btype_e      btype;
    logic [4:0]  amo_op;        // funct5 for AMO/LR/SC
    logic [4:0]  rs1, rs2, rd;
    logic        uses_rs1, uses_rs2, rd_we;
    logic        f1, f2, fd;    // rs1, rs2, rd name an f register (Lab 6; zero without an FPU)
    logic        uses_rs3;      // rs3 is always an f register
    logic [4:0]  rs3;
    fpu_pkg::fctl_t fc;
    logic        serialize;
    sys_e        sys;
    logic        exc;
    logic [4:0]  exc_cause;
    xlen_t       pred_npc;
    logic        is_c;
    bpsnap_t     bp;
  } uop_t;

  typedef struct packed {
    uop_t     u;
    preg_t    prs1, prs2, prs3, prd, old_prd;
    rob_idx_t rob_idx;
    sq_ptr_t  sq_ptr;           // stores: own entry; loads/AMOs: SQ tail at dispatch (first younger store)
    logic     ck_v;             // this branch owns a checkpoint (Lab 7.3)
    ckid_t    ck_id;
  } ruop_t;

  // What the FP queue carries of a ruop_t (Phase 6)
  typedef struct packed {
    fpu_pkg::fctl_t fc; preg_t prs1, prs2, prs3, prd; logic rd_we; rob_idx_t rob_idx;
  } fp_pay_t;
  function automatic fp_pay_t to_fp(ruop_t r);
    return '{fc: r.u.fc, prs1: r.prs1, prs2: r.prs2, prs3: r.prs3, prd: r.prd, rd_we: r.u.rd_we, rob_idx: r.rob_idx};
  endfunction

  typedef struct packed {
    logic     valid;
    preg_t    prd;
    logic     rd_we;
    xlen_t    data;
    rob_idx_t rob_idx;
    fpu_pkg::fflags_t fl;       // Lab 6: exception flags, kept in the ROB until commit
  } wb_t;

  typedef struct packed {
    logic       valid;
    rob_idx_t   rob_idx;
    logic [4:0] cause;
    xlen_t      tval;
  } exc_t;

  // physical memory attributes: what exists, and what may be cached
  function automatic logic pma_exists(xlen_t a);
    return (a >= 64'h8000_0000 && a < 64'h8800_0000) ||     // DRAM
           (a >= 64'h1000 && a < 64'h2000) ||               // boot ROM
           (a >= 64'h0200_0000 && a < 64'h0201_0000) ||     // CLINT
           (a >= 64'h0c00_0000 && a < 64'h1000_0000) ||     // PLIC
           (a >= 64'h1000_0000 && a < 64'h1000_3000);       // UART, SPI, GPIO
  endfunction

  typedef struct packed {
    logic     valid;
    rob_idx_t rob_idx;
    logic     mispredict;
    logic     taken;
    xlen_t    target;           // actual next PC
    xlen_t    pc;
    logic     is_c;
    logic     early;            // recovers now, from checkpoint ck_id (then nothing is left for commit)
    logic     ck_v;
    ckid_t    ck_id;
  } br_res_t;

  typedef struct packed {
    logic   valid;
    xlen_t  pc;
    logic   taken;
    xlen_t  target;
    btype_e btype;
    logic   is_cond;
    ghr_t   ghr;                // history the prediction used
    logic   is_c;
  } bp_upd_t;

  // Lab 7.3: squash everything younger than ROB index b (ages count from the head)
  function automatic logic younger(rob_idx_t x, rob_idx_t b, rob_idx_t head);
    rob_idx_t ax, ab;
    ax = x - head; ab = b - head;
    return ax > ab;
  endfunction
  function automatic ghr_t ghr_next(bpsnap_t s, logic cond, logic taken);
    return (cond && (s.hit || taken)) ? {s.ghr[GHR_W-2:0], taken} : s.ghr;
  endfunction

  // memory map helpers
  function automatic logic is_dram(xlen_t a);
    return a >= 64'h8000_0000 && a < 64'h8800_0000;
  endfunction
  function automatic logic is_rom(xlen_t a);
    return a >= 64'h1000 && a < 64'h2000;
  endfunction

  function automatic logic is_link(logic [4:0] r);
    return r == 5'd1 || r == 5'd5;
  endfunction
endpackage
