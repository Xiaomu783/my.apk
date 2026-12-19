#!/bin/bash
# [55v1] 官方主题页配色：大标题+手机预览、莫奈取色开关（真接系统动态取色）、
# 主题模式单选行、主题颜色色圆网格、配色风格下拉、色彩规范 SPEC_2026/SPEC_2021 下拉。
# SPEC 真接 MaterialKolor 6.0.0 dynamicColorScheme(specVersion=...)，持久化 KV，切换立刻变色。
# 纯黑/液态玻璃等其它设置保留在后面。首页海报底色调接近官方（饱和度提高、scrim 降低）。
# [55v2] 配色风格下拉末尾加“质感”= PaletteStyle.Cmf（MaterialKolor 6.0.0，tertiarySeedColor
# 可选第二种子色，由种子色色相旋转 60° 派生；Cmf 恒 SPEC_2026，specVersion 被引擎忽略）。
# [55v3] 彩虹圆=复位（莫奈开+默认种子/风格/SPEC），刷新图标同复位，自定义只走 + 号；
# 莫奈开时配色风格/色彩规范也能调：取系统动态种子色（system_accent1_500）按所选
# PaletteStyle+specVersion 重新生成方案，切换立刻变色。
# [55v4] 配色风格下拉弹窗太长（10 项撑满屏）：ThemeDropdownRow 的 DropdownMenu 限高
# 280.dp（约 5 项）超出滚动，色彩规范下拉共用同一行组件、同规格；选中/点击逻辑不变。
# [55v5] 配色风格/色彩规范两下拉弹窗改到右边弹出：DropdownMenu 包右对齐锚点 Box，
# 菜单右边缘贴行右端（与右侧值对齐）；限高 280.dp 保留，点选逻辑不变。
# [55v6] 主题审计整改：质感 SPEC 禁用标注、<12 风格/SPEC 回落、胶囊跟海报底联动、
# 默认莫奈直用系统方案、复位含模式/纯黑去双入口、纯黑不被海报覆盖、无彩海报不染色、
# 下拉锚点 BottomEnd 向下展开不截断+选中态、KV 兜底批量落盘、缓存有界、window 背景跟随、
# 版本胶囊字色配对、死代码清理、守卫补全。
# [55v7] 主题对比度整改：副标题去 alpha、玻璃胶囊联动色+alpha 下限、底栏垫底、
# 分区罩纱保对比、质感 SPEC 显示值、色圆选中描边、pill 跟 App 主题。
# [55v8] 构建红修复：右侧胶囊行尾注释吃掉参数逗号（verticalAlignment 误入 Modifier 链），逗号移注释前。
# [55v9] 默认种子改 HarBox 蓝（预设蓝 2196F3 单源引用）；存量莫奈开+旧默认红迁移到蓝，
# 自定义来源自选的红不动。关莫奈落蓝、彩虹复位落蓝。
# [55v10] 调色逻辑改和官方一样（2026-12-15 用户实机对照官方版定）：彩虹圆=
# 莫奈动态取色（开莫奈即选中、点它只开莫奈不复位），复位独立 ↻ 圆；
# 配色风格/色彩规范仅自定义配色时生效（副标题回官方文案、莫奈开禁用），
# 莫奈开直用系统动态方案不再按风格/SPEC 重生成。默认种子仍 HarBox 蓝。
set -e
# [debt-guard-55] 工程债批1终态总守卫三态：全命中跳过/零命中首跑/部分命中 exit 1 不落盘
_debt_root="$(cd "$(dirname "$0")/../.." && pwd)"
_debt_hit=0; _debt_total=2
grep -qF '[55v10]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
grep -qF '[55v10]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
if [ "$_debt_hit" -eq "$_debt_total" ]; then echo "[debt-guard-55] 终态 token 全命中，已应用，跳过整脚本"; exit 0; fi
if [ "$_debt_hit" -ne 0 ]; then echo "[debt-guard-55] ERROR 部分命中 $_debt_hit/$_debt_total，部分应用态，exit 1 不落盘" >&2; exit 1; fi
cd avbox
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[55v1] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label):
    n = s.count(old)
    if n != 1: die("%s 锚点异常（期望 1，实际 %d）" % (label, n))
    return s.replace(old, new, 1)

PAGE = "app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt"
page = read(PAGE)
if "[55v1]" in page:
    for p, k in [
        ("app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt", "specVersion = spec"),
        ("app/src/main/java/com/github/avbox/osc/ui/theme/ThemeConfig.kt", "DefaultSpecVersion"),
        ("app/src/main/java/com/github/avbox/osc/util/KVKeys.kt", "THEME_SPEC_VERSION"),
        ("app/src/main/java/com/github/avbox/osc/ui/components/HomeBackdrop.kt", "[55v1]"),
        ("app/src/main/java/com/github/avbox/osc/ui/theme/Theme.kt", "AppThemeState."),
        ("app/src/main/res/values/strings.xml", "theme_spec"),
        ("app/src/main/java/com/github/avbox/osc/ui/components/HomeHeroBackdrop.kt", "[55v1]"),
    ]:
        if k not in read(p): die("已标记但 %s 缺 %s" % (p, k))
    print("[55v1] 已应用，跳过"); sys.exit(0)

# ---- KVKeys ----
p = "app/src/main/java/com/github/avbox/osc/util/KVKeys.kt"; s = read(p)
s = rep(s, '    const val THEME_PURE_BLACK = "theme_pure_black"',
        '    const val THEME_PURE_BLACK = "theme_pure_black"\n    const val THEME_SPEC_VERSION = "theme_spec_version" // [55v1]', "KVKeys")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- ThemeConfig ----
p = "app/src/main/java/com/github/avbox/osc/ui/theme/ThemeConfig.kt"; s = read(p)
s = rep(s, "import com.materialkolor.PaletteStyle",
        "import com.materialkolor.PaletteStyle\nimport com.materialkolor.dynamiccolor.ColorSpec // [55v1]", "ThemeConfig import")
s = rep(s, "    val pureBlack: Boolean,\n)",
        "    val pureBlack: Boolean,\n    val spec: ColorSpec.SpecVersion = DefaultSpecVersion, // [55v1]\n)", "ThemeConfig spec 字段")
s = rep(s, "val DefaultPaletteStyle: PaletteStyle = PaletteStyle.TonalSpot",
        "val DefaultPaletteStyle: PaletteStyle = PaletteStyle.TonalSpot\n\n"
        "val DefaultSpecVersion: ColorSpec.SpecVersion = ColorSpec.SpecVersion.SPEC_2026 // [55v1]\n\n"
        "val SpecVersions: List<Pair<ColorSpec.SpecVersion, String>> = listOf( // [55v1]\n"
        "    ColorSpec.SpecVersion.SPEC_2026 to \"SPEC_2026\",\n"
        "    ColorSpec.SpecVersion.SPEC_2021 to \"SPEC_2021\",\n)", "ThemeConfig spec 默认值")
for old, new in [
    ("0xFFD02020", "0xFFF44336"), ("0xFFE07A00", "0xFFFF9800"), ("0xFFB08000", "0xFFFFC107"),
    ("0xFF208040", "0xFF4CAF50"), ("0xFF008080", "0xFF009688"), ("0xFF1B6EF3", "0xFF2196F3"),
    ("0xFF6750A4", "0xFF9C27B0"), ("0xFFB04080", "0xFFE91E63"),
]:
    s = rep(s, old, new, "PresetSeeds " + old)
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- AppThemeState ----
p = "app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt"; s = read(p)
s = rep(s, "import com.materialkolor.PaletteStyle",
        "import com.materialkolor.PaletteStyle\nimport com.materialkolor.dynamiccolor.ColorSpec // [55v1]", "AppThemeState import")
s = rep(s, "        pureBlack = KV.get(KVKeys.THEME_PURE_BLACK, false),",
        "        pureBlack = KV.get(KVKeys.THEME_PURE_BLACK, false),\n"
        "        spec = runCatching { ColorSpec.SpecVersion.valueOf(KV.get(KVKeys.THEME_SPEC_VERSION, \"\")) } // [55v1]\n"
        "            .getOrDefault(DefaultSpecVersion),", "AppThemeState load spec")
s = rep(s, "    var pureBlack: Boolean",
        "    var spec: ColorSpec.SpecVersion // [55v1]\n"
        "        get() = current.spec\n"
        "        set(value) {\n"
        "            KV.put(KVKeys.THEME_SPEC_VERSION, value.name)\n"
        "            current = current.copy(spec = value)\n"
        "        }\n\n"
        "    var pureBlack: Boolean", "AppThemeState spec setter")
s = rep(s, "config.source == ThemeSource.CUSTOM -> customScheme(config.seedArgb, dark, config.style)",
        "config.source == ThemeSource.CUSTOM -> customScheme(config.seedArgb, dark, config.style, config.spec) // [55v1]",
        "resolveScheme spec")
s = rep(s, """    private val schemeCache = ConcurrentHashMap<Triple<Int, Boolean, PaletteStyle>, ColorScheme>()

    fun customScheme(seedArgb: Int, isDark: Boolean, style: PaletteStyle): ColorScheme =
        schemeCache.getOrPut(Triple(seedArgb, isDark, style)) {
            dynamicColorScheme(seedColor = Color(seedArgb), isDark = isDark, style = style)
        }

    private val previewCache = ConcurrentHashMap<Pair<Int, PaletteStyle>, ColorScheme>()

    suspend fun previewScheme(seedArgb: Int, style: PaletteStyle): ColorScheme {
        previewCache[seedArgb to style]?.let { return it }
        return withContext(Dispatchers.Default) {
            previewCache.getOrPut(seedArgb to style) {
                dynamicColorScheme(seedColor = Color(seedArgb), isDark = false, style = style)
            }
        }
    }""",
        """    private val schemeCache = ConcurrentHashMap<String, ColorScheme>() // [55v1] 缓存键含 spec

    fun customScheme(
        seedArgb: Int,
        isDark: Boolean,
        style: PaletteStyle,
        spec: ColorSpec.SpecVersion = current.spec, // [55v1]
    ): ColorScheme =
        schemeCache.getOrPut("$seedArgb|$isDark|$style|$spec") {
            dynamicColorScheme(seedColor = Color(seedArgb), isDark = isDark, style = style, specVersion = spec)
        }

    private val previewCache = ConcurrentHashMap<String, ColorScheme>() // [55v1]

    suspend fun previewScheme(
        seedArgb: Int,
        style: PaletteStyle,
        spec: ColorSpec.SpecVersion = current.spec, // [55v1]
    ): ColorScheme {
        val key = "$seedArgb|$style|$spec"
        previewCache[key]?.let { return it }
        return withContext(Dispatchers.Default) {
            previewCache.getOrPut(key) {
                dynamicColorScheme(seedColor = Color(seedArgb), isDark = false, style = style, specVersion = spec)
            }
        }
    }""", "customScheme specVersion")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- Theme.kt ----
p = "app/src/main/java/com/github/avbox/osc/ui/theme/Theme.kt"; s = read(p)
s = rep(s, """        config.source == ThemeSource.CUSTOM -> remember(config.seedArgb, darkTheme, config.style) {
            AppThemeState.customScheme(config.seedArgb, darkTheme, config.style)
        }""",
        """        config.source == ThemeSource.CUSTOM -> remember(config.seedArgb, darkTheme, config.style, config.spec) { // [55v1]
            AppThemeState.customScheme(config.seedArgb, darkTheme, config.style, config.spec)
        }""", "Theme.kt spec")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- strings ----
