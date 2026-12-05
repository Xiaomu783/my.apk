#!/bin/bash
# [base-a6da734e] round1 tvbox->avbox
# [base-a6da734e] round2 bridge: 载荷+目标文件已 grep 核实，无 LOG/HawkConfig/RefreshEvent/OkGoHelper/PlayerHelper/MyVideoView 引用（只调 LxPlayerManager/lyricPrefs/Compose），无重接项
# 43 v1: 车载蓝牙歌词接线（播放页侧，35 后补丁，build.yml 行用户加）
# 作用：行切换时把当前歌词行推给管理器（写进 MediaSession ARTIST，歌手位置），歌名不动；
# 更多弹窗加“车载蓝牙歌词”开关（默认开，写 lyric_settings 的 car_lyric）。
# 43 v2: 更多弹窗里的开关组整个删掉；页进场时 LaunchedEffect(Unit) 把 car_lyric 写回 true，开关去掉后行为恒为开；不改 21 的 isCarLyricOn，不动 Manager。
set -e
cd "$(dirname "$0")/../.."
PA="avbox/app/src/main/java/com/github/avbox/osc/ui/LxPlayerActivity.kt"
[ -f "$PA" ] || { echo "X 43 v1 目标文件不存在: $PA"; exit 1; }
python3 << 'PYEOF43V1'
import sys
path = "avbox/app/src/main/java/com/github/avbox/osc/ui/LxPlayerActivity.kt"
s = open(path, encoding="utf-8").read()
if "[43v1]" in s or "[43v3]" in s:  # [43v4] v3 已删全部 [43v1] 标记，v3 在即 v1 已应用，防二跑重打 v1
    print("跳过（43 v1 车载蓝牙歌词接线已应用）"); sys.exit(0)
def rep1(old, new, name):
    global s
    assert s.count(old) == 1, name
    s = s.replace(old, new, 1)

# import：Switch 与 DisposableEffect 各占独立行
rep1("import androidx.compose.material3.TextButton",
     "import androidx.compose.material3.TextButton\nimport androidx.compose.material3.Switch // [43v1]", "Switch import")
rep1("import androidx.compose.runtime.LaunchedEffect",
     "import androidx.compose.runtime.LaunchedEffect\nimport androidx.compose.runtime.DisposableEffect // [43v1]", "DisposableEffect import")
# 开关状态：跟 lyricPrefs 放一处，默认开
rep1('    val lyricLineCount = lyricPrefs.getInt("lyric_lines", 3)',
     '    val lyricLineCount = lyricPrefs.getInt("lyric_lines", 3)\n    var carLyricOn by remember { mutableStateOf(lyricPrefs.getBoolean("car_lyric", true)) } // [43v1] 车载蓝牙歌词开关（默认开）', "开关状态")
# 行切换推送 + 页面销毁清行：插在“跟随播放进度自动滚动到当前行”注释之前
rep1("    // 跟随播放进度自动滚动到当前行",
     """    // [43v1] 车载蓝牙歌词：行切换时把当前歌词行推给管理器，管理器写进 MediaSession ARTIST（歌手位置），歌名不动；无行时推 null 回落歌手
    LaunchedEffect(currentLyricIndex) {
        try { LxPlayerManager.updateCarLyricLine(lyricLines.getOrNull(currentLyricIndex)?.text) } catch (_: Exception) { }
    }
    // [43v1] 页面销毁时清掉车载歌词行，车机回落到歌手名
    DisposableEffect(Unit) {
        onDispose {
            try { LxPlayerManager.updateCarLyricLine(null) } catch (_: Exception) { }
        }
    }
    // 跟随播放进度自动滚动到当前行""", "行切换推送")
# 更多弹窗：播放速度标签之前加开关行 + 说明
rep1('                        Text("播放速度", color = PlayerGray, style = MaterialTheme.typography.labelMedium)',
     """                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text("车载蓝牙歌词", color = musicColors().textPrimary, style = MaterialTheme.typography.bodyMedium, modifier = Modifier.weight(1f)) // [43v1]
                            Switch(
                                checked = carLyricOn,
                                onCheckedChange = {
                                    carLyricOn = it
                                    try { lyricPrefs.edit().putBoolean("car_lyric", it).apply() } catch (_: Exception) { }
                                    try {
                                        if (it) LxPlayerManager.updateCarLyricLine(lyricLines.getOrNull(currentLyricIndex)?.text)
                                        else LxPlayerManager.updateCarLyricLine(null)
                                    } catch (_: Exception) { }
                                }
                            )
                        }
                        Text("开：车机歌手行显示当前歌词；关：显示歌手", color = PlayerGray, style = MaterialTheme.typography.bodySmall)
                        Spacer(modifier = Modifier.height(12.dp))
                        Text("播放速度", color = PlayerGray, style = MaterialTheme.typography.labelMedium)""", "更多弹窗开关")

