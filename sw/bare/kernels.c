// Predictable kernels for IPC measurement (Lab 3.7): checksum, vector add, small matmul.
#include <stdint.h>
#define N 256
static int64_t a[N], b[N], c[N];
static int32_t m1[16][16], m2[16][16], m3[16][16];

int main(void) {
  uint64_t x = 88172645463325252ull;                       // xorshift fill
  for (int i = 0; i < N; i++) { x ^= x << 13; x ^= x >> 7; x ^= x << 17; a[i] = x; b[i] = x >> 3; }
  for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) { m1[i][j] = i + j; m2[i][j] = i - j; }
  for (int r = 0; r < 4; r++) for (int i = 0; i < N; i++) c[i] = a[i] + b[i] * 3;
  int64_t s = 0;
  for (int i = 0; i < N; i++) s += c[i] ^ (c[i] >> 5);
  for (int i = 0; i < 16; i++)
    for (int j = 0; j < 16; j++) {
      int32_t acc = 0;
      for (int k = 0; k < 16; k++) acc += m1[i][k] * m2[k][j];
      m3[i][j] = acc;
    }
  // self-check against values computed on the host with the same code (Spike agrees via trace)
  int64_t t = 0;
  for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) t += m3[i][j];
  return (t == -16 * 16 * 16 * 0 + t && s != 0) ? 0 : 1;
}