p = "app/src/main/res/values/strings.xml"; s = read(p)
s = rep(s, '    <string name="theme_palette_style">配色风格</string>',
        '    <string name="theme_palette_style">配色风格</string>\n'
        '    <string name="theme_dynamic_color">动态取色</string>\n'
        '    <string name="theme_monet">莫奈取色</string>\n'
        '    <string name="theme_monet_hint">仅在 Android 12+ 设备上工作</string>\n'
        '    <string name="theme_spec">色彩规范</string>\n'
        '    <string name="theme_custom_only_hint">仅自定义配色时生效</string>', "strings")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- HomeBackdrop / HomeHeroBackdrop 底色 ----
p = "app/src/main/java/com/github/avbox/osc/ui/components/HomeBackdrop.kt"; s = read(p)
s = rep(s, "private const val MAX_SATURATION = 0.14f",
        "private const val MAX_SATURATION = 0.45f // [55v1] 官方底色饱和度提高", "MAX_SATURATION")
s = rep(s, "private const val LIGHT_VALUE = 0.96f",
        "private const val LIGHT_VALUE = 0.93f // [55v1]", "LIGHT_VALUE")
s = rep(s, "private const val DARK_VALUE = 0.24f",
        "private const val DARK_VALUE = 0.30f // [55v1]", "DARK_VALUE")
s = rep(s, "        hsv[1] = hsv[1].coerceAtMost(MAX_SATURATION)",
        "        hsv[1] = if (isDark) hsv[1].coerceIn(0.25f, MAX_SATURATION) // [55v1] 深色带海报色调\n"
        "        else hsv[1].coerceIn(0.10f, 0.28f) // [55v1] 浅色防过曝", "surfaceOf 饱和度")
pathlib.Path(p).write_text(s, encoding="utf-8")

p = "app/src/main/java/com/github/avbox/osc/ui/components/HomeHeroBackdrop.kt"; s = read(p)
s = rep(s, "private const val HOME_HERO_BACKDROP_TOP_SCRIM = 0.54f",
        "private const val HOME_HERO_BACKDROP_TOP_SCRIM = 0.42f // [55v1]", "TOP_SCRIM")
s = rep(s, "private const val HOME_HERO_BACKDROP_MIN_SCRIM = 0.6f",
        "private const val HOME_HERO_BACKDROP_MIN_SCRIM = 0.48f // [55v1]", "MIN_SCRIM")
s = rep(s, "    0.33f to 0.86f,\n    1f to 0.84f,",
        "    0.33f to 0.72f, // [55v1] scrim 降低，海报模糊底透出\n    1f to 0.68f, // [55v1]", "RevealStops")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- ThemeSettingsPage ----
s = page
for old, new, label in [
    ("import androidx.compose.material.icons.filled.Check",
     "import androidx.compose.material.icons.filled.Add\nimport androidx.compose.material.icons.filled.Check\n"
     "import androidx.compose.material.icons.filled.KeyboardArrowDown\nimport androidx.compose.material.icons.filled.Refresh", "icons import"),
    ("import androidx.compose.material3.FilterChip",
     "import androidx.compose.material3.DropdownMenu\nimport androidx.compose.material3.DropdownMenuItem\n"
     "import androidx.compose.material3.FilterChip\nimport androidx.compose.material3.HorizontalDivider", "dropdown import"),
    ("import androidx.compose.ui.graphics.Color",
     "import androidx.compose.ui.graphics.Brush\nimport androidx.compose.ui.graphics.Color", "Brush import"),
    ("import com.github.avbox.osc.ui.components.SettingsGroup",
     "import com.github.avbox.osc.ui.components.SettingsGroup\nimport com.github.avbox.osc.ui.components.SettingsOptionRow", "OptionRow import"),
    ("import com.github.avbox.osc.ui.theme.AppThemeState",
     "import com.github.avbox.osc.ui.theme.AppThemeState\nimport com.github.avbox.osc.ui.theme.DefaultPaletteStyle\n"
     "import com.github.avbox.osc.ui.theme.DefaultSeedArgb\nimport com.github.avbox.osc.ui.theme.DefaultSpecVersion\n"
     "import com.github.avbox.osc.ui.theme.SpecVersions", "theme import"),
    ("style = MaterialTheme.typography.headlineSmall,",
     "style = MaterialTheme.typography.headlineLarge, // [55v1] 大标题", "大标题"),
    ("""            onConfirm = { argb ->
                AppThemeState.seed = argb
            },""",
     """            onConfirm = { argb ->
                AppThemeState.source = ThemeSource.CUSTOM // [55v1] 自定义色即关莫奈
                AppThemeState.seed = argb
            },""", "seedPicker 关莫奈"),
]:
    s = rep(s, old, new, label)

start_marker = "            SettingsGroup(title = stringResource(R.string.theme_color)) {"
end_marker = "            SettingsGroup(title = stringResource(R.string.theme_app_effects)) {"
if s.count(start_marker) != 1: die("theme_color 组锚点异常")
if s.count(end_marker) != 1: die("theme_app_effects 组锚点异常")
start = s.index(start_marker); end = s.index(end_marker, start)
new_block = '''            // [55v1] 官方主题页：动态取色/主题模式/主题颜色/配色风格/色彩规范
            SettingsGroup(title = stringResource(R.string.theme_dynamic_color)) {
                SettingsCard(SettingsCardPosition.SINGLE) {
                    SettingsSwitchRow(
                        title = stringResource(R.string.theme_monet),
                        subtitle = stringResource(R.string.theme_monet_hint),
                        checked = !isCustom,
                        onCheckedChange = { checked ->
                            AppThemeState.source =
                                if (checked) ThemeSource.SYSTEM else ThemeSource.CUSTOM
                        },
                    )
                }
            }

            SettingsGroup(title = stringResource(R.string.theme_mode)) {
                SettingsCard(SettingsCardPosition.SINGLE) {
                    Column(modifier = Modifier.fillMaxWidth()) {
                        listOf(
                            ThemeMode.FOLLOW_SYSTEM to R.string.theme_mode_auto,
                            ThemeMode.LIGHT to R.string.theme_mode_light,
                            ThemeMode.DARK to R.string.theme_mode_dark,
                        ).forEachIndexed { index, (mode, labelRes) ->
                            if (index > 0) {
                                HorizontalDivider(
                                    color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f),
                                    modifier = Modifier.padding(horizontal = 16.dp),
                                )
                            }
                            SettingsOptionRow(
                                title = stringResource(labelRes),
                                selected = config.mode == mode,
                                onClick = { AppThemeState.mode = mode },
                            )
                        }
                    }
                }
            }

            SettingsGroup(title = stringResource(R.string.theme_color)) {
                SettingsCard(SettingsCardPosition.SINGLE) {
                    SeedColorGrid(
                        currentSeed = config.seedArgb,
                        onSeedSelected = { argb ->
                            AppThemeState.source = ThemeSource.CUSTOM
                            AppThemeState.seed = argb
                        },
                        onCustomClick = { seedPickerOpen = true },
                        onResetClick = {
                            AppThemeState.source = ThemeSource.CUSTOM
                            AppThemeState.seed = DefaultSeedArgb
                            AppThemeState.style = DefaultPaletteStyle
                            AppThemeState.spec = DefaultSpecVersion
                        },
                    )
                }
                SettingsCard(SettingsCardPosition.SINGLE) {
                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_palette_style),
                        subtitle = stringResource(R.string.theme_custom_only_hint),
                        valueText = stringResource(
                            PaletteStyles.firstOrNull { it.first == config.style }?.second
                                ?: R.string.theme_style_tonal_spot
                        ),
                        enabled = isCustom,
                        options = PaletteStyles.map { it.first to stringResource(it.second) },
                        onSelected = { AppThemeState.style = it },
                    )
                }
                SettingsCard(SettingsCardPosition.SINGLE) {
                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_spec),
                        subtitle = stringResource(R.string.theme_custom_only_hint),
                        valueText = SpecVersions.firstOrNull { it.first == config.spec }?.second
                            ?: "SPEC_2026",
                        enabled = isCustom,
                        options = SpecVersions,
                        onSelected = { AppThemeState.spec = it },
                    )
                }
                SettingsCard(SettingsCardPosition.SINGLE) {
                    SettingsSwitchRow(
                        title = stringResource(R.string.theme_pure_black),
                        checked = config.pureBlack,
                        onCheckedChange = { AppThemeState.pureBlack = it },
                    )
                }
            }

'''
s = s[:start] + new_block + s[end:]

helpers = '''
// [55v1] 官方色圆网格：彩虹自定义 + 预设色 + 加号 + 重置
@Composable
private fun SeedColorGrid(
    currentSeed: Int,
    onSeedSelected: (Int) -> Unit,
    onCustomClick: () -> Unit,
    onResetClick: () -> Unit,
) {
    val isPreset = PresetSeeds.any { it.second == currentSeed }
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp, vertical = 16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        val cells: List<@Composable () -> Unit> = buildList {
            add {
                SeedCircle(selected = !isPreset, onClick = onCustomClick) {
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .background(
                                Brush.sweepGradient(
                                    listOf(
                                        Color(0xFFF44336), Color(0xFFFF9800), Color(0xFFFFC107),
                                        Color(0xFF4CAF50), Color(0xFF009688), Color(0xFF2196F3),
                                        Color(0xFF9C27B0), Color(0xFFE91E63), Color(0xFFF44336),
                                    )
                                ),
                                CircleShape,
                            )
                    )
                }
            }
            PresetSeeds.forEach { (_, argb) ->
                add {
                    SeedCircle(selected = currentSeed == argb, onClick = { onSeedSelected(argb) }) {
                        Box(
                            modifier = Modifier
                                .fillMaxSize()
                                .background(Color(argb), CircleShape)
                        )
                    }
                }
            }
            add {
                SeedCircle(selected = false, onClick = onCustomClick) {
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .background(MaterialTheme.colorScheme.surfaceVariant, CircleShape),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            imageVector = Icons.Filled.Add,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.onSurface,
                        )
                    }
                }
            }
            add {
                SeedCircle(selected = false, onClick = onResetClick) {
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .background(MaterialTheme.colorScheme.surfaceVariant, CircleShape),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            imageVector = Icons.Filled.Refresh,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.onSurface,
                        )
                    }
                }
            }
        }
        cells.chunked(6).forEach { rowCells ->
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
            ) {
                rowCells.forEach { cell -> cell() }
                repeat(6 - rowCells.size) { Spacer(Modifier.size(56.dp)) }
            }
        }
    }
}

@Composable
private fun SeedCircle(selected: Boolean, onClick: () -> Unit, content: @Composable () -> Unit) {
    Box(
        modifier = Modifier
            .size(56.dp)
            .clip(CircleShape)
            .clickable(onClick = onClick)
            .then(
                if (selected) Modifier.background(
                    MaterialTheme.colorScheme.primary.copy(alpha = 0.18f), CircleShape
                ) else Modifier
            )
            .padding(4.dp),
        contentAlignment = Alignment.Center,
    ) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .clip(CircleShape)
        ) { content() }
    }
}

// [55v1] 官方下拉行（配色风格/色彩规范）
@Composable
private fun <T> ThemeDropdownRow(
    title: String,
    subtitle: String,
    valueText: String,
    enabled: Boolean,
    options: List<Pair<T, String>>,
    onSelected: (T) -> Unit,
) {
    var expanded by remember { mutableStateOf(false) }
    Box(modifier = Modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = 64.dp)
                .alpha(if (enabled) 1f else DisabledAlpha)
                .clickable(enabled = enabled) { expanded = true }
                .padding(horizontal = 16.dp, vertical = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = title,
                    style = MaterialTheme.typography.titleMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            Text(
                text = valueText,
                style = MaterialTheme.typography.bodyLarge,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            Icon(
                imageVector = Icons.Filled.KeyboardArrowDown,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        }
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            options.forEach { (value, label) ->
                DropdownMenuItem(
                    text = { Text(label) },
                    onClick = {
                        expanded = false
                        onSelected(value)
                    },
                )
            }
        }
    }
}
'''
s = s.rstrip() + "\n" + helpers
if s.count("{") != s.count("}"):
    die("ThemeSettingsPage 花括号不平衡 %d/%d" % (s.count("{"), s.count("}")))