assert s.count("43v1") == 6, "43v1 标记数异常"
assert s.count("LxPlayerManager.updateCarLyricLine") == 4, "updateCarLyricLine 调用数异常"
open(path, "w", encoding="utf-8").write(s)
print("OK 43 v1 车载蓝牙歌词接线已写")
PYEOF43V1
echo "=== 43 v1 完成 ==="
grep -q '43v1' "$PA" || grep -q '43v3' "$PA" || { echo "X 43 v1 写入失败"; exit 1; }  # [43v4] v3 已删全部 [43v1] 标记，v3 在即 v1 已应用
echo "OK 43 v1 车载蓝牙歌词接线已写入"

python3 << 'PYEOF43V2'
import sys
path = "avbox/app/src/main/java/com/github/avbox/osc/ui/LxPlayerActivity.kt"
s = open(path, encoding="utf-8").read()
if "[43v2]" in s:
    print("跳过（43 v2 开关移除已应用）"); sys.exit(0)
assert "[43v1]" in s, "43 v1 未应用，v2 无从删起"
def rep1(old, new, name):
    global s
    assert s.count(old) == 1, name
    s = s.replace(old, new, 1)

# 1. 删更多弹窗开关组（Row + 说明行 + 分隔 Spacer），播放速度行原地不动
old_switch = """                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text("车载蓝牙歌词", color = musicColors().textPrimary, style = MaterialTheme.typography.bodyMedium, modifier = Modifier.weight(1f)) // [43v1]
                            Switch(
                                checked = carLyricOn,
                                onCheckedChange = {
                                    carLyricOn = it
                                    try { lyricPrefs.edit().putBoolean("car_lyric", it).apply() } catch (_: Exception) { }
                                    try {
                                        if (it) LxPlayerManager.updateCarLyricLine(lyricLines.getOrNull(currentLyricIndex)?.text)
                                        else LxPlayerManager.updateCarLyricLine(null)
                                    } catch (_: Exception) { }
                                }
                            )
                        }
                        Text("开：车机歌手行显示当前歌词；关：显示歌手", color = PlayerGray, style = MaterialTheme.typography.bodySmall)
                        Spacer(modifier = Modifier.height(12.dp))
"""
rep1(old_switch, "", "更多弹窗开关组删除")

# 2. 页进场默认开：插在 v1 的 DisposableEffect 块之后、跟随注释之前；沿用 v1 的 lyricPrefs 写法（lyric_settings），.apply()
rep1("""    // [43v1] 页面销毁时清掉车载歌词行，车机回落到歌手名
    DisposableEffect(Unit) {
        onDispose {
            try { LxPlayerManager.updateCarLyricLine(null) } catch (_: Exception) { }
        }
    }
    // 跟随播放进度自动滚动到当前行""",
"""    // [43v1] 页面销毁时清掉车载歌词行，车机回落到歌手名
    DisposableEffect(Unit) {
        onDispose {
            try { LxPlayerManager.updateCarLyricLine(null) } catch (_: Exception) { }
        }
    }
    // [43v2] 开关已移除，默认恒开：页进场时把 car_lyric 写回 true，开关去掉后行为仍为开
    LaunchedEffect(Unit) {
        try { lyricPrefs.edit().putBoolean("car_lyric", true).apply() } catch (_: Exception) { }
    }
    // 跟随播放进度自动滚动到当前行""", "页进场默认开")

# 后验：开关标签与说明行已删（状态行注释里还留有“车载蓝牙歌词”字样，故不做全串断言）；播放速度行不动；默认开写入在位；括号平衡
assert s.count('Text("车载蓝牙歌词"') == 0, "开关标签未删净"
assert s.count("开：车机歌手行显示当前歌词；关：显示歌手") == 0, "开关说明行未删净"
assert s.count('Text("播放速度"') == 1, "播放速度行受损"
assert s.count('putBoolean("car_lyric", true)') == 1, "默认开写入缺失"
assert s.count("43v2") == 1, "43v2 标记数异常"
for _ln in s.split("\n"):
    if "[43v2]" in _ln and "//" in _ln:
        _tail = _ln.split("//", 1)[1]
        assert not any(_c in _tail for _c in "{}()"), "marker ate code: " + _ln
