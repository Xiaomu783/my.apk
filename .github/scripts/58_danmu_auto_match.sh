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

# [58v3] 全面审计一次性修：生万物第1集自动不出、手动有。
# 实测接口：search/episodes?anime=生万物&episode=1 回 1 部国产剧 ep1 id=10002，
#   comment/10002 回 404（服务端 episodeId 是内存映射的合成 id，跨 isolate 失效）；
#   不带 episode 回 2 部（国产剧/电视剧）id 又不同。旧链匹配成功后 comment
#   失败直接 return null，不试其他候选、不回落，自动整链静默失败。
# 修复：候选集逐个试 comment、全失败继续回落（空集数重搜->search/anime->
#   bangumi 多候选）；剧名清洗补季/集号/别名/标点/点分隔文件名；集数补
#   EP01/S01E02/中文数字/上下；选片补季提示；contains 防 "1" 误命中第10集。
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[58v3] ERROR " + m); sys.exit(1)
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
if "[58v3]" in s:
    for k in ["findEpisodeMatches", "extractDanmuSeason", "findAnimeIds"]:
        if k not in s: die("已标记但缺 " + k)
    print("[58v3] 已应用，跳过"); sys.exit(0)
if "[58v2]" not in s: die("缺 58v2，先跑 v1/v2")

# ---- 季提示接线 ----
s = rep(s, "            val danmuYear = extractDanmuYear(name, episode) // [58v2]\n",
    "            val danmuYear = extractDanmuYear(name, episode) // [58v2]\n"
    "            val danmuSeason = extractDanmuSeason(name, episode) // [58v3]\n", "danmuSeason")
s = rep(s, "searchBuiltinAnime(baseUrl, simpleName, simpleEpisode, danmuYear, seq) // [58v2]",
    "searchBuiltinAnime(baseUrl, simpleName, simpleEpisode, danmuYear, danmuSeason, seq) // [58v3]",
    "searchBuiltinAnime 调用", n=3)
s = rep(s, "private suspend fun searchBuiltinAnime(baseUrl: String, name: String, episode: String, year: Int, seq: Int): String? { // [58v2]",
    "private suspend fun searchBuiltinAnime(baseUrl: String, name: String, episode: String, year: Int, season: Int, seq: Int): String? { // [58v3]",
    "searchBuiltinAnime 签名")
s = rep(s, "private suspend fun loadBuiltinBangumi(baseUrl: String, animeId: String, episode: String, seq: Int): String? {",
    "private suspend fun loadBuiltinBangumi(baseUrl: String, animeId: String, name: String, episode: String, year: Int, season: Int, seq: Int): String? { // [58v3]",
    "loadBuiltinBangumi 签名")

# ---- searchBuiltin：候选逐个试 comment，全失败继续回落 ----
old_seg = '''            val episodeMatch = try {
                findEpisodeFromSearchEpisodes(body, simpleEpisode, simpleName, danmuYear) // [58v2]
            } catch (th: Throwable) {
                AppLog.e("echo-danmaku builtin episode parse error: " + th.message)
                val nextMode = nextEpisodeQueryMode(simpleEpisode, queryMode)
                return if (nextMode >= 0) searchBuiltin(apiUrl, name, episode, seq, nextMode)
                else searchBuiltinAnime(baseUrl, simpleName, simpleEpisode, danmuYear, danmuSeason, seq) // [58v3]
            }
            if (episodeMatch != null && !TextUtils.isEmpty(episodeMatch.id)) {
                return loadBuiltinComment(baseUrl, simpleName, simpleEpisode, episodeMatch, seq)
            }
            if (isSearchEpisodesMovieResult(body)) {
                AppLog.i("echo-danmaku builtin movie result not matched, skip anime fallback")
                return null
            }'''
new_seg = '''            val episodeMatches = try {
                findEpisodeMatches(body, simpleEpisode, simpleName, danmuYear, danmuSeason) // [58v3]
            } catch (th: Throwable) {
                AppLog.e("echo-danmaku builtin episode parse error: " + th.message)
                val nextMode = nextEpisodeQueryMode(simpleEpisode, queryMode)
                return if (nextMode >= 0) searchBuiltin(apiUrl, name, episode, seq, nextMode)
                else searchBuiltinAnime(baseUrl, simpleName, simpleEpisode, danmuYear, danmuSeason, seq) // [58v3]
            }
            // [58v3] 合成 episodeId 可能失效（comment 404/空），逐个候选试，全失败继续回落
            for (episodeMatch in episodeMatches) {
                if (TextUtils.isEmpty(episodeMatch.id)) continue
                val xml = loadBuiltinComment(baseUrl, simpleName, simpleEpisode, episodeMatch, seq)
                if (!xml.isNullOrEmpty()) return xml
            }
            if (episodeMatches.isEmpty() && isSearchEpisodesMovieResult(body)) {
                AppLog.i("echo-danmaku builtin movie result not matched, skip anime fallback")
                return null
            }'''
s = rep(s, old_seg, new_seg, "searchBuiltin 候选回落")

# ---- searchBuiltinAnime：多 animeId 逐个试 bangumi ----
old_anime_seg = '''            val animeId = try {
                findAnimeId(body, name, year) // [58v2]
            } catch (th: Throwable) {
                AppLog.e("echo-danmaku builtin anime parse error: " + th.message)
                return null
            }
            if (TextUtils.isEmpty(animeId)) return null
            return loadBuiltinBangumi(baseUrl, animeId, episode, seq)'''
new_anime_seg = '''            val animeIds = try {
                findAnimeIds(body, name, year, season) // [58v3]
            } catch (th: Throwable) {
                AppLog.e("echo-danmaku builtin anime parse error: " + th.message)
                return null
            }
            for (animeId in animeIds) {
                if (TextUtils.isEmpty(animeId)) continue
                val xml = loadBuiltinBangumi(baseUrl, animeId, name, episode, year, season, seq)
                if (!xml.isNullOrEmpty()) return xml
            }
            return null'''
s = rep(s, old_anime_seg, new_anime_seg, "searchBuiltinAnime 多候选")

# ---- loadBuiltinBangumi：候选逐个试 comment ----
old_bangumi_seg = '''            val episodeMatch = try {
                findEpisode(body, episode)
            } catch (th: Throwable) {
                AppLog.e("echo-danmaku builtin bangumi parse error: " + th.message)
                return null
            }
            if (episodeMatch == null || TextUtils.isEmpty(episodeMatch.id)) return null
            return loadBuiltinComment(baseUrl, "", episode, episodeMatch, seq)'''
new_bangumi_seg = '''            val episodeMatches = try {
                findEpisodeMatches(body, episode, name, year, season) // [58v3]
            } catch (th: Throwable) {
                AppLog.e("echo-danmaku builtin bangumi parse error: " + th.message)
                return null
            }
            for (episodeMatch in episodeMatches) {
                if (TextUtils.isEmpty(episodeMatch.id)) continue
                val xml = loadBuiltinComment(baseUrl, "", episode, episodeMatch, seq)
                if (!xml.isNullOrEmpty()) return xml
            }
            return null'''
