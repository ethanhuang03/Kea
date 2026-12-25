// Branch unit, combinational. The front end guessed the next PC; this block computes the real one and compares.
// A wrong guess is only marked here. In Phase 3 the ROB acts on it when the branch reaches the head. Practises:
// struct members through two levels (u.u.pc), signed and unsigned compares.
module branch_unit
  import cpu_pkg::*;
  import ooo_pkg::*;
(
  input  ruop_t u,
  input  xlen_t rs1,
  input  xlen_t rs2,
  output logic  taken,
  output xlen_t target,      // taken target (also checked for misalignment)
  output xlen_t npc,         // actual next PC
  output logic  mispredict
);

  // TODO 1: pc4 = the PC of the next instruction in memory: pc + 4, or pc + 2 for a 16-bit instruction
  //   (u.u.is_c, Phase 7; 0 until then).

  // TODO 2: Comparisons and target: eq, lts (signed less than), ltu (unsigned), and tgt = (JALR ? rs1 : pc) +
  //   imm.

  // TODO 3: One always_comb. taken from u.u.f3: 000 equal, 001 not equal, 100 and 101 signed less / not less,
  //   110 and 111 unsigned. JAL and JALR are always taken. JALR clears bit 0 of the target. npc = taken ?
  //   target : pc4.

  // TODO 4: mispredict = npc differs from the predicted next PC, u.u.pred_npc. Comparing the whole address
  //   covers direction and target.
endmodule
