#!/usr/bin/env bash
# [61v1][61v2][61v3][61v4] 观影统计与称号：本地记账、统计页、解锁动画弹窗；v2 统计页对齐主体规范（AppTopBarScaffold 顶栏+整体收小）；v3 manifest 锚点兼容 59v38 adjustResize 新行（构建红修复）；v4 无痕完全不记（口径甲：tick/markFinished 入口查 HistoryHelper.isIncognito() 直接返回，tick 清采样基准防关无痕后补记封顶 10 秒；存量不清、_pending 不新置）
set -euo pipefail
# [debt-guard-61] 工程债批1终态总守卫三态：全命中跳过/零命中首跑/部分命中 exit 1 不落盘
_debt_root="$(cd "$(dirname "$0")/../.." && pwd)"
_debt_hit=0; _debt_total=2
grep -qF '[61v4]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/util/WatchStats.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
grep -qF '[61v2]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/page/WatchStatsPage.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
if [ "$_debt_hit" -eq "$_debt_total" ]; then echo "[debt-guard-61] 终态 token 全命中，已应用，跳过整脚本"; exit 0; fi
if [ "$_debt_hit" -ne 0 ]; then echo "[debt-guard-61] ERROR 部分命中 $_debt_hit/$_debt_total，部分应用态，exit 1 不落盘" >&2; exit 1; fi
cd "$(dirname "$0")/../.."
mkdir -p avbox/app/src/main/java/com/github/avbox/osc/util
cat > avbox/app/src/main/java/com/github/avbox/osc/util/WatchStats.kt <<'EOF61'
package com.github.avbox.osc.util

import android.content.Context
import android.content.SharedPreferences
import com.github.avbox.osc.bean.VodInfo
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

// [61v1] 观影统计：本地记账，播放采样每 5 秒记一次真实观看时长；称号按累计时长解锁。
object WatchStats {

    data class Title(val hours: Long, val name: String)

    val titles = listOf(
        Title(10, "初入江湖"),
        Title(50, "追剧小能手"),
        Title(100, "夜猫子"),
        Title(300, "剧荒终结者"),
        Title(500, "沙发土豆王"),
        Title(1000, "人形播放器"),
        Title(2000, "HarBox 传奇"),
    )

    private val _pending = MutableStateFlow<String?>(null)
    val pending: StateFlow<String?> = _pending.asStateFlow()

    @Volatile
    private var lastTickMs = 0L

    private fun prefs(): SharedPreferences? =
        AppContextHolder.context()?.getSharedPreferences("harbox_watch_stats", Context.MODE_PRIVATE)

    private fun dayKey(cal: Calendar): String =
        SimpleDateFormat("yyyyMMdd", Locale.US).format(cal.time)

    fun todayKey(): String = dayKey(Calendar.getInstance())

    fun dayKeyDaysAgo(daysAgo: Int): String {
        val cal = Calendar.getInstance()
        cal.add(Calendar.DAY_OF_YEAR, -daysAgo)
        return dayKey(cal)
    }

    // 播放采样调用：按真实间隔记时长，封顶 10 秒防暂停/切后台误记。
    fun tick(sourceKey: String, vod: VodInfo?) {
        if (HistoryHelper.isIncognito()) { // [61v4] 无痕完全不记；清采样基准，防关无痕后首 tick 补记封顶 10 秒
            lastTickMs = 0L
            return
        }
        val now = System.currentTimeMillis()
        val last = lastTickMs
        lastTickMs = now
        if (last <= 0L) return
        val deltaSec = ((now - last).coerceIn(0L, 10_000L)) / 1000L
        if (deltaSec <= 0L) return
        val p = prefs() ?: return
        val day = todayKey()
        val before = p.getLong("total_sec", 0L)
        val after = before + deltaSec
        val editor = p.edit()
        editor.putLong("total_sec", after)
        editor.putLong("d_" + day, p.getLong("d_" + day, 0L) + deltaSec)
        val srcName = vod?.sourceName?.takeIf { it.isNotEmpty() } ?: sourceKey
        if (srcName.isNotEmpty()) {
            editor.putLong("s_" + srcName, p.getLong("s_" + srcName, 0L) + deltaSec)
        }
        val epId = listOf(sourceKey, vod?.id.orEmpty(), (vod?.playIndex ?: 0).toString())
            .joinToString("|")
        val eps = p.getStringSet("e_" + day, emptySet()).orEmpty()
        if (epId !in eps) editor.putStringSet("e_" + day, eps + epId)
        editor.apply()
        checkUnlock(p, before, after)
    }

