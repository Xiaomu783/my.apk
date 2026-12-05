#!/bin/bash
# [52] 主体影视半屏播放（用户 2026-12-04 定“按这个做半屏”）
#
# 行为：详情页未播放保持现样（hero 海报＋播放按钮）；点播放/选集先半屏起播
# （顶部 16:9 固定播放区 previewMode 紧凑控制条，下方详情可滚动，不转横屏）；
# 半屏右上“全屏”按钮走现有全屏滑入＋横屏；退全屏回半屏继续播（不停播）；
# 半屏返回键退详情停播，全屏返回键先回半屏。切集/切线路/切源保持当前模式。
# flatHero（大屏横屏）不启用半屏，保持原直接全屏。
# 音乐入口、投屏、音乐自动开页、短剧/直播/音乐专区/myMusic 不动。
#
# 只动详情页状态/布局：DetailPlaybackPolicy、DetailViewModel、DetailScreen、
# DetailContent、DetailActivity、strings.xml。不改播放器内核。
# PlayContainer 始终同一个 AndroidView 实例，半屏/全屏只变 Modifier 尺寸。
#
# 用法：build.yml 在 51 步之后、“设置 JDK”之前加：
#   - name: 52_half_screen_player
#     run: bash .github/scripts/52_half_screen_player.sh
# 约定：set -e；UTF-8/LF；幂等可重入；锚点未命中 exit 1 大声失败。
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
AVBOX_DIR="${REPO_ROOT}/avbox"
UI_DIR="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/ui"
POLICY="${UI_DIR}/DetailPlaybackPolicy.kt"
VM="${UI_DIR}/DetailViewModel.kt"
SCREEN="${UI_DIR}/DetailScreen.kt"
CONTENT="${UI_DIR}/DetailContent.kt"
ACTIVITY="${UI_DIR}/DetailActivity.kt"
STRINGS="${AVBOX_DIR}/app/src/main/res/values/strings.xml"

die() { echo "[52] ERROR: $*" >&2; exit 1; }
info() { echo "[52] $*"; }

for f in "$POLICY" "$VM" "$SCREEN" "$CONTENT" "$ACTIVITY" "$STRINGS"; do
  [ -f "$f" ] || die "缺文件：$f"
done

# --- [52v1] DetailPlaybackPolicy：播放/选集先半屏，退全屏不停播 ---
python3 - "$POLICY" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[52v1]' in s:
    print('[52v1] DetailPlaybackPolicy 已应用，跳过')
    sys.exit(0)
edits = [
    (
        """internal data class DetailPlaybackPlan(
    val startPlayback: Boolean,
    val enterFullScreen: Boolean,
    val stopPlayback: Boolean,
)""",
        """internal data class DetailPlaybackPlan(
    val startPlayback: Boolean,
    val enterFullScreen: Boolean,
    val stopPlayback: Boolean,
    val enterHalfScreen: Boolean = false, // [52v1]
)""",
        'DetailPlaybackPlan 数据类',
    ),
    (
        """    fun plan(entry: DetailPlaybackEntry, resumable: Boolean = false): DetailPlaybackPlan = when (entry) {
        DetailPlaybackEntry.PlayCapsule,
        DetailPlaybackEntry.Episode -> DetailPlaybackPlan(startPlayback = true, enterFullScreen = true, stopPlayback = false)""",
        """    fun plan(
        entry: DetailPlaybackEntry,
        resumable: Boolean = false,
        halfEnabled: Boolean = true,
    ): DetailPlaybackPlan = when (entry) {
        DetailPlaybackEntry.PlayCapsule,
        DetailPlaybackEntry.Episode -> if (halfEnabled) {
            // [52v1] 点播放/选集先半屏起播，不直接全屏
            DetailPlaybackPlan(startPlayback = true, enterFullScreen = false, stopPlayback = false, enterHalfScreen = true)
        } else {
            DetailPlaybackPlan(startPlayback = true, enterFullScreen = true, stopPlayback = false)
        }""",
        'plan 播放/选集分支',
    ),
    (
        "        DetailPlaybackEntry.ExitFullscreen -> DetailPlaybackPlan(startPlayback = false, enterFullScreen = false, stopPlayback = true)",
        "        // [52v1] 退全屏回半屏继续播，不停播\n        DetailPlaybackEntry.ExitFullscreen -> DetailPlaybackPlan(startPlayback = false, enterFullScreen = false, stopPlayback = false)",
        'plan 退全屏分支',
    ),
]
for old, new, label in edits:
    assert s.count(old) == 1, f'[52v1] {label} 锚点异常：{s.count(old)} 处'
    s = s.replace(old, new, 1)
