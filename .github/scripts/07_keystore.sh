#!/bin/bash
# [base-a6da734e] round1 tvbox->avbox
set -e
mkdir -p ~/.android
echo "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" | base64 -d > ~/.android/debug.keystore
ls -lh ~/.android/debug.keystore
echo "固定签名已写入"

# === [07v2] 固定 debug 签名：显式指定 build.gradle.kts 的 debug signingConfig ===
# 根因：07 虽把固定 keystore 写到 ~/.android/debug.keystore，但 Gradle 默认 debug 配置在跑者上没用上它
# （2026-12-01 11:04 包实测不含固定证书指纹 0E:60:46…，与已装 744 签名不一致致安装冲突）。
# 修法：把 debug signingConfig 的 storeFile 写死成 07 刚写出的绝对路径，并让 debug buildType 显式引用它。
# 路径在 07 运行时从 $HOME 算出、写死进补丁，不走 Gradle 的 user.home，避免两者不一致。
KEYSTORE_ABS="$HOME/.android/debug.keystore"
[ -n "$KEYSTORE_ABS" ] && [ -f "$KEYSTORE_ABS" ] || { echo "07v2: 固定 keystore 不存在：$KEYSTORE_ABS" >&2; exit 1; }
[ -f avbox/app/build.gradle.kts ] || { echo "07v2: 找不到 avbox/app/build.gradle.kts" >&2; exit 1; }
KEYSTORE_ABS="$KEYSTORE_ABS" python3 - <<'PYEOF'
import os
p = 'avbox/app/build.gradle.kts'
s = open(p, encoding='utf-8').read()
ks = os.environ['KEYSTORE_ABS'].replace('\\', '\\\\').replace('"', '\\"')
# 1) signingConfigs 内改 debug 配置，指向固定 keystore 绝对路径
anchor_signing = '    signingConfigs {\n'
if '[07v2]' not in s:
    assert s.count(anchor_signing) == 1, '07v2: signingConfigs 锚点数 != 1'
    debug_block = (
        '        // [07v2] 固定 debug 签名：显式指向 07 写入的固定 keystore（不再靠 Gradle 默认找 ~/.android）\n'
        '        getByName("debug") {\n'
        '            storeFile = file("' + ks + '")\n'
        '            storePassword = "android"\n'
        '            keyAlias = "androiddebugkey"\n'
        '            keyPassword = "android"\n'
        '        }\n'
    )
    s = s.replace(anchor_signing, anchor_signing + debug_block, 1)
# 2) debug buildType 显式引用 debug signingConfig
if 'signingConfig = signingConfigs.getByName("debug")' not in s:
    anchor_debug = '        debug {\n            isMinifyEnabled = false\n        }\n'
    assert s.count(anchor_debug) == 1, '07v2: debug buildType 锚点数 != 1'
    new_debug = '        debug {\n            isMinifyEnabled = false\n            signingConfig = signingConfigs.getByName("debug") // [07v2]\n        }\n'
    s = s.replace(anchor_debug, new_debug, 1)
open(p, 'w', encoding='utf-8').write(s)
print('[07v2] debug signingConfig 已写死指向固定 keystore')
PYEOF
grep -F -q '[07v2]' avbox/app/build.gradle.kts || { echo "07v2: 补丁未落盘" >&2; exit 1; }
grep -F -q 'getByName("debug")' avbox/app/build.gradle.kts || { echo "07v2: debug signingConfig 未落盘" >&2; exit 1; }
grep -F -q 'signingConfig = signingConfigs.getByName("debug")' avbox/app/build.gradle.kts || { echo "07v2: debug buildType 未引用" >&2; exit 1; }
echo "[07v2] debug 签名已写死指向固定 keystore"