s = rep(s, old_bangumi_seg, new_bangumi_seg, "loadBuiltinBangumi 多候选")

# ---- findAnimeId -> findAnimeIds（年份命中池优先，逐个试） ----
old_ids = '''        // [58v2] 多结果选 animeId：年份一致优先，其次标题完全一致
        private fun findAnimeId(body: String, name: String, year: Int): String {
            val candidates = sortedAnimes(JSONObject(body), name, year)
            if (candidates.isEmpty()) return ""
            val yearHit = candidates.firstOrNull { it.first >= 100 }
            val item = (yearHit ?: candidates[0]).second
            var id = item.optString("animeId", "")
            if (TextUtils.isEmpty(id)) id = item.optString("id", "")
            return id
        }'''
new_ids = '''        // [58v3] 多结果 animeId 列表：年份命中池优先，comment 失败逐个试下一个
        private fun findAnimeIds(body: String, name: String, year: Int, season: Int): List<String> {
            val candidates = sortedAnimes(JSONObject(body), name, year, season)
            if (candidates.isEmpty()) return emptyList()
            val pool = if (candidates.any { it.first >= 100 }) candidates.filter { it.first >= 100 } else candidates
            val ids = mutableListOf<String>()
            for ((_, item) in pool) {
                var id = item.optString("animeId", "")
                if (TextUtils.isEmpty(id)) id = item.optString("id", "")
                if (id.isNotEmpty() && id !in ids) ids.add(id)
            }
            return ids
        }'''
s = rep(s, old_ids, new_ids, "findAnimeIds")

# ---- findEpisodeInList：contains 防误命中 + 位置回落 ----
s = rep(s, "                if (!episode.isNullOrEmpty() && !title.isNullOrEmpty() && title.contains(episode)) {",
    "                if (!episode.isNullOrEmpty() && episode.length >= 3 && !title.isNullOrEmpty() && title.contains(episode)) { // [58v3]",
    "contains 守卫")
s = rep(s, "            if (TextUtils.isEmpty(episode)) return first\n",
    "            // [58v3] 集名无数字可解析时按位置取（列表完整且标题无集号）\n"
    "            if (targetNumber > 0 && targetNumber <= episodes.length()) {\n"
    "                val posItem = episodes.optJSONObject(targetNumber - 1)\n"
    "                if (posItem != null) {\n"
    "                    val posId = firstString(posItem, \"episodeId\", \"id\")\n"
    "                    val posTitle = firstString(posItem, \"episodeTitle\", \"title\", \"name\")\n"
    "                    if (posId.isNotEmpty() && extractNumber(posTitle) <= 0) return EpisodeMatch(posId, posTitle, targetNumber)\n"
    "                }\n"
    "            }\n"
    "            if (TextUtils.isEmpty(episode)) return first\n",
    "位置回落")

# ---- 多结果候选列表 ----
old_from = '''        // [58v2] 多结果按年份/标题排序逐部匹配；有年份命中时不落到别的年份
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
            val movieFallback = findMovieFallback(JSONObject(body), episode)
            if (movieFallback != null) {
                AppLog.i("echo-danmaku episodes movie fallback episode: " + safeLog(movieFallback.title) + ", episodeId: " + movieFallback.id)
            }
            return movieFallback
        }'''
new_from = '''        // [58v3] 多结果候选集列表：按年份/季/标题排序，comment 失败逐个试
        private fun findEpisodeMatches(body: String, episode: String?, name: String, year: Int, season: Int): List<EpisodeMatch> {
            val matches = mutableListOf<EpisodeMatch>()
            val candidates = sortedAnimes(JSONObject(body), name, year, season)
            if (candidates.isNotEmpty()) {
                val pool = if (candidates.any { it.first >= 100 }) candidates.filter { it.first >= 100 } else candidates
                for ((_, anime) in pool) {
                    val episodes = anime.optJSONArray("episodes") ?: continue
                    if (episodes.length() <= 0) continue
                    val match = findEpisodeInList(EpisodeList(episodes, isMovieType(anime)), episode, false)
                    if (match != null && matches.none { it.id == match.id }) matches.add(match)
                }
            } else {
                val match = findEpisode(body, episode, false)
                if (match != null) matches.add(match)
            }
            val movieFallback = findMovieFallback(JSONObject(body), episode)
            if (movieFallback != null && matches.none { it.id == movieFallback.id }) matches.add(movieFallback)
            return matches
        }'''
s = rep(s, old_from, new_from, "findEpisodeMatches")

# ---- 类型：film 也算电影（电视剧/国产剧/韩剧/综艺/动漫不含"电影"天然排除） ----
s = rep(s, 'return type.contains("\\u7535\\u5f71") || type.equals("movie", true)',
    'return type.contains("\\u7535\\u5f71") || type.equals("movie", true) || type.equals("film", true) // [58v3]',
    "isMovieTypeText film")

# ---- 剧名清洗 v3 ----
old_clean = r'''        // [58v1] 清洗剧名噪音：[861.58MB]、清晰度、扩展名、尾部集号等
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
            s = s.replace(Regex("\\s*(19|20)\\d{2}\\s*$"), "").trim() // [58v2]
            return if (s.isEmpty()) name.trim() else s
        }'''
new_clean = r'''        // [58v3] 清洗剧名：大小/年份/清晰度/集号/季/别名/标点/点分隔文件名
        private fun cleanDanmuName(name: String): String {
            var s = name
            // 别名：取第一段（生万物/别名 -> 生万物），段太短则保留全名
            val aliasParts = s.split("/", "／")
            if (aliasParts.size > 1 && aliasParts[0].trim().length >= 2) s = aliasParts[0]
            s = s.replace(Regex("\\[[^\\]]*\\]"), " ")
            s = s.replace(Regex("\u3010[^\u3011]*\u3011"), " ")
            s = s.replace(Regex("[\\(（][^\\)）]*\\d[^\\)）]*[\\)）]"), " ")
            s = s.replace(Regex("[《》「」『』“”\"']"), " ")
            s = s.replace(Regex("(?i)\\.(mp4|mkv|avi|mov|flv|ts|m3u8|rmvb|wmv)\\b"), " ")
            s = s.replace(Regex("[._]+"), " ")
            s = s.replace(Regex("(?i)\\b\\d+(\\.\\d+)?\\s*(mb|gb|kb|tb)\\b"), " ")
            s = s.replace(Regex("(?i)\\b(4k|8k|1080p|720p|480p|360p|2160p|hdr10|hdr|web-?dl|webrip|hdrip|dvdrip|bluray|bdrip|x264|x265|h264|h265|hevc|avc|aac|ac3|dts|10bit|fps\\d+)\\b"), " ")
            s = s.replace(Regex("\\b\\d{3,4}\\s*[xX]\\s*\\d{3,4}\\b"), " ")
            s = s.replace(Regex("(?i)\\bS\\d{1,2}E\\d{1,3}\\b"), " ")
            s = s.replace(Regex("(?i)\\bEP?\\d{1,3}\\b"), " ")
            s = s.replace(Regex("第\\s*[0-9一二三四五六七八九十百]+\\s*[集话期回]"), " ")
            s = s.replace(Regex("第\\s*[0-9一二三四五六七八九十]+\\s*[季部]"), " ")
            s = s.replace(Regex("(?i)\\bSeason\\s*\\d{1,2}\\b"), " ")
            s = s.replace(Regex("\\s+"), " ").trim()
            s = s.replace(Regex("^[\\s|/\\\\:：·\\-]+"), "").replace(Regex("[\\s|/\\\\:：·\\-]+$"), "")
            s = s.replace(Regex("\\s+\\d{1,3}$"), "").trim()
            s = s.replace(Regex("(?<=[\u4e00-\u9fa5])\\d{1,3}$"), "").trim()
            s = s.replace(Regex("\\s*(19|20)\\d{2}\\s*$"), "").trim()
            s = s.replace(Regex("\\s+"), " ").trim()
            return if (s.isEmpty()) name.trim() else s
        }'''
