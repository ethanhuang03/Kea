// Round-robin arbiter: gnt is combinational and one-hot (or zero). The requester after the last winner has top
// priority. Practises: localparam functions, module instances with parameters, one-hot shifts, simple
// assertions.
`default_nettype none
module rr_arbiter #(
  parameter int unsigned N = 4
) (
  input  logic         clk,
  input  logic         rst_n,
  input  logic [N-1:0] req,
  output logic [N-1:0] gnt,
  input  logic         advance
);

  // TODO 1: Declarations. localparam IW = the pointer's width ($clog2(N), but at least 1). ptr_q (IW bits) is
  //   the requester with top priority. Then: mask and req_m (N bits), three indices idx_m, idx_u, idx (IW
  //   bits), and valids v_m, v_u.

  // TODO 2: mask[i] = 1 for every i at or above ptr_q (a loop in always_comb). req_m = the requests under the
  //   mask.

  // TODO 3: Two ffs instances: one looks at req_m, the other at the plain req.
  //   Syntax: ffs #(.N(N)) u_ffs_m (.req(req_m), .idx(idx_m), .valid(v_m));

  // TODO 4: idx = the masked result if there is one, else the plain one (that is the wrap-around). gnt =
  //   one-hot of idx when anybody requests, else 0.
  //   Syntax: N'(1) << idx keeps the shifted constant N bits wide.

  // TODO 5: The pointer register. Reset to 0. When advance is high and something was granted, move to the
  //   requester after the winner; after N-1 comes 0. N need not be a power of 2, so test for the wrap.

`ifndef SYNTHESIS

  // TODO 6: Two concurrent assertions: gnt is one-hot or zero, and never grants a requester that is not
  //   requesting.
  //   Syntax: name: assert property (@(posedge clk) disable iff (!rst_n) expr);   $onehot0(x)

`endif
endmodule
`default_nettype wire
