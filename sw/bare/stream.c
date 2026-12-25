// Lab 7.4 workload: independent misses. Sums and copies 64 KB arrays (4x the D-cache) with a stride
// of one line, so nearly every load misses and none depends on another.
#include <stdint.h>
#define N 8192
static uint64_t a[N], b[N];
int main(void) {
  for (int i = 0; i < N; i += 8) a[i] = i * 0x9e3779b97f4a7c15ull;
  uint64_t s = 0, r = 0;
  for (int p = 0; p < 4; p++)
    for (int i = 0; i < N; i += 32) s += a[i] + a[i + 8] + a[i + 16] + a[i + 24];
  for (int i = 0; i < N; i += 8) b[i] = a[i] ^ s;
  for (int i = 0; i < N; i += 8) r += i * 0x9e3779b97f4a7c15ull;
  return s == 4 * r ? 0 : 1;
}
