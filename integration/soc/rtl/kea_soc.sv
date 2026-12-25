// The system on chip: CPU, bridge to AXI4-Lite, demux, and the devices. DRAM stays outside.
//   0000_1000 boot ROM   0200_0000 CLINT   0c00_0000 PLIC   1000_0000 UART   1000_1000 SPI   1000_2000 GPIO
//   8000_0000 DRAM
`default_nettype none
module kea_soc
  import cpu_pkg::*;
  import axi_pkg::*;
#(
  parameter string ROM_INIT = "boot_rom.hex",
  parameter int    MTIME_PRESCALE = 100
) (
  input  logic        clk,
  input  logic        rst_n,
  output axi_req_t    mem_req,
  input  axi_resp_t   mem_resp,
  output logic        uart_tx,
  input  logic        uart_rx,
  output logic        spi_sck, spi_mosi,       // chip selects are GPIO outputs
  input  logic        spi_miso,
  input  logic [31:0] gpio_i,
  output logic [31:0] gpio_o, gpio_oe,
  // commit trace (for the testbench)
  output logic [1:0]  tr_valid,
  output xlen_t       tr_pc    [2],
  output logic [31:0] tr_instr [2],
  output logic [1:0]  tr_rd_we,
  output logic [5:0]  tr_rd    [2],
  output xlen_t       tr_wdata [2],
  output logic [1:0]  priv
);
  axi_req_t  io_req;
  axi_resp_t io_resp;
  logic      mtip, msip, uart_irq, spi_irq, gpio_irq;
  logic [1:0] eip;
  logic       halt;
  logic [4:0] halt_cause;
  xlen_t      halt_pc;

  // TODO 1: The CPU, with RESET_PC = 1000 (the boot ROM). eip[0] goes to MEIP, eip[1] to SEIP.

  axil_req_t  l_req;
  axil_resp_t l_resp;

  // TODO 2: The bridge.

  // TODO 3: The demux with 6 slaves.

  // TODO 4: The devices. Call them u_rom, u_clint, u_plic, u_uart, u_spi, u_gpio: the bench looks inside some
  //   of them. PLIC sources: 1 UART, 2 SPI, 3 GPIO. (SPI and GPIO come in Lab 5.6: leave p_resp[4] and [5] at
  //   0 until then.)
endmodule
`default_nettype wire
