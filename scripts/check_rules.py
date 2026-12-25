#!/usr/bin/env python3
"""Lab 4.1: run every case of tb_axi_checker. Case 0 is legal traffic and must stay silent; every other case
breaks one rule, and exactly the assertion for that rule must fire.  Started by: make rules"""
import re, subprocess, sys

WANT = ["", "a_aw_stable", "a_w_stable", "a_b_stable", "a_ar_stable", "a_r_stable", "a_aw_size", "a_ar_size", "a_aw_wrap", "a_ar_wrap",
        "a_aw_4k", "a_ar_4k", "a_rlast", "a_wlast", "a_wlast", "a_r_unexp", "a_b_unexp", "a_b_unexp", "a_rout"]
sim, bad = sys.argv[1], 0
for c, want in enumerate(WANT):
    subprocess.run(["make", "--no-print-directory", f"SIM={sim}", "run", "BLOCK=axi_checker", f"SEED={c}", f"PLUS=+case={c}"],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        log = open(f"build/{sim}/axi_checker/run_{c}.log", errors="replace").read()
    except OSError:
        sys.exit("no log: does make build BLOCK=axi_checker work?")
    got = sorted(set(re.findall(r"\ba_(?:(?:aw|w|b|ar|r)_(?:stable|size|wrap|4k|unexp)|rlast|wlast|rout|no_x)\b", log)))
    ok = " ".join(got) == want and f"CASE {c} DONE" in log
    bad += not ok
    note = "" if ok else "   got: " + (", ".join(got) or "nothing") + ("" if f"CASE {c} DONE" in log else ", and the case did not finish")
    print(f"{'pass' if ok else 'FAIL'}  case {c:2}  {want or 'nothing fires'}{note}")
print("ALL PASSED" if not bad else f"{bad} FAILED")
sys.exit(bool(bad))
