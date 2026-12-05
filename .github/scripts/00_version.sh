#!/bin/bash
# [base-a6da734e] round1 tvbox->avbox
# [rename-harbox 2026-12-01] versionCode 改取 GitHub run 号，保证每次构建递增、覆盖安装永不降级
# [00v2 2026-12-05] 新仓库 run 号从 1 起，小于主体基线 34：versionCode 取 run 号 + 1000（>757 旧包，可覆盖安装且单调递增）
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
NEW_CODE=$((RUN_NO + 1000)) # [00v2]
[ "$NEW_CODE" -ge "$CURRENT_CODE" ] || { echo "run 号 $NEW_CODE 小于基线 $CURRENT_CODE，拒绝写入（防降级）"; exit 1; }
sed -i "s/versionCode = $CURRENT_CODE/versionCode = $NEW_CODE/" app/build.gradle.kts
grep -Fq "versionName = \"$APP_VERSION\"" app/build.gradle.kts || { echo "versionName 写入失败"; exit 1; }
grep -Fq "versionCode = $NEW_CODE" app/build.gradle.kts || { echo "versionCode 写入失败"; exit 1; }

echo "versionName=$APP_VERSION, versionCode=$NEW_CODE"
grep -n "versionName\|versionCode" app/build.gradle.kts | head -3