s = rep(s, old_clean, new_clean, "cleanDanmuName v3")

# ---- 选片分补季 + sortedAnimes 签名 ----
old_score = r'''        // [58v2] 多结果选片分：年份一致 100 > 标题完全一致 50 > 标题包含 10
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
        }'''
new_score = r'''        // [58v3] 选片分：年份 100 > 季 80（季不符 -80）> 标题完全一致 50 > 包含 10
        private fun animeScore(anime: JSONObject, name: String, year: Int, season: Int): Int {
            var score = 0
            val title = firstString(anime, "animeTitle", "title", "name")
            if (year > 0) {
                val titleYear = Regex("\\((19|20)\\d{2}\\)").find(title)?.value?.filter { it.isDigit() }?.toIntOrNull()
                val startYear = anime.optString("startDate", "").take(4).toIntOrNull()
                if (titleYear == year || startYear == year) score += 100
            }
            if (season > 0) {
                val candSeason = extractDanmuSeason(title, null)
                if (candSeason == season) score += 80
                else if (candSeason > 0) score -= 80
            }
            val norm = normalizeAnimeTitle(title)
            val want = name.replace(" ", "")
            if (want.isNotEmpty() && norm == want) score += 50
            else if (want.isNotEmpty() && norm.contains(want)) score += 10
            return score
        }'''
s = rep(s, old_score, new_score, "animeScore v3")
s = rep(s, "private fun sortedAnimes(obj: JSONObject, name: String, year: Int): List<Pair<Int, JSONObject>> {",
    "private fun sortedAnimes(obj: JSONObject, name: String, year: Int, season: Int): List<Pair<Int, JSONObject>> { // [58v3]",
    "sortedAnimes 签名")
s = rep(s, "list.add(Pair(animeScore(item, name, year), item))",
    "list.add(Pair(animeScore(item, name, year, season), item)) // [58v3]", "animeScore 调用")

# ---- 季/中文数字 helper ----
anchor = "        // [58v1] 正片/全集类集名"
helpers = r'''        // [58v3] 中文数字（一..九十九），解析不了回 -1
        private fun chineseNumber(text: String): Int {
            val digits = mapOf('一' to 1, '二' to 2, '两' to 2, '三' to 3, '四' to 4, '五' to 5,
                    '六' to 6, '七' to 7, '八' to 8, '九' to 9)
            val t = text.trim()
            if (t.isEmpty()) return -1
            t.toIntOrNull()?.let { return it }
            if (t == "十") return 10
            val tenIdx = t.indexOf('十')
            if (tenIdx >= 0) {
                val tens = if (tenIdx == 0) 1 else digits[t[tenIdx - 1]] ?: return -1
                val ones = if (tenIdx == t.length - 1) 0 else digits[t[tenIdx + 1]] ?: return -1
                return tens * 10 + ones
            }
            return digits[t[0]] ?: -1
        }

        // [58v3] 季提示：第X季/部、Sxx、Season x
        private fun extractDanmuSeason(name: String?, episode: String?): Int {
            for (text in listOf(name, episode)) {
                if (text.isNullOrEmpty()) continue
                Regex("第\\s*([0-9一二三四五六七八九十]+)\\s*[季部]").find(text)?.let {
                    val v = chineseNumber(it.groupValues[1]); if (v > 0) return v
                }
                Regex("(?i)\\bS(\\d{1,2})E\\d{1,3}\\b").find(text)?.let {
                    return it.groupValues[1].toIntOrNull() ?: -1
                }
                Regex("(?i)\\bSeason\\s*(\\d{1,2})\\b").find(text)?.let {
                    return it.groupValues[1].toIntOrNull() ?: -1
                }
            }
            return -1
        }

'''
s = rep(s, anchor, helpers + anchor, "v3 helper")

