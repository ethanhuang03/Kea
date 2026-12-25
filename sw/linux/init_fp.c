// Lab 6: hard-float /init. Two processes compute different constants with a yield after every
// term, so the kernel saves and restores the f registers and fcsr between them (mstatus.FS):
//   parent: pi = 16 atan(1/5) - 4 atan(1/239), child: e = sum of 1/k!
// A double holds pi to 15 or 16 digits; 15 are printed. The parent also runs with frm = RTZ
// around each yield and checks that it finds its own rounding mode again.
// Nothing here sets gp, so link with --no-relax-gp (build_linux.sh): a crt0 would load __global_pointer$.
typedef unsigned long u64;
static long sys(long n, long a, long b, long c, long d, long e) {
  register long a0 __asm__("a0") = a, a1 __asm__("a1") = b, a2 __asm__("a2") = c, a3 __asm__("a3") = d,
                a4 __asm__("a4") = e, a7 __asm__("a7") = n;
  __asm__ volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a7) : "memory");
  return a0;
}
enum { WRITE = 64, EXIT = 93, YIELD = 124, CLONE = 220, WAIT4 = 260 };
static long lost;
static void yield(void) {
  long m;
  __asm__ volatile("fsrmi 1");
  sys(YIELD, 0, 0, 0, 0, 0);
  __asm__ volatile("frrm %0\n fsrmi 0" : "=r"(m));
  if (m != 1) lost = 1;
}
static double atan_inv(double n) {
  double t = 1.0 / n, s = 0.0, q = 1.0 / (n * n);
  for (int k = 0; k < 14; k++) { s += t / (double)(4 * k + 1) - t * q / (double)(4 * k + 3); t *= q * q; yield(); }
  return s;
}
static void put(const char *s) { long n = 0; while (s[n]) n++; sys(WRITE, 1, (long)s, n, 0, 0); }
static u64 show(const char *name, double x) {
  char b[64]; int i = 0;
  u64 v = (u64)(x * 1e14);
  while (*name) b[i++] = *name++;
  for (int k = 14; k >= 0; k--) {
    u64 p = 1; for (int j = 0; j < k; j++) p *= 10;
    b[i++] = '0' + v / p % 10; if (k == 14) b[i++] = '.';
  }
  b[i++] = '\n'; b[i] = 0; put(b);
  return v;
}
void _start(void) {
  long pid = sys(CLONE, 17 /* SIGCHLD */, 0, 0, 0, 0);
  if (pid == 0) {
    double e = 1.0, t = 1.0;
    for (int k = 1; k < 28; k++) { t /= (double)k; e += t; yield(); }
    sys(EXIT, show("KEA: e  = ", e) == 271828182845904ul && !lost ? 0 : 1, 0, 0, 0, 0);
  }
  double pi = 16.0 * atan_inv(5.0) - 4.0 * atan_inv(239.0);
  int st = -1;
  u64 v = show("KEA: pi = ", pi);
  sys(WAIT4, pid, (long)&st, 0, 0, 0);
  put(v == 314159265358979ul && st == 0 && !lost ? "KEA: floating point works in user mode\n" : "KEA: floating point is WRONG\n");
  for (;;) sys(YIELD, 0, 0, 0, 0, 0);
}
