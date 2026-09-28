#!/usr/bin/env bash
# 照上游 test/sim/riscv-tests/run-isa-tests.sh：出测试台，编 riscv-tests，逐个跑。
# 与上游的差别只在配置：参数取这一点解出的值，套件按开着的扩展挑。
# 用法：isa.sh <解出的取值 JSON> [输出目录]
set -euo pipefail
cd "$(dirname "$0")/.."
K=$(realpath "$1")
O=$(realpath -m "${2:-build/isa}")
U=$PWD/third_party/hazard3
T=$U/test/sim
X=${CROSS:-riscv64-unknown-elf-}
mkdir -p "$O"

python3 - "$K" ip.yaml "$U/hdl/hazard3_config.vh" > "$O/config_xirang.vh" <<'P'
import json, re, sys, yaml
knobs = json.load(open(sys.argv[1]))
proj = yaml.safe_load(open(sys.argv[2]))["emit"][0]["params"]
val = {p: int(knobs[k]) for p, k in proj.items()}
# 测试布局要的两个向量，照上游 config_default.vh
val |= {"RESET_VECTOR": "32'h80000040", "MTVEC_INIT": "32'h80000000"}
for line in open(sys.argv[3]):
    # W_ADDR 与 W_DATA 是 tb.v 自己的模块参数
    if (m := re.match(r"\s*parameter\s+(\w+)\s*=\s*(.*?),?\s*(//.*)?$", line)) and m[1] not in ("W_ADDR", "W_DATA"):
        print(f"localparam {m[1]} = {val.get(m[1], m[2])};")
P

python3 - "$T/tb_common/hdl/tb.f" "$U/hdl" > "$O/files" <<'P'
import os, pathlib, sys
hdl = sys.argv[2]
seen = set()
# 同一个文件会经两条相对路径各列一次（dtm 与 dm 都带 reset_sync），上游的 listfiles 去重
def walk(f):
    f = pathlib.Path(f)
    for line in f.read_text().splitlines():
        w = line.split()
        if len(w) != 2:
            continue
        p = os.path.normpath(os.path.join(f.parent, w[1].replace("$HDL", hdl)))
        if w[0] == "list":
            walk(p)
        elif w[0] in ("file", "include") and (w[0], p) not in seen:
            seen.add((w[0], p))
            print("F" if w[0] == "file" else "I", p)
walk(sys.argv[1])
P

# 上游的 run-isa-tests.sh 用 CXXRTL 测试台，g++ 编它一个点就要十几分钟；Verilator 那份是同一套命令行
inc=$(awk '$1=="I"{printf " -I%s", $2}' "$O/files")
src=$(awk '$1=="F"{printf " %s", $2}' "$O/files")
V=$O/obj
rm -rf "$V"
verilator --Mdir "$V" --cc --top-module tb -Wno-fatal -I"$O"$inc -DCONFIG_HEADER='"config_xirang.vh"' $src > "$O/verilator.log" 2>&1
# 测试都只有几千拍，编译时间比仿真速度要紧
make -s -C "$V" -f Vtb.mk VERILATOR_ROOT="$(verilator --getenv VERILATOR_ROOT)" OPT_FAST=-O1 OPT_SLOW=-O0 -j"$(nproc)" >> "$O/verilator.log" 2>&1
g++ -O2 -std=c++14 -I "$V" -I "$(verilator --getenv VERILATOR_ROOT)/include" -I "$T/tb_common/include" \
    "$V"/*.o "$T/tb_verilator/tb.cpp" "$T"/tb_common/*.cpp -o "$O/tb"

on() { python3 -c "import json,sys; sys.exit(0 if json.load(open('$K'))['$1'] else 1)"; }
suites=rv32ui
on extensionC && suites="$suites rv32uc"
on extensionM && suites="$suites rv32um"
on extensionA && suites="$suites rv32ua"
on csrMTrap && suites="$suites rv32mi"

rm -rf "$O/riscv-tests"
cp -r "$T/riscv-tests/riscv-tests" "$O/riscv-tests"
# -fno-pic：Linux 工具链默认位置无关，env 里的 la 会出 GOT 重定位，链接不过
make -s -C "$O/riscv-tests/isa" XLEN=32 SKIP_V=1 RISCV_PREFIX="$X" -j"$(nproc)" \
     RISCV_GCC_OPTS="-static -mcmodel=medany -fvisibility=hidden -nostdlib -nostartfiles -fno-pic -no-pie" \
     $suites > "$O/make.log" 2>&1

# 不适用的不跑；上游的已知缺陷必须恰好失败，哪天过了也算红，好知道该改这里
python3 - "$K" > "$O/expect" <<'P'
import json, sys
k = json.load(open(sys.argv[1]))
skip = []
if not k["csrCounter"]:
    skip += ["rv32mi-p-zicntr", "rv32mi-p-instret_overflow"]
if not k["pmpRegions"]:
    skip += ["rv32mi-p-pmpaddr"]
if not k["extensionZifencei"]:
    skip += ["rv32ui-p-fence_i"]
known = []
# hazard3_alu.v:43-46 只在 Zbb 开时把 MAXU/MINU 当无符号比较，AMO 的无符号最值于是按有符号算
if k["extensionA"] and not k["extensionZbb"]:
    known += ["rv32ua-p-amomaxu_w", "rv32ua-p-amominu_w"]
# hazard3_csr.v:991 只在 CSR_COUNTER 与 U_MODE 都开时才有 mcounteren，而特权规范要求有 U 态就得有它
# （machine.adoc 的 norm:mcounteren_flds_mandatory_warl）；csr 测试见到 U 态就去写它
if k["uMode"] and not k["csrCounter"]:
    known += ["rv32mi-p-csr"]
for t in skip:
    print("skip", t)
for t in known:
    print("known", t)
P

n=0; bad=0; kept=0; fixed=0
for b in $(find "$O/riscv-tests/isa" -name "*-p-*.bin" | sort); do
  t=$(basename "$b" .bin)
  grep -qx "skip $t" "$O/expect" && continue
  n=$((n + 1))
  if "$O/tb" --bin "$b" --cycles 100000 --cpuret > "$O/$t.log" 2>&1; then
    grep -qx "known $t" "$O/expect" && { echo "FAIL $t 是已知缺陷却过了"; fixed=$((fixed + 1)); }
  elif grep -qx "known $t" "$O/expect"; then
    kept=$((kept + 1))
  else
    echo "FAIL $t"; bad=$((bad + 1))
  fi
done
echo "$suites：跑 $n 个，$bad 个不过，已知缺陷 $kept 个，不适用 $(grep -c '^skip' "$O/expect") 个"
# 一点要几百兆（测试副本与预编译头），矩阵三十几点能把内存盘上的 /tmp 撑满；只留日志
rm -rf "$O/riscv-tests" "$V" "$O/tb"
[ "$n" -gt 0 ] && [ "$bad" = 0 ] && [ "$fixed" = 0 ]