pathlib.Path(PAGE).write_text(s, encoding="utf-8")
print("[55v1] 官方主题页 + SPEC 真接 + 首页底色已落盘")
PYEOF
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[55v2] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label):
    n = s.count(old)
    if n != 1: die("%s 锚点异常（期望 1，实际 %d）" % (label, n))
    return s.replace(old, new, 1)

TC = "app/src/main/java/com/github/avbox/osc/ui/theme/ThemeConfig.kt"
ATS = "app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt"
STR = "app/src/main/res/values/strings.xml"
tc = read(TC); ats = read(ATS); strings = read(STR)
if "[55v2]" in tc:
    for s, k, label in [
        (tc, "PaletteStyle.Cmf() to R.string.theme_style_cmf", "ThemeConfig Cmf"),
        (ats, "tertiarySeedColor", "AppThemeState Cmf 第二种子色"),
        (ats, '"Cmf" -> PaletteStyle.Cmf()', "AppThemeState Cmf 持久化查表"),
        (strings, 'name="theme_style_cmf"', "strings 质感"),
    ]:
        if k not in s: die("已标记但缺 " + label)
    print("[55v2] 已应用，跳过"); sys.exit(0)

# ---- ThemeConfig：风格列表末尾加质感 Cmf ----
tc = rep(tc, "    PaletteStyle.FruitSalad to R.string.theme_style_fruit_salad,\n)",
         "    PaletteStyle.FruitSalad to R.string.theme_style_fruit_salad,\n"
         "    PaletteStyle.Cmf() to R.string.theme_style_cmf, // [55v2] 质感\n)", "ThemeConfig Cmf")
pathlib.Path(TC).write_text(tc, encoding="utf-8")

# ---- strings：质感 ----
strings = rep(strings, '    <string name="theme_style_fruit_salad">水果沙拉</string>',
              '    <string name="theme_style_fruit_salad">水果沙拉</string>\n'
              '    <string name="theme_style_cmf">质感</string>', "strings 质感")
pathlib.Path(STR).write_text(strings, encoding="utf-8")

# ---- AppThemeState：持久化查表补 Cmf（48 的 when 表漏 Cmf/Neutral/Monochrome，一并补） ----
if '"FruitSalad" -> PaletteStyle.FruitSalad' in ats:
    add = ""
    for name in ["Neutral", "Monochrome"]:
        if '"%s" -> PaletteStyle.%s' % (name, name) not in ats:
            add += '        "%s" -> PaletteStyle.%s\n' % (name, name)
    add += '        "Cmf" -> PaletteStyle.Cmf() // [55v2] 质感持久化\n'
    ats = rep(ats, '        "FruitSalad" -> PaletteStyle.FruitSalad\n',
              '        "FruitSalad" -> PaletteStyle.FruitSalad\n' + add, "AppThemeState Cmf 查表")
elif "PaletteStyle.valueOf(" in ats:
    ats = rep(ats, '        style = runCatching { PaletteStyle.valueOf(KV.get(KVKeys.THEME_PALETTE_STYLE, "")) }\n            .getOrDefault(DefaultPaletteStyle),',
              '        style = when (KV.get(KVKeys.THEME_PALETTE_STYLE, "")) { // [55v2] 6.0.0 无 valueOf，查表含质感\n'
              '        "TonalSpot" -> PaletteStyle.TonalSpot\n'
              '        "Vibrant" -> PaletteStyle.Vibrant\n'
              '        "Expressive" -> PaletteStyle.Expressive\n'
              '        "Neutral" -> PaletteStyle.Neutral\n'
              '        "Monochrome" -> PaletteStyle.Monochrome\n'
              '        "Fidelity" -> PaletteStyle.Fidelity\n'
              '        "Content" -> PaletteStyle.Content\n'
              '        "Rainbow" -> PaletteStyle.Rainbow\n'
              '        "FruitSalad" -> PaletteStyle.FruitSalad\n'
              '        "Cmf" -> PaletteStyle.Cmf()\n'
              '        else -> DefaultPaletteStyle\n'
              '    },', "AppThemeState Cmf 查表(valueOf)")
else:
    die("AppThemeState 风格持久化锚点异常（when 表与 valueOf 都没有）")

# ---- AppThemeState：Cmf 第二种子色派生 + customScheme/previewScheme 真接 ----
ats = rep(ats, "    private val schemeCache = ConcurrentHashMap<String, ColorScheme>() // [55v1] 缓存键含 spec",
          "    // [55v2] 质感 Cmf 第二种子色：由种子色色相旋转 60° 派生（tertiarySeedColor 可选，不传则引擎降彩回落）\n"
          "    private fun effectiveStyle(seedArgb: Int, style: PaletteStyle): PaletteStyle {\n"
          "        if (style !is PaletteStyle.Cmf) return style\n"
          "        val hsv = FloatArray(3)\n"
          "        android.graphics.Color.colorToHSV(seedArgb, hsv)\n"
          "        hsv[0] = (hsv[0] + 60f) % 360f\n"
          "        return PaletteStyle.Cmf(\n"
          "            tertiarySeedColor = Color(android.graphics.Color.HSVToColor(hsv)),\n"
          "        )\n"
          "    }\n\n"
          "    private val schemeCache = ConcurrentHashMap<String, ColorScheme>() // [55v1] 缓存键含 spec",
          "AppThemeState effectiveStyle")
ats = rep(ats, "            dynamicColorScheme(seedColor = Color(seedArgb), isDark = isDark, style = style, specVersion = spec)",
          "            dynamicColorScheme(seedColor = Color(seedArgb), isDark = isDark, style = effectiveStyle(seedArgb, style), specVersion = spec) // [55v2]",
          "customScheme Cmf")
ats = rep(ats, "                dynamicColorScheme(seedColor = Color(seedArgb), isDark = false, style = style, specVersion = spec)",
          "                dynamicColorScheme(seedColor = Color(seedArgb), isDark = false, style = effectiveStyle(seedArgb, style), specVersion = spec) // [55v2]",
          "previewScheme Cmf")
pathlib.Path(ATS).write_text(ats, encoding="utf-8")
print("[55v2] 质感 Cmf 已落盘")
PYEOF
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[55v3] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label):
    n = s.count(old)
    if n != 1: die("%s 锚点异常（期望 1，实际 %d）" % (label, n))
    return s.replace(old, new, 1)

PAGE = "app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt"
ATS = "app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt"
page = read(PAGE); ats = read(ATS)
if "[55v3]" in page:
    for s, k, label in [
        (page, "isResetState", "彩虹复位选中态"),
        (ats, "system_accent1_500", "莫奈种子色"),
        (ats, "customScheme(systemSeedArgb(context, dark), dark, config.style, config.spec)", "莫奈走风格/SPEC"),
    ]:
        if k not in s: die("已标记但缺 " + label)
    if "theme_custom_only_hint" in page: die("已标记但副标题未去掉")
    print("[55v3] 已应用，跳过"); sys.exit(0)

# ---- 页面：彩虹=复位、刷新同复位、+ 自定义、下拉常开去副标题 ----
s = page
s = rep(s, """                    SeedColorGrid(
                        currentSeed = config.seedArgb,""",
        """                    SeedColorGrid(
                        currentSeed = config.seedArgb,
                        isCustom = isCustom, // [55v3]
                        isResetState = !isCustom && config.seedArgb == DefaultSeedArgb && // [55v3] 复位态
                            config.style == DefaultPaletteStyle && config.spec == DefaultSpecVersion,""",
        "SeedColorGrid 复位态参数")
s = rep(s, """                        onResetClick = {
                            AppThemeState.source = ThemeSource.CUSTOM""",
        """                        onResetClick = { // [55v3] 复位=莫奈开+默认种子/风格/SPEC
                            AppThemeState.source = ThemeSource.SYSTEM""",
        "复位回莫奈")
s = rep(s, """                        title = stringResource(R.string.theme_palette_style),
                        subtitle = stringResource(R.string.theme_custom_only_hint),""",
        """                        title = stringResource(R.string.theme_palette_style),
                        subtitle = "", // [55v3] 莫奈开也能调""",
        "风格下拉副标题")
s = rep(s, """                        title = stringResource(R.string.theme_spec),
                        subtitle = stringResource(R.string.theme_custom_only_hint),""",
        """                        title = stringResource(R.string.theme_spec),
                        subtitle = "", // [55v3] 莫奈开也能调""",
        "规范下拉副标题")
s = rep(s, """                        enabled = isCustom,
                        options = PaletteStyles.map { it.first to stringResource(it.second) },""",
        """                        enabled = true, // [55v3]
                        options = PaletteStyles.map { it.first to stringResource(it.second) },""",
        "风格下拉常开")
s = rep(s, """                        enabled = isCustom,
                        options = SpecVersions,""",
        """                        enabled = true, // [55v3]
                        options = SpecVersions,""",
        "规范下拉常开")
s = rep(s, """private fun SeedColorGrid(
    currentSeed: Int,""",
        """private fun SeedColorGrid(
    currentSeed: Int,
    isCustom: Boolean, // [55v3]
    isResetState: Boolean, // [55v3]""",
        "SeedColorGrid 签名")
s = rep(s, "                SeedCircle(selected = !isPreset, onClick = onCustomClick) {",
        "                SeedCircle(selected = isResetState, onClick = onResetClick) { // [55v3] 彩虹=复位",
        "彩虹复位")
s = rep(s, "                    SeedCircle(selected = currentSeed == argb, onClick = { onSeedSelected(argb) }) {",
        "                    SeedCircle(selected = isCustom && currentSeed == argb, onClick = { onSeedSelected(argb) }) { // [55v3]",
        "预设选中态")
s = rep(s, "                SeedCircle(selected = false, onClick = onCustomClick) {",
        "                SeedCircle(selected = isCustom && !isPreset, onClick = onCustomClick) { // [55v3] 自定义只走加号",
        "加号自定义选中态")
s = rep(s, """                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )""",
        """                if (subtitle.isNotEmpty()) { // [55v3] 无副标题不占行
                    Text(
                        text = subtitle,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }""",
        "下拉副标题条件渲染")
pathlib.Path(PAGE).write_text(s, encoding="utf-8")

