// Sv39 types and helper functions for the TLBs and the page table walker (Lab 5.2). Given.
package mmu_pkg;
  import cpu_pkg::*;

  typedef struct packed {
    logic        v;
    logic        r, w, x, u, g, a, d;
    logic [43:0] ppn;
    logic [1:0]  level;        // 0: 4 KB, 1: 2 MB, 2: 1 GB
    logic [26:0] vpn;
  } tlb_e_t;

  typedef enum logic [1:0] {ACC_FETCH, ACC_LOAD, ACC_STORE} acc_e;

  // walk result
  typedef struct packed {
    logic        valid;
    logic        pf;           // page fault
    logic        af;           // access fault (PTE outside memory)
    tlb_e_t      e;
  } ptw_res_t;

  function automatic logic vpn_match(tlb_e_t e, logic [26:0] vpn);
    unique case (e.level)
      2'd2:    return e.vpn[26:18] == vpn[26:18];
      2'd1:    return e.vpn[26:9]  == vpn[26:9];
      default: return e.vpn        == vpn;
    endcase
  endfunction

  function automatic xlen_t pa_of(tlb_e_t e, xlen_t va);
    unique case (e.level)
      2'd2:    return {8'b0, e.ppn[43:18], va[29:0]};
      2'd1:    return {8'b0, e.ppn[43:9],  va[20:0]};
      default: return {8'b0, e.ppn,        va[11:0]};
    endcase
  endfunction

  // Sv39 addresses must be sign-extended from bit 38
  function automatic logic canonical(xlen_t va);
    return va[63:39] == {25{va[38]}};
  endfunction

  // permission check for a leaf (Svade: a clear A, or a clear D on a store, is a page fault)
  function automatic logic perm_ok(tlb_e_t e, acc_e t, logic [1:0] prv, logic sum, logic mxr);
    logic ok;
    unique case (t)
      ACC_FETCH: ok = e.x && (prv == 2'd0 ? e.u : !e.u);
      ACC_LOAD:  ok = (e.r || (mxr && e.x)) && (prv == 2'd0 ? e.u : (!e.u || sum));
      default:   ok = e.w && (prv == 2'd0 ? e.u : (!e.u || sum));
    endcase
    return ok && e.a && (t != ACC_STORE || e.d);
  endfunction
endpackage
