#!/bin/bash
# [base-a6da734e] round1 tvbox->avbox
set -e
# [debt-guard-03] 工程债批2终态总守卫三态：全命中跳过/零命中首跑/部分命中 exit 1 不落盘
_debt_root="$(cd "$(dirname "$0")/../.." && pwd)"
_debt_hit=0; _debt_total=2
grep -qF -- 'ic_cat_avatar' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
grep -qF -- 'ic_cat_avatar' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
if [ "$_debt_hit" -eq "$_debt_total" ]; then echo "[debt-guard-03] 终态 token 全命中，已应用，跳过整脚本"; exit 0; fi
if [ "$_debt_hit" -ne 0 ]; then echo "[debt-guard-03] ERROR 部分命中 $_debt_hit/$_debt_total，部分应用态，exit 1 不落盘" >&2; exit 1; fi
cd avbox
F='app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt'
# 加 import
sed -i '/import androidx.compose.foundation.background/a import androidx.compose.foundation.Image' "$F"
sed -i '/import androidx.compose.foundation.shape.RoundedCornerShape/a import androidx.compose.foundation.shape.CircleShape' "$F"
sed -i '/import androidx.compose.ui.draw.scale/a import androidx.compose.ui.layout.ContentScale' "$F"
# 齿轮形 -> 圆形
sed -i 's/.clip(MaterialShapes.Cookie12Sided.toShape())/.clip(CircleShape)/' "$F"
# Icon -> Image (perl 多行替换)
perl -0777 -i -pe 's/                Icon\(\n                    painter = painterResource\(R\.drawable\.ic_launcher_foreground\),\n                    contentDescription = null,\n                    tint = contentColor,\n                    modifier = Modifier\n                        \.size\(AppBadgeSize\)\n                        \.scale\(AppIconGlyphScale\),\n                \)/                Image(\n                    painter = painterResource(R.drawable.ic_cat_avatar),\n                    contentDescription = null,\n                    contentScale = ContentScale.Crop,\n                    modifier = Modifier.size(AppBadgeSize),\n                )/s' "$F"
echo "头像 Icon 已替换为 Image" 
echo "=== 验证 ==="
grep -n "CircleShape\|ic_cat_avatar" "$F" | head -5