assert s.count("{") == s.count("}"), "括号失衡"
open(path, "w", encoding="utf-8").write(s)
print("OK 43 v2 开关移除已写")
PYEOF43V2
echo "=== 43 v2 完成 ==="
grep -q '43v2' "$PA" || { echo "X 43 v2 写入失败"; exit 1; }
echo "OK 43 v2 开关移除已写入"
# === 43 v3: 歌词交接给 Manager（行计算与推送改由 Manager 按位置做，页销毁不再清行） ===
python3 << 'PYEOF43V3'
import sys
path = "avbox/app/src/main/java/com/github/avbox/osc/ui/LxPlayerActivity.kt"
s = open(path, encoding="utf-8").read()
if "[43v3]" in s:
    print("跳过（43 v3 歌词交接已应用）"); sys.exit(0)
assert "[43v2]" in s, "43 v2 未应用，v3 无从改起"
def rep1(old, new, name):
    global s
    assert s.count(old) == 1, name
    s = s.replace(old, new, 1)

# 删推行：Manager 现在自己按位置算行，页不再逐行推
rep1("""    // [43v1] 车载蓝牙歌词：行切换时把当前歌词行推给管理器，管理器写进 MediaSession ARTIST（歌手位置），歌名不动；无行时推 null 回落歌手
    LaunchedEffect(currentLyricIndex) {
        try { LxPlayerManager.updateCarLyricLine(lyricLines.getOrNull(currentLyricIndex)?.text) } catch (_: Exception) { }
    }
""", "", "删推行")

# 删清行：不删则 Manager 算出的行在页销毁瞬间又被清掉
rep1("""    // [43v1] 页面销毁时清掉车载歌词行，车机回落到歌手名
    DisposableEffect(Unit) {
        onDispose {
            try { LxPlayerManager.updateCarLyricLine(null) } catch (_: Exception) { }
        }
    }
""", "", "删清行")

# 加交接：放在加载块后，lyricKey 在此已定义；managerPicUrl 行之前
rep1("""    val managerPicUrl by LxPlayerManager.picUrl.collectAsState()
    val currentQuality by LxPlayerManager.currentQuality.collectAsState()""",
"""    // [43v3] 歌词交接：歌词加载好或清空时把全量行交给 Manager，行计算与推送改由 Manager 按位置做；页销毁不再清行
    LaunchedEffect(lyricLines) {
        try { LxPlayerManager.setCarLyrics(lyricLines.map { it.timeMs to it.text }, lyricKey) } catch (_: Exception) { }
    }
    val managerPicUrl by LxPlayerManager.picUrl.collectAsState()
    val currentQuality by LxPlayerManager.currentQuality.collectAsState()""", "加交接")

# 删闲置 Switch import：v2 删开关 UI 后已无人用
rep1("import androidx.compose.material3.Switch // [43v1]\n", "", "删 Switch import")

# 删死状态 carLyricOn：v2 删开关 UI 后无任何读取
rep1("\n    var carLyricOn by remember { mutableStateOf(lyricPrefs.getBoolean(\"car_lyric\", true)) } // [43v1] 车载蓝牙歌词开关（默认开）", "", "删 carLyricOn")

# 删闲置 DisposableEffect import：v3 删清行后页内已无 DisposableEffect 使用
rep1("import androidx.compose.runtime.DisposableEffect // [43v1]\n", "", "删 DisposableEffect import")