# === [07v3] release 化：release 同固定签名 + proguard 补 keep（B 性能批）===
# 背景核实（AVBox a6da734e 基线）：release buildType 本就 isMinifyEnabled=true +
# isShrinkResources=true + proguard-android-optimize + proguard-rules.pro +
# proguard-python.pro，缺的只是签名——signingConfigs 只在 .key/app-release.jks
# 存在时才 create("release")，CI 全新 clone 无 .key，release 产物是未签名包
# （装不上、也不能覆盖 debug 包）。本块在 .key 不存在时用 07 写入的同一固定
# keystore 建 release signingConfig，证书与 debug 包完全一致，覆盖安装不断签；
# .key 存在（本地正式签名）时不插手，仍走主体原 release 配置。
# 本块不改 buildType 本身（只断言其终形，防上游改动后静默失效），不改 debug
# 行为：build.yml 还没切 release 前推本块，debug 包产物零变化。
# proguard 补 keep 逐项依据见 REPORT_release.md §3，禁整包 keep。
[ -f "$HOME/.android/debug.keystore" ] || { echo "07v3: 固定 keystore 不存在" >&2; exit 1; }
[ -f avbox/app/build.gradle.kts ] || { echo "07v3: 找不到 avbox/app/build.gradle.kts" >&2; exit 1; }
[ -f avbox/app/proguard-rules.pro ] || { echo "07v3: 找不到 avbox/app/proguard-rules.pro" >&2; exit 1; }
KEYSTORE_ABS="$HOME/.android/debug.keystore" python3 - <<'PYEOF'
import os, sys
ks = os.environ['KEYSTORE_ABS'].replace('\\', '\\\\').replace('"', '\\"')

# --- 1) app/build.gradle.kts：signingConfigs 尾部补 release 固定签名 ---
p = 'avbox/app/build.gradle.kts'
s = open(p, encoding='utf-8').read()

# release buildType 终形断言（minify/shrink/proguard 三件套缺一即大声失败，
# 不许在没 R8 的情况下误以为已 release 化）
release_block = (
    '        release {\n'
    '            isMinifyEnabled = true\n'
    '            isShrinkResources = true\n'
    '            signingConfigs.findByName("release")?.let { signingConfig = it }\n'
    '            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro", "proguard-python.pro")\n'
    '        }\n'
)
assert s.count(release_block) == 1, '07v3: release buildType 终形锚点数 != 1（上游可能已改，先核再改本块）'

if '[07v3]' in s:
    assert s.count('if (!storeFileResolved.exists())') == 1, '07v3: 已有标记但 release 固定签名块异常'
    print('[07v3] release 固定签名已存在，跳过')
else:
    anchor = (
        '            }\n'
        '        }\n'
        '    }\n'
        '\n'
        '    buildTypes {\n'
    )
    assert s.count(anchor) == 1, '07v3: signingConfigs 尾部锚点数 != 1'
    insert = (
        '            }\n'
        '        }\n'
        '        // [07v3] 无 .key 正式签名时，release 用 07 的同一固定 keystore 签名（与 debug 同证书，可覆盖安装）\n'
        '        if (!storeFileResolved.exists()) {\n'
        '            create("release") {\n'
        '                storeFile = file("' + ks + '")\n'
        '                storePassword = "android"\n'
        '                keyAlias = "androiddebugkey"\n'
        '                keyPassword = "android"\n'
        '            }\n'
        '        }\n'
        '    }\n'
        '\n'
        '    buildTypes {\n'
    )
    s = s.replace(anchor, insert, 1)
    open(p, 'w', encoding='utf-8').write(s)
    print('[07v3] release 固定签名已写入 signingConfigs')

# --- 2) app/proguard-rules.pro：尾部追加补 keep（幂等，标记守卫）---
pp = 'avbox/app/proguard-rules.pro'
t = open(pp, encoding='utf-8').read()
# 主体原有整包 keep 是 release 能跑的前提，缺了先停（防基线漂移后裸奔 R8）
for must in ('-keep class com.github.avbox.osc.** { *; }',
             '-keep class com.github.catvod.** { *; }',
             '-keep public class com.chaquo.python.** { *; }',
             '-keep class com.whl.quickjs.** {*;}'):
    assert t.count(must) == 1, '07v3: proguard 前置 keep 缺失或重复：' + must
