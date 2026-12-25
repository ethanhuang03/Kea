// Bench for imm_gen: directed vectors whose encodings come from the assembler, so the expected values are not
// your own reading.
module tb_imm_gen;
  import cpu_pkg::*;

  // TODO 1: Signals (instr, a variable t of type imm_type_e, imm), an error counter, and the DUT.

  // TODO 2: task chk(instruction word, type, expected as longint): drive, wait #1, compare, print the type's
  //   name on an error.
  //   Syntax: t.name() gives an enum's name as a string; task automatic chk(...); ... endtask

  initial begin
    // TODO 3: At least three vectors per type, one of them negative. Write a few instructions in a .S file,
    //   assemble them, and read the words with objdump -d. For example addi x1,x0,-1 is 32'hfff00093 and
    //   gives -1. Then PASS or FAIL and $finish.
  end
endmodule