# 后验
assert s.count("LxPlayerManager.updateCarLyricLine") == 0, "页内 updateCarLyricLine 调用未清零"
assert s.count("LxPlayerManager.setCarLyrics") == 1, "setCarLyrics 调用缺失"
assert s.count("[43v3]") == 1, "43v3 标记数异常"
assert s.count("carLyricOn") == 0, "carLyricOn 残留"
assert s.count("DisposableEffect") == 0, "DisposableEffect 残留"
assert s.count("[43v1]") == 0, "43v1 残留（v1 接线应已全部被 v3 取代）"
assert s.count("[43v2]") == 1, "43v2 标记被动过"
assert s.count("{") == s.count("}"), "花括号失衡"
assert s.count("(") == s.count(")"), "圆括号失衡"
assert s.count("[") == s.count("]"), "方括号失衡"
open(path, "w", encoding="utf-8").write(s)
print("OK 43 v3 歌词交接已写")
PYEOF43V3
echo "=== 43 v3 完成 ==="
grep -q '43v3' "$PA" || { echo "X 43 v3 写入失败"; exit 1; }
echo "OK 43 v3 歌词交接已写入"
# === 43 v4: 歌词改到歌名位置（歌手行改显示歌名） ===
# （2026-12-01 用户定：车上歌手行字太小，歌词放歌名位置；TITLE 写歌词行、ARTIST 写歌名；
#  21 v70 原来只在有海报（v69 缓存命中）时换位，现去掉海报条件、无条件换位；
#  无歌词行时回落歌名/歌手；切歌/释放清行与开关恒开不动，21 的换算调用点不动。）
PM="avbox/app/src/main/java/com/github/avbox/osc/ui/LxPlayerManager.kt"
[ -f "$PM" ] || { echo "X 43 v4 目标文件不存在: $PM"; exit 1; }
python3 << 'PYEOF43V4'
import sys
path = "avbox/app/src/main/java/com/github/avbox/osc/ui/LxPlayerManager.kt"
s = open(path, encoding="utf-8").read()
if "[43v4]" in s:
    print("跳过（43 v4 歌词改歌名位置已应用）"); sys.exit(0)
assert "[21v70]" in s, "43 v4 需要 21 v70 的换算 helper，未应用"
def rep1(old, new, name):
    global s
    assert s.count(old) == 1, name
    s = s.replace(old, new, 1)

# 换算去海报条件：有行即 TITLE 写歌词行、ARTIST 写歌名；无行回落歌名/歌手
rep1("""    // [21v70] 显示值换算（歌名位置换歌词）：有海报（v69 缓存命中）且有歌词行时 TITLE 写歌词行、ARTIST 写歌名；否则 TITLE 写歌名、ARTIST 写歌词行或歌手名。只读缓存状态，不触发封面下载、不等异步结果。
    private fun currentDisplayTitleAndArtist(): Pair<String, String> {
        val title = _currentTitle.value.ifEmpty { "未知歌曲" }
        val artist = _currentArtist.value.ifEmpty { "未知歌手" }
        val line = if (isCarLyricOn() && !carLyricLine.isNullOrBlank()) carLyricLine!! else null
        val hasArt = lastArtBitmap != null && lastArtUrl == currentPicUrl
        return if (hasArt && line != null) Pair(line, title) else Pair(title, line ?: artist)
    }""",
"""    // [21v70][43v4] 显示值换算（歌名位置换歌词）：有歌词行时 TITLE 写歌词行、ARTIST 写歌名；无歌词行时 TITLE 写歌名、ARTIST 写歌手名。海报条件已去掉（2026-12-01 用户定：车上歌手行字太小，歌词放歌名位置）。
    private fun currentDisplayTitleAndArtist(): Pair<String, String> {
        val title = _currentTitle.value.ifEmpty { "未知歌曲" }
        val artist = _currentArtist.value.ifEmpty { "未知歌手" }
        val line = if (isCarLyricOn() && !carLyricLine.isNullOrBlank()) carLyricLine!! else null
        return if (line != null) Pair(line, title) else Pair(title, artist)
    }""", "换算去海报条件")

# 后验
assert s.count("[43v4]") == 1, "43v4 标记数异常"
assert s.count("[21v70]") == 5, "21v70 标记数异常"
assert s.count("currentDisplayTitleAndArtist") == 3, "换算 helper 未落位或调用缺失"
assert s.count("hasArt") == 0, "hasArt 残留（换算内已去掉）"
assert s.count("{") == s.count("}"), "花括号失衡"
assert s.count("(") == s.count(")"), "圆括号失衡"
open(path, "w", encoding="utf-8").write(s)
print("OK 43 v4 歌词改歌名位置已写")
PYEOF43V4
echo "=== 43 v4 完成 ==="
grep -q '43v4' "$PM" || { echo "X 43 v4 写入失败"; exit 1; }
echo "OK 43 v4 歌词改歌名位置已写入"
