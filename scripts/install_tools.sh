#!/usr/bin/env bash
# Installs the RISC-V tools in your home directory. No root needed.
#   bash scripts/install_tools.sh gcc      riscv64-unknown-elf-gcc and friends, about 600 MB (Lab 3.2)
#   bash scripts/install_tools.sh spike    dtc and Spike, built from source (Lab 3.7)
#   bash scripts/install_tools.sh          both
# Finished tools go into ~/riscv. For another place:  env RV=/some/dir bash scripts/install_tools.sh
# Downloads and builds happen in a temporary folder next to this script, which is deleted at the end, also after
# an error. It needs about 3 GB for a few minutes. For another place:  env BUILD=/some/dir bash ...
# Safe to run again: finished parts are skipped.
set -eo pipefail
RV=${RV:-$HOME/riscv}
J=${J:-4}
WHAT=${1:-all}
BUILD=${BUILD:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}
die() { echo "STOP: $*" >&2; exit 1; }
mkdir -p "$RV/bin"
B=$(mktemp -d "$BUILD/.tools_build.XXXXXX") || die "cannot write to $BUILD"
trap 'rm -rf "$B"' EXIT
cd "$RV"

gcc_part() {
  local v=15.2.0-1
  local d="$RV/xpack-riscv-none-elf-gcc-$v" t="xpack-riscv-none-elf-gcc-$v-linux-x64.tar.gz"
  if [ ! -e "$d/.done" ]; then
    echo "downloading $t"
    curl -fL -o "$B/$t" "https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack/releases/download/v$v/$t" || die "download failed"
    tar xf "$B/$t" -C "$RV" || die "could not unpack (disk quota?)"
    rm -f "$B/$t"
    # Keep what Kea needs: 64-bit C libraries, no C++, no debugger, no manuals. This saves most of the space.
    rm -rf "$d"/lib/gcc/riscv-none-elf/*/rv32* "$d"/riscv-none-elf/lib/rv32* "$d"/share/{doc,info,man,gdb} "$d"/distro-info "$d"/bin/*{gdb,g++,c++}* "$d"/lib/python* "$d"/riscv-none-elf/include/c++ "$d"/libexec/gcc/riscv-none-elf/*/cc1plus
    find "$d" -name "lib*c++*.a" -delete
    touch "$d/.done"
  fi
  # The course calls the tools riscv64-unknown-elf-*. This build calls them riscv-none-elf-*.
  local f n
  for f in "$d"/bin/riscv-none-elf-*; do
    n=riscv64-unknown-elf-${f##*/riscv-none-elf-}
    ln -sf "$f" "bin/$n"
  done
  # Its linker defaults to 32 bit, so ld gets a small wrapper that selects 64 bit.
  rm -f bin/riscv64-unknown-elf-ld
  printf '#!/bin/sh\nexec "%s/bin/riscv-none-elf-ld" -m elf64lriscv "$@"\n' "$d" > bin/riscv64-unknown-elf-ld
  chmod +x bin/riscv64-unknown-elf-ld
  # Try it: compile, assemble and link 64-bit code.
  local w; w=$(mktemp -d)
  echo 'int main(void){return 0;}' > "$w/a.c"
  echo '_start: ld a0, 0(sp)' > "$w/b.s"
  bin/riscv64-unknown-elf-gcc -march=rv64ima_zicsr_zifencei -mabi=lp64 -nostdlib -nostartfiles -Wl,-e,main "$w/a.c" -o "$w/a.elf"
  bin/riscv64-unknown-elf-as -march=rv64ima_zicsr_zifencei -o "$w/b.o" "$w/b.s"
  bin/riscv64-unknown-elf-ld -Ttext=0x80200000 -e 0 -o "$w/b.elf" "$w/b.o"
  rm -rf "$w"
  echo "ok       riscv64-unknown-elf-gcc"
}

spike_part() {
  if [ ! -x bin/dtc ]; then
    local x; for x in git make gcc flex bison; do command -v $x > /dev/null || die "$x is missing, ask the server admin for it"; done
    git clone -q -c advice.detachedHead=false --depth 1 -b v1.8.1 https://github.com/dgibson/dtc "$B/dtc"
    make -C "$B/dtc" NO_PYTHON=1 NO_YAML=1 PREFIX="$RV" install > dtc.log 2>&1 || die "dtc did not build, see $RV/dtc.log"
    rm -f dtc.log
  fi
  echo "ok       dtc"
  export PATH="$RV/bin:$PATH"
  if [ ! -x bin/spike ]; then
    # Spike is C++20 and needs g++ 10 or newer. Red Hat keeps newer ones in /opt/rh.
    local e
    if [ "$(g++ -dumpversion | cut -d. -f1)" -lt 10 ]; then
      for e in $(ls -d /opt/rh/gcc-toolset-*/enable 2> /dev/null | sort -V); do source "$e"; done
    fi
    [ "$(g++ -dumpversion | cut -d. -f1)" -ge 10 ] || die "g++ is $(g++ -dumpversion), Spike needs 10 or newer. Try 'module avail gcc', load a newer one and run this again"
    git clone -q https://github.com/riscv-software-src/riscv-isa-sim "$B/spike"
    git -C "$B/spike" -c advice.detachedHead=false checkout -q 7d673bdd2582a39e39d128167c80d0e068124f5d
    git -C "$B/spike" submodule update -q --init --recursive
    mkdir -p "$B/spike/build"
    echo "building Spike, this takes a while"
    (cd "$B/spike/build" && ../configure --prefix="$RV" CFLAGS=-O2 CXXFLAGS=-O2 && make -j"$J" spike && strip spike) > spike.log 2>&1 || die "Spike did not build, see $RV/spike.log"
    cp "$B/spike/build/spike" bin/spike
    rm -f spike.log
  fi
  bin/spike --help 2>&1 | grep -q -- --log-commits || die "Spike does not start"
  echo "ok       spike"
}

case $WHAT in
  gcc) gcc_part ;;
  spike) spike_part ;;
  all) gcc_part; spike_part ;;
  *) die "say gcc, spike or nothing" ;;
esac
echo "Put $RV/bin on your PATH:"
echo "  tcsh:  set path = ($RV/bin \$path)      and the same line in ~/.cshrc"
echo "  bash:  export PATH=$RV/bin:\$PATH       and the same line in ~/.bashrc"
