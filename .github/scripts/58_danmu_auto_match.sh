#!/bin/bash
# [58v1] 弹幕自动匹配修复（DanmakuApi.kt）：
# 根因1 extractNumber 把集名里所有数字拼成一个数：
#   "不为人知的故事 [861.58MB] 01 | 4K.mp4" -> episode=86158014，服务端返回空；
#   回落无集数重试后 targetNumber 仍是该大数，与"第1集"标题对不上，全链失败。
#   手动 searchList 不带 episode 参数，所以能搜到。
# 根因2 isMovieTypeText 只认 type 恰好等于"电影"，实际多为"华语电影"等，
#   findMovieFallback/isSearchEpisodesMovieResult 全跳过：
#   "归鹭"+"正片"首个结果集名不含"正片"，电影回落又被类型判断挡掉。
# 修复：剧名清洗（去 [大小]/清晰度/扩展名等噪音）、集数提取改优先"第X集"
#   并剔除大小/清晰度/年份噪音、电影类型改 contains、单集+正片类集名直接取首集。
# 只动弹幕搜索匹配，不动播放与手动搜索列表。
set -e
cd avbox
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[58v1] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label):
    n = s.count(old)
    if n != 1: die("%s 锚点异常（期望 1，实际 %d）" % (label, n))
    return s.replace(old, new, 1)

P = "app/src/main/java/com/github/avbox/osc/api/DanmakuApi.kt"
s = read(P)
if "[58v1]" in s:
    for k in ["cleanDanmuName", "isSingleEpisodeLabel"]:
        if k not in s: die("已标记但缺 " + k)
    print("[58v1] 已应用，跳过"); sys.exit(0)

# ---- 剧名清洗接线：手动列表与自动搜索共用 ----
s = rep(s,
    'val searchUrl = baseUrl + "/api/v2/search/episodes?anime=" + encode(Trans.t2s(name ?: ""))',
    'val searchUrl = baseUrl + "/api/v2/search/episodes?anime=" + encode(cleanDanmuName(Trans.t2s(name ?: "") ?: "")) // [58v1]',
    "searchBuiltinList 清洗")
s = rep(s,
    'val simpleName = Trans.t2s(name ?: "") ?: ""',
    'val simpleName = cleanDanmuName(Trans.t2s(name ?: "") ?: "") // [58v1]',
    "searchBuiltin 清洗")

# ---- 单集 + 正片类集名直接取首集 ----
s = rep(s,
    "            if (TextUtils.isEmpty(episode)) return first\n",
    "            if (TextUtils.isEmpty(episode)) return first\n"
    "            if (episodes.length() == 1 && isSingleEpisodeLabel(episode)) return first // [58v1]\n",
    "findEpisode 单集")

# ---- 电影类型改 contains（华语电影等） ----
s = rep(s, r'''        private fun isMovieTypeText(type: String?): Boolean {
            return "\u7535\u5f71" == type
        }''',
    r'''        private fun isMovieTypeText(type: String?): Boolean { // [58v1]
            if (type.isNullOrEmpty()) return false
            return type.contains("\u7535\u5f71") || type.equals("movie", true)
        }''',
    "isMovieTypeText")

# ---- 集数提取重写 + 清洗/单集标签 helper ----
old_extract = r'''        private fun extractNumber(text: String?): Int {
            if (text.isNullOrEmpty()) return -1
            val builder = StringBuilder()
            for (i in 0 until text.length) {
                val ch = text[i]
                if (ch.isDigit()) builder.append(ch)
            }
            if (builder.length == 0) return -1
            try {
                return builder.toString().toInt()
            } catch (th: Throwable) {
                return -1
            }
        }'''
new_extract = r'''        // [58v1] 清洗剧名噪音：[861.58MB]、清晰度、扩展名、尾部集号等
        private fun cleanDanmuName(name: String): String {
            var s = name
            s = s.replace(Regex("\\[[^\\]]*\\]"), " ")
            s = s.replace(Regex("\u3010[^\u3011]*\u3011"), " ")
            s = s.replace(Regex("\\([^)]*\\d[^)]*\\)"), " ")
            s = s.replace(Regex("(?i)\\.(mp4|mkv|avi|mov|flv|ts|m3u8)\\b"), " ")
            s = s.replace(Regex("(?i)\\b(4k|8k|1080p|720p|480p|2160p|hdr|web-dl|bluray|x264|x265|h264|h265|hevc)\\b"), " ")
            s = s.replace(Regex("\\s+"), " ").trim()
            s = s.replace(Regex("[\\s|/\\\\-]+$"), "")
            s = s.replace(Regex("\\s+\\d{1,3}$"), "").trim()
            return if (s.isEmpty()) name.trim() else s
        }

        // [58v1] 正片/全集类集名：无集数语义，单集结果直接取首集
        private fun isSingleEpisodeLabel(episode: String?): Boolean {
            if (episode.isNullOrEmpty()) return false
            val s = episode.trim()
            return s.contains("正片") || s.contains("全集") || s.contains("完整版") ||
                    s.contains("电影版") || s.equals("hd", true) || s.contains("高清")
        }

        // [58v1] 集数提取：优先"第X集"，剔除大小/清晰度/年份/分辨率噪音，
        // 不再把所有数字拼接（[861.58MB] 01 | 4K -> 1，不是 86158014）
        private fun extractNumber(text: String?): Int {
            if (text.isNullOrEmpty()) return -1
            val ep = Regex("第\\s*(\\d{1,4})\\s*[集话]").find(text)
            if (ep != null) return ep.groupValues[1].toIntOrNull() ?: -1
            var s = text
            s = s.replace(Regex("\\[[^\\]]*\\]"), " ")
            s = s.replace(Regex("(?i)\\d+(\\.\\d+)?\\s*(mb|gb|kb|tb)\\b"), " ")
            s = s.replace(Regex("(?i)\\b(4k|8k|1080p|720p|480p|2160p)\\b"), " ")
            s = s.replace(Regex("\\b\\d{3,4}\\s*[xX]\\s*\\d{3,4}\\b"), " ")
            s = s.replace(Regex("(?i)\\.(mp4|mkv|avi|mov|flv|ts|m3u8)\\b"), " ")
            s = s.replace(Regex("\\b(19|20)\\d{2}\\b"), " ")
            val nums = Regex("\\d{1,3}").findAll(s).mapNotNull { it.value.toIntOrNull() }.filter { it > 0 }.toList()
            return if (nums.isEmpty()) -1 else nums.last()
        }'''
s = rep(s, old_extract, new_extract, "extractNumber")

for k in ["[58v1]", "cleanDanmuName", "isSingleEpisodeLabel"]:
    if k not in s: die("写入后缺 " + k)
pathlib.Path(P).write_text(s, encoding="utf-8")
print("[58v1] OK")
PYEOF
