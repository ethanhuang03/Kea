#!/usr/bin/env bash
# Outside sources used by the labs, next to this repository. Clones only what is missing.
#   bash scripts/get_sources.sh          riscv-tests (Lab 3.7)
#   bash scripts/get_sources.sh linux    Linux 6.6 and OpenSBI 1.5.1, about 1.5 GB (Lab 5.5)
#   bash scripts/get_sources.sh fpu      Berkeley SoftFloat, built for RISC-V (Phase 6)
#   bash scripts/get_sources.sh bench    CoreMark (Lab 7.1)
set -e
cd "$(dirname "$0")/../.."
case "$1" in
  linux)
    [ -d linux ]   || git clone --depth 1 -b v6.6 https://github.com/torvalds/linux
    [ -d opensbi ] || git clone --depth 1 -b v1.5.1 https://github.com/riscv-software-src/opensbi ;;
  fpu)
    [ -d berkeley-softfloat-3 ] || git clone --depth 1 https://github.com/ucb-bar/berkeley-softfloat-3
    make -C berkeley-softfloat-3/build/Linux-x86_64-GCC SPECIALIZE_TYPE=RISCV > /dev/null
    echo "built $PWD/berkeley-softfloat-3/build/Linux-x86_64-GCC/softfloat.a" ;;
  bench) [ -d coremark ] || git clone --depth 1 https://github.com/eembc/coremark ;;
  *) [ -d riscv-tests ] || git clone --recursive https://github.com/riscv-software-src/riscv-tests
    echo "riscv-tests: $PWD/riscv-tests" ;;
esac