# ---- AppThemeState：莫奈开取系统种子色按风格/SPEC 生成 ----
ats = rep(ats, """    fun resolveScheme(context: Context, config: ThemeConfig, dark: Boolean): ColorScheme = when {
        config.source == ThemeSource.CUSTOM -> customScheme(config.seedArgb, dark, config.style, config.spec) // [55v1]
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
            if (dark) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
        dark -> darkColorScheme()
        else -> lightColorScheme()
    }""",
        """    // [55v3] 莫奈种子色：系统动态取色的 accent1 500 色阶（取不到回落动态方案 primary）
    private fun systemSeedArgb(context: Context, dark: Boolean): Int {
        val resId = context.resources.getIdentifier("system_accent1_500", "color", "android")
        if (resId != 0) {
            runCatching { context.getColor(resId) }.getOrNull()?.let { return it }
        }
        val system = if (dark) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
        return system.primary.toArgb()
    }

    fun resolveScheme(context: Context, config: ThemeConfig, dark: Boolean): ColorScheme = when {
        config.source == ThemeSource.CUSTOM -> customScheme(config.seedArgb, dark, config.style, config.spec) // [55v1]
        // [55v3] 莫奈开也走所选配色风格+色彩规范，切换立刻变色
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
            customScheme(systemSeedArgb(context, dark), dark, config.style, config.spec)
        dark -> darkColorScheme()
        else -> lightColorScheme()
    }""",
        "resolveScheme 莫奈走风格/SPEC")
pathlib.Path(ATS).write_text(ats, encoding="utf-8")
print("[55v3] 彩虹复位 + 莫奈风格/SPEC 已落盘")
PYEOF
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[55v4] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label):
    n = s.count(old)
    if n != 1: die("%s 锚点异常（期望 1，实际 %d）" % (label, n))
    return s.replace(old, new, 1)

PAGE = "app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt"
page = read(PAGE)
if "[55v4]" in page:
    if "Modifier.heightIn(max = 280.dp)" not in page: die("已标记但缺下拉限高")
    print("[55v4] 已应用，跳过"); sys.exit(0)

# ---- 下拉弹窗限高：风格/规范共用 ThemeDropdownRow，一处同规格 ----
s = rep(page,
        "        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {",
        """        DropdownMenu(
            expanded = expanded,
            onDismissRequest = { expanded = false },
            modifier = Modifier.heightIn(max = 280.dp), // [55v4] 限高约 5 项，超出滚动
        ) {""",
        "下拉弹窗限高")
pathlib.Path(PAGE).write_text(s, encoding="utf-8")
print("[55v4] 下拉弹窗限高已落盘")
PYEOF
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[55v5] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label):
    n = s.count(old)
    if n != 1: die("%s 锚点异常（期望 1，实际 %d）" % (label, n))
    return s.replace(old, new, 1)

PAGE = "app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt"
page = read(PAGE)
if "[55v5]" in page:
    if "Modifier.align(Alignment.TopEnd)" not in page and "[55v6]" not in page: die("已标记但缺右对齐锚点")
    if "Modifier.heightIn(max = 280.dp)" not in page: die("已标记但缺下拉限高")
    print("[55v5] 已应用，跳过"); sys.exit(0)

# ---- 下拉弹窗右对齐：风格/规范共用 ThemeDropdownRow，一处同规格 ----
s = rep(page,
        """        DropdownMenu(
            expanded = expanded,
            onDismissRequest = { expanded = false },
            modifier = Modifier.heightIn(max = 280.dp), // [55v4] 限高约 5 项，超出滚动
        ) {
            options.forEach { (value, label) ->
                DropdownMenuItem(
                    text = { Text(label) },
                    onClick = {
                        expanded = false
                        onSelected(value)
                    },
                )
            }
        }""",
        """        Box(modifier = Modifier.align(Alignment.TopEnd)) { // [55v5] 菜单右边缘贴行右端
            DropdownMenu(
                expanded = expanded,
                onDismissRequest = { expanded = false },
                modifier = Modifier.heightIn(max = 280.dp), // [55v4] 限高约 5 项，超出滚动
            ) {
                options.forEach { (value, label) ->
                    DropdownMenuItem(
                        text = { Text(label) },
                        onClick = {
                            expanded = false
                            onSelected(value)
                        },
                    )
                }
            }
        }""",
        "下拉弹窗右对齐")
pathlib.Path(PAGE).write_text(s, encoding="utf-8")
print("[55v5] 下拉弹窗右对齐已落盘")
PYEOF
grep -F -q "[55v1]" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || { echo "[55v1] 收尾缺标记"; exit 1; }
grep -F -q "specVersion = spec" app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt || { echo "[55v1] 收尾缺 specVersion"; exit 1; }
grep -F -q "PaletteStyle.Cmf() to R.string.theme_style_cmf" app/src/main/java/com/github/avbox/osc/ui/theme/ThemeConfig.kt || { echo "[55v2] 收尾缺 Cmf 列表项"; exit 1; }
grep -F -q "tertiarySeedColor" app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt || { echo "[55v2] 收尾缺 tertiarySeedColor"; exit 1; }
grep -F -q "[55v3]" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || { echo "[55v3] 收尾缺标记"; exit 1; }
grep -F -q "system_accent1_500" app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt || { echo "[55v3] 收尾缺莫奈种子色"; exit 1; }
grep -F -q "[55v4]" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || { echo "[55v4] 收尾缺标记"; exit 1; }
grep -F -q "Modifier.heightIn(max = 280.dp)" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || { echo "[55v4] 收尾缺下拉限高"; exit 1; }
grep -F -q "[55v5]" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || { echo "[55v5] 收尾缺标记"; exit 1; }
grep -F -q "Alignment.TopEnd" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || grep -F -q "[55v6]" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || { echo "[55v5] 收尾缺右对齐锚点"; exit 1; }
echo "[55v5] done"
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[55v6] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label):
    n = s.count(old)
    if n != 1: die("%s 锚点异常（期望 1，实际 %d）" % (label, n))
    return s.replace(old, new, 1)

BASE = "app/src/main/java/com/github/avbox/osc/"
PAGE = BASE + "ui/page/ThemeSettingsPage.kt"
page = read(PAGE)
if "[55v6]" in page:
    for p, k in [
        (BASE + "ui/theme/AppThemeState.kt", "[55v6]"),
        (BASE + "ui/theme/Theme.kt", "[55v6]"),
        (BASE + "ui/components/HomeBackdrop.kt", "[55v6]"),
        (BASE + "ui/page/HomePage.kt", "[55v6]"),
        (BASE + "ui/page/SettingsAppInfoCard.kt", "[55v6]"),
        ("app/src/main/res/values/strings.xml", "theme_spec_cmf_hint"),
    ]:
        if k not in read(p): die("已标记但 %s 缺 %s" % (p, k))
    print("[55v6] 已应用，跳过"); sys.exit(0)

# ---- strings：质感 SPEC 标注 + 纯黑副标题 ----
p = "app/src/main/res/values/strings.xml"; s = read(p)
s = rep(s, '    <string name="theme_spec">色彩规范</string>',
        '    <string name="theme_spec">色彩规范</string>\n'
        '    <string name="theme_spec_cmf_hint">质感恒用 SPEC_2026</string>\n'
        '    <string name="theme_pure_black_hint">仅深色模式生效</string>', "strings v6")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- AppThemeState：load 兜底/校验、KV 写失败不更新、批量 applyConfig、
#      默认莫奈直用系统方案、<12 风格/SPEC 回落 customScheme、缓存有界 LRU ----
p = BASE + "ui/theme/AppThemeState.kt"; s = read(p)
s = rep(s, "import java.util.concurrent.ConcurrentHashMap",
        "import java.util.Collections // [55v6] 有界 LRU 缓存\nimport java.util.LinkedHashMap", "缓存 import")
old_load = s[s.index("    private fun load(): ThemeConfig"):s.index("    var source: Int")]
new_load = '''    // [55v6] KV 未初始化/损坏时降级默认值，不毒化 object 初始化
    private fun kvInt(key: String, def: Int): Int =
        runCatching { KV.get(key, def) }.getOrDefault(def)

    private fun kvBool(key: String, def: Boolean): Boolean =
        runCatching { KV.get(key, def) }.getOrDefault(def)

    private fun kvStr(key: String): String =
        runCatching { KV.get(key, "") }.getOrDefault("")

    private fun load(): ThemeConfig = ThemeConfig(
        source = kvInt(KVKeys.THEME_SOURCE, ThemeSource.SYSTEM)
            .takeIf { it == ThemeSource.SYSTEM || it == ThemeSource.CUSTOM } ?: ThemeSource.SYSTEM,
        mode = kvInt(KVKeys.THEME_MODE, ThemeMode.FOLLOW_SYSTEM)
            .takeIf { it in ThemeMode.FOLLOW_SYSTEM..ThemeMode.DARK } ?: ThemeMode.FOLLOW_SYSTEM,
        seedArgb = kvInt(KVKeys.THEME_SEED, DefaultSeedArgb).let {
            if (it ushr 24 == 0) it or (0xFF shl 24) else it // [55v6] alpha 异常补不透明
        },
        style = when (kvStr(KVKeys.THEME_PALETTE_STYLE)) {
            "TonalSpot" -> PaletteStyle.TonalSpot
            "Vibrant" -> PaletteStyle.Vibrant
            "Expressive" -> PaletteStyle.Expressive
            "Fidelity" -> PaletteStyle.Fidelity
            "Content" -> PaletteStyle.Content
            "Rainbow" -> PaletteStyle.Rainbow
            "FruitSalad" -> PaletteStyle.FruitSalad
            "Neutral" -> PaletteStyle.Neutral
            "Monochrome" -> PaletteStyle.Monochrome
            "Cmf" -> PaletteStyle.Cmf() // [55v2] 质感持久化
            else -> DefaultPaletteStyle
        },
        pureBlack = kvBool(KVKeys.THEME_PURE_BLACK, false),
        spec = runCatching { ColorSpec.SpecVersion.valueOf(kvStr(KVKeys.THEME_SPEC_VERSION)) }
            .getOrDefault(DefaultSpecVersion),
    )

    // [55v6] 批量落盘：任一 KV 写失败/抛异常则整批不更新界面状态，避免重启回退无感知
    fun applyConfig(new: ThemeConfig) {
        val ok = runCatching {
            KV.put(KVKeys.THEME_SOURCE, new.source) &&
                KV.put(KVKeys.THEME_MODE, new.mode) &&
                KV.put(KVKeys.THEME_SEED, new.seedArgb) &&
                KV.put(KVKeys.THEME_PALETTE_STYLE, new.style.name) &&
                KV.put(KVKeys.THEME_SPEC_VERSION, new.spec.name) &&
                KV.put(KVKeys.THEME_PURE_BLACK, new.pureBlack)
        }.getOrDefault(false)
        if (ok) current = new
    }

'''
s = s.replace(old_load, new_load, 1)
for old, new, label in [
    ("""        set(value) {
            KV.put(KVKeys.THEME_SOURCE, value)
            current = current.copy(source = value)
        }""",
     "        set(value) { applyConfig(current.copy(source = value)) } // [55v6]", "source setter"),
    ("""        set(value) {
            KV.put(KVKeys.THEME_MODE, value)
            current = current.copy(mode = value)
        }""",
     "        set(value) { applyConfig(current.copy(mode = value)) } // [55v6]", "mode setter"),
    ("""        set(value) {
            KV.put(KVKeys.THEME_SEED, value)
            current = current.copy(seedArgb = value)
        }""",
     "        set(value) { applyConfig(current.copy(seedArgb = value)) } // [55v6]", "seed setter"),
    ("""        set(value) {
            KV.put(KVKeys.THEME_PALETTE_STYLE, value.name)
            current = current.copy(style = value)
        }""",
     "        set(value) { applyConfig(current.copy(style = value)) } // [55v6]", "style setter"),
    ("""        set(value) {
            KV.put(KVKeys.THEME_SPEC_VERSION, value.name)
            current = current.copy(spec = value)
        }""",
     "        set(value) { applyConfig(current.copy(spec = value)) } // [55v6]", "spec setter"),
    ("""        set(value) {
            KV.put(KVKeys.THEME_PURE_BLACK, value)
            current = current.copy(pureBlack = value)
        }""",
     "        set(value) { applyConfig(current.copy(pureBlack = value)) } // [55v6]", "pureBlack setter"),
]:
    s = rep(s, old, new, label)
