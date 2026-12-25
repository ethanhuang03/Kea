// Writes the expansion of all 49152 16-bit encodings to a file. scripts/check_rvc.py compares it with the GNU
// assembler. Given.
module tb_rvc_expand;
  logic [15:0] c;
  logic [31:0] x;
  logic        ill;
  rvc_expand dut (.*);
  initial begin
    int fd;
    fd = $fopen("build/rvc_dump.txt", "w");
    for (int i = 0; i < 65536; i++) if (i[1:0] != 2'b11) begin
      c = 16'(i); #1;
      $fdisplay(fd, "%04h %08h %0d", c, x, ill);
    end
    $fclose(fd);
    $display("TEST PASSED (dump written)");
    $finish;
  end
endmodule
