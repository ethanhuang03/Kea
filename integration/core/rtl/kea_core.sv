// The Kea core: connects all units. The way of an instruction:
//   frontend -> 2 decoders -> rename and dispatch -> issue queue -> issue register -> register read and execute
//   -> writeback -> commit All signals between the units are declared, so this file is instances plus the logic
//   between them. Write it from top to bottom and compile after every TODO. Parts marked [Phase 5], [Phase 6],
//   [Phase 7] get a simple stand-in first; it is given in the TODO. Practises: big instances with .name
//   shorthand, generate loops, handshakes between units, what "back to back" costs.
`default_nettype none
module kea_core
  import cpu_pkg::*;
  import ooo_pkg::*;
  import mmu_pkg::*;
#(
  parameter xlen_t RESET_PC = 64'h8000_0000
) (
  input  logic        clk,
  input  logic        rst_n,
  // instruction memory (8-byte blocks, in-order responses)
  output logic        im_req_valid,
  input  logic        im_req_ready,
  output xlen_t       im_req_addr,
  input  logic        im_resp_valid,
  input  logic [63:0] im_resp_data,
  input  logic        im_resp_fault,
  // data memory (reads answered in order; writes have no response)
  output logic        dm_req_valid,
  input  logic        dm_req_ready,
  output logic        dm_req_we,
  output xlen_t       dm_req_addr,
  output logic [63:0] dm_req_wdata,
  output logic [7:0]  dm_req_wstrb,
  output logic [1:0]  dm_req_size,
  input  logic        dm_resp_valid,
  input  logic [63:0] dm_resp_data,
  // FENCE.I handshake with the caches (tie ack = req without caches)
  output logic        fencei_req,
  input  logic        fencei_ack,
  // commit trace (simulation)
  output logic [1:0]  tr_valid,
  output xlen_t       tr_pc    [2],
  output logic [31:0] tr_instr [2],
  output logic [1:0]  tr_rd_we,
  output logic [5:0]  tr_rd    [2],     // [5]: an f register (Lab 6)
  output xlen_t       tr_wdata [2],
  // cache miss events, for the performance counters (Lab 7.1)
  input  logic        ev_ic_miss,
  input  logic        ev_dc_miss,
  // interrupt lines (level)
  input  logic        irq_mtip,
  input  logic        irq_msip,
  input  logic        irq_meip,
  input  logic        irq_seip,
  // exception taken (for testbenches: Phase 3 programs never trap) and statistics
  output logic        halt,
  output logic [4:0]  halt_cause,
  output xlen_t       halt_pc,
  output logic [1:0]  priv,
  output logic        st_flush,
  output logic [1:0]  st_dispatch
);
  // ================================================================ global flush
  logic  flush;
  xlen_t redirect_pc;
  logic [NEV-1:0] ev;                // performance events, one bit per event per cycle (Lab 7.1)
  bp_upd_t bp_upd;
  bpfix_t  bp_fix;                   // from the ROB

  // Early branch recovery (Lab 7.3): one cycle after a mispredicted branch executes, everything
  // younger is squashed and the front end restarts. A commit-time flush in the same cycle comes
  // from an older instruction and wins.
  logic     rec;
  rob_idx_t rec_idx, rob_head;
  ckid_t    rec_ck;
  sq_ptr_t  rec_sqt;
  xlen_t    rec_pc;
  bpfix_t   rec_fix;
  bp_upd_t  rec_upd;                 // it also trains the predictor now: the refetched loop may meet the branch again at once
  logic     fe_redir;

  // TODO 1: fe_redir = flush or rec. function dead(rob_idx): this instruction dies in this cycle: flush, or
  //   rec and younger than rec_idx.

  // ================================================================ front end + decode
  logic [1:0]  fe_valid, fe_ready;
  fetch_pkt_t  fe_pkt [2];
  logic        f_req_valid, f_req_ready, f_resp_valid, f_resp_fault, f_resp_pf;
  xlen_t       f_req_addr;
  logic [63:0] f_resp_data;

  // TODO 2: The frontend. redirect = fe_redir. A flush comes from an older instruction than rec, so it wins:
  //   redirect_pc = flush ? redirect_pc : rec_pc, and the same for redirect_fix. bp_upd: rec_upd if valid,
  //   else bp_upd. [Phase 7] With CFG_RVC use frontend_c instead.

  // ================================================================ address translation
  xlen_t      satp;
  logic       mprv, sum, mxr, tlb_flush_csr;
  logic [1:0] mpp;
  logic       tlb_flush, it_en, dt_en, iptw_req, dptw_req;
  logic [1:0] dt_priv;
  xlen_t      iptw_va, dptw_va;
  ptw_res_t   ptw_res [2];
  logic       pw_req_valid, pw_req_ready, pw_resp_valid;
  xlen_t      pw_req_addr;

  // TODO 3: [Phase 5] immu, ptw and the three enables: it_en, dt_en, dt_priv. Until then connect f_* straight
  //   to im_*, and drive dt_en = 0, f_resp_pf = 0, ptw_res = '{default: '0}, and pw_req_valid = 0.

  uop_t du [2];
  logic       fp_on;                   // Lab 6: mstatus.FS != off, and fcsr.frm
  logic [2:0] frm;

  // TODO 4: Two decoders, one per slot. fp_on and frm come from the CSR unit later; drive them with 0 until
  //   then.

  // ================================================================ wakeup / writeback buses
  localparam int NWK = CFG_FPU ? 5 : 4;
  logic  wk_v [NWK];
  preg_t wk_p [NWK];
  wb_t   wb [NWK];                     // 0: ALU0/BR, 1: ALU1, 2: MD, 3: LD/AMO, 4: FPU (Lab 6)

  // ================================================================ checkpoints (Lab 7.3)
  // One per unresolved branch, while they last; a branch that finds none recovers at commit.
  logic [1:0] ck_take;
  ckid_t      ck_id [2];
  logic [N_CKPT-1:0] ck_v;
  rob_idx_t   ck_rob [N_CKPT];
  sq_ptr_t    ck_sqt [N_CKPT];
  bpsnap_t    ck_bp  [N_CKPT];
  logic       ck_cond [N_CKPT], ck_call [N_CKPT], ck_ret [N_CKPT];
  xlen_t      ck_link [N_CKPT];
  btype_e     ck_bt   [N_CKPT];

  // ================================================================ rename
  preg_t rn_prs1 [2], rn_prs2 [2], rn_prs3 [2], rn_prd [2], rn_old [2];
  logic  rn_rdy1 [2], rn_rdy2 [2], rn_rdy3 [2];
  logic [1:0] rn_can, fire;

  logic [1:0]  cm_valid, cm_rd_we, cm_store;
  logic [5:0]  cm_rd [2];
  preg_t       cm_prd [2], cm_old_prd [2];
  xlen_t       cm_pc [2], cm_wdata [2];
  logic [31:0] cm_instr [2];

  preg_t      xn_prs1 [2], xn_prs2 [2], xn_prd [2], xn_old [2];
  logic       xn_rdy1 [2], xn_rdy2 [2];
  logic [1:0] xn_can;

  // TODO 5: Rename for the x registers: fire is the dispatch decision below, wk_* the wakeup buses, cm_* from
  //   the ROB.

  // TODO 6: [Phase 6] A second rename for the f registers, and a choice per operand. Until then: rn_can =
  //   xn_can, every rn_x = xn_x, rn_prs3 = 0, rn_rdy3 = 1.

  // ================================================================ CSR unit wires
  logic       irq_pending;
  logic [4:0] irq_cause;

  // ================================================================ dispatch
  typedef enum logic [2:0] {Q_NONE, Q_INT, Q_MD, Q_MEM, Q_FP} q_e;

  // TODO 7: function qsel(fu): which queue. ALU, BR, CSR: Q_INT. MD: Q_MD. LD, ST, AMO: Q_MEM. SYS: Q_NONE.
  //   [Phase 6] FP: Q_FP.

  rob_idx_t   rob_tail [2];
  logic [1:0] rob_space;
  logic       rob_empty;
  sq_ptr_t    sq_tail [2];
  logic [1:0] sq_space, sq_alloc;
  logic       sq_empty;
  logic [1:0] sp_int, sp_md, sp_mem, sp_fp;
  logic       ser_pend;

  q_e q0, q1;

  // TODO 8: q0 and q1, the queues of the two slots. function has_space(queue, the four space vectors, n): room
  //   for n more in this queue. Q_NONE always has room.

  logic ok0, ok1;

  // TODO 9: The dispatch decision, the heart of the core. Slot 0 goes if: valid, no redirect, no serializing
  //   instruction in progress (ser_pend), no interrupt pending, and there is space in the ROB, a physical
  //   register, space in its queue, and a store queue entry if it is a store. A serializing instruction also
  //   waits for an empty ROB. Slot 1 goes only if slot 0 goes, neither serializes, and there is room for both.
  //   fire = fe_ready = st_dispatch = {ok1, ok0}. sq_alloc = the slots that fire and are stores.

  ruop_t ru [2];

  // TODO 10: Build the two ruop_t: the decoded uop, renamed registers, ROB index, store queue pointer,
  //   checkpoint.

  // TODO 11: ser_pend: set when a serializing instruction dispatches, cleared when it commits or on flush.

  br_res_t br_q;

  // TODO 12: [Phase 7] Checkpoints and early recovery. Until then: ck_take = 0, ck_id = '{0, 0}, rec = 0 and
  //   all rec_* = 0.

  // ================================================================ issue queues
  logic  int_iv [2], md_iv [1], mem_iv [1];
  ruop_t int_iu [2], md_iu [1], mem_iu [1];
  logic [2:0] int_is [2], mem_is [1];
  logic [1:0] md_is [1];
  logic  int_pe [2], md_pe [1], mem_pe [1];
  logic  mem_rel_v [2], mem_rpl_v [2], lsu_busy;
  logic [2:0] mem_rel_s [2], mem_rpl_s [2];
  ruop_t ent8 [8];
  ruop_t ent4 [4];
  logic [7:0] env_i, env_m;
  logic [3:0] env_d;

  // TODO 13: Three issue queues: IQ_INT entries with 2 ports and P1_ALU_ONLY; IQ_MD entries with 1 port;
  //   IQ_MEM entries with 1 port and KEEP. ins_valid only for slots that fire into that queue. Tie the release
  //   and replay ports of the first two to 0, ext_ok to all ones.

  // TODO 14: The wakeup buses. Ports 0 and 1: an integer operation broadcasts its register in the cycle in
  //   which it is selected; its consumer then reads the result from the write-through register file two cycles
  //   later. That is back-to-back issue. Ports 2 and 3: multiply/divide and loads broadcast with their
  //   writeback. Think about it: why would waking consumers of a load at select be wrong?

  // ================================================================ issue registers
  typedef struct packed { logic v; ruop_t u; logic [2:0] slot; } isr_t;
  isr_t i0_q, i1_q, imd_q, imem_q;
  logic md_rdy;

  // TODO 15: port_en: the integer and memory ports always accept; the MD port only if its issue register is
  //   free or md_rdy. Then the four issue registers. An instruction that is dead does not enter. imd_q holds
  //   its operation until the unit is ready.

  // ================================================================ physical register file
  localparam int NRD = CFG_FPU ? 9 : 8;  // the FP queue reads one x register (moves, conversions)
  preg_t pr_a [NRD];
  xlen_t pr_d [NRD];
  logic  pw_e [NWK];
  preg_t pw_a [NWK];
  xlen_t pw_d [NWK];

  // TODO 16: The register file: read addresses from the four issue registers (two each), write ports from wb.
  //   [Phase 6] f registers do not write here.

  // ================================================================ integer pipes
  xlen_t a0, b0, a1, b1, r0s1, r0s2, r1s1, r1s2, y0, y1;

  // TODO 17: The two integer pipes. Operand a by a_sel (register, PC, zero), operand b = immediate or
  //   register. Two alu instances.

  // branch unit (port 0)
  logic  bt, bmis;
  xlen_t btgt, bnpc, pc4;

  // TODO 18: pc4, the address after the branch, is the link value. The branch unit on port 0.

  wb_t     w0_q, w1_q;
  exc_t    xc2_q;

  // CSR instructions execute on port 0 (they are alone in the ROB)
  logic  csr_ex, csr_ill, csr_src_zero;
  xlen_t csr_rdata, csr_src;

  // TODO 19: CSR instructions run on port 0: csr_ex, the source (rs1 or the 5-bit immediate in rs1's place)
  //   and csr_src_zero.

  // TODO 20: The writeback registers of both pipes and br_q, with asynchronous reset. Port 0 writes pc4 for a
  //   branch, csr_rdata for a CSR instruction, else the ALU's result. xc2_q: an illegal CSR access (cause 2),
  //   or a taken branch to an address that is not a multiple of 4 (cause 0). Dead instructions write nothing.

  // ================================================================ multiply/divide pipe
  // The op waits in imd_q until the unit is ready. Its source registers cannot change while it
  // waits (they are freed only when a younger instruction commits), so the PRF is read every cycle.
  wb_t   wmd_q;

  // TODO 21: Multiply and divide: the instance reads imd_q; kill = dead. Its result goes through the register
  //   wmd_q to wb[2].

  // ================================================================ floating point (Lab 6)
  xlen_t st_data;                            // FSW and FSD take their data from the f registers

  // TODO 22: [Phase 6] The FP queue, register file and unit. Until then: sp_fp = 2'b11 and st_data = pr_d[7].

  // ================================================================ load/store unit
  logic        l_req_valid, l_req_ready, l_req_we, l_resp_valid;
  xlen_t       l_req_addr;
  logic [63:0] l_req_wdata;
  logic [7:0]  l_req_wstrb;
  logic [1:0]  l_req_size;
  logic     st_done;
  rob_idx_t st_rob;
  exc_t     lsu_xc;
  wb_t      lsu_wb;

  // TODO 23: The LSU. Its memory port goes to the l_* signals.

  // data-memory port shared by the LSU and the walker; responses (reads only) return in order,
  // so a small FIFO of owner bits routes each one
  logic [7:0] own_q;           // shift register of owners, oldest at bit 0
  logic [3:0] own_n;
  logic       rd_fire;

  // TODO 24: One data memory port for the LSU and [Phase 5] the page walker. The walker has priority. Reads
  //   are answered in order, so a shift register of owner bits tells whose answer arrives. Without a walker:
  //   connect l_* to dm_* directly. wb[3] = lsu_wb.

  // ================================================================ reorder buffer + CSR unit
  logic [1:0] dp_done;
  logic       cm_cond, cm_misp;

  // TODO 25: dp_done: system instructions have nothing to execute, so they are complete at dispatch.

  logic       mret_ok, sret_ok, wfi_ok, sfence_ok;
  xlen_t      trap_vector, ret_pc, trap_tval, trap_epc;
  logic       trap_valid, trap_irq, do_mret, do_sret, do_sfence;
  logic [4:0] trap_cause;

  fpu_pkg::fflags_t cm_fflags;
  logic             cm_fpdirty;

  // TODO 26: The ROB.

  // TODO 27: [Phase 5] The CSR unit. Until then: priv = 3, irq_pending = 0, irq_cause, trap_vector, ret_pc,
  //   satp, csr_rdata = 0, csr_ill = 0, mret_ok and the other *_ok = 0, mprv, sum, mxr, mpp, tlb_flush_csr =
  //   0.

  // ================================================================ performance events (Lab 7.1)

  // TODO 28: [Phase 7] The performance events: one bit per event and cycle, see ev_e in ooo_pkg. Until then ev
  //   = 0.

  // ================================================================ trace / status

  // TODO 29: The commit trace, tlb_flush, and halt: an exception is taken (not an interrupt).

`ifndef SYNTHESIS
  // a committing instruction must have written its trace value through a WB port

  // TODO 30: An assertion: slot 1 never commits without slot 0.

`endif
endmodule
`default_nettype wire
