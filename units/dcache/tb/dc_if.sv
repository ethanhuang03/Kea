// Core side of the D-cache as an interface. Given.
interface dc_if (input logic clk, input logic rst_n);
  logic        req_valid, req_ready, req_we;
  logic [63:0] req_addr, req_wdata;
  logic [7:0]  req_wstrb;
  logic [1:0]  req_size;
  logic        resp_valid, resp_err;
  logic [63:0] resp_data;
  logic        flush_req, flush_ack;
endinterface
