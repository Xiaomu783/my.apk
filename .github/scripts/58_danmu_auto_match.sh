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

# [58v2] 多结果选片：爱情来了2026 [1.01GB] 01.mp4 自动没出。
# 根因：cleanDanmuName 只去 [大小]/扩展名/尾部集号，年份粘在剧名上
#   （爱情来了2026）拿去搜；且 findEpisodeList 只取第一部有集数的剧，
#   接口返回 2012 电视剧 + 2026 韩剧两部时选片不看年份/标题。
# 修复：清洗去掉尾部年份（搜索用纯剧名），年份从剧名/集名提取保留为
#   选片提示；多结果按年份一致 > 标题完全一致 > 标题包含排序逐部匹配，
#   有年份命中的只在年份命中里选；search/anime 回落同样排序选 animeId。
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[58v2] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label, n=1):
    c = s.count(old)
    if c != n: die("%s 锚点异常（期望 %d，实际 %d）" % (label, n, c))
    return s.replace(old, new)

P = "app/src/main/java/com/github/avbox/osc/api/DanmakuApi.kt"
s = read(P)
if "[58v2]" in s:
    for k in ["extractDanmuYear", "sortedAnimes", "findEpisodeInList"]:
        if k not in s: die("已标记但缺 " + k)
    print("[58v2] 已应用，跳过"); sys.exit(0)
if "[58v1]" not in s: die("缺 58v1，先跑 v1")

# ---- 年份提示接线 ----
s = rep(s,
    '            val simpleEpisode = Trans.t2s(episode ?: "") ?: ""\n',
    '            val simpleEpisode = Trans.t2s(episode ?: "") ?: ""\n'
    '            val danmuYear = extractDanmuYear(name, episode) // [58v2]\n',
    "danmuYear")
s = rep(s,
    "findEpisodeFromSearchEpisodes(body, simpleEpisode)",
    "findEpisodeFromSearchEpisodes(body, simpleEpisode, simpleName, danmuYear) // [58v2]",
    "findEpisodeFromSearchEpisodes 调用")
s = rep(s,
    "searchBuiltinAnime(baseUrl, simpleName, simpleEpisode, seq)",
    "searchBuiltinAnime(baseUrl, simpleName, simpleEpisode, danmuYear, seq) // [58v2]",
    "searchBuiltinAnime 调用", n=3)
s = rep(s,
    "private suspend fun searchBuiltinAnime(baseUrl: String, name: String, episode: String, seq: Int): String? {",
    "private suspend fun searchBuiltinAnime(baseUrl: String, name: String, episode: String, year: Int, seq: Int): String? { // [58v2]",
    "searchBuiltinAnime 签名")
s = rep(s, "findAnimeId(body)", "findAnimeId(body, name, year) // [58v2]", "findAnimeId 调用")

# ---- findAnimeId 按年份/标题选 ----
old_anime_id = '''        private fun findAnimeId(body: String): String {
            val obj = JSONObject(body)
            var array = obj.optJSONArray("animes")
            if (array == null) array = obj.optJSONArray("anime")
            if (array == null) array = obj.optJSONArray("data")
            if (array == null || array.length() <= 0) return ""
            val item = array.optJSONObject(0) ?: return ""
            var id = item.optString("animeId", "")
            if (TextUtils.isEmpty(id)) id = item.optString("id", "")
            return id
        }'''
new_anime_id = '''        // [58v2] 多结果选 animeId：年份一致优先，其次标题完全一致
        private fun findAnimeId(body: String, name: String, year: Int): String {
            val candidates = sortedAnimes(JSONObject(body), name, year)
            if (candidates.isEmpty()) return ""
            val yearHit = candidates.firstOrNull { it.first >= 100 }
            val item = (yearHit ?: candidates[0]).second
            var id = item.optString("animeId", "")
            if (TextUtils.isEmpty(id)) id = item.optString("id", "")
            return id
        }'''
s = rep(s, old_anime_id, new_anime_id, "findAnimeId")

# ---- findEpisode 拆出单部匹配 ----
s = rep(s, '''            val obj = JSONObject(body)
            val episodeList = findEpisodeList(obj) ?: return null
            val episodes = episodeList.episodes
            if (episodes == null || episodes.length() <= 0) return null
''',
'''            val obj = JSONObject(body)
            val episodeList = findEpisodeList(obj) ?: return null
            return findEpisodeInList(episodeList, episode, allowMovieFallback) // [58v2]
        }

        // [58v2] 单部剧的集匹配（多结果逐部调用）
        private fun findEpisodeInList(episodeList: EpisodeList, episode: String?, allowMovieFallback: Boolean): EpisodeMatch? {
            val episodes = episodeList.episodes
            if (episodes == null || episodes.length() <= 0) return null
''', "findEpisode 拆分")

