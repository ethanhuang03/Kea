// SPI slave model for all four modes, used by tb_spi_gpio and by the SoC harness. Given.
module spi_slave (input wire cs_n, sck, mosi, output logic miso, input wire cpol, cpha);
  logic [7:0] got [$], give [$], tx, rx; int n; int errors = 0;
  initial miso = 1;
  task automatic load(); tx = (give.size() > 0) ? give.pop_front() : 8'hff; endtask
  always @(negedge cs_n) begin
    n = 0;
    if (sck !== cpol) begin errors++; $display("ERROR SCK not idle at select"); end
    if (!cpha) begin load(); miso = tx[7]; tx = tx << 1; end
  end
  always @(posedge cs_n) begin miso = 1; if (n != 0) begin errors++; $display("ERROR partial byte: %0d bits", n); end end
  always @(sck) if (!cs_n) begin
    if ((sck != cpol) ^ cpha) begin                     // sampling edge
      rx = {rx[6:0], mosi}; n++;
      if (n == 8) begin got.push_back(rx); n = 0; end
    end else begin                                      // shifting edge
      if (n == 0) load();
      miso = tx[7]; tx = tx << 1;
    end
  end
endmodule
