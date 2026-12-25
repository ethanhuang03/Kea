// Adapters between the interface and the struct ports: axi_m2p for a master agent, axi_p2s for a slave agent.
// Given.
module axi_m2p import axi_pkg::*; (axi_if a, output axi_req_t q, input axi_resp_t p);      // master agent -> DUT slave port
  assign q.aw_valid = a.awvalid; assign q.aw = '{id: a.awid, addr: a.awaddr, len: a.awlen, size: a.awsize, burst: burst_e'(a.awburst)};
  assign q.w_valid = a.wvalid;   assign q.w  = '{data: a.wdata, strb: a.wstrb, last: a.wlast};
  assign q.b_ready = a.bready;
  assign q.ar_valid = a.arvalid; assign q.ar = '{id: a.arid, addr: a.araddr, len: a.arlen, size: a.arsize, burst: burst_e'(a.arburst)};
  assign q.r_ready = a.rready;
  assign a.awready = p.aw_ready; assign a.wready = p.w_ready; assign a.bvalid = p.b_valid; assign a.bid = p.b.id; assign a.bresp = p.b.resp;
  assign a.arready = p.ar_ready; assign a.rvalid = p.r_valid; assign a.rid = p.r.id; assign a.rdata = p.r.data;
  assign a.rresp = p.r.resp; assign a.rlast = p.r.last;
endmodule
module axi_p2s import axi_pkg::*; (axi_if a, input axi_req_t q, output axi_resp_t p);      // DUT master port -> slave agent
  assign a.awvalid = q.aw_valid; assign a.awid = q.aw.id; assign a.awaddr = q.aw.addr; assign a.awlen = q.aw.len; assign a.awsize = q.aw.size; assign a.awburst = q.aw.burst;
  assign a.wvalid = q.w_valid; assign a.wdata = q.w.data; assign a.wstrb = q.w.strb; assign a.wlast = q.w.last; assign a.bready = q.b_ready;
  assign a.arvalid = q.ar_valid; assign a.arid = q.ar.id; assign a.araddr = q.ar.addr; assign a.arlen = q.ar.len; assign a.arsize = q.ar.size; assign a.arburst = q.ar.burst;
  assign a.rready = q.r_ready;
  assign p.aw_ready = a.awready; assign p.w_ready = a.wready; assign p.b_valid = a.bvalid; assign p.b = '{id: a.bid, resp: resp_e'(a.bresp)};
  assign p.ar_ready = a.arready; assign p.r_valid = a.rvalid; assign p.r = '{id: a.rid, data: a.rdata, resp: resp_e'(a.rresp), last: a.rlast};
endmodule
