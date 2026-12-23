#!/usr/bin/env bash
# Build one program and its Spike reference.  bash scripts/build_prog.sh <file.c|file.S> [isa] [out_name]
#   a riscv-tests source (under $RISCV_TESTS/isa) uses sw/env/kea; anything else uses sw/bare/crt0.S and link.ld
# Results in build/sw: <name>.elf  <name>.hex (for $readmemh, address 0 = 0x8000_0000)  <name>.dis  <name>.spike.log
#   and <name>.tohost, the address to pass as +tohost=
set -e
src=$1; isa=${2:-rv64im}; cd "$(dirname "$0")/.."
RT=${RISCV_TESTS:-$HOME/riscv-tests}; CC=${CROSS:-riscv64-unknown-elf-}; W=build/sw; mkdir -p $W
case $src in
  */isa/*) name=${3:-$(basename "$(dirname "$src")")-$(basename "$src" .S)}
     in="-I sw/env/kea -I $RT/isa/macros/scalar -T sw/env/kea/link.ld $src" ;;
  *) name=${3:-$(basename "${src%.*}")}
     in="-O2 -mcmodel=medany -ffreestanding -fno-builtin -T sw/bare/link.ld sw/bare/crt0.S $src" ;;
esac
${CC}gcc -march=$isa -mabi=lp64 -static -nostdlib -nostartfiles $in -o $W/$name.elf
${CC}objcopy -O verilog --change-addresses -0x80000000 $W/$name.elf $W/$name.hex
${CC}objdump -d -M no-aliases $W/$name.elf > $W/$name.dis
${CC}nm $W/$name.elf | awk '$3 == "tohost" {print $1}' > $W/$name.tohost
if command -v ${SPIKE:-spike} > /dev/null; then
  timeout 60 ${SPIKE:-spike} --isa=$isa -l --log-commits $W/$name.elf 2> $W/$name.spike.log > /dev/null || echo "spike: $name did not end with a pass"
else echo "spike not found: no reference log"; fi
echo "built $W/$name.hex   +hex=$W/$name.hex +tohost=$(cat $W/$name.tohost)"