# ---- 集数提取 v3 ----
old_extract = r'''        // [58v1] 集数提取：优先"第X集"，剔除大小/清晰度/年份/分辨率噪音，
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
new_extract = r'''        // [58v3] 集数提取：S01E02/第X集(中文数字)/EP01/上下优先，剔噪音不拼接
        private fun extractNumber(text: String?): Int {
            if (text.isNullOrEmpty()) return -1
            val trimmed = text.trim()
            if (trimmed == "上" || trimmed == "上集" || trimmed == "上部") return 1
            if (trimmed == "下" || trimmed == "下集" || trimmed == "下部") return 2
            Regex("(?i)\\bS\\d{1,2}E(\\d{1,3})\\b").find(text)?.let {
                return it.groupValues[1].toIntOrNull() ?: -1
            }
            Regex("第\\s*([0-9一二三四五六七八九十百]+)\\s*[集话期回]").find(text)?.let {
                val v = chineseNumber(it.groupValues[1]); if (v > 0) return v
            }
            Regex("(?i)\\bEP?0*(\\d{1,3})\\b").find(text)?.let {
                val v = it.groupValues[1].toIntOrNull() ?: -1; if (v > 0) return v
            }
            var s = text
            s = s.replace(Regex("\\[[^\\]]*\\]"), " ")
            s = s.replace(Regex("(?i)\\d+(\\.\\d+)?\\s*(mb|gb|kb|tb)\\b"), " ")
            s = s.replace(Regex("(?i)\\b(4k|8k|1080p|720p|480p|2160p)\\b"), " ")
            s = s.replace(Regex("\\b\\d{3,4}\\s*[xX]\\s*\\d{3,4}\\b"), " ")
            s = s.replace(Regex("(?i)\\.(mp4|mkv|avi|mov|flv|ts|m3u8)\\b"), " ")
            s = s.replace(Regex("\\b(19|20)\\d{2}\\b"), " ")
            s = s.replace(Regex("\\b\\d{8}\\b"), " ")
            val nums = Regex("\\d{1,3}").findAll(s).mapNotNull { it.value.toIntOrNull() }.filter { it > 0 }.toList()
            if (nums.isNotEmpty()) return nums.last()
            val cn = chineseNumber(trimmed)
            return if (cn > 0) cn else -1
        }'''
s = rep(s, old_extract, new_extract, "extractNumber v3")

for k in ["[58v3]", "findEpisodeMatches", "extractDanmuSeason", "findAnimeIds", "chineseNumber"]:
    if k not in s: die("写入后缺 " + k)
if "findEpisodeFromSearchEpisodes" in s: die("旧 findEpisodeFromSearchEpisodes 未清")
pathlib.Path(P).write_text(s, encoding="utf-8")
print("[58v3] OK")
PYEOF

# [58v4] 深查一次改完：合成 episodeId 跨 isolate 失效是主因，集 url 无状态直取绕开。
# 1) EpisodeMatch 带集 url，http url 优先 GET /api/v2/comment?url=...&format=json，
#    失败重试一次再回落 id；手动列表同理（DanmuSearchResult 加 fallbackUrl）。
# 2) 候选池收紧：标题完全一致/年份命中池优先，候选封顶 4，防逐个试拖慢/误命中。
# 3) commentJsonToXml 有效弹幕 0 条返回空（旧版回 "<i></i>" 非空，误判成功停回落）。
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[58v4] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label, n=1):
    c = s.count(old)
    if c != n: die("%s 锚点异常（期望 %d，实际 %d）" % (label, n, c))
    return s.replace(old, new)

P = "app/src/main/java/com/github/avbox/osc/api/DanmakuApi.kt"
B = "app/src/main/java/com/github/avbox/osc/bean/DanmuSearchResult.kt"
s = read(P)
b = read(B)
if "[58v4]" in s and "[58v4]" in b:
    for k in ["fetchCommentXml", "candidatePool", "fallbackUrl"]:
        if k not in s: die("已标记但缺 " + k)
    print("[58v4] 已应用，跳过"); sys.exit(0)
if "[58v3]" not in s: die("缺 58v3，先跑 v1-v3")

if "[58v4]" not in s:
    # ---- EpisodeMatch 带集 url ----
    s = rep(s,
        "    private class EpisodeMatch(@JvmField val id: String, @JvmField val title: String, @JvmField val number: Int)",
        "    private class EpisodeMatch(@JvmField val id: String, @JvmField val title: String, @JvmField val number: Int, @JvmField val url: String = \"\") // [58v4]",
        "EpisodeMatch url 字段")

    # ---- 手动列表加载：url 直取重试一次，再回落 id ----
    old_load = '''            return withContext(Dispatchers.IO) {
                val body = try {
                    requestText(OkHttp.newCall(OkHttp.client(BUILTIN_TIMEOUT), result.url, TAG), seq, true)
                } catch (e: CancellationException) {
                    throw e
                } catch (th: Throwable) {
                    ensureCurrent(seq)
                    throw DanmakuException(errorMessage(th))
                }
                val danmu = try {
                    commentJsonToXml(body)
                } catch (th: Throwable) {
                    ensureCurrent(seq)
                    throw DanmakuException(errorMessage(th))
                }
                if (TextUtils.isEmpty(danmu)) throw DanmakuException(str(R.string.danmu_content_empty))
                danmu
            }'''
    new_load = '''            return withContext(Dispatchers.IO) {
                // [58v4] 集 url 无状态直取优先，失败重试一次，再回落合成 id
                val urls = mutableListOf(result.url)
                if (result.fallbackUrl.isNotEmpty() && result.fallbackUrl != result.url) urls.add(result.fallbackUrl)
                var lastError: Throwable? = null
                for (u in urls) {
                    val attempts = if (u.contains("/api/v2/comment?url=")) 2 else 1
                    for (attempt in 0 until attempts) {
                        try {
                            val body = requestText(OkHttp.newCall(OkHttp.client(BUILTIN_TIMEOUT), u, TAG), seq, true)
                            val danmu = commentJsonToXml(body)
                            if (!TextUtils.isEmpty(danmu)) return@withContext danmu
                        } catch (e: CancellationException) {
                            throw e
                        } catch (th: Throwable) {
                            ensureCurrent(seq)
                            lastError = th
                        }
                    }
                }
                if (lastError != null) throw DanmakuException(errorMessage(lastError))
                throw DanmakuException(str(R.string.danmu_content_empty))
            }'''
    s = rep(s, old_load, new_load, "loadSearchResult url 优先")

    # ---- 候选循环：id 空但有 http url 也试 ----
    s = rep(s, "                if (TextUtils.isEmpty(episodeMatch.id)) continue",
        "                if (TextUtils.isEmpty(episodeMatch.id) && !episodeMatch.url.startsWith(\"http\")) continue // [58v4]",
        "候选 url-only", n=2)

    # ---- loadBuiltinComment：url 直取重试一次再回落 id ----
    old_comment = '''        private suspend fun loadBuiltinComment(baseUrl: String, title: String, episode: String, episodeMatch: EpisodeMatch, seq: Int): String? {
            val commentUrl = baseUrl + "/api/v2/comment/" + episodeMatch.id + "?format=json"
            AppLog.i("echo-danmaku builtin load title: " + safeLog(title) +
                    ", request episode: " + safeLog(episode) +
                    ", matched episode: " + safeLog(episodeMatch.title) +
                    ", matched number: " + episodeMatch.number +
                    ", episodeId: " + episodeMatch.id)
            AppLog.i("echo-danmaku builtin comment: " + commentUrl)
            val body = try {
                requestText(OkHttp.newCall(OkHttp.client(BUILTIN_TIMEOUT), commentUrl, TAG), seq)
            } catch (e: IOException) {
                AppLog.e("echo-danmaku builtin comment error: " + e.message)
                return null
            }
            val xml = try {
                commentJsonToXml(body)
            } catch (th: Throwable) {
                AppLog.e("echo-danmaku builtin comment parse error: " + th.message)
                return null
            }
            return xml.ifEmpty { null }
        }'''
    new_comment = '''        private suspend fun loadBuiltinComment(baseUrl: String, title: String, episode: String, episodeMatch: EpisodeMatch, seq: Int): String? {
            AppLog.i("echo-danmaku builtin load title: " + safeLog(title) +
                    ", request episode: " + safeLog(episode) +
                    ", matched episode: " + safeLog(episodeMatch.title) +
                    ", matched number: " + episodeMatch.number +
                    ", episodeId: " + episodeMatch.id)
            // [58v4] 集 url 无状态直取优先（合成 id 跨 isolate 会失效），失败重试一次再回落 id
            if (episodeMatch.url.startsWith("http")) {
                val byUrl = baseUrl + "/api/v2/comment?url=" + encode(episodeMatch.url) + "&format=json"
                for (attempt in 0..1) {
                    val xml = fetchCommentXml(byUrl, seq)
                    if (!xml.isNullOrEmpty()) return xml
                }
            }
            if (TextUtils.isEmpty(episodeMatch.id)) return null
            return fetchCommentXml(baseUrl + "/api/v2/comment/" + episodeMatch.id + "?format=json", seq)
        }

        // [58v4] 拉 comment 并转 XML，失败/0 条回 null 让上层继续回落
        private suspend fun fetchCommentXml(commentUrl: String, seq: Int): String? {
            AppLog.i("echo-danmaku builtin comment: " + commentUrl)
            val body = try {
                requestText(OkHttp.newCall(OkHttp.client(BUILTIN_TIMEOUT), commentUrl, TAG), seq)
            } catch (e: IOException) {
                AppLog.e("echo-danmaku builtin comment error: " + e.message)
                return null
            }
            val xml = try {
                commentJsonToXml(body)
            } catch (th: Throwable) {
                AppLog.e("echo-danmaku builtin comment parse error: " + th.message)
                return null
            }
            return xml.ifEmpty { null }
        }'''
    s = rep(s, old_comment, new_comment, "loadBuiltinComment url 优先")

    # ---- 候选池收紧 + 封顶 4 ----
    s = rep(s,
        "            val pool = if (candidates.any { it.first >= 100 }) candidates.filter { it.first >= 100 } else candidates",
        "            val pool = candidatePool(candidates) // [58v4]",
        "candidatePool 接线", n=2)
    s = rep(s, "            return matches\n",
        "            return matches.take(4) // [58v4] 候选封顶 4\n",
        "候选封顶")
    s = rep(s, "                    if (match != null && matches.none { it.id == match.id }) matches.add(match)",
        "                    if (match != null && matches.none { it.id == match.id && it.url == match.url }) matches.add(match) // [58v4]",
        "候选去重 id+url")
    s = rep(s, "            if (movieFallback != null && matches.none { it.id == movieFallback.id }) matches.add(movieFallback)",
        "            if (movieFallback != null && matches.none { it.id == movieFallback.id && it.url == movieFallback.url }) matches.add(movieFallback) // [58v4]",
        "电影回落去重 id+url")
    anchor = "        // [58v2] 候选剧按选片分降序（同分保持接口原序）"
    helper = '''        // [58v4] 候选池收紧：年份命中(>=100)/标题完全一致(50)池优先，封顶 4
        private fun candidatePool(candidates: List<Pair<Int, JSONObject>>): List<Pair<Int, JSONObject>> {
            val strong = candidates.filter { it.first >= 50 }
            return (if (strong.isNotEmpty()) strong else candidates).take(4)
        }