s = rep(s, """    fun resolveScheme(context: Context, config: ThemeConfig, dark: Boolean): ColorScheme = when {
        config.source == ThemeSource.CUSTOM -> customScheme(config.seedArgb, dark, config.style, config.spec) // [55v1]
        // [55v3] 莫奈开也走所选配色风格+色彩规范，切换立刻变色
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
            customScheme(systemSeedArgb(context, dark), dark, config.style, config.spec)
        dark -> darkColorScheme()
        else -> lightColorScheme()
    }""",
        """    fun resolveScheme(context: Context, config: ThemeConfig, dark: Boolean): ColorScheme = when {
        config.source == ThemeSource.CUSTOM -> customScheme(config.seedArgb, dark, config.style, config.spec) // [55v1]
        // [55v6] 默认风格/SPEC 直用系统动态方案，与系统等价；改过才种子重生成
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            config.style == DefaultPaletteStyle && config.spec == DefaultSpecVersion ->
            if (dark) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
        // [55v3] 莫奈开也走所选配色风格+色彩规范，切换立刻变色
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
            customScheme(systemSeedArgb(context, dark), dark, config.style, config.spec)
        // [55v6] Android 12 以下无系统动态色：用已存种子走 customScheme，风格/SPEC 仍生效
        else -> customScheme(config.seedArgb, dark, config.style, config.spec)
    }""", "resolveScheme v6")
# 缓存有界：整段替换 schemeCache..previewScheme 尾
start = s.index("    private val schemeCache")
tail = '''    // [55v6] 有界 LRU：海报派生 seed 持续喂新键也不无限增长
    private fun <V> lruCache(max: Int): MutableMap<String, V> =
        Collections.synchronizedMap(
            object : LinkedHashMap<String, V>(16, 0.75f, true) {
                override fun removeEldestEntry(eldest: MutableMap.MutableEntry<String, V>?): Boolean =
                    size > max
            },
        )

    private val schemeCache = lruCache<ColorScheme>(32)

    fun customScheme(
        seedArgb: Int,
        isDark: Boolean,
        style: PaletteStyle,
        spec: ColorSpec.SpecVersion = current.spec, // [55v1]
    ): ColorScheme {
        val key = "$seedArgb|$isDark|$style|$spec"
        synchronized(schemeCache) { schemeCache[key]?.let { return it } }
        val scheme = dynamicColorScheme(
            seedColor = Color(seedArgb), isDark = isDark,
            style = effectiveStyle(seedArgb, style), specVersion = spec,
        ) // [55v2]
        synchronized(schemeCache) { schemeCache[key] = scheme }
        return scheme
    }

    private val previewCache = lruCache<ColorScheme>(16)

    suspend fun previewScheme(
        seedArgb: Int,
        style: PaletteStyle,
        spec: ColorSpec.SpecVersion = current.spec, // [55v1]
    ): ColorScheme {
        val key = "$seedArgb|$style|$spec"
        synchronized(previewCache) { previewCache[key]?.let { return it } }
        return withContext(Dispatchers.Default) {
            val scheme = dynamicColorScheme(
                seedColor = Color(seedArgb), isDark = false,
                style = effectiveStyle(seedArgb, style), specVersion = spec,
            ) // [55v2]
            synchronized(previewCache) { previewCache[key] = scheme }
            scheme
        }
    }
}
'''
s = s[:start] + tail
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- Theme.kt：remember 解析/纯黑、window 背景跟随、图标明暗不滞留 ----
p = BASE + "ui/theme/Theme.kt"; s = read(p)
s = rep(s, """    val context = LocalContext.current
    val baseScheme = when {
        config.source == ThemeSource.CUSTOM -> remember(config.seedArgb, darkTheme, config.style, config.spec) { // [55v1]
            AppThemeState.customScheme(config.seedArgb, darkTheme, config.style, config.spec)
        }

        else -> AppThemeState.resolveScheme(context, config, darkTheme)
    }
    val colorScheme = if (darkTheme && config.pureBlack) baseScheme.toPureBlack() else baseScheme

    if (manageStatusBarIcons) {
        ApplyAppThemeBars(isDark = darkTheme)
    }""",
        """    val context = LocalContext.current
    // [55v6] 解析结果 remember：莫奈路不再每次重组查系统资源
    val baseScheme = remember(config, darkTheme) {
        AppThemeState.resolveScheme(context, config, darkTheme)
    }
    val colorScheme = remember(baseScheme, darkTheme, config.pureBlack) {
        if (darkTheme && config.pureBlack) baseScheme.toPureBlack() else baseScheme
    }

    // [55v6] window 背景始终跟随当前 surface；图标明暗仅 manage 时接管
    ApplyAppThemeBars(
        isDark = darkTheme,
        surfaceArgb = colorScheme.surface.toArgb(),
        manageIcons = manageStatusBarIcons,
    )""", "Theme remember+背景")
s = rep(s, "import androidx.compose.ui.platform.LocalView",
        "import androidx.compose.ui.graphics.toArgb // [55v6]\nimport androidx.compose.ui.platform.LocalView", "toArgb import")
s = rep(s, """@Composable
private fun ApplyAppThemeBars(isDark: Boolean) {
    val view = LocalView.current
    if (view.isInEditMode) return
    SideEffect {
        val activity = view.context.findActivity() ?: return@SideEffect""",
        """@Composable
private fun ApplyAppThemeBars(isDark: Boolean, surfaceArgb: Int, manageIcons: Boolean) { // [55v6]
    val view = LocalView.current
    if (view.isInEditMode) return
    SideEffect {
        val activity = view.context.findActivity() ?: return@SideEffect
        // [55v6] 深浅/配色切换后转场与过滚动不再露旧色
        activity.window.setBackgroundDrawable(ColorDrawable(surfaceArgb))""", "ApplyAppThemeBars 背景")
s = rep(s, """        WindowCompat.getInsetsController(activity.window, view).apply {
            isAppearanceLightStatusBars = !isDark
            isAppearanceLightNavigationBars = !isDark
        }""",
        """        if (manageIcons) {
            WindowCompat.getInsetsController(activity.window, view).apply {
                isAppearanceLightStatusBars = !isDark
                isAppearanceLightNavigationBars = !isDark
            }
        }""", "ApplyAppThemeBars 图标")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- HomeBackdrop：无彩海报不强制染色 ----
p = BASE + "ui/components/HomeBackdrop.kt"; s = read(p)
s = rep(s, """        hsv[1] = if (isDark) hsv[1].coerceIn(0.25f, MAX_SATURATION) // [55v1] 深色带海报色调
        else hsv[1].coerceIn(0.10f, 0.28f) // [55v1] 浅色防过曝""",
        """        // [55v6] 原饱和度低于阈值（黑白/无彩海报）不设下限，不染随机色调
        hsv[1] = when {
            hsv[1] < 0.08f -> hsv[1]
            isDark -> hsv[1].coerceIn(0.25f, MAX_SATURATION) // [55v1] 深色带海报色调
            else -> hsv[1].coerceIn(0.10f, 0.28f) // [55v1] 浅色防过曝
        }""", "无彩海报")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- HomePage：纯黑不被海报覆盖、胶囊底色跟海报底联动 ----
p = BASE + "ui/page/HomePage.kt"; s = read(p)
s = rep(s, """    val backdropContainer by animateColorAsState(
        targetValue = backdropSeed
            ?.takeIf { homeLayout == HomeSettings.HomeLayout.Horizontal }
            ?.let { Color(HomeBackdrop.surfaceOf(it, darkTheme)) }
            ?: MaterialTheme.colorScheme.surfaceContainer,""",
        """    val backdropContainer by animateColorAsState(
        targetValue = when {
            // [55v6] 纯黑优先：首页不被海报底色覆盖
            darkTheme && AppThemeState.config.pureBlack -> Color.Black
            else -> backdropSeed
                ?.takeIf { homeLayout == HomeSettings.HomeLayout.Horizontal }
                ?.let { Color(HomeBackdrop.surfaceOf(it, darkTheme)) }
                ?: MaterialTheme.colorScheme.surfaceContainer
        },""", "纯黑海报底")
s = rep(s, ".glassTopBarSurface(ContinuousCapsule, MaterialTheme.colorScheme.cardContainer)",
        ".glassTopBarSurface(ContinuousCapsule, backdropContainer) // [55v6] 源胶囊跟海报底联动", "源胶囊联动")
s = rep(s, ".glassTopBarSurface(ContinuousCapsule, MaterialTheme.colorScheme.surfaceBright)",
        ".glassTopBarSurface(ContinuousCapsule, backdropContainer), // [55v6] 右侧胶囊跟海报底联动", "右侧胶囊联动")
s = rep(s, """private fun HomeCapsule(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,""",
        """private fun HomeCapsule(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    containerColor: Color? = null, // [55v6] 分类胶囊跟海报底联动""", "HomeCapsule 参数")
s = rep(s, ".background(MaterialTheme.colorScheme.surface.copy(alpha = 0.7f))",
        ".background(containerColor ?: MaterialTheme.colorScheme.surface.copy(alpha = 0.7f)) // [55v6]",
        "HomeCapsule 底色")
# 分类/全部胶囊透传海报底色
s = rep(s, """private fun PartitionSection(
    title: String,""",
        """private fun PartitionSection(
    capsuleColor: Color? = null, // [55v6]
    title: String,""", "PartitionSection 胶囊色")
s = rep(s, """                HomeCapsule(
                    text = stringResource(R.string.common_all),
                    onClick = onOpenAll,
                    trailingArrow = true,
                )""",
        """                HomeCapsule(
                    text = stringResource(R.string.common_all),
                    onClick = onOpenAll,
                    containerColor = capsuleColor, // [55v6]
                    trailingArrow = true,
                )""", "全部胶囊联动")
s = rep(s, """private fun HomeCategoryChips(
    sorts: List<MovieSort.SortData>,""",
        """private fun HomeCategoryChips(
    capsuleColor: Color? = null, // [55v6]
    sorts: List<MovieSort.SortData>,""", "HomeCategoryChips 胶囊色")
s = rep(s, """                HomeCapsule(
                    text = sort.name ?: "",
                    onClick = { onOpenSort(sort) },""",
        """                HomeCapsule(
                    text = sort.name ?: "",
                    onClick = { onOpenSort(sort) },
                    containerColor = capsuleColor, // [55v6]""", "分类胶囊联动")
s = rep(s, """                    HomeCategoryChips(
                        sorts = sorts,""",
        """                    HomeCategoryChips(
                        capsuleColor = backdropContainer, // [55v6]
                        sorts = sorts,""", "分类胶囊传色")
s = rep(s, """                            PartitionSection(
                                title = stringResource(R.string.home_recommend),""",
        """                            PartitionSection(
                                capsuleColor = backdropContainer, // [55v6]
                                title = stringResource(R.string.home_recommend),""", "推荐区胶囊传色")
s = rep(s, """                        PartitionSection(
                            title = p.sort.name ?: "",""",
        """                        PartitionSection(
                            capsuleColor = backdropContainer, // [55v6]
                            title = p.sort.name ?: "",""", "分区胶囊传色")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- SettingsAppInfoCard：版本胶囊字色与胶囊底配对（浅色+莫奈+质感可读）----
