// Lab 6: reference model and stimulus for tb_fpu, over DPI. Expected values come from Berkeley
// SoftFloat (built with SPECIALIZE_TYPE=RISCV), or from testfloat_gen's level-1 vectors.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
extern "C" {
#include "softfloat.h"
}
enum { MADD, MSUB, NMSUB, NMADD, ADD, SUB, MUL, DIV, SQRT, SGNJ, MINMAX, CMP, CLASS, MVXF, MVFX, I2F, F2I, F2F };
static uint64_t S[2] = {0x9e3779b97f4a7c15ull, 0xd1b54a32d192ed03ull};
static uint64_t rnd() {
  uint64_t a = S[0], b = S[1]; S[0] = b; a ^= a << 23; S[1] = a ^ b ^ (a >> 17) ^ (b >> 26); return S[1] + b;
}
static uint64_t box(uint32_t v) { return 0xffffffff00000000ull | v; }
// Random operand: half uniform bits, half with special exponents and sparse or dense fractions
static uint64_t operand(int d, uint64_t near) {
  uint64_t r = rnd(), k = rnd();
  int eb = d ? 11 : 8, fb = d ? 52 : 23;
  uint64_t fm = (1ull << fb) - 1, em = (1ull << eb) - 1, f = r & fm, e = (r >> 53) & em, s = r >> 63;
  switch (k & 15) {
    case 0: e = 0; break;                                      // subnormal
    case 1: e = 0; f = 0; break;                               // zero
    case 2: e = em; f = 0; break;                              // infinity
    case 3: e = em; break;                                     // NaN
    case 4: e = em - 1 - (k >> 8) % 3; break;                  // close to overflow
    case 5: e = 1 + (k >> 8) % 3; break;                       // close to underflow
    case 6: f = fm << ((k >> 8) % fb) & fm; break;             // runs of ones
    case 7: f = 1ull << ((k >> 8) % fb); break;                // one bit
    case 8: case 9: case 10:                                   // exponent near another operand: cancellation
      e = (((near >> fb) & em) + (k >> 8) % 5 - 2) & em; if (k & 16) f = (near & fm) ^ ((k >> 20) & 3); break;
    case 11: f = 0; break;
    default: break;
  }
  uint64_t v = (s << (eb + fb)) | (e << fb) | f;
  if (!d) { v = box(v); if ((k >> 40) % 64 == 0) v ^= 1ull << (32 + (k >> 50) % 32); }   // sometimes badly boxed
  return v;
}
static uint32_t un(uint64_t v) { return (v >> 32) == 0xffffffffu ? (uint32_t)v : 0x7fc00000u; }
static float32_t f32(uint64_t v) { return float32_t{un(v)}; }
static float64_t f64(uint64_t v) { return float64_t{v}; }
static uint64_t model(int op, int d, int rm, int ity, uint64_t a, uint64_t b, uint64_t c) {
  const uint64_t SG = d ? 1ull << 63 : 0x80000000ull;
  switch (op) {
    case MADD: case MSUB: case NMSUB: case NMADD: {
      uint64_t na = (op == NMSUB || op == NMADD) ? SG : 0, nc = (op == MSUB || op == NMADD) ? SG : 0;
      if (d) return f64_mulAdd(float64_t{a ^ na}, f64(b), float64_t{c ^ nc}).v;
      return box(f32_mulAdd(float32_t{(uint32_t)(un(a) ^ na)}, f32(b), float32_t{(uint32_t)(un(c) ^ nc)}).v);
    }
    case ADD:  return d ? f64_add(f64(a), f64(b)).v : box(f32_add(f32(a), f32(b)).v);
    case SUB:  return d ? f64_sub(f64(a), f64(b)).v : box(f32_sub(f32(a), f32(b)).v);
    case MUL:  return d ? f64_mul(f64(a), f64(b)).v : box(f32_mul(f32(a), f32(b)).v);
    case DIV:  return d ? f64_div(f64(a), f64(b)).v : box(f32_div(f32(a), f32(b)).v);
    case SQRT: return d ? f64_sqrt(f64(a)).v : box(f32_sqrt(f32(a)).v);
    case SGNJ: {
      uint64_t x = d ? a : un(a), y = d ? b : un(b), s = rm == 0 ? y & SG : rm == 1 ? ~y & SG : (x ^ y) & SG;
      uint64_t r = (x & ~SG) | s; return d ? r : box(r);
    }
    case MINMAX: {
      bool lt, na, nb; uint64_t x = d ? a : un(a), y = d ? b : un(b);
      if (d) { na = f64_isSignalingNaN(f64(a)) || (a & ~SG) > 0x7ff0000000000000ull; nb = (b & ~SG) > 0x7ff0000000000000ull;
               lt = f64_lt_quiet(f64(a), f64(b)) || (f64_eq(f64(a), f64(b)) && (a & SG)); }
      else   { na = (x & ~SG) > 0x7f800000; nb = (y & ~SG) > 0x7f800000;
               lt = f32_lt_quiet(f32(a), f32(b)) || (f32_eq(f32(a), f32(b)) && (x & SG)); }
      if (rm == 1 && !na && !nb)
        lt = d ? f64_lt_quiet(f64(b), f64(a)) || (f64_eq(f64(a), f64(b)) && (b & SG)) : f32_lt_quiet(f32(b), f32(a)) || (f32_eq(f32(a), f32(b)) && (y & SG));
      uint64_t r = na && nb ? (d ? 0x7ff8000000000000ull : 0x7fc00000) : na ? y : nb ? x : lt ? x : y;
      return d ? r : box(r);
    }
    case CMP:
      if (rm == 2) return d ? f64_eq(f64(a), f64(b)) : f32_eq(f32(a), f32(b));
      if (rm == 1) return d ? f64_lt(f64(a), f64(b)) : f32_lt(f32(a), f32(b));
      return d ? f64_le(f64(a), f64(b)) : f32_le(f32(a), f32(b));
    case CLASS: {
      uint64_t x = d ? a : un(a); int fb = d ? 52 : 23; uint64_t em = d ? 0x7ff : 0xff;
      bool s = x & SG; uint64_t e = (x >> fb) & em, f = x & ((1ull << fb) - 1);
      if (e == em && f) return (f >> (fb - 1)) ? 1 << 9 : 1 << 8;
      if (e == em) return s ? 1 : 1 << 7;
      if (e == 0) return f ? (s ? 1 << 2 : 1 << 5) : (s ? 1 << 3 : 1 << 4);
      return s ? 1 << 1 : 1 << 6;
    }
    case MVXF: return d ? a : (uint64_t)(int64_t)(int32_t)a;
    case MVFX: return d ? a : box(a);
    case I2F:
      if (d) return ity == 0 ? i32_to_f64(a).v : ity == 1 ? ui32_to_f64(a).v : ity == 2 ? i64_to_f64(a).v : ui64_to_f64(a).v;
      return box(ity == 0 ? i32_to_f32(a).v : ity == 1 ? ui32_to_f32(a).v : ity == 2 ? i64_to_f32(a).v : ui64_to_f32(a).v);
    case F2I:
      if (d) return ity == 0 ? (int64_t)(int32_t)f64_to_i32(f64(a), rm, true) : ity == 1 ? (int64_t)(int32_t)f64_to_ui32(f64(a), rm, true)
                  : ity == 2 ? (uint64_t)f64_to_i64(f64(a), rm, true) : f64_to_ui64(f64(a), rm, true);
      return ity == 0 ? (int64_t)(int32_t)f32_to_i32(f32(a), rm, true) : ity == 1 ? (int64_t)(int32_t)f32_to_ui32(f32(a), rm, true)
           : ity == 2 ? (uint64_t)f32_to_i64(f32(a), rm, true) : f32_to_ui64(f32(a), rm, true);
    case F2F: return d ? f32_to_f64(f32(a)).v : box(f64_to_f32(f64(a)).v);
  }
  abort();
}
static int o_, d_, rm_, ity_; static FILE *tf; static int nin;
extern "C" void ref_open(int op, int d, int rm, int ity, int seed, const char *gen) {   // gen = "" for random operands
  o_ = op; d_ = d; rm_ = rm; ity_ = ity; S[0] ^= seed * 0x2545F4914F6CDD1Dull; for (int i = 0; i < 9; i++) rnd();
  softfloat_detectTininess = softfloat_tininess_afterRounding;
  if (tf) { pclose(tf); tf = nullptr; }
  if (!*gen) return;
  static const char *R[] = {"-rnear_even", "-rminMag", "-rmin", "-rmax", "-rnear_maxMag"};
  std::string p = d ? "f64" : "f32", q = d ? "f32" : "f64", f;
  static const char *I[] = {"i32", "ui32", "i64", "ui64"};
  nin = 2;
  switch (op) {
    case MADD: f = p + "_mulAdd"; nin = 3; break;
    case ADD: f = p + "_add"; break;  case SUB: f = p + "_sub"; break;  case MUL: f = p + "_mul"; break;
    case DIV: f = p + "_div"; break;  case SQRT: f = p + "_sqrt"; nin = 1; break;
    case CMP: f = p + (rm == 2 ? "_eq" : rm == 1 ? "_lt" : "_le"); break;
    case I2F: f = std::string(I[ity]) + "_to_" + p; nin = 1; break;
    case F2I: f = p + "_to_" + I[ity]; nin = 1; break;
    case F2F: f = q + "_to_" + p; nin = 1; break;
    default: abort();
  }
  std::string cmd = std::string(gen) + " -tininessafter -exact -level 1 " + R[op == CMP ? 0 : rm] + " " + f + " 2>/dev/null";
  tf = popen(cmd.c_str(), "r");
}
static uint64_t bx(const char *t, bool src_d) { uint64_t v = strtoull(t, nullptr, 16); return src_d ? v : box(v); }
extern "C" int ref_next(unsigned long long *a, unsigned long long *b, unsigned long long *c, unsigned long long *y, int *fl) {
  if (tf) {
    char l[256], *t[6]; int n = 0;
    if (!fgets(l, sizeof l, tf)) return 0;
    for (char *p = strtok(l, " \n"); p && n < 6; p = strtok(nullptr, " \n")) t[n++] = p;
    bool sd = o_ == F2F ? !d_ : d_;
    uint64_t v[3] = {0, 0, 0};
    for (int i = 0; i < nin; i++) v[i] = o_ == I2F ? strtoull(t[i], nullptr, 16) : bx(t[i], sd);
    *a = v[0]; *b = v[1]; *c = v[2];
    if (o_ == CMP) *y = t[nin][0] == '1';
    else if (o_ == F2I) *y = ity_ < 2 ? (uint64_t)(int64_t)(int32_t)strtoull(t[nin], nullptr, 16) : strtoull(t[nin], nullptr, 16);
    else *y = bx(t[nin], d_);
    *fl = strtol(t[nin + 1], nullptr, 16);
    return 1;
  }
  int sd = o_ == F2F ? !d_ : d_;
  uint64_t r = rnd();
  *a = operand(sd, r); *b = operand(sd, *a); *c = operand(sd, r & 1 ? *a : *b);
  if (o_ == MADD || o_ == MSUB || o_ == NMSUB || o_ == NMADD) if ((r >> 8) % 4 == 0) {     // c near -(a*b): cancellation
    softfloat_roundingMode = r >> 12 & 1; uint64_t p = model(MUL, d_, 0, 0, *a, *b, 0);
    *c = p ^ (d_ ? (r >> 20 & 3) : (r >> 20 & 3));
  }
  if (o_ == I2F || o_ == MVFX) { *a = rnd() >> (r % 64); if (r & 64) *a = -*a; }
  if (o_ == F2I && (r & 3)) {                                                             // exponents where the answer is in range
    int e = (int)(r >> 8 & 127) % 70 - 3; uint64_t x = rnd();
    *a = d_ ? (x & ~(0x7ffull << 52)) | (uint64_t)(1023 + e) << 52 : box((uint32_t)((x & 0x807fffff) | (uint32_t)(127 + e) << 23));
  }
  softfloat_roundingMode = rm_; softfloat_exceptionFlags = 0;
  *y = model(o_, d_, rm_, ity_, *a, *b, *c); *fl = softfloat_exceptionFlags;
  if (o_ == SGNJ || o_ == CLASS || o_ == MVXF || o_ == MVFX) *fl = 0;
  if (o_ == MINMAX) {
    softfloat_exceptionFlags = 0;
    if (d_ ? (f64_isSignalingNaN(f64(*a)) || f64_isSignalingNaN(f64(*b))) : (f32_isSignalingNaN(f32(*a)) || f32_isSignalingNaN(f32(*b)))) *fl = 16; else *fl = 0;
  }
  return 1;
}
