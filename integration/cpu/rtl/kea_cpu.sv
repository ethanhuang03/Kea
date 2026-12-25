// Core, both caches and the crossbar. Two AXI ports leave it: DRAM, and everything below 8000_0000 (boot ROM,
// devices). Practises: a wiring level with few lines of logic.
`default_nettype none
module kea_cpu
  import cpu_pkg::*;
  import ooo_pkg::*;
  import axi_pkg::*;
#(
  parameter xlen_t RESET_PC = 64'h8000_0000
) (
  input  logic        clk,
  input  logic        rst_n,
  output axi_req_t    mem_req,
  input  axi_resp_t   mem_resp,
  output axi_req_t    io_req,
  input  axi_resp_t   io_resp,
  // interrupt lines
  input  logic        irq_mtip,
  input  logic        irq_msip,
  input  logic        irq_meip,
  input  logic        irq_seip,
  output logic [1:0]  priv,
  // commit trace
  output logic [1:0]  tr_valid,
  output xlen_t       tr_pc    [2],
  output logic [31:0] tr_instr [2],
  output logic [1:0]  tr_rd_we,
  output logic [5:0]  tr_rd    [2],
  output xlen_t       tr_wdata [2],
  output logic        halt,
  output logic [4:0]  halt_cause,
  output xlen_t       halt_pc
);
  logic        im_req_valid, im_req_ready, im_resp_valid, im_resp_fault;
  xlen_t       im_req_addr;
  logic [63:0] im_resp_data;
  logic        dm_req_valid, dm_req_ready, dm_req_we, dm_resp_valid;
  xlen_t       dm_req_addr;
  logic [63:0] dm_req_wdata, dm_resp_data;
  logic [7:0]  dm_req_wstrb;
  logic [1:0]  dm_req_size, st_dispatch;
  logic        fencei_req, fencei_ack, st_flush;
  axi_req_t    c_req  [2];                // [0] I-cache, [1] D-cache
  axi_resp_t   c_resp [2];

  // TODO 1: The two miss events for the performance counters: a refill address was accepted. A D-cache read
  //   with len = 0 is a device access and does not count.

  // TODO 2: The core, instance name u_core (benches look inside). All names match, so .* is enough.

  // TODO 3: FENCE.I: first write back the D-cache, then invalidate the I-cache. The bit dc_clean remembers
  //   that the first step is done; fencei_ack is the I-cache's ack.

  // TODO 4: The I-cache, AXI ID 0.

  // TODO 5: The D-cache, AXI ID 1. [Phase 7] With CFG_NBDC the non-blocking one.

  // TODO 6: The crossbar: 2 masters, 2 slaves. Slave 0: DRAM at 8000_0000, 128 MB. Slave 1: everything below
  //   8000_0000.
  //   Syntax: .BASE({32'h0000_0000, 32'h8000_0000})   the leftmost element has the highest index
endmodule
`default_nettype wire
