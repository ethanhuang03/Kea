// Copies a struct port pair to an interface, so that monitors and the checker can watch it. Given.
module axi_tap import axi_pkg::*; (input axi_req_t q, input axi_resp_t p, axi_if aif);
  assign aif.awvalid = q.aw_valid; assign aif.awid = q.aw.id; assign aif.awaddr = q.aw.addr;
  assign aif.awlen = q.aw.len; assign aif.awsize = q.aw.size; assign aif.awburst = q.aw.burst;
  assign aif.wvalid = q.w_valid; assign aif.wdata = q.w.data; assign aif.wstrb = q.w.strb; assign aif.wlast = q.w.last;
  assign aif.bready = q.b_ready;
  assign aif.arvalid = q.ar_valid; assign aif.arid = q.ar.id; assign aif.araddr = q.ar.addr;
  assign aif.arlen = q.ar.len; assign aif.arsize = q.ar.size; assign aif.arburst = q.ar.burst;
  assign aif.rready = q.r_ready;
  assign aif.awready = p.aw_ready; assign aif.wready = p.w_ready;
  assign aif.bvalid = p.b_valid; assign aif.bid = p.b.id; assign aif.bresp = p.b.resp;
  assign aif.arready = p.ar_ready;
  assign aif.rvalid = p.r_valid; assign aif.rid = p.r.id; assign aif.rdata = p.r.data;
  assign aif.rresp = p.r.resp; assign aif.rlast = p.r.last;
endmodule