'''
    s = rep(s, anchor, helper + anchor, "candidatePool helper")

    # ---- findEpisodeInList：带 url，id 空有 http url 不跳过 ----
    old_inlist = '''                val item = episodes.optJSONObject(i) ?: continue
                val id = firstString(item, "episodeId", "id")
                if (TextUtils.isEmpty(id)) continue
                val title = firstString(item, "episodeTitle", "title", "name")
                val number = parseEpisodeNumber(firstString(item, "episodeNumber", "number", "sort"))
                val match = EpisodeMatch(id, title, number)'''
    new_inlist = '''                val item = episodes.optJSONObject(i) ?: continue
                val id = firstString(item, "episodeId", "id")
                val epUrl = firstString(item, "url", "episodeUrl", "link") // [58v4]
                if (TextUtils.isEmpty(id) && !epUrl.startsWith("http")) continue
                val title = firstString(item, "episodeTitle", "title", "name")
                val number = parseEpisodeNumber(firstString(item, "episodeNumber", "number", "sort"))
                val match = EpisodeMatch(id, title, number, epUrl) // [58v4]'''
    s = rep(s, old_inlist, new_inlist, "findEpisodeInList url")
    old_pos = '''                    val posId = firstString(posItem, "episodeId", "id")
                    val posTitle = firstString(posItem, "episodeTitle", "title", "name")
                    if (posId.isNotEmpty() && extractNumber(posTitle) <= 0) return EpisodeMatch(posId, posTitle, targetNumber)'''
    new_pos = '''                    val posId = firstString(posItem, "episodeId", "id")
                    val posTitle = firstString(posItem, "episodeTitle", "title", "name")
                    val posUrl = firstString(posItem, "url", "episodeUrl", "link") // [58v4]
                    if ((posId.isNotEmpty() || posUrl.startsWith("http")) && extractNumber(posTitle) <= 0) return EpisodeMatch(posId, posTitle, targetNumber, posUrl) // [58v4]'''
    s = rep(s, old_pos, new_pos, "位置回落 url")

    # ---- findMovieFallback：带 url ----
    old_movie = '''                    val item = episodes.optJSONObject(j) ?: continue
                    val id = firstString(item, "episodeId", "id")
                    if (TextUtils.isEmpty(id)) continue
                    val title = firstString(item, "episodeTitle", "title", "name")
                    val match = EpisodeMatch(id, title, parseEpisodeNumber(firstString(item, "episodeNumber", "number", "sort")))'''
    new_movie = '''                    val item = episodes.optJSONObject(j) ?: continue
                    val id = firstString(item, "episodeId", "id")
                    val epUrl = firstString(item, "url", "episodeUrl", "link") // [58v4]
                    if (TextUtils.isEmpty(id) && !epUrl.startsWith("http")) continue
                    val title = firstString(item, "episodeTitle", "title", "name")
                    val match = EpisodeMatch(id, title, parseEpisodeNumber(firstString(item, "episodeNumber", "number", "sort")), epUrl) // [58v4]'''
    s = rep(s, old_movie, new_movie, "findMovieFallback url")

    # ---- commentJsonToXml：有效 0 条返回空 ----
    s = rep(s, "            val builder = StringBuilder()\n            builder.append(\"<i>\")",
        "            val builder = StringBuilder()\n            var count = 0 // [58v4]\n            builder.append(\"<i>\")",
        "comment 计数")
    old_append = '''                builder.append("<d p=\\"").append(escapeXml(normalizeDanmakuParam(param))).append("\\">")
                        .append(escapeXml(text)).append("</d>")'''
    new_append = '''                builder.append("<d p=\\"").append(escapeXml(normalizeDanmakuParam(param))).append("\\">")
                        .append(escapeXml(text)).append("</d>")
                count++ // [58v4]'''
    s = rep(s, old_append, new_append, "comment 计数累加")
    s = rep(s, "            builder.append(\"</i>\")\n            val xml = builder.toString()",
        "            if (count == 0) return \"\" // [58v4] 0 条有效弹幕返回空，继续回落\n            builder.append(\"</i>\")\n            val xml = builder.toString()",
        "comment 0 条返回空")

    # ---- 手动列表：url 直取优先，id 作 fallback ----
    old_manual = '''                val episode = episodes.optJSONObject(i) ?: continue
                val id = firstString(episode, "episodeId", "id")
                if (TextUtils.isEmpty(id)) continue
                val episodeName = firstString(episode, "episodeTitle", "title", "name")
                var name = if (TextUtils.isEmpty(animeName)) episodeName else animeName + " " + episodeName
                if (TextUtils.isEmpty(name)) name = id
                val url = baseUrl + "/api/v2/comment/" + id + "?format=json"
                results.add(DanmuSearchResult(name, url, true))'''
    new_manual = '''                val episode = episodes.optJSONObject(i) ?: continue
                val id = firstString(episode, "episodeId", "id")
                val epUrl = firstString(episode, "url", "episodeUrl", "link") // [58v4]
                if (TextUtils.isEmpty(id) && !epUrl.startsWith("http")) continue
                val episodeName = firstString(episode, "episodeTitle", "title", "name")
                var name = if (TextUtils.isEmpty(animeName)) episodeName else animeName + " " + episodeName
                if (TextUtils.isEmpty(name)) name = if (id.isNotEmpty()) id else epUrl
                val idUrl = if (TextUtils.isEmpty(id)) "" else baseUrl + "/api/v2/comment/" + id + "?format=json"
                val url = if (epUrl.startsWith("http")) baseUrl + "/api/v2/comment?url=" + encode(epUrl) + "&format=json" else idUrl // [58v4]
                results.add(DanmuSearchResult(name, url, true, if (url == idUrl) "" else idUrl)) // [58v4]'''
    s = rep(s, old_manual, new_manual, "手动列表 url 优先")

    for k in ["[58v4]", "fetchCommentXml", "candidatePool", "comment?url=", "fallbackUrl"]:
        if k not in s: die("写入后缺 " + k)
    pathlib.Path(P).write_text(s, encoding="utf-8")

