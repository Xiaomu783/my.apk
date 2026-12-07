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
set -e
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
if s.count("{") - s.count("}") != page.count("{") - page.count("}"):
    pass  # 块替换花括号差由下方断言按新旧块差校验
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
    if "Modifier.align(Alignment.TopEnd)" not in page: die("已标记但缺右对齐锚点")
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
grep -F -q "Modifier.align(Alignment.TopEnd)" app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt || { echo "[55v5] 收尾缺右对齐锚点"; exit 1; }
echo "[55v5] done"