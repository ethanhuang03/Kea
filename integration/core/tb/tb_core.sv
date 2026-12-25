// Harness for the core: two memories with adjustable latency, a program from a hex file, a commit trace for the
// comparison with Spike.
//   +hex=<file> +tohost=<hex address> [+trace=<file>] [+ilat=N] [+dlat=N] [+stall=PERCENT] [+seed=N]
//   [+irq_ack=<hex> +irq_gap=N]  [Phase 5] raise irq_mtip at random times; a store to irq_ack lowers it
//   [+traps_ok]  exceptions are part of the test    [+perf]  [Phase 7] print the event counters Practises:
//   $readmemh, $value$plusargs, writing a log with $fdisplay, end of test from a memory write.
module tb_core;
  import cpu_pkg::*;
  localparam int MEM_BYTES = 1 << 22;
  localparam xlen_t BASE = 64'h8000_0000;

  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  logic [7:0] mem [MEM_BYTES];

  logic        im_req_valid, im_req_ready, im_resp_valid, im_resp_fault;
  xlen_t       im_req_addr;
  logic [63:0] im_resp_data;
  logic        dm_req_valid, dm_req_ready, dm_req_we, dm_resp_valid;
  xlen_t       dm_req_addr;
  logic [63:0] dm_req_wdata, dm_resp_data;
  logic [7:0]  dm_req_wstrb;
  logic [1:0]  dm_req_size;
  logic [1:0]  tr_valid, tr_rd_we, st_dispatch;
  xlen_t       tr_pc [2], tr_wdata [2], halt_pc;
  logic [31:0] tr_instr [2];
  logic [5:0]  tr_rd [2];
  logic [4:0]  halt_cause;
  logic        halt, st_flush, fencei_req, fencei_ack;
  logic        irq_mtip = 0, irq_msip = 0, irq_meip = 0, irq_seip = 0;
  logic [1:0]  priv;
  bit          traps_ok = 0;      // privileged tests trap on purpose
  initial traps_ok = $test$plusargs("traps_ok");
  assign fencei_ack = fencei_req;     // no caches in Phase 3

  logic ev_ic_miss = 0, ev_dc_miss = 0;   // no caches
  kea_core dut (.*);

  // TODO 1: function rd64(address): the aligned 8 bytes, little endian; 0 outside of the memory.

  // TODO 2: The settings (ilat, dlat = 1, stall = 0, seed = 1), two queues of {time, data} for pending
  //   answers, tohost, counters, strings.

  // TODO 3: At the falling edge: random ready signals. With stall = 0 always ready.

  // TODO 4: Answers: valid if the oldest one is due.

  // TODO 5: The main block at the rising edge outside reset. Count cycles, drop used answers, append new
  //   requests with their time, and apply writes byte by byte.

        // TODO 6: [Phase 5] A write to irq_ack lowers the interrupt.

    // TODO 7: A write to tohost ends the test: 1 = passed, any other value v = test case v >> 1 failed.
    //   Reads append to dq.

    // TODO 8: [Phase 5] Raise irq_mtip when the random gap is over.

    // TODO 9: The trace, one line per committed instruction, in exactly this format (the comparison script
    //   reads it):
      // pc (16 hex digits)  instruction (8)  register  value (16):   0000000080000004 00500093 x1 0000000000000005
      // without a register write: only pc and instruction

  // TODO 10: Watchdogs: no commit for 2000 cycles; an exception without +traps_ok; 5 million cycles.

  // TODO 11: task report: cycles, commits, IPC, flushes, cycles with two commits; close the trace. [Phase 7]
  //   With +perf print name=count for every event.

  // TODO 12: Two tasks that report, print TEST PASSED or TEST FAILED, and call $finish.

  // TODO 13: Read all plusargs; hex and tohost are required ($fatal). Clear the memory, $readmemh, open the
  //   trace file, release reset.
endmodule
