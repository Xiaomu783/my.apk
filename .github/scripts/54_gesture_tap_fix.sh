#!/bin/bash
# [54] 全屏点击控制栏容差修复（用户 2026-12-04 定“修这个点击bug”）
#
# 问题：全屏点按切换控制栏有时没反应。根因是 VideoGestureLayer 把单击移动
# 容差写死为 8 像素（系统标准约 8dp，折合 24-32px），点按带一点滑动就被
# VideoGestureHandler 判 moved，整次点击被吞；另自动隐藏 idleHide 与单击
# 300ms 确认窗口有竞态，到点前点按想隐藏会被重新显示。
#
# 修法（最小改动，只动两个文件）：
# 1. VideoGestureLayer 两处容差改系统 touchSlop
#    （LocalViewConfiguration.current.touchSlop，同仓 FocusDismiss.kt 先例）。
# 2. VideoPlayerController 单击待确认时先停 idleHide；确认回调里若未确认
#    （双击等情形）重新武装自动隐藏，单击确认时 toggle 自行处理。
# 双击暂停、滑动 seek/亮度/音量阈值、底部系统手势带、弹幕层一律不动。
# 53 号预留给 MPV 最小验证版，本修复用 54。
#
# 用法：build.yml 在 52 步之后、“设置 JDK”之前加：
#   - name: 54_gesture_tap_fix
#     run: bash .github/scripts/54_gesture_tap_fix.sh
# 约定：set -e；UTF-8/LF；幂等可重入；锚点未命中 exit 1 大声失败。
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
AVBOX_DIR="${REPO_ROOT}/avbox"
GESTURE="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/ui/player/VideoGestureLayer.kt"
CONTROLLER="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/player/controller/VideoPlayerController.kt"

die() { echo "[54] ERROR: $*" >&2; exit 1; }
info() { echo "[54] $*"; }

for f in "$GESTURE" "$CONTROLLER"; do
  [ -f "$f" ] || die "缺文件：$f"
done

# --- [54v1] VideoGestureLayer：容差改系统 touchSlop ---
python3 - "$GESTURE" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[54v1]' in s:
    print('[54v1] VideoGestureLayer 已应用，跳过')
    sys.exit(0)
edits = [
    (
        "import androidx.compose.ui.layout.onSizeChanged\n",
        "import androidx.compose.ui.layout.onSizeChanged\n"
        "import androidx.compose.ui.platform.LocalViewConfiguration\n",
        'LocalViewConfiguration import',
    ),
    (
        """): Modifier = composed {
    var size = IntSize.Zero
    this
        .onSizeChanged { size = it }
        .pointerInput(handler) {""",
        """): Modifier = composed {
    val touchSlop = LocalViewConfiguration.current.touchSlop // [54v1] 系统容差，替代写死像素值
    var size = IntSize.Zero
    this
        .onSizeChanged { size = it }
        .pointerInput(handler, touchSlop) {""",
        'touchSlop 取值与 pointerInput 键',
    ),
    (
        "if (!c.isConsumed) handler.onMove(c.position.x, c.position.y, 8f)",
        "if (!c.isConsumed) handler.onMove(c.position.x, c.position.y, touchSlop)",
        '长按判定段 onMove 容差',
    ),
    (
        "if (handler.onMove(c.position.x, c.position.y, 8f)) c.consume()",
        "if (handler.onMove(c.position.x, c.position.y, touchSlop)) c.consume()",
        '滑动段 onMove 容差',
    ),
]
for old, new, name in edits:
    n = s.count(old)
    if n != 1:
        print('[54] ERROR: VideoGestureLayer 锚点「%s」出现 %d 次，应为 1' % (name, n), file=sys.stderr)
        sys.exit(1)
    s = s.replace(old, new)
if 'LocalViewConfiguration.current.touchSlop' not in s:
    print('[54] ERROR: VideoGestureLayer 后验失败：touchSlop 未落地', file=sys.stderr)
    sys.exit(1)
if ', 8f)' in s:
    print('[54] ERROR: VideoGestureLayer 后验失败：旧容差仍在', file=sys.stderr)
    sys.exit(1)
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[54v1] VideoGestureLayer 已应用')
PYEOF

# --- [54v1] VideoPlayerController：消 idleHide 与单击确认竞态 ---
python3 - "$CONTROLLER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[54v1]' in s:
    print('[54v1] VideoPlayerController 已应用，跳过')
    sys.exit(0)
edits = [
    (
        """    internal fun onGestureTapPending() {
        uiHandler.removeCallbacks(tapConfirmRunnable)""",
        """    internal fun onGestureTapPending() {
        uiHandler.removeCallbacks(idleHideRunnable) // [54v1] 单击待确认期间先停自动隐藏，防竞态吞切换
        uiHandler.removeCallbacks(tapConfirmRunnable)""",
        'onGestureTapPending 停 idleHide',
    ),
    (
        """    private fun confirmGestureTap() {
        gestureHandler.markSingleTapConfirmed()
    }""",
        """    private fun confirmGestureTap() {
        // [54v1] 双击等未确认情形重新武装自动隐藏（单击确认时 toggle 自行处理）
        if (!gestureHandler.markSingleTapConfirmed()) actions.keepControlsAlive()
    }""",
        'confirmGestureTap 未确认重新武装',
    ),
]
for old, new, name in edits:
    n = s.count(old)
    if n != 1:
        print('[54] ERROR: VideoPlayerController 锚点「%s」出现 %d 次，应为 1' % (name, n), file=sys.stderr)
        sys.exit(1)
    s = s.replace(old, new)
if s.count('[54v1]') != 2:
    print('[54] ERROR: VideoPlayerController 后验失败：标记数不为 2', file=sys.stderr)
    sys.exit(1)
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[54v1] VideoPlayerController 已应用')
PYEOF

info "完成"
