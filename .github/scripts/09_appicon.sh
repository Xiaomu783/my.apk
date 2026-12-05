#!/bin/bash
# [base-a6da734e] round1 tvbox->avbox
# [rename-harbox 2026-12-01] 不再用 Hello 覆盖 mipmap，只校验原版蓝条图标在位
set -e
cd avbox

echo "=== 校验原版应用图标（蓝条） ==="
for f in \
  app/src/main/res/mipmap-mdpi/ic_launcher.webp \
  app/src/main/res/mipmap-mdpi/ic_launcher_round.webp \
  app/src/main/res/mipmap-hdpi/ic_launcher.webp \
  app/src/main/res/mipmap-hdpi/ic_launcher_round.webp \
  app/src/main/res/mipmap-xhdpi/ic_launcher.webp \
  app/src/main/res/mipmap-xhdpi/ic_launcher_round.webp \
  app/src/main/res/mipmap-xxhdpi/ic_launcher.webp \
  app/src/main/res/mipmap-xxhdpi/ic_launcher_round.webp \
  app/src/main/res/mipmap-xxxhdpi/ic_launcher.webp \
  app/src/main/res/mipmap-xxxhdpi/ic_launcher_round.webp \
  app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml; do
  [ -f "$f" ] || { echo "缺原版图标 $f"; exit 1; }
done
echo "原版应用图标 11 个文件都在位（蓝条）"
echo "=== 应用图标校验完成 ==="
