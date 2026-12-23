// Bench for branch_unit. TODO: declare the DUT's signals, drive them, compare with a model.
module tb_branch_unit;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;
  initial begin repeat (3) @(posedge clk); rst_n <= 1; end
 
  int errors = 0, checks = 0;
  task automatic check(string what, logic [63:0] got, logic [63:0] exp);
    checks++;
    if (got !== exp) begin
      errors++;
      if (errors < 20) $display("[%0t] ERROR %s: got %h, expected %h", $time, what, got, exp);
    end
  endtask
 
  // TODO: branch_unit dut (.*);
 
  initial begin
    wait (rst_n);
    // TODO: stimulus
    $display("tb_branch_unit: %0d checks, %0d errors", checks, errors);
    if (errors == 0 && checks > 0) $display("TEST PASSED"); else $display("TEST FAILED");
    $finish;
  end
 
  initial if ($test$plusargs("waves")) begin $dumpfile("waves.vcd"); $dumpvars(0, tb_branch_unit); end
  initial begin #10ms; $display("ERROR timeout"); $finish; end
endmodule
