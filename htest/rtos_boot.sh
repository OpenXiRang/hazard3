#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-/tmp/hazard3_rtos}"
rm -rf "$OUT" && mkdir -p "$OUT"

FK="${FREERTOS_KERNEL:-/tmp/os-cache/FreeRTOS-Kernel}"
if [ ! -d "$FK/portable/GCC/RISC-V" ]; then
  mkdir -p "$(dirname "$FK")"
  git clone --depth=1 https://github.com/FreeRTOS/FreeRTOS-Kernel.git "$FK"
fi

riscv64-unknown-elf-gcc -march=rv32imac_zicsr -mabi=ilp32 -Os -ffreestanding -nostdlib \
  -DportasmHANDLE_INTERRUPT=0 -I"$ROOT/htest" -I"$FK/include" \
  -I"$FK/portable/GCC/RISC-V" \
  -I"$ROOT/htest/include" \
  -I"$FK/portable/GCC/RISC-V/chip_specific_extensions/RV32I_CLINT_no_extensions" \
  -T "$ROOT/htest/rtos.ld" \
  "$ROOT/htest/rtos_start.S" "$ROOT/htest/rtos_app.c" \
  "$FK/tasks.c" "$FK/queue.c" "$FK/list.c" \
  "$FK/portable/MemMang/heap_4.c" \
  "$FK/portable/GCC/RISC-V/port.c" \
  "$FK/portable/GCC/RISC-V/portASM.S" \
  -lgcc -o "$OUT/rtos.elf"

riscv64-unknown-elf-objcopy -O binary "$OUT/rtos.elf" "$OUT/rtos.bin"
python3 - "$OUT/rtos.bin" "$OUT/rtos.hex" <<'PY'
import sys
b = open(sys.argv[1], "rb").read()
b += b"\x00" * ((-len(b)) % 4)
with open(sys.argv[2], "w") as out:
    for i in range(0, len(b), 4):
        out.write(f"{int.from_bytes(b[i:i+4], 'little'):08x}\n")
PY

HDL="$ROOT/third_party/hazard3/hdl"
verilator --binary -Wno-fatal -I"$HDL" -Mdir "$OUT/obj" --top-module tb_rtos \
  "$HDL"/hazard3_*.v "$HDL"/arith/hazard3_*.v "$ROOT/htest/tb_rtos.sv" -o sim >/dev/null

"$OUT/obj/sim" +hex="$OUT/rtos.hex" | tee "$OUT/rtos.log"
grep -q "FREERTOS_HAZARD3_RTL_PASS sum=10" "$OUT/rtos.log"