if "[58v4]" not in b:
    b = rep(b,
        "class DanmuSearchResult(name: String?, url: String?, isBuiltIn: Boolean) {",
        "class DanmuSearchResult(name: String?, url: String?, isBuiltIn: Boolean, fallbackUrl: String? = null) { // [58v4]",
        "DanmuSearchResult fallbackUrl 参数")
    b = rep(b, "    private val builtIn: Boolean = isBuiltIn\n",
        "    private val builtIn: Boolean = isBuiltIn\n    private val rawFallbackUrl: String? = fallbackUrl // [58v4]\n",
        "DanmuSearchResult fallbackUrl 字段")
    b = rep(b, "    val url: String\n        get() = rawUrl ?: \"\"\n",
        "    val url: String\n        get() = rawUrl ?: \"\"\n\n    val fallbackUrl: String // [58v4]\n        get() = rawFallbackUrl ?: \"\"\n",
        "DanmuSearchResult fallbackUrl 属性")
    if "[58v4]" not in b: die("bean 写入后缺标记")
    pathlib.Path(B).write_text(b, encoding="utf-8")

print("[58v4] OK")
PYEOF

# [58v5] 此刻的生活（臻彩）自动不出：括号噪音词未清（选片分 0）、
# 腾讯 by-url 首拉慢（实测 12s/19971 条/1.9MB）20s 超时易断、2 万条全量解析过载。
# 1) cleanDanmuName 清括号噪音词（臻彩/真彩/国配/中字等，与服务端 TITLE_NOISE_FILTER 对齐）
# 2) comment 拉取超时 20s -> 60s（by-url 上游分片拉取慢）
# 3) commentJsonToXml 等间隔采样封顶 8000 条，防解析/渲染过载
python3 - <<'PYEOF'
import pathlib, sys
def die(m):
    print("[58v5] ERROR " + m); sys.exit(1)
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
if "[58v5]" in s:
    for k in ["臻彩", "COMMENT_TIMEOUT", "8000"]:
        if k not in s: die("已标记但缺 " + k)
    print("[58v5] 已应用，跳过"); sys.exit(0)
if "[58v4]" not in s: die("缺 58v4，先跑 v1-v4")
s = rep(s,
    '            s = s.replace(Regex("[\\\\(（][^\\\\)）]*\\\\d[^\\\\)）]*[\\\\)）]"), " ")',
    '            s = s.replace(Regex("[\\\\(（\\\\[［【](?:臻彩|真彩|高清|标清|超清|国配|中配|日配|粤语|原声|台配|无修|未删减|完整版|日语版|国语版|英语版|中字|字幕|助听|原版)[\\\\)）\\\\]］】]"), " ") // [58v5]\n'
    '            s = s.replace(Regex("[\\\\(（][^\\\\)）]*\\\\d[^\\\\)）]*[\\\\)）]"), " ")',
    "括号噪音词清洗")
s = rep(s,
    "        private val BUILTIN_TIMEOUT = TimeUnit.SECONDS.toMillis(20)",
    "        private val BUILTIN_TIMEOUT = TimeUnit.SECONDS.toMillis(20)\n        private val COMMENT_TIMEOUT = TimeUnit.SECONDS.toMillis(60) // [58v5] by-url 上游拉取慢",
    "COMMENT_TIMEOUT 常量")
s = rep(s,
    "                requestText(OkHttp.newCall(OkHttp.client(BUILTIN_TIMEOUT), commentUrl, TAG), seq)",
    "                requestText(OkHttp.newCall(OkHttp.client(COMMENT_TIMEOUT), commentUrl, TAG), seq) // [58v5]",
    "fetchCommentXml 超时")
s = rep(s,
    "                            val body = requestText(OkHttp.newCall(OkHttp.client(BUILTIN_TIMEOUT), u, TAG), seq, true)",
    "                            val body = requestText(OkHttp.newCall(OkHttp.client(COMMENT_TIMEOUT), u, TAG), seq, true) // [58v5]",
    "手动列表超时")
s = rep(s,
    "            for (i in 0 until comments.length()) {",
    "            val step = if (comments.length() > 8000) comments.length() / 8000 + 1 else 1 // [58v5] 等间隔采样封顶\n"
    "            for (i in 0 until comments.length() step step) { // [58v5]",
    "弹幕采样封顶")
for k in ["[58v5]", "臻彩", "COMMENT_TIMEOUT"]:
    if k not in s: die("写入后缺 " + k)
pathlib.Path(P).write_text(s, encoding="utf-8")
print("[58v5] OK")
PYEOF

# [58v6] 弹幕出得快：串行回落链太慢（候选逐个试、by-url 重试两次才试 id、
# 搜索 20s 超时还重试两次、候选 comment 全失败又空集数重搜一遍）。
# 1) 候选 comment 错峰竞速：首候选立即直取，后续每 1.2s 错峰启动，
#    首个成功即返回并取消其余；候选按 url+id 去重封顶 4，避免重复请求。
# 2) by-url 与合成 id 错峰竞速（id 晚 0.8s 启动），都失败才 by-url 重试一次（缓存）。
# 3) 超时分档：搜索/详情 20s -> 10s，搜索重试 2 次 -> 1 次、间隔 1.5s -> 0.5s；
#    comment 保持 60s 长超时（上游拉取慢）。
# 4) 已有候选但 comment 全失败时不再空集数重搜，直接走 anime 回落。
python3 - <<'PYEOF'
import pathlib, sys
def die(m):
    print("[58v6] ERROR " + m); sys.exit(1)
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
if "[58v6]" in s:
    for k in ["raceEpisodeComments", "raceCommentUrls"]:
        if k not in s: die("已标记但缺 " + k)
    print("[58v6] 已应用，跳过"); sys.exit(0)
if "[58v5]" not in s: die("缺 58v5，先跑 v1-v5")

s = rep(s,
    "import kotlinx.coroutines.CancellationException\n",
    "import kotlinx.coroutines.CancellationException\n"
    "import kotlinx.coroutines.async // [58v6]\n"
    "import kotlinx.coroutines.coroutineScope // [58v6]\n",
    "竞速 imports")