# ---- 多结果逐部匹配，年份命中只在命中里选 ----
old_from = '''        private fun findEpisodeFromSearchEpisodes(body: String, episode: String?): EpisodeMatch? {
            val match = findEpisode(body, episode, false)
            if (match != null) return match
'''
new_from = '''        // [58v2] 多结果按年份/标题排序逐部匹配；有年份命中时不落到别的年份
        private fun findEpisodeFromSearchEpisodes(body: String, episode: String?, name: String, year: Int): EpisodeMatch? {
            val candidates = sortedAnimes(JSONObject(body), name, year)
            if (candidates.isNotEmpty()) {
                val pool = if (candidates.any { it.first >= 100 }) candidates.filter { it.first >= 100 } else candidates
                for ((_, anime) in pool) {
                    val episodes = anime.optJSONArray("episodes") ?: continue
                    if (episodes.length() <= 0) continue
                    val match = findEpisodeInList(EpisodeList(episodes, isMovieType(anime)), episode, false)
                    if (match != null) return match
                }
            } else {
                val match = findEpisode(body, episode, false)
                if (match != null) return match
            }
'''
s = rep(s, old_from, new_from, "findEpisodeFromSearchEpisodes")

# ---- 清洗去尾部年份（年份另行保留为选片提示） ----
s = rep(s, r'''            s = s.replace(Regex("\\s+\\d{1,3}$"), "").trim()
            return if (s.isEmpty()) name.trim() else s''',
r'''            s = s.replace(Regex("\\s+\\d{1,3}$"), "").trim()
            s = s.replace(Regex("\\s*(19|20)\\d{2}\\s*$"), "").trim() // [58v2]
            return if (s.isEmpty()) name.trim() else s''',
    "cleanDanmuName 去年份")

# ---- 年份提取/标题归一/选片排序 helper ----
anchor = "        // [58v1] 正片/全集类集名"
helpers = r'''        // [58v2] 年份提示：剧名/集名里的年份（爱情来了2026 [1.01GB] 01.mp4 -> 2026）
        private fun extractDanmuYear(name: String?, episode: String?): Int {
            for (text in listOf(name, episode)) {
                if (text.isNullOrEmpty()) continue
                val m = Regex("(19|20)\\d{2}").find(text) ?: continue
                val y = m.value.toIntOrNull() ?: continue
                if (y in 1900..2099) return y
            }
            return -1
        }

        // [58v2] 结果标题归一：去 (年份)【类型】from 来源，只留剧名比对
        private fun normalizeAnimeTitle(title: String?): String {
            if (title.isNullOrEmpty()) return ""
            var s = title
            s = s.replace(Regex("\\((19|20)\\d{2}\\)"), " ")
            s = s.replace(Regex("【[^】]*】"), " ")
            s = s.replace(Regex("(?i)\\s+from\\s+.*$"), " ")
            return cleanDanmuName(s).replace(" ", "")
        }

        // [58v2] 多结果选片分：年份一致 100 > 标题完全一致 50 > 标题包含 10
        private fun animeScore(anime: JSONObject, name: String, year: Int): Int {
            var score = 0
            val title = firstString(anime, "animeTitle", "title", "name")
            if (year > 0) {
                val titleYear = Regex("\\((19|20)\\d{2}\\)").find(title)?.value?.filter { it.isDigit() }?.toIntOrNull()
                val startYear = anime.optString("startDate", "").take(4).toIntOrNull()
                if (titleYear == year || startYear == year) score += 100
            }
            val norm = normalizeAnimeTitle(title)
            val want = name.replace(" ", "")
            if (want.isNotEmpty() && norm == want) score += 50
            else if (want.isNotEmpty() && norm.contains(want)) score += 10
            return score
        }

        // [58v2] 候选剧按选片分降序（同分保持接口原序）
        private fun sortedAnimes(obj: JSONObject, name: String, year: Int): List<Pair<Int, JSONObject>> {
            var animes = obj.optJSONArray("animes")
            if (animes == null) animes = obj.optJSONArray("anime")
            if (animes == null) animes = obj.optJSONArray("data")
            if (animes == null) return emptyList()
            val list = mutableListOf<Pair<Int, JSONObject>>()
            for (i in 0 until animes.length()) {
                val item = animes.optJSONObject(i) ?: continue
                list.add(Pair(animeScore(item, name, year), item))
            }
            return list.sortedByDescending { it.first }
        }

'''
s = rep(s, anchor, helpers + anchor, "v2 helper")

for k in ["[58v2]", "extractDanmuYear", "sortedAnimes", "findEpisodeInList", "normalizeAnimeTitle"]:
    if k not in s: die("写入后缺 " + k)
pathlib.Path(P).write_text(s, encoding="utf-8")
print("[58v2] OK")
PYEOF
