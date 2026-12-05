#!/bin/bash
# [base-a6da734e] round1 tvbox->avbox
# [rename-harbox 2026-12-01] 设置页应用名 AudioVideoBox -> HarBox
set -e
cd avbox
F='app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt'
if grep -Fq 'text = "HarBox"' "$F"; then
  echo "设置页应用名已是 HarBox，跳过"
else
  n=$(grep -Fc 'text = "AudioVideoBox"' "$F")
  [ "$n" = 1 ] || { echo "锚点异常：AudioVideoBox 出现 $n 次（应为 1）"; exit 1; }
  sed -i 's/text = "AudioVideoBox"/text = "HarBox"/' "$F"
fi
echo "=== 验证修改 ==="
grep -Fn 'text = "HarBox"' "$F" || { echo "改名失败"; exit 1; }