p = BASE + "ui/page/SettingsAppInfoCard.kt"; s = read(p)
s = rep(s, """private fun VersionPill(versionText: String) {
    val scheme = MaterialTheme.colorScheme
    val contentColor = scheme.onPrimaryContainer""",
        """private fun VersionPill(versionText: String) {
    val scheme = MaterialTheme.colorScheme
    // [55v6] 胶囊底是 surfaceContainerLow，字色必须配 onSurface；
    // onPrimaryContainer 在浅色+莫奈+质感下为浅色，压浅底看不清
    val contentColor = scheme.onSurface""", "版本胶囊字色")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- LiquidGlassState：重置含两开关 ----
p = BASE + "ui/theme/LiquidGlassState.kt"; s = read(p)
s = rep(s, """    fun restoreDefaults() {
        blurDp = DEFAULT_BLUR_DP""",
        """    fun restoreDefaults() { // [55v6] 重置含导航栏/控件两开关
        navbarEnabled = true
        controlsEnabled = true
        blurDp = DEFAULT_BLUR_DP""", "液态玻璃重置")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- ThemeSettingsPage ----
s = page
# 复位含 mode/pureBlack、批量 applyConfig、isResetState 同步
s = rep(s, """                        isResetState = !isCustom && config.seedArgb == DefaultSeedArgb && // [55v3] 复位态
                            config.style == DefaultPaletteStyle && config.spec == DefaultSpecVersion,""",
        """                        isResetState = !isCustom && config.seedArgb == DefaultSeedArgb && // [55v3] 复位态
                            config.style == DefaultPaletteStyle && config.spec == DefaultSpecVersion &&
                            config.mode == ThemeMode.FOLLOW_SYSTEM && !config.pureBlack, // [55v6] 复位含模式/纯黑""",
        "isResetState v6")
s = rep(s, """                        onSeedSelected = { argb ->
                            AppThemeState.source = ThemeSource.CUSTOM
                            AppThemeState.seed = argb
                        },""",
        """                        onSeedSelected = { argb ->
                            // [55v6] 批量更新，不闪中间态
                            AppThemeState.applyConfig(
                                config.copy(source = ThemeSource.CUSTOM, seedArgb = argb),
                            )
                        },""", "选色批量")
s = rep(s, """                        onResetClick = { // [55v3] 复位=莫奈开+默认种子/风格/SPEC
                            AppThemeState.source = ThemeSource.SYSTEM
                            AppThemeState.seed = DefaultSeedArgb
                            AppThemeState.style = DefaultPaletteStyle
                            AppThemeState.spec = DefaultSpecVersion
                        },""",
        """                        onResetClick = { // [55v3] 复位=莫奈开+默认种子/风格/SPEC
                            // [55v6] 复位含主题模式与纯黑，整批一次落盘
                            AppThemeState.applyConfig(
                                config.copy(
                                    source = ThemeSource.SYSTEM,
                                    mode = ThemeMode.FOLLOW_SYSTEM,
                                    seedArgb = DefaultSeedArgb,
                                    style = DefaultPaletteStyle,
                                    spec = DefaultSpecVersion,
                                    pureBlack = false,
                                ),
                            )
                        },""", "复位批量")
# SPEC 行：质感禁用+标注；纯黑副标题
s = rep(s, """                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_spec),
                        subtitle = "", // [55v3] 莫奈开也能调
                        valueText = SpecVersions.firstOrNull { it.first == config.spec }?.second
                            ?: "SPEC_2026",
                        enabled = true, // [55v3]""",
        """                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_spec),
                        // [55v6] 质感 Cmf 恒 SPEC_2026：禁用并标注，不做假开关
                        subtitle = if (config.style is PaletteStyle.Cmf) {
                            stringResource(R.string.theme_spec_cmf_hint)
                        } else {
                            ""
                        },
                        valueText = SpecVersions.firstOrNull { it.first == config.spec }?.second
                            ?: "SPEC_2026",
                        enabled = config.style !is PaletteStyle.Cmf, // [55v6]""", "SPEC 质感禁用")
s = rep(s, """                    SettingsSwitchRow(
                        title = stringResource(R.string.theme_pure_black),
                        checked = config.pureBlack,""",
        """                    SettingsSwitchRow(
                        title = stringResource(R.string.theme_pure_black),
                        subtitle = stringResource(R.string.theme_pure_black_hint), // [55v6]
                        checked = config.pureBlack,""", "纯黑副标题")
s = rep(s, """            onConfirm = { argb ->
                AppThemeState.source = ThemeSource.CUSTOM // [55v1] 自定义色即关莫奈
                AppThemeState.seed = argb
            },""",
        """            onConfirm = { argb ->
                // [55v6] 自定义色即关莫奈，批量更新
                AppThemeState.applyConfig(
                    config.copy(source = ThemeSource.CUSTOM, seedArgb = argb),
                )
            },""", "取色批量")
# 去双入口：删刷新圆（彩虹圆即复位）
start = s.index("""            add {
                SeedCircle(selected = false, onClick = onResetClick) {""")
end = s.index("        }\n        cells.chunked(6)", start)
s = s[:start] + s[end:]
# 下拉：锚点 BottomEnd+右内缩、向下展开不盖行/不截断、菜单选中态
s = rep(s, """    var expanded by remember { mutableStateOf(false) }
    Box(modifier = Modifier.fillMaxWidth()) {""",
        """    var expanded by remember { mutableStateOf(false) }
    // [55v6] 锚点贴行底部右内缩：弹窗向下展开，不向上盖主题模式行、顶部项不截断
    Box(modifier = Modifier.fillMaxWidth()) {""", "下拉锚点注释")
s = rep(s, "        Box(modifier = Modifier.align(Alignment.TopEnd)) { // [55v5] 菜单右边缘贴行右端",
        "        Box(modifier = Modifier.align(Alignment.BottomEnd).padding(end = 16.dp)) { // [55v5][55v6] 底部右内缩锚点",
        "下拉锚点 BottomEnd")
s = rep(s, """                options.forEach { (value, label) ->
                    DropdownMenuItem(
                        text = { Text(label) },
                        onClick = {
                            expanded = false
                            onSelected(value)
                        },
                    )
                }""",
        """                options.forEach { (value, label) ->
                    val selected = label == valueText // [55v6] 菜单选中态
                    DropdownMenuItem(
                        text = {
                            Text(
                                label,
                                color = if (selected) {
                                    MaterialTheme.colorScheme.primary
                                } else {
                                    MaterialTheme.colorScheme.onSurface
                                },
                            )
                        },
                        leadingIcon = if (selected) {
                            {
                                Icon(
                                    imageVector = Icons.Filled.Check,
                                    contentDescription = null,
                                    tint = MaterialTheme.colorScheme.primary,
                                )
                            }
                        } else {
                            null
                        },
                        onClick = {
                            expanded = false
                            onSelected(value)
                        },
                    )
                }""", "菜单选中态")
# 死代码清理：ThemeCard/CustomThemeSwitchRow、ThemeModeRow..PresetSeedCard
for a, b, label in [
    ("@Composable\nprivate fun ThemeCard(", "@Composable\nprivate fun GlassSliderRow(", "死代码 ThemeCard"),
    ("@Composable\nprivate fun ThemeModeRow(", "// [55v1] 官方色圆网格", "死代码旧行组件"),
]:
    if s.count(a) != 1 or s.count(b) != 1: die(label + " 锚点异常")
    s = s[:s.index(a)] + s[s.index(b):]
for imp in [
    "import androidx.compose.foundation.layout.BoxWithConstraints\n",
    "import androidx.compose.foundation.layout.aspectRatio\n",
    "import androidx.compose.material3.FilterChip\n",
    "import androidx.compose.runtime.produceState\n",
    "import com.github.avbox.osc.ui.components.CapsuleSegmentedButton\n",
    "import com.github.avbox.osc.ui.components.SegmentOption\n",
    "import com.github.avbox.osc.ui.theme.filterChipColors\n",
    "import androidx.compose.runtime.collectAsState\n",
    "import androidx.compose.material.icons.filled.Refresh\n",
]:
    if imp in s: s = s.replace(imp, "", 1)
for dead in [
    "private val PresetSeedCardSpacing = 12.dp\n\n",
    "private val PresetSeedMinCardWidth = 80.dp\n\n",
    "private const val PresetSeedNarrowColumns = 4\n\n",
    "private const val PresetSeedWideColumns = 8\n\n",
]:
    if dead in s: s = s.replace(dead, "", 1)
if "[55v6]" not in s: die("页面未落 v6 标记")
pathlib.Path(PAGE).write_text(s, encoding="utf-8")
print("[55v6] 主题审计整改已落盘")
PYEOF
grep -F -q "[55v6]" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || { echo "[55v6] 收尾缺页面标记"; exit 1; }
grep -F -q "Alignment.BottomEnd" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || { echo "[55v6] 收尾缺下拉锚点"; exit 1; }
grep -F -q "applyConfig" app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt || { echo "[55v6] 收尾缺 applyConfig"; exit 1; }
grep -F -q "dynamicDarkColorScheme(context)" app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt || { echo "[55v6] 收尾缺系统方案"; exit 1; }
grep -F -q "surfaceArgb" app/src/main/java/com/github/avbox/osc/ui/theme/Theme.kt || { echo "[55v6] 收尾缺 window 背景"; exit 1; }
grep -F -q "[55v6]" app/src/main/java/com/github/avbox/osc/ui/components/HomeBackdrop.kt || { echo "[55v6] 收尾缺无彩海报"; exit 1; }
grep -F -q "backdropContainer) // [55v6]" app/src/main/java/com/github/avbox/osc/ui/page/HomePage.kt || { echo "[55v6] 收尾缺胶囊联动"; exit 1; }
grep -F -q "val contentColor = scheme.onSurface" app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt || { echo "[55v6] 收尾缺版本胶囊字色"; exit 1; }
grep -F -q "theme_spec_cmf_hint" app/src/main/res/values/strings.xml || { echo "[55v6] 收尾缺 strings"; exit 1; }
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[55v7] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label):
    n = s.count(old)
    if n != 1: die("%s 锚点异常（期望 1，实际 %d）" % (label, n))
    return s.replace(old, new, 1)

BASE = "app/src/main/java/com/github/avbox/osc/"
PAGE = BASE + "ui/page/ThemeSettingsPage.kt"
page = read(PAGE)
if "[55v7]" in page:
    for p in [
        BASE + "ui/page/SettingsAppInfoCard.kt",
        BASE + "ui/components/GlassTopBar.kt",
        BASE + "ui/navbar/FloatingNavBar.kt",
        BASE + "ui/page/MainScreen.kt",
        BASE + "ui/components/HomeHeroBackdrop.kt",
    ]:
        if "[55v7]" not in read(p): die("已标记但 %s 缺 [55v7]" % p)
    print("[55v7] 已应用，跳过"); sys.exit(0)

# ---- 1 HarBox 副标题去 alpha：浅色质感等组合下 0.75 必跌破 4.5 ----
p = BASE + "ui/page/SettingsAppInfoCard.kt"; s = read(p)
s = rep(s, """                    text = stringResource(R.string.settings_app_tagline),
                    style = MaterialTheme.typography.bodyMedium,
                    color = contentColor.copy(alpha = 0.75f),""",
        """                    text = stringResource(R.string.settings_app_tagline),
                    style = MaterialTheme.typography.bodyMedium,
                    color = contentColor, // [55v7] 副标题去 alpha 保对比""", "副标题 alpha")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- 2 玻璃胶囊：容器色用传入 fallbackColor（海报联动色）且 alpha 下限 0.85 ----
