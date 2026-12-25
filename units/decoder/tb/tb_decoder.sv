// Bench for the decoder. scripts/gen_vectors.py writes a table: one line per encoding with the expected fields,
// taken from the RISC-V manual. The bench reads it with $fscanf, then sweeps random words. Practises: file
// input, $value$plusargs, $isunknown on a struct.
module tb_decoder;
  import cpu_pkg::*;
  import ooo_pkg::*;

  // TODO 1: The packet pkt, the uop u, fp_on and frm (both 0 for now), and the DUT with .*

  // TODO 2: Counters, and a task c(field name, got, expected) that reports an error unless expected is -1
  //   (meaning "not checked").

  initial begin
    // TODO 3: Get the file name from +vec=<file> and stop with $fatal if it is missing. Open it. Set pkt to
    //   0 with a pc and pred_npc = pc + 4.
    //   Syntax: if (!$value$plusargs("vec=%s", file)) $fatal(1, "...");   fd = $fopen(file, "r");

    // TODO 4: Until the end of the file:
    // - Read 19 columns: instruction word (hex), fu, alu_op, is_w, a_sel, b_imm, imm (hex), f3, rd_we,
    //   uses_rs1, uses_rs2, rs1, rs2, rd, btype, serialize, sys, exc, and a flag "check the immediate". The
    //   rest of the line is the mnemonic.
    // - Drive pkt.instr, wait #1, compare every field.
    // - The same word again with pkt.fault = 1: only the fault may survive.
    //   Syntax: r = $fscanf(fd, "%h %d %d ...", a, b, c);   void'($fgets(rest, fd));

    // TODO 5: 200,000 random words: no output is ever X; an illegal word reads nothing, writes nothing and
    //   serializes; nothing writes x0.

    // TODO 6: Print the counts. Fewer than 100 encodings means the table was not read. PASS or FAIL.

    $finish;
  end
endmodule
