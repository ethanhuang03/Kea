// PLIC: collects up to 31 interrupt lines and offers the most important one to M-mode (context 0) and S-mode
// (context 1). Reading the claim register takes the interrupt; writing it says "done". Until then the same
// source cannot interrupt again.
//   0x000004 + 4(i-1) priority    0x001000 pending    0x002000 + 0x80c enable    0x200000 + 0x1000c threshold
//   0x200004 + 0x1000c claim Practises: a priority search, a register with a side effect on read, blocking
//   variables inside always_ff.
`default_nettype none
module plic
  import axi_pkg::*;
#(
  parameter int NSRC = 31
) (
  input  logic          clk,
  input  logic          rst_n,
  input  axil_req_t     req,
  output axil_resp_t    resp,
  input  logic [NSRC:1] src,
  output logic [1:0]    eip               // [0] meip, [1] seip
);

  // TODO 1: State: prio[1..NSRC], pend, busy (claimed, not done), en and thr per context. best[c] is
  //   combinational.

  // TODO 2: best[c]: among pending and enabled sources the one with the highest priority that is above the
  //   threshold; on a tie the lowest number. eip[c] = there is one.

  // TODO 3: function reg_rd(word address): the 32-bit register, 0 if there is none.

  // TODO 4: The bus answers.

  // TODO 5: The sequential block with reset. Work on copies p and b of pend and busy, because several things
  //   can change them in one cycle. First: a line that is high and not busy becomes pending.

      // TODO 6: Reads. The bus is 64 bits wide: return the pair of registers. A claim happens only for the
      //   exact address of the claim register: the source leaves pend and enters busy.

    // TODO 7: Writes: each 32-bit half that has strobes is one register. A write to claim ends the service
    //   of that source. Store p and b.
endmodule
`default_nettype wire