if '[07v3]' in t:
    print('[07v3] proguard 补 keep 已存在，跳过')
else:
    addition = (
        '\n'
        '# [07v3] release 化补 keep（逐项依据见 optB REPORT_release.md，勿整包 keep）\n'
        '# 62v39 类名反射认 shapes 白名单（cls.name 字符串比对），R8 改名即漏认、折射静默降级\n'
        '-keep class com.kyant.shapes.RoundedRectangularShape { *; }\n'
        '# myMusic 上游 app/proguard-rules.pro 原有规则，48 植入未带入（lx Go 运行时 + JS 桥按名调用）\n'
        '-keep class go.** { *; }\n'
        '-dontwarn go.**\n'
        '-keep class com.github.mytv.music.musicbridge.** { *; }\n'
        '-keep class com.mytv.mymusic.musicbridge.** { *; }\n'
        '# kotlinx.serialization 官方 keep 形态（myMusic @Serializable 类的 Companion/serializer()）\n'
        '-keepclassmembers class com.github.mytv.music.** {\n'
        '    *** Companion;\n'
        '}\n'
        '-keepclasseswithmembers class com.github.mytv.music.** {\n'
        '    kotlinx.serialization.KSerializer serializer(...);\n'
        '}\n'
        '# debug->release 覆盖升级：已持久化的枚举名（valueOf 还原）与 Worker 类名（WorkManager DB）不能被改名\n'
        '-keepclassmembers enum com.github.mytv.music.** { <fields>; }\n'
        '-keep class * extends androidx.work.ListenableWorker { *; }\n'
    )
    if not t.endswith('\n'):
        t += '\n'
    t += addition
    open(pp, 'w', encoding='utf-8').write(t)
    print('[07v3] proguard 补 keep 已追加')
PYEOF
grep -F -q '[07v3]' avbox/app/build.gradle.kts || { echo "07v3: build.gradle.kts 补丁未落盘" >&2; exit 1; }
grep -F -q '[07v3]' avbox/app/proguard-rules.pro || { echo "07v3: proguard 补丁未落盘" >&2; exit 1; }
grep -F -q 'isMinifyEnabled = true' avbox/app/build.gradle.kts || { echo "07v3: release minify 未开启" >&2; exit 1; }
echo "[07v3] release 同固定签名 + proguard 补 keep 完成（debug 产物不受影响）"

# === [07v4] myMusic 双包名保守扩围（release 试发，P0-1）===
# 07v3 的 serialization/枚举 keep 只覆盖 com.github.mytv.music.**，植入后
# com.mytv.mymusic.**（musicbridge 除外）未覆盖；试发期保守整包 keep 双包名，
# 防 debug->release 覆盖升级序列化/枚举/Room 读空或闪退。代价：myMusic 部分
# R8 改名/裁剪收益放弃，试发矩阵全过后可另批收窄。debug 产物零变化。
[ -f avbox/app/proguard-rules.pro ] || { echo "07v4: 找不到 avbox/app/proguard-rules.pro" >&2; exit 1; }
python3 - <<'PYEOF07V4'
pp = 'avbox/app/proguard-rules.pro'
t = open(pp, encoding='utf-8').read()
assert t.count('[07v3]') == 1, '07v4: [07v3] 标记数 != 1（07v3 未先行或重复，先核再改本块）'
for must in ('-keepclassmembers class com.github.mytv.music.** {',
             '-keepclasseswithmembers class com.github.mytv.music.** {',
             '-keepclassmembers enum com.github.mytv.music.** { <fields>; }'):
    assert t.count(must) == 1, '07v4: 07v3 mytv 规则缺失或重复：' + must
