#!/usr/bin/env bash
# Build the boot ROM image: device tree + reset code -> boot_rom.hex (512 x 64-bit words).
# Usage: [ISA=ima|imac|imafdc] bash sw/boot/build_rom.sh <out_dir>
set -e
cd "$(dirname "$0")"; O=${1:-../../build/linux}; mkdir -p $O
ISA=${ISA:-ima}
ext=$(echo $ISA | sed 's/./"&", /g')
sed -e "s/rv64ima_zicsr/rv64${ISA}_zicsr/" -e "s/\"i\", \"m\", \"a\", /$ext/" kea.dts > $O/kea.dts
dtc -I dts -O dtb -o $O/kea.dtb $O/kea.dts
riscv64-unknown-elf-gcc -march=rv64ima_zicsr -mabi=lp64 -nostdlib -Wl,-Ttext=0x1000 -I$O -Wa,-I$O \
  -o $O/boot_rom.elf rom.S
riscv64-unknown-elf-objcopy -O binary $O/boot_rom.elf $O/boot_rom.bin
python3 - $O/boot_rom.bin $O/boot_rom.hex <<'PY'
import sys, struct
b = open(sys.argv[1], 'rb').read()
assert len(b) <= 4096, "boot ROM over 4 KB"
b = b.ljust(4096, b'\0')
with open(sys.argv[2], 'w') as f:
    for i in range(0, 4096, 8):
        f.write('%016x\n' % struct.unpack('<Q', b[i:i+8])[0])
PY
echo "boot ROM: $(stat -c %s $O/boot_rom.bin) bytes"
