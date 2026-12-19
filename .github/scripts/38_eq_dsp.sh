#!/bin/bash
# [38A 明文载荷版]（2026-12-16）：EqDspProcessor.kt 不再 base64 内嵌，
# 载荷文件入仓 .github/scripts/payloads/38/EqDspProcessor.kt（可读可 diff，v23 终态明文）。
# 改 DSP = 直接改载荷文件 + 同步下方 EXPECT_MD5；脚本只做定位/校验/落位。
# build.yml 调用行不变（仍 bash .github/scripts/38_eq_dsp.sh）；仿真须带 payloads/ 目录，单独拷脚本会大声 exit 1。
set -e
# [debt-guard-38] 工程债批2终态总守卫三态：全命中跳过/零命中首跑/部分命中 exit 1 不落盘
_debt_root="$(cd "$(dirname "$0")/../.." && pwd)"
_debt_hit=0; _debt_total=2
grep -qF -- '38dsp23' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/EqDspProcessor.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
grep -qF -- '[38dsp22]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/EqDspProcessor.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
if [ "$_debt_hit" -eq "$_debt_total" ]; then echo "[debt-guard-38] 终态 token 全命中，已应用，跳过整脚本"; exit 0; fi
if [ "$_debt_hit" -ne 0 ]; then echo "[debt-guard-38] ERROR 部分命中 $_debt_hit/$_debt_total，部分应用态，exit 1 不落盘" >&2; exit 1; fi
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PAYLOAD="$SCRIPT_DIR/payloads/38/EqDspProcessor.kt"
EXPECT_MD5="1823371b333d1bf1ea902641906fec80"
[ -f "$PAYLOAD" ] || { echo "X 38 载荷缺失: $PAYLOAD"; exit 1; }
ACTUAL_MD5="$(md5sum "$PAYLOAD" | cut -d' ' -f1)"
[ "$ACTUAL_MD5" = "$EXPECT_MD5" ] || { echo "X 38 载荷 md5 不符: $ACTUAL_MD5 != $EXPECT_MD5（改载荷须同步 EXPECT_MD5）"; exit 1; }
cd "$(dirname "$0")/../.."
echo "=== 38 DSP 处理器（明文载荷版）==="
mkdir -p avbox/app/src/main/java/com/github/avbox/osc/ui
cp "$PAYLOAD" avbox/app/src/main/java/com/github/avbox/osc/ui/EqDspProcessor.kt
grep -q '38dsp23' avbox/app/src/main/java/com/github/avbox/osc/ui/EqDspProcessor.kt || { echo "X 38 v23 写入失败"; exit 1; }
echo "OK 38 v23 闩锁容错已写入"
echo "=== 38 v23 完成 ==="