    fun resetTick() {
        lastTickMs = 0L
    }

    fun markFinished(vod: VodInfo?) {
        if (HistoryHelper.isIncognito()) return // [61v4] 无痕完全不记：不记追完
        val name = vod?.name?.takeIf { it.isNotEmpty() } ?: return
        val p = prefs() ?: return
        val fin = p.getStringSet("finished", emptySet()).orEmpty()
        if (name !in fin) p.edit().putStringSet("finished", fin + name).apply()
    }

    private fun checkUnlock(p: SharedPreferences, beforeSec: Long, afterSec: Long) {
        val unlocked = p.getStringSet("unlocked", emptySet()).orEmpty()
        for (title in titles) {
            val needSec = title.hours * 3600L
            if (beforeSec < needSec && afterSec >= needSec && title.name !in unlocked) {
                p.edit().putStringSet("unlocked", unlocked + title.name).apply()
                _pending.value = title.name
            }
        }
    }

    fun dismissPending() {
        _pending.value = null
    }

    fun totalSec(): Long = prefs()?.getLong("total_sec", 0L) ?: 0L

    fun daySec(day: String): Long = prefs()?.getLong("d_" + day, 0L) ?: 0L

    fun dayEpisodes(day: String): Int =
        prefs()?.getStringSet("e_" + day, emptySet())?.size ?: 0

    fun finishedCount(): Int = prefs()?.getStringSet("finished", emptySet())?.size ?: 0

    fun unlockedNames(): Set<String> =
        prefs()?.getStringSet("unlocked", emptySet()).orEmpty()

    fun currentTitle(): Title? {
        val totalHours = totalSec() / 3600L
        return titles.lastOrNull { totalHours >= it.hours }
    }

    fun nextTitle(): Title? {
        val totalHours = totalSec() / 3600L
        return titles.firstOrNull { totalHours < it.hours }
    }

    fun streakDays(): Int {
        var streak = 0
        var start = if (daySec(dayKeyDaysAgo(0)) >= 60L) 0 else 1
        while (daySec(dayKeyDaysAgo(start)) >= 60L) {
            streak++
            start++
        }
        return streak
    }

    fun sourceRanking(): List<Pair<String, Long>> {
        val p = prefs() ?: return emptyList()
        return p.all.entries
            .filter { it.key.startsWith("s_") }
            .map { it.key.removePrefix("s_") to (it.value as? Long ?: 0L) }
            .filter { it.second > 0L }
            .sortedByDescending { it.second }
    }

    fun rangeSec(days: Int): Long =
        (0 until days).sumOf { daySec(dayKeyDaysAgo(it)) }

    fun rangeEpisodes(days: Int): Int =
        (0 until days).sumOf { dayEpisodes(dayKeyDaysAgo(it)) }

    fun monthSec(): Long {
        val cal = Calendar.getInstance()
        val prefix = SimpleDateFormat("yyyyMM", Locale.US).format(cal.time)
        val p = prefs() ?: return 0L
        return p.all.entries
            .filter { it.key.startsWith("d_" + prefix) }
            .sumOf { it.value as? Long ?: 0L }
    }

    fun monthEpisodes(): Int {
        val cal = Calendar.getInstance()
        val prefix = SimpleDateFormat("yyyyMM", Locale.US).format(cal.time)
        val p = prefs() ?: return 0
        return p.all.entries
            .filter { it.key.startsWith("e_" + prefix) }
            .sumOf { (it.value as? Set<*>)?.size ?: 0 }
    }
}
EOF61
mkdir -p avbox/app/src/main/java/com/github/avbox/osc/ui/page
cat > avbox/app/src/main/java/com/github/avbox/osc/ui/page/WatchStatsPage.kt <<'EOF61'
package com.github.avbox.osc.ui.page

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.github.avbox.osc.R
import com.github.avbox.osc.ui.components.AppTopBarScaffold
import com.github.avbox.osc.ui.components.TopBarActionBox
import com.github.avbox.osc.util.WatchStats
import kotlin.math.max
import kotlinx.coroutines.delay

