// Control and status registers: machine and supervisor mode, traps, returns, interrupts, counters. This is what
// Linux talks to. CSR instructions read and write here from integer port 0. They are alone in the ROB, so no
// ordering problem exists. Traps and returns are requested by the ROB at commit. Names and bit positions come
// from the privileged specification; the table is in lecture L15. Practises: a long casez, fields spread over a
// register, one always_ff with priorities.
`default_nettype none
module csr_unit
  import cpu_pkg::*;
  import ooo_pkg::*;
(
  input  logic        clk,
  input  logic        rst_n,
  // ---------------- CSR instruction (execute stage of port 0)
  input  logic        ex_valid,
  input  logic [11:0] ex_addr,
  input  logic [2:0]  ex_op,          // funct3: 1 RW, 2 RS, 3 RC (5/6/7 immediate forms)
  input  xlen_t       ex_src,         // rs1 value or zero-extended zimm
  input  logic        ex_src_zero,    // rs1 = x0 / zimm = 0 (RS/RC then do not write)
  output xlen_t       ex_rdata,
  output logic        ex_illegal,
  // ---------------- commit side
  input  logic [NEV-1:0] ev,          // performance events, one bit each (Lab 7.1)
  input  fpu_pkg::fflags_t cm_fflags, // Lab 6: FP flags and state changes at commit
  input  logic        cm_fpdirty,
  output logic        fp_on,          // mstatus.FS is not off
  output logic [2:0]  frm,
  input  logic [1:0]  cm_count,       // instructions retired this cycle (minstret)
  input  logic        trap_valid,     // take a trap now
  input  logic        trap_irq,       // 1 = interrupt
  input  logic [4:0]  trap_cause,
  input  xlen_t       trap_tval,
  input  xlen_t       trap_epc,
  output xlen_t       trap_vector,    // where the trap goes (valid with trap_valid)
  input  logic        mret,           // commit an MRET / SRET (legality checked below)
  input  logic        sret,
  output xlen_t       ret_pc,         // mepc or sepc
  // legality of privileged instructions at the ROB head
  output logic        mret_ok, sret_ok, wfi_ok, sfence_ok,
  // ---------------- interrupts
  input  logic        irq_mtip, irq_msip, irq_meip, irq_seip,
  output logic        irq_pending,    // an enabled interrupt is pending
  output logic [4:0]  irq_cause,
  // ---------------- state for translation
  output logic [1:0]  priv,
  output xlen_t       satp,
  output logic        mprv, sum, mxr,
  output logic [1:0]  mpp,
  output logic        tlb_flush       // satp written (no ASIDs: flush on every write)
);
  localparam logic [1:0] PRV_U = 2'd0, PRV_S = 2'd1, PRV_M = 2'd3;

  // TODO 1: The state. Keep mstatus as single fields (sie, mie, spie, mpie, spp, mpp, fs, mprv, sum, mxr, tvm,
  //   tw, tsr), not as 64 bits. The others: mtvec, stvec, mepc, sepc, mcause, scause, mtval, stval, mscratch,
  //   sscratch, satp, medeleg (16 bits), mideleg and mie (12 bits), the software interrupt bits ssip, stip,
  //   seip_sw, mcounteren and scounteren.

  // TODO 2: Counters: mcycle, minstret, mcountinhibit (11 bits; only bits 0 and 2 are writable until Phase 7),
  //   menvcfg and senvcfg bit 0. [Phase 7] hpm[3:10] and hpmev[3:10]. Until then set both to 0.

  // TODO 3: [Phase 6] fflags and frm. Outputs: fp_on (0 until Phase 6), frm, priv, satp, mprv, sum, mxr, mpp.

  // TODO 4: Registers that are put together from fields: mstatus_v; sstatus_v = the same with a mask; mip_v
  //   from the software bits and the interrupt lines. MISA: RV64 with I, M, A, S, U (C and F, D when their
  //   options are on). Bits of mstatus: SIE 1, MIE 3, SPIE 5, MPIE 7, SPP 8, MPP 12:11, FS 14:13, MPRV 17, SUM
  //   18, MXR 19, TVM 20, TW 21, TSR 22, UXL 33:32 = 2, SXL 35:34 = 2, SD 63 = (FS == 3).

  // TODO 5: function ctr_ok(index): may the current mode read this counter? M always; S if mcounteren allows;
  //   U if scounteren also allows.

  // TODO 6: The read multiplexer, a casez over the address. It gives the value rv and whether the register
  //   exists. sie and sip are views of mie and mip through mideleg. mhpm counters 3 to 31 and the ID registers
  //   exist and read 0. There is no PMP.
  //   Syntax: 12'hb0a, 12'hb1?: ...   ? is a don't-care digit in casez

  // TODO 7: do_write: CSRRW always, the set and clear forms only if the source is not x0 or 0. ex_illegal:
  //   does not exist; privilege too low (address bits 9:8); a write to a read-only address (bits 11:10 = 3);
  //   satp in S-mode with TVM; a counter that is not enabled.

  // TODO 8: The value to write: replace, set bits, or clear bits. A trap for the careless: mip.SEIP reads as
  //   software bit OR interrupt line, but set and clear must work on the software bit alone. With the ORed
  //   value, firmware that sets another bit while the line is high would latch SEIP for good.

  // TODO 9: Interrupts. pending = mip and mie. Those not delegated are for M: enabled below M-mode, or in
  //   M-mode with MIE. Delegated ones are for S: enabled below S-mode, or in S-mode with SIE. Priority: 11, 3,
  //   7, 9, 1, 5, first the ones for M.

  // TODO 10: Traps. to_s: the current mode is S or U and the cause is delegated. trap_vector: base of stvec or
  //   mtvec; interrupts add 4 x cause if bit 0 of the vector register is set. ret_pc. The permissions: MRET in
  //   M; SRET, WFI, SFENCE in M, or in S if TSR, TW, TVM is 0.

  // TODO 11: [Phase 7] The eight programmable counters: each counts the event its hpmev selects. Until then
  //   drive 0.

  // TODO 12: legal_mpp(value): 2 is not a mode, it becomes U. tlb_flush: a legal write to satp.

  // TODO 13: The big always_ff with reset. Start in M-mode, all else 0. The next TODOs continue inside this
  //   always_ff.

      // TODO 14: [Phase 6: collect fflags, FS becomes dirty.] mcycle and minstret count unless they are
      //   inhibited.

      // TODO 15: CSR writes, a casez over the address. Many fields are WARL: only legal values are stored.
      //   sstatus writes only its own fields. medeleg mask b3ff, mideleg 222, mie aaa. mtvec and stvec:
      //   bit 1 is 0. mepc, sepc: the low 2 bits are 0 (1 bit with RVC). satp: only mode 0 or 8, no ASID.
      //   sip writes only SSIP, and only if it is delegated.

      // TODO 16: A trap: save epc, cause (bit 63 = interrupt) and tval in the set of S or M; move the
      //   interrupt enable to its "previous" bit and clear it; save the old mode; enter S or M. MRET and
      //   SRET do the reverse. Returning to a mode below M clears MPRV.
endmodule
`default_nettype wire
