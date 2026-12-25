// Non-blocking D-cache: hits continue while up to two misses are being filled. The ports are those of dcache.
//   S0 accept a request, read the arrays      S1 hit: answer or write; miss: take a miss register (MSHR); line
//   on its way: join its MSHR
//   RQ every load waits here in request order; the oldest one answers      WB one write-back buffer An S1
//   request that cannot go on stays, and its set is read again as soon as the arrays are free. The arrays have
//   one port. Priority: refill write, victim read, store hit, repeated S1 read, new request. Practises: several
//   state machines that share one resource; naming every condition before using it.
`default_nettype none
module dcache_nb
  import cpu_pkg::*;
  import axi_pkg::*;
  import plru4_pkg::*;
#(
  parameter id_t AXI_ID = '0
) (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        req_valid,
  output logic        req_ready,
  input  logic        req_we,
  input  xlen_t       req_addr,
  input  logic [63:0] req_wdata,
  input  logic [7:0]  req_wstrb,
  input  logic [1:0]  req_size,
  output logic        resp_valid,
  output logic [63:0] resp_data,
  output logic        resp_err,
  input  logic        flush_req,
  output logic        flush_ack,
  output axi_req_t    axi_req,
  input  axi_resp_t   axi_resp
);

  // TODO 1: Sizes: 4 ways, 64 sets, 2 MSHRs, 8 loads in RQ. cacheable() and merge(old, new, mask). Valid,
  //   dirty and PLRU bits.

  // TODO 2: The request in S1, with s1_fresh: the arrays were read for this address in the last cycle.

  // TODO 3: The arrays, as in dcache.

  // TODO 4: The MSHR: valid, AR sent, data started, error, "a store joined", line address, way, beat. Per MSHR
  //   8 words of store data with byte masks. They are used and freed in order: m_new, m_ar, m_r.

  // TODO 5: The write-back buffer: states B_IDLE, B_READ, B_AW, B_W, B_B; set, way, counters, tag, 8 words.

  // TODO 6: The response queue: done, error, MSHR, word, data. The states for device accesses and the FENCE.I
  //   walk, which run alone.

  // TODO 7: The S1 decision, one always_comb, first the facts: hit and way; is the line on its way (pend, in
  //   which MSHR); which ways are about to be filled; the victim (an invalid way, else PLRU, never one that is
  //   about to be filled); is an older load waiting for this very word; is everything else empty.

  // TODO 8: Then exactly one action: device access (only when all is empty); store hit (needs the array); load
  //   hit (needs room in RQ); join (before the refill starts); allocate (a free MSHR, the victim's buffer
  //   free, the line not being written back right now).

  // TODO 9: The array port's users: r_beat, ev_rd, fire, s1_rr, and req_ready. The refill data with the
  //   waiting stores merged in.

  // TODO 10: The array port itself, by the priority above.

  // TODO 11: The answer: a hit with nothing older waiting answers at once; else the head of RQ if it is done;
  //   or a device read.

  // TODO 12: The AXI outputs: refills in MSHR order; accept refill data only when the victim has been read;
  //   write-back; device accesses. flush_ack.

  // TODO 13: Sequential block with reset: S0 to S1, s1_fresh. The next TODOs continue inside this always_ff.

      // TODO 14: Hits: PLRU and dirty. Allocate: fill the MSHR, invalidate the victim, start its
      //   write-back if it is dirty. A store merges its data.

      // TODO 15: Refill: AR accepted; every beat marks the loads that wait for this word as done; the last
      //   beat makes the line valid (dirty if a store joined). Push and pop of RQ.

      // TODO 16: The write-back machine. The read data of the arrays comes one cycle later.

  // TODO 17: Device accesses, and the FENCE.I walk over all sets and ways.
endmodule
`default_nettype wire