// [61v1][61v2] 观影统计页：称号卡、四格数据、近 7 天柱子（可点）、最常看的源；全部真数据。v2 对齐主体其他页规范。
@Composable
fun WatchStatsScreen(onNavigateBack: () -> Unit) {
    var period by remember { mutableIntStateOf(1) } // 0 本周 1 本月 2 累计
    var selectedDay by remember { mutableIntStateOf(0) } // 距今天数
    var showTitles by remember { mutableStateOf(false) }
    var showSources by remember { mutableStateOf(false) }

    val totalSec = WatchStats.totalSec()
    val totalHours = totalSec / 3600.0
    val current = WatchStats.currentTitle()
    val next = WatchStats.nextTitle()
    val periodSec = when (period) {
        0 -> WatchStats.rangeSec(7)
        2 -> totalSec
        else -> WatchStats.monthSec()
    }
    val periodEps = when (period) {
        0 -> WatchStats.rangeEpisodes(7)
        2 -> WatchStats.rangeEpisodes(365)
        else -> WatchStats.monthEpisodes()
    }
    val periodLabel = listOf("本周", "本月", "累计")[period]
    val ranking = WatchStats.sourceRanking()
    val topSource = ranking.firstOrNull()
    val topShare = if (topSource != null && totalSec > 0) {
        (topSource.second * 100 / totalSec).toInt()
    } else {
        0
    }

    AppTopBarScaffold(
        titleContent = {
            Text(
                text = "观影统计",
                style = MaterialTheme.typography.headlineSmall,
                color = MaterialTheme.colorScheme.onSurface,
            )
        },
        navigationIcon = {
            TopBarActionBox(R.drawable.ic_arrow_left, "返回", onClick = onNavigateBack)
        },
    ) { topPad, _ ->
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 16.dp)
            .padding(bottom = 8.dp),
    ) {
        Spacer(Modifier.height(topPad + 8.dp))

        Surface(
            shape = RoundedCornerShape(22.dp),
            color = MaterialTheme.colorScheme.surface,
            modifier = Modifier
                .fillMaxWidth()
                .clickable { showTitles = true },
        ) {
            Column(Modifier.padding(12.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text(
                        "当前称号",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                    if (next != null) {
                        Text(
                            "距" + next.name + "还差 " +
                                max(0L, next.hours - totalSec / 3600L) + " 小时",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                    }
                }
                Spacer(Modifier.height(6.dp))
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text(
                        current?.name ?: "还没称号",
                        style = MaterialTheme.typography.titleLarge,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.onSurface,
                    )
                    Text(
                        "累计 " + formatHours(totalSec),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
                Spacer(Modifier.height(8.dp))
                val progress = if (next != null) {
                    val from = (current?.hours ?: 0L) * 3600L
                    val to = next.hours * 3600L
                    if (to > from) ((totalSec - from).toFloat() / (to - from)).coerceIn(0f, 1f) else 1f
                } else {
                    1f
                }
                LinearProgressIndicator(
                    progress = { progress },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(6.dp)
                        .clip(RoundedCornerShape(3.dp)),
                )
            }
        }
        Spacer(Modifier.height(8.dp))

        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            listOf("本周", "本月", "累计").forEachIndexed { index, label ->
                Surface(
                    shape = RoundedCornerShape(999.dp),
                    color = if (period == index) {
                        MaterialTheme.colorScheme.primaryContainer
                    } else {
                        MaterialTheme.colorScheme.surface
                    },
                    modifier = Modifier.clickable { period = index },
                ) {
                    Text(
                        label,
                        modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp),
                        color = if (period == index) {
                            MaterialTheme.colorScheme.onPrimaryContainer
                        } else {
                            MaterialTheme.colorScheme.onSurfaceVariant
                        },
                    )
                }
            }
        }
        Spacer(Modifier.height(8.dp))

        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            StatCard(periodLabel + "时长", formatHours(periodSec), Modifier.weight(1f))
            StatCard(periodLabel + "集数", periodEps.toString() + " 集", Modifier.weight(1f))
        }
        Spacer(Modifier.height(8.dp))
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            StatCard("追完", WatchStats.finishedCount().toString() + " 部", Modifier.weight(1f))
            StatCard("连续天数", WatchStats.streakDays().toString() + " 天", Modifier.weight(1f))
        }
        Spacer(Modifier.height(8.dp))

        Surface(
            shape = RoundedCornerShape(22.dp),
            color = MaterialTheme.colorScheme.surface,
            modifier = Modifier.fillMaxWidth(),
        ) {
            Column(Modifier.padding(12.dp)) {
                val selDay = WatchStats.dayKeyDaysAgo(selectedDay)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("近 7 天", style = MaterialTheme.typography.titleMedium)
                    Text(
                        formatHours(WatchStats.daySec(selDay)) + " · " +
                            WatchStats.dayEpisodes(selDay) + " 集",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.primary,
                    )
                }
                Spacer(Modifier.height(10.dp))
                val days = (6 downTo 0).toList()
                val maxSec = max(1L, days.maxOf { WatchStats.daySec(WatchStats.dayKeyDaysAgo(it)) })
                Row(
                    Modifier
                        .fillMaxWidth()
                        .height(120.dp),
                    horizontalArrangement = Arrangement.SpaceEvenly,
                    verticalAlignment = Alignment.Bottom,
                ) {
                    days.forEach { ago ->
                        val sec = WatchStats.daySec(WatchStats.dayKeyDaysAgo(ago))
                        val fraction = (sec.toFloat() / maxSec).coerceIn(0.02f, 1f)
                        Column(
                            horizontalAlignment = Alignment.CenterHorizontally,
                            modifier = Modifier
                                .width(36.dp)
                                .clickable { selectedDay = ago },
                        ) {
                            Box(
                                Modifier
                                    .width(16.dp)
                                    .height((92f * fraction).dp)
                                    .clip(RoundedCornerShape(4.dp))
                                    .background(
                                        if (selectedDay == ago) {
                                            MaterialTheme.colorScheme.primary
                                        } else {
                                            MaterialTheme.colorScheme.primary.copy(alpha = 0.45f)
                                        },
                                    ),
                            )
                            Spacer(Modifier.height(6.dp))
                            Text(
                                weekLabel(ago),
                                style = MaterialTheme.typography.bodySmall,
                                color = if (selectedDay == ago) {
                                    MaterialTheme.colorScheme.primary
                                } else {
                                    MaterialTheme.colorScheme.onSurfaceVariant
                                },
                            )
                        }
                    }
                }
            }
        }
        Spacer(Modifier.height(8.dp))

        Surface(
            shape = RoundedCornerShape(22.dp),
            color = MaterialTheme.colorScheme.surface,
            modifier = Modifier
                .fillMaxWidth()
                .clickable { showSources = true },
        ) {
            Column(Modifier.padding(12.dp)) {
                Text(
                    "最常看的源",
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
                Spacer(Modifier.height(6.dp))
                Text(
                    if (topSource != null) {
                        topSource.first + " · 占 " + topShare + "%"
                    } else {
                        "还没数据，看一集就有了"
                    },
                    style = MaterialTheme.typography.titleMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                )
            }
        }
        Spacer(Modifier.height(16.dp))
        Text(
            "数据从装上这版开始记，只存本机。",
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
    }
    }

    if (showTitles) {
        val unlocked = WatchStats.unlockedNames()
        AlertDialog(
            onDismissRequest = { showTitles = false },
            title = { Text("全部称号") },
            text = {
                Column {
                    WatchStats.titles.forEach { title ->
                        val got = title.name in unlocked || totalHours >= title.hours
                        Row(
                            Modifier
                                .fillMaxWidth()
                                .padding(vertical = 6.dp),
                            horizontalArrangement = Arrangement.SpaceBetween,
                        ) {
                            Text(
                                title.name,
                                color = if (got) {
                                    MaterialTheme.colorScheme.onSurface
                                } else {
                                    MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.5f)
                                },
                                fontWeight = if (got) FontWeight.Bold else FontWeight.Normal,
                            )
                            Text(
                                title.hours.toString() + " 小时" + if (got) " · 已解锁" else "",
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                style = MaterialTheme.typography.bodySmall,
                            )
                        }
                    }
                }
            },
            confirmButton = {
                TextButton(onClick = { showTitles = false }) { Text("知道了") }
            },
        )
    }

    if (showSources) {
        AlertDialog(
            onDismissRequest = { showSources = false },
            title = { Text("各源占比") },
            text = {
                Column {
                    if (ranking.isEmpty()) {
                        Text("还没数据")
                    } else {
                        ranking.take(10).forEach { (name, sec) ->
                            Row(
                                Modifier
                                    .fillMaxWidth()
                                    .padding(vertical = 6.dp),
                                horizontalArrangement = Arrangement.SpaceBetween,
                            ) {
                                Text(name)
                                Text(
                                    formatHours(sec) + " · " +
                                        if (totalSec > 0) (sec * 100 / totalSec).toInt() else 0,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    style = MaterialTheme.typography.bodySmall,
                                )
                            }
                        }
                    }
                }
            },
            confirmButton = {
                TextButton(onClick = { showSources = false }) { Text("知道了") }
            },
        )
    }
}