open(path, 'w', encoding='utf-8').write(s)
print('[52v1] DetailPlaybackPolicy 已改半屏策略')
PYEOF

# --- [52v1] DetailViewModel：halfScreen 状态 ---
python3 - "$VM" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[52v1]' in s:
    print('[52v1] DetailViewModel 已应用，跳过')
    sys.exit(0)
edits = [
    (
        """    private val _fullScreen = MutableStateFlow(false)
    val fullScreen = _fullScreen.asStateFlow()""",
        """    private val _fullScreen = MutableStateFlow(false)
    val fullScreen = _fullScreen.asStateFlow()
    private val _halfScreen = MutableStateFlow(false) // [52v1]
    val halfScreen = _halfScreen.asStateFlow()

    // [52v1] flatHero（大屏横屏）时由 DetailScreen 置 false，保持原直接全屏
    var halfScreenEnabled = true""",
        'halfScreen 状态流',
    ),
    (
        """    internal fun applyPlaybackEntry(entry: DetailPlaybackEntry, resumable: Boolean = false) {
        val plan = DetailPlaybackPolicy.plan(entry, resumable)
        if (plan.enterFullScreen) enterFullscreen()
        if (plan.startPlayback) _playSignal.value += 1
    }""",
        """    internal fun applyPlaybackEntry(entry: DetailPlaybackEntry, resumable: Boolean = false) {
        val plan = DetailPlaybackPolicy.plan(entry, resumable, halfScreenEnabled)
        if (plan.enterHalfScreen) _halfScreen.value = true // [52v1]
        if (plan.enterFullScreen) enterFullscreen()
        if (plan.startPlayback) _playSignal.value += 1
    }""",
        'applyPlaybackEntry',
    ),
    (
        """    private fun resetContentState() {
        publishVodInfo(null)""",
        """    private fun resetContentState() {
        _halfScreen.value = false // [52v1] 换影片回未播放详情
        publishVodInfo(null)""",
        'resetContentState',
    ),
]
for old, new, label in edits:
    assert s.count(old) == 1, f'[52v1] {label} 锚点异常：{s.count(old)} 处'
    s = s.replace(old, new, 1)
open(path, 'w', encoding='utf-8').write(s)
print('[52v1] DetailViewModel 已加 halfScreen 状态')
PYEOF

# --- [52v1] DetailActivity：全屏进入中返回，半屏来源不停播 ---
python3 - "$ACTIVITY" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[52v1]' in s:
    print('[52v1] DetailActivity 已应用，跳过')
    sys.exit(0)
old = """                if (vm.enteringFullscreen.value) {
                    vm.cancelEntrySlide()
                    container?.stopForExitFullscreen()
                    return
                }"""
new = """                if (vm.enteringFullscreen.value) {
                    vm.cancelEntrySlide()
                    // [52v1] 从半屏进全屏中途返回：回半屏继续播，不停播
                    if (!vm.halfScreen.value) container?.stopForExitFullscreen()
                    return
                }"""
assert s.count(old) == 1, f'[52v1] 返回键进入中分支锚点异常：{s.count(old)} 处'
s = s.replace(old, new, 1)
open(path, 'w', encoding='utf-8').write(s)
print('[52v1] DetailActivity 返回分层已改')
PYEOF

# --- [52v1] strings.xml：全屏按钮文案 ---
python3 - "$STRINGS" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if 'detail_enter_fullscreen' in s:
    print('[52v1] strings 已有 detail_enter_fullscreen，跳过')
    sys.exit(0)
