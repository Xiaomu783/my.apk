#!/bin/bash
# [base-a6da734e] round1 tvbox->avbox
# [rename-harbox 2026-12-01] 不再写 Hello 启动图、不再改 styles.xml；只校验原版 splash 图标在位
set -e
cd avbox

echo "=== 校验原版启动图标（蓝条） ==="
[ -f app/src/main/res/drawable/splash_icon_avbox.xml ] || { echo "缺原版启动图标 splash_icon_avbox.xml"; exit 1; }
grep -Fq '<item name="android:windowSplashScreenAnimatedIcon">@drawable/splash_icon_avbox</item>' app/src/main/res/values-v31/styles.xml || { echo "styles.xml 启动图标指向异常（应为 @drawable/splash_icon_avbox）"; exit 1; }
[ ! -e app/src/main/res/drawable/splash_icon_hello.webp ] || { echo "Hello 启动图仍在，须清除"; exit 1; }
echo "原版启动图标在位，styles.xml 指向 @drawable/splash_icon_avbox"
echo "=== 启动图标校验完成 ==="
