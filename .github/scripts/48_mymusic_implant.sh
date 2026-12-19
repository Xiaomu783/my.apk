# [48v35] 洛雪试听半截歌修：LxProtocol.stream() 按地址标记/文件头时长标 preview，SourceResolver 洛雪分支复核标记；allowPreview 关跳过试听找整曲、开才播并提示“当前为试听片段”；原生 Apple/汽水判定与 48v29/v31 档位逻辑不动
# [48v34] 构建红修（CI 实证）：KaraokeSources 的 limitedParallelism 未解析改单线程执行器串行；singNow 两处默认回调 {} 改显式三参；WidePlayer 的 FocusDock 补 song 参数
#!/bin/bash
# [48v33] K歌复查14项整改：伴奏串行代次/声道绑mediaId/切歌核对回滚/淡化尾巴收尾保留倍速/guideOff有效档/偏移迁移清旧键/重唱清旧分/删组件写锁/话筒重启重试/直播电视守卫/录音写失败提示
# [48v32] K歌审计18项整改：切歌回滚/禁交叉淡化/关伴唱取消/档位提示/声道判定/伴奏并发/偏移统一/分数不清零/录音间隙与队列/运行时自记哈希/删组件与话筒竞态/权限提示/打分整首分母/面板边界对比/直播守卫
# [48v31] 母带落320修：锁高档时洛雪层 attemptQualities 不回落 Auto（顺位全景声/无损，全失败才 Auto 保出声）
# [48v30] pin 升上游 a7dbb288（Fork 已同步）：启动自动播放上次进度、最近播放
#   Apple 整曲卡死修；移植卡文案同步新 SHA。
# [48v29] 审计建议项：音质降档顺位全景声、换源按音质 8s 截止、预取不依赖淡化、
#   控制台队列入口、播放岛前台隐藏、音乐 tab 一步直达、QuickJS 文案对齐+漂移断言、
#   人声分离模型固定提交+SHA-256/ORT CRC、迷你播放器文案清理。启动屏跟随主题做不到未动。
# [48v28] 审计必须项：移植卡文案改真实版本 v1.1.156 @ 452edb80（源码
#   Xiaomu783/myMusic Fork，去「与音乐专区并存」）；删关于页「GitHub 镜像源」
#   摆设行并重编号；多选 Dock 约 80dp 计入 overlayBottom 让位，列表末行不被遮。
# [48v27] v1.1.156 三轮构建红修：mergeDebugNativeLibs 红——libffmpegJNI.so 重名。
#   主体原有 org.jellyfin.media3:media3-ffmpeg-decoder 1.9.0+1 AAR 与 myMusic 新模块
#   lib-decoder-ffmpeg 同包名 androidx.media3.decoder.ffmpeg、同类同 .so。保留主体
#   jellyfin AAR（主体解码链不回归，myMusic 的 FfmpegAudioRenderer 由同一 AAR 提供），
#   去掉 lib-decoder-ffmpeg 的 app 依赖与 settings include。
# [48v26] myMusic 源码下载地址改指自有 Fork Xiaomu783/myMusic（同一 pin
#   452edb80，上游 mytv-android/myMusic 删库不影响构建）。
# [48v25] v1.1.156 二轮构建红修：Manifest merger 红——SuperLyricApi 4.0 AAR
#   minSdk 26 > 主体 24，上游清单的 uses-sdk overrideLibrary 漏合并，补上
#   （运行时低版本不加载发布器，上游同款放行）。
# [48v24] v1.1.156 首构建红修：SubsonicCoverUris 的 BuildConfig 改主体包名、
#   PhoneBottomBar 补 AnimatedVisibility/fadeIn/fadeOut import、SettingsSubScreens
#   去重复 import、WallpaperLibrary 包名改 com.github.mytv.music.ui.settings。
# [48v23] pin 升 v1.1.156（452edb80）：上游包名改 com.github.mytv.music、新增
#   lib-separation/lib-decoder-ape/lib-decoder-ffmpeg 三模块、通知歌词改模式枚举
#   （默认 ReplaceTitle + 歌手行显示歌名，保车载歌词原样）、新组件（播放岛/小组件/
#   更新接收器）与新依赖（splashscreen/superlyric/window-size）补齐；定制全保留。
# [48v1] myMusic 植入：把 mytv-android/myMusic（HEAD 1c14ca28）完整植入 moonbbin/AVBox
#
# 用法：由 .github/workflows/build.yml 在全新 clone 后调用（build.yml 调用行由用户在网页端加，
#       App 无 workflows 权限）。脚本在仓库根目录执行，内部 cd 到 avbox/ 操作。
#       构建顺序：48 与音乐专区解耦（Tab 已改锚 [48v2]，不再依赖 05），放 46 之后即可。
#
# 覆盖范围（6 大项 + G9）：
#   ① Application 合并：.base.App 继承 MyMusicApp；super.onCreate() 落点为 initParams() 之后、
#      HttpClients.init() 之前（application_merge.md §2/§3，按真实 App.kt 重写）。
#   ② Tab 入口 MYMUSIC：[48v2]（stage48/tab_entry_v2.sh 原样嵌入，两态仿真已过）。
#   ③ Manifest 合并：权限 +5、uses-feature +2、queries +8 intent、application 属性 +3、
#      lyricon meta-data +4、组件 +6（MainActivity/PlaybackService/ResumeButtonReceiver/
#      FloatingLyricsService/SubsonicCoverProvider/InitializationProvider）。
#   ④ 依赖：catalog 新增 15 个版本键 + 26 个库别名 + 1 个插件别名；app build.gradle.kts
#      新增 24 行 implementation/ksp + 1 行插件；Room 双版本共存（roomLegacy 2.8.5 + room3 3.0.3）。
#   ⑤ 资源：java 源码整树 + assets 整树 + res 选择性合并（values 合并进 mymusic_values.xml、
#      file_paths 9 条并集、app_name 改名 mymusic_app_name、启动图标改名）。
#   ⑥ 原生库：lib-runtime-lx / lib-decoder-flac 两模块原样拷进工程根目录 + settings include +
#      app implementation(project(...))；NDK/CMake/buildTools 键显式检查。
#   ⑦ G9：CI fresh clone 里 grep "playback" 字符串字面量，确认 AVBox 无 filesDir/playback 占用。
#
# 重要：本脚本按“跳过本地仿真、直接推让 CI 验”路子编写（用户 2026-11-27 12:13 授权，接受变红风险）。
#   未做全链仿真（取 AVBox HEAD 建基线被安全分类器拦掉，见 stage48/BASELINE_BLOCKED.md）。
#   每个锚点都标 [已核实] 或 [未核实]：
#     [已核实] = G1G6_VERIFY.md 有 HEAD 66b1691f 的文件/行号直接证据，或 myMusic 侧本地同提交
#                clone（HEAD 1c14ca28）直读。
#     [未核实] = 依据本地旧检出或草案，未对 HEAD 66b1691f 复核；脚本用 grep 特征字符串锚点
#                + fail-fast（未命中即 exit 1 报明），CI 红了按 STAGE48_WRITE.md 修。
#   现有音乐专区一点不动（不改 05/11/12/13/14/15/16/17 及 LxPlayerManager/LxMusicSearchApi）。
#
# 约定：set -e；UTF-8/LF；幂等可重入（重跑只跳过已完成的步骤，不报错）；
#       注入的 UI 代码遵守 UI_SPEC（禁写死颜色——本脚本不注入任何 Compose UI 代码，
#       Tab 入口只复用 [48v2] 的现有 ic_music_page 图标与 tab_home 字符串）。
#       版本标记：本脚本首版各块标 [48v1]；Tab 块保留已仿真的 [48v2] 标记不动。
set -e
# [debt-guard-48] 工程债批1终态总守卫三态：全命中跳过/零命中首跑/部分命中 exit 1 不落盘
_debt_root="$(cd "$(dirname "$0")/../.." && pwd)"
_debt_hit=0; _debt_total=2
grep -qF '[48v35]' "$_debt_root/avbox/app/src/main/java/com/github/mytv/music/aggregate/SourceResolver.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
grep -qF '[48v35]' "$_debt_root/avbox/app/src/main/java/com/github/mytv/music/data/lx/LxProtocol.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
if [ "$_debt_hit" -eq "$_debt_total" ]; then echo "[debt-guard-48] 终态 token 全命中，已应用，跳过整脚本"; exit 0; fi
if [ "$_debt_hit" -ne 0 ]; then echo "[debt-guard-48] ERROR 部分命中 $_debt_hit/$_debt_total，部分应用态，exit 1 不落盘" >&2; exit 1; fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
AVBOX_DIR="${REPO_ROOT}/avbox"
MYMUSIC_SRC="${REPO_ROOT}/mymusic-src"
MYMUSIC_SHA="a7dbb28812ee1f60492efe99a0de642da5e7f009" # [48v30] pin 升上游最新（启动自动续播+Apple 卡死修）
MYMUSIC_TARBALL="https://github.com/Xiaomu783/myMusic/archive/${MYMUSIC_SHA}.tar.gz" # [48v26] 自有 Fork，上游删库不影响构建

die() { echo "[48] ERROR: $*" >&2; exit 1; }
info() { echo "[48] $*"; }

# 断言：文件 $1 中固定字符串 $2 出现行数 == $3（grep -F -c，按行计）。不符即 exit 1 报明。
assert_count() {
  local file="$1" pattern="$2" expected="$3" label="$4"
  local n
  n="$(grep -F -c -- "$pattern" "$file" || true)"
  if [ "$n" != "$expected" ]; then
    die "锚点不符 [$label]：文件 $file 中 '$pattern' 出现 $n 行，期望 $expected 行"
  fi
}

# 断言：文件 $1 中固定字符串 $2 出现行数 >= $3。不符即 exit 1 报明。
assert_at_least() {
  local file="$1" pattern="$2" expected="$3" label="$4"
  local n
  n="$(grep -F -c -- "$pattern" "$file" || true)"
  if [ "$n" -lt "$expected" ]; then
    die "锚点不符 [$label]：文件 $file 中 '$pattern' 出现 $n 行，期望至少 $expected 行"
  fi
}

# 若文件 $1 中不存在固定字符串 $2，则把 $3 追加到文件末尾（幂等）。
append_if_absent() {
  local file="$1" pattern="$2" line="$3" label="$4"
  if grep -F -q -- "$pattern" "$file"; then
    info "已存在，跳过 [$label]"
  else
    printf '%s\n' "$line" >> "$file"
    info "已追加 [$label]"
  fi
}

# ============ 1. 取 myMusic 源码（pin HEAD 1c14ca28） ============
# 源文件策略：CI 里下载 myMusic 指定提交 tarball（精确 pin，不用 git clone 取最新 HEAD）；
# push-files 推不了二进制，故源码不在 48 脚本里 base64，改在 CI 构建时现取。
info "== 1. 取 myMusic 源码（pin ${MYMUSIC_SHA}） =="
if [ -f "${MYMUSIC_SRC}/app/src/main/java/com/github/mytv/music/MyMusicApp.kt" ]; then
  info "myMusic 源码已存在，跳过下载：${MYMUSIC_SRC}"
else
  info "下载 tarball：${MYMUSIC_TARBALL}"
  # 注意：此处不要 mkdir -p mymusic-src——目标目录若已存在，mv 会把 myMusic-<sha> 移进它里面，
  # 变成 mymusic-src/myMusic-<sha>/，导致后续关键文件校验失败（2026-11-27 首轮 CI 红根因）。
  # 不建目录时，mv 直接把 myMusic-<sha> 重命名为 mymusic-src。
  curl -fsSL --retry 3 -o "${REPO_ROOT}/mymusic.tar.gz" "${MYMUSIC_TARBALL}" \
    || die "下载 myMusic tarball 失败：${MYMUSIC_TARBALL}（网络或该提交已被 force-push？）"
  tar -xzf "${REPO_ROOT}/mymusic.tar.gz" -C "${REPO_ROOT}" \
    || die "解压 myMusic tarball 失败"
  # GitHub archive tarball 顶层目录名为 myMusic-<sha>
  mv "${REPO_ROOT}/myMusic-${MYMUSIC_SHA}" "${MYMUSIC_SRC}" \
    || die "移动 myMusic 源码目录失败（顶层目录名与预期 myMusic-${MYMUSIC_SHA} 不符？）"
  rm -f "${REPO_ROOT}/mymusic.tar.gz"
  info "myMusic 源码已下载到 ${MYMUSIC_SRC}"
fi
# 校验关键文件在位（myMusic 侧，[已核实]：本地同提交 clone 直读）
for f in \
  "app/src/main/java/com/github/mytv/music/MyMusicApp.kt" \
  "app/src/main/java/com/github/mytv/music/MainActivity.kt" \
  "app/src/main/java/com/github/mytv/music/ui/settings/AboutScreen.kt" \
  "app/src/main/AndroidManifest.xml" \
  "app/src/main/res/xml/file_paths.xml" \
  "app/src/main/res/values/strings.xml" \
  "app/src/main/res/values/colors.xml" \
  "app/src/main/res/values/themes.xml" \
  "app/src/main/res/values/lyricon.xml" \
  "app/src/main/res/values-night/colors.xml" \
  "gradle/libs.versions.toml" \
  "app/build.gradle.kts" \
  "lib-runtime-lx/build.gradle.kts" \
  "lib-decoder-flac/build.gradle.kts" \
  "lib-separation/build.gradle.kts" \
  "lib-decoder-ape/build.gradle.kts" \
  "lib-decoder-ffmpeg/build.gradle.kts" \
  ; do
  [ -f "${MYMUSIC_SRC}/${f}" ] || die "myMusic 源码缺关键文件：${f}"
done
info "myMusic 源码关键文件齐全"

# ============ 2. G9：确认 AVBox 无 filesDir/playback 占用 ============
# 必须在拷源码之前跑：拷入后 avbox/ 里会有 myMusic 自己的 File(filesDir, "playback")，
# 再 grep 会自报自撞。G9 真正要查的是 AVBox 原生代码是否占用该目录。
info "== 2. G9 检查（AVBox 侧，须在拷源码前跑） =="
[ -d "${AVBOX_DIR}" ] || die "AVBox clone 不在 ${AVBOX_DIR}（build.yml 须先 clone 到 avbox/）"
cd "${AVBOX_DIR}"
# 说明：裸 grep -rn playback 会误报 AVBox 自身的 PlaybackService（类名/注释含 playback）。
# G9 真正要查的是“filesDir 下名为 playback 的目录”是否被 AVBox 占用（与 myMusic 的
# QueueStore.kt File(filesDir, "playback") 撞）。因此只查字符串字面量 "playback"。
# [未核实]：FileUtils.kt 全文无 playback（G1G6 §8.1，HEAD 直读）；其余文件未逐个核对。
if grep -rn --include='*.kt' --include='*.java' -F '"playback"' app/src/main/java/ | grep -v 'app/src/main/java/com/github/mytv/' ; then
  die "G9 命中：AVBox 已有 filesDir/playback 用途（见上方 grep 结果），与 myMusic QueueStore 冲突，须改 myMusic 侧目录名后再推"
fi
info "G9 通过：AVBox 无 filesDir/playback 占用"

# ============ 3. 拷 myMusic 源码树与 assets ============
info "== 3. 拷 myMusic 源码树与 assets =="
# 3a. java 源码整树（包名 com.github.mytv.music，与 AVBox 的 com.github.avbox.osc 无重叠）
#     [已核实] myMusic 侧 378 文件（本地同提交 clone 直读）；AVBox 侧无 com/mytv 目录
#     （G1G6 未逐文件核对，但包名前缀不同，冲突概率极低；脚本做在位检查）。
if [ -f "app/src/main/java/com/github/mytv/music/MyMusicApp.kt" ]; then
  info "myMusic 源码树已在位，跳过拷贝"
else
  [ -d "app/src/main/java/com/github/mytv" ] && die "app/src/main/java/com/github/mytv 已存在但非 myMusic 源码（MyMusicApp.kt 不在位），须人工确认"
  cp -r "${MYMUSIC_SRC}/app/src/main/java/com/github/mytv" "app/src/main/java/com/github/" \
    || die "拷贝 myMusic java 源码树失败"
  info "已拷贝 java 源码树"
fi
assert_count "app/src/main/java/com/github/mytv/music/MyMusicApp.kt" "class MyMusicApp" 1 "MyMusicApp.kt 类声明"

# 3b. assets 整树（resource_conflicts.md：22 vs 22，零重叠——[未核实]，AVBox 侧以本地旧检出为准；
#     脚本做逐文件碰撞检查：内容一致视为已在位（重跑），内容不同即 exit 1）
info "检查 assets 碰撞…"
collision=""
while IFS= read -r -d '' f; do
  rel="${f#${MYMUSIC_SRC}/app/src/main/assets/}"
  if [ -e "app/src/main/assets/${rel}" ]; then
    if ! cmp -s "$f" "app/src/main/assets/${rel}"; then
      collision="${collision} ${rel}"
    fi
  fi
done < <(find "${MYMUSIC_SRC}/app/src/main/assets" -type f -print0)
if [ -n "${collision}" ]; then
  die "assets 文件名碰撞（AVBox 已有同名但内容不同的文件）：${collision}"
fi
cp -r "${MYMUSIC_SRC}/app/src/main/assets/." "app/src/main/assets/" \
  || die "拷贝 myMusic assets 失败"
info "已拷贝 assets（零碰撞）"

# 3c. R 直接导入：植入后 R 类随 app 模块生成（包名 = AVBox 的 namespace），myMusic 源码里
#     的 R 引用一律改成直接 import 该 R 类，不再用 typealias。
#     （2026-11-27 第五轮 CI 红根因之一：44 个编译错里大半是 Unresolved reference 'R'；
#     第七轮 CI 红：typealias 写法下 R 本身解析了，但 R.drawable/R.string 在 myMusic 文件里
#     仍报 Unresolved reference——typealias 到生成 R 类的嵌套类访问不可靠，改直接导入。
#     资源已在第 8 节并进 app 的 res/，故 app 的 R 类含 myMusic 全部资源。）
NS="$(sed -n 's/^[[:space:]]*namespace[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' app/build.gradle.kts | head -n 1)"
[ -n "$NS" ] || die "app/build.gradle.kts 无 namespace，无法生成 R 导入"
RKT="app/src/main/java/com/github/mytv/music/R.kt"
rm -f "${RKT}"  # 旧版 typealias 文件若在，删掉（直接导入后不再需要）
python3 - "${NS}" <<'PYEOF'
import sys, os, re
ns = sys.argv[1]
root = "app/src/main/java/com/github/mytv/music"
# 匹配 app R 引用（R.drawable/R.string/...），排除 android.R.*（框架 R，不用改）
r_pat = re.compile(r"(?<!android\.)\bR\.(drawable|string|color|layout|id|mipmap|raw|anim|font|style|dimen|bool|integer|array|attr|plurals)\b")
changed = 0
for dirpath, _, files in os.walk(root):
    for fn in sorted(files):
        if not fn.endswith(".kt"):
            continue
        p = os.path.join(dirpath, fn)
        s = open(p, encoding="utf-8").read()
        if not r_pat.search(s):
            continue
        if "import com.github.mytv.music.R" in s:
            assert s.count("import com.github.mytv.music.R") == 1, f"[48v1] {p} import com.github.mytv.music.R 出现次数 != 1"
            s = s.replace("import com.github.mytv.music.R", f"import {ns}.R")
            print(f"[48v1] {p}: import 已改 -> {ns}.R")
            changed += 1
        elif f"import {ns}.R" not in s:
            lines = s.split("\n")
            pkg_idx = [i for i, ln in enumerate(lines) if ln.startswith("package ")]
            assert len(pkg_idx) == 1, f"[48v1] {p} package 行不是唯一"
            lines.insert(pkg_idx[0] + 1, f"import {ns}.R")
            s = "\n".join(lines)
            print(f"[48v1] {p}: import 已加 -> {ns}.R")
            changed += 1
        open(p, "w", encoding="utf-8").write(s)
print(f"[48v1] R 直接导入完成，共改 {changed} 个文件")
PYEOF
info "R 直接导入已完成（namespace=${NS}）"

# 3d. Buttons.kt：ToggleButtonDefaults.ContentPadding 在 AVBox 的 Material3 alpha29 里是
#     private（myMusic 的 alpha25 里可访问），改成本地 PaddingValues。
#     （2026-11-27 第七轮 CI 红根因之二：Buttons.kt:155/240 各 1 处。）
BTN="app/src/main/java/com/github/mytv/music/ui/components/Buttons.kt"
if grep -F -q "DefaultTogglePadding" "${BTN}"; then
  info "Buttons.kt 已用 DefaultTogglePadding，跳过"
else
  assert_count "${BTN}" "ToggleButtonDefaults.ContentPadding" 2 "Buttons.kt ContentPadding 引用"
  python3 - "${BTN}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = "ToggleButtonDefaults.ContentPadding"
assert s.count(old) == 2, "ToggleButtonDefaults.ContentPadding 出现次数 != 2"
s = s.replace(old, "DefaultTogglePadding")
# 在 CompactTogglePadding 旁加本地默认值（Material3 ToggleButton 默认内边距近似值；
# 水平 16.dp、垂直 8.dp，与 Compact 的垂直 8.dp 一致）
anchor = "private val CompactTogglePadding = PaddingValues(horizontal = 6.dp, vertical = 8.dp)"
assert s.count(anchor) == 1, "CompactTogglePadding 定义行不是唯一"
s = s.replace(anchor, anchor + "\n\n// [48v1] myMusic 植入：Material3 alpha29 里该默认值已为 private，改本地值\nprivate val DefaultTogglePadding = PaddingValues(horizontal = 16.dp, vertical = 8.dp)")
open(path, "w", encoding="utf-8").write(s)
print("[48v1] Buttons.kt ContentPadding 已换 DefaultTogglePadding")
PYEOF
fi

# 3e. LibraryScreen.kt：SplitButton 在 AVBox 的 Material3 alpha29 里已被改名/移除
#     （2026-11-27 第八轮 CI 红根因：LibraryScreen.kt:78 import 与 :1225 调用报
#     Unresolved reference 'SplitButton'，其余 3 错是级联的 @Composable 上下文错。
#     myMusic 的 alpha25 有 SplitButton，alpha29 只剩 SplitButtonLayout——Buttons.kt
#     的 PlayAllSplitButton 已用 SplitButtonLayout 且能编过，参数名完全一致，
#     故此处改 SplitButton -> SplitButtonLayout，纯改名。）
LIB="app/src/main/java/com/github/mytv/music/ui/library/LibraryScreen.kt"
if grep -F -q "import androidx.compose.material3.SplitButtonLayout" "${LIB}"; then
  info "LibraryScreen.kt 已用 SplitButtonLayout，跳过"
else
  # 注意：SplitButtonDefaults 行含 SplitButton 子串，须按整行匹配（^...$），禁子串计数
  [ "$(grep -c '^import androidx.compose.material3.SplitButton$' "${LIB}")" = "1" ] || die "LibraryScreen SplitButton import 不是 1 行"
  python3 - "${LIB}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
# 整行匹配（含换行），避免误伤 SplitButtonDefaults 行
old_imp = "import androidx.compose.material3.SplitButton\n"
assert s.count(old_imp) == 1, "SplitButton import 整行出现次数 != 1"
s = s.replace(old_imp, "import androidx.compose.material3.SplitButtonLayout\n")
# 调用点：仅 NewPlaylistSplitButton 一处用 SplitButton(（其余 SplitButton( 均为自定义 PlayAllSplitButton）
assert s.count("    SplitButton(\n") == 1, "SplitButton( 调用点出现次数 != 1"
s = s.replace("    SplitButton(\n", "    SplitButtonLayout(\n")
open(path, "w", encoding="utf-8").write(s)
print("[48v1] LibraryScreen.kt SplitButton 已换 SplitButtonLayout")
PYEOF
fi

# 3f. AboutScreen.kt：隐藏检查更新/问题反馈/Telegram群组/扫码访问，并关掉更新；
#     更新卡片保留，改成移植说明静态卡片
#     （2026-11-27 用户定：关于页里这 4 项不要，且更新要彻底关掉。
#     原因：检查更新下的是独立 myMusic App 安装包（会另装一个 App，不更新 my.apk
#     里植入的版本），留着误导。改法：删 3 个 ListRow（检查更新/问题反馈/Telegram
#     群组）＋删 LinksCard 项（扫码访问段）；剩余 6 行重编号（count 9→6，index 按
#     剩余顺序重排，否则 segmentShape 圆角错位）；MusicViewModel 的
#     checkUpdatesInBackground() 改空实现，启动时与回到前台的自动检查都不再跑，
#     故“新”徽标/更新弹窗都不会再出现；手动检查入口随检查更新行一起删，
#     checkUpdatesNow() 只剩 AboutScreen 内部调用，已无界面可达。
#     卡片：用户 19:52 截图定保留蓝色卡片，文字换成移植说明（文案用户 19:58 定稿，
#     “想升版须改48脚本重新构建”改成“正版须去项目主页”）；调用点去条件化常显，
#     新增 TransplantCard 静态卡片（同 tertiaryContainer 蓝底、同 28dp 圆角），
#     “立即下载”按钮随旧 UpdateCard 一起不再使用。）
ABOUT="app/src/main/java/com/github/mytv/music/ui/settings/AboutScreen.kt"
# 注意：守卫必须按 ListRow 标题行匹配（title = "检查更新"），不能只 grep "检查更新"——
# 文件里注释与 ErrorBlock 也含“检查更新”，裸 grep 首跑后仍命中，二跑会误跑进 Python 断言失败
if grep -F -q 'title = "检查更新"' "${ABOUT}"; then
  python3 - "${ABOUT}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()

def find_listrow_block(text, title):
    key = 'title = "' + title + '"'
    idx = text.find(key)
    assert idx != -1, f"[48v2] AboutScreen 无标题 {title}"
    start = text.rfind("ListRow(", 0, idx)
    assert start != -1, f"[48v2] AboutScreen 找不到 {title} 的 ListRow("
    paren = text.find("(", start)
    depth = 1
    i = paren + 1
    while i < len(text) and depth > 0:
        c = text[i]
        if c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
        i += 1
    assert depth == 0, f"[48v2] AboutScreen {title} 括号不平衡"
    end = i
    while end < len(text) and text[end] in " \t":
        end += 1
    if end < len(text) and text[end] == "\n":
        end += 1
    return start, end

# 删 3 行
for title in ["检查更新", "问题反馈", "Telegram 群组"]:
    st, en = find_listrow_block(s, title)
    s = s[:st] + s[en:]
# 删扫码访问段（LinksCard 项，单行）
links_key = 'item(key = "links", contentType = "linksCard") { LinksCard(openUri) }'
assert s.count(links_key) == 1, "[48v2] AboutScreen links 项出现次数 != 1"
s = s.replace(links_key + "\n", "")
# 剩余 6 行重编号（count 9→6）
reindex = [
    ("GitHub 镜像源", 2, 0),
    ("隐私说明", 3, 1),
    ("开源许可", 4, 2),
    ("项目主页", 5, 3),
    ("复制诊断信息", 7, 4),
    ("导出日志文件", 8, 5),
]
for title, old_idx, new_idx in reindex:
    st, en = find_listrow_block(s, title)
    block = s[st:en]
    old_index = f"index = {old_idx},"
    assert block.count(old_index) == 1, f"[48v2] AboutScreen {title} index {old_idx} 在块内出现次数 != 1"
    block = block.replace(old_index, f"index = {new_idx},")
    assert block.count("count = 9,") == 1, f"[48v2] AboutScreen {title} count 9 在块内出现次数 != 1"
    block = block.replace("count = 9,", "count = 6,")
    s = s[:st] + block + s[en:]
# 更新卡片改成移植说明静态卡片：调用点去条件化常显，新增 TransplantCard
# （注意：锚点必须含 UpdateCard 上方的 KDoc/@OptIn/@Composable 三行——2026-11-27
#  首推红的根因：只锚函数签名行，卡片插进了 @Composable 与函数签名之间，
#  致 TransplantCard 叠了两个 @Composable（"not repeatable"），UpdateCard 反而
#  丢了 @Composable，级联 6 错；只含 @OptIn/@Composable 时 KDoc 会错挂到新卡片上。）
old_call = (
    '        if (showCard && info != null) {\n'
    '            item(key = "update", contentType = "updateCard") {\n'
    '                UpdateCard(update, actions, progress)\n'
    '            }\n'
    '        }\n'
)
assert s.count(old_call) == 1, "[48v2] AboutScreen 更新卡片调用点出现次数 != 1"
new_call = (
    '        item(key = "update", contentType = "updateCard") {\n'
    '            TransplantCard()\n'
    '        }\n'
)
s = s.replace(old_call, new_call)
anchor = "/** 新版本卡片：更新说明、下载进度、校验和安装都在这里；下载和安装自动进行，系统对话框确认无法省略。 */\n@OptIn(ExperimentalLayoutApi::class)\n@Composable\nprivate fun UpdateCard(update: UpdateUiState, actions: MusicActions, progress: () -> Float) {"
assert s.count(anchor) == 1, "[48v2] AboutScreen UpdateCard 锚点（含 KDoc/@OptIn/@Composable）出现次数 != 1"
card = '''/** [48v2] 移植说明静态卡片：更新已关闭，此卡不再显示更新内容；文案用户 19:58 定稿。 */
@Composable
private fun TransplantCard() {
    val scheme = MaterialTheme.colorScheme
    val content = scheme.onTertiaryContainer
    Column(
        Modifier
            .fillMaxWidth()
            .padding(top = 8.dp)
            .clip(RoundedCornerShape(28.dp))
            .background(scheme.tertiaryContainer)
            .padding(20.dp),
    ) {
        Text("移植说明", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.ExtraBold, color = content)
        Text(
            "myMusic @ 1c14ca28 · 植入 my.apk",
            style = MaterialTheme.typography.bodyMedium,
            color = content.copy(alpha = 0.85f),
        )
        Column(Modifier.padding(top = 8.dp), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text("· 本页 myMusic 由 AVBox 主体植入（源码 mytv-android/myMusic @ 1c14ca28），与原有音乐专区并存，互不影响。", style = MaterialTheme.typography.bodyMedium, color = content)
            Text("· 本版不跟随上游自动更新；正版须去项目主页。", style = MaterialTheme.typography.bodyMedium, color = content)
            Text("· 上方版本号 1.2.3-alpha001（构建 35）是宿主 AVBox 的版本，不是 myMusic 的版本。", style = MaterialTheme.typography.bodyMedium, color = content)
            Text("· AGPL-3.0 开源。", style = MaterialTheme.typography.bodyMedium, color = content)
        }
    }
}

'''
s = s.replace(anchor, card + anchor)
open(path, "w", encoding="utf-8").write(s)
print("[48v2] AboutScreen 已隐藏检查更新/问题反馈/Telegram群组/扫码访问，剩余 6 行已重编号，更新卡片已改移植说明")
PYEOF
else
  info "AboutScreen.kt 无检查更新行，跳过"
fi
MVM="app/src/main/java/com/github/mytv/music/ui/MusicViewModel.kt"
if grep -F -q "[48v2] 更新已关闭" "${MVM}"; then
  info "MusicViewModel 更新检查已关闭，跳过"
else
  python3 - "${MVM}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = (
    "    private fun checkUpdatesInBackground() {\n"
    "        lastUpdateAttemptAt = SystemClock.elapsedRealtime()\n"
    "        viewModelScope.launch {\n"
    "            app.update.check(manual = false)\n"
    "        }\n"
    "    }\n"
)
assert s.count(old) == 1, "[48v2] MusicViewModel checkUpdatesInBackground 出现次数 != 1"
new = (
    "    private fun checkUpdatesInBackground() {\n"
    "        // [48v2] 更新已关闭：不再自动检查更新\n"
    "    }\n"
)
s = s.replace(old, new)
open(path, "w", encoding="utf-8").write(s)
print("[48v2] MusicViewModel 自动更新检查已关闭")
PYEOF
fi

# 3g. TransplantCard 版本号改动态读取（2026-11-27 用户定“改”）
#     （3f 的卡片里版本号是写死的“1.2.3-alpha001”，而宿主实际已是 alpha002，
#     对不上。改法：TransplantCard 签名加 versionName/versionCode 两个参数，
#     第三句用 $versionName/$versionCode 插值，调用点传
#     update.currentVersionName.ifBlank { "1.0" } 与 update.currentVersionCode，
#     与页眉副标题同一来源；以后宿主再升版，卡片自己跟着变。）
ABOUT="app/src/main/java/com/github/mytv/music/ui/settings/AboutScreen.kt"
if grep -F -q "private fun TransplantCard(versionName" "${ABOUT}"; then
  info "TransplantCard 版本号已动态，跳过"
else
  python3 - "${ABOUT}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old_sig = "private fun TransplantCard() {"
assert s.count(old_sig) == 1, "[48v3] TransplantCard 签名出现次数 != 1"
s = s.replace(old_sig, "private fun TransplantCard(versionName: String, versionCode: Long) {")
old_line = 'Text("· 上方版本号 1.2.3-alpha001（构建 35）是宿主 AVBox 的版本，不是 myMusic 的版本。", style = MaterialTheme.typography.bodyMedium, color = content)'
assert s.count(old_line) == 1, "[48v3] TransplantCard 版本行出现次数 != 1"
new_line = 'Text("· 上方版本号 $versionName（构建 $versionCode）是宿主 AVBox 的版本，不是 myMusic 的版本。", style = MaterialTheme.typography.bodyMedium, color = content)'
s = s.replace(old_line, new_line)
old_call = "            TransplantCard()"
assert s.count(old_call) == 1, "[48v3] TransplantCard 调用点出现次数 != 1"
new_call = '            TransplantCard(update.currentVersionName.ifBlank { "1.0" }, update.currentVersionCode)'
s = s.replace(old_call, new_call)
open(path, "w", encoding="utf-8").write(s)
print("[48v3] TransplantCard 版本号已改动态读取")
PYEOF
fi

# 3h. 黑胶挂件移植（2026-11-27 用户定“把迷你播放条改成音乐专区旋转黑胶”）
#     （32 v124-v134 最终态 → myMusic PhoneBottomBar.kt：废长条 MiniPlayer，
#      只剩 48dp 可拖动旋转黑胶 + 液态控制台；状态走 MusicUiState/actions.transport，
#      不引 LxPlayerManager；颜色走 MaterialTheme.colorScheme，不写死 Hex；
#      图标用 myMusic 现成 PlayPauseButton + Material SkipPrevious/SkipNext/Close，
#      不抄 32 的手搓 Canvas 图标——myMusic 已有带按压动画的 PlayPauseButton 且全 App
#      都用 Material 图标，手搓是 32 为“禁 Unicode、100% tint”立的特例，此处不适用；
#      三态同 32：点 X 隐藏至下一首、切歌关控制台、无歌隐藏；控制台 Box 内居中（v130，
#      不用 Popup）、吸附用 positionInRoot 相减（v131/v132）、封面点按进播放页（v133）。
#      注意：PhoneBottomBar 根改全尺寸 Box——父级 AnimatedVisibility 为 wrap content，
#      全尺寸根会撑满内容区，导航栏贴底，黑胶宿主覆满整层；covered 时整层随之隐藏。
#      MiniPlayer 的 sharedNowPlayingCover 共享元素随之废弃（黑胶/控制台不参与共享过渡，
#      播放页正常打开、无动画而已）；phoneOverlayHeight 去掉迷你条 64dp（黑胶悬浮不占位）。）
PBB="app/src/main/java/com/github/mytv/music/ui/adaptive/PhoneBottomBar.kt"
if grep -F -q "[48v4]" "${PBB}"; then
  info "黑胶挂件已移植，跳过"
else
  python3 - "${PBB}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()

def rep(old, new, tag, cnt=1):
    global s
    assert s.count(old) == cnt, "[48v4] 锚点: " + tag + " 数=" + str(s.count(old))
    s = s.replace(old, new, cnt)

# 1) imports：加黑胶要的（锚 import border 行，整行匹配）
rep("import androidx.compose.foundation.border",
"""import androidx.compose.foundation.border
import androidx.compose.animation.core.Animatable // [48v4]
import androidx.compose.animation.core.LinearEasing // [48v4]
import androidx.compose.animation.core.animateOffsetAsState // [48v4]
import androidx.compose.animation.core.tween // [48v4]
import androidx.compose.foundation.BorderStroke // [48v4]
import androidx.compose.foundation.clickable // [48v4]
import androidx.compose.foundation.gestures.detectDragGestures // [48v4]
import androidx.compose.foundation.interaction.MutableInteractionSource // [48v4]
import androidx.compose.foundation.layout.BoxWithConstraints // [48v4]
import androidx.compose.foundation.layout.Spacer // [48v4]
import androidx.compose.foundation.layout.aspectRatio // [48v4]
import androidx.compose.foundation.shape.CircleShape // [48v4]
import androidx.compose.material.icons.filled.Close // [48v4]
import androidx.compose.material.icons.filled.SkipPrevious // [48v4]
import androidx.compose.material3.Surface // [48v4]
import androidx.compose.runtime.LaunchedEffect // [48v4]
import androidx.compose.runtime.mutableStateOf // [48v4]
import androidx.compose.runtime.setValue // [48v4]
import androidx.compose.ui.graphics.graphicsLayer // [48v4]
import androidx.compose.ui.layout.onGloballyPositioned // [48v4]
import androidx.compose.ui.layout.positionInRoot // [48v4]
import androidx.compose.ui.platform.LocalConfiguration // [48v4]
import androidx.compose.ui.zIndex // [48v4]
import com.github.mytv.music.data.Song // [48v4]
import com.github.mytv.music.ui.CoverBox // [48v4]""",
    "黑胶 imports")

# 2) imports：删迷你条独占的（逐行整行匹配，未用 import 只报 warning，但随函数一并清）
for line, tag in [
    ("import androidx.compose.ui.semantics.clearAndSetSemantics\n", "clearAndSetSemantics"),
    ("import androidx.compose.animation.slideInVertically\n", "slideInVertically"),
    ("import androidx.compose.animation.slideOutVertically\n", "slideOutVertically"),
    ("import androidx.compose.foundation.ExperimentalFoundationApi\n", "ExperimentalFoundationApi"),
    ("import androidx.compose.foundation.combinedClickable\n", "combinedClickable"),
    ("import androidx.compose.foundation.gestures.detectHorizontalDragGestures\n", "detectHorizontalDragGestures"),
    ("import androidx.compose.foundation.gestures.detectVerticalDragGestures\n", "detectVerticalDragGestures"),
    ("import androidx.compose.material.icons.filled.MyLocation\n", "MyLocation"),
    ("import androidx.compose.runtime.rememberUpdatedState\n", "rememberUpdatedState"),
    ("import androidx.compose.ui.draw.drawBehind\n", "drawBehind"),
    ("import androidx.compose.ui.geometry.Size\n", "Size"),
    ("import androidx.compose.ui.semantics.CustomAccessibilityAction\n", "CustomAccessibilityAction"),
    ("import androidx.compose.ui.semantics.contentDescription\n", "contentDescription"),
    ("import androidx.compose.ui.semantics.customActions\n", "customActions"),
    ("import androidx.compose.ui.semantics.semantics\n", "semantics"),
    ("import androidx.compose.ui.text.font.FontWeight\n", "FontWeight"),
    ("import com.github.mytv.music.data.MiniPlayerTarget\n", "MiniPlayerTarget"),
    ("import com.github.mytv.music.ui.openLabel\n", "openLabel"),
    ("import com.github.mytv.music.ui.components.PlayButtonSize\n", "PlayButtonSize"),
    ("import com.github.mytv.music.ui.components.rememberSettlingOffsetState\n", "rememberSettlingOffsetState"),
    ("import com.github.mytv.music.ui.components.sharedNowPlayingCover\n", "sharedNowPlayingCover"),
    ("import kotlin.math.abs\n", "abs"),
]:
    if s.count(line) == 1:
        s = s.replace(line, "")

# 3) 常量：MiniHeight/MiniGap 随迷你条废弃（只在本文件用）
rep("private val MiniHeight = 64.dp\nprivate val MiniGap = 8.dp\n", "", "删 MiniHeight/MiniGap")

# 4) phoneOverlayHeight：迷你条 64dp 去掉（黑胶悬浮不占位）
rep(""" * 浮层总高度（不含系统导航栏），列表底部要让出这么多。
 * 有歌在播时是迷你播放器 + 短导航栏；没歌在播时只有浮动导航条，它离底边还有 16dp。
 */
fun phoneOverlayHeight(hasMini: Boolean): Dp =
    if (hasMini) NavBarHeight + MiniHeight + MiniGap * 2 else NavBarHeight + FloatingMargin""",
""" * 浮层总高度（不含系统导航栏），列表底部要让出这么多。
 * [48v4] 长条迷你播放器已废，黑胶悬浮不占位：有歌时只剩短导航栏；
 * 没歌时只有浮动导航条，它离底边还有 16dp。
 */
fun phoneOverlayHeight(hasMini: Boolean): Dp =
    if (hasMini) NavBarHeight else NavBarHeight + FloatingMargin""",
    "phoneOverlayHeight 去迷你条高度")

# 5) PhoneBottomBar 体：Column + 迷你条 AnimatedVisibility → 全尺寸 Box + 黑胶宿主 + 贴底导航栏
rep("""    Column(modifier.fillMaxWidth()) {
        AnimatedContent(targetState = selection != null, label = "miniOrSelection") { selecting ->
            val content = selection
            if (selecting && content != null) {
                SelectionActionDock(content, Modifier.padding(horizontal = 12.dp, vertical = MiniGap))
            } else if (state.current != null) {
                MiniPlayer(state, position, actions, onOpenQueue, Modifier.padding(horizontal = 12.dp, vertical = MiniGap))
            }
        }
""",
"""    // [48v4] 黑胶挂件要全屏浮层：根改全尺寸 Box，导航栏贴底，黑胶宿主覆满整层
    Box(modifier.fillMaxSize()) {
        VinylHost(state, position, actions, Modifier.fillMaxSize())
        Column(Modifier.align(Alignment.BottomCenter).fillMaxWidth()) {
        AnimatedContent(targetState = selection != null, label = "miniOrSelection") { selecting ->
            val content = selection
            if (selecting && content != null) {
                SelectionActionDock(content, Modifier.padding(horizontal = 12.dp, vertical = 8.dp))
            }
        }
""",
    "PhoneBottomBar 根改 Box + 黑胶宿主")

# 6) PhoneBottomBar 尾：补内层 Column 的闭合（锚点含浮动导航条 KDoc，整行匹配）
rep("""        }
    }
}

/** 浮动导航条一项的宽""",
"""        }
        }
    }
}

/** 浮动导航条一项的宽""",
    "PhoneBottomBar 尾补闭合")

# 6b) 缩进修正：第 5 步只换了头，内层 Column 里的 if/导航栏仍是旧缩进（少 4 空格，
#     编译不报错但难读）。按花括号配对找到内层 Column 的起止，把中间行统一 +4 空格。
col_open = "        Column(Modifier.align(Alignment.BottomCenter).fillMaxWidth()) {"
assert s.count(col_open) == 1, "[48v4] 内层 Column 锚点数=" + str(s.count(col_open))
lines = s.split("\n")
ci = next(i for i, l in enumerate(lines) if l == col_open)
depth = 0
cj = None
for j in range(ci, len(lines)):
    depth += lines[j].count("{") - lines[j].count("}")
    if j > ci and depth == 0:
        cj = j
        break
assert cj is not None, "[48v4] 内层 Column 闭合未找到"
for k in range(ci + 1, cj):
    if lines[k].strip():
        lines[k] = "    " + lines[k]
s = "\n".join(lines)

# 7) MiniPlayer + miniPlayerProgress（文件尾）整体换黑胶三件套
start_mark = """/**
 * 悬浮胶囊迷你播放器。点按按设置打开播放页或海报墙，左滑下一首、右滑打开来源歌单并定位当前歌曲，
 * 上滑总是展开播放页，长按打开队列；手势都有对应的按钮或读屏自定义操作，读屏用户不需要手势。
 */"""
assert s.count(start_mark) == 1, "[48v4] MiniPlayer 起始锚点数=" + str(s.count(start_mark))
si = s.index(start_mark)
old_tail = s[si:]
assert "fun MiniPlayer(" in old_tail and "miniPlayerProgress" in old_tail, "[48v4] MiniPlayer 范围校验失败"
new_code = '''// [48v4] 黑胶宿主：全屏 BoxWithConstraints + 三态（点 X 隐藏至下一首、切歌关控制台、无歌隐藏，
// 同 32 v124）；控制台 Box 内居中（v130，不用 Popup）；吸附用 positionInRoot 相减（v131/v132）。
@Composable
private fun VinylHost(
    state: MusicUiState,
    position: State<Long>,
    actions: MusicActions,
    modifier: Modifier = Modifier,
) {
    val song = state.current
    val progress = if (song != null && state.duration > 0) (position.value.toFloat() / state.duration.toFloat()).coerceIn(0f, 1f) else 0f
    var vinylDismissed by remember { mutableStateOf(false) }
    var showVinylConsole by remember { mutableStateOf(false) }
    var cardPosInBox by remember { mutableStateOf<Offset?>(null) }
    var boxRootPos by remember { mutableStateOf(Offset.Zero) }
    LaunchedEffect(song?.key) {
        if (song != null) vinylDismissed = false
        if (song == null) showVinylConsole = false
    }
    BoxWithConstraints(
        modifier = modifier.fillMaxSize()
            .onGloballyPositioned { boxRootPos = it.positionInRoot() }
    ) {
        val density = LocalDensity.current
        val maxWpx = with(density) { maxWidth.toPx() }
        val maxHpx = with(density) { maxHeight.toPx() }
        val sizePx = with(density) { 48.dp.toPx() }
        var vinylOffset by remember { mutableStateOf<Offset?>(null) }
        val vinylPos = vinylOffset ?: Offset(
            maxWpx - sizePx - with(density) { 16.dp.toPx() },
            maxHpx - sizePx - with(density) { 80.dp.toPx() }
        )
        var isDragging by remember { mutableStateOf(false) }
        val snapInset = with(density) { 12.dp.toPx() }
        val snapTarget: Offset? = if (showVinylConsole) {
            cardPosInBox?.let { pos ->
                Offset(
                    (pos.x - snapInset).coerceIn(0f, maxWpx - sizePx),
                    (pos.y - snapInset).coerceIn(0f, maxHpx - sizePx)
                )
            }
        } else null
        val animatedPos by animateOffsetAsState(
            targetValue = snapTarget ?: vinylPos,
            animationSpec = tween(durationMillis = 300), label = "vinylSnap"
        )
        val displayPos = if (isDragging) vinylPos else animatedPos
        if (showVinylConsole) {
            Box(
                modifier = Modifier.fillMaxSize()
                    .clickable(
                        indication = null,
                        interactionSource = remember { MutableInteractionSource() }
                    ) { showVinylConsole = false }
            )
        }
        AnimatedVisibility(
            visible = showVinylConsole,
            enter = fadeIn(tween(200)),
            exit = fadeOut(tween(200)),
            modifier = Modifier.align(Alignment.Center)
                .onGloballyPositioned { cardPosInBox = it.positionInRoot() - boxRootPos }
        ) {
            if (song != null) {
                VinylConsole(
                    song = song,
                    isPlaying = state.playing,
                    progress = progress,
                    onPrev = { actions.transport("previous") },
                    onNext = { actions.transport("next") },
                    onTogglePlay = { actions.transport("play") },
                    onClose = {
                        showVinylConsole = false
                        vinylDismissed = true
                        if (state.playing) actions.transport("play")
                    },
                    onCoverClick = {
                        showVinylConsole = false
                        actions.openPlayer()
                    },
                )
            }
        }
        if (song != null && !vinylDismissed) {
            VinylWidget(
                song = song,
                isPlaying = state.playing,
                modifier = Modifier
                    .align(Alignment.TopStart)
                    .offset { IntOffset(displayPos.x.roundToInt(), displayPos.y.roundToInt()) }
                    .zIndex(1f)
                    .pointerInput(Unit) {
                        detectDragGestures(
                            onDragStart = { isDragging = true; showVinylConsole = false },
                            onDrag = { change, dragAmount ->
                                change.consume()
                                vinylOffset = Offset(
                                    (vinylPos.x + dragAmount.x).coerceIn(0f, maxWpx - sizePx),
                                    (vinylPos.y + dragAmount.y).coerceIn(0f, maxHpx - sizePx)
                                )
                            },
                            onDragEnd = { isDragging = false }
                        )
                    },
                onClick = { showVinylConsole = true }
            )
        }
    }
}

// [48v4] 悬浮黑胶挂件：48dp 圆形封面 + 匀速旋转（Animatable，暂停留角）
@Composable
private fun VinylWidget(
    song: Song,
    isPlaying: Boolean,
    modifier: Modifier = Modifier,
    onClick: () -> Unit,
) {
    val rotation = remember { Animatable(0f) }
    LaunchedEffect(isPlaying) {
        if (isPlaying) {
            while (true) {
                rotation.animateTo(
                    rotation.value + 360f,
                    tween(durationMillis = 15000, easing = LinearEasing)
                )
            }
        }
    }
    Box(
        modifier = modifier
            .size(48.dp)
            .clip(CircleShape)
            .border(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.25f), CircleShape)
            .background(MaterialTheme.colorScheme.surfaceContainer)
            .clickable(onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        Cover(
            url = song.cover,
            key = song.title,
            size = 48.dp,
            modifier = Modifier.graphicsLayer { rotationZ = rotation.value },
            shape = CircleShape,
        )
    }
}

// [48v4] 液态控制台：surfaceContainer 0.85 + extraLarge + 描边 + shadow 16；
// 顶行“正在播放”+ X，封面 0.7f 居中可点进播放页，进度条紧贴封面，底行上一首/播放/下一曲 40/56/40 对称。
@Composable
private fun VinylConsole(
    song: Song,
    isPlaying: Boolean,
    progress: Float,
    onPrev: () -> Unit,
    onNext: () -> Unit,
    onTogglePlay: () -> Unit,
    onClose: () -> Unit,
    onCoverClick: () -> Unit,
) {
    val screenW = LocalConfiguration.current.screenWidthDp.dp
    val cardW = screenW - 72.dp
    Surface(
        modifier = Modifier.width(cardW).shadow(16.dp, MaterialTheme.shapes.extraLarge),
        shape = MaterialTheme.shapes.extraLarge,
        color = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.85f),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.25f))
    ) {
        Column(modifier = Modifier.padding(horizontal = 16.dp, vertical = 20.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "正在播放",
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                IconButton(onClick = onClose, modifier = Modifier.size(40.dp)) {
                    Icon(Icons.Filled.Close, "关闭", tint = MaterialTheme.colorScheme.onSurface)
                }
            }
            Spacer(modifier = Modifier.height(12.dp))
            CoverBox(
                url = song.cover,
                key = song.title,
                modifier = Modifier.fillMaxWidth(0.7f).align(Alignment.CenterHorizontally).aspectRatio(1f).clickable(onClick = onCoverClick),
                shape = RoundedCornerShape(16.dp),
            )
            Spacer(modifier = Modifier.height(8.dp))
            Box(modifier = Modifier.fillMaxWidth().height(2.dp).background(MaterialTheme.colorScheme.outlineVariant)) {
                Box(
                    modifier = Modifier.fillMaxWidth(progress.coerceIn(0f, 1f)).height(2.dp)
                        .background(MaterialTheme.colorScheme.primary)
                )
            }
            Spacer(modifier = Modifier.height(16.dp))
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceEvenly,
                verticalAlignment = Alignment.CenterVertically
            ) {
                IconButton(onClick = onPrev, modifier = Modifier.size(40.dp)) {
                    Icon(Icons.Filled.SkipPrevious, "上一首", tint = MaterialTheme.colorScheme.onSurface)
                }
                PlayPauseButton(isPlaying, onTogglePlay)
                IconButton(onClick = onNext, modifier = Modifier.size(40.dp)) {
                    Icon(Icons.Filled.SkipNext, "下一首", tint = MaterialTheme.colorScheme.onSurface)
                }
            }
        }
    }
}
'''
s = s[:si] + new_code
# 括号平衡校验
assert s.count("(") == s.count(")"), "[48v4] 括号不平衡 ( " + str(s.count("(")) + "/" + str(s.count(")")) + ")"
assert s.count("{") == s.count("}"), "[48v4] 花括号不平衡 { " + str(s.count("{")) + "/" + str(s.count("}")) + "}"
open(path, "w", encoding="utf-8").write(s)
print("[48v4] 黑胶挂件已移植：MiniPlayer 已废，VinylHost/VinylWidget/VinylConsole 已接")
PYEOF
fi

# 3i. 液态控制台显示歌名/歌手（2026-11-27 用户定“显示歌名”）
#     （3h 的控制台只有“正在播放”+ 封面，不显示歌名/歌手。改法：在封面与进度条之间
#     加两行居中文字：歌名 titleMedium SemiBold、歌手 bodyMedium onSurfaceVariant，
#     各单行省略；song 已是 VinylConsole 入参（song: Song），直接取 song.title/song.artist。）
PBAR="app/src/main/java/com/github/mytv/music/ui/adaptive/PhoneBottomBar.kt"
if grep -F -q "text = song.title" "${PBAR}"; then
  info "控制台已显示歌名，跳过"
else
  python3 - "${PBAR}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = (
    "            Spacer(modifier = Modifier.height(8.dp))\n"
    "            Box(modifier = Modifier.fillMaxWidth().height(2.dp).background(MaterialTheme.colorScheme.outlineVariant)) {"
)
assert s.count(old) == 1, "[48v5] 控制台封面-进度锚点出现次数 != 1"
new = (
    "            Spacer(modifier = Modifier.height(12.dp))\n"
    "            Text(\n"
    "                text = song.title,\n"
    "                style = MaterialTheme.typography.titleMedium,\n"
    "                fontWeight = FontWeight.SemiBold,\n"
    "                color = MaterialTheme.colorScheme.onSurface,\n"
    "                maxLines = 1,\n"
    "                overflow = TextOverflow.Ellipsis,\n"
    "                textAlign = TextAlign.Center,\n"
    "                modifier = Modifier.fillMaxWidth(),\n"
    "            )\n"
    "            Text(\n"
    "                text = song.artist,\n"
    "                style = MaterialTheme.typography.bodyMedium,\n"
    "                color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
    "                maxLines = 1,\n"
    "                overflow = TextOverflow.Ellipsis,\n"
    "                textAlign = TextAlign.Center,\n"
    "                modifier = Modifier.fillMaxWidth(),\n"
    "            )\n"
    "            Spacer(modifier = Modifier.height(8.dp))\n"
    "            Box(modifier = Modifier.fillMaxWidth().height(2.dp).background(MaterialTheme.colorScheme.outlineVariant)) {"
)
s = s.replace(old, new)
open(path, "w", encoding="utf-8").write(s)
print("[48v5] 控制台已显示歌名/歌手")
PYEOF
fi

# 3j. 控制台封面点击跟随“点按迷你播放器打开”设置（2026-11-27 用户问“迷你播放器和这些没通吗”）
#     （3h 的 onCoverClick 写死 actions.openPlayer()，绕过了 miniPlayerTarget 设置；
#     用户选了海报墙，点封面仍进播放页。改法：改调 actions.openNowPlaying()，
#     它按设置分流（Player→openPlayer，PosterWall→openPosterWall），与原 MiniPlayer
#     点按行为一致；上滑黑胶仍直通播放页，不动。）
PBAR="app/src/main/java/com/github/mytv/music/ui/adaptive/PhoneBottomBar.kt"
if grep -F -q "actions.openNowPlaying()" "${PBAR}"; then
  info "控制台封面点击已跟随设置，跳过"
else
  python3 - "${PBAR}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = (
    "                    onCoverClick = {\n"
    "                        showVinylConsole = false\n"
    "                        actions.openPlayer()\n"
    "                    },"
)
assert s.count(old) == 1, "[48v6] onCoverClick 锚点出现次数 != 1"
new = (
    "                    onCoverClick = {\n"
    "                        showVinylConsole = false\n"
    "                        actions.openNowPlaying()\n"
    "                    },"
)
s = s.replace(old, new)
open(path, "w", encoding="utf-8").write(s)
print("[48v6] 控制台封面点击已跟随“点按迷你播放器打开”设置")
PYEOF
fi

# 3k. 车载蓝牙歌词默认开（2026-11-27 用户定“借”）
#     （实测：v89 已有完整机制——MusicViewModel.syncNotificationLyrics 每 100ms 进度 tick
#     取当前歌词行，setMediaArtist 用 player.replaceMediaItem 只换 artist（歌名/专辑/封面
#     不动、HLS/DASH 跳过、切歌与无歌词时恢复真歌手），唯一缺口是开关 notificationLyrics
#     默认 false。改法：三处默认值 false→true（AppStore DataStore 读默认、AppStore
#     Settings 数据类默认、MusicViewModel UI state 默认），注释“默认关”→“默认开”；
#     设置页开关保留，用户可手动关；已明确关过的用户 DataStore 存 false，不受默认值影响。）
STORE="app/src/main/java/com/github/mytv/music/data/AppStore.kt"
if grep -F -q "notificationLyricsMode: NotificationLyricsMode = NotificationLyricsMode.ReplaceTitle" "${STORE}"; then
  info "通知歌词默认已开，跳过"
else
  python3 - "${STORE}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old1 = "        legacyEnabled == true -> NotificationLyricsMode.ReplaceArtist\n        else -> NotificationLyricsMode.Off"
assert s.count(old1) == 1, "[48v7] resolveNotificationLyricsMode 锚点出现次数 != 1"
s = s.replace(old1, "        legacyEnabled == true -> NotificationLyricsMode.ReplaceTitle\n        legacyEnabled == false -> NotificationLyricsMode.Off\n        else -> NotificationLyricsMode.ReplaceTitle")
old2 = "    val notificationLyricsMode: NotificationLyricsMode = NotificationLyricsMode.Off,"
assert s.count(old2) == 1, "[48v7] AppStore 数据类默认锚点出现次数 != 1"
s = s.replace(old2, "    val notificationLyricsMode: NotificationLyricsMode = NotificationLyricsMode.ReplaceTitle,")
open(path, "w", encoding="utf-8").write(s)
print("[48v7] AppStore 通知歌词默认已开（ReplaceTitle）")
PYEOF
fi
MVM="app/src/main/java/com/github/mytv/music/ui/MusicViewModel.kt"
if grep -F -q "val notificationLyricsMode: NotificationLyricsMode = NotificationLyricsMode.ReplaceTitle" "${MVM}"; then
  info "MusicViewModel 通知歌词默认已开，跳过"
else
  python3 - "${MVM}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = "    val notificationLyricsMode: NotificationLyricsMode = NotificationLyricsMode.Off,"
assert s.count(old) == 1, "[48v7] MusicViewModel UI state 默认锚点出现次数 != 1"
s = s.replace(old, "    val notificationLyricsMode: NotificationLyricsMode = NotificationLyricsMode.ReplaceTitle,")
open(path, "w", encoding="utf-8").write(s)
print("[48v7] MusicViewModel 通知歌词默认已开（ReplaceTitle）")
PYEOF
fi

# 3l. 补控制台歌名/歌手缺失的两个 import（2026-11-27 23:29 构建红根因）
#     （3h 删 import 列表里删了 FontWeight（旧长条在用）；3i 加了 fontWeight =
#     FontWeight.SemiBold 与 textAlign = TextAlign.Center 却没补 import；v89 原文件
#     本来就没有 TextAlign import。CI 报错 PhoneBottomBar.kt:391 FontWeight、
#     :395/:404 TextAlign 未解析。补两行 import 即可。）
PBAR="app/src/main/java/com/github/mytv/music/ui/adaptive/PhoneBottomBar.kt"
if grep -F -q "import androidx.compose.ui.text.style.TextAlign" "${PBAR}" && grep -F -q "import androidx.compose.ui.text.font.FontWeight" "${PBAR}"; then
  info "控制台歌名 import 已补，跳过"
else
  python3 - "${PBAR}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = "import androidx.compose.ui.text.style.TextOverflow\n"
assert s.count(old) == 1, "[48v8] TextOverflow import 锚点出现次数 != 1"
assert "import androidx.compose.ui.text.TextAlign" not in s, "[48v8] TextAlign import 已存在"
assert "import androidx.compose.ui.text.font.FontWeight" not in s, "[48v8] FontWeight import 已存在"
new = (
    "import androidx.compose.ui.text.TextAlign\n"
    "import androidx.compose.ui.text.font.FontWeight\n"
    + old
)
s = s.replace(old, new)
open(path, "w", encoding="utf-8").write(s)
print("[48v8] 已补 FontWeight / TextAlign import")
PYEOF
fi

# 3m. 纠正 3l 补错的 TextAlign import 包名（2026-11-27 23:55 构建红根因）
#     （3l 把 TextAlign 写成 androidx.compose.ui.text.TextAlign，该包不存在——
#     TextAlign 在 androidx.compose.ui.text.style，与 TextOverflow 同包；
#     v89 源码 5 处均为 style.TextAlign。FontWeight 的包写对了，已解析。
#     本步只改这一行 import，不动其他。）
PBAR="app/src/main/java/com/github/mytv/music/ui/adaptive/PhoneBottomBar.kt"
if grep -F -q "import androidx.compose.ui.text.style.TextAlign" "${PBAR}"; then
  info "TextAlign import 包名已纠正，跳过"
else
  python3 - "${PBAR}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = "import androidx.compose.ui.text.TextAlign\n"
assert s.count(old) == 1, "[48v9] 错包名 TextAlign import 锚点出现次数 != 1"
assert "import androidx.compose.ui.text.style.TextAlign" not in s, "[48v9] 正确包名 TextAlign import 已存在"
new = "import androidx.compose.ui.text.style.TextAlign\n"
s = s.replace(old, new)
open(path, "w", encoding="utf-8").write(s)
print("[48v9] TextAlign import 包名已纠正为 style")
PYEOF
fi

# 3n. 音乐专区 tab 默认隐藏、myMusic tab 改名“音乐”（2026-11-28 用户定）
#     （方案说明：不删 MUSIC 枚举/分支。05 已实现 visibleTabs 过滤
#     （insert_music_filter.py：pagerState、tabLabels、GlassTabItem、forEachIndexed、
#     when 分发、NavMetrics 六处统一走 visibleTabs，AppTab.entries 只剩定义里一处），
#     过滤条件是 it != AppTab.MUSIC || !navMusicHidden——删 MUSIC 枚举会把这行
#     编译弄红，且 pager/tab/内容下标同步全靠它。本步只把 navMusicHidden 的默认
#     从 false 翻成 true（KVKeySpec 注册默认＋UiSettingsState KV.get 默认两处），
#     音乐专区代码与数据一字不动，设置页“导航栏隐藏音乐”开关仍可手动改回来。
#     tab_mymusic 改名在第 5 节 [48v2] 的 sed 里改（myMusic→音乐），本步不碰。）
USS="app/src/main/java/com/github/avbox/osc/ui/settings/UiSettingsState.kt"
KKS="app/src/main/java/com/github/avbox/osc/util/kv/KVKeySpec.kt"
if grep -F -q "register(KVKeys.NAV_MUSIC_HIDDEN, true)" "${KKS}" && grep -F -q "navMusicHidden = KV.get(KVKeys.NAV_MUSIC_HIDDEN, true)" "${USS}"; then
  info "音乐专区 tab 默认已隐藏，跳过"
else
  python3 - "${KKS}" "${USS}" <<'PYEOF'
import sys
kks_path, uss_path = sys.argv[1], sys.argv[2]
# KVKeySpec：注册默认 false→true
c = open(kks_path, encoding="utf-8").read()
old = "register(KVKeys.NAV_MUSIC_HIDDEN, false)"
assert c.count(old) == 1, "[48v10] KVKeySpec NAV_MUSIC_HIDDEN 注册锚点出现次数 != 1"
c = c.replace(old, "register(KVKeys.NAV_MUSIC_HIDDEN, true)")
open(kks_path, "w", encoding="utf-8").write(c)
print("[48v10] KVKeySpec NAV_MUSIC_HIDDEN 默认已改 true")
# UiSettingsState：KV.get 默认 false→true
c = open(uss_path, encoding="utf-8").read()
old = "navMusicHidden = KV.get(KVKeys.NAV_MUSIC_HIDDEN, false),"
assert c.count(old) == 1, "[48v10] UiSettingsState navMusicHidden KV.get 锚点出现次数 != 1"
c = c.replace(old, "navMusicHidden = KV.get(KVKeys.NAV_MUSIC_HIDDEN, true),")
open(uss_path, "w", encoding="utf-8").write(c)
print("[48v10] UiSettingsState navMusicHidden 默认已改 true")
PYEOF
fi

# 3o. 自定义背景搬进 myMusic（2026-11-28 用户定“把音乐专区自定义背景放到这里面”）
#     （音乐专区 39 壁纸系统精简版：只搬开关/选图/不透明度/模糊四要素，不搬渐变/
#      文字模式/Scrim/历史/在线库。myMusic 已有 DataStore + Coil + haze +
#      OpenDocument，另起 SharedPreferences 与 Activity 反而风险大。
#      模糊不用 haze：hazeEffect/hazeBlur 只模糊图层背后的内容，壁纸已是最底层、
#      背后无物可糊；改用 Modifier.blur 直接糊图本身（Compose 自带，无新依赖）。
#      注意：Library/Search 两页根部画了不透明 surface（LibraryScreen.kt:404、
#      SearchScreen.kt:428），壁纸在那两页会被盖住；榜单页 surface 带 0.78
#      透明度、壁纸可透出来。想让两页也透出来须另改那两页根背景，本步不动，
#      待用户定夺。仿真只验代码改得对，不验真机显示；编译由 CI 验。）
WP_STORE="app/src/main/java/com/github/mytv/music/data/AppStore.kt"
WP_APPEAR="app/src/main/java/com/github/mytv/music/ui/theme/Appearance.kt"
WP_MVM="app/src/main/java/com/github/mytv/music/ui/MusicViewModel.kt"
WP_NAV="app/src/main/java/com/github/mytv/music/ui/AppNavigation.kt"
WP_SETT="app/src/main/java/com/github/mytv/music/ui/settings/SettingsSubScreens.kt"
if grep -F -q "wallpaperEnabledKey" "${WP_STORE}"; then
  info "AppStore 自定义背景键已加，跳过"
else
  python3 - "${WP_STORE}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """    private val githubMirrorKey = stringPreferencesKey("github_mirror")"""
assert s.count(old) == 1, "[48v11] AppStore githubMirrorKey 锚点出现次数 != 1"
new = """    private val githubMirrorKey = stringPreferencesKey("github_mirror")
    // [48v11] 自定义背景（音乐专区 39 壁纸精简版：只搬开关/图片/不透明度/模糊四项）
    private val wallpaperEnabledKey = booleanPreferencesKey("wallpaper_enabled")
    private val wallpaperUrlKey = stringPreferencesKey("wallpaper_url")
    private val wallpaperOpacityKey = intPreferencesKey("wallpaper_opacity")
    private val wallpaperBlurKey = intPreferencesKey("wallpaper_blur")"""
s = s.replace(old, new)
old = """            lastSeed = values[lastSeedKey] ?: 0,"""
assert s.count(old) == 1, "[48v11] AppStore 读设置 lastSeed 锚点出现次数 != 1"
new = """            lastSeed = values[lastSeedKey] ?: 0,
            wallpaperEnabled = values[wallpaperEnabledKey] ?: false,
            wallpaperUrl = values[wallpaperUrlKey] ?: "",
            wallpaperOpacity = (values[wallpaperOpacityKey] ?: 100).coerceIn(0, 100),
            wallpaperBlur = (values[wallpaperBlurKey] ?: 0).coerceIn(0, 20),"""
s = s.replace(old, new)
old = """    val lastSeed: Int = 0,"""
assert s.count(old) == 1, "[48v11] AppStore 数据类 lastSeed 锚点出现次数 != 1"
new = """    val lastSeed: Int = 0,
    /** 自定义背景：开关、图片 URI（OpenDocument 持久授权）、不透明度 0-100、模糊 0-20。 */
    val wallpaperEnabled: Boolean = false,
    val wallpaperUrl: String = "",
    val wallpaperOpacity: Int = 100,
    val wallpaperBlur: Int = 0,"""
s = s.replace(old, new)
old = """    suspend fun blurMode(value: String) = context.dataStore.edit { it[blurModeKey] = value }"""
assert s.count(old) == 1, "[48v11] AppStore blurMode setter 锚点出现次数 != 1"
new = """    suspend fun blurMode(value: String) = context.dataStore.edit { it[blurModeKey] = value }
    suspend fun wallpaperEnabled(value: Boolean) = context.dataStore.edit { it[wallpaperEnabledKey] = value }
    suspend fun wallpaperUrl(value: String) = context.dataStore.edit { it[wallpaperUrlKey] = value }
    suspend fun wallpaperOpacity(value: Int) = context.dataStore.edit { it[wallpaperOpacityKey] = value.coerceIn(0, 100) }
    suspend fun wallpaperBlur(value: Int) = context.dataStore.edit { it[wallpaperBlurKey] = value.coerceIn(0, 20) }"""
s = s.replace(old, new)
assert s.count("wallpaperEnabledKey") == 3, "[48v11] AppStore wallpaperEnabledKey 出现次数 != 3"
assert s.count("(") == s.count(")"), "[48v11] AppStore 括号不平衡"
assert s.count("{") == s.count("}"), "[48v11] AppStore 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v11] AppStore 自定义背景键/读值/字段/setter 已加")
PYEOF
fi
if grep -F -q "wallpaperEnabled: Boolean = false" "${WP_APPEAR}"; then
  info "Appearance 自定义背景字段已加，跳过"
else
  python3 - "${WP_APPEAR}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """    val lastSeed: Int = 0,"""
assert s.count(old) == 1, "[48v11] Appearance lastSeed 锚点出现次数 != 1"
new = """    val lastSeed: Int = 0,
    // [48v11] 自定义背景（与 AppSettings 同名同默认值，见 toAppearance 映射）
    val wallpaperEnabled: Boolean = false,
    val wallpaperUrl: String = "",
    val wallpaperOpacity: Int = 100,
    val wallpaperBlur: Int = 0,"""
s = s.replace(old, new)
assert s.count("wallpaperEnabled") == 1, "[48v11] Appearance wallpaperEnabled 出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v11] Appearance 括号不平衡"
assert s.count("{") == s.count("}"), "[48v11] Appearance 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v11] Appearance 自定义背景字段已加")
PYEOF
fi
if grep -F -q "setWallpaperEnabled" "${WP_MVM}"; then
  info "MusicViewModel 自定义背景映射/setter 已加，跳过"
else
  python3 - "${WP_MVM}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """    lastSeed = lastSeed,"""
assert s.count(old) == 1, "[48v11] MusicViewModel toAppearance lastSeed 锚点出现次数 != 1"
new = """    lastSeed = lastSeed,
    wallpaperEnabled = wallpaperEnabled,
    wallpaperUrl = wallpaperUrl,
    wallpaperOpacity = wallpaperOpacity,
    wallpaperBlur = wallpaperBlur,"""
s = s.replace(old, new)
old = """    fun setBlurMode(value: BlurMode) = viewModelScope.launch { app.settings.blurMode(value.name) }"""
assert s.count(old) == 1, "[48v11] MusicViewModel setBlurMode 锚点出现次数 != 1"
new = """    fun setBlurMode(value: BlurMode) = viewModelScope.launch { app.settings.blurMode(value.name) }
    // [48v11] 自定义背景 setter（与 setBlurMode 同模式）
    fun setWallpaperEnabled(value: Boolean) = viewModelScope.launch { app.settings.wallpaperEnabled(value) }
    fun setWallpaperUrl(value: String) = viewModelScope.launch { app.settings.wallpaperUrl(value) }
    fun setWallpaperOpacity(value: Int) = viewModelScope.launch { app.settings.wallpaperOpacity(value) }
    fun setWallpaperBlur(value: Int) = viewModelScope.launch { app.settings.wallpaperBlur(value) }"""
s = s.replace(old, new)
assert s.count("setWallpaperEnabled") == 1, "[48v11] MusicViewModel setWallpaperEnabled 出现次数 != 1"
assert s.count("wallpaperEnabled = wallpaperEnabled,") == 1, "[48v11] MusicViewModel toAppearance 映射出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v11] MusicViewModel 括号不平衡"
assert s.count("{") == s.count("}"), "[48v11] MusicViewModel 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v11] MusicViewModel toAppearance 映射与自定义背景 setter 已加")
PYEOF
fi
if grep -F -q "state.appearance.wallpaperEnabled && state.appearance.wallpaperUrl" "${WP_NAV}"; then
  info "AppNavigation 壁纸层已加，跳过"
else
  python3 - "${WP_NAV}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """import androidx.compose.ui.draw.drawBehind"""
assert s.count(old) == 1, "[48v11] AppNavigation drawBehind import 锚点出现次数 != 1"
new = """import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.blur
import androidx.compose.ui.draw.drawBehind"""
s = s.replace(old, new)
old = """import androidx.compose.ui.platform.LocalDensity"""
assert s.count(old) == 1, "[48v11] AppNavigation LocalDensity import 锚点出现次数 != 1"
new = """import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity"""
s = s.replace(old, new)
old = """import com.github.mytv.music.CrashReporter"""
assert s.count(old) == 1, "[48v11] AppNavigation CrashReporter import 锚点出现次数 != 1"
new = """import coil3.compose.AsyncImage
import com.github.mytv.music.CrashReporter"""
s = s.replace(old, new)
old = """        Box(Modifier.fillMaxSize()) {
            // 手机横屏（≥600dp 走平板布局）时导航栏、挖孔在左右两侧，内容不能伸到下面"""
assert s.count(old) == 1, "[48v11] AppNavigation 内容区 Box 锚点出现次数 != 1"
new = """        Box(Modifier.fillMaxSize()) {
            // [48v11] 自定义背景（音乐专区 39 壁纸精简版）：开关+图片走 DataStore，
            // 只在开启且已选图时铺底。模糊不用 haze（haze 只模糊图层背后的内容，
            // 壁纸已是最底层、背后无物可糊），改用 Modifier.blur 直接糊图本身；
            // 不透明度用 alpha；颜色一律不写死，靠图片本身与主题底色。
            if (state.appearance.wallpaperEnabled && state.appearance.wallpaperUrl.isNotBlank()) {
                AsyncImage(
                    model = state.appearance.wallpaperUrl,
                    contentDescription = null,
                    contentScale = ContentScale.Crop,
                    modifier = Modifier.fillMaxSize()
                        .alpha(state.appearance.wallpaperOpacity / 100f)
                        .then(if (state.appearance.wallpaperBlur > 0) Modifier.blur(state.appearance.wallpaperBlur.dp) else Modifier),
                )
            }
            // 手机横屏（≥600dp 走平板布局）时导航栏、挖孔在左右两侧，内容不能伸到下面"""
s = s.replace(old, new)
assert s.count("wallpaperEnabled && state.appearance.wallpaperUrl") == 1, "[48v11] AppNavigation 壁纸层出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v11] AppNavigation 括号不平衡"
assert s.count("{") == s.count("}"), "[48v11] AppNavigation 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v11] AppNavigation 壁纸层已加")
PYEOF
fi
if grep -F -q "WallpaperSettings(" "${WP_SETT}"; then
  info "设置页自定义背景段已加，跳过"
else
  python3 - "${WP_SETT}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
pairs = [
    ("""import android.os.Build""", """import android.content.Intent
import android.os.Build"""),
    ("""import androidx.activity.compose.PredictiveBackHandler""", """import androidx.activity.compose.PredictiveBackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts"""),
    ("""import androidx.compose.material3.OutlinedTextField""", """import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Slider"""),
    ("""import androidx.compose.ui.text.font.FontWeight""", """import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight"""),
    ("""import kotlin.math.abs""", """import kotlin.math.abs
import kotlin.math.roundToInt"""),
]
for old, new in pairs:
    assert s.count(old) == 1, "[48v11] Settings import 锚点出现次数 != 1: " + old
    s = s.replace(old, new)
anchor = """        item(key = "blurNote", contentType = "note") {"""
assert s.count(anchor) == 1, "[48v11] Settings blurNote 锚点出现次数 != 1"
start = s.index(anchor)
depth = 0
i = start
end = -1
while i < len(s):
    c = s[i]
    if c == "{":
        depth += 1
    elif c == "}":
        depth -= 1
        if depth == 0:
            end = i + 1
            break
    i += 1
assert end != -1, "[48v11] Settings blurNote 块闭合未找到"
items = """
        item(key = "wallpaperHead", contentType = "sectionHeader") { SectionLabel("自定义背景") }
        item(key = "wallpaper", contentType = "wallpaperSettings") { WallpaperSettings(state, actions, groupWidth) }"""
s = s[:end] + items + s[end:]
old = """private fun layoutModeHint(mode: LayoutMode): String = when (mode) {"""
assert s.count(old) == 1, "[48v11] Settings layoutModeHint 锚点出现次数 != 1"
comp = """/** [48v11] 自定义背景设置区（音乐专区 39 壁纸精简版）：开关 + 选图 + 不透明度/模糊滑杆。 */
@Composable
private fun WallpaperSettings(
    state: MusicUiState,
    actions: MusicActions,
    modifier: Modifier = Modifier,
) {
    val appearance = state.appearance
    val context = LocalContext.current
    val pickImage = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
        if (uri != null) {
            runCatching { context.contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION) }
            actions.setWallpaperUrl(uri.toString())
        }
    }
    Column(modifier, verticalArrangement = Arrangement.spacedBy(8.dp)) {
        SwitchRow(
            title = "自定义背景",
            checked = appearance.wallpaperEnabled,
            onCheckedChange = { actions.setWallpaperEnabled(it) },
            index = 0,
            count = 1,
            summary = "用自选图片做应用背景，关掉恢复主题底色",
            icon = Icons.Filled.Palette,
        )
        if (appearance.wallpaperEnabled) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                FilledTonalButton(onClick = { pickImage.launch(arrayOf("image/*")) }) { Text("选择图片") }
                if (appearance.wallpaperUrl.isNotBlank()) {
                    TextButton(onClick = { actions.setWallpaperUrl("") }) { Text("清除图片") }
                }
            }
            SettingsNote(if (appearance.wallpaperUrl.isBlank()) "还没有选图片，点“选择图片”从文件里挑一张。" else "已选图片；重启后仍在，换图点“选择图片”。")
            Text(
                text = "不透明度 " + appearance.wallpaperOpacity + "%",
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            Slider(
                value = appearance.wallpaperOpacity / 100f,
                onValueChange = { v ->
                    val pct = (v * 100).roundToInt().coerceIn(0, 100)
                    if (pct != appearance.wallpaperOpacity) actions.setWallpaperOpacity(pct)
                },
                valueRange = 0f..1f,
                steps = 99,
                modifier = Modifier.fillMaxWidth(),
            )
            Text(
                text = "模糊 " + appearance.wallpaperBlur,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            Slider(
                value = appearance.wallpaperBlur / 20f,
                onValueChange = { v ->
                    val blur = (v * 20).roundToInt().coerceIn(0, 20)
                    if (blur != appearance.wallpaperBlur) actions.setWallpaperBlur(blur)
                },
                valueRange = 0f..1f,
                steps = 19,
                modifier = Modifier.fillMaxWidth(),
            )
        }
    }
}

"""
s = s.replace(old, comp + old)
assert s.count("fun WallpaperSettings(") == 1, "[48v11] Settings WallpaperSettings 出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v11] Settings 括号不平衡"
assert s.count("{") == s.count("}"), "[48v11] Settings 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v11] 设置页自定义背景段已加")
PYEOF
fi
# 3o 收尾断言：五文件各一标记在位
grep -F -q "wallpaperEnabledKey" "${WP_STORE}" || die "3o 收尾：AppStore 无 wallpaperEnabledKey"
grep -F -q "wallpaperEnabled: Boolean = false" "${WP_APPEAR}" || die "3o 收尾：Appearance 无 wallpaperEnabled 字段"
grep -F -q "setWallpaperEnabled" "${WP_MVM}" || die "3o 收尾：MusicViewModel 无 setWallpaperEnabled"
grep -F -q "state.appearance.wallpaperEnabled && state.appearance.wallpaperUrl" "${WP_NAV}" || die "3o 收尾：AppNavigation 无壁纸层"
grep -F -q "fun WallpaperSettings(" "${WP_SETT}" || die "3o 收尾：设置页无 WallpaperSettings"
info "[48v11] 自定义背景已搬进 myMusic（3o 完成）"

# 3p. 在线壁纸库搬进 myMusic（2026-11-28 用户定“要”）
#     （音乐专区 39 WallpaperLibraryActivity 移植：搜图神器聚合图池，
#      HOST wallpaper.soutushenqi.com，签名 key 硬编码、无登录无 token 无 cookie，
#      本地随机 device_id，可直接复用。改动点：① 不再是独立 Activity，改为
#      全屏 Dialog，复用 myMusic 现成主题与 ViewModel；② 颜色全走
#      MaterialTheme.colorScheme；③ 点选后走 48v11 的 setWallpaperUrl +
#      setWallpaperEnabled，不另起存储；④ 图片加载用 myMusic 的 Coil 3。
#      模糊与 3o 同理不用 haze。仿真只验代码改得对，不验编译与真机在线拉图。）
WP_LIB="app/src/main/java/com/github/mytv/music/ui/settings/WallpaperLibrary.kt"
if grep -F -q "object WpApi" "${WP_LIB}" 2>/dev/null; then
  info "在线壁纸库已加，跳过"
else
  TMPB64="$(mktemp)"
  printf '%s' 'cGFja2FnZSBjb20ubXl0di5teW11c2ljLnVpLnNldHRpbmdzCgppbXBvcnQgYW5kcm9pZC5jb250' >> "$TMPB64"
  printf '%s' 'ZW50LkNvbnRleHQKaW1wb3J0IGFuZHJvaWQud2lkZ2V0LlRvYXN0CmltcG9ydCBhbmRyb2lkeC5j' >> "$TMPB64"
  printf '%s' 'b21wb3NlLmZvdW5kYXRpb24uYmFja2dyb3VuZAppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5mb3Vu' >> "$TMPB64"
  printf '%s' 'ZGF0aW9uLmNsaWNrYWJsZQppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5mb3VuZGF0aW9uLmxheW91' >> "$TMPB64"
  printf '%s' 'dC5BcnJhbmdlbWVudAppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5mb3VuZGF0aW9uLmxheW91dC5C' >> "$TMPB64"
  printf '%s' 'b3gKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlvbi5sYXlvdXQuQ29sdW1uCmltcG9y' >> "$TMPB64"
  printf '%s' 'dCBhbmRyb2lkeC5jb21wb3NlLmZvdW5kYXRpb24ubGF5b3V0LlBhZGRpbmdWYWx1ZXMKaW1wb3J0' >> "$TMPB64"
  printf '%s' 'IGFuZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlvbi5sYXlvdXQuUm93CmltcG9ydCBhbmRyb2lkeC5j' >> "$TMPB64"
  printf '%s' 'b21wb3NlLmZvdW5kYXRpb24ubGF5b3V0LmFzcGVjdFJhdGlvCmltcG9ydCBhbmRyb2lkeC5jb21w' >> "$TMPB64"
  printf '%s' 'b3NlLmZvdW5kYXRpb24ubGF5b3V0LmZpbGxNYXhTaXplCmltcG9ydCBhbmRyb2lkeC5jb21wb3Nl' >> "$TMPB64"
  printf '%s' 'LmZvdW5kYXRpb24ubGF5b3V0LmZpbGxNYXhXaWR0aAppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5m' >> "$TMPB64"
  printf '%s' 'b3VuZGF0aW9uLmxheW91dC5wYWRkaW5nCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLmZvdW5kYXRp' >> "$TMPB64"
  printf '%s' 'b24ubGF6eS5MYXp5Um93CmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLmZvdW5kYXRpb24ubGF6eS5n' >> "$TMPB64"
  printf '%s' 'cmlkLkdyaWRDZWxscwppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5mb3VuZGF0aW9uLmxhenkuZ3Jp' >> "$TMPB64"
  printf '%s' 'ZC5HcmlkSXRlbVNwYW4KaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlvbi5sYXp5Lmdy' >> "$TMPB64"
  printf '%s' 'aWQuTGF6eVZlcnRpY2FsR3JpZAppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5mb3VuZGF0aW9uLmxh' >> "$TMPB64"
  printf '%s' 'enkuZ3JpZC5pdGVtcwppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5mb3VuZGF0aW9uLmxhenkuaXRl' >> "$TMPB64"
  printf '%s' 'bXMKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlvbi5zaGFwZS5Sb3VuZGVkQ29ybmVy' >> "$TMPB64"
  printf '%s' 'U2hhcGUKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UubWF0ZXJpYWwzLkJ1dHRvbgppbXBvcnQgYW5k' >> "$TMPB64"
  printf '%s' 'cm9pZHguY29tcG9zZS5tYXRlcmlhbDMuQnV0dG9uRGVmYXVsdHMKaW1wb3J0IGFuZHJvaWR4LmNv' >> "$TMPB64"
  printf '%s' 'bXBvc2UubWF0ZXJpYWwzLkNhcmQKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UubWF0ZXJpYWwzLkNp' >> "$TMPB64"
  printf '%s' 'cmN1bGFyUHJvZ3Jlc3NJbmRpY2F0b3IKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UubWF0ZXJpYWwz' >> "$TMPB64"
  printf '%s' 'Lk1hdGVyaWFsVGhlbWUKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UubWF0ZXJpYWwzLlRleHQKaW1w' >> "$TMPB64"
  printf '%s' 'b3J0IGFuZHJvaWR4LmNvbXBvc2UucnVudGltZS5Db21wb3NhYmxlCmltcG9ydCBhbmRyb2lkeC5j' >> "$TMPB64"
  printf '%s' 'b21wb3NlLnJ1bnRpbWUuTGF1bmNoZWRFZmZlY3QKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UucnVu' >> "$TMPB64"
  printf '%s' 'dGltZS5nZXRWYWx1ZQppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5ydW50aW1lLm11dGFibGVTdGF0' >> "$TMPB64"
  printf '%s' 'ZU9mCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLnJ1bnRpbWUucmVtZW1iZXIKaW1wb3J0IGFuZHJv' >> "$TMPB64"
  printf '%s' 'aWR4LmNvbXBvc2UucnVudGltZS5yZW1lbWJlckNvcm91dGluZVNjb3BlCmltcG9ydCBhbmRyb2lk' >> "$TMPB64"
  printf '%s' 'eC5jb21wb3NlLnJ1bnRpbWUuc2V0VmFsdWUKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UudWkuQWxp' >> "$TMPB64"
  printf '%s' 'Z25tZW50CmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLnVpLk1vZGlmaWVyCmltcG9ydCBhbmRyb2lk' >> "$TMPB64"
  printf '%s' 'eC5jb21wb3NlLnVpLmRyYXcuY2xpcAppbXBvcnQgYW5kcm9pZHguY29tcG9zZS51aS5ncmFwaGlj' >> "$TMPB64"
  printf '%s' 'cy5Db2xvcgppbXBvcnQgYW5kcm9pZHguY29tcG9zZS51aS5sYXlvdXQuQ29udGVudFNjYWxlCmlt' >> "$TMPB64"
  printf '%s' 'cG9ydCBhbmRyb2lkeC5jb21wb3NlLnVpLnBsYXRmb3JtLkxvY2FsQ29udGV4dAppbXBvcnQgYW5k' >> "$TMPB64"
  printf '%s' 'cm9pZHguY29tcG9zZS51aS50ZXh0LmZvbnQuRm9udFdlaWdodAppbXBvcnQgYW5kcm9pZHguY29t' >> "$TMPB64"
  printf '%s' 'cG9zZS51aS50ZXh0LnN0eWxlLlRleHRPdmVyZmxvdwppbXBvcnQgYW5kcm9pZHguY29tcG9zZS51' >> "$TMPB64"
  printf '%s' 'aS51bml0LmRwCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLnVpLndpbmRvdy5EaWFsb2cKaW1wb3J0' >> "$TMPB64"
  printf '%s' 'IGFuZHJvaWR4LmNvbXBvc2UudWkud2luZG93LkRpYWxvZ1Byb3BlcnRpZXMKaW1wb3J0IGNvaWwz' >> "$TMPB64"
  printf '%s' 'LmNvbXBvc2UuQXN5bmNJbWFnZQppbXBvcnQgamF2YS5uZXQuSHR0cFVSTENvbm5lY3Rpb24KaW1w' >> "$TMPB64"
  printf '%s' 'b3J0IGphdmEubmV0LlVSTAppbXBvcnQgamF2YS5uZXQuVVJMRW5jb2RlcgppbXBvcnQgamF2YS5z' >> "$TMPB64"
  printf '%s' 'ZWN1cml0eS5NZXNzYWdlRGlnZXN0CmltcG9ydCBqYXZhLnNlY3VyaXR5LlNlY3VyZVJhbmRvbQpp' >> "$TMPB64"
  printf '%s' 'bXBvcnQga290bGlueC5jb3JvdXRpbmVzLkRpc3BhdGNoZXJzCmltcG9ydCBrb3RsaW54LmNvcm91' >> "$TMPB64"
  printf '%s' 'dGluZXMubGF1bmNoCmltcG9ydCBrb3RsaW54LmNvcm91dGluZXMud2l0aENvbnRleHQKaW1wb3J0' >> "$TMPB64"
  printf '%s' 'IG9yZy5qc29uLkpTT05PYmplY3QKCi8vIFs0OHYxMl0g5Zyo57q/5aOB57q45bqT77yI6Z+z5LmQ' >> "$TMPB64"
  printf '%s' '5LiT5Yy6IDM5IFdhbGxwYXBlckxpYnJhcnlBY3Rpdml0eSDnp7vmpI3vvJoKLy8g5pCc5Zu+56We' >> "$TMPB64"
  printf '%s' '5Zmo6IGa5ZCI5Zu+5rGg77yM562+5ZCN5Y2P6K6u5bey6YCG5ZCR6aqM6K+BIGNvZGU9MjAw77yb' >> "$TMPB64"
  printf '%s' '5peg55m75b2V44CB5pegIHRva2Vu44CB5pegIGNvb2tpZe+8jAovLyDlj6rmnInnoaznvJbnoIEg' >> "$TMPB64"
  printf '%s' 'U0lHTl9LRVkg5LiO5pys5Zyw6ZqP5py6IGRldmljZV9pZO+8jOWPr+ebtOaOpeWkjeeUqO+8ieOA' >> "$TMPB64"
  printf '%s' 'ggovLyDmlLnliqjngrnvvIjnm7jlr7kgMzkg5Y6f54mI77yJ77yaCi8vIOKRoCDkuI3lho3mmK/n' >> "$TMPB64"
  printf '%s' 'i6znq4sgQWN0aXZpdHnvvIzmlLnkuLrlhajlsY8gRGlhbG9n77yM5aSN55SoIG15TXVzaWMg546w' >> "$TMPB64"
  printf '%s' '5oiQ5Li76aKY5LiOIFZpZXdNb2RlbO+8mwovLyDikaEg6aKc6Imy5YWo6LWwIE1hdGVyaWFsVGhl' >> "$TMPB64"
  printf '%s' 'bWUuY29sb3JTY2hlbWXvvIzkuI3nlKjpn7PkuZDkuJPljLrnmoQgbXVzaWNDb2xvcnMoKe+8mwov' >> "$TMPB64"
  printf '%s' 'LyDikaIg54K56YCJ5ZCO6LWwIG9uQXBwbHkg5Zue6LCD77yINDh2MTEg55qEIHNldFdhbGxwYXBl' >> "$TMPB64"
  printf '%s' 'clVybCArIHNldFdhbGxwYXBlckVuYWJsZWTvvInvvIwKLy8gICAg5LiN6LWw6Z+z5LmQ5LiT5Yy6' >> "$TMPB64"
  printf '%s' '55qEIFdhbGxwYXBlck1hbmFnZXLvvJvikaMg5Zu+54mH5Yqg6L2955SoIG15TXVzaWMg55qEIENv' >> "$TMPB64"
  printf '%s' 'aWwgM+OAggpkYXRhIGNsYXNzIFdwSXRlbSgKICAgIHZhbCBpZDogTG9uZywKICAgIHZhbCB0aXRs' >> "$TMPB64"
  printf '%s' 'ZTogU3RyaW5nLAogICAgdmFsIHRodW1iOiBTdHJpbmcsCiAgICB2YWwgbGFyZ2U6IFN0cmluZywK' >> "$TMPB64"
  printf '%s' 'ICAgIHZhbCB3aWR0aDogSW50LAogICAgdmFsIGhlaWdodDogSW50LAopCgpkYXRhIGNsYXNzIFdw' >> "$TMPB64"
  printf '%s' 'Q2F0KAogICAgdmFsIG5hbWU6IFN0cmluZywKICAgIHZhbCBwYXRoOiBTdHJpbmcsCiAgICB2YWwg' >> "$TMPB64"
  printf '%s' 'YmFzZVBhcmFtczogTWFwPFN0cmluZywgU3RyaW5nPiwKICAgIHZhbCBwYWdlU2l6ZTogSW50LAop' >> "$TMPB64"
  printf '%s' 'Cgpwcml2YXRlIGZ1biBmZWVkQ2F0KG5hbWU6IFN0cmluZywgc2l6ZVR5cGU6IFN0cmluZykgPSBX' >> "$TMPB64"
  printf '%s' 'cENhdCgKICAgIG5hbWUsICIvdjIvaG9tZS9mZWVkIiwKICAgIG1hcE9mKAogICAgICAgICJzaXpl' >> "$TMPB64"
  printf '%s' 'X3R5cGUiIHRvIHNpemVUeXBlLCAic29ydF90eXBlIiB0byAiNCIsCiAgICAgICAgImxhcmdlU2Nh' >> "$TMPB64"
  printf '%s' 'bGUiIHRvICJmYWxzZSIsICJpc19sYXJnZV9zY2FsZSIgdG8gIjAiLAogICAgKSwKICAgIDYwLAop' >> "$TMPB64"
  printf '%s' 'Cgpwcml2YXRlIGZ1biBwY0NhdChuYW1lOiBTdHJpbmcsIHNpemVUeXBlOiBTdHJpbmcpID0gV3BD' >> "$TMPB64"
  printf '%s' 'YXQoCiAgICBuYW1lLCAiL3YxL3NlYXJjaC9wY1NjcmVlbiIsCiAgICBtYXBPZigKICAgICAgICAi' >> "$TMPB64"
  printf '%s' 'c2l6ZV90eXBlIiB0byBzaXplVHlwZSwgInNvcnRfdHlwZSIgdG8gIjQiLAogICAgICAgICJsYXJn' >> "$TMPB64"
  printf '%s' 'ZVNjYWxlIiB0byAidHJ1ZSIsICJpc19sYXJnZV9zY2FsZSIgdG8gIi0xIiwKICAgICksCiAgICAz' >> "$TMPB64"
  printf '%s' 'MCwKKQoKcHJpdmF0ZSB2YWwgV1BfQ0FUUzogTGlzdDxXcENhdD4gPSBsaXN0T2YoCiAgICBmZWVk' >> "$TMPB64"
  printf '%s' 'Q2F0KCLnsr7pgIkiLCAiMCIpLAogICAgZmVlZENhdCgi6auY5riFIiwgIjIxIiksCiAgICBmZWVk' >> "$TMPB64"
  printf '%s' 'Q2F0KCLlhajpnaLlsY8iLCAiMSIpLAogICAgZmVlZENhdCgiMksiLCAiMiIpLAogICAgZmVlZENh' >> "$TMPB64"
  printf '%s' 'dCgiNEsiLCAiNSIpLAogICAgZmVlZENhdCgiNUsiLCAiNiIpLAogICAgZmVlZENhdCgiOEsiLCAi' >> "$TMPB64"
  printf '%s' 'NyIpLAogICAgZmVlZENhdCgiMUvmqKrlsY8iLCAiMyIpLAogICAgcGNDYXQoIueUteiEkeWjgee6' >> "$TMPB64"
  printf '%s' 'uCIsICIwIiksCiAgICBwY0NhdCgiMkvmqKrlsY8iLCAiMjIiKSwKICAgIHBjQ2F0KCI0S+aoquWx' >> "$TMPB64"
  printf '%s' 'jyIsICIyNiIpLAogICAgcGNDYXQoIjVL5qiq5bGPIiwgIjI5IiksCiAgICBwY0NhdCgiOEvmqKrl' >> "$TMPB64"
  printf '%s' 'sY8iLCAiMzEiKSwKICAgIFdwQ2F0KAogICAgICAgICJBSee7mOeUuyIsICIvYXBpL3dhbGxwYXBl' >> "$TMPB64"
  printf '%s' 'ci9jbGllbnQvYnlUYWciLAogICAgICAgIG1hcE9mKAogICAgICAgICAgICAidGFnIiB0byAiQUnn' >> "$TMPB64"
  printf '%s' 'u5jnlLsiLCAic29ydF90eXBlIiB0byAiNCIsCiAgICAgICAgICAgICJpc19sYXJnZV9zY2FsZSIg' >> "$TMPB64"
  printf '%s' 'dG8gIi0xIiwgImxhcmdlU2NhbGUiIHRvICJ0cnVlIiwKICAgICAgICAgICAgInNpemVfdHlwZV9s' >> "$TMPB64"
  printf '%s' 'aXN0IiB0byAiWzIxLDIzLDI0LDI3LDMwLDMyXSIsICJzY2VuZV90eXBlX2xpc3QiIHRvICJbMF0i' >> "$TMPB64"
  printf '%s' 'LAogICAgICAgICksCiAgICAgICAgMzAsCiAgICApLAogICAgV3BDYXQoCiAgICAgICAgIuW5s+ad' >> "$TMPB64"
  printf '%s' 'vyIsICIvdjIvc2VhcmNoL2NvbW1vbkxpc3QiLAogICAgICAgIG1hcE9mKAogICAgICAgICAgICAi' >> "$TMPB64"
  printf '%s' 'dGFibGVfdHlwZSIgdG8gIjgiLCAic29ydF90eXBlIiB0byAiNCIsCiAgICAgICAgICAgICJsYXJn' >> "$TMPB64"
  printf '%s' 'ZVNjYWxlIiB0byAidHJ1ZSIsICJpc19sYXJnZV9zY2FsZSIgdG8gIi0xIiwgInNlYXJjaF93b3Jk' >> "$TMPB64"
  printf '%s' 'IiB0byAiIiwKICAgICAgICApLAogICAgICAgIDMwLAogICAgKSwKICAgIFdwQ2F0KAogICAgICAg' >> "$TMPB64"
  printf '%s' 'ICLogYrlpKnog4zmma8iLCAiL3YyL3NlYXJjaC9jb21tb25MaXN0IiwKICAgICAgICBtYXBPZigK' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgInRhYmxlX3R5cGUiIHRvICI0IiwgInNvcnRfdHlwZSIgdG8gIjQiLAogICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAibGFyZ2VTY2FsZSIgdG8gInRydWUiLCAiaXNfbGFyZ2Vfc2NhbGUiIHRvICItMSIs' >> "$TMPB64"
  printf '%s' 'ICJzZWFyY2hfd29yZCIgdG8gIiIsCiAgICAgICAgKSwKICAgICAgICAzMCwKICAgICksCikKCm9i' >> "$TMPB64"
  printf '%s' 'amVjdCBXcEFwaSB7CiAgICBwcml2YXRlIGNvbnN0IHZhbCBIT1NUID0gImh0dHBzOi8vd2FsbHBh' >> "$TMPB64"
  printf '%s' 'cGVyLnNvdXR1c2hlbnFpLmNvbSIKICAgIHByaXZhdGUgY29uc3QgdmFsIFNJR05fS0VZID0gImQ5' >> "$TMPB64"
  printf '%s' 'ZmQzZWMzOTQiCgogICAgcHJpdmF0ZSBmdW4gZGV2aWNlSWQoY29udGV4dDogQ29udGV4dCk6IFN0' >> "$TMPB64"
  printf '%s' 'cmluZyB7CiAgICAgICAgdmFsIHNwID0gY29udGV4dC5nZXRTaGFyZWRQcmVmZXJlbmNlcygibXlt' >> "$TMPB64"
  printf '%s' 'dXNpY193YWxscGFwZXJfcHJlZnMiLCBDb250ZXh0Lk1PREVfUFJJVkFURSkKICAgICAgICB2YWwg' >> "$TMPB64"
  printf '%s' 'c2F2ZWQgPSBzcC5nZXRTdHJpbmcoIndwX2RldmljZV9pZCIsIG51bGwpCiAgICAgICAgaWYgKCFz' >> "$TMPB64"
  printf '%s' 'YXZlZC5pc051bGxPckJsYW5rKCkpIHJldHVybiBzYXZlZAogICAgICAgIHZhbCBieXRlcyA9IEJ5' >> "$TMPB64"
  printf '%s' 'dGVBcnJheSgxNikKICAgICAgICBTZWN1cmVSYW5kb20oKS5uZXh0Qnl0ZXMoYnl0ZXMpCiAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgdmFsIGlkID0gYnl0ZXMuam9pblRvU3RyaW5nKCIiKSB7ICIlMDJ4Ii5mb3JtYXQoaXQpIH0K' >> "$TMPB64"
  printf '%s' 'ICAgICAgICBzcC5lZGl0KCkucHV0U3RyaW5nKCJ3cF9kZXZpY2VfaWQiLCBpZCkuYXBwbHkoKQog' >> "$TMPB64"
  printf '%s' 'ICAgICAgIHJldHVybiBpZAogICAgfQoKICAgIHByaXZhdGUgZnVuIHNjcmFtYmxlZFRpbWUoKTog' >> "$TMPB64"
  printf '%s' 'U3RyaW5nIHsKICAgICAgICB2YWwgcyA9IFN5c3RlbS5jdXJyZW50VGltZU1pbGxpcygpIC8gMTAw' >> "$TMPB64"
  printf '%s' 'MAogICAgICAgIHJldHVybiAocyAqIDEwMDAgKyAoKHMgeG9yIDMzNEwpICUgMTAwMCkpLnRvU3Ry' >> "$TMPB64"
  printf '%s' 'aW5nKCkKICAgIH0KCiAgICBwcml2YXRlIGZ1biBtZDUodGV4dDogU3RyaW5nKTogU3RyaW5nIHsK' >> "$TMPB64"
  printf '%s' 'ICAgICAgICB2YWwgZGlnZXN0ID0gTWVzc2FnZURpZ2VzdC5nZXRJbnN0YW5jZSgiTUQ1IikuZGln' >> "$TMPB64"
  printf '%s' 'ZXN0KHRleHQudG9CeXRlQXJyYXkoQ2hhcnNldHMuVVRGXzgpKQogICAgICAgIHJldHVybiBkaWdl' >> "$TMPB64"
  printf '%s' 'c3Quam9pblRvU3RyaW5nKCIiKSB7ICIlMDJ4Ii5mb3JtYXQoaXQpIH0KICAgIH0KCiAgICBzdXNw' >> "$TMPB64"
  printf '%s' 'ZW5kIGZ1biBmZXRjaChjb250ZXh0OiBDb250ZXh0LCBjYXQ6IFdwQ2F0LCBwYWdlOiBJbnQpOiBS' >> "$TMPB64"
  printf '%s' 'ZXN1bHQ8TGlzdDxXcEl0ZW0+PiA9CiAgICAgICAgd2l0aENvbnRleHQoRGlzcGF0Y2hlcnMuSU8p' >> "$TMPB64"
  printf '%s' 'IHsKICAgICAgICAgICAgdHJ5IHsKICAgICAgICAgICAgICAgIHZhbCB0aW1lID0gc2NyYW1ibGVk' >> "$TMPB64"
  printf '%s' 'VGltZSgpCiAgICAgICAgICAgICAgICB2YWwgcGFyYW1zID0gc29ydGVkTWFwT2Y8U3RyaW5nLCBT' >> "$TMPB64"
  printf '%s' 'dHJpbmc+KCkKICAgICAgICAgICAgICAgIHBhcmFtc1sicGxhdGZvcm0iXSA9ICIwIgogICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgcGFyYW1zWyJ2ZXJzaW9uX2NvZGUiXSA9ICIxOTMiCiAgICAgICAgICAgICAgICBw' >> "$TMPB64"
  printf '%s' 'YXJhbXNbInByb2R1Y3RfaWQiXSA9ICIyMDMiCiAgICAgICAgICAgICAgICBwYXJhbXNbImRldmlj' >> "$TMPB64"
  printf '%s' 'ZV9pZCJdID0gZGV2aWNlSWQoY29udGV4dCkKICAgICAgICAgICAgICAgIHBhcmFtc1siaXNfZW5j' >> "$TMPB64"
  printf '%s' 'cnlwdCJdID0gImZhbHNlIgogICAgICAgICAgICAgICAgcGFyYW1zWyJ0aW1lIl0gPSB0aW1lCiAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICBwYXJhbXMucHV0QWxsKGNhdC5iYXNlUGFyYW1zKQogICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgcGFyYW1zWyJwYWdlIl0gPSBwYWdlLnRvU3RyaW5nKCkKICAgICAgICAgICAgICAgIHBhcmFt' >> "$TMPB64"
  printf '%s' 'c1sicGFnZV9zaXplIl0gPSBjYXQucGFnZVNpemUudG9TdHJpbmcoKQogICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'dmFsIHNpZ25TcmMgPSBwYXJhbXMuZW50cmllcy5qb2luVG9TdHJpbmcoIiYiKSB7ICIke2l0Lmtl' >> "$TMPB64"
  printf '%s' 'eX09JHtpdC52YWx1ZX0iIH0gKwogICAgICAgICAgICAgICAgICAgICIma2V5PSIgKyBTSUdOX0tF' >> "$TMPB64"
  printf '%s' 'WQogICAgICAgICAgICAgICAgcGFyYW1zWyJzaWduIl0gPSBtZDUoc2lnblNyYykKICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgIHZhbCBib2R5ID0gcGFyYW1zLmVudHJpZXMuam9pblRvU3RyaW5nKCImIikgewogICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICIke2l0LmtleX09JHtVUkxFbmNvZGVyLmVuY29kZShpdC52YWx1ZSwg' >> "$TMPB64"
  printf '%s' 'IlVURi04Iil9IgogICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgdmFsIGNvbm4gPSBV' >> "$TMPB64"
  printf '%s' 'UkwoSE9TVCArIGNhdC5wYXRoKS5vcGVuQ29ubmVjdGlvbigpIGFzIEh0dHBVUkxDb25uZWN0aW9u' >> "$TMPB64"
  printf '%s' 'CiAgICAgICAgICAgICAgICBjb25uLnJlcXVlc3RNZXRob2QgPSAiUE9TVCIKICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgIGNvbm4uY29ubmVjdFRpbWVvdXQgPSAxMDAwMAogICAgICAgICAgICAgICAgY29ubi5yZWFk' >> "$TMPB64"
  printf '%s' 'VGltZW91dCA9IDI1MDAwCiAgICAgICAgICAgICAgICBjb25uLmRvT3V0cHV0ID0gdHJ1ZQogICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgY29ubi5zZXRSZXF1ZXN0UHJvcGVydHkoIlVzZXItQWdlbnQiLCAib2todHRw' >> "$TMPB64"
  printf '%s' 'LzMuMTIuNiIpCiAgICAgICAgICAgICAgICBjb25uLnNldFJlcXVlc3RQcm9wZXJ0eSgiQ29udGVu' >> "$TMPB64"
  printf '%s' 'dC1UeXBlIiwgImFwcGxpY2F0aW9uL3gtd3d3LWZvcm0tdXJsZW5jb2RlZCIpCiAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICBjb25uLnNldFJlcXVlc3RQcm9wZXJ0eSgidGltZXN0YW1wIiwgdGltZSkKICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgIGNvbm4ub3V0cHV0U3RyZWFtLnVzZSB7IGl0LndyaXRlKGJvZHkudG9CeXRlQXJyYXko' >> "$TMPB64"
  printf '%s' 'Q2hhcnNldHMuVVRGXzgpKSB9CiAgICAgICAgICAgICAgICB2YWwgdGV4dCA9IGNvbm4uaW5wdXRT' >> "$TMPB64"
  printf '%s' 'dHJlYW0uYnVmZmVyZWRSZWFkZXIoKS5yZWFkVGV4dCgpCiAgICAgICAgICAgICAgICB2YWwganNv' >> "$TMPB64"
  printf '%s' 'biA9IEpTT05PYmplY3QodGV4dCkKICAgICAgICAgICAgICAgIGlmIChqc29uLm9wdEludCgiY29k' >> "$TMPB64"
  printf '%s' 'ZSIpICE9IDIwMCkgewogICAgICAgICAgICAgICAgICAgIHJldHVybkB3aXRoQ29udGV4dCBSZXN1' >> "$TMPB64"
  printf '%s' 'bHQuZmFpbHVyZShFeGNlcHRpb24oanNvbi5vcHRTdHJpbmcoImVycm9yX21zZyIsICLmjqXlj6Pp' >> "$TMPB64"
  printf '%s' 'lJnor68iKSkpCiAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICB2YWwgYXJyID0ganNv' >> "$TMPB64"
  printf '%s' 'bi5vcHRKU09OQXJyYXkoImRhdGEiKQogICAgICAgICAgICAgICAgICAgID86IHJldHVybkB3aXRo' >> "$TMPB64"
  printf '%s' 'Q29udGV4dCBSZXN1bHQuc3VjY2VzcyhlbXB0eUxpc3QoKSkKICAgICAgICAgICAgICAgIHZhbCBv' >> "$TMPB64"
  printf '%s' 'dXQgPSBBcnJheUxpc3Q8V3BJdGVtPigpCiAgICAgICAgICAgICAgICBmb3IgKGkgaW4gMCB1bnRp' >> "$TMPB64"
  printf '%s' 'bCBhcnIubGVuZ3RoKCkpIHsKICAgICAgICAgICAgICAgICAgICB2YWwgbyA9IGFyci5vcHRKU09O' >> "$TMPB64"
  printf '%s' 'T2JqZWN0KGkpID86IGNvbnRpbnVlCiAgICAgICAgICAgICAgICAgICAgdmFsIGxhcmdlID0gby5v' >> "$TMPB64"
  printf '%s' 'cHRTdHJpbmcoImxhcmdlVXJsIikKICAgICAgICAgICAgICAgICAgICB2YWwgdGh1bWIgPSBvLm9w' >> "$TMPB64"
  printf '%s' 'dFN0cmluZygidGh1bWJVcmwiKQogICAgICAgICAgICAgICAgICAgIGlmIChsYXJnZS5pc0JsYW5r' >> "$TMPB64"
  printf '%s' 'KCkgJiYgdGh1bWIuaXNCbGFuaygpKSBjb250aW51ZQogICAgICAgICAgICAgICAgICAgIHZhbCB0' >> "$TMPB64"
  printf '%s' 'aXRsZSA9IG8ub3B0U3RyaW5nKCJ0aXRsZSIpLnRha2VVbmxlc3MgeyBpdC5pc0JsYW5rKCkgfHwg' >> "$TMPB64"
  printf '%s' 'aXQgPT0gIm51bGwiIH0KICAgICAgICAgICAgICAgICAgICAgICAgPzogby5vcHRTdHJpbmcoImRl' >> "$TMPB64"
  printf '%s' 'dGFpbEluZm8iKS50YWtlVW5sZXNzIHsgaXQuaXNCbGFuaygpIHx8IGl0ID09ICJudWxsIiB9CiAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgID86ICLlo4HnurggIyR7by5vcHRMb25nKCJpZCIpfSIKICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICBvdXQuYWRkKAogICAgICAgICAgICAgICAgICAgICAgICBXcEl0ZW0o' >> "$TMPB64"
  printf '%s' 'CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZCA9IG8ub3B0TG9uZygiaWQiKSwKICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgIHRpdGxlID0gdGl0bGUsCiAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICB0aHVtYiA9IHRodW1iLmlmQmxhbmsgeyBsYXJnZSB9LAogICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgbGFyZ2UgPSBsYXJnZS5pZkJsYW5rIHsgdGh1bWIgfSwKICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgIHdpZHRoID0gby5vcHRJbnQoIndpZHRoIiksCiAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICBoZWlnaHQgPSBvLm9wdEludCgiaGVpZ2h0IiksCiAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICkKICAgICAgICAgICAgICAgICAgICApCiAgICAgICAgICAgICAgICB9CiAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICBSZXN1bHQuc3VjY2VzcyhvdXQpCiAgICAgICAgICAgIH0gY2F0Y2ggKGU6IEV4' >> "$TMPB64"
  printf '%s' 'Y2VwdGlvbikgewogICAgICAgICAgICAgICAgUmVzdWx0LmZhaWx1cmUoZSkKICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'fQogICAgICAgIH0KfQoKQENvbXBvc2FibGUKZnVuIFdhbGxwYXBlckxpYnJhcnlEaWFsb2coCiAg' >> "$TMPB64"
  printf '%s' 'ICBvbkFwcGx5OiAoU3RyaW5nKSAtPiBVbml0LAogICAgb25EaXNtaXNzOiAoKSAtPiBVbml0LAop' >> "$TMPB64"
  printf '%s' 'IHsKICAgIHZhbCBjb250ZXh0ID0gTG9jYWxDb250ZXh0LmN1cnJlbnQKICAgIHZhbCBzY29wZSA9' >> "$TMPB64"
  printf '%s' 'IHJlbWVtYmVyQ29yb3V0aW5lU2NvcGUoKQogICAgdmFsIHNjaGVtZSA9IE1hdGVyaWFsVGhlbWUu' >> "$TMPB64"
  printf '%s' 'Y29sb3JTY2hlbWUKICAgIHZhciBjYXQgYnkgcmVtZW1iZXIgeyBtdXRhYmxlU3RhdGVPZihXUF9D' >> "$TMPB64"
  printf '%s' 'QVRTWzBdKSB9CiAgICB2YXIgaXRlbXMgYnkgcmVtZW1iZXIgeyBtdXRhYmxlU3RhdGVPZjxMaXN0' >> "$TMPB64"
  printf '%s' 'PFdwSXRlbT4+KGVtcHR5TGlzdCgpKSB9CiAgICB2YXIgbG9hZGluZyBieSByZW1lbWJlciB7IG11' >> "$TMPB64"
  printf '%s' 'dGFibGVTdGF0ZU9mKGZhbHNlKSB9CiAgICB2YXIgZXJyb3IgYnkgcmVtZW1iZXIgeyBtdXRhYmxl' >> "$TMPB64"
  printf '%s' 'U3RhdGVPZjxTdHJpbmc/PihudWxsKSB9CiAgICB2YXIgcGFnZSBieSByZW1lbWJlciB7IG11dGFi' >> "$TMPB64"
  printf '%s' 'bGVTdGF0ZU9mKDEpIH0KICAgIHZhciBlbmRSZWFjaGVkIGJ5IHJlbWVtYmVyIHsgbXV0YWJsZVN0' >> "$TMPB64"
  printf '%s' 'YXRlT2YoZmFsc2UpIH0KCiAgICBmdW4gbG9hZCh0YXJnZXQ6IFdwQ2F0LCB0YXJnZXRQYWdlOiBJ' >> "$TMPB64"
  printf '%s' 'bnQsIGFwcGVuZDogQm9vbGVhbikgewogICAgICAgIGxvYWRpbmcgPSB0cnVlCiAgICAgICAgaWYg' >> "$TMPB64"
  printf '%s' 'KCFhcHBlbmQpIGVycm9yID0gbnVsbAogICAgICAgIHNjb3BlLmxhdW5jaCB7CiAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'IHZhbCByZXN1bHQgPSBXcEFwaS5mZXRjaChjb250ZXh0LCB0YXJnZXQsIHRhcmdldFBhZ2UpCiAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgIGxvYWRpbmcgPSBmYWxzZQogICAgICAgICAgICByZXN1bHQub25TdWNjZXNzIHsg' >> "$TMPB64"
  printf '%s' 'bGlzdCAtPgogICAgICAgICAgICAgICAgaXRlbXMgPSBpZiAoYXBwZW5kKSB7CiAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgdmFsIGtub3duID0gaXRlbXMubWFwIHsgaXQuaWQgfS50b0hhc2hTZXQoKQogICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgIGl0ZW1zICsgbGlzdC5maWx0ZXIgeyBpdC5pZCAhaW4ga25vd24gfQog' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgfSBlbHNlIHsKICAgICAgICAgICAgICAgICAgICBsaXN0CiAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICB9CiAgICAgICAgICAgICAgICBwYWdlID0gdGFyZ2V0UGFnZQogICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgZW5kUmVhY2hlZCA9IGxpc3Quc2l6ZSA8IHRhcmdldC5wYWdlU2l6ZQogICAgICAgICAgICB9' >> "$TMPB64"
  printf '%s' 'Lm9uRmFpbHVyZSB7CiAgICAgICAgICAgICAgICBpZiAoIWFwcGVuZCkgZXJyb3IgPSAi5Yqg6L29' >> "$TMPB64"
  printf '%s' '5aSx6LSl77yM6K+35qOA5p+l572R57uc5ZCO6YeN6K+VIgogICAgICAgICAgICB9CiAgICAgICAg' >> "$TMPB64"
  printf '%s' 'fQogICAgfQoKICAgIExhdW5jaGVkRWZmZWN0KGNhdCkgewogICAgICAgIGl0ZW1zID0gZW1wdHlM' >> "$TMPB64"
  printf '%s' 'aXN0KCkKICAgICAgICBwYWdlID0gMQogICAgICAgIGVuZFJlYWNoZWQgPSBmYWxzZQogICAgICAg' >> "$TMPB64"
  printf '%s' 'IGxvYWQoY2F0LCAxLCBmYWxzZSkKICAgIH0KCiAgICBEaWFsb2coCiAgICAgICAgb25EaXNtaXNz' >> "$TMPB64"
  printf '%s' 'UmVxdWVzdCA9IG9uRGlzbWlzcywKICAgICAgICBwcm9wZXJ0aWVzID0gRGlhbG9nUHJvcGVydGll' >> "$TMPB64"
  printf '%s' 'cyh1c2VQbGF0Zm9ybURlZmF1bHRXaWR0aCA9IGZhbHNlKSwKICAgICkgewogICAgICAgIENvbHVt' >> "$TMPB64"
  printf '%s' 'bigKICAgICAgICAgICAgbW9kaWZpZXIgPSBNb2RpZmllcgogICAgICAgICAgICAgICAgLmZpbGxN' >> "$TMPB64"
  printf '%s' 'YXhTaXplKCkKICAgICAgICAgICAgICAgIC5iYWNrZ3JvdW5kKHNjaGVtZS5zdXJmYWNlKQogICAg' >> "$TMPB64"
  printf '%s' 'ICAgICkgewogICAgICAgICAgICBSb3coCiAgICAgICAgICAgICAgICBtb2RpZmllciA9IE1vZGlm' >> "$TMPB64"
  printf '%s' 'aWVyCiAgICAgICAgICAgICAgICAgICAgLmZpbGxNYXhXaWR0aCgpCiAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgLnBhZGRpbmcoc3RhcnQgPSA4LmRwLCBlbmQgPSAxNi5kcCwgdG9wID0gNDguZHAsIGJvdHRv' >> "$TMPB64"
  printf '%s' 'bSA9IDguZHApLAogICAgICAgICAgICAgICAgdmVydGljYWxBbGlnbm1lbnQgPSBBbGlnbm1lbnQu' >> "$TMPB64"
  printf '%s' 'Q2VudGVyVmVydGljYWxseSwKICAgICAgICAgICAgKSB7CiAgICAgICAgICAgICAgICBUZXh0KAog' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgIHRleHQgPSAi4oC5IiwKICAgICAgICAgICAgICAgICAgICBzdHls' >> "$TMPB64"
  printf '%s' 'ZSA9IE1hdGVyaWFsVGhlbWUudHlwb2dyYXBoeS5oZWFkbGluZU1lZGl1bSwKICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICBjb2xvciA9IHNjaGVtZS5vblN1cmZhY2UsCiAgICAgICAgICAgICAgICAgICAgbW9k' >> "$TMPB64"
  printf '%s' 'aWZpZXIgPSBNb2RpZmllcgogICAgICAgICAgICAgICAgICAgICAgICAuY2xpY2thYmxlIHsgb25E' >> "$TMPB64"
  printf '%s' 'aXNtaXNzKCkgfQogICAgICAgICAgICAgICAgICAgICAgICAucGFkZGluZyhob3Jpem9udGFsID0g' >> "$TMPB64"
  printf '%s' 'MTIuZHAsIHZlcnRpY2FsID0gNC5kcCksCiAgICAgICAgICAgICAgICApCiAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICBUZXh0KAogICAgICAgICAgICAgICAgICAgIHRleHQgPSAi5Zyo57q/5aOB57q45bqTIiwKICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICBzdHlsZSA9IE1hdGVyaWFsVGhlbWUudHlwb2dyYXBoeS50aXRsZUxh' >> "$TMPB64"
  printf '%s' 'cmdlLmNvcHkoZm9udFdlaWdodCA9IEZvbnRXZWlnaHQuQm9sZCksCiAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgY29sb3IgPSBzY2hlbWUub25TdXJmYWNlLAogICAgICAgICAgICAgICAgKQogICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICB9CiAgICAgICAgICAgIExhenlSb3coCiAgICAgICAgICAgICAgICBjb250ZW50UGFkZGluZyA9' >> "$TMPB64"
  printf '%s' 'IFBhZGRpbmdWYWx1ZXMoaG9yaXpvbnRhbCA9IDE2LmRwKSwKICAgICAgICAgICAgICAgIGhvcml6' >> "$TMPB64"
  printf '%s' 'b250YWxBcnJhbmdlbWVudCA9IEFycmFuZ2VtZW50LnNwYWNlZEJ5KDEwLmRwKSwKICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgKSB7CiAgICAgICAgICAgICAgICBpdGVtcyhXUF9DQVRTLCBrZXkgPSB7IGl0Lm5hbWUgfSkg' >> "$TMPB64"
  printf '%s' 'eyBjIC0+CiAgICAgICAgICAgICAgICAgICAgdmFsIHNlbGVjdGVkID0gYy5uYW1lID09IGNhdC5u' >> "$TMPB64"
  printf '%s' 'YW1lCiAgICAgICAgICAgICAgICAgICAgQm94KAogICAgICAgICAgICAgICAgICAgICAgICBtb2Rp' >> "$TMPB64"
  printf '%s' 'ZmllciA9IE1vZGlmaWVyCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAuY2xpcChSb3VuZGVk' >> "$TMPB64"
  printf '%s' 'Q29ybmVyU2hhcGUoNTApKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgLmJhY2tncm91bmQo' >> "$TMPB64"
  printf '%s' 'aWYgKHNlbGVjdGVkKSBzY2hlbWUucHJpbWFyeSBlbHNlIHNjaGVtZS5zdXJmYWNlQ29udGFpbmVy' >> "$TMPB64"
  printf '%s' 'SGlnaCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgIC5jbGlja2FibGUgeyBjYXQgPSBjIH0K' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgIC5wYWRkaW5nKGhvcml6b250YWwgPSAxOC5kcCwg' >> "$TMPB64"
  printf '%s' 'dmVydGljYWwgPSA4LmRwKSwKICAgICAgICAgICAgICAgICAgICApIHsKICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgVGV4dCgKICAgICAgICAgICAgICAgICAgICAgICAgICAgIHRleHQgPSBjLm5hbWUs' >> "$TMPB64"
  printf '%s' 'CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBzdHlsZSA9IE1hdGVyaWFsVGhlbWUudHlwb2dy' >> "$TMPB64"
  printf '%s' 'YXBoeS5ib2R5TWVkaXVtLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgY29sb3IgPSBpZiAo' >> "$TMPB64"
  printf '%s' 'c2VsZWN0ZWQpIHNjaGVtZS5vblByaW1hcnkgZWxzZSBzY2hlbWUub25TdXJmYWNlVmFyaWFudCwK' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgKQogICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgIH0KICAgICAgICAgICAgfQogICAgICAgICAgICBCb3gobW9kaWZpZXIgPSBNb2RpZmll' >> "$TMPB64"
  printf '%s' 'ci5maWxsTWF4U2l6ZSgpKSB7CiAgICAgICAgICAgICAgICB3aGVuIHsKICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICBsb2FkaW5nICYmIGl0ZW1zLmlzRW1wdHkoKSAtPiB7CiAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgIENpcmN1bGFyUHJvZ3Jlc3NJbmRpY2F0b3IoCiAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICBjb2xvciA9IHNjaGVtZS5wcmltYXJ5LAogICAgICAgICAgICAgICAgICAgICAgICAgICAgbW9k' >> "$TMPB64"
  printf '%s' 'aWZpZXIgPSBNb2RpZmllci5hbGlnbihBbGlnbm1lbnQuQ2VudGVyKSwKICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgKQogICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAgICAgICAgICAgICBlcnJv' >> "$TMPB64"
  printf '%s' 'ciAhPSBudWxsICYmIGl0ZW1zLmlzRW1wdHkoKSAtPiB7CiAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'IENvbHVtbigKICAgICAgICAgICAgICAgICAgICAgICAgICAgIG1vZGlmaWVyID0gTW9kaWZpZXIu' >> "$TMPB64"
  printf '%s' 'YWxpZ24oQWxpZ25tZW50LkNlbnRlciksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBob3Jp' >> "$TMPB64"
  printf '%s' 'em9udGFsQWxpZ25tZW50ID0gQWxpZ25tZW50LkNlbnRlckhvcml6b250YWxseSwKICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgKSB7CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBUZXh0KAogICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgIHRleHQgPSBlcnJvciA/OiAiIiwKICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICBzdHlsZSA9IE1hdGVyaWFsVGhlbWUudHlwb2dyYXBoeS5i' >> "$TMPB64"
  printf '%s' 'b2R5TWVkaXVtLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGNvbG9yID0gc2NoZW1l' >> "$TMPB64"
  printf '%s' 'Lm9uU3VyZmFjZVZhcmlhbnQsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICApCiAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICBCdXR0b24oCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgb25DbGljayA9IHsgbG9hZChjYXQsIDEsIGZhbHNlKSB9LAogICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgIGNvbG9ycyA9IEJ1dHRvbkRlZmF1bHRzLmJ1dHRvbkNvbG9ycygKICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgY29udGFpbmVyQ29sb3IgPSBzY2hlbWUucHJp' >> "$TMPB64"
  printf '%s' 'bWFyeSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgY29udGVudENvbG9yID0g' >> "$TMPB64"
  printf '%s' 'c2NoZW1lLm9uUHJpbWFyeSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICApLAogICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgIG1vZGlmaWVyID0gTW9kaWZpZXIucGFkZGluZyh0' >> "$TMPB64"
  printf '%s' 'b3AgPSAxMi5kcCksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICApIHsKICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICBUZXh0KHRleHQgPSAi6YeN6K+VIikKICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgIH0KICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgIH0KICAgICAgICAgICAgICAgICAgICBlbHNlIC0+IHsKICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgTGF6eVZlcnRpY2FsR3JpZCgKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGNvbHVtbnMg' >> "$TMPB64"
  printf '%s' 'PSBHcmlkQ2VsbHMuRml4ZWQoMiksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb250ZW50' >> "$TMPB64"
  printf '%s' 'UGFkZGluZyA9IFBhZGRpbmdWYWx1ZXMoMTIuZHApLAogICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgaG9yaXpvbnRhbEFycmFuZ2VtZW50ID0gQXJyYW5nZW1lbnQuc3BhY2VkQnkoMTAuZHApLAog' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgdmVydGljYWxBcnJhbmdlbWVudCA9IEFycmFuZ2Vt' >> "$TMPB64"
  printf '%s' 'ZW50LnNwYWNlZEJ5KDEwLmRwKSwKICAgICAgICAgICAgICAgICAgICAgICAgKSB7CiAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICBpdGVtcyhpdGVtcywga2V5ID0geyBpdC5pZCB9KSB7IGl0ZW0g' >> "$TMPB64"
  printf '%s' 'LT4KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBDYXJkKHNoYXBlID0gUm91bmRlZENv' >> "$TMPB64"
  printf '%s' 'cm5lclNoYXBlKDE0LmRwKSkgewogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBC' >> "$TMPB64"
  printf '%s' 'b3ggewogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgQXN5bmNJbWFnZSgK' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBtb2RlbCA9IGl0ZW0u' >> "$TMPB64"
  printf '%s' 'dGh1bWIsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgY29udGVu' >> "$TMPB64"
  printf '%s' 'dERlc2NyaXB0aW9uID0gbnVsbCwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICBjb250ZW50U2NhbGUgPSBDb250ZW50U2NhbGUuQ3JvcCwKICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICBtb2RpZmllciA9IE1vZGlmaWVyCiAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIC5maWxsTWF4V2lkdGgoKQog' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAuYXNwZWN0UmF0' >> "$TMPB64"
  printf '%s' 'aW8oMC41NmYpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'IC5jbGlja2FibGUgewogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgb25BcHBseShpdGVtLmxhcmdlKQogICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgVG9hc3QubWFrZVRleHQoY29udGV4dCwgIuWjgee6uOW3' >> "$TMPB64"
  printf '%s' 'suW6lOeUqCIsIFRvYXN0LkxFTkdUSF9TSE9SVCkuc2hvdygpCiAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBvbkRpc21pc3MoKQogICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICB9LAogICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgQ29sdW1uKAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'IG1vZGlmaWVyID0gTW9kaWZpZXIKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgLmFsaWduKEFsaWdubWVudC5Cb3R0b21TdGFydCkKICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgLmZpbGxNYXhXaWR0aCgpCiAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIC5iYWNrZ3JvdW5kKENvbG9y' >> "$TMPB64"
  printf '%s' 'LkJsYWNrLmNvcHkoYWxwaGEgPSAwLjY1ZikpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgIC5wYWRkaW5nKGhvcml6b250YWwgPSA4LmRwLCB2ZXJ0aWNhbCA9' >> "$TMPB64"
  printf '%s' 'IDUuZHApLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgKSB7CiAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgVGV4dCgKICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgdGV4dCA9IGl0ZW0udGl0bGUsCiAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHN0eWxlID0gTWF0' >> "$TMPB64"
  printf '%s' 'ZXJpYWxUaGVtZS50eXBvZ3JhcGh5LmxhYmVsTWVkaXVtLAogICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICBjb2xvciA9IENvbG9yLldoaXRlLAogICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBtYXhMaW5lcyA9IDEsCiAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIG92ZXJmbG93ID0gVGV4' >> "$TMPB64"
  printf '%s' 'dE92ZXJmbG93LkVsbGlwc2lzLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiAo' >> "$TMPB64"
  printf '%s' 'aXRlbS53aWR0aCA+IDAgJiYgaXRlbS5oZWlnaHQgPiAwKSB7CiAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgIFRleHQoCiAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICB0ZXh0ID0gIiR7aXRlbS53aWR0aH3DlyR7aXRl' >> "$TMPB64"
  printf '%s' 'bS5oZWlnaHR9IiwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgIHN0eWxlID0gTWF0ZXJpYWxUaGVtZS50eXBvZ3JhcGh5LmxhYmVsU21hbGwsCiAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb2xvciA9IENv' >> "$TMPB64"
  printf '%s' 'bG9yLldoaXRlLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICApCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICAgICAgaWYgKCFl' >> "$TMPB64"
  printf '%s' 'bmRSZWFjaGVkKSB7CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgaXRlbShzcGFuID0g' >> "$TMPB64"
  printf '%s' 'eyBHcmlkSXRlbVNwYW4obWF4TGluZVNwYW4pIH0pIHsKICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgQnV0dG9uKAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgb25DbGljayA9IHsgaWYgKCFsb2FkaW5nKSBsb2FkKGNhdCwgcGFnZSArIDEsIHRydWUpIH0s' >> "$TMPB64"
  printf '%s' 'CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBlbmFibGVkID0gIWxvYWRp' >> "$TMPB64"
  printf '%s' 'bmcsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb2xvcnMgPSBCdXR0' >> "$TMPB64"
  printf '%s' 'b25EZWZhdWx0cy5idXR0b25Db2xvcnMoCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgY29udGFpbmVyQ29sb3IgPSBzY2hlbWUuc3VyZmFjZUNvbnRhaW5lckhpZ2gs' >> "$TMPB64"
  printf '%s' 'CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgY29udGVudENvbG9y' >> "$TMPB64"
  printf '%s' 'ID0gc2NoZW1lLm9uU3VyZmFjZSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBtb2RpZmllciA9' >> "$TMPB64"
  printf '%s' 'IE1vZGlmaWVyCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgLmZp' >> "$TMPB64"
  printf '%s' 'bGxNYXhXaWR0aCgpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'LnBhZGRpbmcodmVydGljYWwgPSA0LmRwKSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgKSB7CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBUZXh0KHRl' >> "$TMPB64"
  printf '%s' 'eHQgPSBpZiAobG9hZGluZykgIuWKoOi9veS4rS4uLiIgZWxzZSAi5Yqg6L295pu05aSaIikKICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgIH0KICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAgICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAgICAgICAgIH0KICAgICAg' >> "$TMPB64"
  printf '%s' 'ICAgICAgfQogICAgICAgIH0KICAgIH0KfQo=' >> "$TMPB64"
  base64 -d "$TMPB64" > "${WP_LIB}"
  rm -f "$TMPB64"
  grep -q 'object WpApi' "${WP_LIB}" || die "3p：WallpaperLibrary.kt 写入失败（无 WpApi）"
  grep -q 'fun WallpaperLibraryDialog(' "${WP_LIB}" || die "3p：WallpaperLibrary.kt 写入失败（无 Dialog）"
  echo "[48v12] 在线壁纸库文件已写入"
fi

# 3p-2. 设置页自定义背景段加“在线壁纸库”入口
WP_SETT="app/src/main/java/com/github/mytv/music/ui/settings/SettingsSubScreens.kt"
if grep -F -q "在线壁纸库" "${WP_SETT}"; then
  info "设置页在线壁纸库入口已加，跳过"
else
  python3 - "${WP_SETT}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """    val pickImage = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
        if (uri != null) {
            runCatching { context.contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION) }
            actions.setWallpaperUrl(uri.toString())
        }
    }"""
assert s.count(old) == 1, "[48v12] Settings pickImage 锚点出现次数 != 1"
new = old + """
    var showLibrary by remember { mutableStateOf(false) }"""
s = s.replace(old, new)
old = """                FilledTonalButton(onClick = { pickImage.launch(arrayOf("image/*")) }) { Text("选择图片") }"""
assert s.count(old) == 1, "[48v12] Settings 选择图片按钮锚点出现次数 != 1"
new = old + """
                FilledTonalButton(onClick = { showLibrary = true }) { Text("在线壁纸库") }"""
s = s.replace(old, new)
old = """            SettingsNote(if (appearance.wallpaperUrl.isBlank()) "还没有选图片，点“选择图片”从文件里挑一张。" else "已选图片；重启后仍在，换图点“选择图片”。")"""
assert s.count(old) == 1, "[48v12] Settings SettingsNote 锚点出现次数 != 1"
new = """            if (showLibrary) {
                WallpaperLibraryDialog(
                    onApply = { url ->
                        actions.setWallpaperUrl(url)
                        actions.setWallpaperEnabled(true)
                    },
                    onDismiss = { showLibrary = false },
                )
            }
""" + old
s = s.replace(old, new)
assert s.count("fun WallpaperLibraryDialog(") == 0, "[48v12] Settings 不应内含 Dialog 定义"
assert s.count("(") == s.count(")"), "[48v12] Settings 括号不平衡"
assert s.count("{") == s.count("}"), "[48v12] Settings 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v12] 设置页在线壁纸库入口已加")
PYEOF
fi
# 3p 收尾断言
grep -F -q "object WpApi" "${WP_LIB}" || die "3p 收尾：无 WallpaperLibrary.kt"
grep -F -q "在线壁纸库" "${WP_SETT}" || die "3p 收尾：设置页无在线壁纸库入口"
info "[48v12] 在线壁纸库已搬进 myMusic（3p 完成）"

# 3q. 补 MusicActions 的 4 个壁纸 setter 委托（2026-11-28 09:10 构建红根因）
#     （3o 只把 setter 加到了 MusicViewModel，Settings 调的是 actions（MusicActions，
#     AppUi.kt:121 的包装类，方法全是 fun setX = model.setX 委托），漏了这层，
#     故 SettingsSubScreens.kt:325/333/344/350/366/381 全报 Unresolved reference。
#     本步在 setBlurMode 之后补 4 行委托，与 3o 在 MusicViewModel 里的锚点同模式。）
AUI="app/src/main/java/com/github/mytv/music/ui/AppUi.kt"
if grep -F -q "fun setWallpaperEnabled(value: Boolean) = model.setWallpaperEnabled(value)" "${AUI}"; then
  info "MusicActions 壁纸 setter 已补，跳过"
else
  python3 - "${AUI}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = "    fun setBlurMode(value: com.github.mytv.music.ui.theme.BlurMode) = model.setBlurMode(value)\n"
assert s.count(old) == 1, "[48v13] AppUi setBlurMode 锚点出现次数 != 1"
assert "setWallpaperEnabled" not in s, "[48v13] setWallpaperEnabled 已存在"
new = (
    old
    + "    // [48v13] 自定义背景 setter（委托给 MusicViewModel，与 setBlurMode 同模式）\n"
    + "    fun setWallpaperEnabled(value: Boolean) = model.setWallpaperEnabled(value)\n"
    + "    fun setWallpaperUrl(value: String) = model.setWallpaperUrl(value)\n"
    + "    fun setWallpaperOpacity(value: Int) = model.setWallpaperOpacity(value)\n"
    + "    fun setWallpaperBlur(value: Int) = model.setWallpaperBlur(value)\n"
)
s = s.replace(old, new)
assert s.count("fun setWallpaperEnabled(value: Boolean) = model.setWallpaperEnabled(value)") == 1, "[48v13] setWallpaperEnabled 委托行出现次数 != 1"
assert s.count("fun setWallpaperUrl(value: String) = model.setWallpaperUrl(value)") == 1, "[48v13] setWallpaperUrl 委托行出现次数 != 1"
assert s.count("fun setWallpaperOpacity(value: Int) = model.setWallpaperOpacity(value)") == 1, "[48v13] setWallpaperOpacity 委托行出现次数 != 1"
assert s.count("fun setWallpaperBlur(value: Int) = model.setWallpaperBlur(value)") == 1, "[48v13] setWallpaperBlur 委托行出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v13] AppUi 括号不平衡"
assert s.count("{") == s.count("}"), "[48v13] AppUi 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v13] MusicActions 壁纸 setter 已补")
PYEOF
fi

# 3r. 设置页/我的/搜索根背景跟壁纸走（2026-11-28 用户定“设置页、我的、搜索一起改”）
#     （根因已核实：壁纸层本身在画（3o，AppNavigation 根部 Box 首个孩子），盖住它的是三处
#      不透明底色——① PageScaffold（Scaffolds.kt:83）的 Scaffold containerColor = surface，
#      所有设置子页与榜单/歌单都走它（ChartsScreen:179、PlaylistsScreen:185 各调一次
#      PageScaffold；设置子页走 SettingsPage → PageScaffold）；② LibraryScreen.kt:404
#      根部 FoldRow 的 surface（“我的”）；③ SearchScreen.kt:428 根部 Box 的 surface（“搜索”）。
#      纠正：ChartsScreen.kt:1114 的 0.78 是封面播放量小标签 PlayCountTag，不是页面背景，
#      榜单页之前也被盖住、看不到；改 PageScaffold 一处就连榜单一起修，不另加消费点。
#      做法：新增 LocalWallpaperOn（compositionLocalOf，默认 false；不用 static，
#      开关拨动时页面要重组），AppNavigation 在 CompositionLocalProvider 里按与壁纸层
#      相同的条件提供；三处根背景改成开着透明、关着回主题 surface；顶栏颜色不动（保可读性）；
#      Color.Transparent 是 UI_SPEC 允许的例外。仿真只验代码改得对，不验真机显示；编译由 CI 验。）
WP_WIN="app/src/main/java/com/github/mytv/music/ui/components/Window.kt"
WP_NAV="app/src/main/java/com/github/mytv/music/ui/AppNavigation.kt"
WP_SCAFF="app/src/main/java/com/github/mytv/music/ui/components/Scaffolds.kt"
WP_LIB="app/src/main/java/com/github/mytv/music/ui/library/LibraryScreen.kt"
WP_SRCH="app/src/main/java/com/github/mytv/music/ui/search/SearchScreen.kt"
if grep -F -q "val LocalWallpaperOn = compositionLocalOf { false }" "${WP_WIN}"; then
  info "LocalWallpaperOn 已定义，跳过"
else
  python3 - "${WP_WIN}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """val LocalAppWindow = staticCompositionLocalOf { AppWindow(DeviceKind.Phone, 400, 800) }"""
assert s.count(old) == 1, "[48v14] Window LocalAppWindow 锚点出现次数 != 1"
new = """val LocalAppWindow = staticCompositionLocalOf { AppWindow(DeviceKind.Phone, 400, 800) }

/** [48v14] 自定义背景是否在铺底：AppNavigation 按开关+已选图提供；设置页/我的/搜索根背景据此变透明。 */
val LocalWallpaperOn = compositionLocalOf { false }"""
s = s.replace(old, new)
assert s.count("val LocalWallpaperOn = compositionLocalOf { false }") == 1, "[48v14] LocalWallpaperOn 定义出现次数 != 1"
assert s.count("import androidx.compose.runtime.compositionLocalOf") == 1, "[48v14] Window 缺 compositionLocalOf import"
assert s.count("(") == s.count(")"), "[48v14] Window 括号不平衡"
assert s.count("{") == s.count("}"), "[48v14] Window 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v14] LocalWallpaperOn 已定义")
PYEOF
fi
if grep -F -q "LocalWallpaperOn provides" "${WP_NAV}"; then
  info "AppNavigation 已提供 LocalWallpaperOn，跳过"
else
  python3 - "${WP_NAV}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """import com.github.mytv.music.ui.components.LocalAppWindow"""
assert s.count(old) == 1, "[48v14] AppNavigation LocalAppWindow import 锚点出现次数 != 1"
new = """import com.github.mytv.music.ui.components.LocalAppWindow
import com.github.mytv.music.ui.components.LocalWallpaperOn"""
s = s.replace(old, new)
old = """state.appearance.wallpaperEnabled && state.appearance.wallpaperUrl.isNotBlank()"""
assert s.count(old) == 1, "[48v14] 依赖 3o 壁纸层未找到（3o 未跑？）"
old = """        LocalPlayerBottomChrome provides playerChrome,
    ) {"""
assert s.count(old) == 1, "[48v14] AppNavigation CompositionLocalProvider 锚点出现次数 != 1"
new = """        LocalPlayerBottomChrome provides playerChrome,
        // [48v14] 自定义背景开关：壁纸开着时设置页/我的/搜索根背景变透明（与壁纸层同条件）
        LocalWallpaperOn provides (state.appearance.wallpaperEnabled && state.appearance.wallpaperUrl.isNotBlank()),
    ) {"""
s = s.replace(old, new)
assert s.count("LocalWallpaperOn provides (state.appearance.wallpaperEnabled && state.appearance.wallpaperUrl.isNotBlank())") == 1, "[48v14] LocalWallpaperOn 提供值出现次数 != 1"
assert s.count("state.appearance.wallpaperEnabled && state.appearance.wallpaperUrl.isNotBlank()") == 2, "[48v14] 壁纸条件出现次数 != 2（壁纸层 + 提供值）"
assert s.count("(") == s.count(")"), "[48v14] AppNavigation 括号不平衡"
assert s.count("{") == s.count("}"), "[48v14] AppNavigation 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v14] AppNavigation 已提供 LocalWallpaperOn")
PYEOF
fi
if grep -F -q "LocalWallpaperOn.current" "${WP_SCAFF}"; then
  info "PageScaffold 根背景已跟壁纸走，跳过"
else
  python3 - "${WP_SCAFF}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """import androidx.compose.ui.Modifier"""
assert s.count(old) == 1, "[48v14] Scaffolds Modifier import 锚点出现次数 != 1"
new = """import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color"""
s = s.replace(old, new)
old = """    Scaffold(
        modifier = modifier.nestedScroll(scroll.nestedScrollConnection).semantics { paneTitle = title },
        containerColor = MaterialTheme.colorScheme.surface,"""
assert s.count(old) == 1, "[48v14] Scaffolds Scaffold containerColor 锚点出现次数 != 1"
new = """    Scaffold(
        modifier = modifier.nestedScroll(scroll.nestedScrollConnection).semantics { paneTitle = title },
        containerColor = if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surface, // [48v14] 壁纸开着时根背景透明，关着回主题底色"""
s = s.replace(old, new)
assert s.count("containerColor = if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surface,") == 1, "[48v14] Scaffolds 透明 containerColor 出现次数 != 1"
assert s.count("containerColor = MaterialTheme.colorScheme.surface,") == 1, "[48v14] Scaffolds 顶栏 containerColor 应仍为 1（未动顶栏）"
assert s.count("import androidx.compose.ui.graphics.Color") == 1, "[48v14] Scaffolds Color import 出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v14] Scaffolds 括号不平衡"
assert s.count("{") == s.count("}"), "[48v14] Scaffolds 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v14] PageScaffold 根背景已跟壁纸走")
PYEOF
fi
if grep -F -q "LocalWallpaperOn.current" "${WP_LIB}"; then
  info "LibraryScreen 根背景已跟壁纸走，跳过"
else
  python3 - "${WP_LIB}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
assert s.count("import androidx.compose.ui.graphics.Color") == 1, "[48v14] Library 缺 Color import"
old = """import com.github.mytv.music.ui.components.LocalOverlayPadding"""
assert s.count(old) == 1, "[48v14] Library LocalOverlayPadding import 锚点出现次数 != 1"
new = """import com.github.mytv.music.ui.components.LocalOverlayPadding
import com.github.mytv.music.ui.components.LocalWallpaperOn"""
s = s.replace(old, new)
old = """        modifier = Modifier.fillMaxSize().background(MaterialTheme.colorScheme.surface),"""
assert s.count(old) == 1, "[48v14] Library 根背景锚点出现次数 != 1"
new = """        modifier = Modifier.fillMaxSize().background(if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surface), // [48v14] 壁纸开着时根背景透明，关着回主题底色"""
s = s.replace(old, new)
assert s.count("background(if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surface)") == 1, "[48v14] Library 透明根背景出现次数 != 1"
assert s.count("import com.github.mytv.music.ui.components.LocalWallpaperOn") == 1, "[48v14] Library LocalWallpaperOn import 出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v14] Library 括号不平衡"
assert s.count("{") == s.count("}"), "[48v14] Library 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v14] LibraryScreen 根背景已跟壁纸走")
PYEOF
fi
if grep -F -q "LocalWallpaperOn.current" "${WP_SRCH}"; then
  info "SearchScreen 根背景已跟壁纸走，跳过"
else
  python3 - "${WP_SRCH}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """import androidx.compose.ui.graphics.SolidColor"""
assert s.count(old) == 1, "[48v14] Search SolidColor import 锚点出现次数 != 1"
new = """import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor"""
s = s.replace(old, new)
old = """import com.github.mytv.music.ui.components.LocalOverlayPadding"""
assert s.count(old) == 1, "[48v14] Search LocalOverlayPadding import 锚点出现次数 != 1"
new = """import com.github.mytv.music.ui.components.LocalOverlayPadding
import com.github.mytv.music.ui.components.LocalWallpaperOn"""
s = s.replace(old, new)
old = """            .fillMaxSize()
            .background(MaterialTheme.colorScheme.surface)
            .graphicsLayer {"""
assert s.count(old) == 1, "[48v14] Search 根背景锚点出现次数 != 1"
new = """            .fillMaxSize()
            .background(if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surface) // [48v14] 壁纸开着时根背景透明，关着回主题底色
            .graphicsLayer {"""
s = s.replace(old, new)
assert s.count("background(if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surface)") == 1, "[48v14] Search 透明根背景出现次数 != 1"
assert s.count("import androidx.compose.ui.graphics.Color") == 1, "[48v14] Search Color import 出现次数 != 1"
assert s.count("import com.github.mytv.music.ui.components.LocalWallpaperOn") == 1, "[48v14] Search LocalWallpaperOn import 出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v14] Search 括号不平衡"
assert s.count("{") == s.count("}"), "[48v14] Search 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v14] SearchScreen 根背景已跟壁纸走")
PYEOF
fi
# 3r 收尾断言：五文件各一标记在位 + 四 tab 根背景全覆盖
grep -F -q "val LocalWallpaperOn = compositionLocalOf { false }" "${WP_WIN}" || die "3r 收尾：Window.kt 无 LocalWallpaperOn"
grep -F -q "LocalWallpaperOn provides (state.appearance.wallpaperEnabled && state.appearance.wallpaperUrl.isNotBlank())" "${WP_NAV}" || die "3r 收尾：AppNavigation 未提供 LocalWallpaperOn"
grep -F -q "containerColor = if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surface," "${WP_SCAFF}" || die "3r 收尾：PageScaffold 未跟壁纸走"
grep -F -q "background(if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surface)" "${WP_LIB}" || die "3r 收尾：LibraryScreen 根背景未跟壁纸走"
grep -F -q "background(if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surface)" "${WP_SRCH}" || die "3r 收尾：SearchScreen 根背景未跟壁纸走"
info "[48v14] 设置页/我的/搜索根背景已跟壁纸走（3r 完成）"

# 3s. 当前壁纸看得见（2026-11-28 用户问“选中壁纸，当前壁纸能看到吗”，定“像音乐专区一样”）
#     （音乐专区做法已核实（39 脚本 HEAD 解码实测）：
#      ① LxWallpaperSettingsActivity.kt:398-438 “历史壁纸” LazyRow：84.dp 缩略图，
#      当前项 isCurrent = u == wpState.url，描边 Modifier.border(2.dp, musicColors().accent,
#      RoundedCornerShape(12.dp))；② 同文件 :258-278 渐变预设行同款描边；③ URL 文本框预填当前
#      wpState.url。④ 在线壁纸库 WallpaperLibraryActivity.kt 网格本身无任何选中标记（全文件
#      无 isCurrent/border），当前可见全靠设置页那一行。
#      myMusic 现状缺口（48v11/v12 实测）：设置页 WallpaperSettings 只有“已选图片”文字，
#      无当前壁纸预览图；在线库 Dialog 网格里与当前 wallpaperUrl 相同的那张无任何标记。
#      本步照搬音乐专区：① 设置段加当前壁纸预览——音乐专区历史行同款 84.dp 缩略图 +
#      2.dp primary 描边（myMusic 无 history 存储，故只画当前这一张，不新开历史键）；
#      ② 库网格加 isCurrent = item.large == currentUrl，同款 2.dp primary 描边（比对 large，
#      因 onApply 存的就是 large；本地 content:// 图永不命中，正确无标记）。渐变模式 myMusic
#      没有，不做。颜色一律走主题；仿真只验代码改得对，不验真机显示；编译由 CI 验。）
WP_SETT="app/src/main/java/com/github/mytv/music/ui/settings/SettingsSubScreens.kt"
WP_LIB="app/src/main/java/com/github/mytv/music/ui/settings/WallpaperLibrary.kt"
if grep -F -q "[48v15] 当前壁纸预览" "${WP_SETT}" 2>/dev/null; then
  info "设置页当前壁纸预览已加，跳过"
else
  python3 - "${WP_SETT}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """                if (appearance.wallpaperUrl.isNotBlank()) {
                    TextButton(onClick = { actions.setWallpaperUrl("") }) { Text("清除图片") }
                }
            }"""
assert s.count(old) == 1, "[48v15] Settings 清除图片行锚点出现次数 != 1"
new = old + """
            // [48v15] 当前壁纸预览（音乐专区 39 历史壁纸行同款：84.dp 缩略图，当前项 2.dp accent 描边）
            if (appearance.wallpaperUrl.isNotBlank()) {
                Box(
                    modifier = Modifier
                        .size(84.dp)
                        .clip(RoundedCornerShape(12.dp))
                        .background(MaterialTheme.colorScheme.surfaceContainerHigh)
                        .border(2.dp, MaterialTheme.colorScheme.primary, RoundedCornerShape(12.dp)),
                ) {
                    AsyncImage(
                        model = appearance.wallpaperUrl,
                        contentDescription = "当前壁纸",
                        contentScale = androidx.compose.ui.layout.ContentScale.Crop,
                        modifier = Modifier.fillMaxSize(),
                    )
                }
            }"""
s = s.replace(old, new)
assert s.count('contentDescription = "当前壁纸"') == 1, "[48v15] Settings 当前壁纸预览出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v15] Settings 括号不平衡"
assert s.count("{") == s.count("}"), "[48v15] Settings 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v15] 设置页当前壁纸预览已加")
PYEOF
fi
if grep -F -q "currentUrl = appearance.wallpaperUrl" "${WP_SETT}" 2>/dev/null; then
  info "在线壁纸库调用点已传当前壁纸，跳过"
else
  python3 - "${WP_SETT}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """            if (showLibrary) {
                WallpaperLibraryDialog(
                    onApply = { url ->"""
assert s.count(old) == 1, "[48v15] Settings 库调用点锚点出现次数 != 1"
new = """            if (showLibrary) {
                WallpaperLibraryDialog(
                    currentUrl = appearance.wallpaperUrl, // [48v15] 传当前壁纸供网格标出当前项
                    onApply = { url ->"""
s = s.replace(old, new)
assert s.count("currentUrl = appearance.wallpaperUrl") == 1, "[48v15] Settings 库调用点传参出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v15] Settings 括号不平衡"
assert s.count("{") == s.count("}"), "[48v15] Settings 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v15] 在线壁纸库调用点已传当前壁纸")
PYEOF
fi
if grep -F -q 'currentUrl: String = ""' "${WP_LIB}" 2>/dev/null; then
  info "在线壁纸库 Dialog 已有 currentUrl 参数，跳过"
else
  python3 - "${WP_LIB}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """fun WallpaperLibraryDialog(
    onApply: (String) -> Unit,
    onDismiss: () -> Unit,
) {"""
assert s.count(old) == 1, "[48v15] Library Dialog 签名锚点出现次数 != 1"
new = """fun WallpaperLibraryDialog(
    onApply: (String) -> Unit,
    onDismiss: () -> Unit,
    currentUrl: String = "", // [48v15] 当前壁纸 URL，供网格标出当前项（音乐专区 39 历史行同款）
) {"""
s = s.replace(old, new)
assert s.count('currentUrl: String = ""') == 1, "[48v15] Library currentUrl 参数出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v15] Library 括号不平衡"
assert s.count("{") == s.count("}"), "[48v15] Library 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v15] 在线壁纸库 Dialog 已加 currentUrl 参数")
PYEOF
fi
if grep -F -q "import androidx.compose.foundation.border" "${WP_LIB}" 2>/dev/null; then
  info "在线壁纸库 border import 已加，跳过"
else
  python3 - "${WP_LIB}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """import androidx.compose.foundation.background"""
assert s.count(old) == 1, "[48v15] Library background import 锚点出现次数 != 1"
new = """import androidx.compose.foundation.background
import androidx.compose.foundation.border"""
s = s.replace(old, new)
assert s.count("import androidx.compose.foundation.border") == 1, "[48v15] Library border import 出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v15] Library 括号不平衡"
assert s.count("{") == s.count("}"), "[48v15] Library 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v15] 在线壁纸库 border import 已加")
PYEOF
fi
if grep -F -q "val isCurrent = item.large == currentUrl" "${WP_LIB}" 2>/dev/null; then
  info "在线壁纸库网格当前项描边已加，跳过"
else
  python3 - "${WP_LIB}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = """                            items(items, key = { it.id }) { item ->
                                Card(shape = RoundedCornerShape(14.dp)) {"""
assert s.count(old) == 1, "[48v15] Library 网格卡片锚点出现次数 != 1"
new = """                            items(items, key = { it.id }) { item ->
                                val isCurrent = item.large == currentUrl // [48v15] 当前壁纸：与已存 wallpaperUrl 相同即当前项
                                Card(
                                    shape = RoundedCornerShape(14.dp),
                                    modifier = Modifier.then(if (isCurrent) Modifier.border(2.dp, scheme.primary, RoundedCornerShape(14.dp)) else Modifier),
                                ) {"""
s = s.replace(old, new)
assert s.count("val isCurrent = item.large == currentUrl") == 1, "[48v15] Library isCurrent 出现次数 != 1"
assert s.count("Modifier.then(if (isCurrent) Modifier.border(2.dp, scheme.primary, RoundedCornerShape(14.dp)) else Modifier)") == 1, "[48v15] Library 当前项描边出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v15] Library 括号不平衡"
assert s.count("{") == s.count("}"), "[48v15] Library 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v15] 在线壁纸库网格当前项描边已加")
PYEOF
fi
# 3s 收尾断言：两文件各标记在位
grep -F -q 'contentDescription = "当前壁纸"' "${WP_SETT}" || die "3s 收尾：设置页无当前壁纸预览"
grep -F -q "currentUrl = appearance.wallpaperUrl" "${WP_SETT}" || die "3s 收尾：库调用点未传当前壁纸"
grep -F -q 'currentUrl: String = ""' "${WP_LIB}" || die "3s 收尾：Dialog 无 currentUrl 参数"
grep -F -q "import androidx.compose.foundation.border" "${WP_LIB}" || die "3s 收尾：Library 无 border import"
grep -F -q "val isCurrent = item.large == currentUrl" "${WP_LIB}" || die "3s 收尾：网格无当前项判定"
info "[48v15] 当前壁纸已看得见（3s 完成）"

# 3t. 榜单页壁纸效果修（2026-11-28 用户定“效果不行”，附榜单页截图）
#     （截图问题：① PageScaffold 的 TopAppBar 还是不透明 surface，标题区与壁纸之间一条硬边
#     （3r 只改了 Scaffold containerColor、顶栏特意没动）；② 未选中的来源 pill 是透明底＋深字，
#     压在深色壁纸上看不清；③ 壁纸偏暗偏花，文字无罩纱。
#     做法：① 顶栏 containerColor 与 scrolledContainerColor 壁纸开着时都改透明（跟 Scaffold
#     容器同条件 LocalWallpaperOn.current），关着回 surface / surfaceContainer；② 在
#     Scaffold 内容区顶部加一道 surface 底色的竖向渐变罩纱（0.85→0.45→0，320dp），盖住顶栏＋
#     来源 pill 那一段，深字浅字都能读；罩纱只在壁纸开着时画，关壁纸时完全不画。颜色全走
#     MaterialTheme.colorScheme，不写死 Hex；不动榜单页业务逻辑与 MusicChip。
#     注意：罩纱是 Box 内先画的底层，content 后画在上层；高度 320dp 盖顶栏（展开约 150dp）＋
#     pill 行（约 48dp）＋余量。）
WP_SCAFF="app/src/main/java/com/github/mytv/music/ui/components/Scaffolds.kt"
if grep -F -q "scrolledContainerColor = if (LocalWallpaperOn.current) Color.Transparent" "${WP_SCAFF}"; then
  info "PageScaffold 顶栏与罩纱已跟壁纸走，跳过"
else
  python3 - "${WP_SCAFF}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
# 前置：依赖 3r（Color import 与 LocalWallpaperOn 须已在，3r 未跑时大声失败）
assert "import androidx.compose.ui.graphics.Color" in s, "[48v16] 依赖 3r：Scaffolds 缺 Color import（3r 未跑？）"
assert "LocalWallpaperOn.current" in s, "[48v16] 依赖 3r：Scaffolds 未见 LocalWallpaperOn（3r 未跑？）"
# 1) import：background / height / Brush（Color 与 LocalWallpaperOn 由 3r 已在）
for imp in [
    "import androidx.compose.foundation.background\n",
    "import androidx.compose.foundation.layout.height\n",
    "import androidx.compose.ui.graphics.Brush\n",
]:
    assert imp not in s, "[48v16] Scaffolds 已有 import: " + imp.strip()
    anchor = "import androidx.compose.foundation.layout.fillMaxWidth\n"
    assert s.count(anchor) == 1, "[48v16] Scaffolds fillMaxWidth import 锚点出现次数 != 1"
    s = s.replace(anchor, anchor + imp)
# 2) 顶栏颜色：两色壁纸开着都透明，关着回原值
old = """    val colors = TopAppBarDefaults.topAppBarColors(
        containerColor = MaterialTheme.colorScheme.surface,
        scrolledContainerColor = MaterialTheme.colorScheme.surfaceContainer,
    )"""
assert s.count(old) == 1, "[48v16] Scaffolds 顶栏颜色锚点出现次数 != 1"
new = """    val colors = TopAppBarDefaults.topAppBarColors(
        containerColor = if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surface, // [48v16] 壁纸开着时顶栏透明，关着回主题底色
        scrolledContainerColor = if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surfaceContainer, // [48v16] 滚动时同上，别只改一个
    )"""
s = s.replace(old, new)
# 3) 内容区顶部渐变罩纱：Box 包 content，罩纱先画在底层
old = """    ) { inner ->
        val direction = LocalLayoutDirection.current
        content(
            PaddingValues(
                start = inner.calculateStartPadding(direction),
                end = inner.calculateEndPadding(direction),
                top = inner.calculateTopPadding(),
                bottom = inner.calculateBottomPadding() + overlay.calculateBottomPadding() + 24.dp,
            ),
        )
    }"""
assert s.count(old) == 1, "[48v16] Scaffolds 内容区锚点出现次数 != 1"
new = """    ) { inner ->
        val direction = LocalLayoutDirection.current
        Box(Modifier.fillMaxSize()) {
            // [48v16] 壁纸开着时顶部渐变罩纱（surface 底色 0.85→0.45→0，320dp）：盖顶栏＋来源 pill，
            // 深字在深图上能读；关壁纸时不画。罩纱先画在底层，content 后画在上层。
            if (LocalWallpaperOn.current) {
                Box(
                    Modifier
                        .fillMaxWidth()
                        .height(320.dp)
                        .background(
                            Brush.verticalGradient(
                                0f to MaterialTheme.colorScheme.surface.copy(alpha = 0.85f),
                                0.7f to MaterialTheme.colorScheme.surface.copy(alpha = 0.45f),
                                1f to MaterialTheme.colorScheme.surface.copy(alpha = 0f),
                            ),
                        ),
                )
            }
            content(
                PaddingValues(
                    start = inner.calculateStartPadding(direction),
                    end = inner.calculateEndPadding(direction),
                    top = inner.calculateTopPadding(),
                    bottom = inner.calculateBottomPadding() + overlay.calculateBottomPadding() + 24.dp,
                ),
            )
        }
    }"""
s = s.replace(old, new)
assert s.count("containerColor = if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surface, // [48v16]") == 1, "[48v16] 顶栏 containerColor 出现次数 != 1"
assert s.count("scrolledContainerColor = if (LocalWallpaperOn.current) Color.Transparent else MaterialTheme.colorScheme.surfaceContainer, // [48v16]") == 1, "[48v16] 顶栏 scrolledContainerColor 出现次数 != 1"
assert s.count("Brush.verticalGradient(") == 1, "[48v16] 渐变罩纱出现次数 != 1"
assert s.count("import androidx.compose.foundation.background") == 1, "[48v16] background import 出现次数 != 1"
assert s.count("import androidx.compose.foundation.layout.height") == 1, "[48v16] height import 出现次数 != 1"
assert s.count("import androidx.compose.ui.graphics.Brush") == 1, "[48v16] Brush import 出现次数 != 1"
assert s.count("(") == s.count(")"), "[48v16] Scaffolds 括号不平衡"
assert s.count("{") == s.count("}"), "[48v16] Scaffolds 花括号不平衡"
open(path, "w", encoding="utf-8").write(s)
print("[48v16] PageScaffold 顶栏透明＋顶部渐变罩纱已加")
PYEOF
fi
# 3t 收尾断言
grep -F -q "scrolledContainerColor = if (LocalWallpaperOn.current) Color.Transparent" "${WP_SCAFF}" || die "3t 收尾：顶栏 scrolledContainerColor 未跟壁纸走"
grep -F -q "Brush.verticalGradient(" "${WP_SCAFF}" || die "3t 收尾：顶部渐变罩纱未加"
info "[48v16] 榜单页壁纸效果已修（3t 完成）"

# 3u. QQ 扫码登录容错加固（2026-11-28 11:14 用户定“修”，[48v17]）
#     （用户报“qq login missing p_skey”：扫码轮询已成功、拿到跳转地址，但跟完跳转链后
#     cookie 里没有 p_skey。只改 QQProvider.kt 两处，不动登录流程与 WebView 通道：
#     ① followQQRedirects 的 maxHops 8→16，跳转链变长时不再半路停；
#     ② p_skey 缺失的报错带上已攒到的 cookie 名（只写名、不写值），下次再失败截图里
#     就能看到链跟到了哪一步。注意：QQ 扫码无法本地复现（要真号真扫），这步是加固＋
#     留诊断，不是包治；上游 v1.1.93 的 12 个 commit 全是收藏同步、没动登录流程。）
QQP="app/src/main/java/com/github/mytv/music/data/native/QQProvider.kt"
if grep -F -q "maxHops: Int = 16" "${QQP}"; then
  info "QQ 扫码登录容错已加，跳过"
else
  python3 - "${QQP}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
# 注意：QQProvider.kt 原文本身花括号 naive 计数就不平衡（597/596，字符串模板所致），
# 故不用绝对平衡断言，改用差值断言：本次改动只加成对括号，{ 与 } 的差值、( 与 ) 的差值必须不变
brace_diff = s.count("{") - s.count("}")
paren_diff = s.count("(") - s.count(")")
old = "        maxHops: Int = 8,\n"
assert s.count(old) == 1, "[48v17] followQQRedirects maxHops 锚点出现次数 != 1"
new = "        maxHops: Int = 16,\n"
s = s.replace(old, new)
old = "            if (pSkey.isEmpty()) return QRCheckResult(\"failed\", \"qq login missing p_skey\", \"\")\n"
assert s.count(old) == 1, "[48v17] p_skey 报错锚点出现次数 != 1"
new = (
    "            if (pSkey.isEmpty()) {\n"
    "                // [48v17] 报错带已攒到的 cookie 名（只写名、不写值），下次再失败截图就能看到链跟到了哪一步\n"
    "                val got = cookies.keys.filter { cookies[it].orEmpty().isNotBlank() }\n"
    "                val hint = if (got.isEmpty()) \"(cookies: none)\" else \"(cookies: \" + got.joinToString(\",\") + \")\"\n"
    "                return QRCheckResult(\"failed\", \"qq login missing p_skey $hint\", \"\")\n"
    "            }\n"
)
s = s.replace(old, new)
assert s.count("maxHops: Int = 16") == 1, "[48v17] maxHops 16 出现次数 != 1"
assert s.count("qq login missing p_skey $hint") == 1, "[48v17] p_skey 报错新行出现次数 != 1"
assert s.count("qq login missing p_skey") == 1, "[48v17] p_skey 报错出现次数 != 1"
assert s.count("{") - s.count("}") == brace_diff, "[48v17] QQProvider 花括号差值变了"
assert s.count("(") - s.count(")") == paren_diff, "[48v17] QQProvider 圆括号差值变了"
open(path, "w", encoding="utf-8").write(s)
print("[48v17] QQ 扫码登录容错已加")
PYEOF
fi
# 3u 收尾断言
grep -F -q "maxHops: Int = 16" "${QQP}" || die "3u 收尾：maxHops 未改 16"
grep -F -q "qq login missing p_skey \$hint" "${QQP}" || die "3u 收尾：p_skey 报错未带 cookie 名"
grep -F -q "cookies: none" "${QQP}" || die "3u 收尾：无 cookie 的 hint 未加"
info "[48v17] QQ 扫码登录容错已加固（3u 完成）"

# 3v. QQ 扫码登录绕过 p_skey（2026-11-28 13:11 用户截图诊断，[48v18]）
#     （48v17 的诊断已生效：报错里 18 个 cookie 有 pt_oauth_token（链已走到 graph.qq.com 的
#     OAuth 环节）与 superuin/supertoken/superkey/pt2gguin（ptlogin 认证本身成功），但 p_skey
#     与 skey 都没有。根因假说：OAuth 的 code 其实已经在跳转链的终点 URL 里了，但代码没去取——
#     QQ_OAUTH_REDIRECT_URI 是 y.qq.com/portal/wx_redirect.html（静态页，OkHttp 不执行 JS），
#     authorize 成功后 302 回跳到它并在 query 里带 code，链会在这里停住，finalUrl 里应保留 code；
#     但 finishQqLogin 把 followQQRedirects 的返回值直接丢了，只拿 cookie 去调 authorizeQQMusicLogin，
#     后者又要拿 p_skey 算 g_tk 再调一次 authorize 拿 code——p_skey 没有就死在这里。
#     而 code 换 qm_keyst 那段（musicu.fcg，QQConnectLogin.LoginServer.QQLogin）本身不需要 p_skey。
#     本步只改 QQProvider.kt：① finishQqLogin 接住 finalUrl 取 code 传给 authorizeQQMusicLogin
#     （新可选参数 preCode，默认空）；② 有 preCode 时跳过 p_skey 检查与 authorize POST，直接用
#     preCode 走 musicu.fcg 换 key；无 preCode 时走原有流程一字不动。若终点 URL 里没 code，
#     流程原样回落到 p_skey 路径，不会更坏。注意：QQ 扫码无法本地复现，只能等用户装机实测。）
QQP="app/src/main/java/com/github/mytv/music/data/native/QQProvider.kt"
if grep -F -q 'preCode: String = ""' "${QQP}"; then
  info "QQ 扫码登录绕过 p_skey 已加，跳过"
else
  python3 - "${QQP}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
# 注意：QQProvider.kt 原文本身花括号 naive 计数就不平衡（597/596，字符串模板所致），
# 故不用绝对平衡断言，改用差值断言：本次改动只加成对括号，{ 与 } 的差值、( 与 ) 的差值必须不变
brace_diff = s.count("{") - s.count("}")
paren_diff = s.count("(") - s.count(")")
# 依赖 3u：p_skey 报错已是多行块形式（3u 未跑时下面锚点为 0，直接大声失败）
assert s.count("            if (pSkey.isEmpty()) {\n") == 1, "[48v18] 依赖 3u：p_skey 检查行不是 3u 之后的多行块形式"
# 1. finishQqLogin：接住 finalUrl，取 code 传给 authorizeQQMusicLogin
old = "            followQQRedirects(redirectUrl, cookies, \"https://xui.ptlogin2.qq.com/\")\n            authorizeQQMusicLogin(cookies, message)\n"
assert s.count(old) == 1, "[48v18] finishQqLogin 锚点出现次数 != 1"
new = (
    "            val finalUrl = followQQRedirects(redirectUrl, cookies, \"https://xui.ptlogin2.qq.com/\")\n"
    "            // [48v18] 绕过 p_skey：OAuth authorize 成功后 302 回跳到 wx_redirect.html 并在 query 里带 code，\n"
    "            // 终点 URL 里就可能已有 code；先取它，取到就不用再走 p_skey → authorize 拿 code 那段\n"
    "            val preCode = uriQueryValue(runCatching { URI(finalUrl) }.getOrNull() ?: URI(QQ_OAUTH_AUTHORIZE), \"code\")\n"
    "                .ifEmpty {\n"
    "                    Regex(\"[?&]code=([^&\\\"'\\\\s]+)\").find(finalUrl)?.groupValues?.get(1).orEmpty()\n"
    "                }\n"
    "            authorizeQQMusicLogin(cookies, message, preCode)\n"
)
s = s.replace(old, new)
# 2. authorizeQQMusicLogin 签名加可选参数 preCode
old = "    private suspend fun authorizeQQMusicLogin(\n        cookies: MutableMap<String, String>,\n        message: String,\n    ): QRCheckResult {\n"
assert s.count(old) == 1, "[48v18] authorizeQQMusicLogin 签名锚点出现次数 != 1"
new = "    private suspend fun authorizeQQMusicLogin(\n        cookies: MutableMap<String, String>,\n        message: String,\n        preCode: String = \"\",\n    ): QRCheckResult {\n"
s = s.replace(old, new)
# 3. p_skey 检查：有 preCode 时不报缺失，直接往下走 preCode 分支
old = "            if (pSkey.isEmpty()) {\n"
assert s.count(old) == 1, "[48v18] p_skey 检查行锚点出现次数 != 1"
new = "            if (pSkey.isEmpty() && preCode.isBlank()) {\n"
s = s.replace(old, new)
# 4. 有 preCode 时跳过 authorize POST：把 form→code 提取整段包进 else（按行缩进，不重打正文）
lines = s.splitlines(keepends=True)
assert sum(1 for l in lines if "val code = uriQueryValue" in l) == 1, "[48v18] val code 提取行不是 1 处"
start = next(i for i, l in enumerate(lines) if l == "            val form = linkedMapOf(\n")
assert lines[start + 1] == "                \"response_type\" to \"code\",\n", "[48v18] form 下一行不是 response_type"
code_idx = next(i for i, l in enumerate(lines) if "val code = uriQueryValue(runCatching { URI(landing) }" in l)
assert lines[code_idx + 1].strip() == ".ifEmpty {", "[48v18] code 提取下一行不是 .ifEmpty"
assert "Regex(" in lines[code_idx + 2] and "authorize.body" in lines[code_idx + 2], "[48v18] code 提取正则行不对"
assert lines[code_idx + 3] == "                }\n", "[48v18] code 提取收尾行不对"
header = [
    "            // [48v18] 有 preCode 时跳过 authorize POST，直接用 preCode 换 key；没有时走原有流程\n",
    "            val code = if (preCode.isNotBlank()) {\n",
    "                preCode.trim()\n",
    "            } else {\n",
]
for i in range(start, code_idx + 4):
    lines[i] = "    " + lines[i]
lines[code_idx] = lines[code_idx].replace("val code = uriQueryValue", "uriQueryValue", 1)
lines = lines[:start] + header + lines[start:code_idx + 4] + ["            }\n"] + lines[code_idx + 4:]
s = "".join(lines)
assert s.count("val finalUrl = followQQRedirects") == 1, "[48v18] finalUrl 出现次数 != 1"
assert s.count("preCode: String = \"\"") == 1, "[48v18] preCode 参数出现次数 != 1"
assert s.count("if (pSkey.isEmpty() && preCode.isBlank()) {") == 1, "[48v18] p_skey 检查新行出现次数 != 1"
assert s.count("val code = if (preCode.isNotBlank()) {") == 1, "[48v18] preCode 分支出现次数 != 1"
assert s.count("authorizeQQMusicLogin(cookies, message, preCode)") == 1, "[48v18] 新调用出现次数 != 1"
assert s.count("authorizeQQMusicLogin(cookies, message)") == 0, "[48v18] 旧调用仍在"
assert s.count("val code = uriQueryValue(runCatching { URI(landing) }") == 0, "[48v18] 旧 val code 行仍在"
assert s.count("qq login missing p_skey $hint") == 1, "[48v18] 3u 的 p_skey 报错被动了"
assert s.count("{") - s.count("}") == brace_diff, "[48v18] QQProvider 花括号差值变了"
assert s.count("(") - s.count(")") == paren_diff, "[48v18] QQProvider 圆括号差值变了"
open(path, "w", encoding="utf-8").write(s)
print("[48v18] QQ 扫码登录绕过 p_skey 已加")
PYEOF
fi
# 3v 收尾断言
grep -F -q "val finalUrl = followQQRedirects" "${QQP}" || die "3v 收尾：finishQqLogin 未接 finalUrl"
grep -F -q 'preCode: String = ""' "${QQP}" || die "3v 收尾：authorizeQQMusicLogin 未加 preCode 参数"
grep -F -q "val code = if (preCode.isNotBlank())" "${QQP}" || die "3v 收尾：preCode 分支未加"
grep -F -q "authorizeQQMusicLogin(cookies, message, preCode)" "${QQP}" || die "3v 收尾：finishQqLogin 未传 preCode"
info "[48v18] QQ 扫码登录绕过 p_skey 已加（3v 完成）"

# 3w. QQ 扫码登录 WebView 通道：页面死后重开（2026-11-28 19:13 用户报“登录页已关闭，
#     请重试”，[48v19]）
#     （用户切到 QQ 扫码、App 进后台，系统重建 Activity 后 QQLoginPage 的旧页就废了
#     （isAlive 要求仍挂在当前前台 Activity 实例上），回来轮询时 checkQqWebLogin
#     直接报“登录页已关闭，请重试”。这次走的是 WebView 通道（原生通道报的是 p_skey
#     错），48v18 只修原生通道，不管这条路，48v18 本身没动 WebView，不要赖它。
#     只改 QQProvider.kt 的 checkQqWebLogin 一处：页面已死时先试 QQLoginPage.begin
#     重开一页（begin 会销毁旧页、等新码就绪；runCatching 包住，失败得 false），
#     重开成功就继续往下走原有流程（后面的换图逻辑会把新码回给界面，用户扫新码即可）；
#     重开失败才返回原报错，一字不动。注意：QQ 扫码无法本地复现（要真号真扫），重开后
#     能不能登上、切 QQ 回来会不会再死，只能等用户装机实测；重开失败时行为与原来一致，
#     不会更坏。）
if grep -F -q "QQLoginPage.begin(qqLoginPageUrl())" "${QQP}"; then
  info "QQ 登录页死后重开已加，跳过"
else
  python3 - "${QQP}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
brace_diff = s.count("{") - s.count("}")
paren_diff = s.count("(") - s.count(")")
old = """        // Activity 重建过，旧页面已经废了：明说，别让用户干等到超时
        if (!QQLoginPage.isAlive()) return QRCheckResult("failed", "登录页已关闭，请重试", "")
"""
assert s.count(old) == 1, "[48v19] checkQqWebLogin 页面已死锚点出现次数 != 1"
assert "QQLoginPage.begin(qqLoginPageUrl())" not in s, "[48v19] 重开调用已存在"
new = """        // Activity 重建过，旧页面已经废了：先试着重开一页（切 QQ 扫码回来常撞上这个），
        // 重开成功就继续往下走（后面的换图逻辑会把新码回给界面）；重开失败才报关闭
        if (!QQLoginPage.isAlive()) {
            val reopened = runCatching { QQLoginPage.begin(qqLoginPageUrl()) }.getOrDefault(false)
            if (!reopened) return QRCheckResult("failed", "登录页已关闭，请重试", "")
        }
"""
s = s.replace(old, new)
assert s.count("QQLoginPage.begin(qqLoginPageUrl())") == 1, "[48v19] 重开调用出现次数 != 1"
assert s.count('if (!reopened) return QRCheckResult("failed", "登录页已关闭，请重试", "")') == 1, "[48v19] 重开失败报错出现次数 != 1"
assert s.count('if (!QQLoginPage.isAlive()) return QRCheckResult("failed", "登录页已关闭，请重试", "")') == 0, "[48v19] 旧单行报错仍在"
assert s.count("{") - s.count("}") == brace_diff, "[48v19] QQProvider 花括号差值变了"
assert s.count("(") - s.count(")") == paren_diff, "[48v19] QQProvider 圆括号差值变了"
open(path, "w", encoding="utf-8").write(s)
print("[48v19] QQ 登录页死后重开已加")
PYEOF
fi
# 3w 收尾断言
grep -F -q "QQLoginPage.begin(qqLoginPageUrl())" "${QQP}" || die "3w 收尾：checkQqWebLogin 未加页面重开"
grep -F -q 'if (!reopened) return QRCheckResult("failed", "登录页已关闭，请重试", "")' "${QQP}" || die "3w 收尾：重开失败报错未加"
info "[48v19] QQ 登录页死后重开已加（3w 完成）"

# 3x. 移植说明卡片改名：AVBox -> HarBox（2026-12-01 用户定改名 HarBox，截图问“这里怎么还出现avbox”）
#     （v2 卡片文案写死“AVBox 主体植入 / 宿主 AVBox”，01 只改 strings.xml 够不着这里；
#      v3 只把版本号改动态，AVBox 字样原样留下来了。v20 在最终 AboutScreen.kt 上把两处
#      AVBox 换成 HarBox；其余 AVBox 注释/代码引用不动，不是用户可见文案。）
ABOUT20="app/src/main/java/com/github/mytv/music/ui/settings/AboutScreen.kt"
if grep -F -q "HarBox 主体植入" "${ABOUT20}"; then
  info "TransplantCard 已是 HarBox，跳过"
else
  python3 - "${ABOUT20}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old1 = "由 AVBox 主体植入"
assert s.count(old1) == 1, "[48v20] “由 AVBox 主体植入”出现次数 != 1"
s = s.replace(old1, "由 HarBox 主体植入")
old2 = "是宿主 AVBox 的版本"
assert s.count(old2) == 1, "[48v20] “是宿主 AVBox 的版本”出现次数 != 1"
s = s.replace(old2, "是宿主 HarBox 的版本")
open(path, "w", encoding="utf-8").write(s)
print("[48v20] TransplantCard 已改名 HarBox")
PYEOF
fi
# 3x 收尾断言
grep -F -q "HarBox 主体植入" "${ABOUT20}" || die "3x 收尾：TransplantCard 未改 HarBox 主体植入"
grep -F -q "是宿主 HarBox 的版本" "${ABOUT20}" || die "3x 收尾：TransplantCard 未改宿主 HarBox"
if grep -F -q "AVBox 主体植入" "${ABOUT20}"; then die "3x 收尾：TransplantCard 仍有 AVBox 主体植入"; fi
if grep -F -q "宿主 AVBox" "${ABOUT20}"; then die "3x 收尾：TransplantCard 仍有宿主 AVBox"; fi

# 3y. 关于页隐藏构建号（2026-12-01 用户问“构建747能不能不显示”）
#     （页眉副标题、myMusic 下方版本行、移植说明卡片第三句都带“（构建 N）”；
#      更新提示两处（有新版本/发现新版本）也一并去掉，更新虽已关闭、永不显示，
#      留着格式不一致。改后只显示版本号，不动 versionCode 本身。）
ABOUT21="app/src/main/java/com/github/mytv/music/ui/settings/AboutScreen.kt"
if ! grep -F -q "（构建" "${ABOUT21}"; then
  info "AboutScreen 已无构建号显示，跳过"
else
  python3 - "${ABOUT21}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
pairs = [
    ("版本 ${update.currentVersionName.ifBlank { \"1.0\" }}（构建 ${update.currentVersionCode}）", "版本 ${update.currentVersionName.ifBlank { \"1.0\" }}"),
    ("版本 ${versionName.ifBlank { \"1.0\" }}（构建 $versionCode） · AGPL-3.0", "版本 ${versionName.ifBlank { \"1.0\" }} · AGPL-3.0"),
    ("· 上方版本号 $versionName（构建 $versionCode）是宿主 HarBox 的版本", "· 上方版本号 $versionName 是宿主 HarBox 的版本"),
    ("有新版本 ${info.versionName}（构建 ${info.versionCode}）", "有新版本 ${info.versionName}"),
    ("发现新版本 ${info.versionName}（构建 ${info.versionCode}）", "发现新版本 ${info.versionName}"),
]
for old, new in pairs:
    assert s.count(old) == 1, "[48v21] 锚点出现次数 != 1：" + old
    s = s.replace(old, new)
assert "（构建" not in s, "[48v21] 仍有构建号残留"
open(path, "w", encoding="utf-8").write(s)
print("[48v21] AboutScreen 构建号已隐藏")
PYEOF
fi
# 3y 收尾断言
if grep -F -q "（构建" "${ABOUT21}"; then die "3y 收尾：AboutScreen 仍有构建号显示"; fi
grep -F -q 'subtitle = "版本 ${update.currentVersionName.ifBlank { "1.0" }}")' "${ABOUT21}" || die "3y 收尾：页眉副标题未改"
grep -F -q '"版本 ${versionName.ifBlank { "1.0" }} · AGPL-3.0"' "${ABOUT21}" || die "3y 收尾：版本行未改"
grep -F -q '· 上方版本号 $versionName 是宿主 HarBox 的版本' "${ABOUT21}" || die "3y 收尾：卡片第三句未改"

# 3z. 车载蓝牙歌词改位：歌词改到歌名位置、歌手行改显示歌名（2026-12-01 用户定，配音乐专区 43 v4）
#     （现状：syncNotificationLyrics 每 100ms 取当前歌词行，setMediaArtist 只换 artist（歌词借歌手行），
#      歌名不动；车上歌手行字太小、看不清。改法：setMediaArtist 改成 setMediaTitleAndArtist，
#      同时换 title 与 artist——有歌词行时 TITLE 写歌词行、ARTIST 写歌名；无歌词行/开关关时
#      TITLE 写歌名、ARTIST 写歌手名；HLS/DASH 跳过、切歌与无歌词时恢复的逻辑不动；开关默认开不动。）
NLF="app/src/main/java/com/github/mytv/music/playback/NotificationLyrics.kt"
if grep -F -q "[48v22]" "${NLF}"; then
  info "车载歌词已改歌名位置，跳过"
else
  python3 - "${NLF}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = "        artist = if (mode == NotificationLyricsMode.ReplaceArtist && lyric.isNotEmpty()) lyric else artist,"
assert s.count(old) == 1, "[48v22] resolveNotificationLyricsMetadata artist 锚点出现次数 != 1"
new = "        artist = when { // [48v22] 歌词占歌名位置时歌手行显示歌名\n            mode == NotificationLyricsMode.ReplaceArtist && lyric.isNotEmpty() -> lyric\n            mode == NotificationLyricsMode.ReplaceTitle && lyric.isNotEmpty() -> title\n            else -> artist\n        },"
s = s.replace(old, new)
assert s.count("[48v22]") == 1
assert s.count("{") == s.count("}")
assert s.count("(") == s.count(")")
open(path, "w", encoding="utf-8").write(s)
print("[48v22] 车载歌词已改歌名位置（ReplaceTitle 歌手行显示歌名）")
PYEOF
fi
grep -F -q "mode == NotificationLyricsMode.ReplaceTitle && lyric.isNotEmpty() -> title" "${NLF}" || die "3z 收尾：歌词行写 TITLE 未落位"

info "== 4. Application 合并 =="
# 4a. MyMusicApp 加 open（myMusic 侧，[已核实]：本地同提交 clone 直读 MyMusicApp.kt:50，
#     类声明为 class MyMusicApp : Application()，上方有 @OptIn(UnstableApi::class)）
MYAPP="app/src/main/java/com/github/mytv/music/MyMusicApp.kt"
if grep -F -q "open class MyMusicApp : Application()" "${MYAPP}"; then
  info "MyMusicApp 已是 open，跳过"
else
  assert_count "${MYAPP}" "class MyMusicApp : Application()" 1 "MyMusicApp 类声明"
  python3 - "${MYAPP}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = "class MyMusicApp : Application()"
new = "open class MyMusicApp : Application()"
assert s.count(old) == 1, "MyMusicApp 类声明出现次数 != 1"
s = s.replace(old, new)
open(path, "w", encoding="utf-8").write(s)
print("[48] MyMusicApp 已加 open")
PYEOF
fi

# 4b. .base.App 继承 MyMusicApp（AVBox 侧，[已核实]：G1G6 §2，HEAD App.kt 类声明
#     class App : Application()；包名 com.github.avbox.osc，文件在 base/App.kt）
APPKT="app/src/main/java/com/github/avbox/osc/base/App.kt"
[ -f "${APPKT}" ] || die "App.kt 不在 ${APPKT}（包名已改？G1G6 称 HEAD 包名为 com.github.avbox.osc）"
if grep -F -q "class App : MyMusicApp()" "${APPKT}"; then
  info ".base.App 已继承 MyMusicApp，跳过类声明改动"
else
  assert_count "${APPKT}" "class App : Application()" 1 "App 类声明"
  python3 - "${APPKT}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old_decl = "class App : Application()"
new_decl = "class App : MyMusicApp()"
assert s.count(old_decl) == 1, "App 类声明出现次数 != 1"
s = s.replace(old_decl, new_decl)
if "import android.app.Application" in s:
    assert s.count("import android.app.Application") == 1, "import android.app.Application 出现次数 != 1"
    s = s.replace("import android.app.Application", "import com.github.mytv.music.MyMusicApp")
    print("[48] App.kt：import android.app.Application 已换成 MyMusicApp")
else:
    lines = s.split("\n")
    pkg_idx = [i for i, ln in enumerate(lines) if ln.startswith("package ")]
    assert len(pkg_idx) == 1, "package 行不是唯一"
    lines.insert(pkg_idx[0] + 1, "import com.github.mytv.music.MyMusicApp")
    s = "\n".join(lines)
    print("[48] App.kt：已在 package 行后插入 import MyMusicApp")
open(path, "w", encoding="utf-8").write(s)
print("[48] .base.App 已继承 MyMusicApp")
PYEOF
fi

# 4c. super.onCreate() 落点：从 onCreate 开头移到 initParams() 之后、HttpClients.init() 之前
#     [已核实]：G1G6 §2.2，HEAD App.kt onCreate：super.onCreate() 在首行，
#     initParams() 在 BootGuard.install() 之后、Probe.trace("boot:httpClients") 之前。
#     边缘风险（G1G6）：BootGuard 是 jar 源启动看门狗，com.github.mytv.music.* 不在其忽略前缀里；
#     myMusic 崩溃会被判源相关而写 marker，jar 加载期累计 3 次可能误禁用该 jar 源。
#     列入首启验收检查项（见 STAGE48_WRITE.md），不是本脚本的否决项。
if grep -F -q 'super.onCreate()  // [48v1]' "${APPKT}"; then
  info "super.onCreate() 已移到 initParams() 之后，跳过"
else
  assert_count "${APPKT}" "super.onCreate()" 1 "App.kt super.onCreate()"
  assert_count "${APPKT}" 'bootMark("initParams")' 1 "App.kt bootMark initParams"
  python3 - "${APPKT}" <<'PYEOF'
import sys
path = sys.argv[1]
lines = open(path, encoding="utf-8").read().split("\n")
idx_super = [i for i, ln in enumerate(lines) if "super.onCreate()" in ln]
assert len(idx_super) == 1, "super.onCreate() 行数 != 1"
del lines[idx_super[0]]
idx_init = [i for i, ln in enumerate(lines) if 'bootMark("initParams")' in ln]
assert len(idx_init) == 1, 'bootMark("initParams") 行数 != 1'
indent = lines[idx_init[0]][:len(lines[idx_init[0]]) - len(lines[idx_init[0]].lstrip())]
insert = indent + "super.onCreate()  // [48v1] MyMusicApp.onCreate：CrashReporter -> Room -> PlaybackService 等"
lines.insert(idx_init[0] + 1, insert)
open(path, "w", encoding="utf-8").write("\n".join(lines))
print("[48] super.onCreate() 已移到 initParams() 之后")
PYEOF
fi
# 4d. 收尾断言
assert_count "${APPKT}" "class App : MyMusicApp()" 1 "App 继承 MyMusicApp"
assert_count "${APPKT}" "super.onCreate()" 1 "App.kt super.onCreate() 唯一"
assert_count "${APPKT}" "import com.github.mytv.music.MyMusicApp" 1 "App.kt import MyMusicApp"
info "Application 合并完成"

# ============ 5. Tab 入口 MYMUSIC —— [48v2] 原样嵌入 ============
# 以下为 stage48/tab_entry_v2.sh 原样嵌入（仅去掉独立脚本的 shebang / set -e /
# SCRIPT_DIR / cd avbox——父脚本已做 set -e 且已 cd 到 avbox/；其余逻辑与注释逐字保留）。
# 两态仿真（2026-11-27）：05 跑过与没跑各首跑 exit 0 + 幂等二跑零改动 + 反向 exit 1，
# 共 4 个反向，全部通过。改锚说明见 tab_entry_v2.sh 头部注释。
info "== 5. Tab 入口 MYMUSIC [48v2] =="
MS=app/src/main/java/com/github/avbox/osc/ui/page/MainScreen.kt
SX=app/src/main/res/values/strings.xml
ICON_SRC=app/src/main/res/drawable/ic_music_page.xml
ICON_DST=app/src/main/res/drawable/ic_tab_mymusic.xml

# ---- 前置断言（HEAD 原生项，不依赖 05）----
for f in "$MS" "$SX" "$ICON_SRC"; do
    [ -f "$f" ] || { echo "[48v2] 缺失前置文件: $f" >&2; exit 1; }
done
# SETTINGS 枚举行（HEAD 原生，G1G6 §4.1 L90-95）必须唯一存在
[ "$(grep -c 'SETTINGS(R.string.tab_mine' "$MS")" = "1" ] || { echo "[48v2] MainScreen.kt 未见唯一 SETTINGS 枚举行" >&2; exit 1; }
# AppTab.SETTINGS -> 内容分支（HEAD 原生，G1G6 §4.1 L315-320）必须唯一存在
[ "$(grep -c 'AppTab.SETTINGS ->' "$MS")" = "1" ] || { echo "[48v2] MainScreen.kt 未见唯一 AppTab.SETTINGS 分支" >&2; exit 1; }
# tab_mine 字符串行（HEAD 原生，G1G6 §6 L207）必须唯一存在
[ "$(grep -c 'name="tab_mine"' "$SX")" = "1" ] || { echo "[48v2] strings.xml 未见唯一 tab_mine 行" >&2; exit 1; }

# ---- 1. MainScreen.kt：枚举 + 内容分支（python 做，避免 bash 引号问题）----
python3 - "$MS" <<'PYEOF'
import sys

ms_file = sys.argv[1]
with open(ms_file, 'r', encoding='utf-8') as f:
    lines = f.read().split('\n')

# 1a. AppTab 枚举加 MYMUSIC（插在 SETTINGS 行之后，即枚举末尾；行定位，不依赖后继项）
#     [48v2] 改锚：原 [48v1] 锚 MUSIC 行（05 产物），现锚 SETTINGS 行（HEAD 原生）
if any('MYMUSIC(R.string.tab_mymusic' in ln for ln in lines):
    print("[48v2] 枚举 MYMUSIC 已存在，跳过")
else:
    idx = [i for i, ln in enumerate(lines) if 'SETTINGS(R.string.tab_mine' in ln]
    assert len(idx) == 1, f"[48v2] SETTINGS 枚举行不是唯一：{len(idx)} 行"
    i = idx[0]
    indent = lines[i][:len(lines[i]) - len(lines[i].lstrip())]
    lines.insert(i + 1, indent + 'MYMUSIC(R.string.tab_mymusic, R.drawable.ic_tab_mymusic), // [48v2]')
    print("[48v2] 枚举 MYMUSIC 已添加")

# 1b. 内容分支：点按钮起 myMusic MainActivity（无 extras；类名用全限定，
#     避开与 AVBox 自身 com.github.avbox.osc.ui.MainActivity 的 import 冲突）
#     [48v2] 改锚：原 [48v1] 锚 AppTab.MUSIC -> 分支（05 产物），现锚 AppTab.SETTINGS -> 分支（HEAD 原生）
if any('AppTab.MYMUSIC ->' in ln for ln in lines):
    print("[48v2] 内容分支 MYMUSIC 已存在，跳过")
else:
    idx = [i for i, ln in enumerate(lines) if 'AppTab.SETTINGS ->' in ln]
    assert len(idx) == 1, f"[48v2] AppTab.SETTINGS 内容分支不是唯一：{len(idx)} 行"
    i = idx[0]
    indent = lines[i][:len(lines[i]) - len(lines[i].lstrip())]
    branch = (indent + 'AppTab.MYMUSIC -> { val ctx = LocalContext.current; '
              'Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { '
              'Button(onClick = { ctx.startActivity(Intent(ctx, com.github.mytv.music.MainActivity::class.java)) }) '
              '{ Text("进入 myMusic") } } } // [48v2]')
    lines.insert(i + 1, branch)
    print("[48v2] 内容分支 MYMUSIC 已添加")

# 1c. 所需 import（05 已加过时直接跳过；缺失才补，与 modify_mainscreen.py 同款做法）
#     插在 package 行之后：MainScreen.kt:1 是 @file:OptIn(...)，插文件头会编译不过
#     （G1G6_VERIFY §4.5；05 跑过后 6 个 import 已存在，正常不触发；05 没跑时 6 个全缺，在此补齐）
missing = [imp for imp in ["import android.content.Intent",
            "import androidx.compose.ui.platform.LocalContext",
            "import androidx.compose.foundation.layout.Box",
            "import androidx.compose.ui.Alignment",
            "import androidx.compose.material3.Button",
            "import androidx.compose.material3.Text"] if imp not in '\n'.join(lines)]
if missing:
    pkg = [i for i, ln in enumerate(lines) if ln.startswith('package ')]
    assert len(pkg) == 1, f"[48v2] package 行不是唯一：{len(pkg)} 行"
    for j, imp in enumerate(missing):
        lines.insert(pkg[0] + 1 + j, imp)
        print(f"[48v2] import 已补：{imp}")
content = '\n'.join(lines)

# 1d. 括号平衡校验（大段替换后必查；只数括号，不算验过分隔符——本行无多参数调用）
pairs = [('{', '}'), ('(', ')'), ('[', ']')]
for o, c in pairs:
    assert content.count(o) == content.count(c), \
        f"[48v2] 括号失衡 {o}{c}: {content.count(o)} vs {content.count(c)}"
print(f"[48v2] 括号平衡通过：{{}}={content.count(chr(123))} ()={content.count(chr(40))} []={content.count(chr(91))}")

with open(ms_file, 'w', encoding='utf-8') as f:
    f.write(content)
print("[48v2] MainScreen.kt 修改完成")
PYEOF

# ---- 2. 字符串资源：tab_mymusic（插在 HEAD 原生的 tab_mine 行之后）----
# [48v2] 改锚：原 [48v1] 锚 05 的 tab_music 行，现锚 HEAD 原生的 tab_mine 行（G1G6 §6 L207）
if grep -q 'name="tab_mymusic"' "$SX"; then
    echo "[48v2] 字符串 tab_mymusic 已存在，跳过"
else
    sed -i 's|<string name="tab_mine">我的</string>|<string name="tab_mine">我的</string>\n    <string name="tab_mymusic">音乐</string> <!-- [48v2][48v10] -->|' "$SX"
    grep -q 'name="tab_mymusic"' "$SX" || { echo "[48v2] tab_mymusic 写入失败" >&2; exit 1; }
    echo "[48v2] 字符串 tab_mymusic 已添加"
fi

# ---- 3. 图标：复用 05 的做法（ic_music_page.xml 复制一份改名；不新画图）----
# 注：ic_music_page.xml 是 AVBox HEAD 原生文件（G1G6 §9 已直读下载），不是 05 的产物，
#     故 05 跑过与否均可复制。myMusic 自带品牌图标 res/drawable/ic_stat_mymusic.xml
#     （屏幕框+音符）是更贴切的 Tab 图标，但它在 myMusic 源码树里，本脚本运行时源码合并
#     脚本未必已跑；先用 05 同款复制做法保构建，待源码并入脚本落地后再换品牌图标。
if [ -f "$ICON_DST" ]; then
    echo "[48v2] 图标 ic_tab_mymusic.xml 已存在，跳过"
else
    cp "$ICON_SRC" "$ICON_DST"
    echo "[48v2] 图标 ic_tab_mymusic.xml 已添加（复制自 ic_music_page.xml）"
fi

# ---- 4. 收尾断言 ----
grep -q 'MYMUSIC(R.string.tab_mymusic' "$MS"
grep -q 'AppTab.MYMUSIC ->' "$MS"
grep -q 'name="tab_mymusic"' "$SX"
[ -f "$ICON_DST" ]
echo "[48v2] myMusic Tab 入口添加完成"

# ============ 6. Manifest 合并 ============
# 依据：stage1/manifest_merge.md + manifest_merge_draft.xml（myMusic 真实清单 253 行，HEAD 1c14ca28）。
# AVBox 侧行号以本地旧检出（150 行清单）为准、未对 HEAD 66b1691f 复核——
# 故锚点一律用特征字符串 grep（全文唯一断言），不用行号。
# [已核实] 仅 android:name=".base.App"（G1G6 §2.1，HEAD Manifest L40）；
# 其余 AVBox 侧锚点（权限行、FileProvider、queries）均为 [未核实]。
info "== 6. Manifest 合并 =="
MANIFEST="app/src/main/AndroidManifest.xml"
[ -f "${MANIFEST}" ] || die "AndroidManifest.xml 不在 ${MANIFEST}"
assert_count "${MANIFEST}" 'android:name=".base.App"' 1 "Manifest android:name=.base.App [已核实]"
assert_count "${MANIFEST}" "<application" 1 "Manifest <application"
assert_count "${MANIFEST}" "</application>" 1 "Manifest </application>"

python3 - "${MANIFEST}" <<'PYEOF'
import sys, re
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
orig = s
def must_once(sub, label):
    n = s.count(sub)
    assert n == 1, f"[48v1] Manifest 锚点不符 [{label}]：'{sub}' 出现 {n} 次，期望 1 次"
    return n
def has(sub):
    return sub in s

# --- 6.0 xmlns:tools（InitializationProvider 用 tools:node，须有该命名空间）---
# [未核实]：manifest_merge.md 称 AVBox 清单已有 xmlns:tools（本地旧检出）；缺失则补。
if not has("xmlns:tools="):
    m = re.search(r"<manifest\b", s)
    assert m, "[48v1] 未找到 <manifest 标签"
    # 在 <manifest 之后插入命名空间声明
    s = s[:m.end()] + '\n    xmlns:tools="http://schemas.android.com/tools"' + s[m.end():]
    print("[48v1] 已补 xmlns:tools 命名空间")
else:
    print("[48v1] xmlns:tools 已存在，跳过")

# --- 6.1 权限 +5（插在 <application 之前；已存在则跳过）---
# [未核实]：AVBox 清单无对应项（本地旧检出）；每条按权限名去重。
perms = [
    "android.permission.WAKE_LOCK",
    "android.permission.FOREGROUND_SERVICE_DATA_SYNC",
    "android.permission.SYSTEM_ALERT_WINDOW",
    "android.permission.MODIFY_AUDIO_SETTINGS",
    "android.permission.RECORD_AUDIO",
]
app_idx = s.index("<application")
add_perms = []
for p in perms:
    if not has('android:name="%s"' % p):
        add_perms.append('    <uses-permission android:name="%s" /> <!-- [48v1] -->' % p)
    else:
        print(f"[48v1] 权限已存在，跳过：{p}")
if add_perms:
    s = s[:app_idx] + "\n".join(add_perms) + "\n" + s[app_idx:]
    print(f"[48v1] 已加权限 {len(add_perms)} 条")

# --- 6.1b WRITE_EXTERNAL_STORAGE：AVBox 已有 maxSdkVersion=32 则不动；整条缺失才补（32）---
# [未核实]：AVBox :15 有该权限 maxSdkVersion=32（本地旧检出）；myMusic 的 28 不另加（防合并冲突）。
if not has('android:name="android.permission.WRITE_EXTERNAL_STORAGE"'):
    app_idx = s.index("<application")
    line = '    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="32" /> <!-- [48v1] -->'
    s = s[:app_idx] + line + "\n" + s[app_idx:]
    print("[48v1] WRITE_EXTERNAL_STORAGE 缺失，已补 maxSdkVersion=32")
else:
    print("[48v1] WRITE_EXTERNAL_STORAGE 已存在，保留 AVBox 的 maxSdkVersion，不另加")

# --- 6.1c uses-sdk overrideLibrary [48v25]（插在 <application 之前）---
# SuperLyricApi 4.0 的 AAR minSdk 是 26，主体 minSdk 24；上游清单带
# <uses-sdk tools:overrideLibrary="com.hchen.superlyricapi" /> 放行合并，
# v23 漏合并致 processDebugMainManifest 红。运行时低版本不加载发布器。
if not has('overrideLibrary="com.hchen.superlyricapi"'):
    app_idx = s.index("<application")
    line = '    <uses-sdk tools:overrideLibrary="com.hchen.superlyricapi" /> <!-- [48v25] -->'
    s = s[:app_idx] + line + "\n" + s[app_idx:]
    print("[48v25] 已补 uses-sdk overrideLibrary superlyricapi")
else:
    print("[48v25] uses-sdk overrideLibrary 已存在，跳过")

# --- 6.2 uses-feature +2（插在 <application 之前）---
# [未核实]：touchscreen 一项 AVBox 已有，不重复；leanback/microphone 新增。
features = [
    ('android.software.leanback', '    <uses-feature android:name="android.software.leanback" android:required="false" /> <!-- [48v1] -->'),
    ('android.hardware.microphone', '    <uses-feature android:name="android.hardware.microphone" android:required="false" /> <!-- [48v1] -->'),
]
app_idx = s.index("<application")
add_feat = []
for name, line in features:
    if not has('android:name="%s"' % name):
        add_feat.append(line)
    else:
        print(f"[48v1] uses-feature 已存在，跳过：{name}")
if add_feat:
    s = s[:app_idx] + "\n".join(add_feat) + "\n" + s[app_idx:]
    print(f"[48v1] 已加 uses-feature {len(add_feat)} 条")

# --- 6.3 queries +8 intent ---
# [未核实]：AVBox 现有 queries（本地旧检出 :43-54）是 1 个 VIEW/https intent + 5 个播放器包名，
# 无冲突。去重键按 action/data：VIEW+apk 与 INSTALL_PACKAGE+apk 共用 apk mimeType 键；
# SEND+json 与 CREATE_DOCUMENT+json 共用 application/json 键。
INTENTS = [
    ("android.speech.RecognitionService",
     '        <intent>\n            <action android:name="android.speech.RecognitionService" />\n        </intent>'),
    ("android.speech.action.RECOGNIZE_SPEECH",
     '        <intent>\n            <action android:name="android.speech.action.RECOGNIZE_SPEECH" />\n        </intent>'),
    ("application/vnd.android.package-archive",
     '        <intent>\n            <action android:name="android.intent.action.VIEW" />\n            <data android:mimeType="application/vnd.android.package-archive" />\n        </intent>\n'
     '        <intent>\n            <action android:name="android.intent.action.INSTALL_PACKAGE" />\n            <data android:mimeType="application/vnd.android.package-archive" />\n        </intent>'),
    ("android.intent.action.OPEN_DOCUMENT_TREE",
     '        <intent>\n            <action android:name="android.intent.action.OPEN_DOCUMENT_TREE" />\n        </intent>'),
    ("application/json",
     '        <intent>\n            <action android:name="android.intent.action.SEND" />\n            <data android:mimeType="application/json" />\n        </intent>\n'
     '        <intent>\n            <action android:name="android.intent.action.CREATE_DOCUMENT" />\n            <data android:mimeType="application/json" />\n        </intent>'),
    ("android.intent.action.OPEN_DOCUMENT",
     '        <intent>\n            <action android:name="android.intent.action.OPEN_DOCUMENT" />\n            <data android:mimeType="*/*" />\n        </intent>'),
]
add_intents = []
for key, block in INTENTS:
    if has(key):
        print(f"[48v1] queries intent 已存在，跳过（键：{key}）")
    else:
        add_intents.append(block)
if add_intents:
    if "<queries>" in s:
        assert s.count("</queries>") == 1, "[48v1] </queries> 不是唯一"
        q_idx = s.index("</queries>")
        s = s[:q_idx] + "\n".join(add_intents) + "\n    " + s[q_idx:]
        print(f"[48v1] 已向现有 <queries> 追加 intent {len(add_intents)} 组")
    else:
        app_idx = s.index("<application")
        block = "    <queries>\n" + "\n".join(add_intents) + "\n    </queries>\n"
        s = s[:app_idx] + block + s[app_idx:]
        print(f"[48v1] AVBox 无 <queries>，已新建并写入 intent {len(add_intents)} 组")

# --- 6.4 <application> 属性 +3（插在 android:name=".base.App" 之后；逐项去重）---
# [已核实] android:name=".base.App"（G1G6 §2.1，HEAD L40）；三属性为 myMusic 有、AVBox 无。
attrs = [
    ('android:dataExtractionRules="@xml/data_extraction_rules"', '        android:dataExtractionRules="@xml/data_extraction_rules"'),
    ('android:fullBackupContent="@xml/backup_rules"', '        android:fullBackupContent="@xml/backup_rules"'),
    ('android:enableOnBackInvokedCallback="true"', '        android:enableOnBackInvokedCallback="true"'),
]
anchor = 'android:name=".base.App"'
must_once(anchor, 'android:name=".base.App"')
missing_attrs = [line for key, line in attrs if not has(key)]
for key, line in attrs:
    if has(key):
        print(f"[48v1] application 属性已存在，跳过：{key}")
if missing_attrs:
    s = s.replace(anchor, anchor + "\n" + "\n".join(missing_attrs), 1)
    print(f"[48v1] 已加 application 属性 {len(missing_attrs)} 项")

# --- 6.5 lyricon meta-data +4（插在 </application> 之前；逐项去重）---
# [未核实]：myMusic 真实清单行 95-100；AVBox 无。
lyricon = [
    ('lyricon_module"', '    <meta-data android:name="lyricon_module" android:value="true" /> <!-- [48v1] -->'),
    ('lyricon_module_author', '    <meta-data android:name="lyricon_module_author" android:value="mytv-android" /> <!-- [48v1] -->'),
    ('lyricon_module_description', '    <meta-data\n        android:name="lyricon_module_description"\n        android:value="myMusic 歌曲、歌词与播放状态" /> <!-- [48v1] -->'),
    ('lyricon_module_tags', '    <meta-data android:name="lyricon_module_tags" android:resource="@array/lyricon_module_tags" /> <!-- [48v1] -->'),
]
add_meta = []
for key, line in lyricon:
    if has(key):
        print(f"[48v1] lyricon meta-data 已存在，跳过：{key}")
    else:
        add_meta.append(line)

# --- 6.6 组件 +6（插在 </application> 之前；逐项按 android:name 去重）---
# [未核实]：myMusic 真实清单原文；MainActivity 已删整个 intent-filter（只留一个桌面入口）。
components = [
    ("com.github.mytv.music.MainActivity",
     '    <activity\n        android:name="com.github.mytv.music.MainActivity"\n        android:exported="true"\n        android:theme="@style/Theme.MyMusic.Starting"\n        android:configChanges="keyboard|keyboardHidden|navigation|orientation|screenLayout|screenSize|smallestScreenSize" /> <!-- [48v1] -->'),
    ("com.github.mytv.music.playback.PlaybackService",
     '    <service\n        android:name="com.github.mytv.music.playback.PlaybackService"\n        android:exported="true"\n        android:foregroundServiceType="mediaPlayback">\n        <intent-filter>\n            <action android:name="androidx.media3.session.MediaSessionService" />\n        </intent-filter>\n    </service> <!-- [48v1] -->'),
    ("com.github.mytv.music.playback.ResumeButtonReceiver",
     '    <receiver\n        android:name="com.github.mytv.music.playback.ResumeButtonReceiver"\n        android:exported="true">\n        <intent-filter>\n            <action android:name="android.intent.action.MEDIA_BUTTON" />\n        </intent-filter>\n    </receiver> <!-- [48v1] -->'),
    ("com.github.mytv.music.overlay.FloatingLyricsService",
     '    <service\n        android:name="com.github.mytv.music.overlay.FloatingLyricsService"\n        android:exported="false" /> <!-- [48v1] -->'),
    ("com.github.mytv.music.data.subsonic.SubsonicCoverProvider",
     '    <provider\n        android:name="com.github.mytv.music.data.subsonic.SubsonicCoverProvider"\n        android:authorities="${applicationId}.subsonic-covers"\n        android:exported="false"\n        android:grantUriPermissions="false" /> <!-- [48v1] -->'),
    ("com.github.mytv.music.overlay.PlaybackIslandService",
     '    <service\n        android:name="com.github.mytv.music.overlay.PlaybackIslandService"\n        android:exported="false" /> <!-- [48v23] -->'),
    ("com.github.mytv.music.data.update.InstallStatusReceiver",
     '    <receiver\n        android:name="com.github.mytv.music.data.update.InstallStatusReceiver"\n        android:exported="false" /> <!-- [48v23] -->'),
    ("com.github.mytv.music.data.update.PackageReplacedReceiver",
     '    <receiver\n        android:name="com.github.mytv.music.data.update.PackageReplacedReceiver"\n        android:exported="false">\n        <intent-filter>\n            <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />\n        </intent-filter>\n    </receiver> <!-- [48v23] -->'),
    ("com.github.mytv.music.widget.WidgetActionActivity",
     '    <activity\n        android:name="com.github.mytv.music.widget.WidgetActionActivity"\n        android:exported="false"\n        android:excludeFromRecents="true"\n        android:finishOnTaskLaunch="true"\n        android:noHistory="true"\n        android:taskAffinity="${applicationId}.widgetaction"\n        android:theme="@style/Theme.MyMusic.WidgetAction" /> <!-- [48v23] -->'),
    ("com.github.mytv.music.widget.WidgetConfigActivity",
     '    <activity\n        android:name="com.github.mytv.music.widget.WidgetConfigActivity"\n        android:exported="true"\n        android:excludeFromRecents="true"\n        android:label="@string/widget_config_title"\n        android:taskAffinity=""\n        android:theme="@style/Theme.MyMusic">\n        <intent-filter>\n            <action android:name="android.appwidget.action.APPWIDGET_CONFIGURE" />\n        </intent-filter>\n    </activity> <!-- [48v23] -->'),
    ("androidx.work.impl.foreground.SystemForegroundService",
     '    <service\n        android:name="androidx.work.impl.foreground.SystemForegroundService"\n        android:foregroundServiceType="dataSync"\n        tools:node="merge" /> <!-- [48v23] -->'),
    ("androidx.startup.InitializationProvider",
     '    <provider\n        android:name="androidx.startup.InitializationProvider"\n        android:authorities="${applicationId}.androidx-startup"\n        android:exported="false"\n        tools:node="merge">\n        <meta-data\n            android:name="androidx.work.WorkManagerInitializer"\n            android:value="androidx.startup"\n            tools:node="remove" />\n    </provider> <!-- [48v1] -->'),
]
for _w, _label, _info in [
    ("NowPlayingWidgetReceiver", "widget_now_name", "widget_now_info"),
    ("LyricsWidgetReceiver", "widget_lyrics_name", "widget_lyrics_info"),
    ("ModeWidgetReceiver", "widget_mode_name", "widget_mode_info"),
    ("ChartWidgetReceiver", "widget_charts_name", "widget_charts_info"),
    ("ListWidgetReceiver", "widget_list_name", "widget_list_info"),
    ("ToolsWidgetReceiver", "widget_tools_name", "widget_tools_info"),
]:
    components.append((
        "com.github.mytv.music.widget." + _w,
        '    <receiver\n        android:name="com.github.mytv.music.widget.' + _w + '"\n        android:exported="true"\n        android:label="@string/' + _label + '">\n        <intent-filter>\n            <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />\n        </intent-filter>\n        <meta-data\n            android:name="android.appwidget.provider"\n            android:resource="@xml/' + _info + '" />\n    </receiver> <!-- [48v23] -->',
    ))
add_comp = []
for name, block in components:
    if has('android:name="%s"' % name):
        print(f"[48v1] 组件已存在，跳过：{name}")
    else:
        add_comp.append(block)

# --- 6.7 FileProvider：AVBox 已有则不动；缺失才按标准块补一个（file_paths 内容见第 8 节合并）---
# [未核实]：AVBox 清单 :128-136 有 FileProvider（本地旧检出）；若 HEAD 缺失才补。
if has("androidx.core.content.FileProvider"):
    print("[48v1] FileProvider 已存在，保留 AVBox 的写法，不另加")
else:
    add_comp.append(
     '    <provider\n        android:name="androidx.core.content.FileProvider"\n        android:authorities="${applicationId}.fileprovider"\n        android:exported="false"\n        android:grantUriPermissions="true">\n        <meta-data\n            android:name="android.support.FILE_PROVIDER_PATHS"\n            android:resource="@xml/file_paths" />\n    </provider> <!-- [48v1] AVBox 原无 FileProvider 时补 -->')
    print("[48v1] AVBox 无 FileProvider，已按标准块补一个")

# --- 6.5+6.6+6.7 统一插在 </application> 之前 ---
to_insert = add_meta + add_comp
if to_insert:
    assert s.count("</application>") == 1, "[48v1] </application> 不是唯一"
    idx = s.index("</application>")
    s = s[:idx] + "\n".join(to_insert) + "\n" + s[idx:]
    print(f"[48v1] 已向 </application> 前插入 {len(to_insert)} 块（meta-data {len(add_meta)} + 组件 {len(add_comp)}）")

# --- 6.8 XML 良构校验 ---
import xml.etree.ElementTree as ET
try:
    ET.fromstring(s)
except ET.ParseError as e:
    open("/tmp/manifest_48v1_broken.xml", "w", encoding="utf-8").write(s)
    print(f"[48v1] Manifest XML 解析失败：{e}；破损版已存 /tmp/manifest_48v1_broken.xml", file=sys.stderr)
    sys.exit(1)
print("[48v1] Manifest XML 良构校验通过")
if s != orig:
    open(path, "w", encoding="utf-8").write(s)
    print("[48v1] AndroidManifest.xml 已写入")
else:
    print("[48v1] Manifest 无改动（全部已在位）")
PYEOF
# 6.9 收尾断言（grep 特征字符串）
assert_count "${MANIFEST}" 'android.permission.WAKE_LOCK' 1 "Manifest WAKE_LOCK"
assert_count "${MANIFEST}" 'overrideLibrary="com.hchen.superlyricapi"' 1 "Manifest uses-sdk overrideLibrary [48v25]"
assert_count "${MANIFEST}" 'android.permission.RECORD_AUDIO' 1 "Manifest RECORD_AUDIO"
assert_count "${MANIFEST}" 'android.software.leanback' 1 "Manifest leanback"
assert_count "${MANIFEST}" 'android.hardware.microphone' 1 "Manifest microphone"
# 注意：锚点必须带 android:name="..." 的闭合引号——4 条 lyricon meta-data
# （lyricon_module / _author / _description / _tags）都含 lyricon_module 前缀，
# 裸串会数出 4 行（2026-11-27 第二轮 CI 红根因）；带闭合引号只命中第一条。
assert_count "${MANIFEST}" 'android:name="lyricon_module"' 1 "Manifest lyricon_module"
assert_count "${MANIFEST}" 'com.github.mytv.music.MainActivity' 1 "Manifest MainActivity"
assert_count "${MANIFEST}" 'com.github.mytv.music.playback.PlaybackService' 1 "Manifest PlaybackService"
assert_count "${MANIFEST}" 'androidx.startup.InitializationProvider' 1 "Manifest InitializationProvider"
assert_at_least "${MANIFEST}" 'android.speech.RecognitionService' 1 "Manifest queries RecognitionService"
info "Manifest 合并完成"

# ============ 7. 依赖 ============
# 依据：stage0/dependencies.md（myMusic 真实 catalog/app build.gradle.kts，HEAD 1c14ca28；
#       AVBox 侧以本地旧检出为准，[未核实]）。catalog 锚点用特征字符串 grep + fail-fast。
# 路线（已定，见 STAGE48_WRITE.md）：
#   - material3 不加 strictly，按 AVBox 的 alpha29 编（AVBox 现有代码按 alpha29 写）；
#   - MaterialKolor 统一到 6.0.0（2026-11-27 第十轮 CI 红根因：5.0.1 的 material-kolor
#     与 6.0.0 的 material-kolor-core-android 同含 Contrast/MaterialKolors，
#     checkDebugDuplicateClasses 报错。不同坐标不能共存，必须统一版本。
#     改法：AVBox 现有 materialKolor 版本键 5.0.1 -> 6.0.0，materialkolor 别名
#     模块 material-kolor -> material-kolor-material3；myMusic 的两个别名改指
#     同一版本键 materialKolor，不再另起 materialKolor6）；
#   - QuickJS 不另加 2.4.0 依赖，沿用 AVBox 现有 :quickjs 模块（导出 wrapper-android 3.2.3）；
#   - Room 按 dependencies.md §3 双版本共存（roomLegacy 2.8.5 + 双 KSP，sqlite 默认解析 2.7.1 不强制）。
info "== 7. 依赖 =="
CATALOG="gradle/libs.versions.toml"
APPBG="app/build.gradle.kts"
[ -f "${CATALOG}" ] || die "libs.versions.toml 不在 ${CATALOG}"
[ -f "${APPBG}" ] || die "app/build.gradle.kts 不在 ${APPBG}"
assert_count "${CATALOG}" "[versions]" 1 "catalog [versions]"
assert_count "${CATALOG}" "[libraries]" 1 "catalog [libraries]"
assert_count "${CATALOG}" "[plugins]" 1 "catalog [plugins]"
# 模块构建必需的既有别名/版本键（[未核实]：本地旧检出称 AVBox 有；缺失即 exit 1）
assert_count "${CATALOG}" "android-library" 1 "catalog android-library 插件别名"
assert_at_least "${CATALOG}" "compileSdk" 1 "catalog compileSdk 版本键"
assert_at_least "${CATALOG}" "minSdk" 1 "catalog minSdk 版本键"
assert_at_least "${CATALOG}" 'media3 = ' 1 "catalog media3 版本键"
assert_at_least "${CATALOG}" 'kotlin = ' 1 "catalog kotlin 版本键"
assert_count "${APPBG}" "dependencies {" 1 "app build.gradle.kts dependencies 块"
assert_count "${APPBG}" "plugins {" 1 "app build.gradle.kts plugins 块"
# QuickJS：沿用 AVBox 现有 :quickjs 模块（[未核实]：本地旧检出称 app build.gradle.kts 有 project(":quickjs")）
assert_at_least "${APPBG}" 'project(":quickjs")' 1 "app build.gradle.kts :quickjs 模块"

python3 - "${CATALOG}" <<'PYEOF'
import sys, re
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
orig = s
lines = s.split("\n")

def section_range(header):
    idx = [i for i, ln in enumerate(lines) if ln.strip() == header]
    assert len(idx) == 1, f"[48v1] catalog {header} 不是唯一"
    start = idx[0]
    end = len(lines)
    for j in range(start + 1, len(lines)):
        if lines[j].startswith("[") and lines[j].strip().endswith("]"):
            end = j
            break
    return start, end

def version_key_exists(key):
    return any(re.match(rf"^{re.escape(key)}\s*=", ln) for ln in lines)

def alias_exists(alias):
    return any(re.match(rf"^{re.escape(alias)}\s*=", ln) for ln in lines)

def version_ref_of_module(module):
    # 若该 module 已在 catalog 里（别名可能不同），返回其 version.ref（或 inline version）
    for ln in lines:
        if module in ln:
            m = re.search(r'version\.ref\s*=\s*"([^"]+)"', ln)
            if m:
                return m.group(1)
            m = re.search(r'version\s*=\s*"([^"]+)"', ln)
            if m:
                return ("inline", m.group(1))
    return None

# --- 7.1 版本键（插在 [libraries] 之前；已存在则跳过）---
v_start, v_end = section_range("[versions]")
lib_start, lib_end = section_range("[libraries]")
new_versions = [
    ("navigationCompose", '"2.9.8"'),
    ("datastore", '"1.2.1"'),
    ("work", '"2.10.5"'),
    ("glance", '"1.2.0"'),
    ("haze", '"2.0.1"'),
    ("lyricon", '"0.1.70"'),
    ("roomLegacy", '"2.8.5"'),
    ("window", '"1.5.1"'),
    ("profileinstaller", '"1.4.1"'),
    ("kotlinxSerialization", '"1.11.0"'),
    ("kotlinxCoroutines", '"1.10.2"'),
    ("coreKtx", '"1.19.1"'),
    ("checkerQual", '"3.42.0"'),
    ("buildTools", '"37.0.0"'),
    ("splashscreen", '"1.2.0"'),
    ("superlyricapi", '"4.0"'),
]
added_v = []
for key, val in new_versions:
    if version_key_exists(key):
        print(f"[48v1] 版本键已存在，跳过：{key}")
    else:
        lines.insert(lib_start, f'{key} = {val}')
        lib_start += 1
        added_v.append(key)
        print(f"[48v1] 版本键已加：{key} = {val}")
print(f"[48v1] 版本键共加 {len(added_v)} 个")

# --- 7.2 库别名（插在 [plugins] 之前；已存在则跳过）---
plug_start, plug_end = section_range("[plugins]")
# annotation 的 version.ref：优先 AVBox 现有 androidxAnnotation（1.11.0），否则新键 annotation
if not version_key_exists("androidxAnnotation") and not version_key_exists("annotation"):
    lines.insert(lib_start, 'annotation = "1.11.0"')
    lib_start += 1
    plug_start += 1
    print('[48v1] 版本键已加：annotation = "1.11.0"（AVBox 无 androidxAnnotation 键时补）')
if version_key_exists("androidxAnnotation"):
    annotation_ref = "androidxAnnotation"
else:
    annotation_ref = "annotation"
new_libs = [
    ("androidx-navigation-compose", "androidx.navigation:navigation-compose", "navigationCompose"),
    ("androidx-datastore-preferences", "androidx.datastore:datastore-preferences", "datastore"),
    ("androidx-work-runtime-ktx", "androidx.work:work-runtime-ktx", "work"),
    ("androidx-glance-appwidget", "androidx.glance:glance-appwidget", "glance"),
    # 注意：别名不能叫 haze / haze-blur——Gradle 里别名若是另一别名的前缀，libs.haze 会
    # 生成成组访问器（HazeLibraryAccessors）而非依赖，implementation(libs.haze) 报
    # "Cannot convert ... HazeLibraryAccessors"（2026-11-27 第四轮 CI 红根因，app
    # build.gradle.kts:119）。改叫 haze-core / haze-blur-core，三个别名互不为前缀。
    ("haze-core", "dev.chrisbanes.haze:haze", "haze"),
    ("haze-blur-core", "dev.chrisbanes.haze:haze-blur", "haze"),
    ("haze-blur-materials", "dev.chrisbanes.haze:haze-blur-materials", "haze"),
    ("lyricon-provider", "io.github.proify.lyricon:provider", "lyricon"),
    ("lyricon-subscriber", "io.github.proify.lyricon:subscriber", "lyricon"),
    ("androidx-media3-common", "androidx.media3:media3-common", "media3"),
    ("androidx-media3-datasource-okhttp", "androidx.media3:media3-datasource-okhttp", "media3"),
    ("androidx-media3-decoder", "androidx.media3:media3-decoder", "media3"),
    ("androidx-media3-session", "androidx.media3:media3-session", "media3"),
    ("androidx-room-legacy-runtime", "androidx.room:room-runtime", "roomLegacy"),
    ("androidx-room-legacy-ktx", "androidx.room:room-ktx", "roomLegacy"),
    ("androidx-room-legacy-compiler", "androidx.room:room-compiler", "roomLegacy"),
    ("androidx-window", "androidx.window:window", "window"),
    ("androidx-profileinstaller", "androidx.profileinstaller:profileinstaller", "profileinstaller"),
    ("kotlinx-serialization-json", "org.jetbrains.kotlinx:kotlinx-serialization-json", "kotlinxSerialization"),
    ("kotlinx-coroutines-android", "org.jetbrains.kotlinx:kotlinx-coroutines-android", "kotlinxCoroutines"),
    ("androidx-core-ktx", "androidx.core:core-ktx", "coreKtx"),
    ("checker-qual", "org.checkerframework:checker-qual", "checkerQual"),
    ("material-kolor-material3", "com.materialkolor:material-kolor-material3", "materialKolor"),
    ("material-kolor-palette", "com.materialkolor:material-kolor-palette", "materialKolor"),
    ("androidx-core-splashscreen", "androidx.core:core-splashscreen", "splashscreen"),
    ("superlyric-api", "com.github.HChenX:SuperLyricApi", "superlyricapi"),
    ("androidx-compose-window-size", "androidx.compose.material3:material3-window-size-class", "material3"),
]
added_l = []
for alias, module, ref in new_libs:
    if alias_exists(alias):
        print(f"[48v1] 库别名已存在，跳过：{alias}")
    else:
        lines.insert(plug_start, f'{alias} = {{ module = "{module}", version.ref = "{ref}" }}')
        plug_start += 1
        added_l.append(alias)
        print(f"[48v1] 库别名已加：{alias}")
print(f"[48v1] 库别名共加 {len(added_l)} 个")
# media3-exoplayer / annotation：模块构建必需的 accessor；若 AVBox 已有该 module 但别名不同，
# 补一个同名别名（与既有条目同版本），否则按给定 version.ref 新建。
for alias, module, default_ref in [
    ("androidx-media3-exoplayer", "androidx.media3:media3-exoplayer", "media3"),
    ("androidx-annotation", "androidx.annotation:annotation", annotation_ref),
]:
    if alias_exists(alias):
        print(f"[48v1] 库别名已存在，跳过：{alias}")
        continue
    existing_ref = version_ref_of_module(module)
    if isinstance(existing_ref, tuple):
        # 既有条目用 inline version；新别名用同名版本键（media3/annotation 键必存在，否则下面断言会拦）
        ref = default_ref
        print(f"[48v1] {module} 已有 inline 版本 {existing_ref[1]}，新别名 {alias} 用 version.ref={ref}")
    elif existing_ref:
        ref = existing_ref
        print(f"[48v1] {module} 已有 version.ref={ref}，新别名 {alias} 沿用")
    else:
        ref = default_ref
        print(f"[48v1] {module} 不在 catalog，新别名 {alias} 用 version.ref={ref}")
    assert version_key_exists(ref), f"[48v1] 版本键缺失：{ref}（{alias} 的 version.ref 无此键）"
    lines.insert(plug_start, f'{alias} = {{ module = "{module}", version.ref = "{ref}" }}')
    plug_start += 1
    added_l.append(alias)
    print(f"[48v1] 库别名已加：{alias}")

# --- 7.3 插件别名 kotlin-serialization（追加到文件末尾；已存在则跳过）---
if alias_exists("kotlin-serialization"):
    print("[48v1] 插件别名已存在，跳过：kotlin-serialization")
else:
    assert version_key_exists("kotlin"), "[48v1] 版本键缺失：kotlin（kotlin-serialization 的 version.ref）"
    lines.append('kotlin-serialization = { id = "org.jetbrains.kotlin.plugin.serialization", version.ref = "kotlin" }')
    print("[48v1] 插件别名已加：kotlin-serialization")

s = "\n".join(lines)
if s != orig:
    open(path, "w", encoding="utf-8").write(s)
    print("[48v1] libs.versions.toml 已写入")
else:
    print("[48v1] libs.versions.toml 无改动（全部已在位）")
PYEOF

# 7.4 app/build.gradle.kts：插件 + 依赖（插在 plugins { / dependencies { 块内第一行）
python3 - "${APPBG}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
orig = s
lines = s.split("\n")
def find_block(header):
    idx = [i for i, ln in enumerate(lines) if header in ln]
    assert len(idx) == 1, f"[48v1] {header} 不是唯一"
    return idx[0]
# 插件：alias(libs.plugins.kotlin.serialization)（myMusic app build.gradle.kts:7）
plug_alias = "alias(libs.plugins.kotlin.serialization)"
if plug_alias in s:
    print("[48v1] 插件 alias 已存在，跳过：kotlin.serialization")
else:
    pi = find_block("plugins {")
    lines.insert(pi + 1, "    " + plug_alias + " // [48v1]")
    print("[48v1] 插件 alias 已加：kotlin.serialization")
    s = "\n".join(lines)
    lines = s.split("\n")
# 依赖：新依赖插在 dependencies { 块内第一行（gradle 依赖注入铁律）
deps = [
    'implementation(libs.androidx.navigation.compose)',
    'implementation(libs.androidx.datastore.preferences)',
    'implementation(libs.androidx.work.runtime.ktx)',
    'implementation(libs.androidx.glance.appwidget)',
    'implementation(libs.haze.core)',
    'implementation(libs.haze.blur.core)',
    'implementation(libs.haze.blur.materials)',
    'implementation(libs.lyricon.provider)',
    'implementation(libs.lyricon.subscriber)',
    'implementation(libs.androidx.media3.common)',
    'implementation(libs.androidx.media3.datasource.okhttp)',
    'implementation(libs.androidx.media3.session)',
    'implementation(libs.material.kolor.material3)',
    'implementation(libs.material.kolor.palette)',
    'implementation(libs.kotlinx.serialization.json)',
    'implementation(libs.kotlinx.coroutines.android)',
    'implementation(libs.androidx.core.ktx)',
    'implementation(libs.androidx.window)',
    'implementation(libs.androidx.profileinstaller)',
    'implementation(libs.androidx.core.splashscreen)',
    'implementation(libs.superlyric.api)',
    'implementation(libs.androidx.compose.window.size)',
    'implementation(libs.androidx.room.legacy.runtime)',
    'implementation(libs.androidx.room.legacy.ktx)',
    'ksp(libs.androidx.room.legacy.compiler)',
    'implementation(project(":lib-decoder-flac"))',
    'implementation(project(":lib-separation"))',
    'implementation(project(":lib-decoder-ape"))',
    'implementation(project(":lib-decoder-ffmpeg"))',
    'implementation(project(":lib-runtime-lx"))',
]
di = find_block("dependencies {")
added = 0
# 从后往前插，保证最终顺序与 deps 列表一致
for dep in reversed(deps):
    if dep in s:
        print(f"[48v1] 依赖已存在，跳过：{dep}")
    else:
        lines.insert(di + 1, "    " + dep + " // [48v1]")
        added += 1
        s = "\n".join(lines)
        lines = s.split("\n")
print(f"[48v1] app/build.gradle.kts 依赖共加 {added} 行")
s = "\n".join(lines)
if s != orig:
    open(path, "w", encoding="utf-8").write(s)
    print("[48v1] app/build.gradle.kts 已写入")
else:
    print("[48v1] app/build.gradle.kts 无改动（全部已在位）")
PYEOF

# 7.4b app/build.gradle.kts：material3 实验 API opt-in（myMusic app build.gradle.kts:84-87
#      模块层 opt-in；AVBox app build 无此 opt-in，myMusic 源码里 ExperimentalMaterial3Api /
#      Expressive 用法全报 e: "This material3 API is experimental..."。
#      2026-11-27 第五轮 CI 红根因之一。）
python3 - "${APPBG}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
lines = s.split("\n")
if "ExperimentalMaterial3Api" in s:
    print("[48v1] material3 opt-in 已存在，跳过")
else:
    idx = [i for i, ln in enumerate(lines) if "compilerOptions {" in ln]
    assert len(idx) == 1, "[48v1] compilerOptions { 不是唯一"
    ci = idx[0]
    optin = [
        '        // [48v1] myMusic 植入：opt-in 实验性 Material3 API（myMusic 模块层同款）',
        '        freeCompilerArgs.addAll(',
        '            "-opt-in=androidx.compose.material3.ExperimentalMaterial3Api",',
        '            "-opt-in=androidx.compose.material3.ExperimentalMaterial3ExpressiveApi",',
        '        )',
    ]
    lines[ci+1:ci+1] = optin
    open(path, "w", encoding="utf-8").write("\n".join(lines))
    print("[48v1] material3 opt-in 已加：ExperimentalMaterial3Api + ExpressiveApi")
PYEOF

# 7.5 gradle.properties：保留 android.uniquePackageNames=false 豁免
# [未核实]：dependencies.md C5 称 AVBox 已有该行（本地旧检出），理由是本地 :quickjs 模块与
# wrapper-android 同包名 com.whl.quickjs.wrapper；myMusic 的 LxSources 同样走此包，豁免仍需保留。
# 缺失则补（否则合并后构建报重复类）。
GP="gradle.properties"
if [ -f "${GP}" ]; then
  append_if_absent "${GP}" "android.uniquePackageNames=false" "android.uniquePackageNames=false # [48v1] myMusic 植入：保留，:quickjs 模块与 wrapper-android 同包名" "gradle.properties uniquePackageNames"
else
  echo "[48] 警告：gradle.properties 不存在，未补 uniquePackageNames 豁免（[未核实]）" >&2
fi
# 7.6 收尾断言
assert_count "${CATALOG}" 'roomLegacy = "2.8.5"' 1 "catalog roomLegacy 版本键"
assert_count "${CATALOG}" 'androidx-room-legacy-runtime' 1 "catalog room-legacy-runtime 别名"
assert_count "${CATALOG}" 'androidx-media3-decoder' 1 "catalog media3-decoder 别名"
assert_count "${CATALOG}" 'checker-qual' 1 "catalog checker-qual 别名"
assert_count "${CATALOG}" 'kotlin-serialization' 1 "catalog kotlin-serialization 插件别名"
assert_count "${APPBG}" 'alias(libs.plugins.kotlin.serialization)' 1 "app kotlin.serialization 插件"
assert_count "${APPBG}" 'libs.androidx.room.legacy.compiler' 1 "app room legacy compiler"
assert_count "${APPBG}" 'project(":lib-runtime-lx")' 1 "app lib-runtime-lx"
assert_count "${APPBG}" 'project(":lib-decoder-flac")' 1 "app lib-decoder-flac"
info "依赖合并完成"

# 7.7 AppThemeState.kt：PaletteStyle.valueOf 在 MaterialKolor 6.0.0 解析下不可用
#     （2026-11-27 第七轮 CI 红根因之三：AppThemeState.kt:34 两错——Cannot infer 'R' 与
#     Unresolved reference 'valueOf'。48 脚本引入的 material-kolor 6.0.0 与 AVBox 自带
#     的 5.0.1 同含 com.materialkolor.PaletteStyle，解析到的 6.0.0 版无 valueOf。
#     改法：把 valueOf(<arg>) 换成按名字查表的 when 表达式（枚举与密封类都适用），
#     不依赖 valueOf。括号平衡扫描处理嵌套括号。）
ATS="app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt"
if [ -f "${ATS}" ]; then
  if grep -F -q "PaletteStyle.valueOf(" "${ATS}"; then
    python3 - "${ATS}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
key = "PaletteStyle.valueOf("
assert s.count(key) == 1, "[48v1] AppThemeState.kt PaletteStyle.valueOf 出现次数 != 1"
idx = s.find(key)
start = idx + len(key)
depth = 1
i = start
while i < len(s) and depth > 0:
    if s[i] == "(":
        depth += 1
    elif s[i] == ")":
        depth -= 1
    i += 1
assert depth == 0, "[48v1] AppThemeState.kt valueOf 括号不平衡"
arg = s[start:i-1]
when_expr = (
    "when (" + arg + ") {\n"
    '        "TonalSpot" -> PaletteStyle.TonalSpot\n'
    '        "Vibrant" -> PaletteStyle.Vibrant\n'
    '        "Expressive" -> PaletteStyle.Expressive\n'
    '        "Fidelity" -> PaletteStyle.Fidelity\n'
    '        "Content" -> PaletteStyle.Content\n'
    '        "Rainbow" -> PaletteStyle.Rainbow\n'
    '        "FruitSalad" -> PaletteStyle.FruitSalad\n'
    "        else -> DefaultPaletteStyle\n"
    "    }"
)
s = s[:idx] + when_expr + s[i:]
open(path, "w", encoding="utf-8").write(s)
print("[48v1] AppThemeState.kt PaletteStyle.valueOf 已换 when 查表")
PYEOF
  else
    info "AppThemeState.kt 无 PaletteStyle.valueOf 调用，跳过"
  fi
else
  echo "[48] 警告：AppThemeState.kt 不在 ${ATS}，未修 valueOf（[未核实]路径）" >&2
fi

# 7.8 MaterialKolor 统一到 6.0.0（2026-11-27 第十轮 CI 红根因）
#     :app:checkDebugDuplicateClasses 报 Duplicate class Contrast/MaterialKolors——
#     5.0.1 的 material-kolor 与 6.0.0 的 material-kolor-core-android 同含这些类。
#     改法：AVBox 现有 materialKolor 版本键 5.0.1 -> 6.0.0；materialkolor 别名模块
#     material-kolor -> material-kolor-material3（6.0.0 已拆包，旧坐标不存在）；
#     AppThemeState.kt 的 dynamicColorScheme 导入改到 material3 子包（6.0.0 的
#     material3.dynamicColorScheme(seedColor/isDark/style) 签名与 5.0.1 顶层函数
#     一致，其余参数均有默认值，调用点不用改；PaletteStyle 仍在顶层包，不动）。
python3 - "${CATALOG}" <<'PYEOF'
import sys, re
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
# 版本键：materialKolor = "5.0.1" -> "6.0.0"（已是 6.0.0 则跳过）
if re.search(r'^materialKolor\s*=\s*"6\.0\.0"\s*$', s, re.M):
    print("[48v1] materialKolor 已是 6.0.0，跳过")
else:
    assert len(re.findall(r'^materialKolor\s*=\s*"5\.0\.1"\s*$', s, re.M)) == 1, "[48v1] catalog materialKolor 5.0.1 不是唯一"
    s = re.sub(r'^materialKolor\s*=\s*"5\.0\.1"\s*$', 'materialKolor = "6.0.0"', s, count=1, flags=re.M)
    print("[48v1] materialKolor 5.0.1 已升 6.0.0")
# 别名：materialkolor 的 name "material-kolor" -> "material-kolor-material3"（已改则跳过）
if re.search(r'^materialkolor\s*=\s*\{[^}]*name\s*=\s*"material-kolor-material3"', s, re.M):
    print("[48v1] materialkolor 别名已指 material-kolor-material3，跳过")
else:
    m = re.findall(r'^materialkolor\s*=\s*\{[^}]*name\s*=\s*"material-kolor"', s, re.M)
    assert len(m) == 1, "[48v1] catalog materialkolor 别名（material-kolor）不是唯一"
    s = re.sub(r'(^materialkolor\s*=\s*\{[^}]*name\s*=\s*)"material-kolor"', r'\1"material-kolor-material3"', s, count=1, flags=re.M)
    print("[48v1] materialkolor 别名已改指 material-kolor-material3")
open(path, "w", encoding="utf-8").write(s)
PYEOF
if [ -f "${ATS}" ]; then
  if grep -F -q "import com.materialkolor.material3.dynamicColorScheme" "${ATS}"; then
    info "AppThemeState.kt 已用 material3.dynamicColorScheme，跳过"
  else
    assert_count "${ATS}" "import com.materialkolor.dynamicColorScheme" 1 "AppThemeState.kt 顶层 dynamicColorScheme 导入"
    python3 - "${ATS}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = "import com.materialkolor.dynamicColorScheme"
assert s.count(old) == 1, "[48v1] AppThemeState.kt 顶层 dynamicColorScheme 导入出现次数 != 1"
s = s.replace(old, "import com.materialkolor.material3.dynamicColorScheme")
open(path, "w", encoding="utf-8").write(s)
print("[48v1] AppThemeState.kt dynamicColorScheme 已改 material3 子包")
PYEOF
  fi
else
  echo "[48] 警告：AppThemeState.kt 不在 ${ATS}，未修 dynamicColorScheme 导入（[未核实]路径）" >&2
fi

# ============ 8. 资源 ============
# 依据：stage0/resource_conflicts.md（myMusic 侧本地同提交 clone 直读；AVBox 侧本地旧检出，[未核实]）。
# 策略：res 选择性拷贝（排除 values/values-night/mipmap-*/冲突文件），values 合并进新文件，
#       file_paths 取 9 条并集，app_name 改名，启动图标改名，network_security_config 留 AVBox 的。
info "== 8. 资源 =="
MYRES="${MYMUSIC_SRC}/app/src/main/res"
AVRES="app/src/main/res"
[ -d "${MYRES}" ] || die "myMusic res 目录不在 ${MYRES}"
# 8.1 res 选择性拷贝（find + cp；排除项见注释）
#     排除：values/* 与 values-night/*（8.3 合并进新文件，不覆盖 AVBox 的 values 文件）；
#           mipmap-*/*（全部是 ic_launcher/ic_launcher_round 启动图标，丢弃）；
#           drawable/ic_launcher_foreground.xml（8.2 改名另拷）；
#           drawable/ic_launcher_monochrome.xml（丢弃，只被已丢弃的 mipmap 图标引用）；
#           xml/file_paths.xml（8.4 并集，不覆盖）；xml/network_security_config.xml（留 AVBox 的）。
find_res_files() {
  find "${MYRES}" -type f \
    ! -path "${MYRES}/values/*" ! -path "${MYRES}/values-night/*" \
    ! -path "${MYRES}/mipmap-*/*" \
    ! -name 'ic_launcher_foreground.xml' \
    ! -name 'ic_launcher_monochrome.xml' \
    ! -path "${MYRES}/xml/file_paths.xml" \
    ! -path "${MYRES}/xml/network_security_config.xml" \
    -print0
}
info "检查 res 碰撞…"
collision=""
while IFS= read -r -d '' f; do
  rel="${f#${MYRES}/}"
  if [ -e "${AVRES}/${rel}" ]; then
    if ! cmp -s "$f" "${AVRES}/${rel}"; then
      collision="${collision} ${rel}"
    fi
  fi
done < <(find_res_files)
if [ -n "${collision}" ]; then
  die "res 文件名碰撞（AVBox 已有同名但内容不同的文件）：${collision}"
fi
copied=0
while IFS= read -r -d '' f; do
  rel="${f#${MYRES}/}"
  mkdir -p "${AVRES}/$(dirname "${rel}")"
  cp "$f" "${AVRES}/${rel}"
  copied=$((copied + 1))
done < <(find_res_files)
info "已拷贝 res 文件 ${copied} 个（零碰撞）"

# 8.2 启动图标改名 + AboutScreen 引用修正
# [已核实] myMusic 侧：ic_launcher_foreground.xml 在 drawable/（本地 clone 直读）；
# R.drawable.ic_launcher_foreground 全仓唯一引用在 AboutScreen.kt:468（本地 clone grep 仅 1 处）。
# ic_launcher_background.xml 保留原名（N1：R.drawable 与 R.color 可共存，无冲突）。
if [ -f "${AVRES}/drawable/mymusic_ic_launcher_foreground.xml" ]; then
  info "mymusic_ic_launcher_foreground.xml 已在位，跳过"
else
  cp "${MYRES}/drawable/ic_launcher_foreground.xml" "${AVRES}/drawable/mymusic_ic_launcher_foreground.xml" \
    || die "拷贝 ic_launcher_foreground.xml 失败"
  info "启动图标已改名：mymusic_ic_launcher_foreground.xml"
fi
ABOUT="app/src/main/java/com/github/mytv/music/ui/settings/AboutScreen.kt"
if grep -F -q "R.drawable.mymusic_ic_launcher_foreground" "${ABOUT}"; then
  info "AboutScreen.kt 引用已改名，跳过"
else
  assert_count "${ABOUT}" "R.drawable.ic_launcher_foreground" 1 "AboutScreen ic_launcher_foreground 引用"
  python3 - "${ABOUT}" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = "R.drawable.ic_launcher_foreground"
new = "R.drawable.mymusic_ic_launcher_foreground"
assert s.count(old) == 1, "R.drawable.ic_launcher_foreground 出现次数 != 1"
s = s.replace(old, new)
open(path, "w", encoding="utf-8").write(s)
print("[48] AboutScreen.kt 引用已改名")
PYEOF
fi

# 8.3 values 合并：myMusic 的 values/*.xml → values/mymusic_values.xml（新文件，不覆盖 AVBox 的）；
#     values-night/*.xml → values-night/mymusic_values.xml；app_name 改名 mymusic_app_name。
# [已核实] myMusic 侧 values 仅 4 文件 + values-night 1 文件（本地 clone 直读）；
# app_name="myMusic" 与 AVBox 的 app_name="AVBox" 冲突（G1G6 §6，HEAD strings.xml:2，[已核实]）。
# 其余资源名无冲突（resource_conflicts.md，AVBox 侧本地旧检出，[未核实]——脚本逐名复核）。
python3 - "${MYRES}" "${AVRES}" <<'PYEOF'
import sys, re, os
myres, avres = sys.argv[1], sys.argv[2]
def inner(xml_text):
    m = re.search(r"<resources[^>]*>(.*)</resources>", xml_text, re.S)
    assert m, "[48v1] values 文件无 <resources> 包裹"
    return m.group(1).strip()
def names_of(inner_text):
    return re.findall(r'name="([^"]+)"', inner_text)
# 收集 AVBox 现有 values 资源名（用于碰撞复核）
av_names = set()
for d in ("values", "values-night"):
    vd = os.path.join(avres, d)
    if os.path.isdir(vd):
        for fn in os.listdir(vd):
            if fn.endswith(".xml") and fn != "mymusic_values.xml":  # 排除本脚本上次生成的合并文件，否则重跑自撞
                txt = open(os.path.join(vd, fn), encoding="utf-8").read()
                av_names.update(names_of(txt))
for src_dir, dst_file in (("values", "values/mymusic_values.xml"),
                          ("values-night", "values-night/mymusic_values.xml")):
    src = os.path.join(myres, src_dir)
    parts = []
    for fn in sorted(os.listdir(src)):
        if not fn.endswith(".xml"):
            continue
        txt = open(os.path.join(src, fn), encoding="utf-8").read()
        body = inner(txt)
        # app_name 改名（只在 values/strings.xml 里出现；values-night 无此项）
        body = body.replace('name="app_name"', 'name="mymusic_app_name"')
        for nm in names_of(body):
            if nm == "mymusic_app_name" or nm.startswith("android:"):
                continue
            assert nm not in av_names, f"[48v1] values 资源名碰撞：{nm}（AVBox 已有同名资源）"
        parts.append(f"    <!-- 来自 myMusic {src_dir}/{fn} [48v1] -->\n" + body)
    dst = os.path.join(avres, dst_file)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    content = '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n' + "\n".join(parts) + "\n</resources>\n"
    if os.path.exists(dst) and open(dst, encoding="utf-8").read() == content:
        print(f"[48v1] {dst_file} 内容一致，跳过")
    else:
        open(dst, "w", encoding="utf-8").write(content)
        print(f"[48v1] {dst_file} 已写入（合并自 myMusic {src_dir}/*.xml）")
PYEOF
assert_count "${AVRES}/values/mymusic_values.xml" 'name="mymusic_app_name"' 1 "mymusic_values.xml app_name 改名"
assert_count "${AVRES}/values/mymusic_values.xml" 'name="app_name"' 0 "mymusic_values.xml 无残留 app_name"

# 8.4 file_paths 并集 9 条（AVBox 5 条 + myMusic 4 条，name 不重叠）
# [未核实]：AVBox 5 条（vod_cache_path/vod_external_path/vod_external_cache_path/
# beta_external_path/beta_external_files_path）来自本地旧检出；脚本读 HEAD 现行文件做并集，
# name 撞上即 exit 1。myMusic 4 条：updates/logs/share/exports（cache-path）。
python3 - "${MYRES}/xml/file_paths.xml" "${AVRES}/xml/file_paths.xml" <<'PYEOF'
import sys, re, os
my_fp, av_fp = sys.argv[1], sys.argv[2]
def inner_paths(txt):
    m = re.search(r"<paths[^>]*>(.*)</paths>", txt, re.S)
    assert m, "[48v1] file_paths.xml 无 <paths> 包裹"
    return m.group(1).strip()
def names_of(body):
    return re.findall(r'name="([^"]+)"', body)
my_txt = open(my_fp, encoding="utf-8").read()
my_body = inner_paths(my_txt)
my_names = names_of(my_body)
assert len(my_names) == 4, f"[48v1] myMusic file_paths 应为 4 条，实为 {len(my_names)} 条：{my_names}"
if not os.path.exists(av_fp):
    open(av_fp, "w", encoding="utf-8").write(my_txt)
    print("[48v1] AVBox 无 file_paths.xml，已直接采用 myMusic 的 4 条")
    sys.exit(0)
av_txt = open(av_fp, encoding="utf-8").read()
av_body = inner_paths(av_txt)
av_names = names_of(av_body)
if all(n in av_names for n in my_names):
    print("[48v1] file_paths 已含 myMusic 4 条，跳过")
    sys.exit(0)
overlap = set(my_names) & set(av_names)
assert not overlap, f"[48v1] file_paths name 碰撞：{sorted(overlap)}"
merged = '<?xml version="1.0" encoding="utf-8"?>\n<paths>\n' + av_body + "\n" + my_body + "\n</paths>\n"
open(av_fp, "w", encoding="utf-8").write(merged)
print(f"[48v1] file_paths 已合并：AVBox {len(av_names)} 条 + myMusic {len(my_names)} 条 = {len(av_names) + len(my_names)} 条")
PYEOF
info "资源合并完成"

# ============ 9. 原生库 ============
# 依据：stage48/native_modules_check.md。两模块目录原样拷进工程根目录（C++ 源码，非 .so 二进制；
# 禁止把 .so 二进制 base64 进脚本——.so 由 Gradle 在 CI 里现编）。
# [已核实] myMusic 侧：两模块 build.gradle.kts 存在（本地同提交 clone 直读）；
# 两模块能在 CI 里编出 .so（本地已有一次完整绿构建为证，20 个 .so 实物）。
# [未核实]：NDK 27.0.12077973 vs AVBox 27.2.12479018、CMake 3.22.1、catalog buildTools 键——
# 须 CI 验证，脚本做显式检查（见 9.3）。
info "== 9. 原生库 =="
# 9.1 两模块目录原样拷进 AVBox 工程根目录（即 avbox/，与 settings.gradle.kts 同级）
for mod in lib-runtime-lx lib-decoder-flac lib-separation lib-decoder-ape lib-decoder-ffmpeg; do
  if [ -f "${AVBOX_DIR}/${mod}/build.gradle.kts" ]; then
    info "模块 ${mod} 已在 AVBox 工程根目录，跳过拷贝"
  else
    [ -d "${MYMUSIC_SRC}/${mod}" ] || die "myMusic 源码缺模块目录：${mod}"
    cp -r "${MYMUSIC_SRC}/${mod}" "${AVBOX_DIR}/" || die "拷贝模块 ${mod} 失败"
    info "模块 ${mod} 已拷进 AVBox 工程根目录"
  fi
  [ -f "${AVBOX_DIR}/${mod}/build.gradle.kts" ] || die "模块 ${mod} 缺 build.gradle.kts"
done
# 9.1b lib-runtime-lx 加 kotlin.android 插件：该模块唯一 Kotlin 源码 LxQuickJsInterrupt.kt，
#      但 build.gradle.kts 只 apply 了 android.library，未 apply Kotlin 插件——Kotlin 源码
#      不编译，app 侧 import com.github.mytv.music.lxruntime.LxQuickJsInterrupt 报 Unresolved
#      reference（2026-11-27 第五轮 CI 红根因之一）。lib-decoder-flac 无 Kotlin 源码，不用加。
#      AVBox catalog 有 kotlin-android 别名（app 模块即用它）。
assert_count "${CATALOG}" 'kotlin-android = ' 1 "catalog kotlin-android 插件别名（lib-runtime-lx 必需）"
for _kmod in lib-runtime-lx lib-decoder-ape; do
python3 - "${AVBOX_DIR}/${_kmod}/build.gradle.kts" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
lines = s.split("\n")
alias = "alias(libs.plugins.kotlin.android)"
if alias in s:
    print("[48v1] lib-runtime-lx kotlin.android 插件已存在，跳过")
else:
    idx = [i for i, ln in enumerate(lines) if ln.strip() == "alias(libs.plugins.android.library)"]
    assert len(idx) == 1, "[48v1] lib-runtime-lx plugins 块里 android.library 不是唯一"
    lines.insert(idx[0] + 1, "    " + alias + " // [48v1] myMusic 植入：模块含 Kotlin 源码，须 apply Kotlin 插件才编译")
    open(path, "w", encoding="utf-8").write("\n".join(lines))
    print("[48v1] lib-runtime-lx kotlin.android 插件已加")
PYEOF
done
# 9.1c lib-runtime-lx 的 Java/Kotlin JVM 目标对齐到 21（与 AVBox app 一致）：
#      9.1b 补了 kotlin.android 插件后，Kotlin 编译任务默认 jvmTarget=21（跟随 JDK 21），
#      而模块无 compileOptions、Java 编译任务默认 11——Gradle 报 Inconsistent JVM Target
#      Compatibility（2026-11-27 第六轮 CI 红根因，:lib-runtime-lx:compileDebugKotlin）。
#      AVBox app 为 Java 21 / JVM_21，此处对齐到 21（不用 myMusic 的 17，以宿主工程为准）。
for _kmod in lib-runtime-lx lib-decoder-ape; do
python3 - "${AVBOX_DIR}/${_kmod}/build.gradle.kts" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
lines = s.split("\n")
if "sourceCompatibility = JavaVersion.VERSION_21" in s:
    print("[48v1] lib-runtime-lx compileOptions 已存在，跳过")
elif "JavaVersion.VERSION_17" in s:
    s = s.replace("JavaVersion.VERSION_17", "JavaVersion.VERSION_21")
    lines = s.split("\n")
    print("[48v23] compileOptions 已由 Java 17 对齐到 21")
else:
    idx = [i for i, ln in enumerate(lines) if ln.strip() == "android {"]
    assert len(idx) == 1, "[48v1] lib-runtime-lx android { 不是唯一"
    ai = idx[0]
    co = [
        "    compileOptions {",
        "        sourceCompatibility = JavaVersion.VERSION_21",
        "        targetCompatibility = JavaVersion.VERSION_21",
        "    }",
    ]
    lines[ai+1:ai+1] = co
    s = "\n".join(lines)
    lines = s.split("\n")
    print("[48v1] lib-runtime-lx compileOptions 已加：Java 21")
if "jvmTarget" in s:
    print("[48v1] lib-runtime-lx jvmTarget 已存在，跳过")
else:
    kb = [
        "",
        "kotlin {",
        "    compilerOptions {",
        "        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_21)",
        "    }",
        "}",
    ]
    lines.extend(kb)
    s = "\n".join(lines)
    print("[48v1] lib-runtime-lx kotlin jvmTarget 已加：JVM_21")
open(path, "w", encoding="utf-8").write(s)
PYEOF
done
# 9.2 settings.gradle.kts 加两行 include（追加到文件末尾；已存在则跳过）
SETTINGS="settings.gradle.kts"
[ -f "${SETTINGS}" ] || die "settings.gradle.kts 不在 ${SETTINGS}"
append_if_absent "${SETTINGS}" 'include(":lib-decoder-flac")' 'include(":lib-decoder-flac") // [48v1] myMusic 植入：FLAC 扩展解码' "settings include lib-decoder-flac"
append_if_absent "${SETTINGS}" 'include(":lib-runtime-lx")' 'include(":lib-runtime-lx") // [48v1] myMusic 植入：洛雪 JS 沙箱原生运行时' "settings include lib-runtime-lx"
append_if_absent "${SETTINGS}" 'include(":lib-separation")' 'include(":lib-separation") // [48v23] myMusic 人声分离 JNI 桥' "settings include lib-separation"
append_if_absent "${SETTINGS}" 'include(":lib-decoder-ape")' 'include(":lib-decoder-ape") // [48v23] myMusic APE 解码' "settings include lib-decoder-ape"
append_if_absent "${SETTINGS}" 'include(":lib-decoder-ffmpeg")' 'include(":lib-decoder-ffmpeg") // [48v23] myMusic FFmpeg 音频软解' "settings include lib-decoder-ffmpeg"
# 9.3 NDK / CMake / buildTools 键显式检查
# buildTools 键：第 7 节已补（若 AVBox catalog 原无）；此处复核（模块 build.gradle.kts 用
# libs.versions.buildTools.get()，缺键即构建失败）。
assert_count "${CATALOG}" 'buildTools = ' 1 "catalog buildTools 版本键"
# 模块必需的 catalog 别名复核（第 7 节已加/验证；缺失即 exit 1）
for alias in androidx-media3-exoplayer androidx-media3-decoder androidx-annotation checker-qual; do
  assert_count "${CATALOG}" "${alias} = " 1 "catalog ${alias} 别名（模块必需）"
done
assert_at_least "${CATALOG}" 'compileSdk = ' 1 "catalog compileSdk（模块必需）"
assert_at_least "${CATALOG}" 'minSdk = ' 1 "catalog minSdk（模块必需）"
# NDK / CMake 版本对齐：两模块原声明 ndkVersion 27.0.12077973、cmake 3.22.1；CI 只装了
# AVBox 的 NDK 27.2.12479018（27.0 未装，2026-11-27 第三轮 CI 红根因）。此处按 SDK 已装
# 版本对齐两模块：优先 AVBox 的 27.2.12479018 / 原声明的 3.22.1，否则取已装最新版；
# SDK 下一个都没装才 exit 1（须 build.yml 加 sdkmanager 装）。
SDK_DIR=""
for cand in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}" "$HOME/Android/Sdk" "/opt/android-sdk" "/usr/lib/android-sdk"; do
  if [ -n "$cand" ] && [ -d "$cand" ]; then SDK_DIR="$cand"; break; fi
done
if [ -z "$SDK_DIR" ]; then
  echo "[48] 提示：未找到 Android SDK 目录（ANDROID_HOME/ANDROID_SDK_ROOT 未设），NDK/CMake 版本无法核查，交由 Gradle 构建时报错定位" >&2
else
  info "Android SDK 目录：${SDK_DIR}"
  NDK_VER=""
  if [ -d "${SDK_DIR}/ndk/27.2.12479018" ]; then
    NDK_VER="27.2.12479018"
  else
    NDK_VER="$(ls "${SDK_DIR}/ndk/" 2>/dev/null | sort -V | tail -n 1)"
  fi
  [ -n "$NDK_VER" ] || die "SDK 下未装任何 NDK（SDK：${SDK_DIR}）。修法：build.yml 加 sdkmanager 装 ndk;27.2.12479018"
  CMAKE_VER=""
  if [ -d "${SDK_DIR}/cmake/3.22.1" ]; then
    CMAKE_VER="3.22.1"
  else
    CMAKE_VER="$(ls "${SDK_DIR}/cmake/" 2>/dev/null | sort -V | tail -n 1)"
  fi
  [ -n "$CMAKE_VER" ] || die "SDK 下未装任何 CMake（SDK：${SDK_DIR}）。修法：build.yml 加 sdkmanager 装 cmake;3.22.1"
  info "NDK 对齐到 ${NDK_VER}，CMake 对齐到 ${CMAKE_VER}"
  for mod in lib-runtime-lx lib-decoder-flac lib-separation lib-decoder-ape; do
    f="${AVBOX_DIR}/${mod}/build.gradle.kts"
    if grep -F -q 'ndkVersion = "27.0.12077973"' "$f"; then
      assert_count "$f" 'ndkVersion = "27.0.12077973"' 1 "模块 ${mod} ndkVersion 原值"
      sed -i "s/ndkVersion = \"27.0.12077973\"/ndkVersion = \"${NDK_VER}\"/" "$f"
    fi
    assert_count "$f" "ndkVersion = \"${NDK_VER}\"" 1 "模块 ${mod} ndkVersion"
    if grep -F -q 'version = "3.22.1"' "$f"; then
      assert_count "$f" 'version = "3.22.1"' 1 "模块 ${mod} cmake 原值"
      sed -i "s/version = \"3.22.1\"/version = \"${CMAKE_VER}\"/" "$f"
    fi
    assert_count "$f" "version = \"${CMAKE_VER}\"" 1 "模块 ${mod} cmake"
    info "模块 ${mod} 已对齐：ndkVersion=${NDK_VER}，cmake=${CMAKE_VER}"
  done
fi
info "原生库合并完成"

# ============ 9b. [48v24] v1.1.156 首构建红修 ============
info "== 9b. [48v24] 编译红修 =="
python3 - <<'PYEOF48V24'
import pathlib, sys
def die(msg):
    print("[48v24] ERROR " + msg, file=sys.stderr); sys.exit(1)
def load(rel):
    path = pathlib.Path(rel)
    if not path.is_file(): die("缺文件 " + rel)
    return path, path.read_text(encoding="utf-8")
def save(path, text):
    path.write_text(text, encoding="utf-8")

# 1) SubsonicCoverUris：BuildConfig 在主体 namespace 下生成
rel = "app/src/main/java/com/github/mytv/music/data/subsonic/SubsonicCoverUris.kt"
path, text = load(rel)
old = "import com.github.mytv.music.BuildConfig"
new = "import com.github.avbox.osc.BuildConfig // [48v24]"
if old in text:
    if text.count(old) != 1: die("SubsonicCoverUris BuildConfig 锚点异常")
    text = text.replace(old, new, 1); save(path, text)
if text.count("import com.github.avbox.osc.BuildConfig") != 1: die("SubsonicCoverUris BuildConfig 未改好")
if "com.github.mytv.music.BuildConfig" in text: die("SubsonicCoverUris 仍有旧 BuildConfig")

# 2) PhoneBottomBar：黑胶控制台 AnimatedVisibility/fadeIn/fadeOut 补 import
rel = "app/src/main/java/com/github/mytv/music/ui/adaptive/PhoneBottomBar.kt"
path, text = load(rel)
anchor = "import androidx.compose.animation.AnimatedContent\n"
if text.count(anchor) != 1: die("PhoneBottomBar AnimatedContent 锚点异常")
add = ""
for imp in ("AnimatedVisibility", "fadeIn", "fadeOut"):
    line = "import androidx.compose.animation." + imp + " // [48v24]\n"
    if ("import androidx.compose.animation." + imp) not in text:
        add += line
if add:
    text = text.replace(anchor, anchor + add, 1); save(path, text)
for imp in ("AnimatedVisibility", "fadeIn", "fadeOut"):
    if text.count("import androidx.compose.animation." + imp) != 1:
        die("PhoneBottomBar 缺 import " + imp)

# 3) SettingsSubScreens：去重复 import（上游已有 + 注入又加一份）
rel = "app/src/main/java/com/github/mytv/music/ui/settings/SettingsSubScreens.kt"
path, text = load(rel)
lines = text.split("\n")
seen = set(); out = []
for line in lines:
    if line.startswith("import ") and line.strip() in seen:
        continue
    if line.startswith("import "):
        seen.add(line.strip())
    out.append(line)
text2 = "\n".join(out)
if text2 != text:
    save(path, text2); text = text2
for imp in ("import androidx.activity.result.contract.ActivityResultContracts",
            "import androidx.activity.compose.rememberLauncherForActivityResult"):
    if text.count(imp) != 1: die("SettingsSubScreens import 未去重 " + imp)

# 4) WallpaperLibrary：注入文件包名改新包，与 SettingsSubScreens 同包
rel = "app/src/main/java/com/github/mytv/music/ui/settings/WallpaperLibrary.kt"
path, text = load(rel)
old = "package com.mytv.mymusic.ui.settings"
new = "package com.github.mytv.music.ui.settings // [48v24]"
if old in text:
    if text.count(old) != 1: die("WallpaperLibrary 包名锚点异常")
    text = text.replace(old, new, 1); save(path, text)
if "package com.github.mytv.music.ui.settings" not in text: die("WallpaperLibrary 包名未改好")
if "com.mytv.mymusic" in text: die("WallpaperLibrary 仍有旧包名")
print("[48v24] 补丁完成")
PYEOF48V24

# ============ 9c. [48v27] v1.1.156 三轮构建红修：libffmpegJNI.so 重名 ============
# 主体原有 jellyfin media3-ffmpeg-decoder AAR 与 myMusic lib-decoder-ffmpeg 模块
# 同包名同类同 .so，mergeDebugNativeLibs 报 2 files。保留主体 AAR，去模块依赖。
info "== 9c. [48v27] ffmpeg 重名修 =="
python3 - <<'PYEOF48V27'
import pathlib, sys
def die(msg):
    print("[48v27] ERROR " + msg, file=sys.stderr); sys.exit(1)
def load(rel):
    p = pathlib.Path(rel)
    if not p.is_file(): die("目标文件缺失 " + rel)
    return p, p.read_text(encoding="utf-8")
def drop_line(rel, line):
    p, text = load(rel)
    lines = text.split("\n")
    hits = [ln for ln in lines if ln.strip() == line]
    if len(hits) > 1: die(rel + " 目标行出现 " + str(len(hits)) + " 次：" + line)
    if hits:
        lines = [ln for ln in lines if ln.strip() != line]
        p.write_text("\n".join(lines), encoding="utf-8")
        print("[48v27] 已删 " + rel + "：" + line)
    else:
        print("[48v27] 已无此行，跳过 " + rel + "：" + line)
    return p.read_text(encoding="utf-8")

appbg = drop_line("app/build.gradle.kts",
                  'implementation(project(":lib-decoder-ffmpeg")) // [48v1]')
if 'project(":lib-decoder-ffmpeg")' in appbg:
    die("app 仍依赖 lib-decoder-ffmpeg")
if appbg.count("implementation(libs.media3.ffmpeg.decoder)") != 1:
    die("主体 jellyfin ffmpeg AAR 依赖不在位或重复")
settings = drop_line("settings.gradle.kts",
                     'include(":lib-decoder-ffmpeg") // [48v23] myMusic FFmpeg 音频软解')
if 'include(":lib-decoder-ffmpeg")' in settings:
    die("settings 仍 include lib-decoder-ffmpeg")
print("[48v27] 补丁完成：ffmpeg 只留主体 jellyfin AAR 一份")
PYEOF48V27

# ============ 9d. [48v28] 审计必须项修 ============
info "== 9d. [48v28] 移植卡/镜像行/多选让位 =="
python3 - <<'PYEOF48V28'
import pathlib, sys
def die(msg):
    print("[48v28] ERROR " + msg, file=sys.stderr); sys.exit(1)
def load(rel):
    p = pathlib.Path(rel)
    if not p.is_file(): die("目标文件缺失 " + rel)
    return p, p.read_text(encoding="utf-8")

# --- AboutScreen：移植卡文案 + 删镜像源行 ---
rel = "app/src/main/java/com/github/mytv/music/ui/settings/AboutScreen.kt"
p, s = load(rel)
if "[48v28]" in s:
    if "myMusic @ a7dbb288" not in s:
        # [48v30] 已打 v28 的树升 pin：旧 SHA 文案换新
        for o, n in [("myMusic v1.1.156 @ 452edb80", "myMusic @ a7dbb288"),
                     ("源码 Xiaomu783/myMusic Fork，v1.1.156 @ 452edb80", "源码 Xiaomu783/myMusic Fork，@ a7dbb288（v1.1.156 后 2 提交）")]:
            if s.count(o) != 1: die("AboutScreen 旧移植卡文案出现次数 != 1：" + o[:40])
            s = s.replace(o, n)
        p.write_text(s, encoding="utf-8")
        print("[48v30] AboutScreen 移植卡已升新 SHA")
    if 'title = "GitHub 镜像源",' in s: die("AboutScreen 已有 v28 标记但镜像源行仍在")
    print("[48v28] AboutScreen 已修，跳过")
else:
    pairs = [
        ('/** [48v2] 移植说明静态卡片', '/** [48v2][48v28] 移植说明静态卡片'),
        ('"myMusic @ 1c14ca28 · 植入 my.apk"',
         '"myMusic @ a7dbb288 · 植入 HarBox"'),
        ('Text("· 本页 myMusic 由 HarBox 主体植入（源码 mytv-android/myMusic @ 1c14ca28），与原有音乐专区并存，互不影响。", style = MaterialTheme.typography.bodyMedium, color = content)',
         'Text("· 本页 myMusic 由 HarBox 主体植入（源码 Xiaomu783/myMusic Fork，@ a7dbb288（v1.1.156 后 2 提交））。", style = MaterialTheme.typography.bodyMedium, color = content)'),
    ]
    for old, new in pairs:
        if s.count(old) != 1: die("AboutScreen 锚点出现次数 != 1：" + old[:40])
        s = s.replace(old, new)
    # 删镜像源 ListRow 整块（按括号平衡定位）
    key = 'title = "GitHub 镜像源",'
    if s.count(key) != 1: die("AboutScreen 镜像源行出现次数 != 1")
    tpos = s.index(key)
    start = s.rfind("ListRow(", 0, tpos)
    if start < 0: die("AboutScreen 镜像源 ListRow 起点未找到")
    while start > 0 and s[start - 1] in " \t":
        start -= 1
    i = s.index("(", start); depth = 0
    while i < len(s):
        if s[i] == "(": depth += 1
        elif s[i] == ")":
            depth -= 1
            if depth == 0: break
        i += 1
    if depth != 0: die("AboutScreen 镜像源 ListRow 括号不平衡")
    end = i + 1
    while end < len(s) and s[end] in " \t": end += 1
    if end < len(s) and s[end] == "\n": end += 1
    s = s[:start] + s[end:]
    # 剩余 5 行重编号 index-1、count 6→5
    for title, old_idx in [("隐私说明", 1), ("开源许可", 2), ("项目主页", 3),
                           ("复制诊断信息", 4), ("导出日志文件", 5)]:
        k = 'title = "' + title + '",'
        if s.count(k) != 1: die("AboutScreen " + title + " 出现次数 != 1")
        tp = s.index(k)
        st = s.rfind("ListRow(", 0, tp)
        j = s.index("(", st); d = 0
        while j < len(s):
            if s[j] == "(": d += 1
            elif s[j] == ")":
                d -= 1
                if d == 0: break
            j += 1
        block = s[st:j + 1]
        oi = "index = " + str(old_idx) + ","
        if block.count(oi) != 1: die("AboutScreen " + title + " index 锚点 != 1")
        if block.count("count = 6,") != 1: die("AboutScreen " + title + " count 锚点 != 1")
        block = block.replace(oi, "index = " + str(old_idx - 1) + ",")
        block = block.replace("count = 6,", "count = 5,")
        s = s[:st] + block + s[j + 1:]
    if 'title = "GitHub 镜像源",' in s: die("AboutScreen 镜像源行未删净")
    if "1c14ca28" in s: die("AboutScreen 仍残留旧版本 1c14ca28")
    p.write_text(s, encoding="utf-8")
    print("[48v28] AboutScreen 移植卡已改真实版本、镜像源行已删并重编号")

# --- AppNavigation：多选 Dock 让位 ---
rel = "app/src/main/java/com/github/mytv/music/ui/AppNavigation.kt"
p, s = load(rel)
old = "window.isPhone -> phoneOverlayHeight(hasMini = selectionDock != null || state.current != null) + navInset"
new = old + " + if (selectionDock != null) 80.dp else 0.dp // [48v28] 多选 Dock 让位"
if "[48v28]" in s:
    if s.count(new) != 1: die("AppNavigation 已有 v28 标记但让位行不符")
    print("[48v28] AppNavigation 已修，跳过")
else:
    if s.count(old) != 1: die("AppNavigation overlayBottom 锚点出现次数 != 1")
    s = s.replace(old, new)
    p.write_text(s, encoding="utf-8")
    print("[48v28] AppNavigation 多选 Dock 80dp 已计入 overlayBottom")
print("[48v28] 补丁完成")
PYEOF48V28

# ============ 9e. [48v29] 审计建议项 ============
info "== 9e. [48v29] 建议项：音质链/换源超时/预取/队列/播放岛/一步直达/QuickJS/分离校验/文案 =="
python3 - <<'PYEOF48V29A'
import pathlib, sys
def die(msg):
    print("[48v29] ERROR " + msg, file=sys.stderr); sys.exit(1)
def load(rel):
    p = pathlib.Path(rel)
    if not p.is_file(): die("目标文件缺失 " + rel)
    return p, p.read_text(encoding="utf-8")
def patch(rel, pairs, verify):
    p, s = load(rel)
    if "[48v29]" in s:
        for needle in verify:
            if needle not in s: die(rel + " 已有 v29 标记但关键行缺失：" + needle[:60])
        print("[48v29] " + rel + " 已修，跳过")
        return
    for old, new in pairs:
        if s.count(old) != 1: die(rel + " 锚点出现次数 != 1：" + old[:60])
        s = s.replace(old, new)
    for needle in verify:
        if needle not in s: die(rel + " 补丁后关键行缺失：" + needle[:60])
    p.write_text(s, encoding="utf-8")
    print("[48v29] " + rel + " 已修")

# --- 1a. 洛雪母带降档链：master -> atmos_plus -> atmos -> hires -> flac24bit -> flac ---
patch(
    "app/src/main/java/com/github/mytv/music/data/lx/LxProtocol.kt",
    [(
        '"master", "ai00", "zq32", "jymaster" -> listOf("master", "hires", "flac24bit", "flac")',
        '"master", "ai00", "zq32", "jymaster" -> listOf("master", "atmos_plus", "atmos", "hires", "flac24bit", "flac") // [48v29] 母带取不到顺位全景声再无损',
    )],
    ['listOf("master", "atmos_plus", "atmos", "hires", "flac24bit", "flac")'],
)

# --- 1b+2. SourceResolver：锁档失败顺位降档（不直落 Auto/320）+ 按音质单候选截止 ---
patch(
    "app/src/main/java/com/github/mytv/music/aggregate/SourceResolver.kt",
    [
        (
            "import kotlinx.coroutines.async\n"
            "import kotlinx.coroutines.awaitAll\n"
            "import kotlinx.coroutines.coroutineScope\n",
            "import kotlinx.coroutines.async\n"
            "import kotlinx.coroutines.coroutineScope\n"
            "import kotlinx.coroutines.delay // [48v29]\n",
        ),
        (
            """        val attempts = mutableListOf<Attempt>()
        var ready = mutableListOf<Probe.Ready>()
        for ((source, probe) in ordered.map { source ->
            async { source to probeSource(track, source, policy, explicitProvider, cookieMap, customGeneration, customSongs) }
        }.awaitAll()) {
            when (probe) {
                is Probe.Skipped -> attempts += Attempt(source, probe.reason)
                is Probe.Ready -> ready += probe
            }
        }
""",
            """        val attempts = mutableListOf<Attempt>()
        var ready = mutableListOf<Probe.Ready>()
        // [48v29] 单候选截止：已有可用候选时，慢候选最多拖到截止点就被取消，不等全部候选；
        // 还没有可用候选时不掐——慢的那个可能是唯一能响的，掐掉就整首播不出来。
        val deferreds = ordered.map { source ->
            async { source to probeSource(track, source, policy, explicitProvider, cookieMap, customGeneration, customSongs) }
        }
        val deadline = System.currentTimeMillis() + QUALITY_CANDIDATE_TIMEOUT_MS
        while (deferreds.any { !it.isCompleted }) {
            val hasReady = deferreds.filter { it.isCompleted }
                .any { it.await().second is Probe.Ready }
            if (hasReady && System.currentTimeMillis() >= deadline) break
            delay(50)
        }
        val timedOut = ordered.filterIndexed { index, _ -> !deferreds[index].isCompleted }
        deferreds.forEach { if (!it.isCompleted) it.cancel() }
        for ((source, probe) in deferreds.filter { it.isCompleted && !it.isCancelled }.map { it.await() }) {
            when (probe) {
                is Probe.Skipped -> attempts += Attempt(source, probe.reason)
                is Probe.Ready -> ready += probe
            }
        }
        timedOut.forEach { attempts += Attempt(it, "解析超时") }
""",
        ),
        (
            """        if (stream?.url.isNullOrBlank() && quality() != AudioQuality.Auto) {
            // 用户锁了音质而这个平台给不了（没上架无损、账号没会员）：退回自动档再取一次，
            // 宁可降档也要让这首歌响，不能因为一个音质偏好就整首播不出来。
            fellBackToAuto = true
            stream = runCatching {
                if (custom) {
                    val result = repository.playableLxStream(customSongs.value, AudioQuality.Auto)
                    resolvedSong = result?.song ?: source.song
                    result?.stream
                } else {
                    repository.playableStream(source.song, cookie, workDir(), AudioQuality.Auto)
                }
            }.onFailure {
                if (it is CancellationException) throw it
            }.getOrNull()
        }
""",
            """        if (stream?.url.isNullOrBlank() && quality() != AudioQuality.Auto) {
            // [48v29] 用户锁了音质而这个平台给不了：顺位降档再取，母带到全景声到无损到自动，
            // 不能一失败就回落 Auto 让 320k 抢在全景声/无损前面；宁可降档也要让这首歌响。
            val fallbackQualities = when (quality()) {
                AudioQuality.Master -> listOf(AudioQuality.Atmos, AudioQuality.Lossless, AudioQuality.Auto)
                AudioQuality.Atmos, AudioQuality.Atmos51, AudioQuality.Spatial, AudioQuality.Vivid,
                AudioQuality.HiRes, AudioQuality.Ultra ->
                    listOf(AudioQuality.Lossless, AudioQuality.Auto)
                else -> listOf(AudioQuality.Auto)
            }
            for (fallbackQuality in fallbackQualities) {
                if (fallbackQuality == AudioQuality.Auto) fellBackToAuto = true
                stream = runCatching {
                    if (custom) {
                        val result = repository.playableLxStream(customSongs.value, fallbackQuality)
                        resolvedSong = result?.song ?: source.song
                        result?.stream
                    } else {
                        repository.playableStream(source.song, cookie, workDir(), fallbackQuality)
                    }
                }.onFailure {
                    if (it is CancellationException) throw it
                }.getOrNull()
                if (!stream?.url.isNullOrBlank()) break
            }
        }
""",
        ),
        (
            "        const val URL_TTL_MS = 3 * 60_000L\n",
            "        const val URL_TTL_MS = 3 * 60_000L\n"
            "        const val QUALITY_CANDIDATE_TIMEOUT_MS = 8_000L // [48v29] 按音质换源的单候选截止\n",
        ),
    ],
    [
        "QUALITY_CANDIDATE_TIMEOUT_MS = 8_000L",
        "listOf(AudioQuality.Atmos, AudioQuality.Lossless, AudioQuality.Auto)",
        "import kotlinx.coroutines.delay",
    ],
)

# --- 3. 预取下一首不依赖交叉淡化开关（分析仍只在淡化开时做） ---
patch(
    "app/src/main/java/com/github/mytv/music/ui/MusicViewModel.kt",
    [
        (
            "     * 交叉淡化要提前把下一首的地址解析出来：队列里除当前这首以外通常还是空地址，等切过去才解析就来不及叠了。",
            "     * 提前把下一首的地址解析出来（不依赖交叉淡化开关）：队列里除当前这首以外通常还是空地址，等切过去才解析就来不及了。",
        ),
        (
            """        if (!settingsState.value.crossfadeEnabled || player.repeatMode == Player.REPEAT_MODE_ONE) return
        // 选了不过渡：不用提前解析地址，也不用分析
        if (settingsState.value.crossfadeMode == com.github.mytv.music.data.CrossfadeMode.None.name) return
""",
            """        if (player.repeatMode == Player.REPEAT_MODE_ONE) return
        // [48v29] 预取下一首不依赖交叉淡化开关：播放中第一拍就提前解析，切歌不用等解析；
        // 交叉淡化只决定要不要做接法分析，关掉时只预取地址和歌词，不分析。
        val crossfadeOn = settingsState.value.crossfadeEnabled &&
            settingsState.value.crossfadeMode != com.github.mytv.music.data.CrossfadeMode.None.name
""",
        ),
        (
            "        if (current != null && current.url.isNotBlank() && current.key != analysisCurrentRequested) {",
            "        if (crossfadeOn && current != null && current.url.isNotBlank() && current.key != analysisCurrentRequested) {",
        ),
        (
            "            if (analysisRequested != song.key) {",
            "            if (crossfadeOn && analysisRequested != song.key) {",
        ),
        (
            """            analysisRequested = resolved.key
            app.automixAnalyzer.request(resolved)
""",
            """            if (crossfadeOn) {
                analysisRequested = resolved.key
                app.automixAnalyzer.request(resolved)
            }
""",
        ),
    ],
    [
        "val crossfadeOn = settingsState.value.crossfadeEnabled",
        "if (crossfadeOn && current != null",
        "if (crossfadeOn && analysisRequested != song.key)",
    ],
)
print("[48v29] 补丁完成")
PYEOF48V29A

python3 - <<'PYEOF48V29B'
# [48v29] UI 四项之 B 组（4 队列入口 / 5 播放岛前台隐藏 / 7 音乐 tab 一步直达；
# 6 启动屏跟随主题做不到，见报告，不在此块动代码）。
# 用法：作为 python3 heredoc 插入 48 脚本尾部（9d [48v28] 块之后、收尾断言之前），
# 工作目录为 avbox/ 主体目录（路径写法同 9d 块：app/src/main/java/...）。
import pathlib, sys
def die(msg):
    print("[48v29] ERROR " + msg, file=sys.stderr); sys.exit(1)
def load(rel):
    p = pathlib.Path(rel)
    if not p.is_file(): die("目标文件缺失 " + rel)
    return p, p.read_text(encoding="utf-8")
def apply_pairs(rel, pairs, verify):
    p, s = load(rel)
    if "[48v29]" in s:
        for key in verify:
            if key not in s: die(rel + " 已有 v29 标记但新代码缺失：" + key[:60])
        print("[48v29] " + rel + " 已修，跳过")
        return
    for old, new in pairs:
        if s.count(old) != 1: die(rel + " 锚点出现次数 != 1：" + old[:60])
        s = s.replace(old, new)
    for key in verify:
        if key not in s: die(rel + " 替换后新代码缺失：" + key[:60])
    p.write_text(s, encoding="utf-8")
    print("[48v29] " + rel + " 已修")

# --- 4) 液态控制台加队列入口 ---
# 根因：48v4 黑胶/控制台替换长条迷你条时，PhoneBottomBar 的 onOpenQueue 参数
# （AppNavigation 已接 { queueOpen = true }，打开上游 QueueSheet）没有往下传，
# VinylHost/VinylConsole 根本没接，队列入口丢失。此处把现成回调透传到控制台
# 顶行加 QueueMusic 图标按钮（图标与 LargeScreen.kt:223 同款），点按先关控制台
# 再开上游 QueueSheet（state/actions 真实队列，非摆设）。
apply_pairs(
    "app/src/main/java/com/github/mytv/music/ui/adaptive/PhoneBottomBar.kt",
    [
        ("import androidx.compose.material.icons.filled.SkipPrevious // [48v4]\n",
         "import androidx.compose.material.icons.filled.SkipPrevious // [48v4]\n"
         "import androidx.compose.material.icons.automirrored.filled.QueueMusic // [48v29]\n"),
        ("        VinylHost(state, position, actions, Modifier.fillMaxSize())",
         "        VinylHost(state, position, actions, onOpenQueue, Modifier.fillMaxSize()) // [48v29]"),
        ("private fun VinylHost(\n"
         "    state: MusicUiState,\n"
         "    position: State<Long>,\n"
         "    actions: MusicActions,\n"
         "    modifier: Modifier = Modifier,\n"
         ") {",
         "private fun VinylHost(\n"
         "    state: MusicUiState,\n"
         "    position: State<Long>,\n"
         "    actions: MusicActions,\n"
         "    onOpenQueue: () -> Unit, // [48v29]\n"
         "    modifier: Modifier = Modifier,\n"
         ") {"),
        ("                    onCoverClick = {\n"
         "                        showVinylConsole = false\n"
         "                        actions.openNowPlaying()\n"
         "                    },",
         "                    onCoverClick = {\n"
         "                        showVinylConsole = false\n"
         "                        actions.openNowPlaying()\n"
         "                    },\n"
         "                    onOpenQueue = { // [48v29]\n"
         "                        showVinylConsole = false\n"
         "                        onOpenQueue()\n"
         "                    },"),
        ("    onClose: () -> Unit,\n"
         "    onCoverClick: () -> Unit,\n"
         ") {",
         "    onClose: () -> Unit,\n"
         "    onCoverClick: () -> Unit,\n"
         "    onOpenQueue: () -> Unit, // [48v29]\n"
         ") {"),
        ("                IconButton(onClick = onClose, modifier = Modifier.size(40.dp)) {\n"
         "                    Icon(Icons.Filled.Close, \"关闭\", tint = MaterialTheme.colorScheme.onSurface)\n"
         "                }",
         "                Row(verticalAlignment = Alignment.CenterVertically) { // [48v29] 队列入口与关闭并排\n"
         "                    IconButton(onClick = onOpenQueue, modifier = Modifier.size(40.dp)) {\n"
         "                        Icon(Icons.AutoMirrored.Filled.QueueMusic, \"播放队列\", tint = MaterialTheme.colorScheme.onSurface)\n"
         "                    }\n"
         "                    IconButton(onClick = onClose, modifier = Modifier.size(40.dp)) {\n"
         "                        Icon(Icons.Filled.Close, \"关闭\", tint = MaterialTheme.colorScheme.onSurface)\n"
         "                    }\n"
         "                }"),
    ],
    ["Icons.AutoMirrored.Filled.QueueMusic",
     "VinylHost(state, position, actions, onOpenQueue, Modifier.fillMaxSize())"],
)

# --- 5) 播放岛与黑胶同屏重复：App 前台时隐藏悬浮播放岛 ---
# 根因：PlaybackIslandService 是 TYPE_APPLICATION_OVERLAY 悬浮窗，只看
# mode/原生岛/权限（floatingIslandAllowed），不看 App 是否前台；App 内已有
# 黑胶+控制台，同屏重复。前台判断复用现成 ForegroundActivity（MyMusicApp
# 生命周期回调维护，resumed 非空/paused 清空，覆盖主体与 myMusic 全部页面）。
# 服务已有 500/1000ms 周期循环，挂上可见性刷新；collect/onStartCommand
# 渲染后也立即刷一次，避免起播瞬间闪现。原生岛（小米/荣耀通知胶囊）不在此列。
apply_pairs(
    "app/src/main/java/com/github/mytv/music/overlay/PlaybackIslandService.kt",
    [
        ("import com.github.mytv.music.MyMusicApp\n",
         "import com.github.mytv.music.ForegroundActivity // [48v29]\n"
         "import com.github.mytv.music.MyMusicApp\n"),
        ("                    renderContent()\n"
         "                    updateProgress()\n"
         "                }",
         "                    renderContent()\n"
         "                    updateProgress()\n"
         "                    updateForegroundVisibility() // [48v29]\n"
         "                }"),
        ("        renderContent()\n"
         "        updateProgress()\n"
         "        return START_NOT_STICKY",
         "        renderContent()\n"
         "        updateProgress()\n"
         "        updateForegroundVisibility() // [48v29]\n"
         "        return START_NOT_STICKY"),
        ("                if (root != null) {\n"
         "                    updateProgress()",
         "                if (root != null) {\n"
         "                    updateForegroundVisibility() // [48v29]\n"
         "                    updateProgress()"),
        ("    private fun removeOverlay() {",
         "    // [48v29] App 前台时黑胶/控制台已在屏，悬浮岛让路隐藏；退到后台恢复显示\n"
         "    private fun updateForegroundVisibility() {\n"
         "        root?.visibility = if (ForegroundActivity.get() != null) View.GONE else View.VISIBLE\n"
         "    }\n"
         "\n"
         "    private fun removeOverlay() {"),
    ],
    ["updateForegroundVisibility()",
     "ForegroundActivity.get() != null"],
)

# --- 7) 音乐 tab 两步进入改一步 ---
# 根因：[48v2] 把 MYMUSIC 做成 pager 页，页里只有一个“进入 myMusic”按钮，
# 点 tab 先落按钮页、再点按钮才启动 MainActivity（再走启动屏）。
# 改法：三处导航（ShortNavigationBar/FloatingNavBar/NavigationRail）共用的
# selectTab 拦截 MYMUSIC——点击即启动、不切 pager，返回落回原 tab；
# 滑动 pager 落到该页时 LaunchedEffect 同样直达（launched 用 rememberSaveable，
# 返回后不重复启动、切走重置；按钮保留作兜底）。比 tab 身份不比下标。
apply_pairs(
    "app/src/main/java/com/github/avbox/osc/ui/page/MainScreen.kt",
    [
        ("import androidx.compose.runtime.remember\n",
         "import androidx.compose.runtime.mutableStateOf // [48v29]\n"
         "import androidx.compose.runtime.remember\n"
         "import androidx.compose.runtime.saveable.rememberSaveable // [48v29]\n"
         "import androidx.compose.runtime.setValue // [48v29]\n"),
        ("    val selectTab: (Int) -> Unit = { index ->\n"
         "        scope.launch {",
         "    val selectTab: (Int) -> Unit = { index ->\n"
         "        // [48v29] 音乐 tab 一步直达：点击即启动 myMusic，不切 pager、不经按钮页\n"
         "        if (visibleTabs.getOrNull(index) == AppTab.MYMUSIC) {\n"
         "            context.startActivity(Intent(context, com.github.mytv.music.MainActivity::class.java))\n"
         "        } else scope.launch {"),
        ("                                AppTab.MYMUSIC -> { val ctx = LocalContext.current; Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { Button(onClick = { ctx.startActivity(Intent(ctx, com.github.mytv.music.MainActivity::class.java)) }) { Text(\"进入 myMusic\") } } } // [48v2]",
         "                                AppTab.MYMUSIC -> { // [48v2][48v29] 滑动落到此页也直达（点击走 selectTab 拦截）\n"
         "                                    val ctx = LocalContext.current\n"
         "                                    val isCurrent = page == pagerState.targetPage\n"
         "                                    var launched by rememberSaveable { mutableStateOf(false) }\n"
         "                                    LaunchedEffect(isCurrent) {\n"
         "                                        if (isCurrent && !launched) {\n"
         "                                            launched = true\n"
         "                                            ctx.startActivity(Intent(ctx, com.github.mytv.music.MainActivity::class.java))\n"
         "                                        } else if (!isCurrent) {\n"
         "                                            launched = false\n"
         "                                        }\n"
         "                                    }\n"
         "                                    Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { Button(onClick = { ctx.startActivity(Intent(ctx, com.github.mytv.music.MainActivity::class.java)) }) { Text(\"进入 myMusic\") } }\n"
         "                                }"),
    ],
    ["visibleTabs.getOrNull(index) == AppTab.MYMUSIC",
     "rememberSaveable { mutableStateOf(false) }"],
)
print("[48v29] 补丁完成（B 组：队列入口/播放岛前台隐藏/音乐 tab 一步直达）")
PYEOF48V29B

python3 - <<'PYEOF48V29C'
# [48v29] 建议块 C（调查项 8/9/10）：插入 48 脚本 9d 之后、10 收尾之前，
# 以 python3 - <<'heredoc' heredoc 形式。工作目录兼容仓库根（avbox/ 为主体）
# 与 avbox/ 本身（尾块现状）两种：有 avbox/ 目录则以它为根，否则以当前目录为根。
# 8) QuickJS：核实无不兼容（见报告），只把许可文案 2.4.0 对齐实际 3.2.3，
#    并断言依赖声明不漂移（漂移即 exit 1，逼重新核实中断符号）。
# 9) 人声分离：模型固定 HF 提交 + SHA-256 校验后才落盘；ORT 的 .so 无公开
#    SHA-256 值，Range 抽取路径补中央目录 CRC32 核对（整包路径 ZipInputStream 自带）。
# 10) 设置文案「迷你播放器」残留 5 处改黑胶挂件/控制台/正在播放说法，只改可见文案。
import pathlib, sys

MARK = "[48v29]"
ROOT = pathlib.Path("avbox") if pathlib.Path("avbox").is_dir() else pathlib.Path(".")


def die(msg):
    print(MARK + " ERROR " + msg, file=sys.stderr)
    sys.exit(1)


def load(rel):
    p = ROOT / rel
    if not p.is_file():
        die("目标文件缺失 " + str(p))
    return p, p.read_text(encoding="utf-8")


def patch(rel, pairs, must_have, must_not):
    """pairs 全量替换（每锚点恰 1 次）；已带标记则只断言新文案在、旧文案不在。"""
    p, s = load(rel)
    if MARK in s:
        for t in must_have:
            if t not in s:
                die(rel + " 已有标记但新文案缺失：" + t[:50])
        for t in must_not:
            if t in s:
                die(rel + " 已有标记但旧文案仍在：" + t[:50])
        print(MARK + " " + rel + " 已修，跳过")
        return
    for old, new in pairs:
        if s.count(old) != 1:
            die(rel + " 锚点出现次数 != 1：" + old[:60])
        s = s.replace(old, new)
    for t in must_have:
        if t not in s:
            die(rel + " 替换后新文案缺失：" + t[:50])
    for t in must_not:
        if t in s:
            die(rel + " 替换后旧文案仍在：" + t[:50])
    p.write_text(s, encoding="utf-8")
    print(MARK + " " + rel + " 已修")


# ---------- 8) QuickJS 依赖声明断言（只读，每跑必查） ----------
_, catalog = load("gradle/libs.versions.toml")
if catalog.count('quickjsWrapper = "3.2.3"') != 1:
    die("catalog quickjsWrapper 不是恰一处 3.2.3，QuickJS 版本已漂移，须重新核实中断符号")
for alias in ("quickjs-wrapper-android", "quickjs-wrapper-java"):
    if catalog.count(alias) != 1 or "version.ref = \"quickjsWrapper\"" not in catalog:
        die("catalog 缺 " + alias + " 别名或未走 quickjsWrapper 版本键")
_, appbg = load("app/build.gradle.kts")
if appbg.count('implementation(project(":quickjs"))') != 1:
    die("app 未恰一处依赖 :quickjs 模块")
if "quickjs" in appbg.replace('implementation(project(":quickjs"))', ""):
    die("app 另有 QuickJS 依赖声明，可能与主体 3.2.3 冲突")
_, qbg = load("quickjs/build.gradle.kts")
for dep in ("api(libs.quickjs.wrapper.android)", "api(libs.quickjs.wrapper.java)"):
    if qbg.count(dep) != 1:
        die("quickjs 模块缺 " + dep)
print(MARK + " QuickJS 依赖声明核实：主体 :quickjs 导出 wrapper 3.2.3，无第二份声明")

# ---------- 8)+10) SettingsSubScreens：许可版本号 + 模糊/布局文案 ----------
patch(
    "app/src/main/java/com/github/mytv/music/ui/settings/SettingsSubScreens.kt",
    [
        (
            '"LX Music / QuickJS" to "自定义音源使用落雪音乐移动版的自定义源协议适配层（Apache-2.0）与 QuickJS Wrapper 2.4.0（Apache-2.0）。pdone 音源合集仅作为导入入口，应用不内置其中的脚本。",',
            '"LX Music / QuickJS" to "自定义音源使用落雪音乐移动版的自定义源协议适配层（Apache-2.0）与 QuickJS Wrapper 3.2.3（Apache-2.0）。pdone 音源合集仅作为导入入口，应用不内置其中的脚本。", // [48v29] 实际走主体 :quickjs 的 3.2.3，非上游 2.4.0',
        ),
        (
            'if (tv) "电视在“自动”下不做实时模糊，迷你播放器和导航栏改用不透明底色，滑动更流畅。"',
            'if (tv) "电视在“自动”下不做实时模糊，底部播放条和导航栏改用不透明底色，滑动更流畅。" // [48v29]',
        ),
        (
            'else "自动：Android 12 以上且内存充足时，迷你播放器和导航栏用磨砂底；关闭后改用不透明底色。",',
            'else "自动：Android 12 以上且内存充足时，底部播放条和导航栏用磨砂底；关闭后改用不透明底色。", // [48v29]',
        ),
        (
            'LayoutMode.Phone -> "固定竖屏，使用底部导航和迷你播放器。"',
            'LayoutMode.Phone -> "固定竖屏，使用底部导航和黑胶挂件。" // [48v29]',
        ),
    ],
    must_have=["QuickJS Wrapper 3.2.3", "底部播放条和导航栏", "底部导航和黑胶挂件"],
    must_not=["QuickJS Wrapper 2.4.0", "迷你播放器和导航栏", "底部导航和迷你播放器"],
)

# ---------- 10) LyricsSettingsScreen：点按目标文案 ----------
patch(
    "app/src/main/java/com/github/mytv/music/ui/settings/LyricsSettingsScreen.kt",
    [
        (
            'item(key = "miniTargetHead", contentType = "sectionHeader") { SectionLabel("点按迷你播放器打开") }',
            'item(key = "miniTargetHead", contentType = "sectionHeader") { SectionLabel("点按正在播放打开") } // [48v29] 手机是黑胶挂件/控制台、平板电视是底部播放条/导航栏，统一称正在播放',
        ),
        (
            'window.isPhone -> "海报墙把播放队列铺成一面封面墙，正在放的歌放大显示歌词。选了海报墙，上滑迷你播放器仍然打开播放页。"',
            'window.isPhone -> "海报墙把播放队列铺成一面封面墙，正在放的歌放大显示歌词。手机上点黑胶挂件打开控制台，再点控制台封面打开所选页面。" // [48v29] 黑胶无上滑手势，原说明已不成立',
        ),
    ],
    must_have=["点按正在播放打开", "点黑胶挂件打开控制台，再点控制台封面打开所选页面"],
    must_not=['SectionLabel("点按迷你播放器打开")', "上滑迷你播放器仍然打开播放页"],
)

# ---------- 9) SeparationEngine：模型固定提交 + SHA-256、ORT CRC ----------
SEP = "app/src/main/java/com/github/mytv/music/playback/karaoke/SeparationEngine.kt"
VOCALS_SHA = "24cef84aedcd1fe87c0b743ef3370ad34dc1fabf6c9014d6128a75a538c7b668"
ACCOMP_SHA = "d14cea55793cc531a5875f5f4da08207d1c5ab9292e8e0099a104eecb014fcc0"
HF_COMMIT = "93ba771920ade509f8cbd6825b1a90856c797e08"
patch(
    SEP,
    [
        (
            "import java.nio.ByteOrder\n",
            "import java.nio.ByteOrder\nimport java.security.MessageDigest // [48v29]\n",
        ),
        (
            '"https://hf-mirror.com/csukuangfj/sherpa-onnx-spleeter-2stems-fp16/resolve/main/",',
            '"https://hf-mirror.com/csukuangfj/sherpa-onnx-spleeter-2stems-fp16/resolve/' + HF_COMMIT + '/", // [48v29] 固定提交，不跟 main 漂移',
        ),
        (
            '"https://huggingface.co/csukuangfj/sherpa-onnx-spleeter-2stems-fp16/resolve/main/",',
            '"https://huggingface.co/csukuangfj/sherpa-onnx-spleeter-2stems-fp16/resolve/' + HF_COMMIT + '/", // [48v29]',
        ),
        (
            """    private val models = mapOf(
        "vocals.fp16.onnx" to 19_681_017L,
        "accompaniment.fp16.onnx" to 19_681_024L,
    )
""",
            """    private val models = mapOf(
        "vocals.fp16.onnx" to 19_681_017L,
        "accompaniment.fp16.onnx" to 19_681_024L,
    )

    // [48v29] 上面固定提交下两个模型的 SHA-256；大小对上不等于内容对上，校验不过不落盘。
    // 模型若更新，提交、大小、哈希三处须一起改（大小本就是写死的，更新本来就会拦下）。
    private val modelSha256 = mapOf(
        "vocals.fp16.onnx" to "%s",
        "accompaniment.fp16.onnx" to "%s",
    )
""" % (VOCALS_SHA, ACCOMP_SHA),
        ),
        (
            """        for ((name, size) in models) {
            val file = File(dir, name)
            if (file.length() == size) {
                report(size)
                continue
            }
            val tmp = File(dir, "$name.part")
            firstSuccess(modelBases) { base -> download(base + name, tmp, report, cancelled) }
            if (tmp.length() != size) throw IOException("$name 大小不对：${tmp.length()}")
            file.delete()
            if (!tmp.renameTo(file)) throw IOException("无法保存 $name")
        }
""",
            """        for ((name, size) in models) {
            val file = File(dir, name)
            val expectedSha = modelSha256.getValue(name)
            if (file.length() == size && sha256(file) == expectedSha) { // [48v29] 已装的也验，坏了重下
                report(size)
                continue
            }
            val tmp = File(dir, "$name.part")
            firstSuccess(modelBases) { base ->
                download(base + name, tmp, report, cancelled)
                if (tmp.length() != size) throw IOException("$name 大小不对：${tmp.length()}")
                if (sha256(tmp) != expectedSha) { // [48v29] 校验不过换下一个源，都不过不落盘
                    tmp.delete()
                    throw IOException("$name 校验失败")
                }
            }
            file.delete()
            if (!tmp.renameTo(file)) throw IOException("无法保存 $name")
        }
""",
        ),
        (
            "    fun delete(context: Context) {",
            """    // [48v29] 整文件 SHA-256（十六进制小写）。
    private fun sha256(file: File): String {
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().buffered().use { input ->
            val buffer = ByteArray(64 * 1024)
            while (true) {
                val read = input.read(buffer)
                if (read < 0) break
                digest.update(buffer, 0, read)
            }
        }
        return digest.digest().joinToString("") { "%02x".format(it) }
    }

    fun delete(context: Context) {""",
        ),
        (
            "            val method = cd.getShort(p + 10).toInt() and 0xffff\n",
            "            val method = cd.getShort(p + 10).toInt() and 0xffff\n"
            "            val crc = cd.getInt(p + 16).toLong() and 0xffffffffL // [48v29] 中央目录 CRC，Range 抽取后核对（整包路径 ZipInputStream 自带）\n",
        ),
        (
            "                    SeparationEngine.copy(stream, target, {}, cancelled)\n",
            """                    SeparationEngine.copy(stream, target, {}, cancelled)
                    val actualCrc = java.util.zip.CRC32().apply { // [48v29]
                        target.inputStream().buffered().use { input ->
                            val buffer = ByteArray(64 * 1024)
                            while (true) {
                                val read = input.read(buffer)
                                if (read < 0) break
                                update(buffer, 0, read)
                            }
                        }
                    }.value
                    if (actualCrc != crc) {
                        target.delete()
                        throw IOException("$entry 校验失败")
                    }
""",
        ),
    ],
    must_have=[VOCALS_SHA, ACCOMP_SHA, HF_COMMIT, "modelSha256", "actualCrc != crc"],
    must_not=["resolve/main/", "if (file.length() == size) {"],
)
print(MARK + " 补丁完成")
PYEOF48V29C

# ============ 9f. [48v31] 母带落 320 修 ============
info "== 9f. [48v31] 锁高档洛雪层不回落 Auto =="
python3 - <<'PYEOF48V31'
import pathlib, sys
def die(msg):
    print("[48v31] ERROR " + msg, file=sys.stderr); sys.exit(1)
rel = "app/src/main/java/com/github/mytv/music/data/lx/LxProtocol.kt"
p = pathlib.Path(rel)
if not p.is_file(): die("目标文件缺失 " + rel)
s = p.read_text(encoding="utf-8")
verify = ["[48v31] 锁高档不回落 Auto", '"vivid", "atmos_51"']
if "[48v31]" in s:
    for n in verify:
        if n not in s: die(rel + " 已有 v31 标记但关键行缺失：" + n)
    print("[48v31] " + rel + " 已修，跳过")
else:
    pairs = [
        (
            '"spatial", "sky", "jyeffect", "atmos", "q000", "dolby" -> listOf("atmos", "atmos_plus", "hires", "flac24bit", "flac")',
            '"spatial", "sky", "jyeffect", "atmos", "q000", "dolby", "vivid", "atmos_51" -> listOf("atmos", "atmos_plus", "hires", "flac24bit", "flac")',
        ),
        (
            """    fun attemptQualities(capability: LxCapability, requested: String): List<String?> =
        preferredQualities(capability, requested)
            .ifEmpty { preferredQualities(capability, "auto") }
            .ifEmpty { capability.qualities }
            .ifEmpty { listOf<String?>(null) }""",
            """    fun attemptQualities(capability: LxCapability, requested: String): List<String?> {
        // [48v31] 锁高档不回落 Auto：母带首轮失败后换源层顺位试全景声/无损时，
        // 洛雪层若因档位无交集自动回落 Auto 链（320k 排第一），320 会抢在无损前面成功返回。
        // 锁高档只试偏好链，交集为空就返回空表让换源层继续顺位，全失败才由 Auto 保出声。
        val lockedHigh = requested.trim().lowercase() in setOf(
            "lossless", "flac", "f000",
            "hires", "hi_res", "hi-res", "24bit", "sq", "zq", "zq24",
            "ultra", "640", "640k", "ogg", "o801",
            "spatial", "sky", "jyeffect", "atmos", "q000", "dolby", "vivid", "atmos_51",
            "master", "ai00", "zq32", "jymaster",
        )
        val preferred = preferredQualities(capability, requested)
        if (lockedHigh) return preferred
        return preferred
            .ifEmpty { preferredQualities(capability, "auto") }
            .ifEmpty { capability.qualities }
            .ifEmpty { listOf<String?>(null) }
    }""",
        ),
    ]
    for old, new in pairs:
        if s.count(old) != 1: die(rel + " 锚点出现次数 != 1：" + old[:60])
        s = s.replace(old, new)
    for n in verify:
        if n not in s: die(rel + " 补丁后关键行缺失：" + n)
    p.write_text(s, encoding="utf-8")
    print("[48v31] " + rel + " 已修")
print("[48v31] 补丁完成")
PYEOF48V31

# ============ 9g. [48v32] K歌审计18项整改 ============
info "== 9g. [48v32] K歌18项整改 =="
python3 - <<'PYEOF48V32'
import pathlib, sys
def die(msg):
    print("[48v32] ERROR " + msg, file=sys.stderr); sys.exit(1)
PATCHES = {'app/src/main/java/com/github/mytv/music/playback/CrossfadeController.kt': [('        // 换过页了：只管把尾巴按原曲线淡完，不管设置怎么变，也不预载再下一首（两路播放器都占着）\n        fade?.takeIf { it.switched }?.let { active ->\n            tickTail(active, player)\n            return\n        }\n        // 不过渡：整首放完由播放器自己接下一首，不预载也不叠\n        if (!enabled || mode == CrossfadeMode.None) return\n', '        // 换过页了：只管把尾巴按原曲线淡完，不管设置怎么变，也不预载再下一首（两路播放器都占着）\n        fade?.takeIf { it.switched }?.let { active ->\n            tickTail(active, player)\n            return\n        }\n        // [48v32] K 歌页里不做交叉淡化/Automix：下一首不能提前叠进来污染结算与打分\n        if (com.github.mytv.music.playback.karaoke.Karaoke.state.value.stage) {\n            if (fade != null || secondary != null) cancel("K歌中")\n            return\n        }\n        // 不过渡：整首放完由播放器自己接下一首，不预载也不叠\n        if (!enabled || mode == CrossfadeMode.None) return\n')], 'app/src/main/java/com/github/mytv/music/playback/VocalMixAudioProcessor.kt': [('        if (frames == 0) return\n        syncAnchor()\n        val supported = channels in 1..2\n        if (!supported) {\n', '        if (frames == 0) return\n        syncAnchor()\n        // [48v32] 单/多声道实时消人声不可用、已判定单声道内容持续上报，换歌时序错过也不假报可用\n        if (channels != 2) Karaoke.reportLive(source, false)\n        else if (liveDecided) Karaoke.reportLive(source, liveOk)\n        val supported = channels in 1..2\n        if (!supported) {\n'), ('        if (channels == 1) Karaoke.reportLive(source, false)\n', '        if (channels > 0 && channels != 2) Karaoke.reportLive(source, false) // [48v32] 多声道同样不可用\n')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/Karaoke.kt': [('    val live: SourceStatus = SourceStatus(SourceState.Ready),\n', '    val live: SourceStatus = SourceStatus(SourceState.Idle), // [48v32] 声道未判定不假报可用\n'), ('        mutableState.update {\n            it.copy(\n                mediaId = mediaId,\n                keyShift = 0,\n                live = SourceStatus(SourceState.Ready),\n                stem = SourceStatus(),\n                instrumental = SourceStatus(),\n                active = AccompanimentSource.Live,\n                direct = false,\n            )\n        }\n', '        // [48v32] 某一槽已判定过这首的声道就沿用；没判定是 Idle，不假报 Ready\n        val knownLive = (0 until 2).firstNotNullOfOrNull { slot ->\n            liveOk.get(slot)?.takeIf { slotMedia.get(slot) == mediaId }\n        }\n        mutableState.update {\n            it.copy(\n                mediaId = mediaId,\n                keyShift = 0,\n                live = SourceStatus(\n                    when (knownLive) {\n                        true -> SourceState.Ready\n                        false -> SourceState.Unavailable\n                        null -> SourceState.Idle\n                    },\n                ),\n                stem = SourceStatus(),\n                instrumental = SourceStatus(),\n                active = if (knownLive == false) null else AccompanimentSource.Live,\n                direct = false,\n            )\n        }\n'), ('    /** 音频线程：这一路的歌是不是单声道（单声道没法实时消人声）。 */\n    fun reportLive(source: Int, ok: Boolean) {\n        if (liveOk.get(source) == ok) return\n        liveOk.set(source, ok)\n        val media = slotMedia.get(source) ?: return\n        if (media != state.value.mediaId) return\n        mutableState.update {\n            it.copy(live = SourceStatus(if (ok) SourceState.Ready else SourceState.Unavailable)).withActive()\n        }\n    }\n', '    /** 音频线程：这一路的歌是不是单声道（单声道没法实时消人声）。可重复上报，状态已对上就直接返回。 */\n    fun reportLive(source: Int, ok: Boolean) { // [48v32] 换歌时序错过上报时靠重复上报补上\n        val media = slotMedia.get(source) ?: return\n        if (media != state.value.mediaId) {\n            liveOk.set(source, ok)\n            return\n        }\n        val expected = if (ok) SourceState.Ready else SourceState.Unavailable\n        if (liveOk.get(source) == ok && state.value.live.state == expected) return\n        liveOk.set(source, ok)\n        mutableState.update {\n            it.copy(live = SourceStatus(expected)).withActive()\n        }\n    }\n')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/KaraokePrefs.kt': [('import kotlinx.coroutines.flow.MutableStateFlow\n', 'import kotlinx.coroutines.flow.MutableStateFlow\nimport java.util.Base64 // [48v32]\n'), ('    /** 歌词时间（毫秒，正数 = 歌词往后挪）：按歌记。 */\n    fun lyricOffsetMs(mediaId: String): Int = prefs?.getInt("lyric_${mediaId.hashCode()}", 0) ?: 0\n\n    fun setLyricOffsetMs(mediaId: String, value: Int) {\n        prefs?.edit()?.putInt("lyric_${mediaId.hashCode()}", value)?.apply()\n    }\n}\n', '    /** 歌词时间（毫秒，正数 = 歌词往后挪）：按歌记。新键用完整 mediaId 编码，无 hashCode 碰撞；旧键只读迁移。 */\n    private fun lyricKey(mediaId: String): String =\n        "lyric2_" + Base64.getUrlEncoder().withoutPadding().encodeToString(mediaId.toByteArray(Charsets.UTF_8)) // [48v32]\n\n    fun lyricOffsetMs(mediaId: String): Int = prefs?.let { sp ->\n        if (sp.contains(lyricKey(mediaId))) sp.getInt(lyricKey(mediaId), 0)\n        else sp.getInt("lyric_${mediaId.hashCode()}", 0)\n    } ?: 0\n\n    fun setLyricOffsetMs(mediaId: String, value: Int) {\n        prefs?.edit()?.putInt(lyricKey(mediaId), value)?.remove("lyric_${mediaId.hashCode()}")?.apply() // [48v32]\n    }\n}\n')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/KaraokeSources.kt': [('import kotlinx.coroutines.launch\n', 'import kotlinx.coroutines.cancelAndJoin // [48v32]\nimport kotlinx.coroutines.launch\n'), ('        scope.launch {\n            Karaoke.state.map { it.enabled }.distinctUntilChanged().collect { on ->\n                if (on) prepare(Karaoke.state.value.mediaId)\n            }\n        }\n', '        scope.launch {\n            Karaoke.state.map { it.enabled }.distinctUntilChanged().collect { on ->\n                if (on) {\n                    prepare(Karaoke.state.value.mediaId)\n                } else {\n                    // [48v32] 关伴唱取消自动来源并复位 Working，面板不再假报查找中/正在用\n                    sourceJob?.cancel()\n                    val mediaId = Karaoke.state.value.mediaId\n                    if (Karaoke.state.value.stem.state == SourceState.Working) {\n                        Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(), mediaId)\n                    }\n                    if (Karaoke.state.value.instrumental.state == SourceState.Working) {\n                        Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(), mediaId)\n                        noteAuto(mediaId, SourceState.Idle)\n                    }\n                }\n            }\n        }\n'), ('    fun clearCache() {\n        scope.launch {\n            StemCache.clear(appContext)\n            mutableCache.value = 0\n        }\n    }\n\n    fun cachedEntries(): List<StemCache.Entry> = StemCache.entries(appContext)\n\n    /** 录音合成要重新取原曲：和找伴奏版用同一个取地址的办法。 */\n    internal suspend fun resolveUrl(song: Song): String? = runCatching { resolver(song) }.getOrNull()\n\n    fun deleteCached(entry: StemCache.Entry) {\n        scope.launch {\n            StemCache.delete(entry)\n            mutableCache.value = StemCache.totalBytes(appContext)\n        }\n    }\n', '    fun clearCache() { // [48v32] 先取消并等写缓存的活停下再删，删完来源状态复位\n        val auto = sourceJob\n        val pick = pickJob\n        auto?.cancel()\n        pick?.cancel()\n        scope.launch {\n            auto?.cancelAndJoin()\n            pick?.cancelAndJoin()\n            StemCache.clear(appContext)\n            mutableCache.value = 0\n            val mediaId = Karaoke.state.value.mediaId\n            if (mediaId.isNotEmpty()) {\n                Karaoke.attachStem(null, AccompanimentSource.Instrumental)\n                Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(), mediaId)\n                Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(), mediaId)\n                noteAuto(mediaId, SourceState.Idle)\n            }\n        }\n    }\n\n    fun cachedEntries(): List<StemCache.Entry> = StemCache.entries(appContext)\n\n    /** 录音合成要重新取原曲：和找伴奏版用同一个取地址的办法。 */\n    internal suspend fun resolveUrl(song: Song): String? = runCatching { resolver(song) }.getOrNull()\n\n    fun deleteCached(entry: StemCache.Entry) { // [48v32] 删缓存先取消并等自动/手动写入停下\n        val auto = sourceJob\n        val pick = pickJob\n        auto?.cancel()\n        pick?.cancel()\n        scope.launch {\n            auto?.cancelAndJoin()\n            pick?.cancelAndJoin()\n            StemCache.delete(entry)\n            mutableCache.value = StemCache.totalBytes(appContext)\n            val mediaId = Karaoke.state.value.mediaId\n            if (mediaId.isNotEmpty() && Karaoke.currentStem != null && !StemCache.has(appContext, mediaId)) {\n                Karaoke.attachStem(null, AccompanimentSource.Instrumental)\n                Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(), mediaId)\n                Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(), mediaId)\n            }\n        }\n    }\n'), ('        pickJob = scope.launch {\n            try {\n                val failure = alignManual(mediaId, song, candidate)\n', '        pickJob = scope.launch {\n            sourceJob?.cancelAndJoin() // [48v32] 手动选伴奏先停自动来源，免得并发写同一缓存\n            try {\n                val failure = alignManual(mediaId, song, candidate)\n'), ('        pickJob = scope.launch {\n            try {\n                val track = StemCache.writeDirect(appContext, mediaId, decoded.second, decoded.third, song, candidate.key)\n                    ?: error("写伴奏版失败")\n', '        pickJob = scope.launch {\n            sourceJob?.cancelAndJoin() // [48v32] 直接放伴奏版写缓存前先停自动来源\n            try {\n                val track = StemCache.writeDirect(appContext, mediaId, decoded.second, decoded.third, song, candidate.key)\n                    ?: error("写伴奏版失败")\n'), ('        sourceJob?.cancel()\n        scope.launch {\n            if (Karaoke.state.value.active == AccompanimentSource.Instrumental && Karaoke.currentStem?.mediaId == mediaId) {\n                Karaoke.attachStem(null, AccompanimentSource.Instrumental)\n            }\n            StemCache.deleteInstrumental(appContext, mediaId)\n            mutableCache.value = StemCache.totalBytes(appContext)\n            prepare(mediaId, instrumental = true)\n        }\n', '        sourceJob?.cancel()\n        scope.launch {\n            pickJob?.cancelAndJoin() // [48v32] 自动查找重开前等手动/自动旧活停下再删缓存\n            sourceJob?.cancelAndJoin()\n            if (Karaoke.state.value.active == AccompanimentSource.Instrumental && Karaoke.currentStem?.mediaId == mediaId) {\n                Karaoke.attachStem(null, AccompanimentSource.Instrumental)\n            }\n            StemCache.deleteInstrumental(appContext, mediaId)\n            mutableCache.value = StemCache.totalBytes(appContext)\n            prepare(mediaId, instrumental = true)\n        }\n'), ('    private fun prepare(mediaId: String, separate: Boolean = false, instrumental: Boolean = false, force: Boolean = false) {\n        if (mediaId.isEmpty() || !::appContext.isInitialized) return\n        sourceJob?.cancel()\n', '    private fun prepare(mediaId: String, separate: Boolean = false, instrumental: Boolean = false, force: Boolean = false) {\n        if (mediaId.isEmpty() || !::appContext.isInitialized) return\n        if (pickJob?.isActive == true && mutablePicker.value.mediaId == mediaId) return // [48v32] 手动选伴奏进行中，自动来源不并发写同一缓存\n'), ('    private var pickJob: Job? = null\n', '    private var pickJob: Job? = null\n    @Volatile private var engineDeleting = false // [48v32] 删除期间禁止新装/新分离，避免和释放竞态\n'), ('    fun installEngine() {\n        if (installJob?.isActive == true) return\n', '    fun installEngine() {\n        if (engineDeleting || installJob?.isActive == true) return // [48v32]\n'), ('    fun cancelInstall() {\n        installJob?.cancel()\n        mutableEngine.value = EngineState.NotInstalled\n    }\n\n    fun deleteEngine() {\n        installJob?.cancel()\n        sourceJob?.cancel()\n        scope.launch {\n            SeparationEngine.delete(appContext)\n            mutableEngine.value = EngineState.NotInstalled\n        }\n    }\n', '    fun cancelInstall() {\n        val job = installJob\n        // [48v32] 只发取消，状态由安装协程收尾时写；先写 NotInstalled 会和仍在落盘的线程打架\n        if (job?.isActive == true) job.cancel() else mutableEngine.value = EngineState.NotInstalled\n    }\n\n    fun deleteEngine() {\n        if (engineDeleting) return // [48v32]\n        engineDeleting = true\n        val install = installJob\n        val source = sourceJob\n        install?.cancel()\n        source?.cancel()\n        scope.launch {\n            try {\n                // [48v32] 等下载与在跑的分离真正结束再删文件/释放会话，不和原生推理竞态\n                install?.join()\n                source?.join()\n                SeparationEngine.delete(appContext)\n                mutableEngine.value = EngineState.NotInstalled\n            } finally {\n                engineDeleting = false\n            }\n        }\n    }\n'), ('    private fun prepare(mediaId: String, separate: Boolean = false, instrumental: Boolean = false, force: Boolean = false) {\n        if (mediaId.isEmpty() || !::appContext.isInitialized) return\n', '    private fun prepare(mediaId: String, separate: Boolean = false, instrumental: Boolean = false, force: Boolean = false) {\n        if (engineDeleting || mediaId.isEmpty() || !::appContext.isInitialized) return // [48v32] 删除中不新开分离\n')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/Scorer.kt': [('    /** 从头再来：清掉话筒帧和已打的分。 */\n    fun reset(fromMs: Long = 0) {\n        count = 0\n        results.removeAll { lines[it.line].startMs >= fromMs }\n        nextLine = lines.indexOfFirst { it.endMs > fromMs }.let { if (it < 0) lines.size else it }\n    }\n', '    /** 从头再来：清掉话筒帧和已打的分。 */\n    fun reset(fromMs: Long = 0) {\n        count = 0\n        results.removeAll { lines[it.line].startMs >= fromMs }\n        nextLine = lines.indexOfFirst { it.endMs > fromMs }.let { if (it < 0) lines.size else it }\n    }\n\n    /** [48v32] 时长/难度/歌词行变化重建时继承旧 Scorer 的分数、进度与话筒帧。 */\n    fun inheritFrom(old: Scorer) {\n        results.clear()\n        results.addAll(old.results.filter { it.line in lines.indices })\n        nextLine = old.nextLine.coerceIn(0, lines.size)\n        if (times.size < old.count) {\n            times = LongArray(old.count)\n            midis = FloatArray(old.count)\n        }\n        old.times.copyInto(times, 0, 0, old.count)\n        old.midis.copyInto(midis, 0, 0, old.count)\n        count = old.count\n        keyShift = old.keyShift\n    }\n'), ('    /** 已打分句子的平均分；还没有时是 null。 */\n    val total: Int? get() = if (results.isEmpty()) null else results.map { it.score }.average().roundToInt()\n', '    /** 自己唱且有参考音、能打分的句子总数（总分分母）。 */\n    val scoreableLines: Int = lines.count { line -> // [48v32]\n        line.own && notes.any { it.endMs > line.startMs && it.startMs < line.endMs }\n    }\n\n    /** 有没有收到过话筒帧（没权限/没开话筒时结算不刷 0 分）。 */\n    val hasFrames: Boolean get() = count > 0 // [48v32]\n\n    /** 整首总分：分母含还没唱/没唱的句子，唱一句拿不到 S；一句没打分时是 null。 */\n    val total: Int? get() = if (results.isEmpty()) null // [48v32]\n        else (results.sumOf { it.score }.toDouble() / scoreableLines.coerceAtLeast(results.size)).roundToInt()\n')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/Takes.kt': [('    @Volatile\n    private var recordedFrames = 0L\n', '    @Volatile\n    private var recordedFrames = 0L\n\n    @Volatile\n    private var broken = false // [48v32] 干声与歌曲时间对不上（大缺口/倒跳）就作废，不错位保存\n'), ('        recordedFrames = 0\n        songStartMs = -1\n', '        recordedFrames = 0\n        songStartMs = -1\n        broken = false // [48v32]\n'), ('    /** 话筒线程：[songMs] 是这段第一个样本的歌曲时间；不在播放时传 null（丢掉）。 */\n    fun onSamples(samples: ShortArray, count: Int, songMs: Long?) {\n        if (!recording || songMs == null) return\n        if (songStartMs < 0) songStartMs = songMs\n        recordedFrames += count\n        val copy = samples.copyOf(count)\n        val target = writer ?: return\n        encoder.execute { runCatching { target.write(copy, copy.size) } }\n    }\n', '    /** 话筒线程：[songMs] 是这段第一个样本的歌曲时间；不在播放时传 null（丢掉）。 */\n    fun onSamples(samples: ShortArray, count: Int, songMs: Long?) {\n        if (!recording || songMs == null || broken) return\n        val target = writer ?: return\n        if (songStartMs < 0) {\n            songStartMs = songMs\n        } else {\n            // [48v32] 后台话筒停、歌曲继续走：回来时按缺口补静音，干声不与伴奏错位\n            val gapMs = songMs - (songStartMs + recordedMs)\n            when {\n                gapMs > 900_000L || gapMs < -2_000L -> {\n                    broken = true\n                    return\n                }\n                gapMs > 750L -> {\n                    var remaining = gapMs * MicEngine.SAMPLE_RATE / 1000\n                    recordedFrames += remaining\n                    val silence = ShortArray(MicEngine.SAMPLE_RATE)\n                    while (remaining > 0) {\n                        val chunk = minOf(remaining, silence.size.toLong()).toInt()\n                        encoder.execute { runCatching { target.write(silence, chunk) } }\n                        remaining -= chunk\n                    }\n                }\n            }\n        }\n        recordedFrames += count\n        val copy = samples.copyOf(count)\n        encoder.execute { runCatching { target.write(copy, copy.size) } }\n    }\n'), ('        if (!ok || recordedMs < MIN_MS || songStartMs < 0) {\n', '        if (!ok || broken || recordedMs < MIN_MS || songStartMs < 0) { // [48v32]\n'), ('import java.util.concurrent.Executors\n', 'import java.util.concurrent.LinkedBlockingQueue // [48v32]\nimport java.util.concurrent.RejectedExecutionException\nimport java.util.concurrent.ThreadPoolExecutor\nimport java.util.concurrent.TimeUnit\n'), ('    private val encoder = Executors.newSingleThreadExecutor { Thread(it, "karaoke-take") }\n    private var writer: AacWriter? = null\n', '    // [48v32] 有界队列（约 5 秒样本）：编码跟不上就判录音失败，不无界堆积吃内存\n    private val encoder = ThreadPoolExecutor(1, 1, 0L, TimeUnit.MILLISECONDS, LinkedBlockingQueue(512)) { Thread(it, "karaoke-take") }\n    private var writer: AacWriter? = null\n    @Volatile private var writeFailed = false // [48v32] 写失败不再吞掉\n'), ('        writer = created\n        file = target\n        recordedFrames = 0\n', '        writer = created\n        file = target\n        writeFailed = false // [48v32]\n        recordedFrames = 0\n'), ('    suspend fun finish(): Boolean {\n        if (!recording) return false\n        recording = false\n', '    suspend fun finish(): Boolean {\n        if (!recording && writer == null) return false // [48v32] 写失败停录后也要走清理删文件\n        recording = false\n'), ('        encoder.execute {\n            runCatching { target?.abort() }\n            path?.delete()\n        }\n', '        encoder.queue.clear() // [48v32] 丢弃时先清积压，abort 任务才排得进去\n        runCatching {\n            encoder.execute {\n                runCatching { target?.abort() }\n                path?.delete()\n            }\n        }.onFailure { runCatching { target?.abort() }; path?.delete() }\n'), ('    /** 话筒线程：[songMs] 是这段第一个样本的歌曲时间；不在播放时传 null（丢掉）。 */\n    fun onSamples(samples: ShortArray, count: Int, songMs: Long?) {\n        if (!recording || songMs == null || broken) return\n        val target = writer ?: return\n        if (songStartMs < 0) {\n            songStartMs = songMs\n        } else {\n            // [48v32] 后台话筒停、歌曲继续走：回来时按缺口补静音，干声不与伴奏错位\n            val gapMs = songMs - (songStartMs + recordedMs)\n            when {\n                gapMs > 900_000L || gapMs < -2_000L -> {\n                    broken = true\n                    return\n                }\n                gapMs > 750L -> {\n                    var remaining = gapMs * MicEngine.SAMPLE_RATE / 1000\n                    recordedFrames += remaining\n                    val silence = ShortArray(MicEngine.SAMPLE_RATE)\n                    while (remaining > 0) {\n                        val chunk = minOf(remaining, silence.size.toLong()).toInt()\n                        encoder.execute { runCatching { target.write(silence, chunk) } }\n                        remaining -= chunk\n                    }\n                }\n            }\n        }\n        recordedFrames += count\n        val copy = samples.copyOf(count)\n        encoder.execute { runCatching { target.write(copy, copy.size) } }\n    }\n', '    /** 话筒线程：[songMs] 是这段第一个样本的歌曲时间；不在播放时传 null（丢掉）。 */\n    fun onSamples(samples: ShortArray, count: Int, songMs: Long?) {\n        if (!recording || writeFailed || songMs == null || broken) return // [48v32]\n        val target = writer ?: return\n        if (songStartMs < 0) {\n            songStartMs = songMs\n        } else {\n            // [48v32] 后台话筒停、歌曲继续走：回来时按缺口补静音，干声不与伴奏错位\n            val gapMs = songMs - (songStartMs + recordedMs)\n            when {\n                gapMs > 900_000L || gapMs < -2_000L -> {\n                    broken = true\n                    return\n                }\n                gapMs > 750L -> {\n                    var remaining = gapMs * MicEngine.SAMPLE_RATE / 1000\n                    val silence = ShortArray(MicEngine.SAMPLE_RATE)\n                    while (remaining > 0) {\n                        val chunk = minOf(remaining, silence.size.toLong()).toInt()\n                        if (!enqueueWrite(target, silence, chunk)) return\n                        recordedFrames += chunk\n                        remaining -= chunk\n                    }\n                }\n            }\n        }\n        val copy = samples.copyOf(count)\n        if (enqueueWrite(target, copy, copy.size)) recordedFrames += count // [48v32] 入队成功才算录到\n    }\n\n    // [48v32] 有界队列写：满了/写失败整条判失败，不丢样本错位、不假时长\n    private fun enqueueWrite(target: AacWriter, data: ShortArray, count: Int): Boolean {\n        return try {\n            encoder.execute {\n                try {\n                    target.write(data, count)\n                } catch (error: Throwable) {\n                    if (!writeFailed) AppLog.w("Karaoke", "录音写入失败：" + error.message)\n                    writeFailed = true\n                    recording = false\n                }\n            }\n            true\n        } catch (error: RejectedExecutionException) {\n            if (!writeFailed) AppLog.w("Karaoke", "录音编码跟不上，队列已满")\n            writeFailed = true\n            recording = false\n            false\n        }\n    }\n'), ('        val ok = withContext(Dispatchers.IO) {\n            runCatching { encoder.submit { target.finish() }.get() }.isSuccess\n        }\n        if (!ok || broken || recordedMs < MIN_MS || songStartMs < 0) { // [48v32]\n', '        val ok = if (writeFailed) { // [48v32] 已写失败：只 abort 不再 finish\n            withContext(Dispatchers.IO) { runCatching { encoder.submit { target.abort() }.get(5, TimeUnit.SECONDS) } }\n            false\n        } else withContext(Dispatchers.IO) {\n            // [48v32] 收尾有超时：编码器卡死不再无限等\n            runCatching { encoder.submit { target.finish() }.get(30, TimeUnit.SECONDS) }\n                .onFailure { AppLog.w("Karaoke", "录音收尾失败：" + it.message); encoder.shutdownNow() }\n                .isSuccess\n        }\n        if (!ok || writeFailed || broken || recordedMs < MIN_MS || songStartMs < 0) { // [48v32]\n')], 'app/src/main/java/com/github/mytv/music/ui/AppNavigation.kt': [('        SideEffect {\n            com.github.mytv.music.ui.karaoke.KaraokeUi.singSong = { song ->\n                actions.singNow(song)\n                com.github.mytv.music.ui.karaoke.KaraokeUi.openStage()\n            }\n            com.github.mytv.music.ui.karaoke.KaraokeUi.resume = actions::ensurePlaying\n        }\n        // 伴唱面板：播放页工具栏、电视控制条、K 歌页共用\n        if (com.github.mytv.music.ui.karaoke.KaraokeUi.sheetOpen) {\n            state.current?.let { song ->\n                PlayerTheme {\n                    com.github.mytv.music.ui.karaoke.VocalSheet(song, onDismiss = { com.github.mytv.music.ui.karaoke.KaraokeUi.sheetOpen = false })\n                }\n            }\n        }\n', '        SideEffect {\n            com.github.mytv.music.ui.karaoke.KaraokeUi.singSong = { song ->\n                // [48v32] 切歌成功才开 K 歌页：异步切歌失败不开页、不留潜伏 stage\n                actions.singNow(song) { ok ->\n                    if (ok) com.github.mytv.music.ui.karaoke.KaraokeUi.openStage()\n                }\n            }\n            com.github.mytv.music.ui.karaoke.KaraokeUi.resume = actions::ensurePlaying\n        }\n        // [48v32] 没歌时 stage/sheetOpen 立即清掉，免得下一首一响就自己弹出来\n        val karaokeSheetOpen = com.github.mytv.music.ui.karaoke.KaraokeUi.sheetOpen\n        LaunchedEffect(karaokeSheetOpen, karaokeStage.stage, state.current?.key) {\n            if (state.current == null) {\n                if (karaokeSheetOpen) com.github.mytv.music.ui.karaoke.KaraokeUi.sheetOpen = false\n                if (karaokeStage.stage) com.github.mytv.music.playback.karaoke.Karaoke.setStage(false)\n            }\n        }\n        // 伴唱面板：播放页工具栏、电视控制条、K 歌页共用\n        if (karaokeSheetOpen) {\n            state.current?.let { song ->\n                PlayerTheme {\n                    com.github.mytv.music.ui.karaoke.VocalSheet(song, onDismiss = { com.github.mytv.music.ui.karaoke.KaraokeUi.sheetOpen = false })\n                }\n            }\n        }\n')], 'app/src/main/java/com/github/mytv/music/ui/AppUi.kt': [('    fun singNow(song: Song) = model.singNow(song)\n', '    fun singNow(song: Song, onResult: (Boolean) -> Unit = {}) = model.singNow(song, onResult) // [48v32]\n')], 'app/src/main/java/com/github/mytv/music/ui/MusicViewModel.kt': [('    fun singNow(song: Song) {\n        if (base.value.current?.key == song.key) {\n            ensurePlaying()\n            return\n        }\n        val track = canonicalForSong(song)\n        viewModelScope.launch {\n            playNextMutex.withLock {\n                val player = awaitController()\n                restoreJob?.await()\n                if (player == null || controller !== player || !player.isCommandAvailable(Player.COMMAND_CHANGE_MEDIA_ITEMS)) {\n                    message("播放器尚未就绪，请稍后再试")\n                    return@withLock\n                }\n                val state = base.value\n                if (state.queue.isEmpty() && player.mediaItemCount == 0) {\n                    val generation = beginPlaybackStart()\n                    startTrack(track, listOf(track), null, openPlayer = false, origin = null, emptyQueueId = state.queueId, generation = generation)\n                    return@withLock\n                }\n                val keys = track.sources.map { it.song.key }.toSet() + song.key\n                val sleeping = dormant\n                if (sleeping != null && player.mediaItemCount == 0) {\n                    // 从磁盘接上的队列还没装进播放器：先装队列再跳，装队列那一下会把位置盖回原来那首。\n                    // 改成插进休眠队列，按恢复的路子先解析这一首、一次装好\n                    val existing = sleeping.songs.indexOfFirst { it.key in keys }\n                    val at = if (existing >= 0) existing else sleeping.index + 1\n                    if (existing < 0) {\n                        val tracks = (state.canonicalQueue.takeIf { state.queue === sleeping.songs && it.size == sleeping.songs.size }\n                            ?: sleeping.songs.map(::canonicalForSong)).toMutableList().apply { add(at, track) }\n                        val songs = sleeping.songs.toMutableList().apply { add(at, preferredSong(track)) }\n                        dormant = sleeping.copy(songs = songs)\n                        base.update { it.copy(queue = songs, canonicalQueue = tracks) }\n                    }\n                    watchResume(launchResume(at, 0L))\n                    return@withLock\n                }\n                // 马上就切过去，不报「已安排下一首播放」\n                if (!editPlayNext(player, listOf(track), announce = false)) return@withLock\n                // 刚插进去时控制器缓存的可用命令里还没有「下一首」，seekToNextMediaItem 会被静默丢掉；按下标跳\n                val target = base.value.queue.indexOfFirst { it.key in keys }\n                if (target < 0) return@withLock\n                state.current?.let { PlayReportHub.userAction(it.source, PlayEndReason.ChangeQueue) }\n                player.seekTo(target, 0)\n                player.play()\n            }\n        }\n    }\n', '    fun singNow(song: Song, onResult: (Boolean) -> Unit = {}) { // [48v32] 结果回调：成功才开 K 歌页\n        if (base.value.current?.key == song.key) {\n            ensurePlaying()\n            onResult(true)\n            return\n        }\n        val track = canonicalForSong(song)\n        viewModelScope.launch {\n            playNextMutex.withLock {\n                try {\n                    val player = awaitController()\n                    restoreJob?.await()\n                    if (player == null || controller !== player || !player.isCommandAvailable(Player.COMMAND_CHANGE_MEDIA_ITEMS)) {\n                        message("播放器尚未就绪，请稍后再试")\n                        onResult(false)\n                        return@withLock\n                    }\n                    val state = base.value\n                    if (state.queue.isEmpty() && player.mediaItemCount == 0) {\n                        val generation = beginPlaybackStart()\n                        onResult(startTrack(track, listOf(track), null, openPlayer = false, origin = null, emptyQueueId = state.queueId, generation = generation))\n                        return@withLock\n                    }\n                    val keys = track.sources.map { it.song.key }.toSet() + song.key\n                    val sleeping = dormant\n                    if (sleeping != null && player.mediaItemCount == 0) {\n                        // 从磁盘接上的队列还没装进播放器：先装队列再跳，装队列那一下会把位置盖回原来那首。\n                        // 改成插进休眠队列，按恢复的路子先解析这一首、一次装好\n                        val existing = sleeping.songs.indexOfFirst { it.key in keys }\n                        val at = if (existing >= 0) existing else sleeping.index + 1\n                        if (existing < 0) {\n                            val tracks = (state.canonicalQueue.takeIf { state.queue === sleeping.songs && it.size == sleeping.songs.size }\n                                ?: sleeping.songs.map(::canonicalForSong)).toMutableList().apply { add(at, track) }\n                            val songs = sleeping.songs.toMutableList().apply { add(at, preferredSong(track)) }\n                            dormant = sleeping.copy(songs = songs)\n                            base.update { it.copy(queue = songs, canonicalQueue = tracks) }\n                        }\n                        val job = launchResume(at, 0L)\n                        watchResume(job)\n                        onResult(\n                            try {\n                                job.await()\n                            } catch (error: CancellationException) {\n                                throw error\n                            } catch (_: Exception) {\n                                false\n                            },\n                        )\n                        return@withLock\n                    }\n                    // 马上就切过去，不报「已安排下一首播放」\n                    if (!editPlayNext(player, listOf(track), announce = false)) {\n                        onResult(false)\n                        return@withLock\n                    }\n                    // 刚插进去时控制器缓存的可用命令里还没有「下一首」，seekToNextMediaItem 会被静默丢掉；按下标跳\n                    val target = base.value.queue.indexOfFirst { it.key in keys }\n                    if (target < 0) {\n                        onResult(false)\n                        return@withLock\n                    }\n                    state.current?.let { PlayReportHub.userAction(it.source, PlayEndReason.ChangeQueue) }\n                    player.seekTo(target, 0)\n                    player.play()\n                    onResult(true)\n                } catch (error: CancellationException) {\n                    onResult(false)\n                    throw error\n                } catch (_: Exception) {\n                    message("切歌失败，请稍后再试")\n                    onResult(false)\n                }\n            }\n        }\n    }\n'), ('                    if (duration != C.TIME_UNSET && base.value.duration != duration.coerceAtLeast(0)) {\n                        base.value = base.value.copy(duration = duration.coerceAtLeast(0))\n                    }\n', '                    val durationMs = duration.coerceAtLeast(0)\n                    // [48v32] 时长小幅抖动不刷 state，免得 K 歌歌词行与 Scorer 反复重建\n                    if (duration != C.TIME_UNSET && durationMs > 0 &&\n                        (base.value.duration == 0L || kotlin.math.abs(base.value.duration - durationMs) > 1_000L)\n                    ) {\n                        base.value = base.value.copy(duration = durationMs)\n                    }\n')], 'app/src/main/java/com/github/mytv/music/ui/karaoke/KaraokeScreen.kt': [('    val session = remember(song.key) { KaraokeSession(song.key) }\n', '    val session = remember(song.key) { KaraokeSession(song.key) }\n    // [48v32] 歌词偏移与播放页共用 LyricMemory 一份存储；旧 KaraokePrefs 值只做一次迁移\n    LaunchedEffect(session) {\n        session.onLyricOffsetChanged = { ms ->\n            actions.rememberLyric(song.key) { it.copy(offsetMs = ms.toLong()) }\n        }\n        val initial = session.lyricOffset\n        val stored = actions.lyricMemory(song.key)?.offsetMs\n        if (session.lyricOffset == initial) {\n            if (stored != null) {\n                session.applyLyricOffset(stored.coerceIn(-30_000L, 30_000L).toInt())\n            } else if (initial != 0) {\n                actions.rememberLyric(song.key) { it.copy(offsetMs = initial.toLong()) }\n            }\n        }\n    }\n'), ('    LaunchedEffect(session, session.notes, session.lines, prefs.score) {\n        session.scorer = if (session.notes.isNotEmpty() && session.lines.isNotEmpty() && prefs.score != ScoreLevel.Off) {\n            Scorer(session.notes, KtvLines.scoreLines(session.lines), prefs.score)\n        } else {\n            null\n        }\n        session.restart(clock.now())\n    }\n', '    LaunchedEffect(session, session.notes, session.lines, prefs.score) {\n        // [48v32] 时长/设置变化重建 Scorer 时继承已打分数与话筒帧，不清零、不清结算状态\n        val previous = session.scorer ?: session.retiredScorer\n        val next = if (session.notes.isNotEmpty() && session.lines.isNotEmpty() && prefs.score != ScoreLevel.Off) {\n            Scorer(session.notes, KtvLines.scoreLines(session.lines), prefs.score).also { scorer ->\n                if (previous != null) scorer.inheritFrom(previous) else scorer.reset(clock.now())\n            }\n        } else {\n            null\n        }\n        session.retiredScorer = if (next == null) previous else null\n        session.scorer = next\n        session.refreshScores()\n    }\n'), ('    // 对唱时对方的句子留原唱；外放开着话筒时自己的句子关导唱\n    val guideOff = prefs.speakerGuideOff && route == OutputRoute.Speaker && session.micOn\n    LaunchedEffect(session.lines, guideOff) { Karaoke.lines = KtvLines.vocalLines(session.lines, guideOff) }\n', '    // 对唱时对方的句子留原唱；外放开着话筒时自己的句子关导唱（原唱档是用户明选，不被覆盖）\n    val guideOff = prefs.speakerGuideOff && route == OutputRoute.Speaker && session.micOn &&\n        karaoke.vocalPercent < Karaoke.PRESET_ORIGINAL // [48v32]\n    LaunchedEffect(session.lines, guideOff) { Karaoke.lines = KtvLines.vocalLines(session.lines, guideOff) }\n    LaunchedEffect(guideOff) {\n        if (guideOff) snackbar.showSnackbar("外放中：自己唱的句子已自动关掉导唱") // [48v32] 强制覆盖要提示\n    }\n'), ('import android.Manifest\nimport android.os.Build\n', 'import android.Manifest\nimport android.app.Activity // [48v32]\nimport android.content.Context\nimport android.content.ContextWrapper\nimport android.content.Intent\nimport android.net.Uri\nimport android.os.Build\nimport android.provider.Settings\n'), ('import androidx.lifecycle.compose.LifecycleStartEffect\n', 'import androidx.core.app.ActivityCompat // [48v32]\nimport androidx.lifecycle.Lifecycle\nimport androidx.lifecycle.compose.LifecycleEventEffect\nimport androidx.lifecycle.compose.LifecycleStartEffect\n'), ('    var granted by remember { mutableStateOf(mic.hasPermission()) }\n    var pendingRecord by remember { mutableStateOf(false) }\n    val permission = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { ok ->\n        granted = ok\n        if (ok && pendingRecord) audio.recordOn = true\n        pendingRecord = false\n    }\n    LaunchedEffect(Unit) {\n        if (!granted && routes.second != null) permission.launch(Manifest.permission.RECORD_AUDIO)\n    }\n', '    var granted by remember { mutableStateOf(mic.hasPermission()) }\n    var pendingRecord by remember { mutableStateOf(false) }\n    var deniedOnce by remember { mutableStateOf(false) } // [48v32]\n    var permissionNotice by remember { mutableStateOf(false) }\n    val permission = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { ok ->\n        granted = ok\n        if (ok && pendingRecord) audio.recordOn = true\n        if (!ok) { // [48v32] 拒绝要明说降级成伴唱模式，不再静默没打分/录音/耳返\n            deniedOnce = true\n            permissionNotice = true\n        }\n        pendingRecord = false\n    }\n    // [48v32] 永久拒绝后系统不再弹框：直接给去设置开的引导，不再点了没反应\n    fun requestMicPermission() {\n        val activity = context.findActivity()\n        val blocked = deniedOnce && activity != null &&\n            !ActivityCompat.shouldShowRequestPermissionRationale(activity, Manifest.permission.RECORD_AUDIO)\n        if (blocked) permissionNotice = true else permission.launch(Manifest.permission.RECORD_AUDIO)\n    }\n    // [48v32] 去系统设置授权回来要刷新，不能还停在未授权\n    LifecycleEventEffect(Lifecycle.Event.ON_RESUME) {\n        granted = mic.hasPermission()\n        if (granted) permissionNotice = false\n    }\n    LaunchedEffect(Unit) {\n        if (!granted && routes.second != null) permission.launch(Manifest.permission.RECORD_AUDIO)\n    }\n'), ('    LaunchedEffect(prefs.micGain) { mic.gain = prefs.micGain }\n', '    val micFailed by mic.failed.collectAsState() // [48v32] 话筒采集死了明说并复位 micOn\n    LaunchedEffect(micFailed) {\n        if (micFailed) {\n            session.micOn = false\n            snackbar.showSnackbar("话筒采集中断，打分、录音和耳返已停")\n        }\n    }\n    LaunchedEffect(prefs.micGain) { mic.gain = prefs.micGain }\n'), ('            on && !granted -> {\n                pendingRecord = true\n                permission.launch(Manifest.permission.RECORD_AUDIO)\n            }\n', '            on && !granted -> {\n                pendingRecord = true\n                requestMicPermission() // [48v32]\n            }\n'), ('        if (!granted) {\n            permission.launch(Manifest.permission.RECORD_AUDIO)\n            return@measure\n        }\n', '        if (!granted) {\n            requestMicPermission() // [48v32]\n            return@measure\n        }\n'), ('            val recorder = audio.detach()\n            if (session.reachedEnd) KaraokeRequests.markSung(song)\n', '            val recorder = audio.detach()\n            session.finishScoring(SystemClock.uptimeMillis()) // [48v32] 换歌结算前把没唱的句子按 0 分刷完\n            if (session.reachedEnd) KaraokeRequests.markSung(song)\n'), ('    fun settleHere() {\n        if (session.settled) return\n        session.settled = true\n', '    fun settleHere() {\n        if (session.settled) return\n        session.settled = true\n        session.finishScoring(SystemClock.uptimeMillis()) // [48v32] 提前结束也按整首分母结算\n'), ('            monitorAvailable = monitorAvailable,\n            onMonitorUnavailable = {\n                audio.notice = when {\n', '            monitorAvailable = monitorAvailable,\n            micGranted = granted, // [48v32] 没权限耳返开关不许假亮\n            onMonitorUnavailable = {\n                if (!granted) permissionNotice = true else audio.notice = when { // [48v32]\n'), ('    if (measureFailed) {\n', '    if (permissionNotice) { // [48v32] 降级说明 + 去设置引导\n        AppAlertDialog(\n            onDismissRequest = { permissionNotice = false },\n            title = { Text("没有话筒权限", style = MaterialTheme.typography.titleLarge) },\n            text = { Text("现在是伴唱模式：可以看歌词跟唱，但没有打分、录音和耳返。在系统设置里允许使用话筒后回来即可。", style = MaterialTheme.typography.bodyMedium) },\n            confirmButton = {\n                TextButton(onClick = {\n                    permissionNotice = false\n                    runCatching {\n                        context.startActivity(\n                            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", context.packageName, null))\n                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),\n                        )\n                    }\n                }, modifier = Modifier.tvFocusRing(CircleShape)) { Text("去设置") }\n            },\n            dismissButton = {\n                TextButton(onClick = { permissionNotice = false }, modifier = Modifier.tvFocusRing(CircleShape)) { Text("知道了") }\n            },\n        )\n    }\n    if (measureFailed) {\n'), ('@Composable\nprivate fun InfoDialog(title: String, message: String, onDismiss: () -> Unit) {\n', 'private tailrec fun Context.findActivity(): Activity? = when (this) { // [48v32]\n    is Activity -> this\n    is ContextWrapper -> baseContext.findActivity()\n    else -> null\n}\n\n@Composable\nprivate fun InfoDialog(title: String, message: String, onDismiss: () -> Unit) {\n')], 'app/src/main/java/com/github/mytv/music/ui/karaoke/KaraokeSession.kt': [('    var scorer by mutableStateOf<Scorer?>(null)\n', '    var scorer by mutableStateOf<Scorer?>(null)\n    var retiredScorer: Scorer? = null // [48v32] Scorer 暂退场时留着，回来继承分数\n'), ('    /** 歌词时间偏移（毫秒，正数 = 往后挪），只对这首歌，按歌记住。 */\n    var lyricOffset by mutableIntStateOf(KaraokePrefs.lyricOffsetMs(songKey))\n        private set\n\n    fun changeLyricOffset(ms: Int) {\n        lyricOffset = ms\n        KaraokePrefs.setLyricOffsetMs(songKey, ms)\n    }\n', '    /** 歌词时间偏移（毫秒，正数 = 往后挪），只对这首歌；与播放页共用 LyricMemory 存储。 */\n    var lyricOffset by mutableIntStateOf(KaraokePrefs.lyricOffsetMs(songKey))\n        private set\n\n    /** [48v32] 界面层挂上：偏移改动写回播放页同一份 LyricMemory，不再双份存储。 */\n    var onLyricOffsetChanged: ((Int) -> Unit)? = null\n\n    fun applyLyricOffset(ms: Int) {\n        lyricOffset = ms\n    }\n\n    fun changeLyricOffset(ms: Int) {\n        lyricOffset = ms\n        onLyricOffsetChanged?.invoke(ms)\n    }\n'), ('    /** 重唱：从 [fromMs] 起的分和轨迹作废。 */\n    fun restart(fromMs: Long = 0) {\n', '    /** [48v32] Scorer 重建后把分数刷回界面状态，不动结算/结尾标记。 */\n    fun refreshScores() {\n        val current = scorer\n        scores = current?.scores?.toList().orEmpty()\n        total = current?.total\n        summary = if (scores.isEmpty()) {\n            null\n        } else {\n            ScoreSummary(\n                pitch = (scores.map { it.pitch }.average() * 100).roundToInt(),\n                rhythm = (scores.map { it.rhythm }.average() * 100).roundToInt(),\n                completeness = (scores.map { it.completeness }.average() * 100).roundToInt(),\n            )\n        }\n    }\n\n    /** 重唱：从 [fromMs] 起的分和轨迹作废。 */\n    fun restart(fromMs: Long = 0) {\n'), ('        summary = ScoreSummary(\n            pitch = (all.map { it.pitch }.average() * 100).roundToInt(),\n            rhythm = (all.map { it.rhythm }.average() * 100).roundToInt(),\n            completeness = (all.map { it.completeness }.average() * 100).roundToInt(),\n        )\n', '        val denominator = scorer.scoreableLines.coerceAtLeast(all.size).coerceAtLeast(1) // [48v32] 分项也含未唱\n        summary = ScoreSummary(\n            pitch = (all.sumOf { it.pitch.toDouble() } / denominator * 100).roundToInt(),\n            rhythm = (all.sumOf { it.rhythm.toDouble() } / denominator * 100).roundToInt(),\n            completeness = (all.sumOf { it.completeness.toDouble() } / denominator * 100).roundToInt(),\n        )\n'), ('    /** 重唱：从 [fromMs] 起的分和轨迹作废。 */\n', '    /** 结算前刷完：没唱的句子按 0 分进结果，总分/等级按整首算。 */\n    fun finishScoring(nowMs: Long) { // [48v32]\n        val scorer = scorer ?: return\n        if (!scorer.hasFrames) return // [48v32] 没开过话筒不凭空出 0 分结算\n        val fresh = scorer.completeUpTo(Long.MAX_VALUE)\n        if (fresh.isNotEmpty()) onScored(fresh, nowMs) else total = scorer.total\n    }\n\n    /** 重唱：从 [fromMs] 起的分和轨迹作废。 */\n')], 'app/src/main/java/com/github/mytv/music/ui/karaoke/VocalSheet.kt': [('                        selected = state.active == AccompanimentSource.Instrumental,\n', '                        selected = state.enabled && state.active == AccompanimentSource.Instrumental, // [48v32] 关伴唱不报正在用\n'), ('                        selected = state.active == AccompanimentSource.Stem,\n', '                        selected = state.enabled && state.active == AccompanimentSource.Stem, // [48v32]\n'), ('        SourceDialog.Live -> ConfirmDialog(\n            title = "实时消人声",\n            message = if (state.live.state == SourceState.Unavailable) {\n                "这首是单声道录音，左右声道完全一样，没法实时分出人声。可以用本机分离或平台伴奏版。"\n            } else {\n                "播放时直接减掉居中的人声，马上能用；低音和混响会残留一些，有更好的来源时自动换过去。"\n            },\n', '        SourceDialog.Live -> ConfirmDialog(\n            title = "实时消人声",\n            message = when (state.live.state) {\n                SourceState.Unavailable -> "这首是单声道或多声道录音，没法实时分出人声。可以用本机分离或平台伴奏版。"\n                SourceState.Idle -> "还没检测到这首的声道，开伴唱播放后确认；单声道或多声道不能实时消人声。" // [48v32] 未检测不假报可用\n                else -> "播放时直接减掉居中的人声，马上能用；低音和混响会残留一些，有更好的来源时自动换过去。"\n            },\n'), ('private fun instrumentalLabel(state: KaraokeState): String = when (state.instrumental.state) {\n    SourceState.Ready -> if (state.active == AccompanimentSource.Instrumental) "正在用" else "已找到"\n    SourceState.Working -> "查找中"\n    SourceState.Unavailable -> "没找到"\n    SourceState.Failed -> "没对上"\n    else -> "未查找"\n}\n\nprivate fun stemLabel(state: KaraokeState, engine: EngineState): String = when (engine) {\n    is EngineState.Downloading -> "下载 ${engine.percent}%"\n    is EngineState.NotInstalled, is EngineState.Failed -> "未安装"\n    is EngineState.Installed -> when (state.stem.state) {\n        SourceState.Ready -> if (state.active == AccompanimentSource.Stem) "正在用" else "已分离"\n        SourceState.Working -> if (state.stem.percent > 0) "${state.stem.percent}%" else "排队中"\n        SourceState.Failed -> "失败"\n        else -> "未分离"\n    }\n}\n\nprivate fun liveLabel(state: KaraokeState): String = when {\n    state.live.state == SourceState.Unavailable -> "不可用"\n    state.active == AccompanimentSource.Live -> if (state.enabled) "正在用" else "可用"\n    else -> "备用"\n}\n', 'private fun instrumentalLabel(state: KaraokeState): String = when (state.instrumental.state) {\n    SourceState.Ready -> if (state.enabled && state.active == AccompanimentSource.Instrumental) "正在用" else "已找到" // [48v32]\n    SourceState.Working -> "查找中"\n    SourceState.Unavailable -> "没找到"\n    SourceState.Failed -> "没对上"\n    else -> "未查找"\n}\n\nprivate fun stemLabel(state: KaraokeState, engine: EngineState): String = when (engine) {\n    is EngineState.Downloading -> "下载 ${engine.percent}%"\n    is EngineState.NotInstalled, is EngineState.Failed -> "未安装"\n    is EngineState.Installed -> when (state.stem.state) {\n        SourceState.Ready -> if (state.enabled && state.active == AccompanimentSource.Stem) "正在用" else "已分离" // [48v32]\n        SourceState.Working -> if (state.stem.percent > 0) "${state.stem.percent}%" else "排队中"\n        SourceState.Failed -> "失败"\n        else -> "未分离"\n    }\n}\n\nprivate fun liveLabel(state: KaraokeState): String = when {\n    state.live.state == SourceState.Unavailable -> "不可用"\n    state.live.state == SourceState.Idle -> "未检测" // [48v32] 声道未判定不假报可用\n    state.active == AccompanimentSource.Live -> if (state.enabled) "正在用" else "可用"\n    else -> "备用"\n}\n'), ('            SwitchRow(\n                title = "开启伴唱",', '            SwitchRow(\n                title = "开启伴唱",\n                container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32] 面板内行高一档，与面板底拉开边界'), ('                    ListRow(\n                        title = "平台伴奏版",', '                    ListRow(\n                        title = "平台伴奏版",\n                        container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32]'), ('                    ListRow(\n                        title = "本机分离",', '                    ListRow(\n                        title = "本机分离",\n                        container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32]'), ('                    ListRow(\n                        title = "实时消人声",', '                    ListRow(\n                        title = "实时消人声",\n                        container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32]'), ('                        modifier = Modifier.alpha(if (state.live.state == SourceState.Unavailable) 0.5f else 1f),', '                        modifier = Modifier.alpha(if (state.live.state == SourceState.Unavailable) 0.85f else 1f), // [48v32] 整行变淡保正文对比 >4.5'), ('            if (showStageButton && !state.stage) {', '            if (showStageButton && !state.stage && !song.isLive) { // [48v32] 直播不给开始K歌，与单曲菜单口径一致'), ('            .background(MaterialTheme.colorScheme.surfaceContainerLow)', '            .background(MaterialTheme.colorScheme.surfaceContainerHigh) // [48v32] 人声卡高一档，与面板底拉开边界'), ('        onClick = null,\n        modifier = modifier,\n        trailing = {', '        onClick = null,\n        modifier = modifier,\n        container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32] K歌面板内步进行高一档\n        trailing = {')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/SeparationEngine.kt': [('import java.util.concurrent.TimeUnit\n', 'import java.util.concurrent.TimeUnit\nimport java.util.concurrent.locks.ReentrantReadWriteLock // [48v32]\n'), ('    private const val MARKER = "engine.ok"\n', '    private const val MARKER = "engine.ok"\n    private const val RUNTIME_HASH = "libonnxruntime.so.sha256" // [48v32] 运行时无固定哈希：下载校验后自记，坏了可删重下\n'), ('    fun installedBytes(context: Context): Long? {\n        val dir = dir(context)\n        if (!File(dir, MARKER).exists()) return null\n        val runtime = File(dir, RUNTIME)\n        if (!runtime.exists()) return null\n', '    fun installedBytes(context: Context): Long? {\n        val dir = dir(context)\n        // [48v32] ok 标记只在全部校验通过后写；内容不对（旧版/写一半）不算装好\n        if (runCatching { File(dir, MARKER).readText().trim() }.getOrNull() != ORT_VERSION) return null\n        val runtime = File(dir, RUNTIME)\n        if (!runtime.exists()) return null\n        val recorded = runCatching { File(dir, RUNTIME_HASH).readText().trim() }.getOrNull()\n        if (recorded.isNullOrEmpty() || sha256(runtime) != recorded) return null // [48v32] 运行时损坏/无记录：重装修复\n'), ('        val runtime = File(dir, RUNTIME)\n        if (!runtime.exists()) {\n            val tmp = File(dir, "$RUNTIME.part")\n            val entry = "jni/${abi()}/$RUNTIME"\n            firstSuccess(ortUrls) { url -> RemoteZip.extract(client, url, entry, tmp, report, cancelled) }\n            if (!tmp.renameTo(runtime)) throw IOException("无法保存运行时")\n            runtime.setReadOnly()\n        }\n', '        val runtime = File(dir, RUNTIME)\n        val recordedHash = runCatching { File(dir, RUNTIME_HASH).readText().trim() }.getOrNull()\n        // [48v32] 已装运行时也要验自记哈希：对不上/没记录就删掉重下，不再 exists 就跳过\n        val runtimeTrusted = runtime.exists() && !recordedHash.isNullOrEmpty() && sha256(runtime) == recordedHash\n        if (!runtimeTrusted) {\n            runCatching { runtime.setWritable(true) }\n            runtime.delete()\n            File(dir, RUNTIME_HASH).delete()\n            val tmp = File(dir, "$RUNTIME.part")\n            val entry = "jni/" + abi() + "/" + RUNTIME\n            firstSuccess(ortUrls) { url -> RemoteZip.extract(client, url, entry, tmp, report, cancelled) }\n            if (!tmp.renameTo(runtime)) throw IOException("无法保存运行时")\n            runtime.setReadOnly()\n            File(dir, RUNTIME_HASH).writeText(sha256(runtime)) // [48v32] 下载经 zip CRC 校验后自记哈希\n        }\n'), ('        File(dir, MARKER).writeText(ORT_VERSION)\n', '        // [48v32] 运行时与模型都验过才写 ok 标记；写前再核一遍运行时哈希\n        val finalHash = runCatching { File(dir, RUNTIME_HASH).readText().trim() }.getOrNull()\n        if (finalHash.isNullOrEmpty() || sha256(runtime) != finalHash) throw IOException("运行时校验失败")\n        File(dir, MARKER).writeText(ORT_VERSION)\n'), ('    private var vocalsSession = 0L\n    private var accompanimentSession = 0L\n', '    private var vocalsSession = 0L\n    private var accompanimentSession = 0L\n    // [48v32] 推理持读锁、释放持写锁；代际变了旧 dsp 再跑直接抛，不碰已释放的原生会话\n    private val sessionLock = ReentrantReadWriteLock()\n    private var sessionGeneration = 0L\n'), ('    @Synchronized\n    fun open(context: Context): SpleeterDsp {\n        val dir = dir(context)\n        if (vocalsSession == 0L || accompanimentSession == 0L) {\n', '    fun open(context: Context): SpleeterDsp { // [48v32] 写锁串行化建会话与释放\n        sessionLock.writeLock().lock()\n        try {\n            return openLocked(context)\n        } finally {\n            sessionLock.writeLock().unlock()\n        }\n    }\n\n    private fun openLocked(context: Context): SpleeterDsp {\n        val dir = dir(context)\n        try {\n        if (vocalsSession == 0L || accompanimentSession == 0L) {\n'), ('            OrtBridge.load(File(dir, RUNTIME).absolutePath)?.let { throw IOException("加载运行时失败：$it") }\n', '            val loadError = OrtBridge.load(File(dir, RUNTIME).absolutePath)\n            if (loadError != null) { // [48v32] load 失败清标记并删运行时，下次重装能重下修复\n                invalidate(dir, deleteRuntime = true)\n                throw IOException("加载运行时失败：" + loadError)\n            }\n'), ('        val vocals = vocalsSession\n        val accompaniment = accompanimentSession\n        return SpleeterDsp(\n            vocals = { input, splits, output -> OrtBridge.run(vocals, input, splits, output)?.let { throw IOException(it) } },\n            accompaniment = { input, splits, output ->\n                OrtBridge.run(accompaniment, input, splits, output)?.let { throw IOException(it) }\n            },\n        )\n', '        } catch (error: IOException) { // [48v32] 建会话失败清 ok 标记触发重装（模型重验、坏的单下），半成品会话一并释放\n            releaseLocked()\n            File(dir, MARKER).delete()\n            throw error\n        }\n        val vocals = vocalsSession\n        val accompaniment = accompanimentSession\n        val generation = sessionGeneration\n        return SpleeterDsp(\n            vocals = { input, splits, output -> runGuarded(generation, vocals, input, splits, output) }, // [48v32]\n            accompaniment = { input, splits, output -> runGuarded(generation, accompaniment, input, splits, output) },\n        )\n'), ('    @Synchronized\n    fun release() {\n        if (vocalsSession != 0L) OrtBridge.release(vocalsSession)\n        if (accompanimentSession != 0L) OrtBridge.release(accompanimentSession)\n        vocalsSession = 0L\n        accompanimentSession = 0L\n    }\n', '    // [48v32] 推理入口：读锁内先核代际，删组件释放后旧 dsp 只会抛 IOException，不进原生层\n    private fun runGuarded(generation: Long, session: Long, input: FloatArray, splits: Int, output: FloatArray) {\n        sessionLock.readLock().lock()\n        try {\n            if (generation != sessionGeneration || session == 0L) throw IOException("分离组件已被删除")\n            OrtBridge.run(session, input, splits, output)?.let { throw IOException(it) }\n        } finally {\n            sessionLock.readLock().unlock()\n        }\n    }\n\n    private fun invalidate(dir: File, deleteRuntime: Boolean) { // [48v32]\n        File(dir, MARKER).delete()\n        if (deleteRuntime) {\n            val runtime = File(dir, RUNTIME)\n            runCatching { runtime.setWritable(true) }\n            runtime.delete()\n            File(dir, RUNTIME_HASH).delete()\n        }\n    }\n\n    fun release() { // [48v32] 写锁等在跑的推理结束再释放原生会话\n        sessionLock.writeLock().lock()\n        try {\n            releaseLocked()\n        } finally {\n            sessionLock.writeLock().unlock()\n        }\n    }\n\n    private fun releaseLocked() {\n        sessionGeneration++\n        if (vocalsSession != 0L) OrtBridge.release(vocalsSession)\n        if (accompanimentSession != 0L) OrtBridge.release(accompanimentSession)\n        vocalsSession = 0L\n        accompanimentSession = 0L\n    }\n')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/MicEngine.kt': [('    @Volatile\n    private var running = false\n    private var thread: Thread? = null\n', '    @Volatile\n    private var running = false\n    private var thread: Thread? = null\n    private val lock = Any() // [48v32] start/stop/线程收尾共用一把锁加代际，旧线程不盖新会话\n    @Volatile private var generation = 0\n    private val mutableFailed = MutableStateFlow(false)\n    val failed: StateFlow<Boolean> = mutableFailed.asStateFlow() // [48v32] 采集死了要让界面知道，不再假装话筒开着\n'), ('    fun start(): Boolean {\n        if (running) return true\n        if (!hasPermission()) return false\n', '    fun start(): Boolean {\n        // [48v32] 上一轮线程还没退干净就等它退，绝不并行开第二个 AudioRecord\n        while (true) {\n            val old = synchronized(lock) { if (running) return true; thread?.takeIf { it.isAlive } }\n            if (old == null) break\n            old.join(500)\n            if (old.isAlive) return false\n        }\n        if (!hasPermission()) return false\n'), ('        val active = record ?: return false\n        running = true\n        thread = Thread({ loop(active) }, "karaoke-mic").apply { start() }\n        return true\n    }\n', '        val active = record ?: return false\n        synchronized(lock) { // [48v32]\n            if (running) {\n                active.release()\n                return true\n            }\n            val gen = ++generation\n            running = true\n            mutableFailed.value = false\n            thread = Thread({ loop(active, gen) }, "karaoke-mic").apply { start() }\n        }\n        return true\n    }\n'), ('    fun stop() {\n        running = false\n        thread?.join(500)\n        thread = null\n        mutableLevel.value = 0f\n    }\n', '    fun stop() {\n        val old = synchronized(lock) { // [48v32] 先作废代际再等线程，引用等它真退了才清\n            running = false\n            generation++\n            thread\n        }\n        old?.join(1_000)\n        synchronized(lock) { if (thread === old && old?.isAlive != true) thread = null }\n        mutableLevel.value = 0f\n    }\n'), ('    private fun loop(record: AudioRecord) {\n', '    private fun loop(record: AudioRecord, gen: Int) { // [48v32]\n'), ('            while (running) {\n                val read = record.read(chunk, 0, CHUNK)\n                if (read <= 0) continue\n', '            while (running && gen == generation) {\n                val read = record.read(chunk, 0, CHUNK)\n                if (read < 0) { // [48v32] 读错误是死对象/非法状态：报失败退出，不忙循环空转\n                    if (running && gen == generation) {\n                        AppLog.w("Karaoke", "话筒读取失败：" + read)\n                        mutableFailed.value = true\n                    }\n                    break\n                }\n                if (read == 0) { // [48v32] 零读退避，别占满 CPU\n                    Thread.sleep(5)\n                    continue\n                }\n'), ('        } catch (error: Throwable) {\n', '        } catch (error: Throwable) {\n            if (gen == generation && running) mutableFailed.value = true // [48v32] 异常死亡上报界面\n'), ('        } finally {\n            runCatching { record.stop() }\n            record.release()\n            running = false\n        }\n', '        } finally {\n            runCatching { record.stop() }\n            record.release()\n            synchronized(lock) { // [48v32] 只清自己这一代，不盖掉重启后的新会话\n                if (gen == generation) running = false\n                if (thread === Thread.currentThread()) thread = null\n            }\n        }\n')], 'app/src/main/java/com/github/mytv/music/ui/karaoke/TuneSheet.kt': [('    monitorAvailable: Boolean,\n', '    monitorAvailable: Boolean,\n    micGranted: Boolean, // [48v32]\n'), ('            MonitorRow(\n                on = prefs.monitor && monitorAvailable,\n                latencyMs = audio.monitorLatency.takeIf { it > 0 },\n                available = monitorAvailable,\n', '            MonitorRow(\n                on = prefs.monitor && monitorAvailable && micGranted, // [48v32] 没话筒权限不假亮\n                latencyMs = audio.monitorLatency.takeIf { it > 0 },\n                available = monitorAvailable && micGranted,\n'), ('                ListRow(\n                    title = "伴奏来源",', '                ListRow(\n                    title = "伴奏来源",\n                    container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32] 面板内行高一档'), ('                ListRow(\n                    title = if (route == OutputRoute.Speaker) "自动对齐" else "按耳机对齐",', '                ListRow(\n                    title = if (route == OutputRoute.Speaker) "自动对齐" else "按耳机对齐",\n                    container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32]'), ('    ListRow(\n        title = "耳返",', '    ListRow(\n        title = "耳返",\n        container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32] 面板内行高一档'), ('            .alpha(if (available) 1f else 0.45f)', '            .alpha(if (available) 1f else 0.85f) // [48v32] 整行变淡保正文对比 >4.5'), ('                SwitchRow(\n                    title = "录音",', '                SwitchRow(\n                    title = "录音",\n                    container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32]'), ('                SwitchRow(\n                    title = "显示翻译",', '                SwitchRow(\n                    title = "显示翻译",\n                    container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32]'), ('                SwitchRow(\n                    title = "外放时关掉导唱",', '                SwitchRow(\n                    title = "外放时关掉导唱",\n                    container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32]'), ('            .background(MaterialTheme.colorScheme.surfaceContainerLow)', '            .background(MaterialTheme.colorScheme.surfaceContainerHigh) // [48v32] 话筒卡高一档，与面板底拉开边界')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/AacWriter.kt': [('import java.io.File\n', 'import java.io.File\nimport java.io.IOException // [48v32]\n'), ('    fun write(samples: ShortArray, count: Int) {\n        var offset = 0\n        while (offset < count) {\n            val index = codec.dequeueInputBuffer(TIMEOUT_US)\n            if (index < 0) {\n                drain(false)\n                continue\n            }\n            val buffer = codec.getInputBuffer(index) ?: continue\n            buffer.clear()\n            buffer.order(ByteOrder.nativeOrder())\n            val n = minOf(count - offset, buffer.remaining() / 2 / channels * channels)\n            buffer.asShortBuffer().put(samples, offset, n)\n            val pts = frames * 1_000_000L / sampleRate\n            codec.queueInputBuffer(index, 0, n * 2, pts, 0)\n            frames += n / channels\n            offset += n\n            drain(false)\n        }\n    }\n', '    fun write(samples: ShortArray, count: Int) {\n        val deadline = System.nanoTime() + WRITE_TIMEOUT_NS // [48v32] 编码器卡死有超时，不无限重试\n        var offset = 0\n        while (offset < count) {\n            val index = codec.dequeueInputBuffer(TIMEOUT_US)\n            if (index < 0) {\n                drain(false, deadline)\n                if (System.nanoTime() > deadline) throw IOException("编码超时")\n                continue\n            }\n            val buffer = codec.getInputBuffer(index)\n            if (buffer == null) {\n                if (System.nanoTime() > deadline) throw IOException("编码超时")\n                continue\n            }\n            buffer.clear()\n            buffer.order(ByteOrder.nativeOrder())\n            val n = minOf(count - offset, buffer.remaining() / 2 / channels * channels)\n            if (n <= 0) throw IOException("编码器输入缓冲太小") // [48v32] 防零进展死循环\n            buffer.asShortBuffer().put(samples, offset, n)\n            val pts = frames * 1_000_000L / sampleRate\n            codec.queueInputBuffer(index, 0, n * 2, pts, 0)\n            frames += n / channels\n            offset += n\n            drain(false, deadline)\n        }\n    }\n'), ('    fun finish() {\n        if (closed) return\n        var queued = false\n        while (!queued) {\n            val index = codec.dequeueInputBuffer(TIMEOUT_US)\n            if (index >= 0) {\n                codec.queueInputBuffer(index, 0, 0, frames * 1_000_000L / sampleRate, MediaCodec.BUFFER_FLAG_END_OF_STREAM)\n                queued = true\n            } else {\n                drain(false)\n            }\n        }\n        drain(true)\n        release()\n    }\n', '    fun finish() {\n        if (closed) return\n        val deadline = System.nanoTime() + FINISH_TIMEOUT_NS // [48v32] 收尾整体超时\n        try {\n            var queued = false\n            while (!queued) {\n                val index = codec.dequeueInputBuffer(TIMEOUT_US)\n                if (index >= 0) {\n                    codec.queueInputBuffer(index, 0, 0, frames * 1_000_000L / sampleRate, MediaCodec.BUFFER_FLAG_END_OF_STREAM)\n                    queued = true\n                } else {\n                    drain(false, deadline)\n                    if (System.nanoTime() > deadline) throw IOException("编码收尾超时")\n                }\n            }\n            drain(true, deadline)\n        } finally { // [48v32] 超时抛错也释放 codec/muxer\n            release()\n        }\n    }\n'), ('    private fun drain(endOfStream: Boolean) {\n        while (true) {\n            val index = codec.dequeueOutputBuffer(info, TIMEOUT_US)\n            when {\n                index == MediaCodec.INFO_TRY_AGAIN_LATER -> if (!endOfStream) return\n                index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {\n                    track = muxer.addTrack(codec.outputFormat)\n                    muxer.start()\n                    muxing = true\n                }\n', '    private fun drain(endOfStream: Boolean, deadlineNanos: Long) { // [48v32]\n        while (true) {\n            if (System.nanoTime() > deadlineNanos) {\n                if (endOfStream) throw IOException("编码收尾超时") else return\n            }\n            val index = codec.dequeueOutputBuffer(info, TIMEOUT_US)\n            when {\n                index == MediaCodec.INFO_TRY_AGAIN_LATER -> if (!endOfStream) return\n                index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {\n                    if (!muxing) { // [48v32] 格式变更只加一次轨\n                        track = muxer.addTrack(codec.outputFormat)\n                        muxer.start()\n                        muxing = true\n                    }\n                }\n'), ('        const val TIMEOUT_US = 10_000L\n        const val INPUT_BYTES = 16_384\n', '        const val TIMEOUT_US = 10_000L\n        const val INPUT_BYTES = 16_384\n        const val WRITE_TIMEOUT_NS = 5_000_000_000L // [48v32]\n        const val FINISH_TIMEOUT_NS = 10_000_000_000L\n')], 'app/src/main/java/com/github/mytv/music/ui/components/Lists.kt': [('    singleLine: Boolean = false,\n    leading: @Composable (() -> Unit)? = null,', '    singleLine: Boolean = false,\n    container: Color = MaterialTheme.colorScheme.surfaceContainerLow, // [48v32] 行底色可由调用方抬高一档（K歌面板内用），默认不变\n    leading: @Composable (() -> Unit)? = null,'), ('    val background = if (selected) MaterialTheme.colorScheme.secondaryContainer else MaterialTheme.colorScheme.surfaceContainerLow', '    val background = if (selected) MaterialTheme.colorScheme.secondaryContainer else container // [48v32]'), ('    icon: ImageVector? = null,\n    enabled: Boolean = true,\n) {\n    ListRow(', '    icon: ImageVector? = null,\n    enabled: Boolean = true,\n    container: Color = MaterialTheme.colorScheme.surfaceContainerLow, // [48v32] 同 ListRow，默认不变\n) {\n    ListRow('), ('        showChevron = false,\n        trailing = { Switch(checked = checked, onCheckedChange = null, enabled = enabled) },', '        showChevron = false,\n        container = container, // [48v32]\n        trailing = { Switch(checked = checked, onCheckedChange = null, enabled = enabled) },')], 'app/src/main/java/com/github/mytv/music/ui/karaoke/InstrumentalPicker.kt': [('    ListRow(\n        title = "自动查找",', '    ListRow(\n        title = "自动查找",\n        container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32] 面板内行高一档'), ('    ListRow(\n        title = candidate.title,', '    ListRow(\n        title = candidate.title,\n        container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32]'), ('        modifier = modifier.alpha(if (failure != null) 0.5f else 1f),', '        modifier = modifier.alpha(if (failure != null) 0.85f else 1f), // [48v32] 整行变淡保正文对比 >4.5')], 'app/src/main/java/com/github/mytv/music/ui/player/PhonePlayer.kt': [('                    ToolbarSleepButton(sleep, onOpenTimer)\n                    com.github.mytv.music.ui.karaoke.ToolbarVocalButton()\n                    ToolbarSourceButton(onOpenSource)', '                    ToolbarSleepButton(sleep, onOpenTimer)\n                    if (!song.isLive) com.github.mytv.music.ui.karaoke.ToolbarVocalButton() // [48v32] 直播不给伴唱入口，与单曲菜单口径一致\n                    ToolbarSourceButton(onOpenSource)'), ('            ToolbarSleepButton(sleep, onOpenTimer)\n            com.github.mytv.music.ui.karaoke.ToolbarVocalButton(compact = true)\n            MoreMenu(song,', '            ToolbarSleepButton(sleep, onOpenTimer)\n            if (!song.isLive) com.github.mytv.music.ui.karaoke.ToolbarVocalButton(compact = true) // [48v32] 直播不进伴唱/K歌\n            MoreMenu(song,'), ('                            ToolbarQueueButton(onOpenQueue)\n                            com.github.mytv.music.ui.karaoke.ToolbarVocalButton(compact = true)', '                            ToolbarQueueButton(onOpenQueue)\n                            if (!song.isLive) com.github.mytv.music.ui.karaoke.ToolbarVocalButton(compact = true) // [48v32] 直播不进伴唱/K歌')], 'app/src/main/java/com/github/mytv/music/ui/player/WidePlayer.kt': [('                                ToolbarSleepButton(sleep, onOpenTimer)\n                                com.github.mytv.music.ui.karaoke.ToolbarVocalButton()', '                                ToolbarSleepButton(sleep, onOpenTimer)\n                                if (!song.isLive) com.github.mytv.music.ui.karaoke.ToolbarVocalButton() // [48v32] 直播不进伴唱/K歌'), ('                ToolbarQueueButton(onOpenQueue)\n                com.github.mytv.music.ui.karaoke.ToolbarVocalButton(compact = true)', '                ToolbarQueueButton(onOpenQueue)\n                if (!song.isLive) com.github.mytv.music.ui.karaoke.ToolbarVocalButton(compact = true) // [48v32] 直播不进伴唱/K歌')], 'app/src/main/java/com/github/mytv/music/ui/player/TabletopPlayer.kt': [('                        ToolbarSleepButton(sleep, onOpenTimer)\n                        com.github.mytv.music.ui.karaoke.ToolbarVocalButton(compact = true)', '                        ToolbarSleepButton(sleep, onOpenTimer)\n                        if (!song.isLive) com.github.mytv.music.ui.karaoke.ToolbarVocalButton(compact = true) // [48v32] 直播不进伴唱/K歌')]}
VERIFY = {'app/src/main/java/com/github/mytv/music/playback/CrossfadeController.kt': ['cancel("K歌中")'], 'app/src/main/java/com/github/mytv/music/playback/VocalMixAudioProcessor.kt': ['channels != 2) Karaoke.reportLive(source, false)'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/Karaoke.kt': ['knownLive', '可重复上报'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/KaraokePrefs.kt': ['lyric2_', 'Base64.getUrlEncoder'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/KaraokeSources.kt': ['cancelAndJoin', '关伴唱取消自动来源', '手动选伴奏先停自动来源', '删缓存先取消', 'engineDeleting', 'install?.join()', 'source?.join()'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/Scorer.kt': ['fun inheritFrom', 'scoreableLines', '分母含还没唱'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/Takes.kt': ['按缺口补静音', 'broken', 'LinkedBlockingQueue(512)', 'writeFailed', 'get(30, TimeUnit.SECONDS)', 'enqueueWrite', 'get(30, TimeUnit.SECONDS)'], 'app/src/main/java/com/github/mytv/music/ui/AppNavigation.kt': ['切歌成功才开 K 歌页', 'karaokeSheetOpen'], 'app/src/main/java/com/github/mytv/music/ui/AppUi.kt': ['onResult: (Boolean) -> Unit'], 'app/src/main/java/com/github/mytv/music/ui/MusicViewModel.kt': ['onResult(startTrack', '时长小幅抖动不刷 state'], 'app/src/main/java/com/github/mytv/music/ui/karaoke/KaraokeScreen.kt': ['共用 LyricMemory', 'inheritFrom(previous)', '外放中：自己唱的句子已自动关掉导唱', 'requestMicPermission', 'permissionNotice', 'LifecycleEventEffect(Lifecycle.Event.ON_RESUME)', 'micFailed', 'micGranted = granted', 'finishScoring'], 'app/src/main/java/com/github/mytv/music/ui/karaoke/KaraokeSession.kt': ['onLyricOffsetChanged', 'refreshScores', 'retiredScorer', 'finishScoring', 'denominator'], 'app/src/main/java/com/github/mytv/music/ui/karaoke/VocalSheet.kt': ['未检测', 'state.enabled && state.active', 'container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32]', '0.85f else 1f), // [48v32]', '!song.isLive) { // [48v32]', '.background(MaterialTheme.colorScheme.surfaceContainerHigh) // [48v32]'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/SeparationEngine.kt': ['RUNTIME_HASH', 'runtimeTrusted', 'runGuarded', 'sessionGeneration', 'invalidate(dir, deleteRuntime = true)'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/MicEngine.kt': ['mutableFailed', '话筒读取失败', 'gen == generation'], 'app/src/main/java/com/github/mytv/music/ui/karaoke/TuneSheet.kt': ['micGranted', 'monitorAvailable && micGranted', 'container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32]', 'else 0.85f) // [48v32]', '.background(MaterialTheme.colorScheme.surfaceContainerHigh) // [48v32]'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/AacWriter.kt': ['WRITE_TIMEOUT_NS', '编码超时', 'drain(true, deadline)'], 'app/src/main/java/com/github/mytv/music/ui/components/Lists.kt': ['container: Color = MaterialTheme.colorScheme.surfaceContainerLow, // [48v32]', 'else container // [48v32]', 'container = container, // [48v32]'], 'app/src/main/java/com/github/mytv/music/ui/karaoke/InstrumentalPicker.kt': ['container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v32]', '0.85f else 1f), // [48v32]'], 'app/src/main/java/com/github/mytv/music/ui/player/PhonePlayer.kt': ['if (!song.isLive) com.github.mytv.music.ui.karaoke.ToolbarVocalButton() // [48v32]', 'if (!song.isLive) com.github.mytv.music.ui.karaoke.ToolbarVocalButton(compact = true)']}
for rel, pairs in PATCHES.items():
    p = pathlib.Path(rel)
    if not p.is_file(): die("目标文件缺失 " + rel)
    s = p.read_text(encoding="utf-8")
    if "[48v32]" in s or "[48v33]" in s:
        for v in ([] if "[48v33]" in s else VERIFY.get(rel, [])):
            if v not in s: die(rel + " 已有 v32 标记但关键行缺失：" + v[:60])
        print("[48v32] " + rel + " 已修，跳过")
        continue
    for old, new in pairs:
        if s.count(old) != 1: die(rel + " 锚点出现次数 != 1：" + old[:60])
        s = s.replace(old, new)
    for v in VERIFY.get(rel, []):
        if v not in s: die(rel + " 补丁后关键行缺失：" + v[:60])
    p.write_text(s, encoding="utf-8")
    print("[48v32] " + rel + " 已修")
print("[48v32] 补丁完成")
PYEOF48V32


# ============ 9h. [48v33] K歌复查14项整改 ============
info "== 9h. [48v33] K歌14项整改 =="
python3 - <<'PYEOF48V33'
import pathlib, sys
from collections import OrderedDict
def die(msg):
    print("[48v33] ERROR " + msg, file=sys.stderr); sys.exit(1)
PATCHES = OrderedDict({'app/src/main/java/com/github/mytv/music/data/AppStore.kt': [('data class LyricMemoryEntry(val mode: String = "", val bpm: Float = 0f, val offsetMs: Long = 0L)', 'data class LyricMemoryEntry(\n    val mode: String = "",\n    val bpm: Float = 0f,\n    val offsetMs: Long = 0L,\n    val offsetSet: Boolean = false, // [48v33] 区分显式设的 0 与从未设置（旧 JSON 无此字段按未设置）\n)\n\n/** [48v33] 歌词偏移统一范围 ±30 秒：播放页与 K 歌页共用，防两边上限不同（±30s/±5s）来回跳变。 */\nconst val LYRIC_OFFSET_LIMIT_MS = 30_000L'), ('                if (entry.bpm > 0f || entry.offsetMs != 0L) kept[key] = entry.copy(mode = "")', '                if (entry.bpm > 0f || entry.offsetMs != 0L || entry.offsetSet) kept[key] = entry.copy(mode = "") // [48v33] 显式 0 也留')], 'app/src/main/java/com/github/mytv/music/playback/CrossfadeController.kt': [('        val switchAtMs: Long,\n        val report: CrossfadeReport,\n    ) {\n        var switched = false\n        var tailReleased = false\n        var speed = 1f\n    }', '        val switchAtMs: Long,\n        val report: CrossfadeReport,\n        val userSpeed: Float, // [48v33] 淡化前用户倍速，取消/换页后恢复它，不被 tempo 变速吞掉\n    ) {\n        var switched = false\n        var tailReleased = false\n        var speed = userSpeed // [48v33]\n    }'), ('        val player = primary ?: return\n        // 换过页了：只管把尾巴按原曲线淡完，不管设置怎么变，也不预载再下一首（两路播放器都占着）\n        fade?.takeIf { it.switched }?.let { active ->\n            tickTail(active, player)\n            return\n        }\n        // [48v32] K 歌页里不做交叉淡化/Automix：下一首不能提前叠进来污染结算与打分\n        if (com.github.mytv.music.playback.karaoke.Karaoke.state.value.stage) {\n            if (fade != null || secondary != null) cancel("K歌中")\n            return\n        }', '        val player = primary ?: return\n        // [48v32][48v33] K 歌门禁先于已换页尾巴：进 K 歌立即收掉尾巴（下一首回正常音量），\n        // 不再绕过门禁把上一首淡完污染结算与打分；未换页的照旧取消过渡\n        if (com.github.mytv.music.playback.karaoke.Karaoke.state.value.stage) {\n            val active = fade\n            if (active != null && active.switched) stopTail(active, "K歌中") // [48v33]\n            else if (active != null || secondary != null) cancel("K歌中")\n            return\n        }\n        // 换过页了：只管把尾巴按原曲线淡完，不管设置怎么变，也不预载再下一首（两路播放器都占着）\n        fade?.takeIf { it.switched }?.let { active ->\n            tickTail(active, player)\n            return\n        }'), ('        // 变速不在这里一下到位：advance 里按淡化进度分 8 步渐变（AutomixPlanner.tempoAt）\n        next.play()', '        // 变速不在这里一下到位：advance 里按淡化进度分 8 步渐变（AutomixPlanner.tempoAt）\n        // [48v33] 下一首继承用户倍速：换页后它就是主播放器，尾巴收尾不回落到 1 倍速\n        next.playbackParameters = PlaybackParameters(player.playbackParameters.speed, next.playbackParameters.pitch)\n        next.play()'), ('            report = CrossfadeReport(fromTitle, toTitle, plan.method.label, durationMs / 1000f),\n        )', '            report = CrossfadeReport(fromTitle, toTitle, plan.method.label, durationMs / 1000f),\n            userSpeed = player.playbackParameters.speed, // [48v33]\n        )'), ('            val speed = AutomixPlanner.tempoAt(t, fade.plan.outgoingSpeed)', '            val speed = fade.userSpeed * AutomixPlanner.tempoAt(t, fade.plan.outgoingSpeed) // [48v33] 以用户倍速为基数变速'), ('            primary?.volume = 1f\n            // 伴唱升了调的这首放弃过渡后保持调子\n            primary?.playbackParameters = PlaybackParameters(1f, com.github.mytv.music.playback.karaoke.Karaoke.pitch)', '            primary?.volume = 1f\n            // [48v33] 取消恢复淡化前用户倍速（tempo 变速只是过渡用）；淡化中用户改过速则保留当前速度。\n            // 伴唱升了调的这首放弃过渡后保持调子\n            val restoreSpeed = primary?.playbackParameters?.speed?.takeIf { it != fading.speed } ?: fading.userSpeed\n            primary?.playbackParameters =\n                PlaybackParameters(restoreSpeed, com.github.mytv.music.playback.karaoke.Karaoke.pitch)')], 'app/src/main/java/com/github/mytv/music/playback/VocalMixAudioProcessor.kt': [('    // 单声道检测\n    private var midEnergy = 0.0\n    private var sideEnergy = 0.0\n    private var analyzedFrames = 0L\n    private var liveOk = true\n    private var liveDecided = false', '    // 单声道检测（[48v33] 按流重置并绑 mediaId/槽代次，判定只上报一次）\n    private var midEnergy = 0.0\n    private var sideEnergy = 0.0\n    private var analyzedFrames = 0L\n    private var liveOk = true\n    private var liveDecided = false\n    private var liveMediaId: String? = null\n    private var liveGeneration = -1\n    private var liveReported = false'), ('        fadeStep = 1f / (FADE_SECONDS * rate)', '        resetLiveDetection() // [48v33] 新格式=新流：声道判定清零重绑当前槽的歌\n        fadeStep = 1f / (FADE_SECONDS * rate)'), ('        syncAnchor()\n        // [48v32] 单/多声道实时消人声不可用、已判定单声道内容持续上报，换歌时序错过也不假报可用\n        if (channels != 2) Karaoke.reportLive(source, false)\n        else if (liveDecided) Karaoke.reportLive(source, liveOk)', '        syncAnchor()\n        // [48v33] 槽换了歌但没走输出偏移回调：先按新流重置判定，上一首残留不许每缓冲上报到新歌\n        if (Karaoke.slotGeneration(source) != liveGeneration) resetLiveDetection()\n        if (channels != 2 && !liveReported) {\n            liveReported = true\n            Karaoke.reportLive(source, false, liveMediaId)\n        }'), ('    private fun onNewStream() {\n        // 上一首的伴奏版不能淡进这一首\n        direct = null\n        directMix = 0f\n        midEnergy = 0.0\n        sideEnergy = 0.0\n        analyzedFrames = 0\n        liveOk = channels == 2\n        liveDecided = channels != 2\n        if (channels > 0 && channels != 2) Karaoke.reportLive(source, false) // [48v32] 多声道同样不可用\n        // 无缝接歌时渲染器先于界面换到下一首：等服务报上新歌再认人声轨，免得把上一首的人声减到这首上\n        stemHold = !Karaoke.slotChangedWithin(source, STEM_HOLD_GRACE_MS)\n        holdGeneration = Karaoke.slotGeneration(source)\n    }\n\n', '    private fun onNewStream() {\n        // 上一首的伴奏版不能淡进这一首\n        direct = null\n        directMix = 0f\n        resetLiveDetection() // [48v33]\n        // 无缝接歌时渲染器先于界面换到下一首：等服务报上新歌再认人声轨，免得把上一首的人声减到这首上\n        stemHold = !Karaoke.slotChangedWithin(source, STEM_HOLD_GRACE_MS)\n        holdGeneration = Karaoke.slotGeneration(source)\n    }\n\n    /** [48v33] 声道判定按流重置：清能量、绑当前槽 mediaId/代次，非立体声当场只报一次。 */\n    private fun resetLiveDetection() {\n        midEnergy = 0.0\n        sideEnergy = 0.0\n        analyzedFrames = 0\n        liveOk = channels == 2\n        liveDecided = channels != 2\n        liveMediaId = Karaoke.slotMediaId(source)\n        liveGeneration = Karaoke.slotGeneration(source)\n        liveReported = false\n        if (channels > 0 && channels != 2) {\n            liveReported = true\n            Karaoke.reportLive(source, false, liveMediaId)\n        }\n    }\n\n'), ('        val ok = sideEnergy > midEnergy * MONO_SIDE_RATIO\n        liveDecided = true\n        liveOk = ok\n        Karaoke.reportLive(source, ok)', '        val ok = sideEnergy > midEnergy * MONO_SIDE_RATIO\n        liveDecided = true\n        liveOk = ok\n        if (!liveReported) { // [48v33] 一条流只上报一次，绑定的 mediaId 过期会被 Karaoke 丢弃\n            liveReported = true\n            Karaoke.reportLive(source, ok, liveMediaId)\n        }')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/Karaoke.kt': [('    val active: AccompanimentSource? = AccompanimentSource.Live,', '    val active: AccompanimentSource? = null, // [48v33] 声道未判定（live=Idle）时 active 不得是 Live'), ('                active = if (knownLive == false) null else AccompanimentSource.Live,', '                active = if (knownLive == true) AccompanimentSource.Live else null, // [48v33] Idle/不可用都不报 Live'), ('    fun slotGeneration(source: Int): Int = slotGeneration.get(source)', '    fun slotGeneration(source: Int): Int = slotGeneration.get(source)\n\n    /** [48v33] 某一路此刻绑的歌：声道判定按流绑 mediaId 上报，残留判定不许写到新歌。 */\n    fun slotMediaId(source: Int): String? = slotMedia.get(source)'), ('    /** 音频线程：这一路的歌是不是单声道（单声道没法实时消人声）。可重复上报，状态已对上就直接返回。 */\n    fun reportLive(source: Int, ok: Boolean) { // [48v32] 换歌时序错过上报时靠重复上报补上\n        val media = slotMedia.get(source) ?: return\n        if (media != state.value.mediaId) {\n            liveOk.set(source, ok)\n            return\n        }\n        val expected = if (ok) SourceState.Ready else SourceState.Unavailable\n        if (liveOk.get(source) == ok && state.value.live.state == expected) return\n        liveOk.set(source, ok)\n        mutableState.update {\n            it.copy(live = SourceStatus(expected)).withActive()\n        }\n    }\n\n', '    /**\n     * 音频线程：这一路的歌是不是单声道（单声道没法实时消人声）。\n     * [48v33] 判定绑流的 [mediaId]：和该槽当前歌对不上就是上一首的残留，直接丢弃，\n     * 不再靠每缓冲重复上报补时序；还没轮到当前歌时只记进槽位，换到它时沿用。\n     */\n    fun reportLive(source: Int, ok: Boolean, mediaId: String?) {\n        if (mediaId.isNullOrEmpty() || mediaId != slotMedia.get(source)) return\n        if (mediaId != state.value.mediaId) {\n            liveOk.set(source, ok)\n            return\n        }\n        val expected = if (ok) SourceState.Ready else SourceState.Unavailable\n        if (liveOk.get(source) == ok && state.value.live.state == expected) return\n        liveOk.set(source, ok)\n        mutableState.update {\n            if (it.mediaId != mediaId) it else it.copy(live = SourceStatus(expected)).withActive()\n        }\n    }\n\n'), ('        return copy(active = kind ?: if (live.state == SourceState.Unavailable) null else AccompanimentSource.Live)', '        // [48v33] 只有判定 Ready 才报 Live；Idle（未判定）/Unavailable 时 active 为 null\n        return copy(active = kind ?: if (live.state == SourceState.Ready) AccompanimentSource.Live else null)')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/KaraokePrefs.kt': [('    fun setLyricOffsetMs(mediaId: String, value: Int) {\n        prefs?.edit()?.putInt(lyricKey(mediaId), value)?.remove("lyric_${mediaId.hashCode()}")?.apply() // [48v32]\n    }', '    fun setLyricOffsetMs(mediaId: String, value: Int) {\n        prefs?.edit()?.putInt(lyricKey(mediaId), value)?.remove("lyric_${mediaId.hashCode()}")?.apply() // [48v32]\n    }\n\n    /** [48v33] 偏移迁移到 LyricMemory 后清新旧两键，旧值不再复活。 */\n    fun clearLyricOffsetMs(mediaId: String) {\n        prefs?.edit()?.remove(lyricKey(mediaId))?.remove("lyric_${mediaId.hashCode()}")?.apply()\n    }')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/KaraokeSources.kt': [('import kotlinx.coroutines.isActive\n', 'import kotlinx.coroutines.isActive\nimport kotlinx.coroutines.limitedParallelism // [48v33]\n'), ('    @Volatile private var engineDeleting = false // [48v32] 删除期间禁止新装/新分离，避免和释放竞态\n', '    @Volatile private var engineDeleting = false // [48v32] 删除期间禁止新装/新分离，避免和释放竞态\n\n    // [48v33] 自动/手动/direct/删除共用一个单线程串行域：同写 .part、删缓存与新写入永不并发，\n    // 旧任务没真正结束前新任务只排队不并行；代次让被取消/被顶替的旧任务在提交点自弃，\n    // 进度回调、attach、写缓存都查代次，取消后不再复活 Working/Ready。\n    private val workScope = CoroutineScope(SupervisorJob() + Dispatchers.IO.limitedParallelism(1))\n    @Volatile private var workGeneration = 0L\n    @Volatile private var cacheDeleting = false\n    @Volatile private var searchGeneration = 0L\n\n    private fun nextWorkGeneration(): Long = synchronized(this) { ++workGeneration }\n    private fun workAlive(generation: Long): Boolean = generation == workGeneration && !cacheDeleting\n    private fun ensureWork(generation: Long) {\n        if (!workAlive(generation)) throw CancellationException("伴奏任务已被顶替或取消") // [48v33]\n    }\n'), ('        Karaoke.onMediaChanged = { mediaId ->\n            if (mutablePicker.value.mediaId.isNotEmpty() && mutablePicker.value.mediaId != mediaId) closePicker()\n            if (Karaoke.state.value.enabled) prepare(mediaId) else sourceJob?.cancel()\n        }', '        Karaoke.onMediaChanged = { mediaId ->\n            if (mutablePicker.value.mediaId.isNotEmpty() && mutablePicker.value.mediaId != mediaId) closePicker()\n            if (Karaoke.state.value.enabled) {\n                prepare(mediaId)\n            } else {\n                // [48v33] 关着伴唱换歌：自动/手动/搜索一起取消并 bump 代次，旧进度不许写到新歌\n                nextWorkGeneration()\n                sourceJob?.cancel()\n                pickJob?.cancel()\n                searchJob?.cancel()\n            }\n        }'), ('                } else {\n                    // [48v32] 关伴唱取消自动来源并复位 Working，面板不再假报查找中/正在用\n                    sourceJob?.cancel()\n                    val mediaId = Karaoke.state.value.mediaId\n                    if (Karaoke.state.value.stem.state == SourceState.Working) {\n                        Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(), mediaId)\n                    }\n                    if (Karaoke.state.value.instrumental.state == SourceState.Working) {\n                        Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(), mediaId)\n                        noteAuto(mediaId, SourceState.Idle)\n                    }\n', '                } else {\n                    // [48v33] 关伴唱：自动/手动 pick/direct/搜索全取消（旧版只取消自动，手动还会写缓存、\n                    // 进度还会复活 Working），bump 代次让已排队/在跑的旧任务提交点自弃\n                    nextWorkGeneration()\n                    searchGeneration++\n                    sourceJob?.cancel()\n                    pickJob?.cancel()\n                    searchJob?.cancel()\n                    mutablePicker.update { it.copy(searching = false, busy = null, mismatch = null) }\n                    val mediaId = Karaoke.state.value.mediaId\n                    if (Karaoke.state.value.stem.state == SourceState.Working) {\n                        Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(), mediaId)\n                    }\n                    if (Karaoke.state.value.instrumental.state == SourceState.Working) {\n                        Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(), mediaId)\n                        noteAuto(mediaId, SourceState.Idle)\n                    }\n'), ('        if (engineDeleting || installJob?.isActive == true) return // [48v32]\n', '        if (engineDeleting || cacheDeleting || installJob?.isActive == true) return // [48v32][48v33] 删除门禁内不新装\n'), ('    fun deleteEngine() {\n        if (engineDeleting) return // [48v32]\n        engineDeleting = true\n        val install = installJob\n        val source = sourceJob\n        install?.cancel()\n        source?.cancel()\n        scope.launch {\n            try {\n                // [48v32] 等下载与在跑的分离真正结束再删文件/释放会话，不和原生推理竞态\n                install?.join()\n                source?.join()\n                SeparationEngine.delete(appContext)\n                mutableEngine.value = EngineState.NotInstalled\n            } finally {\n                engineDeleting = false\n            }\n        }\n    }\n\n', '    fun deleteEngine() {\n        if (engineDeleting || cacheDeleting) return // [48v32][48v33]\n        engineDeleting = true\n        cacheDeleting = true // [48v33] 全局门禁：删除期间 prepare/pick/direct/搜索一律不开新活\n        nextWorkGeneration()\n        searchGeneration++\n        val install = installJob\n        val source = sourceJob\n        val pick = pickJob\n        install?.cancel()\n        source?.cancel()\n        pick?.cancel()\n        searchJob?.cancel()\n        mutablePicker.update { it.copy(searching = false, busy = null, mismatch = null) }\n        workScope.launch {\n            try {\n                // [48v32] 等下载与在跑的分离真正结束再删文件/释放会话，不和原生推理竞态\n                // [48v33] 在串行域里等：排在前面的自动/手动任务先真正结束，删除不与写入并发\n                install?.join()\n                source?.cancelAndJoin()\n                pick?.cancelAndJoin()\n                SeparationEngine.delete(appContext)\n                mutableEngine.value = EngineState.NotInstalled\n            } finally {\n                engineDeleting = false\n                cacheDeleting = false\n            }\n        }\n    }\n\n'), ('    fun clearCache() { // [48v32] 先取消并等写缓存的活停下再删，删完来源状态复位\n        val auto = sourceJob\n        val pick = pickJob\n        auto?.cancel()\n        pick?.cancel()\n        scope.launch {\n            auto?.cancelAndJoin()\n            pick?.cancelAndJoin()\n            StemCache.clear(appContext)\n            mutableCache.value = 0\n            val mediaId = Karaoke.state.value.mediaId\n            if (mediaId.isNotEmpty()) {\n                Karaoke.attachStem(null, AccompanimentSource.Instrumental)\n                Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(), mediaId)\n                Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(), mediaId)\n                noteAuto(mediaId, SourceState.Idle)\n            }\n        }\n    }\n\n', '    fun clearCache() { // [48v32] 先取消并等写缓存的活停下再删，删完来源状态复位\n        if (cacheDeleting || engineDeleting) return // [48v33] 删除门禁重入直接拒\n        cacheDeleting = true // [48v33] 同步上门禁：删除排队期间新任务不能进来复活缓存\n        nextWorkGeneration()\n        searchGeneration++\n        val auto = sourceJob\n        val pick = pickJob\n        auto?.cancel()\n        pick?.cancel()\n        searchJob?.cancel()\n        mutablePicker.update { it.copy(searching = false, busy = null, mismatch = null, chosen = null, auto = SourceState.Idle) }\n        workScope.launch {\n            try {\n                auto?.cancelAndJoin()\n                pick?.cancelAndJoin()\n                StemCache.clear(appContext)\n                mutableCache.value = 0\n                val mediaId = Karaoke.state.value.mediaId\n                if (mediaId.isNotEmpty()) {\n                    Karaoke.attachStem(null, AccompanimentSource.Instrumental)\n                    Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(), mediaId)\n                    Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(), mediaId)\n                    noteAuto(mediaId, SourceState.Idle)\n                }\n            } finally {\n                cacheDeleting = false // [48v33]\n            }\n        }\n    }\n\n'), ('    fun deleteCached(entry: StemCache.Entry) { // [48v32] 删缓存先取消并等自动/手动写入停下\n        val auto = sourceJob\n        val pick = pickJob\n        auto?.cancel()\n        pick?.cancel()\n        scope.launch {\n            auto?.cancelAndJoin()\n            pick?.cancelAndJoin()\n            StemCache.delete(entry)\n            mutableCache.value = StemCache.totalBytes(appContext)\n            val mediaId = Karaoke.state.value.mediaId\n            if (mediaId.isNotEmpty() && Karaoke.currentStem != null && !StemCache.has(appContext, mediaId)) {\n                Karaoke.attachStem(null, AccompanimentSource.Instrumental)\n                Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(), mediaId)\n                Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(), mediaId)\n            }\n        }\n    }\n\n', '    fun deleteCached(entry: StemCache.Entry) { // [48v32] 删缓存先取消并等自动/手动写入停下\n        if (cacheDeleting || engineDeleting) return // [48v33]\n        cacheDeleting = true // [48v33] 同步上门禁，删除完成前新任务不许复活这份缓存\n        nextWorkGeneration()\n        searchGeneration++\n        val auto = sourceJob\n        val pick = pickJob\n        auto?.cancel()\n        pick?.cancel()\n        searchJob?.cancel()\n        mutablePicker.update { it.copy(searching = false, busy = null, mismatch = null, chosen = null) }\n        workScope.launch {\n            try {\n                auto?.cancelAndJoin()\n                pick?.cancelAndJoin()\n                StemCache.delete(entry)\n                mutableCache.value = StemCache.totalBytes(appContext)\n                val mediaId = Karaoke.state.value.mediaId\n                if (mediaId.isNotEmpty() && Karaoke.currentStem != null && !StemCache.has(appContext, mediaId)) {\n                    Karaoke.attachStem(null, AccompanimentSource.Instrumental)\n                    Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(), mediaId)\n                    Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(), mediaId)\n                    noteAuto(mediaId, SourceState.Idle)\n                }\n            } finally {\n                cacheDeleting = false // [48v33]\n            }\n        }\n    }\n\n'), ('    fun searchPicker(query: String) {\n        val opened = mutablePicker.value\n        if (opened.mediaId.isEmpty()) return\n        val song = currentSong()?.takeIf { it.key == opened.mediaId } ?: return\n        searchJob?.cancel()\n        val keyword = query.trim()\n        mutablePicker.update { it.copy(query = query, searching = keyword.isNotEmpty(), results = emptyList()) }\n        if (keyword.isEmpty()) return\n        searchJob = scope.launch {\n            try {\n                searchAll(song, keyword, Int.MAX_VALUE) { merged ->\n                    val ranked = rank(song, merged)\n                    mutablePicker.update { if (it.mediaId == song.key && it.query == query) it.copy(results = ranked) else it }\n                }\n            } finally {\n                mutablePicker.update { if (it.mediaId == song.key && it.query == query) it.copy(searching = false) else it }\n            }\n        }\n    }\n\n', '    fun searchPicker(query: String) {\n        if (cacheDeleting || engineDeleting) return // [48v33] 删除门禁内不开新搜索\n        val opened = mutablePicker.value\n        if (opened.mediaId.isEmpty()) return\n        val song = currentSong()?.takeIf { it.key == opened.mediaId } ?: return\n        val generation = ++searchGeneration // [48v33] 搜索代次：旧搜索结果/收尾不许盖新搜索\n        searchJob?.cancel()\n        val keyword = query.trim()\n        mutablePicker.update { it.copy(query = query, searching = keyword.isNotEmpty(), results = emptyList()) }\n        if (keyword.isEmpty()) return\n        searchJob = scope.launch {\n            try {\n                searchAll(song, keyword, Int.MAX_VALUE) { merged ->\n                    if (generation != searchGeneration) return@searchAll // [48v33]\n                    val ranked = rank(song, merged)\n                    mutablePicker.update { if (it.mediaId == song.key && it.query == query) it.copy(results = ranked) else it }\n                }\n            } finally {\n                if (generation == searchGeneration) {\n                    mutablePicker.update { if (it.mediaId == song.key && it.query == query) it.copy(searching = false) else it }\n                }\n            }\n        }\n    }\n\n'), ('    fun pick(candidate: Song) {\n        val opened = mutablePicker.value\n        val mediaId = opened.mediaId\n        if (mediaId.isEmpty() || opened.chosen == candidate.key) return\n        val song = currentSong()?.takeIf { it.key == mediaId } ?: return\n        pickJob?.cancel()\n        mutablePicker.update { it.copy(busy = candidate.key, failed = it.failed - candidate.key, mismatch = null) }\n        pickJob = scope.launch {\n            sourceJob?.cancelAndJoin() // [48v32] 手动选伴奏先停自动来源，免得并发写同一缓存\n            try {\n                val failure = alignManual(mediaId, song, candidate)\n                mutablePicker.update { state ->\n                    if (state.mediaId != mediaId) return@update state\n                    when (failure) {\n                        null -> state.copy(chosen = candidate.key, failed = state.failed - candidate.key)\n                        PickFailure.Mismatch -> state.copy(failed = state.failed + (candidate.key to failure), mismatch = candidate)\n                        PickFailure.Unplayable -> state.copy(failed = state.failed + (candidate.key to failure))\n                    }\n                }\n            } catch (error: CancellationException) {\n                throw error\n            } catch (error: Exception) {\n                AppLog.w("Karaoke", "手动选伴奏失败：${error.message}")\n                mutablePicker.update {\n                    if (it.mediaId == mediaId) it.copy(failed = it.failed + (candidate.key to PickFailure.Unplayable)) else it\n                }\n            } finally {\n                mutablePicker.update { if (it.busy == candidate.key) it.copy(busy = null) else it }\n            }\n        }\n    }\n\n', '    fun pick(candidate: Song) {\n        if (cacheDeleting || engineDeleting) return // [48v33] 删除门禁内不手动选伴奏\n        val opened = mutablePicker.value\n        val mediaId = opened.mediaId\n        if (mediaId.isEmpty() || opened.chosen == candidate.key) return\n        val song = currentSong()?.takeIf { it.key == mediaId } ?: return\n        val generation = nextWorkGeneration() // [48v33] 顶替上一手动/自动任务，旧代次提交点自弃\n        val previousPick = pickJob\n        val previousSource = sourceJob\n        previousPick?.cancel() // [48v33] 手动-手动不再只 cancel 不 join：串行域排队 + 下面 cancelAndJoin\n        previousSource?.cancel()\n        mutablePicker.update { it.copy(busy = candidate.key, failed = it.failed - candidate.key, mismatch = null) }\n        pickJob = workScope.launch {\n            previousPick?.cancelAndJoin()\n            previousSource?.cancelAndJoin() // [48v32] 手动选伴奏先停自动来源，免得并发写同一缓存\n            try {\n                ensureWork(generation)\n                val failure = alignManual(mediaId, song, candidate, generation)\n                if (!workAlive(generation)) return@launch // [48v33]\n                mutablePicker.update { state ->\n                    if (state.mediaId != mediaId) return@update state\n                    when (failure) {\n                        null -> state.copy(chosen = candidate.key, failed = state.failed - candidate.key)\n                        PickFailure.Mismatch -> state.copy(failed = state.failed + (candidate.key to failure), mismatch = candidate)\n                        PickFailure.Unplayable -> state.copy(failed = state.failed + (candidate.key to failure))\n                    }\n                }\n            } catch (error: CancellationException) {\n                throw error\n            } catch (error: Exception) {\n                AppLog.w("Karaoke", "手动选伴奏失败：${error.message}")\n                if (workAlive(generation)) {\n                    mutablePicker.update {\n                        if (it.mediaId == mediaId) it.copy(failed = it.failed + (candidate.key to PickFailure.Unplayable)) else it\n                    }\n                }\n            } finally {\n                // [48v33] 只有本代次能清 busy，旧任务收尾不许清掉新任务的对齐中\n                if (generation == workGeneration) {\n                    mutablePicker.update { if (it.busy == candidate.key) it.copy(busy = null) else it }\n                }\n            }\n        }\n    }\n\n'), ('    fun playDirect() {\n        val opened = mutablePicker.value\n        val candidate = opened.mismatch ?: return\n        val mediaId = opened.mediaId\n        val decoded = pickInstrumental?.takeIf { it.first == candidate.key } ?: return\n        // 文件归这次写入：对话框随后的关闭回调（换一个）不能把它删掉\n        pickInstrumental = null\n        val song = currentSong()?.takeIf { it.key == mediaId }\n        pickJob?.cancel()\n        mutablePicker.update { it.copy(mismatch = null, busy = candidate.key) }\n        pickJob = scope.launch {\n            sourceJob?.cancelAndJoin() // [48v32] 直接放伴奏版写缓存前先停自动来源\n            try {\n                val track = StemCache.writeDirect(appContext, mediaId, decoded.second, decoded.third, song, candidate.key)\n                    ?: error("写伴奏版失败")\n                mutableCache.value = StemCache.totalBytes(appContext)\n                Karaoke.attachStem(track, AccompanimentSource.Instrumental)\n                mutablePicker.update {\n                    if (it.mediaId == mediaId) it.copy(chosen = candidate.key, failed = it.failed - candidate.key) else it\n                }\n            } catch (error: CancellationException) {\n                throw error\n            } catch (error: Exception) {\n                AppLog.w("Karaoke", "直接放伴奏版失败：${error.message}")\n            } finally {\n                mutablePicker.update { if (it.busy == candidate.key) it.copy(busy = null) else it }\n                decoded.second.delete()\n            }\n        }\n    }\n\n', '    fun playDirect() {\n        if (cacheDeleting || engineDeleting) return // [48v33] 删除门禁内不 direct 写缓存\n        val opened = mutablePicker.value\n        val candidate = opened.mismatch ?: return\n        val mediaId = opened.mediaId\n        val decoded = pickInstrumental?.takeIf { it.first == candidate.key } ?: return\n        // 文件归这次写入：对话框随后的关闭回调（换一个）不能把它删掉\n        pickInstrumental = null\n        val song = currentSong()?.takeIf { it.key == mediaId }\n        val generation = nextWorkGeneration() // [48v33]\n        val previousPick = pickJob\n        val previousSource = sourceJob\n        previousPick?.cancel()\n        previousSource?.cancel()\n        mutablePicker.update { it.copy(mismatch = null, busy = candidate.key) }\n        pickJob = workScope.launch {\n            previousPick?.cancelAndJoin()\n            previousSource?.cancelAndJoin() // [48v32] 直接放伴奏版写缓存前先停自动来源\n            try {\n                ensureWork(generation) // [48v33] 写 .part 前查代次\n                val track = StemCache.writeDirect(appContext, mediaId, decoded.second, decoded.third, song, candidate.key)\n                    ?: error("写伴奏版失败")\n                mutableCache.value = StemCache.totalBytes(appContext)\n                if (!workAlive(generation)) {\n                    track.close() // [48v33] 已被顶替/关伴唱：不挂轨、不报 chosen，缓存留给删除任务串行清\n                    return@launch\n                }\n                Karaoke.attachStem(track, AccompanimentSource.Instrumental)\n                mutablePicker.update {\n                    if (it.mediaId == mediaId) it.copy(chosen = candidate.key, failed = it.failed - candidate.key) else it\n                }\n            } catch (error: CancellationException) {\n                throw error\n            } catch (error: Exception) {\n                AppLog.w("Karaoke", "直接放伴奏版失败：${error.message}")\n            } finally {\n                if (generation == workGeneration) {\n                    mutablePicker.update { if (it.busy == candidate.key) it.copy(busy = null) else it }\n                }\n                decoded.second.delete()\n            }\n        }\n    }\n\n'), ('    fun useAuto() {\n        val mediaId = mutablePicker.value.mediaId.ifEmpty { Karaoke.state.value.mediaId }\n        if (mediaId.isEmpty() || !::appContext.isInitialized) return\n        pickJob?.cancel()\n        mutablePicker.update { it.copy(chosen = null, busy = null, mismatch = null) }\n        sourceJob?.cancel()\n        scope.launch {\n            pickJob?.cancelAndJoin() // [48v32] 自动查找重开前等手动/自动旧活停下再删缓存\n            sourceJob?.cancelAndJoin()\n            if (Karaoke.state.value.active == AccompanimentSource.Instrumental && Karaoke.currentStem?.mediaId == mediaId) {\n                Karaoke.attachStem(null, AccompanimentSource.Instrumental)\n            }\n            StemCache.deleteInstrumental(appContext, mediaId)\n            mutableCache.value = StemCache.totalBytes(appContext)\n            prepare(mediaId, instrumental = true)\n        }\n    }\n\n    fun closePicker() {\n        searchJob?.cancel()\n        pickJob?.cancel()\n        mutablePicker.value = PickerState()\n        pickOriginal = null\n        dropPickInstrumental()\n        if (::appContext.isInitialized) File(appContext.cacheDir, "karaoke/pick-original.pcm").delete()\n    }\n\n', '    fun useAuto() {\n        if (cacheDeleting || engineDeleting) return // [48v33]\n        val mediaId = mutablePicker.value.mediaId.ifEmpty { Karaoke.state.value.mediaId }\n        if (mediaId.isEmpty() || !::appContext.isInitialized) return\n        val generation = nextWorkGeneration() // [48v33]\n        val previousPick = pickJob\n        val previousSource = sourceJob\n        previousPick?.cancel()\n        previousSource?.cancel()\n        mutablePicker.update { it.copy(chosen = null, busy = null, mismatch = null) }\n        workScope.launch {\n            previousPick?.cancelAndJoin() // [48v32] 自动查找重开前等手动/自动旧活停下再删缓存\n            previousSource?.cancelAndJoin()\n            if (!workAlive(generation)) return@launch // [48v33] 已被更新的任务顶替，不删缓存不重开\n            if (Karaoke.state.value.active == AccompanimentSource.Instrumental && Karaoke.currentStem?.mediaId == mediaId) {\n                Karaoke.attachStem(null, AccompanimentSource.Instrumental)\n            }\n            StemCache.deleteInstrumental(appContext, mediaId)\n            mutableCache.value = StemCache.totalBytes(appContext)\n            prepare(mediaId, instrumental = true)\n        }\n    }\n\n    fun closePicker() {\n        searchGeneration++ // [48v33] 关面板后旧搜索结果不许再写面板\n        searchJob?.cancel()\n        if (pickJob?.isActive == true) nextWorkGeneration() // [48v33] 只在手动任务在跑时 bump，不误杀自动任务\n        pickJob?.cancel()\n        mutablePicker.value = PickerState()\n        pickOriginal = null\n        dropPickInstrumental()\n        if (::appContext.isInitialized) File(appContext.cacheDir, "karaoke/pick-original.pcm").delete()\n    }\n\n'), ('    private suspend fun alignManual(mediaId: String, song: Song, candidate: Song): PickFailure? {', '    private suspend fun alignManual(mediaId: String, song: Song, candidate: Song, generation: Long): PickFailure? { // [48v33] 带代次'), ('                val result = InstrumentalAlign.align(original, instrumental, InstrumentalAlign.MANUAL_OFFSET_SECONDS) { !context.isActive }\n                coroutineContext.ensureActive()', '                val result = InstrumentalAlign.align(original, instrumental, InstrumentalAlign.MANUAL_OFFSET_SECONDS) { !context.isActive }\n                coroutineContext.ensureActive()\n                ensureWork(generation) // [48v33] 对齐完、写缓存前查代次'), ('                val track = writeInstrumentalStem(mediaId, song, original, instrumental, result, pick = candidate.key)\n                    ?: return PickFailure.Unplayable\n                StemCache.deleteDirect(appContext, mediaId)\n                Karaoke.attachStem(track, AccompanimentSource.Instrumental)', '                val track = writeInstrumentalStem(mediaId, song, original, instrumental, result, pick = candidate.key, generation = generation)\n                    ?: return PickFailure.Unplayable\n                ensureWork(generation) // [48v33]\n                StemCache.deleteDirect(appContext, mediaId)\n                Karaoke.attachStem(track, AccompanimentSource.Instrumental)'), ('    private fun prepare(mediaId: String, separate: Boolean = false, instrumental: Boolean = false, force: Boolean = false) {\n        if (engineDeleting || mediaId.isEmpty() || !::appContext.isInitialized) return // [48v32] 删除中不新开分离\n        if (pickJob?.isActive == true && mutablePicker.value.mediaId == mediaId) return // [48v32] 手动选伴奏进行中，自动来源不并发写同一缓存\n        sourceJob = scope.launch {\n            try {\n                if (!force) {\n                    StemCache.open(appContext, mediaId)?.let { (track, kind) ->\n                        Karaoke.attachStem(track, kind)\n                        if (!separate && !instrumental) return@launch\n                        if (separate && kind == AccompanimentSource.Stem) return@launch\n                        if (instrumental && kind == AccompanimentSource.Instrumental) return@launch\n                    }\n                }\n                run(mediaId, separate, instrumental)\n            } catch (error: CancellationException) {\n                throw error\n            } catch (error: Exception) {\n                AppLog.w("Karaoke", "准备人声轨失败：${error.message}")\n                if (Karaoke.state.value.stem.state == SourceState.Working) {\n                    Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(SourceState.Failed), mediaId)\n                }\n                if (Karaoke.state.value.instrumental.state == SourceState.Working) {\n                    Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(SourceState.Failed), mediaId)\n                    noteAuto(mediaId, SourceState.Failed)\n                }\n            }\n        }\n    }\n\n', '    private fun prepare(mediaId: String, separate: Boolean = false, instrumental: Boolean = false, force: Boolean = false) {\n        if (engineDeleting || cacheDeleting || mediaId.isEmpty() || !::appContext.isInitialized) return // [48v32][48v33] 删除中不新开\n        if (pickJob?.isActive == true && mutablePicker.value.mediaId == mediaId) return // [48v32] 手动选伴奏进行中，自动来源不并发写同一缓存\n        val generation = nextWorkGeneration() // [48v33] 自动-自动顶替也 bump 代次，旧句柄不许再写 .part/报进度\n        val previous = sourceJob\n        previous?.cancel() // [48v33] 不覆盖未结束任务：先取消旧的，新任务在串行域排队等它真正结束\n        sourceJob = workScope.launch {\n            previous?.cancelAndJoin()\n            try {\n                if (!workAlive(generation)) return@launch // [48v33]\n                if (!force) {\n                    StemCache.open(appContext, mediaId)?.let { (track, kind) ->\n                        if (!workAlive(generation)) {\n                            track.close()\n                            return@launch\n                        }\n                        Karaoke.attachStem(track, kind)\n                        if (!separate && !instrumental) return@launch\n                        if (separate && kind == AccompanimentSource.Stem) return@launch\n                        if (instrumental && kind == AccompanimentSource.Instrumental) return@launch\n                    }\n                }\n                run(mediaId, separate, instrumental, generation)\n            } catch (error: CancellationException) {\n                throw error\n            } catch (error: Exception) {\n                AppLog.w("Karaoke", "准备人声轨失败：${error.message}")\n                if (!workAlive(generation)) return@launch // [48v33] 旧任务失败不许把新歌状态打成 Failed\n                if (Karaoke.state.value.stem.state == SourceState.Working) {\n                    Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(SourceState.Failed), mediaId)\n                }\n                if (Karaoke.state.value.instrumental.state == SourceState.Working) {\n                    Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(SourceState.Failed), mediaId)\n                    noteAuto(mediaId, SourceState.Failed)\n                }\n            }\n        }\n    }\n\n'), ('    private suspend fun run(mediaId: String, separate: Boolean, instrumental: Boolean) {', '    private suspend fun run(mediaId: String, separate: Boolean, instrumental: Boolean, generation: Long) { // [48v33]'), ('        if (trySeparate) Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(SourceState.Working), mediaId)\n        if (tryInstrumental) {\n            Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(SourceState.Working), mediaId)\n            noteAuto(mediaId, SourceState.Working)\n        }', '        if (!workAlive(generation)) return // [48v33] 排队期间已被顶替/关伴唱，不报 Working\n        if (trySeparate) Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(SourceState.Working), mediaId)\n        if (tryInstrumental) {\n            Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(SourceState.Working), mediaId)\n            noteAuto(mediaId, SourceState.Working)\n        }'), ('            val decoded = decodeOriginal(mediaId, song, originalFile) { fraction ->\n                if (trySeparate) {', '            val decoded = decodeOriginal(mediaId, song, originalFile) { fraction ->\n                // [48v33] 取消后解码进度回调不许复活 Working\n                if (trySeparate && workAlive(generation)) {'), ('            } ?: return\n            coroutineContext.ensureActive()\n            PcmFile(decoded.file, decoded.sampleRate).use { original ->\n                if (tryInstrumental && song != null && fromInstrumental(mediaId, song, original, work)) return\n                if (tryInstrumental) {', '            } ?: return\n            coroutineContext.ensureActive()\n            ensureWork(generation) // [48v33]\n            PcmFile(decoded.file, decoded.sampleRate).use { original ->\n                if (tryInstrumental && song != null && fromInstrumental(mediaId, song, original, work, generation)) return\n                if (tryInstrumental && workAlive(generation)) {'), ('                if (trySeparate) separate(mediaId, song, original)', '                if (trySeparate && workAlive(generation)) separate(mediaId, song, original, generation) // [48v33]'), ('    private suspend fun fromInstrumental(mediaId: String, song: Song, original: PcmFile, work: File): Boolean {', '    private suspend fun fromInstrumental(mediaId: String, song: Song, original: PcmFile, work: File, generation: Long): Boolean { // [48v33]'), ('                val track = writeInstrumentalStem(mediaId, song, original, instrumental, result, pick = null)\n                Karaoke.attachStem(track, AccompanimentSource.Instrumental)\n                noteAuto(mediaId, SourceState.Ready)', '                if (!workAlive(generation)) return@use false // [48v33] 写缓存前查代次\n                val track = writeInstrumentalStem(mediaId, song, original, instrumental, result, pick = null, generation = generation)\n                if (!workAlive(generation)) {\n                    track?.close()\n                    return@use false\n                }\n                Karaoke.attachStem(track, AccompanimentSource.Instrumental)\n                noteAuto(mediaId, SourceState.Ready)'), ('        Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(SourceState.Failed), mediaId)\n        noteAuto(mediaId, SourceState.Failed)\n        return false', '        if (workAlive(generation)) { // [48v33] 旧任务不许把状态打成 Failed\n            Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(SourceState.Failed), mediaId)\n            noteAuto(mediaId, SourceState.Failed)\n        }\n        return false'), ('        result: InstrumentalAlign.Result,\n        pick: String?,\n    ): StemTrack? {', '        result: InstrumentalAlign.Result,\n        pick: String?,\n        generation: Long, // [48v33]\n    ): StemTrack? {'), ('            while (start < original.frames) {\n                coroutineContext.ensureActive()', '            while (start < original.frames) {\n                coroutineContext.ensureActive()\n                ensureWork(generation) // [48v33] 写 .part 途中被顶替就 abort，不落盘复活缓存'), ('        val track = writer.finish(original.sampleRate)\n        mutableCache.value = StemCache.totalBytes(appContext)\n        return track', '        if (!workAlive(generation)) { // [48v33] finish 改名落盘前最后一查\n            writer.abort()\n            throw CancellationException("伴奏任务已被顶替或取消")\n        }\n        val track = writer.finish(original.sampleRate)\n        mutableCache.value = StemCache.totalBytes(appContext)\n        return track'), ('    private suspend fun separate(mediaId: String, song: Song?, original: PcmFile) {', '    private suspend fun separate(mediaId: String, song: Song?, original: PcmFile, generation: Long) { // [48v33]'), ('            progress = { done, chunks ->\n                val percent = DECODE_SHARE + (100 - DECODE_SHARE) * done / chunks\n                Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(SourceState.Working, percent.coerceAtMost(99)), mediaId)\n            },\n            cancelled = { !context.isActive },', '            progress = { done, chunks ->\n                // [48v33] 取消后分离进度不许复活 Working\n                if (workAlive(generation)) {\n                    val percent = DECODE_SHARE + (100 - DECODE_SHARE) * done / chunks\n                    Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(SourceState.Working, percent.coerceAtMost(99)), mediaId)\n                }\n            },\n            cancelled = { !context.isActive || !workAlive(generation) }, // [48v33]'), ('        if (!ok) {\n            writer.abort()\n            return\n        }\n        val track = writer.finish(SpleeterDsp.SAMPLE_RATE)', '        if (!ok || !workAlive(generation)) { // [48v33] 被顶替/关伴唱不 finish 落盘\n            writer.abort()\n            return\n        }\n        val track = writer.finish(SpleeterDsp.SAMPLE_RATE)'), ('        if (Karaoke.currentStem?.mediaId == mediaId && Karaoke.state.value.active == AccompanimentSource.Instrumental) {\n            track?.close()\n            Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(SourceState.Ready), mediaId)\n            return\n        }\n        Karaoke.attachStem(track, AccompanimentSource.Stem)', '        if (!workAlive(generation)) { // [48v33]\n            track?.close()\n            return\n        }\n        if (Karaoke.currentStem?.mediaId == mediaId && Karaoke.state.value.active == AccompanimentSource.Instrumental) {\n            track?.close()\n            Karaoke.updateSource(AccompanimentSource.Stem, SourceStatus(SourceState.Ready), mediaId)\n            return\n        }\n        Karaoke.attachStem(track, AccompanimentSource.Stem)'), ('    @Volatile private var engineDeleting = false // [48v32] 删除期间禁止新装/新分离，避免和释放竞态', '    @Volatile private var engineDeleting = false // [48v32] 删除期间禁止新装/新分离，避免和释放竞态\n    private val engineJobLock = Any() // [48v33] install/source 的检查-赋值与删除判定同一把锁，防竞态漏网'), ('    fun installEngine() {\n        if (engineDeleting || cacheDeleting || installJob?.isActive == true) return // [48v32][48v33] 删除门禁内不新装\n        installJob = scope.launch {\n', '    fun installEngine() {\n        // [48v33] 锁内检查并占位赋值（LAZY 先不跑），锁外启动；删除要么捕获到它、要么先置删除标志拦下它\n        val job = synchronized(engineJobLock) {\n            if (engineDeleting || cacheDeleting || installJob?.isActive == true) null // [48v32][48v33]\n            else scope.launch(start = kotlinx.coroutines.CoroutineStart.LAZY) {\n'), ('            } catch (error: Exception) {\n                AppLog.w("Karaoke", "分离组件下载失败：${error.message}")\n                mutableEngine.value = EngineState.Failed(error.message ?: "下载失败")\n            }\n        }\n    }\n\n    fun cancelInstall() {', '            } catch (error: Exception) {\n                AppLog.w("Karaoke", "分离组件下载失败：${error.message}")\n                mutableEngine.value = EngineState.Failed(error.message ?: "下载失败")\n            }\n            }.also { installJob = it } // [48v33]\n        }\n        job?.start() // [48v33] 已被删除取消的 LAZY job start 不会再跑\n    }\n\n    fun cancelInstall() {'), ('    fun cancelInstall() {\n        val job = installJob', '    fun cancelInstall() {\n        val job = synchronized(engineJobLock) { installJob } // [48v33]'), ('    fun deleteEngine() {\n        if (engineDeleting || cacheDeleting) return // [48v32][48v33]\n        engineDeleting = true\n        cacheDeleting = true // [48v33] 全局门禁：删除期间 prepare/pick/direct/搜索一律不开新活\n        nextWorkGeneration()\n        searchGeneration++\n        val install = installJob\n        val source = sourceJob\n        val pick = pickJob\n', '    fun deleteEngine() {\n        // [48v33] 置删除标志与捕获 job 同锁原子：之后新装/新分离一律被拦，不会漏过捕获\n        val (install, source, pick) = synchronized(engineJobLock) {\n            if (engineDeleting || cacheDeleting) return // [48v32][48v33]\n            engineDeleting = true\n            cacheDeleting = true // [48v33] 全局门禁：删除期间 prepare/pick/direct/搜索一律不开新活\n            Triple(installJob, sourceJob, pickJob)\n        }\n        nextWorkGeneration()\n        searchGeneration++\n'), ('    private fun prepare(mediaId: String, separate: Boolean = false, instrumental: Boolean = false, force: Boolean = false) {\n        if (engineDeleting || cacheDeleting || mediaId.isEmpty() || !::appContext.isInitialized) return // [48v32][48v33] 删除中不新开\n        if (pickJob?.isActive == true && mutablePicker.value.mediaId == mediaId) return // [48v32] 手动选伴奏进行中，自动来源不并发写同一缓存\n        val generation = nextWorkGeneration() // [48v33] 自动-自动顶替也 bump 代次，旧句柄不许再写 .part/报进度\n        val previous = sourceJob\n        previous?.cancel() // [48v33] 不覆盖未结束任务：先取消旧的，新任务在串行域排队等它真正结束\n        sourceJob = workScope.launch {\n', '    private fun prepare(mediaId: String, separate: Boolean = false, instrumental: Boolean = false, force: Boolean = false) {\n        if (mediaId.isEmpty() || !::appContext.isInitialized) return\n        if (pickJob?.isActive == true && mutablePicker.value.mediaId == mediaId) return // [48v32] 手动选伴奏进行中，自动来源不并发写同一缓存\n        val generation = nextWorkGeneration() // [48v33] 自动-自动顶替也 bump 代次，旧句柄不许再写 .part/报进度\n        // [48v33] 删除判定与 sourceJob 赋值同锁原子（LAZY 占位、锁外启动），删除不会漏捕获\n        val job = synchronized(engineJobLock) {\n            if (engineDeleting || cacheDeleting) null // [48v32][48v33] 删除中不新开\n            else {\n                val previous = sourceJob\n                previous?.cancel() // [48v33] 不覆盖未结束任务：先取消旧的，新任务在串行域排队等它真正结束\n                workScope.launch(start = kotlinx.coroutines.CoroutineStart.LAZY) {\n                    previous?.cancelAndJoin()\n'), ('                if (Karaoke.state.value.instrumental.state == SourceState.Working) {\n                    Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(SourceState.Failed), mediaId)\n                    noteAuto(mediaId, SourceState.Failed)\n                }\n            }\n        }\n    }\n\n    private suspend fun run(', '                if (Karaoke.state.value.instrumental.state == SourceState.Working) {\n                    Karaoke.updateSource(AccompanimentSource.Instrumental, SourceStatus(SourceState.Failed), mediaId)\n                    noteAuto(mediaId, SourceState.Failed)\n                }\n            }\n            }.also { sourceJob = it } // [48v33]\n        }\n        job?.start() // [48v33]\n    }\n\n    private suspend fun run('), ('            } finally {\n                engineDeleting = false\n                cacheDeleting = false\n            }\n        }\n    }\n\n    fun separateCurrent(force: Boolean) {\n', '            } finally {\n                synchronized(engineJobLock) { // [48v33]\n                    engineDeleting = false\n                    cacheDeleting = false\n                }\n            }\n        }\n    }\n\n    fun separateCurrent(force: Boolean) {\n'), ('                    previous?.cancelAndJoin()\n            previous?.cancelAndJoin()\n            try {\n', '                    previous?.cancelAndJoin()\n            try {\n'), ('            }.also { sourceJob = it } // [48v33]\n        }\n        job?.start() // [48v33]\n', '            }.also { sourceJob = it } // [48v33]\n            }\n        }\n        job?.start() // [48v33]\n'), ('            } catch (error: Exception) {\n                AppLog.w("Karaoke", "准备人声轨失败：${error.message}")', '            } catch (error: Exception) {\n                AppLog.w("Karaoke", "准备人声轨失败：${error.message}")\n                // [48v33] 组件文件已坏（open 验哈希清了标记）：状态降为失败，界面给重新下载，不再报已安装\n                if (mutableEngine.value is EngineState.Installed && SeparationEngine.installedBytes(appContext) == null) {\n                    mutableEngine.value = EngineState.Failed(error.message ?: "分离组件已损坏")\n                }')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/MicEngine.kt': [('            old.join(500)\n            if (old.isAlive) return false', '            old.join(500)\n            if (old.isAlive) { // [48v33] 旧线程停不下来：明确报失败由界面重试，不再静默假装没开\n                AppLog.w("Karaoke", "话筒旧采集线程未退出，重启被挡")\n                mutableFailed.value = true\n                return false\n            }'), ('        if (minBuffer <= 0) return false', '        if (minBuffer <= 0) { mutableFailed.value = true; return false } // [48v33] 打不开明确报失败'), ('        val active = record ?: return false', '        val active = record ?: run { mutableFailed.value = true; return false } // [48v33] 话筒被占用明确报失败'), ('                val now = System.nanoTime()', '                if (!running || gen != generation) break // [48v33] stop 后在途样本不再投递耳返/录音/音高\n                val now = System.nanoTime()')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/SeparationEngine.kt': [('    fun delete(context: Context) {\n        release()\n        dir(context).deleteRecursively()\n    }', '    fun delete(context: Context) {\n        // [48v33] 释放会话与删文件同持写锁：open 建会话/推理不能插进两者之间\n        sessionLock.writeLock().lock()\n        try {\n            releaseLocked()\n            dir(context).deleteRecursively()\n        } finally {\n            sessionLock.writeLock().unlock()\n        }\n    }'), ('        val recorded = runCatching { File(dir, RUNTIME_HASH).readText().trim() }.getOrNull()\n        if (recorded.isNullOrEmpty() || sha256(runtime) != recorded) return null // [48v32] 运行时损坏/无记录：重装修复', '        if (!runtimeTrusted(dir, runtime)) return null // [48v33] 运行时损坏/无记录/版本架构对不上：重装修复'), ('    /** 下载安装；[progress] 报已下字节 / 估计总量。被取消时抛 [InterruptedException] 或 IOException。 */', '    // [48v33] 哈希记录绑 ORT 版本+ABI：换版本/架构旧运行时不再凭自记哈希蒙混，旧裸哈希格式一律重下\n    private fun runtimeRecord(sha: String): String? =\n        runCatching { ORT_VERSION + "|" + abi() + "|" + sha }.getOrNull()\n\n    private fun runtimeTrusted(dir: File, runtime: File): Boolean {\n        if (!runtime.exists()) return false\n        val recorded = runCatching { File(dir, RUNTIME_HASH).readText().trim() }.getOrNull()\n        return recorded != null && recorded == runtimeRecord(sha256(runtime))\n    }\n\n    /** 下载安装；[progress] 报已下字节 / 估计总量。被取消时抛 [InterruptedException] 或 IOException。 */'), ('        val recordedHash = runCatching { File(dir, RUNTIME_HASH).readText().trim() }.getOrNull()\n        // [48v32] 已装运行时也要验自记哈希：对不上/没记录就删掉重下，不再 exists 就跳过\n        val runtimeTrusted = runtime.exists() && !recordedHash.isNullOrEmpty() && sha256(runtime) == recordedHash\n        if (!runtimeTrusted) {', '        // [48v33] 已装运行时也要验绑版本/ABI 的自记哈希：对不上/没记录就删掉重下，不再 exists 就跳过\n        if (!runtimeTrusted(dir, runtime)) {'), ('            File(dir, RUNTIME_HASH).writeText(sha256(runtime)) // [48v32] 下载经 zip CRC 校验后自记哈希', '            File(dir, RUNTIME_HASH).writeText(runtimeRecord(sha256(runtime)) ?: throw IOException("不支持的处理器架构")) // [48v33] 下载经 zip CRC 校验后自记绑版本/ABI 哈希'), ('        // [48v32] 运行时与模型都验过才写 ok 标记；写前再核一遍运行时哈希\n        val finalHash = runCatching { File(dir, RUNTIME_HASH).readText().trim() }.getOrNull()\n        if (finalHash.isNullOrEmpty() || sha256(runtime) != finalHash) throw IOException("运行时校验失败")', '        // [48v33] 运行时与模型都验过才写 ok 标记；写前再核一遍绑版本/ABI 的运行时哈希\n        if (!runtimeTrusted(dir, runtime)) throw IOException("运行时校验失败")'), ('        if (vocalsSession == 0L || accompanimentSession == 0L) {\n            val loadError = OrtBridge.load(File(dir, RUNTIME).absolutePath)', '        if (vocalsSession == 0L || accompanimentSession == 0L) {\n            if (!runtimeTrusted(dir, File(dir, RUNTIME))) { // [48v33] open 前验哈希，坏了删运行时让界面给重下，不拿坏文件去 load\n                invalidate(dir, deleteRuntime = true)\n                throw IOException("运行时校验失败，请重新下载分离组件")\n            }\n            val loadError = OrtBridge.load(File(dir, RUNTIME).absolutePath)')], 'app/src/main/java/com/github/mytv/music/playback/karaoke/Takes.kt': [('    @Volatile private var writeFailed = false // [48v32] 写失败不再吞掉', '    @Volatile private var writeFailed = false // [48v32] 写失败不再吞掉\n    @Volatile var onWriteFailed: (() -> Unit)? = null // [48v33] 首次写失败通知界面提示+复位录音开关'), ('        if (songStartMs < 0) {\n            songStartMs = songMs\n        } else {\n            // [48v32] 后台话筒停、歌曲继续走：回来时按缺口补静音，干声不与伴奏错位\n            val gapMs = songMs - (songStartMs + recordedMs)\n            when {\n                gapMs > 900_000L || gapMs < -2_000L -> {\n                    broken = true\n                    return\n                }\n                gapMs > 750L -> {\n                    var remaining = gapMs * MicEngine.SAMPLE_RATE / 1000\n                    val silence = ShortArray(MicEngine.SAMPLE_RATE)\n                    while (remaining > 0) {\n                        val chunk = minOf(remaining, silence.size.toLong()).toInt()\n                        if (!enqueueWrite(target, silence, chunk)) return\n                        recordedFrames += chunk\n                        remaining -= chunk\n                    }\n                }\n            }\n        }\n        val copy = samples.copyOf(count)\n        if (enqueueWrite(target, copy, copy.size)) recordedFrames += count // [48v32] 入队成功才算录到', '        var skip = 0 // [48v33] 负缺口（重叠）要裁掉的帧数\n        if (songStartMs < 0) {\n            songStartMs = songMs\n        } else {\n            // [48v32] 后台话筒停、歌曲继续走：回来时按缺口补静音，干声不与伴奏错位\n            val gapMs = songMs - (songStartMs + recordedMs)\n            val gapFrames = (songMs - songStartMs) * MicEngine.SAMPLE_RATE / 1000 - recordedFrames // [48v33] 帧级缺口\n            when {\n                gapMs > 900_000L || gapMs < -2_000L -> {\n                    broken = true\n                    return\n                }\n                gapFrames > 480 -> { // [48v33] 阈值由 750ms 降到 10ms，按帧补静音\n                    var remaining = gapFrames\n                    val silence = ShortArray(MicEngine.SAMPLE_RATE)\n                    while (remaining > 0) {\n                        val chunk = minOf(remaining, silence.size.toLong()).toInt()\n                        if (!enqueueWrite(target, silence, chunk)) return\n                        recordedFrames += chunk\n                        remaining -= chunk\n                    }\n                }\n                gapFrames < -480 -> skip = minOf(count.toLong(), -gapFrames).toInt() // [48v33] 重叠部分裁掉，不重复录\n            }\n        }\n        if (skip >= count) return // [48v33] 整段都在已录范围内\n        val copy = samples.copyOfRange(skip, count)\n        if (enqueueWrite(target, copy, copy.size)) recordedFrames += copy.size // [48v32] 入队成功才算录到'), ('                } catch (error: Throwable) {\n                    if (!writeFailed) AppLog.w("Karaoke", "录音写入失败：" + error.message)\n                    writeFailed = true\n                    recording = false\n                }', '                } catch (error: Throwable) {\n                    if (!writeFailed) AppLog.w("Karaoke", "录音写入失败：" + error.message)\n                    if (!writeFailed) onWriteFailed?.invoke() // [48v33]\n                    writeFailed = true\n                    recording = false\n                }'), ('        } catch (error: RejectedExecutionException) {\n            if (!writeFailed) AppLog.w("Karaoke", "录音编码跟不上，队列已满")\n            writeFailed = true\n            recording = false\n            false\n        }', '        } catch (error: RejectedExecutionException) {\n            if (!writeFailed) AppLog.w("Karaoke", "录音编码跟不上，队列已满")\n            if (!writeFailed) onWriteFailed?.invoke() // [48v33]\n            writeFailed = true\n            recording = false\n            false\n        }'), ('        val ok = if (writeFailed) { // [48v32] 已写失败：只 abort 不再 finish\n            withContext(Dispatchers.IO) { runCatching { encoder.submit { target.abort() }.get(5, TimeUnit.SECONDS) } }', '        val ok = if (writeFailed) { // [48v32] 已写失败：只 abort 不再 finish\n            encoder.queue.clear() // [48v33] 先清积压，abort 不排在写任务后等超时\n            withContext(Dispatchers.IO) { runCatching { encoder.submit { target.abort() }.get(5, TimeUnit.SECONDS) } }')], 'app/src/main/java/com/github/mytv/music/ui/AppNavigation.kt': [('    val karaokeVisible = karaokeStage.stage && state.current != null', '    val karaokeVisible = karaokeStage.stage && state.current != null\n    val singRequestGeneration = remember { longArrayOf(0L) } // [48v33] singNow 回调代次，过期不开页'), ('            com.github.mytv.music.ui.karaoke.KaraokeUi.singSong = { song ->\n                // [48v32] 切歌成功才开 K 歌页：异步切歌失败不开页、不留潜伏 stage\n                actions.singNow(song) { ok ->\n                    if (ok) com.github.mytv.music.ui.karaoke.KaraokeUi.openStage()\n                }\n            }', '            com.github.mytv.music.ui.karaoke.KaraokeUi.singSong = { song ->\n                // [48v32] 切歌成功才开 K 歌页：异步切歌失败不开页、不留潜伏 stage\n                // [48v33] 回调带歌身份+代次：只认最新一次请求且身份对上的成功，过期回调不开页\n                val request = ++singRequestGeneration[0]\n                actions.singNow(song) { ok, songKey, generation ->\n                    if (ok && songKey == song.key && request == singRequestGeneration[0] && generation > 0L) {\n                        com.github.mytv.music.ui.karaoke.KaraokeUi.openStage()\n                    }\n                }\n            }')], 'app/src/main/java/com/github/mytv/music/ui/AppUi.kt': [('    fun singNow(song: Song, onResult: (Boolean) -> Unit = {}) = model.singNow(song, onResult) // [48v32]', '    fun singNow(song: Song, onResult: (Boolean, String, Long) -> Unit = {}) = model.singNow(song, onResult) // [48v32][48v33] 回调带身份代次')], 'app/src/main/java/com/github/mytv/music/ui/MusicViewModel.kt': [('    private val playNextMutex = Mutex()\n', '    private val playNextMutex = Mutex()\n\n    /** [48v33] singNow 请求代次：过期请求的回调不许开 K 歌页，失败回滚也不许盖新请求。 */\n    private var singGeneration = 0L\n'), ('    fun singNow(song: Song, onResult: (Boolean) -> Unit = {}) { // [48v32] 结果回调：成功才开 K 歌页\n        if (base.value.current?.key == song.key) {\n            ensurePlaying()\n            onResult(true)\n            return\n        }\n        val track = canonicalForSong(song)\n        viewModelScope.launch {\n            playNextMutex.withLock {\n                try {\n                    val player = awaitController()\n                    restoreJob?.await()\n                    if (player == null || controller !== player || !player.isCommandAvailable(Player.COMMAND_CHANGE_MEDIA_ITEMS)) {\n                        message("播放器尚未就绪，请稍后再试")\n                        onResult(false)\n                        return@withLock\n                    }\n                    val state = base.value\n                    if (state.queue.isEmpty() && player.mediaItemCount == 0) {\n                        val generation = beginPlaybackStart()\n                        onResult(startTrack(track, listOf(track), null, openPlayer = false, origin = null, emptyQueueId = state.queueId, generation = generation))\n                        return@withLock\n                    }\n                    val keys = track.sources.map { it.song.key }.toSet() + song.key\n                    val sleeping = dormant\n                    if (sleeping != null && player.mediaItemCount == 0) {\n                        // 从磁盘接上的队列还没装进播放器：先装队列再跳，装队列那一下会把位置盖回原来那首。\n                        // 改成插进休眠队列，按恢复的路子先解析这一首、一次装好\n                        val existing = sleeping.songs.indexOfFirst { it.key in keys }\n                        val at = if (existing >= 0) existing else sleeping.index + 1\n                        if (existing < 0) {\n                            val tracks = (state.canonicalQueue.takeIf { state.queue === sleeping.songs && it.size == sleeping.songs.size }\n                                ?: sleeping.songs.map(::canonicalForSong)).toMutableList().apply { add(at, track) }\n                            val songs = sleeping.songs.toMutableList().apply { add(at, preferredSong(track)) }\n                            dormant = sleeping.copy(songs = songs)\n                            base.update { it.copy(queue = songs, canonicalQueue = tracks) }\n                        }\n                        val job = launchResume(at, 0L)\n                        watchResume(job)\n                        onResult(\n                            try {\n                                job.await()\n                            } catch (error: CancellationException) {\n                                throw error\n                            } catch (_: Exception) {\n                                false\n                            },\n                        )\n                        return@withLock\n                    }\n                    // 马上就切过去，不报「已安排下一首播放」\n                    if (!editPlayNext(player, listOf(track), announce = false)) {\n                        onResult(false)\n                        return@withLock\n                    }\n                    // 刚插进去时控制器缓存的可用命令里还没有「下一首」，seekToNextMediaItem 会被静默丢掉；按下标跳\n                    val target = base.value.queue.indexOfFirst { it.key in keys }\n                    if (target < 0) {\n                        onResult(false)\n                        return@withLock\n                    }\n                    state.current?.let { PlayReportHub.userAction(it.source, PlayEndReason.ChangeQueue) }\n                    player.seekTo(target, 0)\n                    player.play()\n                    onResult(true)\n                } catch (error: CancellationException) {\n                    onResult(false)\n                    throw error\n                } catch (_: Exception) {\n                    message("切歌失败，请稍后再试")\n                    onResult(false)\n                }\n            }\n        }\n    }\n\n', '    fun singNow(song: Song, onResult: (Boolean, String, Long) -> Unit = {}) { // [48v32][48v33] 回调带歌身份+请求代次\n        val generation = ++singGeneration\n        val track = canonicalForSong(song)\n        val keys = track.sources.map { it.song.key }.toSet() + song.key\n        fun deliver(ok: Boolean) {\n            // [48v33] 只有最新请求能回调；过期请求静默，免得旧成功把页开到新歌上\n            if (generation == singGeneration) onResult(ok, song.key, generation)\n        }\n        viewModelScope.launch {\n            playNextMutex.withLock {\n                // [48v33] 失败回滚快照：队列/休眠/当前歌/播放器条目与位置，动过才回滚\n                val snapshotState = base.value\n                val snapshotDormant = dormant\n                val snapshotPlayer = controller\n                val snapshotItems = snapshotPlayer?.let { player ->\n                    (0 until player.mediaItemCount).map { player.getMediaItemAt(it) }\n                }.orEmpty()\n                val snapshotIndex = snapshotPlayer?.currentMediaItemIndex ?: 0\n                val snapshotPosition = snapshotPlayer?.currentPosition ?: 0L\n                val snapshotPlayWhenReady = snapshotPlayer?.playWhenReady ?: false\n                var mutated = false\n                fun rollback() {\n                    if (!mutated || generation != singGeneration) return // [48v33]\n                    dormant = snapshotDormant\n                    base.update {\n                        it.copy(\n                            queue = snapshotState.queue,\n                            canonicalQueue = snapshotState.canonicalQueue,\n                            current = snapshotState.current,\n                            currentTrack = snapshotState.currentTrack,\n                            currentSource = snapshotState.currentSource,\n                            queueId = snapshotState.queueId,\n                        )\n                    }\n                    val player = controller ?: return\n                    val nowIds = (0 until player.mediaItemCount).map { player.getMediaItemAt(it).mediaId }\n                    if (nowIds == snapshotItems.map { it.mediaId } && player.currentMediaItemIndex == snapshotIndex) return\n                    if (snapshotItems.isEmpty()) {\n                        player.clearMediaItems()\n                        player.stop()\n                    } else {\n                        player.setMediaItems(snapshotItems, snapshotIndex.coerceIn(snapshotItems.indices), snapshotPosition)\n                        player.prepare()\n                        if (snapshotPlayWhenReady) player.play() else player.pause()\n                    }\n                }\n                suspend fun awaitTarget(player: MediaController): Boolean {\n                    // [48v33] 成功=播放器当前条目真是目标歌（任一音源 key），不是命令发出去就算；\n                    // 休眠恢复跳到替代歌、切歌被顶掉、出错自动跳下一首，都在这里判失败\n                    repeat(60) {\n                        if (generation != singGeneration) return false\n                        if (controller === player && player.currentMediaItem?.mediaId in keys) return true\n                        delay(50)\n                    }\n                    return controller === player && player.currentMediaItem?.mediaId in keys\n                }\n                try {\n                    if (base.value.current?.key in keys) {\n                        mutated = dormant != null || (controller?.mediaItemCount ?: 0) == 0\n                        ensurePlaying()\n                        val player = awaitController()\n                        if (player != null && awaitTarget(player)) {\n                            deliver(true)\n                        } else {\n                            rollback()\n                            message("切歌失败，请稍后再试")\n                            deliver(false)\n                        }\n                        return@withLock\n                    }\n                    val player = awaitController()\n                    restoreJob?.await()\n                    if (player == null || controller !== player || !player.isCommandAvailable(Player.COMMAND_CHANGE_MEDIA_ITEMS)) {\n                        message("播放器尚未就绪，请稍后再试")\n                        deliver(false)\n                        return@withLock\n                    }\n                    val state = base.value\n                    if (state.queue.isEmpty() && player.mediaItemCount == 0) {\n                        mutated = true\n                        val startGeneration = beginPlaybackStart()\n                        val started = startTrack(track, listOf(track), null, openPlayer = false, origin = null, emptyQueueId = state.queueId, generation = startGeneration)\n                        if (started && awaitTarget(player)) {\n                            deliver(true)\n                        } else {\n                            rollback()\n                            deliver(false)\n                        }\n                        return@withLock\n                    }\n                    val sleeping = dormant\n                    if (sleeping != null && player.mediaItemCount == 0) {\n                        // 从磁盘接上的队列还没装进播放器：先装队列再跳，装队列那一下会把位置盖回原来那首。\n                        // 改成插进休眠队列，按恢复的路子先解析这一首、一次装好\n                        mutated = true\n                        val existing = sleeping.songs.indexOfFirst { it.key in keys }\n                        val at = if (existing >= 0) existing else sleeping.index + 1\n                        if (existing < 0) {\n                            val tracks = (state.canonicalQueue.takeIf { state.queue === sleeping.songs && it.size == sleeping.songs.size }\n                                ?: sleeping.songs.map(::canonicalForSong)).toMutableList().apply { add(at, track) }\n                            val songs = sleeping.songs.toMutableList().apply { add(at, preferredSong(track)) }\n                            dormant = sleeping.copy(songs = songs)\n                            base.update { it.copy(queue = songs, canonicalQueue = tracks) }\n                        }\n                        val job = launchResume(at, 0L)\n                        val resumed = try {\n                            job.await()\n                        } catch (error: CancellationException) {\n                            throw error\n                        } catch (_: Exception) {\n                            false\n                        }\n                        // [48v33] 恢复成功还要核对落点：解析不出目标会跳到替代歌，那不算切到这首\n                        if (resumed && awaitTarget(player)) {\n                            deliver(true)\n                        } else {\n                            rollback()\n                            message("切歌失败，请稍后再试")\n                            deliver(false)\n                        }\n                        return@withLock\n                    }\n                    // 马上就切过去，不报「已安排下一首播放」\n                    mutated = true\n                    if (!editPlayNext(player, listOf(track), announce = false)) {\n                        rollback()\n                        deliver(false)\n                        return@withLock\n                    }\n                    // 刚插进去时控制器缓存的可用命令里还没有「下一首」，seekToNextMediaItem 会被静默丢掉；按下标跳\n                    val target = base.value.queue.indexOfFirst { it.key in keys }\n                    if (target < 0) {\n                        rollback()\n                        deliver(false)\n                        return@withLock\n                    }\n                    state.current?.let { PlayReportHub.userAction(it.source, PlayEndReason.ChangeQueue) }\n                    player.seekTo(target, 0)\n                    player.play()\n                    if (awaitTarget(player)) {\n                        deliver(true)\n                    } else {\n                        rollback() // [48v33] 没切到目标歌：队列快照回滚，不留插队/移位\n                        message("切歌失败，请稍后再试")\n                        deliver(false)\n                    }\n                } catch (error: CancellationException) {\n                    rollback()\n                    deliver(false)\n                    throw error\n                } catch (_: Exception) {\n                    rollback()\n                    message("切歌失败，请稍后再试")\n                    deliver(false)\n                }\n            }\n        }\n    }\n\n')], 'app/src/main/java/com/github/mytv/music/ui/karaoke/InstrumentalPicker.kt': [('    val inUse = picker.chosen == null && current && state == SourceState.Ready &&\n        karaoke.active == AccompanimentSource.Instrumental', '    val inUse = karaoke.enabled && picker.chosen == null && current && state == SourceState.Ready &&\n        karaoke.active == AccompanimentSource.Instrumental // [48v33] 关伴唱不打勾假报正在用'), ('                ResultRow(\n                    candidate = candidate,\n                    picker = picker,', '                ResultRow(\n                    candidate = candidate,\n                    picker = picker,\n                    inUse = karaoke.enabled && karaoke.mediaId == song.key &&\n                        karaoke.active == AccompanimentSource.Instrumental, // [48v33]'), ('private fun ResultRow(candidate: Song, picker: PickerState, index: Int, count: Int, modifier: Modifier = Modifier) {', 'private fun ResultRow(candidate: Song, picker: PickerState, inUse: Boolean, index: Int, count: Int, modifier: Modifier = Modifier) { // [48v33]'), ('    val chosen = picker.chosen == candidate.key && !busy', '    val chosen = inUse && picker.chosen == candidate.key && !busy // [48v33] 关伴唱/没在用平台版不打勾')], 'app/src/main/java/com/github/mytv/music/ui/karaoke/KaraokeScreen.kt': [('import com.github.mytv.music.data.Song', 'import com.github.mytv.music.data.LYRIC_OFFSET_LIMIT_MS // [48v33]\nimport com.github.mytv.music.data.Song'), ('    // [48v32] 歌词偏移与播放页共用 LyricMemory 一份存储；旧 KaraokePrefs 值只做一次迁移\n    LaunchedEffect(session) {\n        session.onLyricOffsetChanged = { ms ->\n            actions.rememberLyric(song.key) { it.copy(offsetMs = ms.toLong()) }\n        }\n        val initial = session.lyricOffset\n        val stored = actions.lyricMemory(song.key)?.offsetMs\n        if (session.lyricOffset == initial) {\n            if (stored != null) {\n                session.applyLyricOffset(stored.coerceIn(-30_000L, 30_000L).toInt())\n            } else if (initial != 0) {\n                actions.rememberLyric(song.key) { it.copy(offsetMs = initial.toLong()) }\n            }\n        }\n    }', '    // [48v32][48v33] 歌词偏移与播放页共用 LyricMemory 一份存储；旧 KaraokePrefs 值只做一次迁移后清旧键\n    LaunchedEffect(session) {\n        session.onLyricOffsetChanged = { ms ->\n            actions.rememberLyric(song.key) { it.copy(offsetMs = ms.toLong(), offsetSet = true) } // [48v33]\n        }\n        val initial = session.lyricOffset\n        val entry = actions.lyricMemory(song.key)\n        // [48v33] 显式设置判断：默认 0（无 offsetSet）不挡迁移；旧版已写的非 0 视为已设置；\n        // 显式设的 0 带 offsetSet，不再被旧键覆盖复活\n        val stored = entry?.takeIf { it.offsetSet || it.offsetMs != 0L }?.offsetMs\n        if (session.lyricOffset == initial) {\n            if (stored != null) {\n                session.applyLyricOffset(stored.coerceIn(-LYRIC_OFFSET_LIMIT_MS, LYRIC_OFFSET_LIMIT_MS).toInt())\n            } else if (initial != 0) {\n                val migrated = initial.toLong().coerceIn(-LYRIC_OFFSET_LIMIT_MS, LYRIC_OFFSET_LIMIT_MS)\n                session.applyLyricOffset(migrated.toInt()) // [48v33] 迁移值同样按统一范围钳制\n                actions.rememberLyric(song.key) { it.copy(offsetMs = migrated, offsetSet = true) } // [48v33]\n            }\n        }\n        // [48v33] 判定/迁移完清旧键：下次进页 session 不再从旧键复活旧偏移\n        KaraokePrefs.clearLyricOffsetMs(song.key)\n    }'), ('    val guideOff = prefs.speakerGuideOff && route == OutputRoute.Speaker && session.micOn &&\n        karaoke.vocalPercent < Karaoke.PRESET_ORIGINAL // [48v32]', '    // [48v32][48v33] 看有效档位：direct 原唱是用户明选不覆盖、已是伴奏档不假报；\n    // 无歌词/无自己句子时覆盖不生效，不提示\n    val guideOff = prefs.speakerGuideOff && route == OutputRoute.Speaker && session.micOn && karaoke.enabled &&\n        karaoke.effectivePercent in 1 until Karaoke.PRESET_ORIGINAL &&\n        session.lines.any { it.own }'), ('import androidx.lifecycle.compose.LifecycleStartEffect', 'import androidx.lifecycle.compose.LifecycleStartEffect\nimport androidx.lifecycle.compose.LocalLifecycleOwner // [48v33]'), ('    val song = state.current\n    if (song == null) {\n        LaunchedEffect(Unit) { Karaoke.setStage(false) }\n        return\n    }', '    val song = state.current\n    val snackbar = LocalAppSnackbar.current\n    if (song == null || song.isLive) { // [48v33] 切到直播自动退出 K 歌页，直播不进 K 歌\n        LaunchedEffect(song?.key) {\n            Karaoke.setStage(false)\n            if (song?.isLive == true) snackbar.showSnackbar("直播不能 K 歌，已退出")\n        }\n        return\n    }'), ('    val window = LocalAppWindow.current\n    val snackbar = LocalAppSnackbar.current\n    val scope = rememberCoroutineScope()', '    val window = LocalAppWindow.current\n    val scope = rememberCoroutineScope()'), ('    val micFailed by mic.failed.collectAsState() // [48v32] 话筒采集死了明说并复位 micOn\n    LaunchedEffect(micFailed) {\n        if (micFailed) {\n            session.micOn = false\n            snackbar.showSnackbar("话筒采集中断，打分、录音和耳返已停")\n        }\n    }', '    val micFailed by mic.failed.collectAsState() // [48v32] 话筒采集死了明说并复位 micOn\n    val wantMicNow by rememberUpdatedState(wantMic) // [48v33]\n    val lifecycleOwner = LocalLifecycleOwner.current // [48v33]\n    LaunchedEffect(micFailed, session) {\n        if (!micFailed) return@LaunchedEffect\n        session.micOn = false\n        // [48v33] 重启被旧线程挡/采集中断先自动重试，成了不打扰，仍不行才明确报失败\n        repeat(3) {\n            delay(600)\n            if (!wantMicNow || session.micOn) return@LaunchedEffect\n            if (!lifecycleOwner.lifecycle.currentState.isAtLeast(Lifecycle.State.STARTED)) return@LaunchedEffect\n            if (withContext(Dispatchers.IO) { mic.start() }) {\n                session.micOn = true\n                return@LaunchedEffect\n            }\n        }\n        if (wantMicNow) snackbar.showSnackbar("话筒采集中断，打分、录音和耳返已停")\n    }'), ('    LaunchedEffect(session, audio.recordOn, session.micOn) {\n        if (audio.recordOn && session.micOn && !audio.startRecorder()) {\n            audio.recordOn = false\n            snackbar.showSnackbar("录音打不开")\n        }\n    }', '    LaunchedEffect(session, audio.recordOn, session.micOn) {\n        if (audio.recordOn && session.micOn && !audio.startRecorder()) {\n            audio.recordOn = false\n            snackbar.showSnackbar("录音打不开")\n        }\n    }\n    LaunchedEffect(audio.recordFailureCount) { // [48v33] 录音写失败明说，开关已由 StageAudio 复位\n        if (audio.recordFailureCount > 0) snackbar.showSnackbar("录音写入失败，这条没存上")\n    }')], 'app/src/main/java/com/github/mytv/music/ui/karaoke/KaraokeSession.kt': [('import com.github.mytv.music.playback.karaoke.AccompanimentSource', 'import com.github.mytv.music.data.LYRIC_OFFSET_LIMIT_MS // [48v33]\nimport com.github.mytv.music.playback.karaoke.AccompanimentSource'), ('    fun applyLyricOffset(ms: Int) {\n        lyricOffset = ms\n    }\n\n    fun changeLyricOffset(ms: Int) {\n        lyricOffset = ms\n        onLyricOffsetChanged?.invoke(ms)\n    }', '    fun applyLyricOffset(ms: Int) {\n        lyricOffset = ms.coerceIn(-LYRIC_OFFSET_LIMIT_MS.toInt(), LYRIC_OFFSET_LIMIT_MS.toInt()) // [48v33] 统一范围\n    }\n\n    fun changeLyricOffset(ms: Int) {\n        val value = ms.coerceIn(-LYRIC_OFFSET_LIMIT_MS.toInt(), LYRIC_OFFSET_LIMIT_MS.toInt()) // [48v33]\n        lyricOffset = value\n        onLyricOffsetChanged?.invoke(value)\n    }'), ('    /** [48v32] Scorer 重建后把分数刷回界面状态，不动结算/结尾标记。 */\n    fun refreshScores() {\n        val current = scorer\n        scores = current?.scores?.toList().orEmpty()\n        total = current?.total\n        summary = if (scores.isEmpty()) {\n            null\n        } else {\n            ScoreSummary(\n                pitch = (scores.map { it.pitch }.average() * 100).roundToInt(),\n                rhythm = (scores.map { it.rhythm }.average() * 100).roundToInt(),\n                completeness = (scores.map { it.completeness }.average() * 100).roundToInt(),\n            )\n        }\n    }', '    /** [48v32][48v33] Scorer 重建后把分数刷回界面状态，不动结算/结尾标记；分项分母与总分统一整首。 */\n    fun refreshScores() {\n        val current = scorer\n        scores = current?.scores?.toList().orEmpty()\n        total = current?.total\n        // [48v33] 分母含未唱句子（与 onScored/Scorer.total 一致），不再只平均已打分句\n        val denominator = (current?.scoreableLines ?: 0).coerceAtLeast(scores.size).coerceAtLeast(1)\n        summary = if (scores.isEmpty()) {\n            null\n        } else {\n            ScoreSummary(\n                pitch = (scores.sumOf { it.pitch.toDouble() } / denominator * 100).roundToInt(),\n                rhythm = (scores.sumOf { it.rhythm.toDouble() } / denominator * 100).roundToInt(),\n                completeness = (scores.sumOf { it.completeness.toDouble() } / denominator * 100).roundToInt(),\n            )\n        }\n    }'), ('    fun restart(fromMs: Long = 0) {\n        scorer?.reset(fromMs)\n        trail.clear()\n        val scorer = scorer\n        scores = scorer?.scores?.toList().orEmpty()\n        total = scorer?.total\n        if (scores.isEmpty()) summary = null\n        judge = null', '    fun restart(fromMs: Long = 0) {\n        scorer?.reset(fromMs)\n        retiredScorer?.reset(fromMs) // [48v33] 重唱同步清退场 Scorer，防重建时 inheritFrom 把旧分带回来\n        trail.clear()\n        refreshScores() // [48v33] 分项按整首分母重算，不留重唱前的汇总\n        judge = null')], 'app/src/main/java/com/github/mytv/music/ui/karaoke/StageAudio.kt': [('    var recordOn by mutableStateOf(false)', '    var recordOn by mutableStateOf(false)\n    var recordFailureCount by mutableIntStateOf(0) // [48v33] 录音写失败次数，界面监听弹提示'), ('        recorder = created\n        return true', '        created.onWriteFailed = { // [48v33] 写失败提示并复位开关，不再亮着录音却没在录\n            if (recorder === created) recordOn = false\n            recordFailureCount++\n        }\n        recorder = created\n        return true')], 'app/src/main/java/com/github/mytv/music/ui/karaoke/TuneSheet.kt': [('                    value = sourceName(karaoke.active),', '                    value = sourceName(karaoke.active, karaoke.enabled), // [48v33]'), ('private fun sourceName(active: AccompanimentSource?): String = when (active) {', 'private fun sourceName(active: AccompanimentSource?, enabled: Boolean): String = if (!enabled) "未开启" else when (active) { // [48v33] 关伴唱不报正在用的来源'), ('private const val LYRIC_RANGE_MS = 5_000', 'private const val LYRIC_RANGE_MS = 30_000 // [48v33] 与播放页统一 ±30 秒（LYRIC_OFFSET_LIMIT_MS），防 ±5s 钳制跳变')], 'app/src/main/java/com/github/mytv/music/ui/karaoke/TvKaraoke.kt': [('                    ListRow(\n                        title = current.title,', '                    ListRow(\n                        title = current.title,\n                        container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v33] 电视面板内行高一档，与面板底拉开边界'), ('                ListRow(\n                    title = song.title,', '                ListRow(\n                    title = song.title,\n                    container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v33] 电视面板内行高一档')], 'app/src/main/java/com/github/mytv/music/ui/player/PlayerScreen.kt': [('import com.github.mytv.music.data.LyricsBackgroundMode', 'import com.github.mytv.music.data.LYRIC_OFFSET_LIMIT_MS // [48v33]\nimport com.github.mytv.music.data.LyricsBackgroundMode'), ('        lyricOffsetState.value = if (song.key.isBlank()) 0L else actions.lyricMemory(song.key)?.offsetMs ?: 0L', '        lyricOffsetState.value = if (song.key.isBlank()) 0L else // [48v33] 读回也按统一范围钳制\n            (actions.lyricMemory(song.key)?.offsetMs ?: 0L).coerceIn(-LYRIC_OFFSET_LIMIT_MS, LYRIC_OFFSET_LIMIT_MS)'), ('                    if (song.key == key) lyricOffsetState.value = next\n                    actions.rememberLyric(key) { it.copy(offsetMs = next) }', '                    if (song.key == key) lyricOffsetState.value = next\n                    actions.rememberLyric(key) { it.copy(offsetMs = next, offsetSet = true) } // [48v33] 显式设置'), ('                lyricOffsetState.value = next\n                actions.rememberLyric(key) { it.copy(offsetMs = next) }', '                lyricOffsetState.value = next\n                actions.rememberLyric(key) { it.copy(offsetMs = next, offsetSet = true) } // [48v33] 显式设置'), ('/** 偏移最多调到 ±30 秒，再大基本不是时间轴对不上，而是歌词本来就不对。 */\nprivate const val LYRIC_OFFSET_LIMIT_MS = 30_000L', '// [48v33] 偏移上限统一用 data.LYRIC_OFFSET_LIMIT_MS（±30 秒），与 K 歌页一致，不再各定一份')], 'app/src/main/java/com/github/mytv/music/ui/player/TvPlayer.kt': [('                // 伴唱开着时 primaryContainer 底，和定时、收藏一个规则\n                val vocal by com.github.mytv.music.playback.karaoke.Karaoke.state.collectAsState()\n                DockAction(\n                    Icons.Filled.Mic,\n                    if (vocal.enabled) "伴唱：人声 ${vocal.vocalPercent}%" else "伴唱",\n                    com.github.mytv.music.ui.karaoke.KaraokeUi::openSheet,\n                    vocal.enabled,\n                    state = if (vocal.enabled) "已开启" else "未开启",\n                )', '                // 伴唱开着时 primaryContainer 底，和定时、收藏一个规则\n                if (!song.isLive) { // [48v33] 直播不给伴唱入口，与手机端/单曲菜单口径一致\n                    val vocal by com.github.mytv.music.playback.karaoke.Karaoke.state.collectAsState()\n                    DockAction(\n                        Icons.Filled.Mic,\n                        if (vocal.enabled) "伴唱：人声 ${vocal.vocalPercent}%" else "伴唱",\n                        com.github.mytv.music.ui.karaoke.KaraokeUi::openSheet,\n                        vocal.enabled,\n                        state = if (vocal.enabled) "已开启" else "未开启",\n                    )\n                }')]})
VERIFY = {'app/src/main/java/com/github/mytv/music/data/AppStore.kt': ['[48v33]', 'val offsetSet: Boolean = false', 'const val LYRIC_OFFSET_LIMIT_MS = 30_000L'], 'app/src/main/java/com/github/mytv/music/playback/CrossfadeController.kt': ['[48v33]', 'stopTail(active, "K歌中")', 'val userSpeed: Float', 'restoreSpeed', 'fade.userSpeed * AutomixPlanner.tempoAt'], 'app/src/main/java/com/github/mytv/music/playback/VocalMixAudioProcessor.kt': ['resetLiveDetection()', 'liveMediaId', 'liveReported'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/Karaoke.kt': ['active: AccompanimentSource? = null', 'fun reportLive(source: Int, ok: Boolean, mediaId: String?)', 'fun slotMediaId(source: Int)'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/KaraokePrefs.kt': ['[48v33]', 'fun clearLyricOffsetMs(mediaId: String)'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/KaraokeSources.kt': ['limitedParallelism(1)', 'cacheDeleting = true', 'workAlive(generation)', 'ensureWork(generation)', 'previous?.cancelAndJoin()', 'searchGeneration++', '[48v33]', 'engineJobLock', 'CoroutineStart.LAZY', 'mutableEngine.value = EngineState.Failed(error.message ?: "分离组件已损坏")'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/MicEngine.kt': ['话筒旧采集线程未退出，重启被挡', 'mutableFailed.value = true; return false } // [48v33]', 'if (!running || gen != generation) break // [48v33]'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/SeparationEngine.kt': ['[48v33]', 'sessionLock.writeLock().lock()', 'private fun runtimeTrusted(dir: File, runtime: File): Boolean {', 'ORT_VERSION + "|" + abi() + "|" + sha', 'if (!runtimeTrusted(dir, runtime)) return null // [48v33]', '运行时校验失败，请重新下载分离组件'], 'app/src/main/java/com/github/mytv/music/playback/karaoke/Takes.kt': ['var onWriteFailed: (() -> Unit)? = null // [48v33]', 'val gapFrames = (songMs - songStartMs) * MicEngine.SAMPLE_RATE / 1000 - recordedFrames // [48v33]', 'gapFrames > 480 -> { // [48v33]', 'gapFrames < -480 -> skip = minOf(count.toLong(), -gapFrames).toInt() // [48v33]', 'val copy = samples.copyOfRange(skip, count)', 'encoder.queue.clear() // [48v33]'], 'app/src/main/java/com/github/mytv/music/ui/AppNavigation.kt': ['singRequestGeneration', 'songKey == song.key'], 'app/src/main/java/com/github/mytv/music/ui/AppUi.kt': ['(Boolean, String, Long)'], 'app/src/main/java/com/github/mytv/music/ui/MusicViewModel.kt': ['awaitTarget(player)', 'fun rollback()', 'onResult(ok, song.key, generation)'], 'app/src/main/java/com/github/mytv/music/ui/karaoke/InstrumentalPicker.kt': ['karaoke.enabled && picker.chosen == null', 'inUse && picker.chosen'], 'app/src/main/java/com/github/mytv/music/ui/karaoke/KaraokeScreen.kt': ['[48v33]', 'karaoke.effectivePercent in 1 until Karaoke.PRESET_ORIGINAL', 'session.lines.any { it.own }', 'offsetSet = true', 'KaraokePrefs.clearLyricOffsetMs(song.key)', 'import androidx.lifecycle.compose.LocalLifecycleOwner // [48v33]', 'if (song == null || song.isLive) { // [48v33]', '直播不能 K 歌，已退出', 'LaunchedEffect(micFailed, session) {', 'withContext(Dispatchers.IO) { mic.start() }', 'LaunchedEffect(audio.recordFailureCount) { // [48v33]'], 'app/src/main/java/com/github/mytv/music/ui/karaoke/KaraokeSession.kt': ['[48v33]', 'retiredScorer?.reset(fromMs)', 'current?.scoreableLines'], 'app/src/main/java/com/github/mytv/music/ui/karaoke/StageAudio.kt': ['var recordFailureCount by mutableIntStateOf(0) // [48v33]', 'created.onWriteFailed = { // [48v33]', 'if (recorder === created) recordOn = false'], 'app/src/main/java/com/github/mytv/music/ui/karaoke/TuneSheet.kt': ['sourceName(karaoke.active, karaoke.enabled)', '[48v33]', 'private const val LYRIC_RANGE_MS = 30_000'], 'app/src/main/java/com/github/mytv/music/ui/karaoke/TvKaraoke.kt': ['container = MaterialTheme.colorScheme.surfaceContainerHigh, // [48v33]'], 'app/src/main/java/com/github/mytv/music/ui/player/PlayerScreen.kt': ['[48v33]', 'import com.github.mytv.music.data.LYRIC_OFFSET_LIMIT_MS', 'offsetSet = true'], 'app/src/main/java/com/github/mytv/music/ui/player/TvPlayer.kt': ['if (!song.isLive) { // [48v33]']}
for rel, pairs in PATCHES.items():
    p = pathlib.Path(rel)
    if not p.exists(): die(rel + " 不存在")
    s = p.read_text(encoding="utf-8")
    if "[48v33]" in s:
        for v in VERIFY.get(rel, []):
            if v not in s: die(rel + " 已有 v33 标记但关键行缺失：" + v[:60])
        print("[48v33] " + rel + " 已修，跳过")
        continue
    for old, new in pairs:
        if s.count(old) != 1: die(rel + " 锚点出现次数 != 1：" + old[:60])
        s = s.replace(old, new)
    for v in VERIFY.get(rel, []):
        if v not in s: die(rel + " 补丁后关键行缺失：" + v[:60])
    p.write_text(s, encoding="utf-8")
    print("[48v33] " + rel + " 已修")
print("[48v33] 补丁完成")
PYEOF48V33


# ============ 9i. [48v34] K歌构建红修 ============
info "== 9i. [48v34] K歌构建红修 =="
python3 - <<'PYEOF48V34'
import pathlib, sys
from collections import OrderedDict
def die(msg):
    print("[48v34] ERROR " + msg, file=sys.stderr); sys.exit(1)
PATCHES = OrderedDict({'app/src/main/java/com/github/mytv/music/playback/karaoke/KaraokeSources.kt': [('import kotlinx.coroutines.limitedParallelism // [48v33]', 'import kotlinx.coroutines.asCoroutineDispatcher // [48v34]'), ('import java.security.MessageDigest', 'import java.security.MessageDigest\nimport java.util.concurrent.Executors // [48v34]'), ('    private val workScope = CoroutineScope(SupervisorJob() + Dispatchers.IO.limitedParallelism(1))', '    // [48v34] v33 的 limitedParallelism(1) 在此 coroutines 版本未解析，改单线程执行器串行（与 LocalLibrary.kt 的 scanDispatcher 同款写法）；串行语义不变\n    private val workScope = CoroutineScope(SupervisorJob() + Executors.newSingleThreadExecutor { Thread(it, "karaoke-sources") }.asCoroutineDispatcher())')], 'app/src/main/java/com/github/mytv/music/ui/AppUi.kt': [('    fun singNow(song: Song, onResult: (Boolean, String, Long) -> Unit = {}) = model.singNow(song, onResult) // [48v32][48v33] 回调带身份代次', '    fun singNow(song: Song, onResult: (Boolean, String, Long) -> Unit = { _, _, _ -> }) = model.singNow(song, onResult) // [48v32][48v33][48v34] 默认回调须显式三参（{} 在默认值处推断为 () -> Unit，CI 报类型不匹配）')], 'app/src/main/java/com/github/mytv/music/ui/MusicViewModel.kt': [('    fun singNow(song: Song, onResult: (Boolean, String, Long) -> Unit = {}) { // [48v32][48v33] 回调带歌身份+请求代次', '    fun singNow(song: Song, onResult: (Boolean, String, Long) -> Unit = { _, _, _ -> }) { // [48v32][48v33][48v34] 默认回调须显式三参（{} 在默认值处推断为 () -> Unit，CI 报类型不匹配）')], 'app/src/main/java/com/github/mytv/music/ui/player/WidePlayer.kt': [('    onOpenQueue: () -> Unit,\n    onOpenSheet: () -> Unit,\n    coverSpace: Boolean = true,\n) {', '    onOpenQueue: () -> Unit,\n    onOpenSheet: () -> Unit,\n    coverSpace: Boolean = true,\n    song: Song, // [48v34] FocusDock 内用 song.isLive 判直播；v32 只加了行内引用、没加参数，CI 报 song 未解析\n) {'), ('FocusDock(playing, actions, idle, !lyricsMode, focusChrome, onLyricsMode, onOpenQueue, stage.onOpenSheet, coverSpace = column == null)', 'FocusDock(playing, actions, idle, !lyricsMode, focusChrome, onLyricsMode, onOpenQueue, stage.onOpenSheet, coverSpace = column == null, song = song) // [48v34]')]})
VERIFY = {'app/src/main/java/com/github/mytv/music/playback/karaoke/KaraokeSources.kt': ['import kotlinx.coroutines.asCoroutineDispatcher // [48v34]', 'import java.util.concurrent.Executors // [48v34]', 'Executors.newSingleThreadExecutor', '.asCoroutineDispatcher())', 'limitedParallelism(1)'], 'app/src/main/java/com/github/mytv/music/ui/AppUi.kt': ['= { _, _, _ -> }) = model.singNow'], 'app/src/main/java/com/github/mytv/music/ui/MusicViewModel.kt': ['= { _, _, _ -> }) { // [48v32][48v33][48v34]'], 'app/src/main/java/com/github/mytv/music/ui/player/WidePlayer.kt': ['song: Song, // [48v34]', 'song = song) // [48v34]']}
for rel, pairs in PATCHES.items():
    p = pathlib.Path(rel)
    if not p.exists(): die(rel + " 不存在")
    s = p.read_text(encoding="utf-8")
    if "[48v34]" in s:
        for v in VERIFY.get(rel, []):
            if v not in s: die(rel + " 已有 v34 标记但关键行缺失：" + v[:60])
        print("[48v34] " + rel + " 已修，跳过")
        continue
    for old, new in pairs:
        if s.count(old) != 1: die(rel + " 锚点出现次数 != 1：" + old[:60])
        s = s.replace(old, new)
    for v in VERIFY.get(rel, []):
        if v not in s: die(rel + " 补丁后关键行缺失：" + v[:60])
    p.write_text(s, encoding="utf-8")
    print("[48v34] " + rel + " 已修")
print("[48v34] 补丁完成")
PYEOF48V34

# ============ 9j. [48v35] 洛雪试听半截歌修 ============
info "== 9j. [48v35] 洛雪试听：stream() 标 preview + 洛雪分支复核标记 =="
python3 - <<'PYEOF48V35'
import pathlib, sys
def die(msg):
    print("[48v35] ERROR " + msg, file=sys.stderr); sys.exit(1)
def load(rel):
    p = pathlib.Path(rel)
    if not p.is_file(): die("目标文件缺失 " + rel)
    return p, p.read_text(encoding="utf-8")
def patch(rel, pairs, verify):
    p, s = load(rel)
    if "[48v35]" in s:
        for needle in verify:
            if needle not in s: die(rel + " 已有 v35 标记但关键行缺失：" + needle[:60])
        print("[48v35] " + rel + " 已修，跳过")
        return
    for old, new in pairs:
        if s.count(old) != 1: die(rel + " 锚点出现次数 != 1：" + old[:60])
        s = s.replace(old, new)
    for needle in verify:
        if needle not in s: die(rel + " 补丁后关键行缺失：" + needle[:60])
    p.write_text(s, encoding="utf-8")
    print("[48v35] " + rel + " 已修")

# --- A. LxProtocol：地址标记 + 文件头时长判定 + stream() 标 preview ---
patch(
    "app/src/main/java/com/github/mytv/music/data/lx/LxProtocol.kt",
    [
        (
            "    fun stream(url: String, quality: String, record: LxSourceRecord): PlayableStream {",
            """    /**
     * [48v35] 洛雪试听地址标记：平台只给试听时，脚本返回的地址常带试听标记
     * （咪咕 `_60s` 段同款，见 MiguProvider.miguTrialUrl；另有 trial/preview/audition
     * 及 30s/60s 段）。只认路径段 / 查询键里的整词，普通歌名进不了 URL，不会误伤整曲。
     */
    internal fun isTrialUrl(url: String): Boolean {
        val uri = runCatching { java.net.URI(url) }.getOrNull() ?: return false
        val path = uri.path.orEmpty()
        val query = uri.query.orEmpty()
        if (Regex("/[^/]*_(30|60)s([/.]|$)", RegexOption.IGNORE_CASE).containsMatchIn(path)) return true
        if (Regex("/(trial|preview|audition|try-listen)([/?#]|$)", RegexOption.IGNORE_CASE).containsMatchIn(path)) return true
        if (Regex("(^|&)(trial|preview)=(1|true|yes)($|&)", RegexOption.IGNORE_CASE).containsMatchIn(query)) return true
        if (Regex("(^|&)type=(trial|preview)($|&)", RegexOption.IGNORE_CASE).containsMatchIn(query)) return true
        return false
    }

    /**
     * [48v35] 按文件头时长判试听（汽水 downloadInfoIsPreview 的 `duration + 5 < full` 同款判据）：
     * 总字节数 ÷ 有效码率 ≈ 文件秒数；标称码率只取到 320k 为止——试听文件多是 128k 有损，
     * 按标称无损码率算会把整曲也算短。整曲短于 90 秒时无法与 30/60 秒试听区分，直接放行。
     */
    internal fun isTrialLength(totalBytes: Long, bitrateKbps: Int, fullDurationSec: Int): Boolean {
        if (fullDurationSec <= 90 || totalBytes <= 0 || bitrateKbps <= 0) return false
        val effectiveKbps = bitrateKbps.coerceIn(96, 320)
        val estimatedSec = totalBytes * 8 / (effectiveKbps * 1000L)
        return estimatedSec in 1L..90L && estimatedSec + 5 < fullDurationSec.toLong()
    }

    /** [48v35] stream() 的标称码率（只用于展示）与 isTrialLength 共用同一张表，改一处两处都变。 */
    internal fun bitrateForQuality(quality: String): Int = when (quality) {
        "128k" -> 128
        "320k" -> 320
        "flac", "flac24bit" -> 1411
        // 标称码率，只用于展示：Hi-Res 24bit/96k、母带 24bit/192k、全景声 DD+ JOC
        "hires" -> 4608
        "master" -> 9216
        "atmos", "atmos_plus" -> 768
        "ultra" -> 640
        else -> quality.trimEnd('k').toIntOrNull() ?: 0
    }

    fun stream(url: String, quality: String, record: LxSourceRecord, preview: Boolean = isTrialUrl(url)): PlayableStream { // [48v35] 洛雪试听：默认按地址标记判定，resolveFrom 传进来的时长判定优先""",
        ),
        (
            """        return PlayableStream(
            url = url,
            ext = extensionFromUrl(url),
            bitrate = when (quality) {
                "128k" -> 128
                "320k" -> 320
                "flac", "flac24bit" -> 1411
                // 标称码率，只用于展示：Hi-Res 24bit/96k、母带 24bit/192k、全景声 DD+ JOC
                "hires" -> 4608
                "master" -> 9216
                "atmos", "atmos_plus" -> 768
                "ultra" -> 640
                else -> quality.trimEnd('k').toIntOrNull() ?: 0
            },
            level = quality,""",
            """        return PlayableStream(
            url = url,
            ext = extensionFromUrl(url),
            bitrate = bitrateForQuality(quality), // [48v35] 码率表抽到 bitrateForQuality，与时长判定共用
            level = quality,
            preview = preview, // [48v35] 洛雪试听标记进 PlayableStream，SourceResolver 按它换源/提示""",
        ),
    ],
    verify=["[48v35] 洛雪试听地址标记", "internal fun isTrialUrl(url: String): Boolean {",
            "internal fun isTrialLength(totalBytes: Long, bitrateKbps: Int, fullDurationSec: Int): Boolean {",
            "internal fun bitrateForQuality(quality: String): Int = when (quality) {", "preview = preview, // [48v35]"],
)

# --- B. LxSources.resolveFrom：取流时做时长判定（标记已命中不再发请求） ---
patch(
    "app/src/main/java/com/github/mytv/music/data/lx/LxSources.kt",
    [
        (
            '    suspend fun resolveFrom(record: LxSourceRecord, song: Song, audioQuality: String = "auto"): LxResolvedStream {',
            """    /**
     * [48v35] 洛雪试听时长判定：脚本只返回地址、不给时长，文件头探总字节数再按码率估秒数。
     * 标记已命中时不再发请求；整曲≤90 秒、探不到总字节、任何异常都放行（fail-open：
     * 宁可播一段试听，也不能把整曲误判成试听跳过）。只在取流时探一次，不参与播放。
     */
    private suspend fun isTrialStream(url: String, quality: String?, fullDurationSec: Int): Boolean {
        if (LxProtocol.isTrialUrl(url)) return true
        if (fullDurationSec <= 90) return false
        val total = withContext(Dispatchers.IO) { probeTotalBytes(url) } ?: return false
        return LxProtocol.isTrialLength(total, LxProtocol.bitrateForQuality(quality.orEmpty()), fullDurationSec)
    }

    /** [48v35] Range 头取文件总字节数（Content-Range 优先，200 回落 Content-Length）；3 秒拿不到头就放弃。 */
    private fun probeTotalBytes(url: String): Long? = runCatching {
        val request = Request.Builder().url(url)
            .header("Range", "bytes=0-2047")
            .header("Accept", "*/*")
            .build()
        val probeClient = client.newBuilder().callTimeout(3, TimeUnit.SECONDS).build()
        probeClient.newCall(request).execute().use { response ->
            if (!response.isSuccessful) return@use null
            val totalFromRange = response.header("Content-Range").orEmpty().substringAfter("/", "").toLongOrNull()
            if (totalFromRange != null && totalFromRange > 0) return@use totalFromRange
            response.header("Content-Length")?.toLongOrNull()?.takeIf { it > 0 }
        }
    }.getOrNull()

    suspend fun resolveFrom(record: LxSourceRecord, song: Song, audioQuality: String = "auto"): LxResolvedStream {""",
        ),
        (
            "            return LxResolvedStream(record, audioQuality, LxProtocol.stream(url, audioQuality, record))",
            "            return LxResolvedStream(record, audioQuality, LxProtocol.stream(url, audioQuality, record, preview = isTrialStream(url, audioQuality, song.duration))) // [48v35]",
        ),
        (
            "                return LxResolvedStream(record, quality.orEmpty(), LxProtocol.stream(url, quality.orEmpty(), record))",
            "                return LxResolvedStream(record, quality.orEmpty(), LxProtocol.stream(url, quality.orEmpty(), record, preview = isTrialStream(url, quality, song.duration))) // [48v35]",
        ),
    ],
    verify=["[48v35] 洛雪试听时长判定", "private suspend fun isTrialStream(url: String, quality: String?, fullDurationSec: Int): Boolean {",
            "private fun probeTotalBytes(url: String): Long? = runCatching {",
            "preview = isTrialStream(url, audioQuality, song.duration)",
            "preview = isTrialStream(url, quality, song.duration)"],
)

# --- C. SourceResolver：洛雪分支按 stream.preview + 地址标记复核；原生分支不动 ---
patch(
    "app/src/main/java/com/github/mytv/music/aggregate/SourceResolver.kt",
    [
        (
            "import com.github.mytv.music.data.lx.LxPlatform",
            "import com.github.mytv.music.data.lx.LxPlatform\nimport com.github.mytv.music.data.lx.LxProtocol // [48v35]",
        ),
        (
            """        val fromCustom = custom || stream?.extra?.containsKey("lx_source") == true
        val preview = if (fromCustom) stream?.preview == true else {""",
            """        val fromCustom = custom || stream?.extra?.containsKey("lx_source") == true
        // [48v35] 洛雪试听：stream.preview 已含 Lx 层“地址标记 + 文件头时长”判定；这里再按地址标记
        // 复核一次（缓存/外来流可能丢了标记）。原生 Apple/汽水分支不动，仍走 isPreviewSource。
        val preview = if (fromCustom) stream?.preview == true || LxProtocol.isTrialUrl(url) else {""",
        ),
    ],
    verify=["import com.github.mytv.music.data.lx.LxProtocol // [48v35]",
            "stream?.preview == true || LxProtocol.isTrialUrl(url)"],
)
print("[48v35] 补丁完成")
PYEOF48V35

# ============ 10. 收尾断言与汇总 ============
info "== 10. 收尾断言 =="
# 源码与 Application
[ -f "app/src/main/java/com/github/mytv/music/MyMusicApp.kt" ] || die "收尾：MyMusicApp.kt 缺失"
grep -F -q "open class MyMusicApp : Application()" "app/src/main/java/com/github/mytv/music/MyMusicApp.kt" || die "收尾：MyMusicApp 未加 open"
grep -F -q "class App : MyMusicApp()" "${APPKT}" || die "收尾：.base.App 未继承 MyMusicApp"
# Tab
grep -F -q 'MYMUSIC(R.string.tab_mymusic' "${MS}" || die "收尾：MainScreen.kt 无 MYMUSIC 枚举"
grep -F -q 'AppTab.MYMUSIC ->' "${MS}" || die "收尾：MainScreen.kt 无 MYMUSIC 分支"
# Manifest
grep -F -q 'com.github.mytv.music.MainActivity' "${MANIFEST}" || die "收尾：Manifest 无 myMusic MainActivity"
grep -F -q 'com.github.mytv.music.playback.PlaybackService' "${MANIFEST}" || die "收尾：Manifest 无 PlaybackService"
# 依赖
grep -F -q 'libs.androidx.room.legacy.compiler' "${APPBG}" || die "收尾：app 无 room legacy compiler"
grep -F -q 'include(":lib-runtime-lx")' "${SETTINGS}" || die "收尾：settings 无 lib-runtime-lx"
grep -F -q 'include(":lib-decoder-flac")' "${SETTINGS}" || die "收尾：settings 无 lib-decoder-flac"
# 第五轮 CI 红修：R 别名 / material3 opt-in / lib-runtime-lx Kotlin 插件
grep -F -q "import com.github.avbox.osc.R" "app/src/main/java/com/github/mytv/music/ui/components/ProviderIcon.kt" || grep -F -q "import com.github.tvbox.osc.R" "app/src/main/java/com/github/mytv/music/ui/components/ProviderIcon.kt" || die "收尾：ProviderIcon.kt 无 app R 直接导入"
[ ! -f "app/src/main/java/com/github/mytv/music/R.kt" ] || die "收尾：旧 R.kt typealias 文件仍在"
grep -F -q "DefaultTogglePadding" "app/src/main/java/com/github/mytv/music/ui/components/Buttons.kt" || die "收尾：Buttons.kt 无 DefaultTogglePadding"
grep -F -q "import androidx.compose.material3.SplitButtonLayout" "app/src/main/java/com/github/mytv/music/ui/library/LibraryScreen.kt" || die "收尾：LibraryScreen.kt 无 SplitButtonLayout 导入"
if grep -q '^import androidx.compose.material3.SplitButton$' "app/src/main/java/com/github/mytv/music/ui/library/LibraryScreen.kt"; then die "收尾：LibraryScreen.kt 仍有 SplitButton 导入"; fi
grep -q '^materialKolor = "6.0.0"$' "gradle/libs.versions.toml" || die "收尾：catalog materialKolor 不是 6.0.0"
if grep -q 'name = "material-kolor"' "gradle/libs.versions.toml"; then die "收尾：catalog 仍有旧 material-kolor 坐标"; fi
grep -F -q "import com.materialkolor.material3.dynamicColorScheme" "app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt" || die "收尾：AppThemeState.kt 未用 material3.dynamicColorScheme"
if grep -F -q "PaletteStyle.valueOf(" "app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt"; then die "收尾：AppThemeState.kt 仍有 PaletteStyle.valueOf"; fi
grep -F -q 'ExperimentalMaterial3Api' "${APPBG}" || die "收尾：app 无 material3 opt-in"
grep -F -q 'alias(libs.plugins.kotlin.android)' "${AVBOX_DIR}/lib-runtime-lx/build.gradle.kts" || die "收尾：lib-runtime-lx 无 kotlin.android 插件"
grep -F -q 'jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_21)' "${AVBOX_DIR}/lib-runtime-lx/build.gradle.kts" || die "收尾：lib-runtime-lx 无 jvmTarget JVM_21"
grep -F -q 'sourceCompatibility = JavaVersion.VERSION_21' "${AVBOX_DIR}/lib-runtime-lx/build.gradle.kts" || die "收尾：lib-runtime-lx 无 Java 21 compileOptions"
# 资源
[ -f "${AVRES}/values/mymusic_values.xml" ] || die "收尾：mymusic_values.xml 缺失"
[ -f "${AVRES}/values-night/mymusic_values.xml" ] || die "收尾：values-night/mymusic_values.xml 缺失"
[ -f "${AVRES}/drawable/mymusic_ic_launcher_foreground.xml" ] || die "收尾：mymusic_ic_launcher_foreground.xml 缺失"
# file_paths 应为 9 条（AVBox 5 + myMusic 4；若 AVBox 原无 file_paths，则为 myMusic 的 4 条）
fp_count="$(grep -c 'name="' "${AVRES}/xml/file_paths.xml")"
if [ "$fp_count" != "9" ] && [ "$fp_count" != "4" ]; then
  die "收尾：file_paths 条目数为 ${fp_count}，期望 9（AVBox 5 + myMusic 4）或 4（AVBox 原无 file_paths 时）"
fi
info "file_paths 条目数：${fp_count}"
# [48v35] 洛雪试听标记已落三处
grep -F -q "[48v35] 洛雪试听地址标记" "app/src/main/java/com/github/mytv/music/data/lx/LxProtocol.kt" || die "收尾：LxProtocol.kt 无 [48v35] 试听标记"
grep -F -q "LxProtocol.isTrialUrl(url)" "app/src/main/java/com/github/mytv/music/aggregate/SourceResolver.kt" || die "收尾：SourceResolver.kt 无 [48v35] 试听复核"
echo "=== [48v1] myMusic 植入脚本执行完成 ==="
echo "[48] 注意：本脚本未做全链仿真（基线被拦），CI 变红时按 STAGE48_WRITE.md 定位修法。"
echo "[48] 推后步骤：用户在网页端给 build.yml 加 48 调用行 → 手动触发 workflow_dispatch → 按验收清单装机验证。"