s = rep(s,
    "        private val BUILTIN_TIMEOUT = TimeUnit.SECONDS.toMillis(20)\n",
    "        private val BUILTIN_TIMEOUT = TimeUnit.SECONDS.toMillis(10) // [58v6] 搜索短超时，comment 长超时见下\n",
    "搜索超时分档")
s = rep(s,
    "        private const val BUILTIN_MAX_RETRY = 2\n",
    "        private const val BUILTIN_MAX_RETRY = 1 // [58v6] 搜索只重试一次\n",
    "搜索重试次数")
s = rep(s,
    "                    delay(1500L * (attempt + 1))\n",
    "                    delay(500L) // [58v6]\n",
    "搜索重试间隔")

old_loop = """            // [58v3] 合成 episodeId 可能失效（comment 404/空），逐个候选试，全失败继续回落
            for (episodeMatch in episodeMatches) {
                if (TextUtils.isEmpty(episodeMatch.id) && !episodeMatch.url.startsWith("http")) continue // [58v4]
                val xml = loadBuiltinComment(baseUrl, simpleName, simpleEpisode, episodeMatch, seq)
                if (!xml.isNullOrEmpty()) return xml
            }
"""
new_loop = """            // [58v6] 候选 comment 错峰竞速，首成功即返回，不等串行回落链
            val racedXml = raceEpisodeComments(baseUrl, simpleName, simpleEpisode, episodeMatches, seq)
            if (!racedXml.isNullOrEmpty()) return racedXml
"""
s = rep(s, old_loop, new_loop, "searchBuiltin 候选竞速")

s = rep(s,
    """            val nextMode = nextEpisodeQueryMode(simpleEpisode, queryMode)
            if (nextMode >= 0) return searchBuiltin(apiUrl, name, episode, seq, nextMode)
            AppLog.i("echo-danmaku builtin episode not matched, title: " + safeLog(simpleName) + ", episode: " + safeLog(simpleEpisode))
""",
    """            val nextMode = nextEpisodeQueryMode(simpleEpisode, queryMode)
            // [58v6] 已有候选是 comment 失败而非搜索失败，不重复空集数搜索
            if (episodeMatches.isEmpty() && nextMode >= 0) return searchBuiltin(apiUrl, name, episode, seq, nextMode)
            AppLog.i("echo-danmaku builtin episode not matched, title: " + safeLog(simpleName) + ", episode: " + safeLog(simpleEpisode))
""",
    "跳过重复空集数搜索")

old_bangumi_loop = """            for (episodeMatch in episodeMatches) {
                if (TextUtils.isEmpty(episodeMatch.id) && !episodeMatch.url.startsWith("http")) continue // [58v4]
                val xml = loadBuiltinComment(baseUrl, "", episode, episodeMatch, seq)
                if (!xml.isNullOrEmpty()) return xml
            }
            return null
"""
new_bangumi_loop = """            // [58v6] bangumi 候选同样错峰竞速
            return raceEpisodeComments(baseUrl, "", episode, episodeMatches, seq)
"""
s = rep(s, old_bangumi_loop, new_bangumi_loop, "bangumi 候选竞速")

old_comment = """            // [58v4] 集 url 无状态直取优先（合成 id 跨 isolate 会失效），失败重试一次再回落 id
            if (episodeMatch.url.startsWith("http")) {
                val byUrl = baseUrl + "/api/v2/comment?url=" + encode(episodeMatch.url) + "&format=json"
                for (attempt in 0..1) {
                    val xml = fetchCommentXml(byUrl, seq)
                    if (!xml.isNullOrEmpty()) return xml
                }
            }
            if (TextUtils.isEmpty(episodeMatch.id)) return null
            return fetchCommentXml(baseUrl + "/api/v2/comment/" + episodeMatch.id + "?format=json", seq)
"""
new_comment = """            // [58v6] by-url 直取与合成 id 错峰竞速，都失败才 by-url 重试一次（服务端缓存）
            val byUrl = if (episodeMatch.url.startsWith("http")) {
                baseUrl + "/api/v2/comment?url=" + encode(episodeMatch.url) + "&format=json"
            } else null
            val idUrl = if (TextUtils.isEmpty(episodeMatch.id)) null else {
                baseUrl + "/api/v2/comment/" + episodeMatch.id + "?format=json"
            }
            val urls = listOfNotNull(byUrl, idUrl)
            if (urls.isEmpty()) return null
            val xml = raceCommentUrls(urls, seq)
            if (!xml.isNullOrEmpty()) return xml
            return if (byUrl != null) fetchCommentXml(byUrl, seq) else null
"""
s = rep(s, old_comment, new_comment, "by-url/id 竞速")

anchor = "        // [58v4] 拉 comment 并转 XML，失败/0 条回 null 让上层继续回落\n"
helpers = """        // [58v6] 候选错峰竞速：首候选立即直取，后续每 1.2s 错峰，首成功取消其余
        private suspend fun raceEpisodeComments(
            baseUrl: String,
            title: String,
            episode: String,
            matches: List<EpisodeMatch>,
            seq: Int
        ): String? {
            val uniq = matches
                .filter { it.id.isNotEmpty() || it.url.startsWith("http") }
                .distinctBy { it.url + "|" + it.id }
                .take(4)
            if (uniq.isEmpty()) return null
            if (uniq.size == 1) return loadBuiltinComment(baseUrl, title, episode, uniq[0], seq)
            return coroutineScope {
                val jobs = uniq.mapIndexed { index, match ->
                    async {
                        if (index > 0) delay(index * 1200L)
                        loadBuiltinComment(baseUrl, title, episode, match, seq)
                    }
                }
                try {
                    while (true) {
                        for (job in jobs) {
                            if (!job.isCompleted) continue
                            val xml = try {
                                job.await()
                            } catch (e: CancellationException) {
                                throw e
                            } catch (th: Throwable) {
                                null
                            }
                            if (!xml.isNullOrEmpty()) return@coroutineScope xml
                        }
                        if (jobs.all { it.isCompleted }) return@coroutineScope null
                        delay(50L)
                    }
                } finally {
                    jobs.forEach { it.cancel() }
                }
            }
        }

        // [58v6] comment 地址错峰竞速：首地址立即拉，后续晚 0.8s，首成功取消其余
        private suspend fun raceCommentUrls(urls: List<String>, seq: Int): String? {
            val uniq = urls.distinct()
            if (uniq.isEmpty()) return null
            if (uniq.size == 1) return fetchCommentXml(uniq[0], seq)
            return coroutineScope {
                val jobs = uniq.mapIndexed { index, url ->
                    async {
                        if (index > 0) delay(index * 800L)
                        fetchCommentXml(url, seq)
                    }
                }
                try {
                    while (true) {
                        for (job in jobs) {
                            if (!job.isCompleted) continue
                            val xml = try {
                                job.await()
                            } catch (e: CancellationException) {
                                throw e
                            } catch (th: Throwable) {
                                null
                            }
                            if (!xml.isNullOrEmpty()) return@coroutineScope xml
                        }
                        if (jobs.all { it.isCompleted }) return@coroutineScope null
                        delay(50L)
                    }
                } finally {
                    jobs.forEach { it.cancel() }
                }
            }
        }

"""
s = rep(s, anchor, helpers + anchor, "竞速 helpers")

