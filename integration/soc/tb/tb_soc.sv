// Harness that boots Linux: loads the kernel image, prints what the UART sends, stops when it sees +expect.
// Given.
//   +img=<hex of fw_payload.bin> [+expect=<string>] [+max_cycles=N] [+trace=<file>] [+s_trace=<file>]
module tb_soc;
  import cpu_pkg::*;
  import axi_pkg::*;

  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  axi_req_t    mem_req;
  axi_resp_t   mem_resp;
  logic        uart_tx, uart_rx = 1'b1;
  logic [1:0]  tr_valid, tr_rd_we, priv;
  xlen_t       tr_pc [2], tr_wdata [2];
  logic [31:0] tr_instr [2];
  logic [5:0]  tr_rd [2];

  // Lab 5.6: an SPI slave selected by GPIO 0 that answers each byte with the inverse of the one before,
  // and GPIO outputs 15:0 wired back to inputs 31:16.
  logic        spi_sck, spi_mosi, spi_miso;
  logic [31:0] gpio_i, gpio_o, gpio_oe;
  assign gpio_i = {gpio_o[15:0] & gpio_oe[15:0], 16'b0};
`ifdef SPI                      // Lab 5.6: make soc-io sets it
  spi_slave u_slv (.cs_n(gpio_o[0] | ~gpio_oe[0]), .sck(spi_sck), .mosi(spi_mosi), .miso(spi_miso), .cpol(dut.u_spi.cpol), .cpha(dut.u_spi.cpha));
  always @(posedge clk) if (u_slv.cs_n) u_slv.give.delete(); else if (u_slv.got.size() > 0) u_slv.give.push_back(~u_slv.got.pop_front());
`else
  assign spi_miso = 1'b0;
`endif

  // make linux ISA=... writes the boot ROM for each instruction set
  localparam string ROM = {"build/linux", ooo_pkg::CFG_FPU ? (ooo_pkg::CFG_RVC ? "_imafdc" : "_imafd") : ooo_pkg::CFG_RVC ? "_imac" : "", "/boot_rom.hex"};
  kea_soc #(.ROM_INIT(ROM)) dut (.*);
  axi_mem_model #(.BASE(32'h8000_0000), .BYTES(1 << 27)) u_mem (.clk, .rst_n, .req(mem_req), .resp(mem_resp));

  axi_if a_mem (clk, rst_n), a_io (clk, rst_n);
  axi_tap t_mem (.q(mem_req), .p(mem_resp), .aif(a_mem));
  axi_tap t_io  (.q(dut.io_req), .p(dut.io_resp), .aif(a_io));
  axi_checker #(.MAXOUT(ooo_pkg::CFG_NBDC ? 3 : 1)) c_mem (a_mem);
  axi_checker #(.MAXOUT(1)) c_io (a_io);

  longint trace_from = 0;                        // +trace_from=<cycle>: the traces start here
  longint cycles = 0, commits = 0, max_cycles = 400_000_000;
  int     idle = 0, fd = 0, sfd = 0, sttd = 0;   // sttd: +s_trace=<file>, S-mode commits only
  xlen_t  last_pc = 0;                           // sfd: +pc_samples=<file>, every 16th S/U-mode pc
  string  img, expect_s, trace, line = "", seen = "";

  // ---------------------------------------------------------------- UART receiver
  int  bit_t, ph;
  logic [7:0] ch;
  initial begin
    forever begin
      @(negedge uart_tx);
      bit_t = 16 * ((({dut.u_uart.dlm, dut.u_uart.dll}) == 0) ? 1 : {dut.u_uart.dlm, dut.u_uart.dll});
      repeat (bit_t + bit_t / 2) @(posedge clk);          // middle of data bit 0
      for (int i = 0; i < 8; i++) begin ch[i] = uart_tx; repeat (bit_t) @(posedge clk); end
      $write("%c", ch); $fflush();
      seen = {seen, string'(ch)};
      if (seen.len() > 200) seen = seen.substr(seen.len() - 100, seen.len() - 1);
      if (expect_s != "" && has(seen, expect_s)) begin
        $display("\n[tb] saw \"%s\" after %0d cycles, %0d instructions", expect_s, cycles, commits);
        $display("TEST PASSED");
        $finish;
      end
    end
  end
  function automatic bit has(string s, string p);
    for (int i = 0; i + p.len() <= s.len(); i++) if (s.substr(i, i + p.len() - 1) == p) return 1;
    return 0;
  endfunction

  always @(posedge clk) if (rst_n) begin
    cycles++;
    for (int s = 0; s < 2; s++) if (tr_valid[s]) begin
      commits++;
      if (sfd != 0 && priv != 2'd3 && commits % 16 == 0) $fdisplay(sfd, "%h", tr_pc[s]);
      if (sttd != 0 && cycles >= trace_from && priv == 2'd1) begin
        if (tr_rd_we[s]) $fdisplay(sttd, "%016h %08h %s%0d %016h", tr_pc[s], tr_instr[s], tr_rd[s][5] ? "f" : "x", tr_rd[s][4:0], tr_wdata[s]);
        else             $fdisplay(sttd, "%016h %08h", tr_pc[s], tr_instr[s]);
      end
      if (fd != 0 && cycles >= trace_from) begin
        if (tr_rd_we[s]) $fdisplay(fd, "%016h %08h %s%0d %016h", tr_pc[s], tr_instr[s], tr_rd[s][5] ? "f" : "x", tr_rd[s][4:0], tr_wdata[s]);
        else             $fdisplay(fd, "%016h %08h", tr_pc[s], tr_instr[s]);
      end
    end
    if (tr_valid != 0) idle = 0;
    else if (++idle > 200_000) begin $display("\n[tb] ERROR: no commit for 200000 cycles at %0d, last pc %h", cycles, last_pc); fail(); end
    if (tr_valid != 0 && !tr_valid[1]) last_pc = tr_pc[0]; else if (tr_valid[1]) last_pc = tr_pc[1];
    if (cycles % 10_000_000 == 0) $display("\n[tb] %0d M cycles, %0d M instructions, priv %0d, pc %h",
                                           cycles / 1_000_000, commits / 1_000_000, priv, last_pc);
    if (cycles >= max_cycles) begin $display("\n[tb] ERROR: timeout"); fail(); end
  end

  task automatic fail();
    $display("cycles %0d instructions %0d", cycles, commits);
    $display("TEST FAILED");
    $finish;
  endtask

  initial begin
    if (!$value$plusargs("img=%s", img)) $fatal(1, "+img=<file> required");
    if (!$value$plusargs("expect=%s", expect_s)) expect_s = "";
    void'($value$plusargs("trace_from=%d", trace_from));
    void'($value$plusargs("max_cycles=%d", max_cycles));
    if ($value$plusargs("trace=%s", trace)) fd = $fopen(trace, "w");
    if ($value$plusargs("pc_samples=%s", trace)) sfd = $fopen(trace, "w");
    if ($value$plusargs("s_trace=%s", trace)) sttd = $fopen(trace, "w");
    #1 $readmemh(img, u_mem.mem);
    repeat (3) @(posedge clk);
    rst_n <= 1;
  end
endmodule
