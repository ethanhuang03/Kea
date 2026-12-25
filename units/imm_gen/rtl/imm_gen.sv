// Immediate generator: picks the immediate bits of an instruction and sign-extends them to 64 bits.
// Combinational. Practises: concatenation, replication, unique case on an enum.
`default_nettype none
module imm_gen
  import cpu_pkg::*;
(
  input  logic [31:0] instr,
  input  imm_type_e   imm_type,
  output xlen_t       imm
);

  // TODO 1: One always_comb with a unique case on imm_type. The sign is always instr[31]:
  // - IMM_I: instr[31:20]
  // - IMM_S: instr[31:25], instr[11:7]
  // - IMM_B: instr[31], instr[7], instr[30:25], instr[11:8], 0
  // - IMM_U: instr[31:12], twelve zeros
  // - IMM_J: instr[31], instr[19:12], instr[20], instr[30:21], 0
  // - default: 0
  //   Syntax: {{52{x[31]}}, x[31:20]} repeats the sign bit 52 times. The parts must add up to 64: count them.
endmodule
`default_nettype wire