old = '    <string name="live_exit_fullscreen">退出全屏</string>'
new = old + '\n    <string name="detail_enter_fullscreen">全屏</string> <!-- [52v1] -->'
assert s.count(old) == 1, f'[52v1] strings 锚点异常：{s.count(old)} 处'
s = s.replace(old, new, 1)
open(path, 'w', encoding='utf-8').write(s)
print('[52v1] strings 已加 detail_enter_fullscreen')
PYEOF

# --- [52v1] DetailContent：半屏时顶部留播放区高度，hero 紧凑化 ---
python3 - "$CONTENT" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[52v1]' in s:
    print('[52v1] DetailContent 已应用，跳过')
    sys.exit(0)
edits = [
    (
        "import androidx.compose.ui.unit.dp",
        "import androidx.compose.ui.unit.Dp // [52v1]\nimport androidx.compose.ui.unit.dp",
        'Dp import',
    ),
    (
        """internal fun DetailContent(
    activity: DetailActivity,
    vm: DetailViewModel,
    listState: LazyListState,
    onPosterPic: (String) -> Unit,
    onSeed: (Int?) -> Unit,
) {""",
        """internal fun DetailContent(
    activity: DetailActivity,
    vm: DetailViewModel,
    listState: LazyListState,
    onPosterPic: (String) -> Unit,
    onSeed: (Int?) -> Unit,
    halfScreen: Boolean = false, // [52v1]
    halfPlayerHeight: Dp = 0.dp, // [52v1]
) {""",
        'DetailContent 签名',
    ),
    (
        "        contentPadding = PaddingValues(bottom = 32.dp),",
        "        contentPadding = PaddingValues(top = halfPlayerHeight, bottom = 32.dp), // [52v1]",
        'contentPadding',
    ),
    (
        """        item(key = "hero") {
            DetailHero(""",
        """        item(key = "hero") {
            if (halfScreen) {
                // [52v1] 半屏时不重复整块 hero 海报，只留紧凑标题行
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(start = 16.dp, end = 16.dp, top = 16.dp, bottom = 4.dp),
                ) {
                    Text(
                        text = info.name ?: "TVBox",
                        style = MaterialTheme.typography.titleLarge,
                        fontWeight = FontWeight.SemiBold,
                        color = MaterialTheme.colorScheme.onSurface,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                    info.note?.takeIf { it.isNotBlank() }?.let { note ->
                        Text(
                            text = note,
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            modifier = Modifier.padding(top = 4.dp),
                        )
                    }
                }
            } else DetailHero(""",
        'hero 紧凑化',
    ),
]
for old, new, label in edits:
    assert s.count(old) == 1, f'[52v1] {label} 锚点异常：{s.count(old)} 处'
    s = s.replace(old, new, 1)
open(path, 'w', encoding='utf-8').write(s)
print('[52v1] DetailContent 半屏布局已改')
PYEOF

# --- [52v1] DetailScreen：同一 PlayContainer 半屏/全屏变尺寸＋全屏按钮 ---
python3 - "$SCREEN" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[52v1]' in s:
    print('[52v1] DetailScreen 已应用，跳过')
    sys.exit(0)
