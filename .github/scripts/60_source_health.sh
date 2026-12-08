#!/usr/bin/env bash
# [60v1][60v2][60v3][60v4] 源测活三态探流 + 订阅源列表两排并列小字，选中框住整格，首页加载完成再探
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p avbox/app/src/main/java/com/github/avbox/osc/ui/page
cat > avbox/app/src/main/java/com/github/avbox/osc/ui/page/SourceHealth.kt <<'EOF60'
package com.github.avbox.osc.ui.page

import com.github.avbox.osc.api.ApiConfig
import com.github.avbox.osc.bean.SourceBean
import com.github.avbox.osc.util.BoundedCall
import com.github.catvod.crawler.SpiderReaper
import java.util.concurrent.Callable
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Semaphore
import kotlinx.coroutines.sync.withPermit
import okhttp3.OkHttpClient
import okhttp3.Request
import org.json.JSONObject

// [60v1][60v2][60v3][60v4] 源测活三态：分类真片探详情，直链探流绿，网盘未知黄，死红；不碰功能入口防副作用。
object SourceHealth {

    // status: 0 死，1 能播，2 未知（网盘）
    data class Health(val ms: Long, val status: Int, val at: Long)

    private val _state = MutableStateFlow<Map<String, Health>>(emptyMap())
    val state: StateFlow<Map<String, Health>> = _state.asStateFlow()

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val semaphore = Semaphore(3)
    private val client = OkHttpClient.Builder()
        .connectTimeout(6, TimeUnit.SECONDS)
        .readTimeout(6, TimeUnit.SECONDS)
        .build()

    private const val CACHE_MS = 5 * 60 * 1000L
    private const val TIMEOUT_MS = 12000L

    private val netdiskWords = listOf(
        "夸克", "阿里", "UC", "移动", "百度", "天翼", "115", "网盘", "push", "推送",
    )
    private val functionWords = listOf("设置", "推送", "中心", "浏览", "片单", "预告")

    fun probe(sources: List<SourceBean>) {
        val now = System.currentTimeMillis()
        val targets = sources.filter { bean ->
            val key = bean.key.orEmpty()
            key.isNotEmpty() && (_state.value[key]?.let { now - it.at > CACHE_MS } ?: true)
        }
        if (targets.isEmpty()) return
        scope.launch {
            targets.forEach { bean ->
                launch {
                    semaphore.withPermit {
                        val health = probeOne(bean)
                        _state.update { it + (bean.key.orEmpty() to health) }
                    }
                }
            }
        }
    }

    private fun probeOne(bean: SourceBean): Health {
        val start = System.currentTimeMillis()
        val status = BoundedCall.call(Callable<Int> {
            runCatching {
                if (bean.type == 3) probeSpider(bean) else if (probeApiAlive(bean)) 1 else 0
            }.getOrDefault(0)
        }, TIMEOUT_MS, "echo--source-health--" + bean.key) ?: 0
        return Health(
            ms = System.currentTimeMillis() - start,
            status = status,
            at = System.currentTimeMillis(),
        )
    }

    private fun probeSpider(bean: SourceBean): Int {
        val spider = ApiConfig.get().getCSP(bean)
        val home = SpiderReaper.track(spider) { spider.homeContent(true) }
        if (home.isNullOrEmpty()) return 0
        val classes = JSONObject(home).optJSONArray("class") ?: return 0
        if (classes.length() == 0) return 0
        val typeId = classes.optJSONObject(0)?.optString("type_id").orEmpty()
        if (typeId.isEmpty()) return 0
        val category = SpiderReaper.track(spider) {
            spider.categoryContent(typeId, "1", true, HashMap())
        }
        if (category.isNullOrEmpty()) return 0
        val list = JSONObject(category).optJSONArray("list") ?: return 0
        var vodId = ""
        for (i in 0 until list.length()) {
            val item = list.optJSONObject(i) ?: continue
            val name = item.optString("vod_name")
            if (functionWords.any { name.contains(it) }) continue
            vodId = item.optString("vod_id")
            if (vodId.isNotEmpty()) break
        }
        if (vodId.isEmpty()) return 0
        val detail = SpiderReaper.track(spider) { spider.detailContent(arrayListOf(vodId)) }
        if (detail.isNullOrEmpty()) return 0
        val vod = JSONObject(detail).optJSONArray("list")?.optJSONObject(0) ?: return 0
        val flags = vod.optString("vod_play_from").split("$$$")
        val urls = vod.optString("vod_play_url").split("$$$")
        var sawNetdisk = false
        for (i in flags.indices) {
            val flag = flags[i]
            if (netdiskWords.any { flag.contains(it, ignoreCase = true) }) {
                sawNetdisk = true
                continue
            }
            val episode = urls.getOrNull(i).orEmpty().split("#").firstOrNull().orEmpty()
            val episodeUrl = episode.substringAfter("$", episode)
            if (episodeUrl.isEmpty()) continue
            val streamUrl = if (episodeUrl.startsWith("http")) {
                episodeUrl
            } else {
                val play = SpiderReaper.track(spider) {
                    spider.playerContent(flag, episodeUrl, ApiConfig.get().vipParseFlags)
                }
                if (play.isNullOrEmpty()) continue
                JSONObject(play).optString("url")
            }
            if (streamUrl.startsWith("http") && probeStream(streamUrl)) return 1
        }
        return if (sawNetdisk) 2 else 0
    }