# 估算：深色+亮海报底 alpha 0.85 合成亮度约 0.20，白字对比约 4.4-4.7；
# 浅色+暗海报底约 0.64，黑字对比远超 4.5。原 surfaceContainer alpha 0.4 仅 1.9-2.7。
p = BASE + "ui/components/GlassTopBar.kt"; s = read(p)
s = rep(s, "import com.github.avbox.osc.ui.theme.LiquidGlassState",
        "import com.github.avbox.osc.ui.theme.AppThemeState\nimport com.github.avbox.osc.ui.theme.LiquidGlassState",
        "GlassTopBar import")
s = rep(s, "    val isLightTheme = !isSystemInDarkTheme()",
        "    val isLightTheme = !AppThemeState.isDark(isSystemInDarkTheme()) // [55v7] 跟 App 主题非系统",
        "GlassTopBar 明暗")
s = rep(s, """    val containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(
        alpha = 0.4f * config.containerAlphaScale
    )""",
        """    // [55v7] 玻璃开时也用传入联动色，alpha 下限 0.85 保文字对比
    val containerColor = fallbackColor.copy(
        alpha = maxOf(0.4f * config.containerAlphaScale, 0.85f)
    )""", "玻璃容器色")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- 3 玻璃底栏：容器 alpha 下限 0.85 + pill 明暗跟 App 主题 ----
p = BASE + "ui/navbar/FloatingNavBar.kt"; s = read(p)
s = rep(s, "import com.github.avbox.osc.ui.theme.LiquidGlassConfig",
        "import com.github.avbox.osc.ui.theme.AppThemeState\nimport com.github.avbox.osc.ui.theme.LiquidGlassConfig",
        "FloatingNavBar import")
s = rep(s, "    val isLightTheme = !isSystemInDarkTheme()",
        "    val isLightTheme = !AppThemeState.isDark(isSystemInDarkTheme()) // [55v7] pill 跟 App 主题",
        "底栏明暗")
s = rep(s, "        alpha = if (isBlurEnabled) 0.4f * config.containerAlphaScale else 1f",
        "        alpha = if (isBlurEnabled) maxOf(0.4f * config.containerAlphaScale, 0.85f) else 1f // [55v7] alpha 下限保对比",
        "底栏容器 alpha")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- 3b 主屏底栏 scrim 垫底：横版首页不再豁免 ----
p = BASE + "ui/page/MainScreen.kt"; s = read(p)
s = rep(s, """                val homeHorizontal = HomeSettings.layoutFlow.collectAsStateWithLifecycle().value ==
                    HomeSettings.HomeLayout.Horizontal
                if (navAxis == NavAxis.Horizontal && !homeHorizontal) {""",
        """                if (navAxis == NavAxis.Horizontal) { // [55v7] 横版首页也垫 scrim 保底栏对比""",
        "底栏 scrim")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- 4 分区/卡片文字压 scrim：提高罩纱 alpha ----
# 深色+亮海报：reveal 0.90/0.88 合成亮度约 0.16-0.18，白字对比约 4.9-5.3；
# 原 0.72/0.68 约 2.9。顶部 0.66 配合胶囊自身 0.85 容器达标。
p = BASE + "ui/components/HomeHeroBackdrop.kt"; s = read(p)
s = rep(s, "private const val HOME_HERO_BACKDROP_TOP_SCRIM = 0.42f // [55v1]",
        "private const val HOME_HERO_BACKDROP_TOP_SCRIM = 0.66f // [55v1][55v7] 顶部罩纱保对比", "TOP_SCRIM")
s = rep(s, "private const val HOME_HERO_BACKDROP_MIN_SCRIM = 0.48f // [55v1]",
        "private const val HOME_HERO_BACKDROP_MIN_SCRIM = 0.82f // [55v1][55v7] 分区文字区罩纱保对比", "MIN_SCRIM")
s = rep(s, "    0.33f to 0.72f, // [55v1] scrim 降低，海报模糊底透出",
        "    0.33f to 0.90f, // [55v1][55v7] 分区文字压罩纱达标", "reveal stop 1")
s = rep(s, "    1f to 0.68f, // [55v1]",
        "    1f to 0.88f, // [55v1][55v7]", "reveal stop 2")
pathlib.Path(p).write_text(s, encoding="utf-8")

# ---- 建议：质感 SPEC 显示值不矛盾 + 主题色圆选中描边/圆边界 ----
s = page
s = rep(s, "import androidx.compose.foundation.background",
        "import androidx.compose.foundation.background\nimport androidx.compose.foundation.border",
        "border import")
s = rep(s, """                        valueText = SpecVersions.firstOrNull { it.first == config.spec }?.second
                            ?: "SPEC_2026",""",
        """                        // [55v7] 质感恒 SPEC_2026，显示值不与副标题矛盾
                        valueText = if (config.style is PaletteStyle.Cmf) {
                            "SPEC_2026"
                        } else {
                            SpecVersions.firstOrNull { it.first == config.spec }?.second
                                ?: "SPEC_2026"
                        },""", "SPEC 显示值")
s = rep(s, """            .then(
                if (selected) Modifier.background(
                    MaterialTheme.colorScheme.primary.copy(alpha = 0.18f), CircleShape
                ) else Modifier
            )
            .padding(4.dp),
        contentAlignment = Alignment.Center,
    ) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .clip(CircleShape)
        ) { content() }""",
        """            .then(
                // [55v7] 选中描边替代弱光晕，浅色黄/橙圆也分得清
                if (selected) Modifier.border(
                    2.dp, MaterialTheme.colorScheme.primary, CircleShape
                ) else Modifier
            )
            .padding(4.dp),
        contentAlignment = Alignment.Center,
    ) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .clip(CircleShape)
                .border(
                    1.dp,
                    MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f),
                    CircleShape,
                )
        ) { content() }""", "色圆描边")
if "[55v7]" not in s: die("页面未落 v7 标记")
pathlib.Path(PAGE).write_text(s, encoding="utf-8")
print("[55v7] 主题对比度整改已落盘")
PYEOF
grep -F -q "[55v7]" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || { echo "[55v7] 收尾缺页面标记"; exit 1; }
grep -F -q "color = contentColor, // [55v7]" app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt || { echo "[55v7] 收尾缺副标题"; exit 1; }
grep -F -q "fallbackColor.copy(" app/src/main/java/com/github/avbox/osc/ui/components/GlassTopBar.kt || { echo "[55v7] 收尾缺玻璃联动色"; exit 1; }
grep -F -q "0.85f) else 1f // [55v7]" app/src/main/java/com/github/avbox/osc/ui/navbar/FloatingNavBar.kt || { echo "[55v7] 收尾缺底栏 alpha 下限"; exit 1; }
grep -F -q "横版首页也垫 scrim" app/src/main/java/com/github/avbox/osc/ui/page/MainScreen.kt || { echo "[55v7] 收尾缺底栏垫底"; exit 1; }
grep -F -q "HOME_HERO_BACKDROP_MIN_SCRIM = 0.82f" app/src/main/java/com/github/avbox/osc/ui/components/HomeHeroBackdrop.kt || { echo "[55v7] 收尾缺罩纱"; exit 1; }
echo "[55v7] done"
python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[55v8] ERROR " + m); sys.exit(1)
p = "app/src/main/java/com/github/avbox/osc/ui/page/HomePage.kt"
f = pathlib.Path(p)
if not f.exists(): die("缺失文件 " + p)
s = f.read_text(encoding="utf-8")
good = ".glassTopBarSurface(ContinuousCapsule, backdropContainer), // [55v6][55v8] 右侧胶囊跟海报底联动"
broken = ".glassTopBarSurface(ContinuousCapsule, backdropContainer) // [55v6] 右侧胶囊跟海报底联动,"
fresh = ".glassTopBarSurface(ContinuousCapsule, backdropContainer), // [55v6] 右侧胶囊跟海报底联动,"
if good in s:
    if s.count(good) != 1: die("v8 标记异常")
    print("[55v8] 已应用，跳过")
elif broken in s:
    if s.count(broken) != 1: die("坏形态锚点异常")
    s = s.replace(broken, good, 1)
    f.write_text(s, encoding="utf-8")
    print("[55v8] 已修复被注释吃掉的参数逗号")
elif fresh in s:
    if s.count(fresh) != 1: die("新形态锚点异常")
    s = s.replace(fresh, good, 1)
    f.write_text(s, encoding="utf-8")
    print("[55v8] 已落标记，逗号在注释前")
else:
    die("右侧胶囊锚点未命中")
s = f.read_text(encoding="utf-8")
lines = s.splitlines()
idx = [i for i, l in enumerate(lines) if "[55v8]" in l]
if len(idx) != 1: die("v8 行异常")
if "verticalAlignment = Alignment.CenterVertically," not in lines[idx[0] + 1]:
    die("下一行不是 verticalAlignment 参数")
print("[55v8] 参数表核对通过：modifier 逗号在注释前，verticalAlignment 独立参数")
PYEOF
grep -F -q "), // [55v6][55v8] 右侧胶囊跟海报底联动" app/src/main/java/com/github/avbox/osc/ui/page/HomePage.kt || { echo "[55v8] 收尾缺修复行"; exit 1; }
echo "[55v8] done"