for k in ["[58v6]", "raceEpisodeComments", "raceCommentUrls", "coroutineScope"]:
    if k not in s: die("写入后缺 " + k)
pathlib.Path(P).write_text(s, encoding="utf-8")
print("[58v6] OK")
PYEOF

# [58v7] 深查收尾：by-url 与合成 id 竞速重复打上游、自动链无总时限可拖过 30s、
# comment 全失败又走 anime/bangumi 把同一批候选再拉一遍、搜索 10s 超时偏紧。
# 1) 有 http 集地址只走 by-url 直取（失败重试一次吃服务端缓存），不与合成 id 竞速；
#    无 http 地址才走 id。
# 2) 自动链（search 内置链）30 秒总时限，超时放弃不拖播放。
# 3) 已有候选但 comment 全失败直接返回，不再走 anime/bangumi 重复链。
# 4) 搜索超时 10s -> 15s（comment 仍 60s，受自动链总时限封顶）。
python3 - <<'PYEOF'
import pathlib, sys
def die(m):
    print("[58v7] ERROR " + m); sys.exit(1)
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
if "[58v7]" in s:
    for k in ["withTimeoutOrNull", "30_000L"]:
        if k not in s: die("已标记但缺 " + k)
    print("[58v7] 已应用，跳过"); sys.exit(0)
if "[58v6]" not in s: die("缺 58v6，先跑 v1-v6")

s = rep(s,
    "import kotlinx.coroutines.withContext\n",
    "import kotlinx.coroutines.withContext\n"
    "import kotlinx.coroutines.withTimeoutOrNull // [58v7]\n",
    "总时限 import")
s = rep(s,
    "        private val BUILTIN_TIMEOUT = TimeUnit.SECONDS.toMillis(10) // [58v6] 搜索短超时，comment 长超时见下\n",
    "        private val BUILTIN_TIMEOUT = TimeUnit.SECONDS.toMillis(15) // [58v6][58v7] 搜索超时 15s，comment 长超时见下\n",
    "搜索超时 15s")
s = rep(s,
    "                        searchBuiltin(apiUrl, name, episode, seq)\n",
    "                        withTimeoutOrNull(30_000L) { searchBuiltin(apiUrl, name, episode, seq) } // [58v7] 自动链总时限 30s\n",
    "自动链总时限")
s = rep(s,
    """            val racedXml = raceEpisodeComments(baseUrl, simpleName, simpleEpisode, episodeMatches, seq)
            if (!racedXml.isNullOrEmpty()) return racedXml
""",
    """            val racedXml = raceEpisodeComments(baseUrl, simpleName, simpleEpisode, episodeMatches, seq)
            if (!racedXml.isNullOrEmpty()) return racedXml
            // [58v7] 已有候选 comment 全失败，不再走 anime/bangumi 重复链
            if (episodeMatches.isNotEmpty()) return null
""",
    "comment 全失败不走 bangumi")

old_comment = """            // [58v6] by-url 直取与合成 id 错峰竞速，都失败才 by-url 重试一次（服务端缓存）
            val byUrl = if (episodeMatch.url.startsWith("http")) {
                baseUrl + "/api/v2/comment?url=" + encode(episodeMatch.url) + "&format=json"
            } else null
            val idUrl = if (TextUtils.isEmpty(episodeMatch.id)) null else {
                baseUrl + "/api/v2/comment/" + episodeMatch.id + "?format=json"
            }
            val urls = listOfNotNull(byUrl, idUrl)
            if (urls.isEmpty()) return null
            val xml = raceCommentUrls(urls, seq)
            if (!xml.isNullOrEmpty()) return xml
            return if (byUrl != null) fetchCommentXml(byUrl, seq) else null
"""
new_comment = """            // [58v7] 有 http 集地址只走 by-url 直取，不与合成 id 竞速（id 跨 isolate 不可靠）
            if (episodeMatch.url.startsWith("http")) {
                val byUrl = baseUrl + "/api/v2/comment?url=" + encode(episodeMatch.url) + "&format=json"
                for (attempt in 0..1) {
                    val xml = fetchCommentXml(byUrl, seq)
                    if (!xml.isNullOrEmpty()) return xml
                }
                return null
            }
            if (TextUtils.isEmpty(episodeMatch.id)) return null
            return fetchCommentXml(baseUrl + "/api/v2/comment/" + episodeMatch.id + "?format=json", seq)
"""
s = rep(s, old_comment, new_comment, "http 集地址不与 id 竞速")

for k in ["[58v7]", "withTimeoutOrNull", "30_000L", "toMillis(15)"]:
    if k not in s: die("写入后缺 " + k)
pathlib.Path(P).write_text(s, encoding="utf-8")
print("[58v7] OK")
PYEOF

# [58v8] 构建红修复：DanmakuApi.kt:322,356 Return type mismatch expected
# 'String?', actual 'Unit'。raceEpisodeComments/raceCommentUrls 的
# coroutineScope 尾表达式是 try-finally，Kotlin 里 try 块以 while 循环结尾
# 类型为 Unit，不是 String?。改结果变量 + 标号跳出，尾表达式回 raced。
python3 - <<'PYEOF'
import pathlib, sys
def die(m):
    print("[58v8] ERROR " + m); sys.exit(1)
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
if "[58v8]" in s:
    if s.count("raced") < 2: die("已标记但缺 raced")
    print("[58v8] 已应用，跳过"); sys.exit(0)
if "[58v7]" not in s: die("缺 58v7，先跑 v1-v7")

old_race = """                try {
                    while (true) {
                        for (job in jobs) {
                            if (!job.isCompleted) continue
                            val xml = try {
                                job.await()
                            } catch (e: CancellationException) {
                                throw e
                            } catch (th: Throwable) {
                                null
                            }
                            if (!xml.isNullOrEmpty()) return@coroutineScope xml
                        }
                        if (jobs.all { it.isCompleted }) return@coroutineScope null
                        delay(50L)
                    }
                } finally {
                    jobs.forEach { it.cancel() }
                }
"""
new_race = """                var raced: String? = null // [58v8] try-finally 尾表达式为 Unit，改结果变量回 String?
                try {
                    raceLoop@ while (raced == null) {
                        for (job in jobs) {
                            if (!job.isCompleted) continue
                            val xml = try {
                                job.await()
                            } catch (e: CancellationException) {
                                throw e
                            } catch (th: Throwable) {
                                null
                            }
                            if (!xml.isNullOrEmpty()) {
                                raced = xml
                                break@raceLoop
                            }
                        }
                        if (jobs.all { it.isCompleted }) break
                        delay(50L)
                    }
                } finally {
                    jobs.forEach { it.cancel() }
                }
                raced
"""
s = rep(s, old_race, new_race, "竞速尾表达式 String?", n=2)

for k in ["[58v8]", "var raced: String? = null", "break@raceLoop"]:
    if k not in s: die("写入后缺 " + k)
if "return@coroutineScope" in s: die("仍有 return@coroutineScope")
pathlib.Path(P).write_text(s, encoding="utf-8")
print("[58v8] OK")
PYEOF
