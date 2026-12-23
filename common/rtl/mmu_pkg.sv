// Sv39 types (Lab 5.2). The functions are yours: vpn_match, pa_of, canonical, perm_ok.
package mmu_pkg;
  import cpu_pkg::*;
  typedef struct packed {
    logic        v;
    logic        r, w, x, u, g, a, d;
    logic [43:0] ppn;
    logic [1:0]  level;      // 0: 4 KB, 1: 2 MB, 2: 1 GB
    logic [26:0] vpn;
  } tlb_e_t;
  typedef struct packed {
    logic   valid, pf, af;
    tlb_e_t e;               // for a fault only vpn matters
  } ptw_res_t;
  // TODO Lab 5.2: the four functions
endpackage
