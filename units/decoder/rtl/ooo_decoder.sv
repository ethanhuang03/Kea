// Decoder: one fetch packet in, one uop out. RV64IMA, Zicsr, Zifencei and the privileged instructions.
// Combinational. The uop carries everything the back end needs, so nothing downstream looks at instruction bits
// again. Practises: a big unique case, enums, inside, casez with don't-cares. fp_on and frm belong to Phase 6:
// leave them unused until then.
`default_nettype none
module ooo_decoder
  import cpu_pkg::*;
  import ooo_pkg::*;
(
  input  fetch_pkt_t pkt,
  input  logic       fp_on,      // Lab 6: mstatus.FS is not off
  input  logic [2:0] frm,        // dynamic rounding mode
  output uop_t       u
);

  // TODO 1: The instruction's fields as named signals: in (32 bits), opc = in[6:0], f3 = in[14:12], f7, rd,
  //   rs1, rs2; an imm_type_e variable it and the immediate imm. [Phase 7] For a 16-bit instruction (pkt.is_c)
  //   in is the output of rvc_expand; until then in = pkt.instr.

  // TODO 2: Assign the fields, and instantiate imm_gen with in and it. The case below only has to choose it.

  // TODO 3: function aop(f3, alt): the ALU operation of OP and OP-IMM instructions. alt (bit 30) turns ADD
  //   into SUB and SRL into SRA.

  // TODO 4: [Phase 6] Decode the floating-point operations into the control struct fc of type fpu_pkg::fctl_t,
  //   and find illegal ones. Lab 6 has the table. Leave this empty for now.

  // TODO 5: Start of the main always_comb. Set u = '0, then the fields that every instruction has: pc, instr,
  //   pred_npc, is_c and bp from the packet, rs1, rs2, rd, f3, amo_op = in[31:27]. Defaults: FU_ALU, ALU_ADD,
  //   A_RS1, BT_COND, SYS_NONE, it = IMM_I, ill = 0. The next TODOs, down to the "overrides", are all inside
  //   this one always_comb.

    // TODO 6: unique case (opc), first half:
    // - 0110111 LUI: a_sel = A_ZERO, immediate U, writes rd. 0010111 AUIPC: the same with A_PC.
    // - 1101111 JAL: FU_BR, is_jal, immediate J. btype = BT_CALL if rd is a link register (is_link), else
    //   BT_JUMP.
    // - 1100111 JALR: FU_BR, is_jalr, reads rs1, f3 must be 0. rd is a link: BT_CALL. rd = x0 and rs1 is a
    //   link: BT_RET. Else BT_JUMP.
    // - 1100011 branches: reads both, immediate B, f3 010 and 011 are illegal.
    // - 0000011 loads (f3 111 illegal). 0100011 stores (immediate S, f3[2] illegal).
    // - 0010011 OP-IMM: reads rs1, b_imm, aop(f3, bit 30 only for right shifts). Shifts by immediate have a
    //   6-bit amount: check the bits above it.

      // TODO 7: The rest of the integer instructions:
      // - 0011011 OP-IMM-32: as OP-IMM with is_w, only f3 000, 001, 101, and a 5-bit shift amount.
      // - 0110011 OP: f7 = 0000001 is FU_MD. Else aop(f3, bit 30), and f7 must be 0, or 0100000 for SUB
      //   and SRA.
      // - 0111011 OP-32: the same with is_w; MULH and the 3-bit codes without a W form are illegal.

      // TODO 8: Atomics and fences, all with serialize = 1.
      // - 0101111: FU_AMO, reads rs1, and rs2 except for LR (funct5 00010). f3 010 or 011. Check funct5
      //   against the list of 11 operations.
      // - 0001111: FU_SYS with SYS_FENCE (f3 000) or SYS_FENCEI (001).

      // TODO 9: 1110011 SYSTEM, serialize = 1.
      // - f3 not 0: a CSR access. FU_CSR, SYS_CSR, writes rd, reads rs1 when f3[2] is 0; f3 100 is
      //   illegal.
      // - f3 = 0: match the whole word. 00000073 ECALL, 00100073 EBREAK, 30200073 MRET, 10200073 SRET,
      //   10500073 WFI, and SFENCE.VMA (0001001 rs2 rs1 000 00000 1110011).
      //   Syntax: unique casez (in) 32'b0001001_?????_?????_000_00000_1110011: ...

    // TODO 10: [Phase 6] Add the FP loads, stores and operations here. Then default: ill = 1, and endcase.

    // TODO 11: After the case, the rules that override it:
    // - A CSR access carries the CSR number in imm; everything else the generated immediate.
    // - rd = x0 never writes. Unused source numbers become 0.
    // - pkt.fault: exc with cause 12 (page fault) or 1 (access fault). Else an illegal instruction: exc with
    //   cause 2.
    // - Any exc: turn the uop into a harmless FU_SYS / SYS_NONE that reads and writes nothing and
    //   serializes.

  // TODO 12: End of the always_comb.
endmodule
`default_nettype wire
