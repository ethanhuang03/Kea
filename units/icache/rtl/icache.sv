// Instruction cache: 16 KB, 4 ways, 64 sets, 64-byte lines, blocking. A hit takes 2 cycles, one request per
// cycle. Address: tag [31:12], set [11:6], word [5:3]. Misses read 8 beats of 8 bytes with one AXI burst.
// Practises: driving synchronous SRAMs, a pipeline register in front of a state machine, AXI read bursts.
`default_nettype none
module icache
  import cpu_pkg::*;
  import axi_pkg::*;
  import plru4_pkg::*;
#(
  parameter id_t AXI_ID = '0
) (
  input  logic        clk,
  input  logic        rst_n,
  // core
  input  logic        req_valid,
  output logic        req_ready,
  input  xlen_t       req_addr,
  output logic        resp_valid,
  output logic [63:0] resp_data,
  output logic        resp_fault,
  // invalidate all (FENCE.I): ack when done
  input  logic        inv_req,
  output logic        inv_ack,
  // AXI
  output axi_req_t    axi_req,
  input  axi_resp_t   axi_resp
);

  // TODO 1: WAYS, SETS, and cacheable(address): DRAM (8000_0000 to 87ff_ffff) or boot ROM (1000 to 1fff).

  // TODO 2: The states S_IDLE, S_AR, S_R; a valid bit per way and set, and 3 PLRU bits per set. They are
  //   registers, not SRAM.

  // TODO 3: The request that is being looked up, one cycle behind the core: s1_v and s1_a, split into set, tag
  //   and word.

  // TODO 4: The arrays. Per way one sram_1rw for tags (64 x 20) and one for data (512 x 64). Declare the port
  //   signals and generate them.
  //   Syntax: for (genvar w = 0; w < WAYS; w++) begin : g_way ... end

  // TODO 5: Hit check in S1: valid and tag equal, per way. hit, hway, and s1_unc (not cacheable).

  // TODO 6: Refill registers: victim way, beat counter, critical word, error flag. s1_done: S1 answers now.
  //   req_ready: idle, no invalidation, and S1 is free or finishes in this cycle. fire = the handshake.

  // TODO 7: The array port: lookup with the new request's address, or refill writes in S_R. The tag is written
  //   with the last beat.

  // TODO 8: The answer to the core: hit data; or a fault for an address that is not cacheable; or, with the
  //   last beat of a refill, the word that was asked for (it may be that very beat). A bus error answers with
  //   a fault.

  // TODO 9: The AXI outputs: read channel only, burst of 8 (len = 7, size = 3, INCR). inv_ack when idle.

  // TODO 10: The state machine, S_IDLE: on a miss choose the victim (an invalid way first, else plru_victim),
  //   go to S_AR. On a hit touch the PLRU. Accept the next request. An invalidation clears all valid bits.

  // TODO 11: S_AR: the old line is invalid from now on. S_R: count beats, keep the critical word, remember
  //   errors; after the last beat set the valid bit, only if there was no error.
endmodule
`default_nettype wire
