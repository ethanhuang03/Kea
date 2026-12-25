// Lab 5.6: GPIO and SPI from software on the SoC, through the PLIC. Prints the result on the UART.
// tb_soc wires GPIO outputs 15:0 to inputs 31:16 and puts an SPI slave on GPIO 0 that answers every byte
// with the inverse of the previous one.
typedef unsigned int u32; typedef unsigned char u8;
#define R(a) (*(volatile u32 *)(a))
#define B(a) (*(volatile u8 *)(a))
enum { UART = 0x10000000, SPI = 0x10001000, GPIO = 0x10002000, PLIC = 0x0c000000 };
static volatile int n_spi, n_gpio, bad;
static u8 tx[16], rx[16]; static volatile int txc, rxc, len;
static void puts_(const char *s) { for (; *s; s++) { while (!(B(UART + 5) & 0x20)); B(UART) = *s; } }
__attribute__((interrupt, aligned(4))) static void trap(void) {
  long cause; __asm__ volatile("csrr %0, mcause" : "=r"(cause));
  if (cause >= 0 || (cause & 63) != 11) { puts_("KEA: unexpected trap\n"); for (;;); }
  u32 id = R(PLIC + 0x200004);
  if (id == 2) {                                         // SPI: as in Linux's spi-oc-tiny
    n_spi++; R(SPI + 8) = 0;
    rx[rxc++] = R(SPI);
    if (rxc < len) { if (txc < len) { R(SPI + 4) = tx[txc++]; R(SPI + 8) = 2; } else R(SPI + 8) = 1; }
  } else if (id == 3) { n_gpio++; R(GPIO + 0x10) = R(GPIO + 0x10); }
  else bad = 1;
  R(PLIC + 0x200004) = id;
}
static void check(int ok, const char *what) { if (!ok) { bad = 1; puts_("FAILED: "); puts_(what); puts_("\n"); } }
int main(void) {
  __asm__ volatile("csrw mtvec, %0" :: "r"(trap));
  B(UART + 3) = 0x83; B(UART) = 1; B(UART + 1) = 0; B(UART + 3) = 3; B(UART + 2) = 7;
  R(GPIO + 4) = 0x0001; R(GPIO) = 0xffff;                // pin 0 is the chip select: high before it is driven
  R(GPIO + 4) = 0xa5a5; for (int i = 0; i < 4; i++) R(GPIO + 8);
  check(R(GPIO + 4) >> 16 == 0xa5a5, "GPIO loopback");
  R(PLIC + 8) = 1; R(PLIC + 12) = 1; R(PLIC + 0x2000) = (1 << 2) | (1 << 3); R(PLIC + 0x200000) = 0;
  __asm__ volatile("csrs mie, %0\n csrsi mstatus, 8" :: "r"(1 << 11));
  R(GPIO + 8) = 1 << 20;                                 // rising edge on input 20 = output 4
  R(GPIO + 4) = 0x0011; for (int i = 0; i < 100 && !n_gpio; i++) R(GPIO);
  check(n_gpio == 1, "GPIO interrupt");
  for (int mode = 0; mode < 4; mode++) {
    R(SPI + 0xc) = mode; R(SPI + 0x10) = 31;                    // one byte = 1,024 clocks: RXDATA must be read before the next byte ends
    len = 16; rxc = 0; txc = 0; for (int i = 0; i < 16; i++) tx[i] = 17 * i + mode + 1;
    R(GPIO + 4) = 0x0010;                                // select
    R(SPI + 4) = tx[txc++]; R(SPI + 4) = tx[txc++]; R(SPI + 8) = 2;
    while (rxc < len) __asm__ volatile("wfi");
    R(GPIO + 4) = 0x0011;
    check(rx[0] == 0xff, "SPI first byte");
    for (int i = 1; i < 16; i++) check(rx[i] == (u8)~tx[i - 1], "SPI data");
  }
  check(n_spi == 64, "SPI interrupt count");
  puts_(bad ? "KEA: SPI or GPIO is WRONG\n" : "KEA: SPI and GPIO work\n");
  for (;;);
}