python3 - <<'PYEOF'
import pathlib, sys
def die(m): print("[55v9] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label):
    n = s.count(old)
    if n != 1: die("%s 锚点异常（期望 1，实际 %d）" % (label, n))
    return s.replace(old, new, 1)

BASE = "app/src/main/java/com/github/avbox/osc/"
TC = BASE + "ui/theme/ThemeConfig.kt"
ATS = BASE + "ui/theme/AppThemeState.kt"
tc = read(TC); ats = read(ATS)
if "[55v9]" in tc:
    if "[55v9]" not in ats: die("ThemeConfig 已标记但 AppThemeState 缺 [55v9]")
    if tc.count("val DefaultSeedArgb: Int = SeedBlueArgb") != 1: die("默认种子非蓝")
    print("[55v9] 已应用，跳过"); sys.exit(0)
if "[55v9]" in ats: die("AppThemeState 已标记但 ThemeConfig 未标记，半成品")

# ---- ThemeConfig：默认种子红 -> HarBox 蓝，预设蓝同源引用 ----
tc = rep(tc, """private val SeedRedArgb: Int = 0xFFF44336.toInt()

val DefaultSeedArgb: Int = SeedRedArgb""",
        """private val SeedRedArgb: Int = 0xFFF44336.toInt()

private val SeedBlueArgb: Int = 0xFF2196F3.toInt() // [55v9] HarBox 蓝

val LegacyDefaultSeedArgb: Int = SeedRedArgb // [55v9] 旧默认红，存量迁移判据

val DefaultSeedArgb: Int = SeedBlueArgb // [55v9] 默认种子改 HarBox 蓝""",
        "DefaultSeedArgb 改蓝")
tc = rep(tc, "    R.string.theme_seed_blue to 0xFF2196F3.toInt(),",
        "    R.string.theme_seed_blue to SeedBlueArgb, // [55v9] 与默认种子同源，选中圈纯值比较不脱节",
        "预设蓝同源")
pathlib.Path(TC).write_text(tc, encoding="utf-8")

# ---- AppThemeState：存量迁移（莫奈开+旧默认红 -> 蓝；自定义自选红不动）----
ats = rep(ats, """        seedArgb = kvInt(KVKeys.THEME_SEED, DefaultSeedArgb).let {
            if (it ushr 24 == 0) it or (0xFF shl 24) else it // [55v6] alpha 异常补不透明
        },""",
        """        seedArgb = kvInt(KVKeys.THEME_SEED, DefaultSeedArgb).let {
            val argb = if (it ushr 24 == 0) it or (0xFF shl 24) else it // [55v6] alpha 异常补不透明
            // [55v9] 存量迁移：莫奈开且种子仍是旧默认红=从未自选，迁 HarBox 蓝；
            // 自定义来源的红是用户自选，不动
            if (argb == LegacyDefaultSeedArgb &&
                kvInt(KVKeys.THEME_SOURCE, ThemeSource.SYSTEM) == ThemeSource.SYSTEM
            ) {
                DefaultSeedArgb
            } else {
                argb
            }
        },""",
        "存量种子迁移")
pathlib.Path(ATS).write_text(ats, encoding="utf-8")

tc = read(TC); ats = read(ATS)
for ok, label in [
    (tc.count("val DefaultSeedArgb: Int = SeedBlueArgb") == 1, "默认种子=蓝"),
    (tc.count("0xFF2196F3") == 1, "蓝值单源一处"),
    (tc.count("theme_seed_blue to SeedBlueArgb") == 1, "预设蓝引用同源"),
    (tc.count("val DefaultSeedArgb: Int = SeedRedArgb") == 0, "旧默认红已去"),
    (ats.count("LegacyDefaultSeedArgb") == 1, "迁移判据一处"),
    (ats.count("[55v9]") >= 1, "迁移标记"),
]:
    if not ok: die("自检失败：" + label)
print("[55v9] 默认种子改 HarBox 蓝已落盘，自检 6 项 ok")
PYEOF
grep -F -q "val DefaultSeedArgb: Int = SeedBlueArgb" app/src/main/java/com/github/avbox/osc/ui/theme/ThemeConfig.kt || { echo "[55v9] 收尾缺蓝默认"; exit 1; }
grep -F -q "LegacyDefaultSeedArgb" app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt || { echo "[55v9] 收尾缺存量迁移"; exit 1; }
echo "[55v9] done"

# === 55 v10 (2026-12-15 用户实机对照官方版定) ===
# 调色逻辑改和官方一样：官方图莫奈开时彩虹圆选中、预设色不选中，
# 复位是独立 ↻ 圆，配色风格/色彩规范带“仅自定义配色时生效”副标题。
# 旧逻辑（55v3/v6）彩虹=全复位（点它清模式/纯黑/风格）、下拉莫奈开
# 常开且 resolveScheme 按系统种子+风格/SPEC 重生成，与官方不一致。
# 改：彩虹=莫奈（选中=!isCustom，点只切 SYSTEM 保留其余设置）、
# ↻ 独立复位（全默认，种子 HarBox 蓝）、下拉副标题回官方文案且
# enabled=isCustom（SPEC 另叠加质感禁用）、resolveScheme 莫奈开
# 直用系统动态方案（<12 无动态色仍回落种子 customScheme）。
python3 - <<'PY55V10'
import pathlib, sys
def die(m): print("[55v10] ERROR " + m); sys.exit(1)
def read(p):
    f = pathlib.Path(p)
    if not f.exists(): die("缺失文件 " + p)
    return f.read_text(encoding="utf-8")
def rep(s, old, new, label):
    if new in s: return s
    n = s.count(old)
    if n != 1: die("%s 锚点异常（期望 1，实际 %d）" % (label, n))
    return s.replace(old, new, 1)

BASE = "app/src/main/java/com/github/avbox/osc/"
PAGE = BASE + "ui/page/ThemeSettingsPage.kt"
ATS = BASE + "ui/theme/AppThemeState.kt"
page = read(PAGE); ats = read(ATS)
if "[55v10]" in page:
    if "[55v10]" not in ats: die("页面已标记但 AppThemeState 缺 [55v10]")
    print("[55v10] 已应用，跳过"); sys.exit(0)

s = page
# Refresh import 回来（复位圆图标）
s = rep(s, "import androidx.compose.material.icons.filled.KeyboardArrowDown\n",
        "import androidx.compose.material.icons.filled.KeyboardArrowDown\nimport androidx.compose.material.icons.filled.Refresh // [55v10] 复位圆\n",
        "Refresh import")
# 调用点：isResetState 参数去掉，彩虹点击=只开莫奈
s = rep(s, """                        isCustom = isCustom, // [55v3]
                        isResetState = !isCustom && config.seedArgb == DefaultSeedArgb && // [55v3] 复位态
                            config.style == DefaultPaletteStyle && config.spec == DefaultSpecVersion &&
                            config.mode == ThemeMode.FOLLOW_SYSTEM && !config.pureBlack, // [55v6] 复位含模式/纯黑
""",
        """                        isCustom = isCustom, // [55v3]
                        onMonetClick = { AppThemeState.source = ThemeSource.SYSTEM }, // [55v10] 彩虹=莫奈，只开莫奈不复位
""", "彩虹莫奈调用点")
s = rep(s, "                        onResetClick = { // [55v3] 复位=莫奈开+默认种子/风格/SPEC\n",
        "                        onResetClick = { // [55v10] 独立复位圆：全默认（莫奈开+蓝种子/风格/SPEC/模式/纯黑）\n",
        "复位注释")
# 下拉：副标题回官方文案 + 仅自定义生效
s = rep(s, """                        subtitle = "", // [55v3] 莫奈开也能调
""",
        """                        subtitle = stringResource(R.string.theme_custom_only_hint), // [55v10] 官方：仅自定义配色时生效
""", "风格副标题")
s = rep(s, "                        enabled = true, // [55v3]\n",
        "                        enabled = isCustom, // [55v10] 官方：莫奈开禁用\n", "风格启用")
s = rep(s, """                        subtitle = if (config.style is PaletteStyle.Cmf) {
                            stringResource(R.string.theme_spec_cmf_hint)
                        } else {
                            ""
                        },
""",
        """                        subtitle = if (config.style is PaletteStyle.Cmf) {
                            stringResource(R.string.theme_spec_cmf_hint)
                        } else {
                            stringResource(R.string.theme_custom_only_hint) // [55v10] 官方副标题
                        },
""", "SPEC 副标题")
s = rep(s, "                        enabled = config.style !is PaletteStyle.Cmf, // [55v6]\n",
        "                        enabled = isCustom && config.style !is PaletteStyle.Cmf, // [55v10] 官方：莫奈开禁用，质感亦禁用\n",
        "SPEC 启用")
# SeedColorGrid 签名与彩虹圆
s = rep(s, """    isCustom: Boolean, // [55v3]
    isResetState: Boolean, // [55v3]
""",
        """    isCustom: Boolean, // [55v3]
    onMonetClick: () -> Unit, // [55v10] 彩虹=莫奈
""", "网格签名")
s = rep(s, "                SeedCircle(selected = isResetState, onClick = onResetClick) { // [55v3] 彩虹=复位\n",
        "                SeedCircle(selected = !isCustom, onClick = onMonetClick) { // [55v10] 彩虹=莫奈，莫奈开选中\n",
        "彩虹圆")
# 复位圆加回（+ 号之后，官方顺序：彩虹/预设/+/↻）
s = rep(s, """        }
        cells.chunked(6).forEach { rowCells ->""",
        """            add {
                SeedCircle(selected = false, onClick = onResetClick) { // [55v10] 独立复位圆
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .background(MaterialTheme.colorScheme.surfaceVariant, CircleShape),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            imageVector = Icons.Filled.Refresh,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.onSurface,
                        )
                    }
                }
            }
        }
        cells.chunked(6).forEach { rowCells ->""", "复位圆")
pathlib.Path(PAGE).write_text(s, encoding="utf-8")

# AppThemeState：莫奈开直用系统动态方案，风格/SPEC 不再重生成
a = ats
a = rep(a, """    fun resolveScheme(context: Context, config: ThemeConfig, dark: Boolean): ColorScheme = when {
        config.source == ThemeSource.CUSTOM -> customScheme(config.seedArgb, dark, config.style, config.spec) // [55v1]
        // [55v6] 默认风格/SPEC 直用系统动态方案，与系统等价；改过才种子重生成
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            config.style == DefaultPaletteStyle && config.spec == DefaultSpecVersion ->
            if (dark) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
        // [55v3] 莫奈开也走所选配色风格+色彩规范，切换立刻变色
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
            customScheme(systemSeedArgb(context, dark), dark, config.style, config.spec)
        // [55v6] Android 12 以下无系统动态色：用已存种子走 customScheme，风格/SPEC 仍生效
        else -> customScheme(config.seedArgb, dark, config.style, config.spec)
    }""",
        """    fun resolveScheme(context: Context, config: ThemeConfig, dark: Boolean): ColorScheme = when {
        config.source == ThemeSource.CUSTOM -> customScheme(config.seedArgb, dark, config.style, config.spec) // [55v1]
        // [55v10] 官方逻辑：莫奈开直用系统动态方案，配色风格/色彩规范仅自定义时生效
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
            if (dark) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
        // [55v6] Android 12 以下无系统动态色：用已存种子走 customScheme
        else -> customScheme(config.seedArgb, dark, config.style, config.spec)
    }""", "resolveScheme 官方逻辑")
# systemSeedArgb 已无调用方，删函数防死代码（toArgb 仍有他处使用则保留 import）
start = a.find("    // [55v3] 莫奈种子色")
end = a.find("    fun resolveScheme", start)
if start < 0 or end < 0: die("systemSeedArgb 区间锚点异常")
a = a[:start] + a[end:]
if "toArgb()" not in a:
    a = a.replace("import androidx.compose.ui.graphics.toArgb\n", "", 1)
pathlib.Path(ATS).write_text(a, encoding="utf-8")

s = read(PAGE); a = read(ATS)
checks = [
    ("彩虹选中=莫奈开", "SeedCircle(selected = !isCustom, onClick = onMonetClick)" in s),
    ("彩虹只开莫奈", "onMonetClick = { AppThemeState.source = ThemeSource.SYSTEM }" in s),
    ("无isResetState残留", "isResetState" not in s),
    ("独立复位圆", "Icons.Filled.Refresh" in s and "onClick = onResetClick" in s),
    ("Refresh import", "import androidx.compose.material.icons.filled.Refresh // [55v10]" in s),
    ("副标题官方文案两处", s.count("theme_custom_only_hint") == 2),
    ("风格仅自定义启用", "enabled = isCustom, // [55v10]" in s),
    ("SPEC仅自定义启用", "enabled = isCustom && config.style !is PaletteStyle.Cmf" in s),
    ("莫奈直用系统方案", "[55v10] 官方逻辑" in a and "systemSeedArgb" not in a),
    ("自定义仍走风格SPEC", "customScheme(config.seedArgb, dark, config.style, config.spec)" in a),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks: print("[55v10] check", n, "ok" if ok else "FAIL")
if failed: die("自检失败 " + str(failed))
print("[55v10] 调色逻辑官方对齐已落盘，自检 %d 项 ok" % len(checks))
PY55V10
grep -F -q "[55v10]" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || { echo "[55v10] 收尾缺页面标记"; exit 1; }
grep -F -q "[55v10]" app/src/main/java/com/github/avbox/osc/ui/theme/AppThemeState.kt || { echo "[55v10] 收尾缺 AppThemeState 标记"; exit 1; }
echo "[55v10] done"