if '[07v4]' in t:
    assert t.count('[07v4]') == 1, '07v4: 已有标记但重复'
    print('[07v4] 双包名 keep 已存在，跳过')
else:
    addition = (
        '\n'
        '# [07v4] myMusic 双包名保守扩围（release 试发，P0-1）\n'
        '-keep class com.github.mytv.music.** { *; }\n'
        '-keep class com.mytv.mymusic.** { *; }\n'
        '-dontwarn com.github.mytv.music.**\n'
        '-dontwarn com.mytv.mymusic.**\n'
    )
    if not t.endswith('\n'):
        t += '\n'
    t += addition
    open(pp, 'w', encoding='utf-8').write(t)
    print('[07v4] 双包名 keep 已追加')
PYEOF07V4
grep -F -q '[07v4]' avbox/app/proguard-rules.pro || { echo "07v4: proguard 补丁未落盘" >&2; exit 1; }
grep -F -q -- '-keep class com.github.mytv.music.** { *; }' avbox/app/proguard-rules.pro || { echo "07v4: github 包 keep 未落盘" >&2; exit 1; }
grep -F -q -- '-keep class com.mytv.mymusic.** { *; }' avbox/app/proguard-rules.pro || { echo "07v4: mymusic 包 keep 未落盘" >&2; exit 1; }
echo "[07v4] myMusic 双包名保守扩围完成（debug 产物不受影响）"

# === [07v5] SuperLyricApi 隐藏 API dontwarn（release 试发，P0-1）===
# release 首跑 #151 红在 minifyReleaseWithR8：Missing class
# android.os.ServiceManager（com.hchen.superlyricapi 引用）。该类是系统隐藏
# API，运行时由系统/SuperLyric 模块提供；上游 myMusic proguard 原有
# -dontwarn android.os.ServiceManager，48 植入时漏带（07v3 只带了
# go/musicbridge/serialization 三组）。补回原规则逐字一致，不加
# -ignorewarnings 全局放行。debug 产物零变化。
[ -f avbox/app/proguard-rules.pro ] || { echo "07v5: 找不到 avbox/app/proguard-rules.pro" >&2; exit 1; }
python3 - <<'PYEOF07V5'
pp = 'avbox/app/proguard-rules.pro'
t = open(pp, encoding='utf-8').read()
assert t.count('[07v4]') == 1, '07v5: [07v4] 标记数 != 1（07v4 未先行或重复，先核再改本块）'
for must in ('-keep class com.github.mytv.music.** { *; }',
             '-keep class com.mytv.mymusic.** { *; }'):
    assert t.count(must) == 1, '07v5: 07v4 双包名规则缺失或重复：' + must
if '[07v5]' in t:
    assert t.count('[07v5]') == 1, '07v5: 已有标记但重复'
    assert t.count('-dontwarn android.os.ServiceManager') == 1, '07v5: 已有标记但规则缺失或重复'
    print('[07v5] ServiceManager dontwarn 已存在，跳过')
else:
    addition = (
        '\n'
        '# [07v5] SuperLyricApi 隐藏 API（上游 myMusic proguard 原有，48 植入漏带）\n'
        '-dontwarn android.os.ServiceManager\n'
    )
    if not t.endswith('\n'):
        t += '\n'
    t += addition
    open(pp, 'w', encoding='utf-8').write(t)
    print('[07v5] ServiceManager dontwarn 已追加')
PYEOF07V5
grep -F -q '[07v5]' avbox/app/proguard-rules.pro || { echo "07v5: proguard 补丁未落盘" >&2; exit 1; }
grep -F -q -- '-dontwarn android.os.ServiceManager' avbox/app/proguard-rules.pro || { echo "07v5: ServiceManager dontwarn 未落盘" >&2; exit 1; }
echo "[07v5] SuperLyricApi 隐藏 API dontwarn 完成（debug 产物不受影响）"
