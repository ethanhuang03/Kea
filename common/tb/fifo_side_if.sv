// Side-band signals that are not part of either valid/ready channel: flush (driven by the test), count, and
// copies of some signals as they were at the last clock edge, for the model and the coverage. Given.
interface fifo_side_if #(parameter int DEPTH = 8) (input logic clk, input logic rst_n);
  logic                   flush;
  logic [$clog2(DEPTH):0] count;
  // values as they were at the last clock edge (sampled with the edge)
  logic flush_q, push_q, pop_q, out_valid_q, out_ready_q;
  logic [$clog2(DEPTH):0] count_q;
endinterface