edits = [
    (
        """import androidx.compose.foundation.background
import androidx.compose.foundation.isSystemInDarkTheme""",
        """import androidx.compose.foundation.background
import androidx.compose.foundation.clickable // [52v1]
import androidx.compose.foundation.isSystemInDarkTheme""",
        'clickable import',
    ),
    (
        """import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.offset""",
        """import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth // [52v1]
import androidx.compose.foundation.layout.height // [52v1]
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding // [52v1]
import androidx.compose.foundation.shape.RoundedCornerShape // [52v1]""",
        'layout imports',
    ),
    (
        """import androidx.compose.material3.MaterialTheme""",
        """import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text // [52v1]""",
        'Text import',
    ),
    (
        "    val exitingFullscreen by vm.exitingFullscreen.collectAsState()",
        "    val exitingFullscreen by vm.exitingFullscreen.collectAsState()\n    val halfScreen by vm.halfScreen.collectAsState() // [52v1]",
        'halfScreen 收集',
    ),
    (
        "    LaunchedEffect(heroGone, flatHero) { activity.setStatusBarIconsLight(heroGone && !flatHero) }",
        """    LaunchedEffect(heroGone, flatHero) { activity.setStatusBarIconsLight(heroGone && !flatHero) }
    LaunchedEffect(flatHero) { vm.halfScreenEnabled = !flatHero } // [52v1]
    val halfActive = halfScreen && !full && !enteringFullscreen && !exitingFullscreen // [52v1]
    val halfPlayerHeight = minOf(configuration.screenWidthDp * 9 / 16, configuration.screenHeightDp * 3 / 5).dp // [52v1]""",
        'halfActive 计算',
    ),
    (
        """                                    onPosterPic = { backdropPic = it },
                                    onSeed = { argb -> if (argb != null) backdropSeed = argb },
                                )""",
        """                                    onPosterPic = { backdropPic = it },
                                    onSeed = { argb -> if (argb != null) backdropSeed = argb },
                                    halfScreen = halfActive, // [52v1]
                                    halfPlayerHeight = if (halfActive) halfPlayerHeight else 0.dp, // [52v1]
                                )""",
        'DetailContent 半屏参数',
    ),
    (
        """            val playerContainer = container
            if (playerContainer != null) {
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .offset {
                            IntOffset(((1f - slideProgress()) * slideWidthPx).toInt(), 0)
                        },
                ) {
                    AndroidView(
                        factory = { playerContainer },
                        modifier = Modifier.fillMaxSize(),
                    )
                }
            }""",
        """            val playerContainer = container
            if (playerContainer != null) {
                // [52v1] 同一个 PlayContainer 实例：半屏顶部 16:9，全屏全尺寸，只变 Modifier
                Box(
                    modifier = if (halfActive) {
                        Modifier
                            .align(Alignment.TopCenter)
                            .fillMaxWidth()
                            .height(halfPlayerHeight)
                    } else if (halfScreen && inTransition) {
                        Modifier.fillMaxSize()
                    } else {
                        Modifier
                            .fillMaxSize()
                            .offset {
                                IntOffset(((1f - slideProgress()) * slideWidthPx).toInt(), 0)
                            }
                    },
                ) {
                    AndroidView(
                        factory = { playerContainer },
                        modifier = Modifier.fillMaxSize(),
                    )
                }
                if (halfActive) {
                    // [52v1] 半屏全屏入口（preview 控制条无此按钮）
                    Box(
                        modifier = Modifier
                            .align(Alignment.TopEnd)
                            .padding(end = 12.dp, top = 44.dp)
                            .background(Color.Black.copy(alpha = 0.55f), RoundedCornerShape(16.dp))
                            .clickable { vm.onFullScreenToggleRequested(true, activity.playbackFacts()) }
                            .padding(horizontal = 14.dp, vertical = 7.dp),
                    ) {
                        Text(
                            text = stringResource(R.string.detail_enter_fullscreen),
                            color = Color.White,
                            style = MaterialTheme.typography.labelLarge,
                        )
                    }
                }
            }""",
        '播放器半屏布局',
    ),
]
for old, new, label in edits:
    assert s.count(old) == 1, f'[52v1] {label} 锚点异常：{s.count(old)} 处'
    s = s.replace(old, new, 1)
open(path, 'w', encoding='utf-8').write(s)
print('[52v1] DetailScreen 半屏布局已改')
PYEOF

# --- 收尾断言：标记在位 ---
for f in "$POLICY" "$VM" "$SCREEN" "$CONTENT" "$ACTIVITY"; do
  grep -q '\[52v1\]' "$f" || die "收尾断言失败，缺 [52v1]：$f"
done
grep -q 'detail_enter_fullscreen' "$STRINGS" || die "收尾断言失败，缺 detail_enter_fullscreen"
info "半屏播放补丁完成"
