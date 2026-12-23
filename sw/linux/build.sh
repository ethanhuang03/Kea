#!/usr/bin/env bash
# Lab 5.5: /init, Linux 6.6 and OpenSBI 1.5.1 into build/linux. The device tree and the boot ROM are yours (Lab 5.4).
# Sources: bash scripts/get_sources.sh linux    Compiler: gcc-riscv64-linux-gnu (the bare-metal one cannot link the vDSO)
set -e
cd "$(dirname "$0")/../.."; K=$PWD; O=$K/build/linux; J=${J:-$(nproc)}
LINUX=${LINUX:-$K/../linux}; SBI=${SBI:-$K/../opensbi}; X=riscv64-linux-gnu-
mkdir -p "$O/kernel"
${X}gcc -march=rv64ima_zicsr -mabi=lp64 -static -nostdlib -Wl,-Ttext=0x10000 -o "$O/init" sw/linux/init.S
sed "s#@INIT@#$O/init#" sw/linux/initramfs.list > "$O/initramfs.list"
km() { make -C "$LINUX" ARCH=riscv CROSS_COMPILE=$X O="$O/kernel" "$@"; }
km tinyconfig > /dev/null
{ grep -v '^#' sw/linux/kernel.config; echo "CONFIG_INITRAMFS_SOURCE=\"$O/initramfs.list\""; } >> "$O/kernel/.config"
km olddefconfig 2> /dev/null > /dev/null
# did every option survive olddefconfig?
grep -v '^#' sw/linux/kernel.config | while IFS= read -r l; do
  o=${l%%=*}; v=${l#*=}
  if [ "$v" = n ]; then ! grep -q "^$o=" "$O/kernel/.config" || echo "WARNING: $o came back"
  else grep -qF "$l" "$O/kernel/.config" || echo "WARNING: $o was dropped"; fi
done
[ "$1" = config ] && exit
km -j"$J" Image > "$O/kernel.log" 2>&1
make -C "$SBI" CROSS_COMPILE=$X PLATFORM=generic PLATFORM_RISCV_XLEN=64 PLATFORM_RISCV_ISA=rv64ima_zicsr_zifencei \
  PLATFORM_RISCV_ABI=lp64 FW_PAYLOAD_PATH="$O/kernel/arch/riscv/boot/Image" O="$O/opensbi" -j"$J" > "$O/opensbi.log" 2>&1
P=$O/opensbi/platform/generic/firmware/fw_payload
${X}objcopy -I binary -O verilog $P.bin "$O/fw_payload.hex"
echo "built $P.elf (for Spike) and $O/fw_payload.hex (for tb_soc, address 0 = 0x8000_0000)"
