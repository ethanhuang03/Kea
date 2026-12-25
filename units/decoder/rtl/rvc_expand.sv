// Compressed instructions: turns 16 bits into the 32-bit instruction they stand for. The decoder then needs no
// change. The table is in the C chapter of the RISC-V manual; the comments there name every form. Practises:
// concatenations of scattered bits, a case over joined fields.
`default_nettype none
module rvc_expand (
  input  logic [15:0] c,
  output logic [31:0] x,
  output logic        ill
);

  // TODO 1: Constants for the opcodes: LOAD 03, LOADF 07, OPI 13, OPIW 1b, STORE 23, STOREF 27, OP 33, LUI 37,
  //   OPW 3b, BR 63, JALR 67, JAL 6f.

  // TODO 2: The register fields: rd = c[11:7], rs2 = c[6:2], and the 3-bit forms for x8 to x15: rdp from
  //   c[4:2], rs1p from c[9:7]. The 6-bit signed immediate.

  // TODO 3: The other immediates. Every format scatters its bits differently: addi4spn, lw, ld, lwsp, ldsp,
  //   swsp, sdsp, addi16sp, the jump and the branch offset.

  // TODO 4: Two helpers that build an I-type and an S-type instruction from its fields.

  // TODO 5: One always_comb, a case over {c[1:0], c[15:13]}. Quadrant 0: addi4spn (all zero is illegal), fld,
  //   lw, ld, fsd, sw, sd.

      // TODO 6: Quadrant 1: addi and nop, addiw (rd = 0 illegal), li, addi16sp and lui (immediate 0
      //   illegal), the shifts and register operations, j, beqz, bnez.

// TODO 7: Quadrant 2: slli, fldsp, lwsp, ldsp (rd = 0 illegal), jr, mv, add, jalr, ebreak, fsdsp, swsp, sdsp.
//   default: illegal.
endmodule

`default_nettype wire
