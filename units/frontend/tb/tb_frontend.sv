// Bench for the front end: a memory with random latency, a sink with random readiness, and one strong rule as
// scoreboard: every packet's pc must be the predicted next PC of the packet before it. Directed parts check what
// is predicted. Practises: a memory model with a queue of structs, associative arrays, driver tasks.
module tb_frontend;
  import cpu_pkg::*;
  import ooo_pkg::*;
  localparam xlen_t RST = 64'h8000_0000;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  // TODO 1: Signals for every port, redirect_fix tied to 0, and the DUT, called dut. [Phase 7] frontend_c
  //   instead if CFG_RVC.

  localparam int STEP = CFG_RVC ? 2 : 4;             // instruction alignment

  // TODO 2: function word(address): the instruction word at an address, any fixed scramble of it. function
  //   flt(address): 1 in a region that answers with a fault.

  // TODO 3: Counters, and a task e(string) that counts an error and prints it with the time.

  // TODO 4: The memory: a queue of struct {address, time}.
  // - At the falling edge: random imem_req_ready; if the oldest request is due, answer it with both words and
  //   the fault flags.
  // - At the rising edge: on a request push it with a latency of 1 to 4 (8 when slow). Check: address aligned
  //   to 8, at most 4 in flight.
  //   Syntax: typedef struct { xlen_t a; int t; } req_s;   req_s rq [$];   rq.push_back('{a: addr, t: cyc +
  //   3});

  // TODO 5: The scoreboard at the rising edge.
  // - out_valid = 10 is never allowed. A redirect sets the expected pc and empties the list of received
  //   packets.
  // - Per accepted packet: pc as expected, instruction equal to word(pc), fault flags right. Not predicted
  //   taken: pred_npc = pc + 4. Predicted taken: only for a pc for which you installed a branch (keep an
  //   associative array). Then expect pred_npc next.

  // TODO 6: The sink: random out_ready among 00, 01 and 11, at the falling edge.

  // TODO 7: Helper tasks: upd(pc, taken, target, type) trains the predictor for one cycle; jump(pc) redirects;
  //   collect(n) waits until n packets arrived (with a timeout); expect_npc(i, pc, taken, npc, what) checks
  //   the i-th received packet.

  initial begin
    // TODO 8: Reset. Then collect 400 packets of straight-line code. The first one has pc RST.

    // TODO 9: Directed predictions:
    // - A jump installed in slot 1, then one in slot 0 (slot 1 must disappear).
    // - A conditional branch: after three taken updates it is predicted taken; after one not-taken still;
    //   after two no longer.
    // - Two nested calls and their returns: both come from the RAS and not from the BTB's (wrong) target.

    // TODO 10: 20,000 rounds of random redirects, updates and latencies, with requests in flight.

    // TODO 11: Print the counts. Fewer than 1000 redirects with requests in flight is a coverage hole. PASS
    //   or FAIL.

    $finish;
  end
endmodule
