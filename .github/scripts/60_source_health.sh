#!/usr/bin/env bash
# [60v1][60v2][60v3][60v4][60v5] 订阅源列表两排并列小字，选中框住整格；v5 去掉源测活（探详情会触发源弹窗）
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p avbox/app/src/main/java/com/github/avbox/osc/ui/page
cat > avbox/app/src/main/java/com/github/avbox/osc/ui/page/SourceHealth.kt <<'EOF60'
package com.github.avbox.osc.ui.page

// [60v5] 源测活已去掉：探详情会触发源自己的弹窗（如糯米影视“我的关注”），不再探源。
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
for k60 in ["[60v1]", "GridCells.Fixed(2)"]:
    if k60 not in s60: die60("写入后缺 " + k60)
print("[60v1] OK")
PYEOF60

# === 60 v5 去掉源测活 ===
python3 - <<'PYEOF60V5'
import pathlib, sys
def die60v5(m): print("[60v5] ERROR " + m); sys.exit(1)
P60V5 = "avbox/app/src/main/java/com/github/avbox/osc/ui/page/HomePage.kt"
f60v5 = pathlib.Path(P60V5)
if not f60v5.exists(): die60v5("缺失文件 " + P60V5)
s60v5 = f60v5.read_text(encoding="utf-8")
if "[60v5]" not in s60v5:
    removals60v5 = [
        "    LaunchedEffect(sources, pageLoading) { // [60v2] 首页加载完成再后台探源\n        if (sources.isNotEmpty() && !pageLoading) SourceHealth.probe(sources)\n    }\n",
        "            val sourceHealth by SourceHealth.state.collectAsStateWithLifecycle() // [60v1]\n            LaunchedEffect(sources) { SourceHealth.probe(sources) } // [60v1]\n",
        "import androidx.compose.foundation.shape.CircleShape\n",
    ]
    for old60v5 in removals60v5:
        n60v5 = s60v5.count(old60v5)
        if n60v5 != 1: die60v5("锚点异常（期望 1，实际 " + str(n60v5) + "）: " + old60v5[:80])
        s60v5 = s60v5.replace(old60v5, "", 1)
    a60v5 = s60v5.find("                        val health = sourceHealth[bean.key.orEmpty()]\n")
    if a60v5 < 0: die60v5("锚点异常: health UI 起点未找到")
    b60v5 = s60v5.find("                    }\n                }\n                item(span = { GridItemSpan(2) })", a60v5)
    if b60v5 < 0: die60v5("锚点异常: health UI 终点未找到")
    s60v5 = s60v5[:a60v5] + s60v5[b60v5:]
    old60v5 = "                    // [60v1] 两排并列小字，选中框住整格，不用圆点\n"
    n60v5 = s60v5.count(old60v5)
    if n60v5 != 1: die60v5("锚点异常（期望 1，实际 " + str(n60v5) + "）: 列表注释")
    s60v5 = s60v5.replace(old60v5, old60v5 + "                    // [60v5] 已去掉源测活点与延迟文字\n", 1)
    f60v5.write_text(s60v5, encoding="utf-8")
for bad60v5 in ["SourceHealth", "sourceHealth", "health.status", "CircleShape"]:
    if bad60v5 in s60v5: die60v5("去掉后仍残留 " + bad60v5)
for k60v5 in ["[60v5]", "GridCells.Fixed(2)", "rememberLazyGridState"]:
    if k60v5 not in s60v5: die60v5("写入后缺 " + k60v5)
print("[60v5] OK")
PYEOF60V5
