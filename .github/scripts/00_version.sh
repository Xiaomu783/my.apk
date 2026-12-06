#!/bin/bash
# [base-a6da734e] round1 tvbox->avbox
# [rename-harbox 2026-12-01] versionCode 改取 GitHub run 号，保证每次构建递增、覆盖安装永不降级
# [00v2 2026-12-05] 新仓库 run 号从 1 起，小于主体基线 34：versionCode 取 run 号 + 1000（>757 旧包，可覆盖安装且单调递增）
# [00v5 2026-12-06] 已装诊断包 versionCode 高于 run 号+1000，新包被判降级：偏移改 +100000，确保高于已装包且随 run 号单调递增
# [00v6 2026-12-06] run 号不可靠（新构建仍被已装包判降级）：versionCode 取时间戳分钟数与 run 号+100000 的较大者
set -e
# 用法: bash 00_version.sh v1.2.3-alpha02 [run号]
# 将 Release 版本号同步到 App 的 versionName；versionCode 取 run 号（CI 自动取 GITHUB_RUN_NUMBER，本地可传第 2 个参数）

VERSION="$1"
[ -n "$VERSION" ] || { echo "版本号为空"; exit 1; }
cd avbox

# 去掉开头的 v（如果有）
APP_VERSION="${VERSION#v}"

echo "设置应用版本为: $APP_VERSION"

# 更新 versionName
sed -i "s/versionName = \".*\"/versionName = \"$APP_VERSION\"/" app/build.gradle.kts

# versionCode 取 GitHub run 号（单调递增，覆盖安装永不降级）
# 旧逻辑“当前值+1”每次全新克隆都得 35，版本号相同；run 号每次构建都涨
RUN_NO="${2:-${GITHUB_RUN_NUMBER:-}}"
[ -n "$RUN_NO" ] || { echo "缺少 run 号：CI 里自动取 GITHUB_RUN_NUMBER，本地请传第 2 个参数"; exit 1; }
case "$RUN_NO" in *[!0-9]*) echo "run 号不是数字：$RUN_NO"; exit 1;; esac
CURRENT_CODE=$(grep -oP 'versionCode = \K\d+' app/build.gradle.kts | head -1)
[ -n "$CURRENT_CODE" ] || { echo "读不到 versionCode"; exit 1; }
[ "$(grep -Fc "versionCode = $CURRENT_CODE" app/build.gradle.kts)" = 1 ] || { echo "versionCode 锚点不唯一"; exit 1; }
RUN_CODE=$((RUN_NO + 100000)) # [00v2][00v5] 偏移 100000，防已装高 versionCode 包判降级
TIME_CODE=$(( $(date +%s) / 60 )) # [00v6] 时间戳分钟数，单调递增
[ "$TIME_CODE" -gt 0 ] || { echo "[00v6] 时间戳分钟数异常：$TIME_CODE"; exit 1; }
NEW_CODE=$RUN_CODE
[ "$TIME_CODE" -gt "$NEW_CODE" ] && NEW_CODE=$TIME_CODE # [00v6] 取较大者
[ "$NEW_CODE" -ge "$CURRENT_CODE" ] || { echo "run 号 $NEW_CODE 小于基线 $CURRENT_CODE，拒绝写入（防降级）"; exit 1; }
sed -i "s/versionCode = $CURRENT_CODE/versionCode = $NEW_CODE/" app/build.gradle.kts
grep -Fq "versionName = \"$APP_VERSION\"" app/build.gradle.kts || { echo "versionName 写入失败"; exit 1; }
grep -Fq "versionCode = $NEW_CODE" app/build.gradle.kts || { echo "versionCode 写入失败"; exit 1; }

echo "versionName=$APP_VERSION, versionCode=$NEW_CODE"
grep -n "versionName\|versionCode" app/build.gradle.kts | head -3

# === 00 v3: Chaquopy 插件备用仓库 [00v3] ===
# com.chaquo.python:gradle 连续两次在现有插件仓库解析不到，加官方仓库 https://chaquo.com/maven 作备用源
python3 << 'PYEOF'
import pathlib, sys
p = pathlib.Path("settings.gradle.kts")
s = p.read_text(encoding="utf-8")
if "[00v3]" in s:
    print("[00v3] 已应用，跳过")
else:
    anchor = "        google()\n        mavenCentral()\n        gradlePluginPortal()\n"
    n = s.count(anchor)
    if n != 1:
        print(f"[00v3] pluginManagement 锚点异常（期望 1，实际 {n}）", file=sys.stderr); sys.exit(1)
    s = s.replace(anchor, "        google()\n        mavenCentral()\n        maven(\"https://chaquo.com/maven\") // [00v3] Chaquopy 官方备用源\n        gradlePluginPortal()\n", 1)
    p.write_text(s, encoding="utf-8")
    print("[00v3] chaquo 备用仓库已写入")
assert "chaquo.com/maven" in p.read_text(encoding="utf-8"), "[00v3] 写入后校验失败"
PYEOF

# === 00 v4: Chaquopy 降版 17.2.0 -> 17.0.0 [00v4] ===
# 加了 chaquo.com/maven 备用源仍找不到 17.2.0（官方源只到 12.0.0，新版只在 Maven Central，CI 解析不到）；
# 17.0.0 有实证可从 mavenCentral 解析，降版绕开
python3 << 'PYEOF'
import pathlib, sys
p = pathlib.Path("gradle/libs.versions.toml")
s = p.read_text(encoding="utf-8")
if "[00v4]" in s:
    print("[00v4] 已应用，跳过")
else:
    anchor = 'chaquopy = "17.2.0"'
    n = s.count(anchor)
    if n != 1:
        print(f"[00v4] chaquopy 版本锚点异常（期望 1，实际 {n}）", file=sys.stderr); sys.exit(1)
    s = s.replace(anchor, 'chaquopy = "17.0.0" # [00v4] 17.2.0 CI 解析不到，降版', 1)
    p.write_text(s, encoding="utf-8")
    print("[00v4] chaquopy 已降为 17.0.0")
assert 'chaquopy = "17.0.0"' in p.read_text(encoding="utf-8"), "[00v4] 写入后校验失败"
PYEOF
