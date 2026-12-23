#!/usr/bin/env bash
# What is installed, and when you need it.
t() { if command -v "$1" > /dev/null; then echo "ok       $1"; else echo "missing  $1   ($2)"; fi; }
t xrun "or vcs: from the start"; t vcs "or xrun: from the start"; t make "from the start"; t git "from the start"
t riscv64-unknown-elf-gcc "L1 drills and Lab 1"; t spike "Lab 1"; t sv2v "synthesis checks from L1 on"; t yosys "synthesis checks from L1 on"
t dtc "Lab 5.4"; t riscv64-linux-gnu-gcc "Lab 5.5"; t sta "Phase 8"; t openroad "Phase 8"
