#!/usr/bin/env bash
# Phase 5: build the software that boots on the Kea SoC, into $O (default build/linux).
#   ISA=imac bash scripts/build_linux.sh     compressed kernel, for CFG_RVC (Lab 7.5), into build/linux_imac
#   ISA=imafdc bash scripts/build_linux.sh   plus CONFIG_FPU and a hard-float /init (Lab 6), into build/linux_imafdc
#   /init (sw/linux/init.S) -> initramfs, Linux 6.6 (sw/linux/kea_defconfig),
#   OpenSBI 1.5.1 generic fw_payload with Linux as payload, boot ROM with the device tree.
# Needs: riscv64-linux-gnu-gcc (apt gcc-riscv64-linux-gnu; the bare-metal toolchain cannot
# link the vDSO), dtc, and sources: git clone --depth 1 -b v6.6 https://github.com/torvalds/linux
#   git clone --depth 1 -b v1.5.1 https://github.com/riscv-software-src/opensbi
set -e
K=$(cd "$(dirname "$0")/.." && pwd); ISA=${ISA:-ima}
if [ $ISA = ima ]; then O=${O:-$K/build/linux}; else O=${O:-$K/build/linux_$ISA}; fi
ABI=lp64; INIT=init.S
if [[ $ISA = *fd* ]]; then ABI=lp64d; INIT=init_fp.c; fi
LINUX=${LINUX:-$K/../linux}; SBI=${SBI:-$K/../opensbi}
mkdir -p $O/linux
riscv64-unknown-elf-gcc -march=rv64${ISA}_zicsr -mabi=$ABI -O2 -ffreestanding -fno-builtin -mcmodel=medany -nostdlib -static -Wl,--no-relax-gp -Wl,-Ttext=0x10000 -o $O/init $K/sw/linux/$INIT
sed "s#@INIT@#$O/init#" $K/sw/linux/initramfs.list > $O/initramfs.list
sed "s#^CONFIG_INITRAMFS_SOURCE=.*#CONFIG_INITRAMFS_SOURCE=\"$O/initramfs.list\"#" $K/sw/linux/kea_defconfig > $O/linux/.config
case $ISA in *c*) sed -i 's/^# CONFIG_RISCV_ISA_C is not set/CONFIG_RISCV_ISA_C=y/' $O/linux/.config;; esac
case $ISA in *fd*) sed -i 's/^# CONFIG_FPU is not set/CONFIG_FPU=y/' $O/linux/.config;; esac
make -C $LINUX ARCH=riscv CROSS_COMPILE=riscv64-linux-gnu- O=$O/linux olddefconfig >/dev/null
make -C $LINUX ARCH=riscv CROSS_COMPILE=riscv64-linux-gnu- O=$O/linux -j${J:-$(nproc)} Image >$O/linux.build.log 2>&1
make -C $SBI CROSS_COMPILE=riscv64-linux-gnu- PLATFORM=generic PLATFORM_RISCV_XLEN=64 \
  PLATFORM_RISCV_ISA=rv64${ISA}_zicsr_zifencei PLATFORM_RISCV_ABI=$ABI \
  FW_PAYLOAD_PATH=$O/linux/arch/riscv/boot/Image O=$O/opensbi -j${J:-$(nproc)} >$O/sbi.log 2>&1
riscv64-unknown-elf-objcopy -I binary -O verilog $O/opensbi/platform/generic/firmware/fw_payload.bin $O/fw_payload.hex
ISA=$ISA bash $K/sw/boot/build_rom.sh $O
echo "built: $O/fw_payload.hex $O/boot_rom.hex"
