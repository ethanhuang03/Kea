// A plain AXI4 slave memory for the module benches. +axi_stall=PERCENT, +axi_lat=N, +axi_rq=N (reads in flight).
// Given.
module axi_mem_model
  import axi_pkg::*;
#(
  parameter logic [31:0] BASE  = 32'h8000_0000,
  parameter int          BYTES = 1 << 22
) (
  input  logic      clk,
  input  logic      rst_n,
  input  axi_req_t  req,
  output axi_resp_t resp
);
  logic [7:0] mem [BYTES];
  int stall = 0, lat = 0, rq_max = 1;
  initial begin
    foreach (mem[i]) mem[i] = 8'h00;
    void'($value$plusargs("axi_stall=%d", stall));
    void'($value$plusargs("axi_lat=%d", lat));
    void'($value$plusargs("axi_rq=%d", rq_max));
  end

  function automatic logic [31:0] beat_addr(ax_t a, int n);
    logic [31:0] bytes, base, wrap;
    bytes = 32'd1 << a.size;
    if (a.burst == BURST_FIXED) return a.addr;
    if (a.burst == BURST_WRAP) begin
      wrap = bytes * (a.len + 1);
      base = a.addr & ~(wrap - 1);
      return base + ((a.addr - base + n * bytes) % wrap);
    end
    return (a.addr & ~(bytes - 1)) + n * bytes;
  endfunction

  // ---------------- reads
  ax_t  ar_q;  logic r_act; int r_n, r_wait;
  ax_t  arf[$]; int art[$], now = 0;       // reads waiting behind the current one, and when they arrived
  int   n_arf = 0;
  // ---------------- writes
  ax_t  aw_q;  logic aw_have, w_act, b_pend; int w_n;

  logic rnd_ar, rnd_aw;                 // random ready, changed away from the clock edge
  always @(negedge clk) begin
    rnd_ar <= ($urandom_range(99) >= stall);
    rnd_aw <= ($urandom_range(99) >= stall);
  end

  always_comb begin
    resp = '0;
    resp.ar_ready = (!r_act || n_arf + 1 < rq_max) && rst_n && rnd_ar;
    resp.aw_ready = !aw_have && !b_pend && rst_n && rnd_aw;
    resp.w_ready  = aw_have && !b_pend && rst_n;
    resp.r_valid  = r_act && r_wait == 0;
    if (resp.r_valid) begin
      logic [31:0] a; logic [63:0] d;
      a = beat_addr(ar_q, r_n);
      d = '0;
      for (int i = 0; i < 8; i++) begin
        logic [31:0] o; o = {a[31:3], 3'b000} + i - BASE;
        if (o < BYTES) d[8*i +: 8] = mem[o];
      end
      resp.r = '{id: ar_q.id, data: d, resp: RESP_OKAY, last: r_n == ar_q.len};
    end
    resp.b_valid = b_pend;
    resp.b = '{id: aw_q.id, resp: RESP_OKAY};
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      r_act <= 0; aw_have <= 0; b_pend <= 0; arf.delete(); art.delete(); n_arf <= 0;
    end else begin
      now++;
      if (req.ar_valid && resp.ar_ready) begin
        if (r_act) begin arf.push_back(req.ar); art.push_back(now); end
        else begin ar_q <= req.ar; r_act <= 1; r_n <= 0; r_wait <= lat; end
      end
      if (r_act && r_wait > 0) r_wait <= r_wait - 1;
      if (resp.r_valid && req.r_ready) begin
        r_n <= r_n + 1;
        if (r_n == ar_q.len) begin
          if (arf.size() > 0) begin
            int t;
            t = art.pop_front();
            ar_q <= arf.pop_front(); r_n <= 0; r_wait <= (now - t >= lat) ? 0 : lat - (now - t);
          end else r_act <= 0;
        end
      end
      n_arf <= arf.size();
      if (req.aw_valid && resp.aw_ready) begin aw_q <= req.aw; aw_have <= 1; w_n <= 0; end
      if (req.w_valid && resp.w_ready) begin
        logic [31:0] a;
        a = beat_addr(aw_q, w_n);
        for (int i = 0; i < 8; i++) if (req.w.strb[i]) begin
          logic [31:0] o; o = {a[31:3], 3'b000} + i - BASE;
          if (o < BYTES) mem[o] = req.w.data[8*i +: 8];
        end
        w_n <= w_n + 1;
        if (req.w.last) begin aw_have <= 0; b_pend <= 1; end
      end
      if (b_pend && req.b_ready) b_pend <= 0;
    end
  end
endmodule
