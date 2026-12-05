#!/bin/bash
# [base-a6da734e] round1 tvbox->avbox
# [rename-harbox 2026-12-01] 应用名 清风 -> HarBox；包名 com.qingfeng.tvbox -> com.harbox.tvbox（新装第二个 App，旧包数据不迁移）
set -e
cd avbox
sed -i 's/AVBox/HarBox/g' app/src/main/res/values/strings.xml
sed -i 's/applicationId = "com.github.avbox.osc"/applicationId = "com.harbox.tvbox"/' app/build.gradle.kts
sed -i 's/AVBox_/harbox_/g' app/build.gradle.kts
echo "=== 验证改名 ==="
grep -Fn '<string name="app_name">HarBox</string>' app/src/main/res/values/strings.xml || { echo "改名失败：app_name 不是 HarBox"; exit 1; }
grep -Fn 'applicationId = "com.harbox.tvbox"' app/build.gradle.kts || { echo "包名异常"; exit 1; }
grep -Fn 'harbox_${variant.buildType}' app/build.gradle.kts || { echo "APK 输出名异常"; exit 1; }
if grep -Fq 'AVBox' app/src/main/res/values/strings.xml; then echo "strings.xml 仍有 AVBox 残留"; exit 1; fi
echo "改名完成：HarBox"
