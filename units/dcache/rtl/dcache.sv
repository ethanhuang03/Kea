// Data cache: 16 KB, 4 ways, write-back, write-allocate, blocking. Device addresses bypass it as single AXI
// beats. flush_req writes every dirty line back (needed by FENCE.I). Loads are answered in order, stores get no
// answer. Practises: a 14-state machine, port sharing of single-port SRAMs, AW and W channels that finish in any
// order.
`default_nettype none
module dcache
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
  input  logic        req_we,
  input  xlen_t       req_addr,
  input  logic [63:0] req_wdata,      // in byte lanes
  input  logic [7:0]  req_wstrb,
  input  logic [1:0]  req_size,
  output logic        resp_valid,
  output logic [63:0] resp_data,      // the aligned 8-byte word (devices: the beat as returned)
  output logic        resp_err,       // bus error on a load (access fault in Phase 5)
  // write back all dirty lines
  input  logic        flush_req,
  output logic        flush_ack,
  // AXI
  output axi_req_t    axi_req,
  input  axi_resp_t   axi_resp
);

  // TODO 1: Constants, cacheable(), and the states: S_IDLE; S_EV_RD, S_WB_AW, S_WB_W, S_WB_B (write a victim
  //   back); S_RF_AR, S_RF_R (refill); S_RPL (read the arrays again for the waiting request); S_U_AR, S_U_R,
  //   S_U_AW, S_U_B (device); S_FL, S_FL_DONE (flush walk). Per set: valid bits, dirty bits, PLRU. ret_fl:
  //   return to the flush walk after a write-back.

  // TODO 2: The request in S1: valid, write, address, data, strobes, size; and the address split into set,
  //   tag, word.

  // TODO 3: The arrays, like in the I-cache, but the data ways need separate enables and byte enables.

  // TODO 4: Hit check. A load hit, a store hit. req_ready: a store in S1 blocks the next request for one
  //   cycle, because its write needs the data array. A load hit does not.

  // TODO 5: Registers for misses: victim set, way and tag, counters, a line buffer of 8 words, the flush
  //   index, "AW done" and "W done".

  // TODO 6: The array port, by state: lookup, store hit, reading the victim, refill writes, and the second
  //   lookup in S_RPL.

  // TODO 7: The answer: load hit data; a device read; or an error when the refill of a load failed.

  // TODO 8: The AXI outputs by state. Write back: one AW, then 8 W beats with last. Device write: AW and W at
  //   the same time, each until its own handshake. flush_ack.

  // ---------------------------------------------------------------- state machine

  // TODO 9: The state machine, S_IDLE: device access; miss (choose the victim, dirty: S_EV_RD, else S_RF_AR);
  //   hit (PLRU, dirty bit); accept the next request; start the flush walk when nothing is left to do.

        // TODO 10: Write-back: read the victim into the line buffer. SRAM data comes one cycle after the
        //   address, so 8 words take 9 cycles. Then AW, 8 beats, and wait for B.

        // TODO 11: Refill: invalidate, AR, 8 beats, then valid and not dirty. On a bus error answer the
        //   load, or drop the store.

        // TODO 12: Device accesses.

      // TODO 13: The flush walk: all 256 pairs of set and way; write back the dirty ones; lines stay
      //   valid.
endmodule
`default_nettype wire
