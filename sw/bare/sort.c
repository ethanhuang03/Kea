// Bubble sort of 100 pseudo-random numbers; returns 0 when sorted correctly.
#define N 100
static long a[N];
int main(void) {
  unsigned long x = 12345;
  for (int i = 0; i < N; i++) { x = x * 6364136223846793005UL + 1442695040888963407UL; a[i] = (long)(x >> 20) - (1L << 42); }
  for (int i = 0; i < N - 1; i++)
    for (int j = 0; j < N - 1 - i; j++)
      if (a[j] > a[j + 1]) { long t = a[j]; a[j] = a[j + 1]; a[j + 1] = t; }
  for (int i = 0; i < N - 1; i++) if (a[i] > a[i + 1]) return i + 1;
  return 0;
}
