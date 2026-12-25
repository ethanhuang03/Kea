// Harness for the CPU with caches, a close relative of your tb_core. Given.
//   +hex=<file> +tohost=<hex> [+trace=<file>] [+axi_stall=PCT] [+axi_lat=N] [+seed=N] [+traps_ok] [+perf]
module tb_cpu;
  import cpu_pkg::*;
  import axi_pkg::*;

  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  axi_req_t    mem_req, io_req;
  axi_resp_t   mem_resp, io_resp;
  logic [1:0]  tr_valid, tr_rd_we;
  xlen_t       tr_pc [2], tr_wdata [2], halt_pc;
  logic [31:0] tr_instr [2];
  logic [5:0]  tr_rd [2];
  logic [4:0]  halt_cause;
  logic        halt;
  logic        irq_mtip = 0, irq_msip = 0, irq_meip = 0, irq_seip = 0;
  logic [1:0]  priv;
  bit          traps_ok = 0;
  initial traps_ok = $test$plusargs("traps_ok");

  kea_cpu dut (.*);
  axi_mem_model #(.BASE(32'h8000_0000), .BYTES(1 << 22)) u_mem (.clk, .rst_n, .req(mem_req), .resp(mem_resp));
  axi_mem_model #(.BASE(32'h0000_0000), .BYTES(1 << 14)) u_io  (.clk, .rst_n, .req(io_req),  .resp(io_resp));

  // protocol checkers on every AXI port: both cache masters and both interconnect outputs
  axi_if a_ic (clk, rst_n), a_dc (clk, rst_n), a_mem (clk, rst_n), a_io (clk, rst_n);
  axi_tap t_ic  (.q(dut.c_req[0]), .p(dut.c_resp[0]), .aif(a_ic));
  axi_tap t_dc  (.q(dut.c_req[1]), .p(dut.c_resp[1]), .aif(a_dc));
  axi_tap t_mem (.q(mem_req), .p(mem_resp), .aif(a_mem));
  axi_tap t_io  (.q(io_req),  .p(io_resp),  .aif(a_io));
  localparam bit NB = ooo_pkg::CFG_NBDC;
  axi_checker #(.MAXOUT(1))          c_ic (a_ic), c_io (a_io);
  axi_checker #(.MAXOUT(NB ? 2 : 1)) c_dc (a_dc);
  axi_checker #(.MAXOUT(NB ? 3 : 1)) c_mem (a_mem);

  xlen_t tohost;
  int    fd, cycles = 0, commits = 0, idle = 0, seed = 1;
  string hex, trace;

  always @(posedge clk) if (rst_n) begin
    cycles++;
    if (dut.u_core.dm_req_valid && dut.u_core.dm_req_ready && dut.u_core.dm_req_we &&
        {dut.u_core.dm_req_addr[63:3], 3'b000} == tohost)
      finish_test(xlen_t'(dut.u_core.dm_req_wdata[31:0]));
    for (int s = 0; s < 2; s++) if (tr_valid[s]) begin
      commits++;
      if (tr_rd_we[s]) $fdisplay(fd, "%016h %08h %s%0d %016h", tr_pc[s], tr_instr[s], tr_rd[s][5] ? "f" : "x", tr_rd[s][4:0], tr_wdata[s]);
      else             $fdisplay(fd, "%016h %08h", tr_pc[s], tr_instr[s]);
    end
    if (tr_valid != 0) idle = 0;
    else if (++idle > 5000) begin $display("ERROR: no commit for 5000 cycles"); finish_fail(); end
    if (halt && !traps_ok) begin $display("ERROR: exception cause %0d at pc %h", halt_cause, halt_pc); finish_fail(); end
    if (cycles > 10_000_000) begin $display("ERROR: timeout"); finish_fail(); end
  end

  // +perf: event totals for the whole run, one line, name=count
  longint evc [ooo_pkg::NEV];
  always @(posedge clk) if (rst_n) for (int i = 0; i < ooo_pkg::NEV; i++) evc[i] += longint'(dut.u_core.ev[i]);
  task automatic report();
    if ($test$plusargs("perf")) begin
      ooo_pkg::ev_e e;
      e = e.first();
      for (int i = 0; i < ooo_pkg::NEV; i++) begin if (i > 0) $write("%s=%0d ", e.name(), evc[i]); e = e.next(); end
      $display("");
    end
    $display("cycles %0d commits %0d IPC %0.3f", cycles, commits, real'(commits) / real'(cycles));
    $fclose(fd);
  endtask
  task automatic finish_test(xlen_t v);
    report();
    if (v == 1) $display("TEST PASSED");
    else        $display("TEST FAILED: case %0d", v >> 1);
    $finish;
  endtask
  task automatic finish_fail();
    report();
    $display("TEST FAILED");
    $finish;
  endtask

  initial begin
    if (!$value$plusargs("hex=%s", hex)) $fatal(1, "+hex=<file> required");
    if (!$value$plusargs("tohost=%h", tohost)) $fatal(1, "+tohost=<hex addr> required");
    if (!$value$plusargs("trace=%s", trace)) trace = "commit.log";
    void'($value$plusargs("seed=%d", seed));
    void'($urandom(seed));
    #1 $readmemh(hex, u_mem.mem);
    fd = $fopen(trace, "w");
    repeat (3) @(posedge clk);
    rst_n <= 1;
  end
endmodule
