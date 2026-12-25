// Load/store unit. The hard part of an out-of-order core: a load may execute before older stores have written
// memory.
// - AG: address, checks. A store writes its store queue entry and is complete. A load goes on.
// - MEM: a load searches the store queue: take the data from there (forward), try again later (replay), or read
//   memory.
// - Return queue: up to 4 loads wait for memory answers. AMOs and LR/SC run alone, through a small state
//   machine. The store queue: allocated at dispatch, filled at AG, committed in order by the ROB, then drained
//   to memory one by one. Rule for safety: a load waits while the address of any older store is unknown. [Phase
//   5] the data TLB. [Phase 7] sq_v (squash). Until then translation is off and nothing is squashed. Practises:
//   a CAM search with ages, byte lanes, helper functions, several cooperating small state machines.
`default_nettype none
module lsu
  import cpu_pkg::*;
  import ooo_pkg::*;
  import mmu_pkg::*;
(
  input  logic        clk,
  input  logic        rst_n,
  input  logic        flush,
  input  rob_idx_t    rob_head,
  // early branch recovery (Lab 7.3): squash ops younger than sq_idx, SQ tail back to sq_rtail
  input  logic        sq_v,
  input  rob_idx_t    sq_idx,
  input  sq_ptr_t     sq_rtail,
  // SQ allocation at dispatch
  input  logic [1:0]  sq_alloc,           // slots that are stores (in order)
  output sq_ptr_t     sq_tail_ptr [2],    // pointer each slot would get / sees
  output logic [1:0]  sq_space,
  output logic        sq_empty,
  // commit
  input  logic [1:0]  cm_store,
  // from register read of the memory port
  input  logic        in_valid,
  input  ruop_t       in_u,
  input  xlen_t       in_a,               // rs1 value
  input  xlen_t       in_b,               // rs2 value (store data / AMO operand)
  input  logic [2:0]  in_slot,            // issue queue slot (for release / replay)
  // issue-queue feedback
  output logic        rel_valid [2],      // [0] from AG, [1] from M
  output logic [2:0]  rel_slot  [2],
  output logic        rpl_valid [2],
  output logic [2:0]  rpl_slot  [2],
  // address translation (Lab 5.2)
  input  logic        dt_en,              // satp.MODE = Sv39 and effective privilege below M
  input  logic [1:0]  dt_priv,            // effective privilege for data (MPRV applied)
  input  logic        sum,
  input  logic        mxr,
  input  logic        tlb_flush,          // SFENCE.VMA / satp write
  output logic        ptw_req,
  output xlen_t       ptw_va,
  input  ptw_res_t    ptw_res,
  output logic        busy,               // RESP occupied: the memory queue should hold loads
  // completion
  output logic        st_done,
  output rob_idx_t    st_rob,
  output exc_t        xc,
  output wb_t         wb,                 // load / AMO result (registered)
  // data memory port (in-order responses for reads)
  output logic        dm_req_valid,
  input  logic        dm_req_ready,
  output logic        dm_req_we,
  output xlen_t       dm_req_addr,
  output logic [63:0] dm_req_wdata,
  output logic [7:0]  dm_req_wstrb,
  output logic [1:0]  dm_req_size,
  input  logic        dm_resp_valid,
  input  logic [63:0] dm_resp_data
);
  localparam int SQW = $clog2(SQ_DEPTH);

  // TODO 1: The store queue. A struct per entry: av (address and data valid), addr (aligned to 8), mask, data
  //   (in byte lanes), size, baddr (byte address). Three pointers with a wrap bit: sq_hd (next to drain),
  //   sq_cm (next to commit), sq_tl (next free).
  // - sq_empty = no committed store left to drain (sq_hd == sq_cm). sq_space for one and for two.
  // - sq_tail_ptr[0] = the tail; [1] is one further if slot 0 is a store.

  // TODO 2: Two lane helpers. lane_mask(size, offset): the byte enables. lane_data(size, value): the value
  //   repeated in all lanes, so the right bytes are there whatever the offset is.
  //   Syntax: {4{v[15:0]}}

  // TODO 3: load_ext(word, offset, size, unsigned, fp): shift the lane down and sign- or zero-extend. fp: a
  //   32-bit value gets ones above it (NaN boxing, Phase 6). misaligned(address, size).

  // TODO 4: The AG stage. function dead(uop): [Phase 7] younger than a squashing branch. Return 0 until then.

  // TODO 5: The address: rs1 + imm, for AMOs rs1 alone. Name the stage's inputs x_valid, x_u, x_b, x_slot
  //   (they are in_valid, in_u, in_b, in_slot), the size ag_size = f3[1:0], and ag_misal.

  // TODO 6: [Phase 5] The data TLB, an instance of tlb with 8 entries. Until then dt_hit = 0 and dt_en is 0
  //   anyway.

  // TODO 7: What happens to this access. Loads and LR read, everything else writes (ag_acc). Exactly one of
  //   ag_ok, ag_miss, ag_exc:
  // - Misaligned: cause 4 for loads, 6 for the rest.
  // - [Phase 5] Translation on: not canonical, no permission or a stored page fault: cause 13 or 15. A stored
  //   access fault: 5 or 7. No TLB entry: ag_miss, and ask the walker (ptw_req). ag_pa = the physical address.
  // - The physical address does not exist (pma_exists): cause 5 or 7. Otherwise ag_ok.

  // TODO 8: A store is complete after AG: st_done and st_rob.

  // TODO 9: The register between AG and MEM, a struct m_q: valid, uop, address, rs2 value, issue queue slot.

  // TODO 10: older_n = the number of store queue entries older than this load (its sq_ptr minus sq_hd).
  //   ld_mask = the bytes it needs.

  // TODO 11: The search, one always_comb. Walk from the oldest to the youngest entry and look only at the
  //   first older_n:
  // - An entry without an address sets unk.
  // - An entry with the same 8-byte address and at least one common byte: ovl = 1; fwd_ok = it covers every
  //   byte of the load; remember its data. A later (younger) match overwrites an earlier one, which is just
  //   what program order wants.

  // TODO 12: The return queue: oq[4] of {uop, offset, done, squashed, data}, head oq_h, count oq_n. drop_n
  //   counts answers that will still arrive for loads that a flush removed. The AMO state machine: R_IDLE,
  //   R_AMO_RD, R_AMO_WAIT, R_AMO_WR, R_DONE, with its operand registers. The reservation of LR: resv_v and
  //   resv_a.

  // TODO 13: amo_busy and busy (anything in the return queue, any answer to drop, or an AMO).

  // TODO 14: Who gets a memory answer? Memory answers reads in order. So: one to drop if drop_n is not 0; else
  //   the AMO if it waits; else the oldest queue entry that is not done yet (w_idx). n_wait = the number of
  //   entries still waiting.

  // TODO 15: oq_pop: the head entry is done, or its answer arrives right now. oq_hdata: its data.

  // TODO 16: Decode the MEM stage: m_is_ld, m_is_amo, m_io (neither DRAM nor ROM), m_head_ok (it is the oldest
  //   instruction and the store queue is drained). The drain request: the oldest entry is committed (sq_hd
  //   differs from sq_cm).

  // TODO 17: The decision for the MEM stage.
  // - A load replays if the return queue is full, unk, a partial overlap, a device load that is not at the
  //   head (it must not be speculative), or memory is not ready. It also replays if the store queue is full
  //   and wants to drain, else both wait forever.
  // - With a full overlap it takes the store's data (ld_go, ld_fwd). Otherwise it goes to memory (ld_go,
  //   ld_req).
  // - An AMO starts only at the head and when nothing else is running (amo_go), else it replays.

  // TODO 18: The memory port, by priority: load, AMO read, AMO write, store drain. dr_fire when a drain is
  //   accepted.

  // TODO 19: AMO arithmetic from funct5: SWAP 00001, ADD 00000, XOR 00100, AND 01100, OR 01000, MIN 10000, MAX
  //   10100, MINU 11000, MAXU 11100; SC just writes rs2. The word forms compare only 32 bits.

  // TODO 20: Feedback to the issue queue: port 0 from AG (release stores and faults, replay after a TLB miss),
  //   port 1 from MEM (release one cycle after ld_go or amo_go, replay on ld_replay). The exception output xc:
  //   ag_exc with the cause and tval = the address.

  // TODO 21: The sequential block with reset. Before the flush check, things that a flush does not stop:
  //   wb.valid falls back to 0, drop_n counts down, committed stores advance sq_cm, a drain advances sq_hd and
  //   clears a reservation on the same address. The next TODOs continue inside this always_ff.

      // TODO 22: Flush: sq_tl goes back to the committed pointer (including this cycle's commits), m_q
      //   empties, waiting loads move to drop_n.
        // TODO 23: No flush: allocate entries (av = 0), a store at AG fills its entry, a load or AMO
        //   moves to m_q.

        // TODO 24: The return queue: an answer fills entry w_idx, ld_go pushes, oq_pop writes the result
        //   to wb and advances.

  // TODO 25: The AMO machine. LR: read, set the reservation. SC: with a valid reservation on the same address
  //   write and return 0, else return 1 without writing. Others: read, compute, write, return the old value.

endmodule
`default_nettype wire
