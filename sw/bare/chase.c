// Lab 7.4 workload: dependent misses. Follows a random cycle through 1024 lines (64 KB), so each
// address is known only when the previous miss returns. MSHRs cannot help here.
#include <stdint.h>
#define N 1024
struct node { struct node *next; uint64_t pad[7]; };
static struct node n[N] __attribute__((aligned(64)));
static uint16_t ord[N];
int main(void) {
  uint64_t x = 88172645463325252ull;
  for (int i = 0; i < N; i++) ord[i] = i;
  for (int i = N - 1; i > 0; i--) {                    // shuffle; 0 stays the start
    x ^= x << 13; x ^= x >> 7; x ^= x << 17;
    int j = x % (i + 1); uint16_t t = ord[i]; ord[i] = ord[j]; ord[j] = t;
  }
  for (int i = 0; i < N; i++) n[ord[i]].next = &n[ord[(i + 1) % N]];
  struct node *p = &n[ord[0]];
  for (int i = 0; i < 4 * N; i++) p = p->next;
  return p == &n[ord[0]] ? 0 : 1;
}
