#!/usr/bin/env bash
# What is installed, and when you need it.
t() { if command -v "$1" > /dev/null; then echo "ok       $1"; else echo "missing  $1   ($2)"; fi; }
t xrun "or vcs: from the start"; t vcs "or xrun: from the start"; t make "from the start"; t git "from the start"
t python3 "from the start"; t sv2v "make syn, optional"; t yosys "make syn, optional"
t riscv64-unknown-elf-gcc "decoder vectors in Lab 3.2, programs from Lab 3.7"; t spike "Lab 3.7"
t dtc "Lab 5.4"; t riscv64-linux-gnu-gcc "Lab 5.5"; t openroad "Phase 8, optional"