@Composable
private fun StatCard(label: String, value: String, modifier: Modifier = Modifier) {
    Surface(
        shape = RoundedCornerShape(22.dp),
        color = MaterialTheme.colorScheme.surface,
        modifier = modifier.height(72.dp),
    ) {
        Column(Modifier.padding(12.dp)) {
            Text(
                label,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            Spacer(Modifier.height(8.dp))
            Text(
                value,
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.onSurface,
            )
        }
    }
}

private fun formatHours(sec: Long): String {
    val hours = sec / 3600.0
    return if (hours >= 10) {
        String.format(java.util.Locale.US, "%.0f 小时", hours)
    } else {
        String.format(java.util.Locale.US, "%.1f 小时", hours)
    }
}

private fun weekLabel(daysAgo: Int): String {
    if (daysAgo == 0) return "今"
    val cal = java.util.Calendar.getInstance()
    cal.add(java.util.Calendar.DAY_OF_YEAR, -daysAgo)
    return listOf("日", "一", "二", "三", "四", "五", "六")[
        cal.get(java.util.Calendar.DAY_OF_WEEK) - 1,
    ]
}

// [61v1] 称号解锁弹窗：回弹放大 + 彩纸，浅黑底不遮画面，3.5 秒自动消失。
@Composable
fun WatchTitleUnlockOverlay() {
    val pending by WatchStats.pending.collectAsState()
    val title = pending ?: return
    val scale = remember(title) { Animatable(0.2f) }
    val confetti = remember(title) { Animatable(0f) }
    LaunchedEffect(title) {
        scale.animateTo(
            1f,
            spring(dampingRatio = Spring.DampingRatioMediumBouncy, stiffness = Spring.StiffnessLow),
        )
    }
    LaunchedEffect(title) {
        confetti.animateTo(1f, tween(durationMillis = 2200))
    }
    LaunchedEffect(title) {
        delay(3500)
        WatchStats.dismissPending()
    }
    Box(
        Modifier
            .fillMaxSize()
            .background(Color.Black.copy(alpha = 0.18f)), // [61v1] 不可点选，只停留 3.5 秒自动消失
        contentAlignment = Alignment.Center,
    ) {
        Canvas(Modifier.fillMaxSize()) {
            val colors = listOf(
                Color(0xFFFF5A5A), Color(0xFFFFB020), Color(0xFF34C759),
                Color(0xFF0A84FF), Color(0xFFBF5AF2), Color(0xFFFF375F),
            )
            for (i in 0 until 36) {
                val x = size.width * ((i * 37 % 100) / 100f)
                val speed = 0.7f + (i % 5) * 0.12f
                val y = size.height * confetti.value * speed - 40f
                drawRect(
                    color = colors[i % colors.size],
                    topLeft = Offset(x, y),
                    size = androidx.compose.ui.geometry.Size(10f, 16f),
                )
            }
        }
        Surface(
            shape = RoundedCornerShape(24.dp),
            color = MaterialTheme.colorScheme.surface.copy(alpha = 0.55f),
            shadowElevation = 12.dp,
            modifier = Modifier
                .width(260.dp)
                .scale(scale.value),
        ) {
            Column(
                Modifier.padding(horizontal = 20.dp, vertical = 28.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Text(
                    "恭喜解锁新称号",
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
                Spacer(Modifier.height(10.dp))
                Text(
                    title,
                    style = MaterialTheme.typography.headlineLarge,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                Spacer(Modifier.height(10.dp))
                Text(
                    "累计观看 " + formatHours(WatchStats.totalSec()),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        }
    }
}
EOF61
mkdir -p avbox/app/src/main/java/com/github/avbox/osc/ui
cat > avbox/app/src/main/java/com/github/avbox/osc/ui/WatchStatsActivity.kt <<'EOF61'
package com.github.avbox.osc.ui

import android.content.Context
import android.content.Intent
import androidx.compose.ui.platform.ComposeView
import com.github.avbox.osc.R
import com.github.avbox.osc.ui.base.BaseActivity
import com.github.avbox.osc.ui.components.SheetHostScaffold
import com.github.avbox.osc.ui.page.WatchStatsScreen
import com.github.avbox.osc.ui.theme.AVBoxTheme
import com.github.avbox.osc.ui.theme.enableTransparentEdgeToEdge

// [61v1] 观影统计页入口
class WatchStatsActivity : BaseActivity() {

    companion object {
        fun start(context: Context) {
            context.startActivity(Intent(context, WatchStatsActivity::class.java))
        }
    }

    override fun shouldRefreshAutoSize(): Boolean = true

    override fun hideSysBar() {
    }

    override fun init() {
        enableTransparentEdgeToEdge()
        findViewById<ComposeView>(R.id.compose_view).setContent {
            AVBoxTheme {
                SheetHostScaffold {
                    WatchStatsScreen(onNavigateBack = { finish() })
                }
            }
        }
    }
}
EOF61

python3 - <<'PY61'
import pathlib, sys
def patch(path, old, new):
    p = pathlib.Path(path)
    s = p.read_text(encoding="utf-8")
    if new in s:
        return
    if s.count(old) != 1:
        print("anchor miss", path, s.count(old), old[:80]); sys.exit(1)
    p.write_text(s.replace(old, new), encoding="utf-8")

sampler = "avbox/app/src/main/java/com/github/avbox/osc/player/PlaybackProgressSampler.kt"
patch(sampler,
 "import com.github.avbox.osc.data.WatchProgressStore",
 "import com.github.avbox.osc.data.WatchProgressStore\nimport com.github.avbox.osc.util.WatchStats // [61v1]")
patch(sampler,
 "        PlaybackProgress.onProgress(controller.vod(), position.toInt(), duration.toInt())",
 "        PlaybackProgress.onProgress(controller.vod(), position.toInt(), duration.toInt())\n        WatchStats.tick(controller.sourceKey(), controller.vod()) // [61v1]")
patch(sampler,
 "        PlaybackProgress.markFinished(controller.vod())",
 "        PlaybackProgress.markFinished(controller.vod())\n        WatchStats.markFinished(controller.vod()) // [61v1]")

settings = "avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt"
patch(settings,
 "import com.github.avbox.osc.ui.WatchRoomActivity // [59v1]",
 "import com.github.avbox.osc.ui.WatchRoomActivity // [59v1]\nimport com.github.avbox.osc.ui.WatchStatsActivity // [61v1]")
old_card = """                SettingsCard(SettingsCardPosition.LAST) { // [59v1]
                    SettingsRow(
                        title = "一起看",
                        subtitle = "创建或加入观影室，和朋友同步看同一集",
                        iconRes = R.drawable.ic_watch_room,
                        onClick = { WatchRoomActivity.start(context) },
                    )
                }"""
new_card = """                SettingsCard(SettingsCardPosition.MIDDLE) { // [59v1][61v1]
                    SettingsRow(
                        title = "一起看",
                        subtitle = "创建或加入观影室，和朋友同步看同一集",
                        iconRes = R.drawable.ic_watch_room,
                        onClick = { WatchRoomActivity.start(context) },
                    )
                }
                SettingsCard(SettingsCardPosition.LAST) { // [61v1]
                    SettingsRow(
                        title = "观影统计",
                        subtitle = "观看时长、集数和称号，只存本机",
                        iconRes = R.drawable.ic_settings_history,
                        onClick = { WatchStatsActivity.start(context) },
                    )
                }"""
patch(settings, old_card, new_card)

manifest = "avbox/app/src/main/AndroidManifest.xml"
# [61v3] 59v38 给 WatchRoomActivity 加了 windowSoftInputMode=adjustResize，锚点兼容新旧两行
stats_line = '        <activity android:name=".ui.WatchStatsActivity" android:exported="false" /> <!-- [61v1] -->'
room_new = '<activity android:name=".ui.WatchRoomActivity" android:exported="false" android:windowSoftInputMode="adjustResize" /> <!-- [59v1][59v38] -->'
room_old = '<activity android:name=".ui.WatchRoomActivity" android:exported="false" /> <!-- [59v1] -->'
ms = pathlib.Path(manifest).read_text(encoding="utf-8")
if stats_line not in ms:
    anchor = room_new if ms.count(room_new) == 1 else room_old
    patch(manifest, anchor, anchor + "\n" + stats_line)

detail = "avbox/app/src/main/java/com/github/avbox/osc/ui/DetailScreen.kt"
patch(detail,
 "import com.github.avbox.osc.player.WatchRoomManager // [59v1]",
 "import com.github.avbox.osc.player.WatchRoomManager // [59v1]\nimport com.github.avbox.osc.ui.page.WatchTitleUnlockOverlay // [61v1]")
patch(detail,
 "        VodCardMenu(vodMenu) { menuContext.jumpToSearch(it) }",
 "        VodCardMenu(vodMenu) { menuContext.jumpToSearch(it) }\n        WatchTitleUnlockOverlay() // [61v1]")
print("61 patch ok")
PY61

# === 61 v4 无痕完全不记（口径甲）产物校验 ===
# 守卫写在上方 WatchStats.kt heredoc 源头（全量重写、天然幂等）；此处只验产物终形：
# 两处守卫各恰好 1 处、位置在函数入口（紧跟签名、业务首行之前），HistoryHelper 同包 util 无需 import。
# 任一锚点计数 != 1 即 exit 1 大声失败，禁静默残包。
python3 - <<'PY61V4'
import pathlib, sys
ws_path = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/util/WatchStats.kt")
hh_path = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/util/HistoryHelper.kt")
for fp in (ws_path, hh_path):
    if not fp.is_file():
        print("61v4 anchor miss: file not found", fp); sys.exit(1)
ws = ws_path.read_text(encoding="utf-8")
hh = hh_path.read_text(encoding="utf-8")
checks = [
    ("WatchStats package", ws, "package com.github.avbox.osc.util", 1),
    ("HistoryHelper package", hh, "package com.github.avbox.osc.util", 1),
    ("HistoryHelper.isIncognito def", hh, "fun isIncognito(): Boolean", 1),
    ("tick incognito guard", ws,
     "    fun tick(sourceKey: String, vod: VodInfo?) {\n"
     "        if (HistoryHelper.isIncognito()) { // [61v4] 无痕完全不记；清采样基准，防关无痕后首 tick 补记封顶 10 秒\n"
     "            lastTickMs = 0L\n"
     "            return\n"
     "        }\n"
     "        val now = System.currentTimeMillis()", 1),
    ("markFinished incognito guard", ws,
     "    fun markFinished(vod: VodInfo?) {\n"
     "        if (HistoryHelper.isIncognito()) return // [61v4] 无痕完全不记：不记追完\n"
     "        val name = vod?.name?.takeIf { it.isNotEmpty() } ?: return", 1),
    ("isIncognito call sites", ws, "HistoryHelper.isIncognito()", 2),
    ("61v4 markers", ws, "[61v4]", 2),
]
for label, text, needle, want in checks:
    got = text.count(needle)
    if got != want:
        print("61v4 anchor miss:", label, "count", got, "want", want); sys.exit(1)
print("61v4 incognito guard ok")
PY61V4