    private fun probeStream(url: String): Boolean {
        return runCatching {
            val request = Request.Builder().url(url).header("Range", "bytes=0-1023").build()
            client.newCall(request).execute().use { response ->
                response.code == 200 || response.code == 206
            }
        }.getOrDefault(false)
    }

    private fun probeApiAlive(bean: SourceBean): Boolean {
        val url = bean.api.orEmpty()
        if (!url.startsWith("http")) return false
        return client.newCall(Request.Builder().url(url).build()).execute().use { response ->
            response.code < 500
        }
    }
}
EOF60
python3 - <<'PYEOF60'
import pathlib, sys
def die60(m): print("[60v1] ERROR " + m); sys.exit(1)
P60 = "avbox/app/src/main/java/com/github/avbox/osc/ui/page/HomePage.kt"
f60 = pathlib.Path(P60)
if not f60.exists(): die60("缺失文件 " + P60)
s60 = f60.read_text(encoding="utf-8")
if "[60v1]" not in s60:
    pairs60 = [('import androidx.compose.foundation.shape.RoundedCornerShape', 'import androidx.compose.foundation.border\nimport androidx.compose.foundation.shape.CircleShape\nimport androidx.compose.foundation.shape.RoundedCornerShape'), ('import androidx.compose.foundation.lazy.rememberLazyListState', 'import androidx.compose.foundation.lazy.grid.GridCells\nimport androidx.compose.foundation.lazy.grid.GridItemSpan\nimport androidx.compose.foundation.lazy.grid.LazyVerticalGrid\nimport androidx.compose.foundation.lazy.grid.itemsIndexed as gridItemsIndexed\nimport androidx.compose.foundation.lazy.grid.rememberLazyGridState\nimport androidx.compose.foundation.lazy.rememberLazyListState'), ('    LaunchedEffect(homeLayout) { vm.onLayoutChanged() }', '    LaunchedEffect(homeLayout) { vm.onLayoutChanged() }\n    LaunchedEffect(sources, pageLoading) { // [60v2] 首页加载完成再后台探源\n        if (sources.isNotEmpty() && !pageLoading) SourceHealth.probe(sources)\n    }'), ('            val filtered = remember(sources, query) { SiteSearch.filter(sources, query) }', '            val filtered = remember(sources, query) { SiteSearch.filter(sources, query) }\n            val sourceHealth by SourceHealth.state.collectAsStateWithLifecycle() // [60v1]\n            LaunchedEffect(sources) { SourceHealth.probe(sources) } // [60v1]'), ('            val listState = rememberLazyListState()\n            val selectedIndex', '            val listState = rememberLazyGridState() // [60v1]\n            val selectedIndex')]
    for old60, new60 in pairs60:
        n60 = s60.count(old60)
        if n60 != 1: die60("锚点异常（期望 1，实际 " + str(n60) + "）: " + old60[:80])
        s60 = s60.replace(old60, new60, 1)
    a60 = s60.index("            LazyColumn(\n                state = listState,")
    b60 = s60.index("        }\n    }\n\n    if (showSearchSettings)", a60)
    s60 = s60[:a60] + '            LazyVerticalGrid(\n                columns = GridCells.Fixed(2), // [60v1] 两排并列\n                state = listState,\n                horizontalArrangement = Arrangement.spacedBy(10.dp),\n                verticalArrangement = Arrangement.spacedBy(10.dp),\n                modifier = Modifier\n                    .fillMaxWidth()\n                    .heightIn(max = 600.dp) // [60v1] 列表拉高，少下滑\n                    .clearFocusOnDrag(focusManager)\n                    .pointerInput(focusManager) {\n                        detectTapGestures(onTap = { focusManager.clearFocus() })\n                    },\n                contentPadding = PaddingValues(start = 16.dp, end = 16.dp, bottom = 16.dp),\n            ) {\n                if (filtered.isEmpty()) {\n                    item(span = { GridItemSpan(2) }) {\n                        LoadStateBox(\n                            state = LoadState.Empty,\n                            emptyText = stringResource(\n                                if (query.isEmpty()) R.string.config_empty_subscribe else R.string.home_site_search_empty,\n                            ),\n                            errorText = "",\n                            retryText = "",\n                            emptyIconRes = R.drawable.ic_empty_record,\n                            modifier = Modifier\n                                .fillMaxWidth()\n                                .height(160.dp),\n                        )\n                    }\n                }\n                gridItemsIndexed(filtered) { index, bean ->\n                    val selected = bean.key == currentSource?.key\n                    // [60v1] 两排并列小字，选中框住整格，不用圆点\n                    Row(\n                        modifier = Modifier\n                            .fillMaxWidth()\n                            .height(50.dp)\n                            .clip(RoundedCornerShape(16.dp))\n                            .background(\n                                if (selected) {\n                                    MaterialTheme.colorScheme.primaryContainer\n                                } else {\n                                    MaterialTheme.colorScheme.surfaceBright\n                                },\n                            )\n                            .border(\n                                width = 2.dp,\n                                color = if (selected) {\n                                    MaterialTheme.colorScheme.primary\n                                } else {\n                                    Color.Transparent\n                                },\n                                shape = RoundedCornerShape(16.dp),\n                            )\n                            .clickable {\n                                if (!selected) {\n                                    vm.switchSource(bean)\n                                }\n                                dismissAnimated()\n                            }\n                            .padding(horizontal = 12.dp),\n                        verticalAlignment = Alignment.CenterVertically,\n                    ) {\n                        Text(\n                            text = bean.name ?: bean.key.orEmpty(),\n                            style = MaterialTheme.typography.bodySmall,\n                            color = if (selected) {\n                                MaterialTheme.colorScheme.primary\n                            } else {\n                                MaterialTheme.colorScheme.onSurface\n                            },\n                            maxLines = 1,\n                            overflow = TextOverflow.Ellipsis,\n                            modifier = Modifier.weight(1f),\n                        )\n                        val health = sourceHealth[bean.key.orEmpty()]\n                        if (health != null) {\n                            Box(\n                                modifier = Modifier\n                                    .size(8.dp)\n                                    .clip(CircleShape)\n                                    .background(\n                                        when (health.status) { // [60v4]\n                                            1 -> Color(0xFF30A46C)\n                                            2 -> Color(0xFFF5A524)\n                                            else -> Color(0xFFE5484D)\n                                        },\n                                    ),\n                            )\n                            Spacer(Modifier.width(5.dp))\n                            Text(\n                                text = when (health.status) { // [60v4]\n                                    1 -> health.ms.toString() + "ms"\n                                    2 -> "未知"\n                                    else -> "超时"\n                                },\n                                style = MaterialTheme.typography.labelSmall,\n                                color = MaterialTheme.colorScheme.onSurfaceVariant,\n                            )\n                        }\n                    }\n                }\n                item(span = { GridItemSpan(2) }) {\n                    SettingsGroup(title = null, modifier = Modifier.padding(top = 12.dp)) {\n                        SettingsCard(\n                            position = SettingsCardPosition.SINGLE,\n                            color = MaterialTheme.colorScheme.surfaceBright,\n                        ) {\n                            SettingsRow(\n                                title = stringResource(R.string.settings_config_manage),\n                                onClick = {\n                                    dismissAnimated()\n                                    ConfigManageActivity.start(context)\n                                },\n                            )\n                        }\n                    }\n                }\n            }\n' + s60[b60:]
    f60.write_text(s60, encoding="utf-8")
for k60 in ["[60v1]", "[60v2]", "[60v4]", "SourceHealth.probe", "GridCells.Fixed(2)"]:
    if k60 not in s60: die60("写入后缺 " + k60)
print("[60v1] OK")
PYEOF60
