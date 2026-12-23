#!/usr/bin/env bash
# Outside sources used by the labs, next to this repository. Clones only what is missing.
#   bash scripts/get_sources.sh            riscv-tests (Lab 1)
#   bash scripts/get_sources.sh linux      also Linux 6.6 and OpenSBI 1.5.1 (Lab 5.5, about 1.5 GB)
set -e
cd "$(dirname "$0")/../.."
[ -d riscv-tests ] || git clone --recursive https://github.com/riscv-software-src/riscv-tests
if [ "$1" = linux ]; then
  [ -d linux ]   || git clone --depth 1 -b v6.6 https://github.com/torvalds/linux
  [ -d opensbi ] || git clone --depth 1 -b v1.5.1 https://github.com/riscv-software-src/opensbi
fi
echo "export RISCV_TESTS=$PWD/riscv-tests"
