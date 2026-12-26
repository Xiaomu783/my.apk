#!/bin/bash
# [62v1] 我的页微信列表版（2026-12-15 用户定构建一版）：顶部三段切割卡+头像环/称号徽章+
# 头像自定义更换（选图存应用私有目录）+微信式列表（两边留空12dp白卡/圆角16dp同大卡/灰间隔/分割线左缩进/
# 无副标题/彩色图标无底座/标题17sp常规/右小箭头）。只在“我的”页开启 wechat 参数，
# [62v7] 二级页同规范：组件默认即紧凑规格（见 v7 块），wechat 参数只管我的页
# [62v9] 卡色单源 settingsCardColor()：设置页/二级页/顶卡共用（见 v9 块）。
# [62v10] 深色卡加深一点：单源深色分支向页底色靠一半（见 v10 块），浅色白卡不动。
# [62v11] 构建红修复：v8 下拉锚点改 CI 真实形态（55v3 已包副标题条件渲染）。
# [62v12] 深色卡改官方灰度 surfaceBright（官方 cardContainer 同源），和官方版一样；浅色白卡不动。
# [62v13] 主题颜色组改回官方分卡（四卡 SINGLE+12dp 间隔，不再拼合一整片），
# 下拉箭头改官方上下箭头；色圆 44dp 缩小与行高 57dp 保留。
# [62v14] 配色风格/色彩规范弹出小卡同主体风格：复用主体 AVBoxOptionMenu。
# [62v15] 我的页 mochi 风格（毛玻璃彩色柔光连续圆角+彩色图标块），
# 主题页莫奈下加「iOS风」开关控制、默认关；关=现行微信列表版原样，二级页不动。
# [62v16] 真模糊：柔光层 layerBackdrop 录制，卡片 drawBackdrop+blur 采样
# [62v17] 对照效果图加强：五色 mesh 柔光+对角高光/增饱和/蓝灰影/圆角26·30。
# [62v18] 分割线恢复照图+外框描边，卡片UI压小（行52/图标30/顶卡136）。
# [62v19] 二级页同iOS风：柔光抽单源MochiGlowBackdrop我的页+主题/播放/偏好共用，
# 组件门控去wechat同规格（玻璃卡/圆角24/行52/图标块30/标题16），关开关原样。
# [62v20] 顶卡切割线四接头对齐无断口（斜口贴合不重叠），保持分段不连成一体。
# [62v21] 顶卡四接头断开留 6dp 间隙（斜线上下/横线左右全不碰）。
# [62v22] 剩余二级页同iOS风：配置管理/接收发送/一起看入口大厅/观影统计包单源柔光，
# 自有卡玻璃化，弹窗单源玻璃（AVBox弹窗/底 sheet 走 SheetSurface，material AlertDialog 同色同圆角）。
# [62v24] 顶卡断开成三个独立板块：左头像/右上HarBox+版本/右下观影统计各自成卡，
# [62v25] 审计P1十项一批全修：深色图标块饱和底/模糊滑杆全段映射封顶24/下拉菜单玻璃/
# 头像弹窗玻璃/显式传色卡玻璃化/头像导入临时文件校验原子替换/顶卡坐标随宽推导/
# 顶卡高随字号/进度环露出+公式同统计页/守卫扩全文件+末尾全覆盖断言禁静默缺页。
# [62v26] 开关改名「流光玻璃」（原「iOS风」，只改显示名，KV键/状态名不变）。
# [62v27] 首页/详情流光玻璃+柔光跟莫奈+P2清：柔光五色改colorScheme派生
# （莫奈跟壁纸/自定义跟种子/纯黑减弱不盖黑），首页分类胶囊假玻璃、详情卡
# detailGlass对齐规格（列表多实例禁真模糊防掉帧，海报柔光底保留）；P2单源常量/
# 行高字号/死代码/KV返回值/涟漪clip/弹窗禁用对比/成员卡/QR小屏/无障碍/复位关流光。
# [62v28] 构建红修复：v25改v23干净判定漏新鲜树（new==0被误判repair count 0），三态判定恢复。
# [62v29] 顶卡文字列右挪居中一点：HarBox/版本/观影统计/今日本周同列右移16dp
# （138/146->154/162，随卡宽等比），字全进右上/右下板块内不再压斜边间隙；
# 列表分割线恢复照图浅灰蓝（v27改outline派生后莫奈下变黑线，退回浅CDD4E4/深485062）。
# [62v30] 列表分割线满宽补两边：每行玻璃高光行间满宽白线，缩进分割线只占中间
# 致中间深两边白（用户实机指）；流光开 start/end 0 满宽，关时左52缩进原样。
# [62v31] 徽章湖字裁剪+17h顶边：头像外层圆裁切过徽章胶囊右上（湖字被圆弧切），
# 改外层不裁、只裁内层头像涟漪层，徽章移裁剪外；观影统计板块不放大，
# 只调内边距（左内距收10dp+今日/本中间距14->10dp+右内边距12dp）让17h离右边缘。
# [62v32] 用户定字不左移、高亮框放大一点：撤v31字左移（offset-10/间距收窄），
# 字回原位（间距14dp），统计高亮框改左右内边距（左8/右12）+offset-8补偿，
# 板块不放大、字位不变，17h/观字不贴高亮框边。
# [62v33] 用户定徽章升级多两字也要全显：称号最长5字（追剧小能手/剧荒终结者，
# 现初入江湖4字），原徽章右对齐贴头像盒右缘且宽被头像盒限死，长称号/大字号
# 会裁字。改徽章居中锚定头像中心+wrapContentWidth(unbounded)不限宽+
# Text softWrap=false，字多向两侧长，左右都留在左板块内不跨斜边间隙。
# [62v34] 用户定流光浅色分割线用主题模式细线：我的页+所有二级页浅色改
# outlineVariant alpha0.4+左右16dp缩进（同主题模式行间线），不再实色CDD4E4满宽；
# 深色不变（满宽485062），深色下主题模式行间线改回和我的页一样（满宽485062）；
# 关流光原样。
# [62v35] 浅色细线真修：v34只改HorizontalDivider不够——我的页/二级页每行是
# 独立玻璃卡（主题模式是单卡三行故只有细线），每行高光满宽白线+柔影+对角
# 渐变重启在行间叠出满宽线，细线缩进被盖。改：浅色拼合行（FIRST/MIDDLE/
# LAST）关高光/柔影/渐变（seamless），行间只剩左右16缩进细线；单卡（含主题
# 模式本身）/深色/关流光全不变，深色主题模式满宽同我的页保留。
# [62v36] 流光玻璃加边缘折射+内阴影（用户定加上）：mochiGlass 单源加
# refraction 参数默认开，顶卡三板块/MochiSurface 单卡/弹窗自动得 lens
# 折射（安卓13+，量跟扭曲滑杆取半、色散跟现有开关，同顶栏口径）+
# InnerShadow 内阴影厚度感；SettingsCard 只 SINGLE 单卡开，拼合行
# FIRST/MIDDLE/LAST 关（防行间叠线+每行折射层掉帧）。按压效果已有
# （设置行/头像/统计默认涟漪+顶栏底栏 InteractiveHighlight）不重复加。
# [62v37] 用户实机指主题模式深色分割线没变：v34/v35 按旧口径深色保留
# 满宽（主题模式深色专门 0dp 满宽485062、拼合行深色不 seamless），截图
# 深色线仍贴边满宽。改深浅统一：流光开左右16缩进细线（主题模式+我的页/
# 二级页拼合行），深色拼合行同关高光/柔影/渐变防满宽叠线盖缩进；色不变
# （浅 outlineVariant0.4/深485062），关流光原样。
# [62v38] 闪退修复：v36 mochiGlass refraction默认开无条件lens()，顶卡三板块
# GenericShape不在backdrop Lens.kt白名单（只认RoundedRectangularShape/
# AbsoluteRoundedCornerShape/CornerBasedShape，其余抛UnsupportedOperationException）。
# mochiGlass单源lens加形状门控，白名单外跳过折射；InnerShadow不跟形状门控
# （只跟refraction，顶卡保内阴影、拼合行仍关），模糊/高光/柔影不变。
# [62v39] 构建红修复：com.kyant.shapes是backdrop的implementation依赖，
# app层引不到（SettingsGroup.kt:101/274 Unresolved reference shapes/
# RoundedRectangularShape，CI实证）。删该import，第三类白名单改类名
# 反射判定（接口图遍历认com.kyant.shapes.RoundedRectangularShape），
# 不引包、折射资格不丢；CornerBased/Absolute两类foundation import保留。
# 沿原斜线与横线留 8dp 真间隙透页底，不再是一整块卡上画切割线。
# [62v23] 构建红修复：v22 一起看卡 replace_all 替换串带行尾注释，原行逗号落进注释
# （border = mochiCardBorder() // [62v22] 卡玻璃描边,）致 modifier 参数无分隔符，7 处同型红；
# v22 替换串去注释保原逗号，v23 块修复已应用坏树并断言逗号在注释前。
# （主体 kyant backdrop 同底栏/顶栏玻璃），安卓12+ 真模糊、以下半透明降级。
# 去副标题/去分组标题/两边留空12dp。颜色全走 MaterialTheme.colorScheme Token。
# [62v42] 批1单源：透明度滑杆接流光（默认0.5逐值不变，拖动实时预览松手落盘）/
# 深色蓝单源+图标色表（值不变）/玻璃规格分浅深纯黑三档/luminance阈值描边宽
# 分割线alpha常量统一（玻璃描边统一1dp）。
# [62v41] 头像弹窗文案改口径（一起看头像方案B，用户已同意房里都看到）：
# 原「只存本机」改「进一起看时，房内成员能看到你的头像缩略图」；
# 只改文案，头像存取/导入/恢复默认逻辑一律不动。
# 起始记录/回退点：HEAD 7e4674db（49v96）。不喜欢回退=删 build.yml 里 62 调用行即恢复，
# 或 revert 本版提交；自定义头像文件留私有目录不显示、不影响数据。
# 必须排在 61 之后最后跑（57/59/61 往设置页加的行一并微信化）。
set -e
# [debt-guard-62] 工程债批1终态总守卫三态：全命中跳过/零命中首跑/部分命中 exit 1 不落盘
_debt_root="$(cd "$(dirname "$0")/../.." && pwd)"
_debt_hit=0; _debt_total=3
grep -qF '[62v54]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
grep -qF '[62v52]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/page/HomePage.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
grep -qF '[62v51]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/LiveScreens.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
if [ "$_debt_hit" -eq "$_debt_total" ]; then echo "[debt-guard-62] 终态 token 全命中，已应用，跳过整脚本"; exit 0; fi
if [ "$_debt_hit" -ne 0 ]; then echo "[debt-guard-62] ERROR 部分命中 $_debt_hit/$_debt_total，部分应用态，exit 1 不落盘" >&2; exit 1; fi
cd "$(dirname "$0")/../.."
# [62v25] 删顶部快速退出：全量已应用树靠各块逐对 continue 幂等，
# 末尾全覆盖断言每次必跑，部分应用/前置覆盖缺页大声失败禁静默。
SKIP_OLD=""
SKIP_V19=""
SKIP_V20=""
SKIP_V21=""
SKIP_V22=""
# [62v25] SKIP_V22 看 v22 实际写的 7 个文件全有标记才跳，部分应用重跑逐对补齐
if grep -q "\[62v22\]" avbox/app/src/main/java/com/github/avbox/osc/ui/components/SettingsGroup.kt \
   && grep -q "\[62v22\]" avbox/app/src/main/java/com/github/avbox/osc/ui/components/BottomSheet.kt \
   && grep -q "\[62v22\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt \
   && grep -q "\[62v22\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigManagePage.kt \
   && grep -q "\[62v22\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt \
   && grep -q "\[62v22\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/WatchStatsPage.kt \
   && grep -q "\[62v22\]" avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt; then
  SKIP_V22=1
  echo "[62v25] v22 applied all 7 files, skip v22"
fi
# [62v25] SKIP_V19 看 v19 实际写的 5 个文件全有标记才跳
if grep -q "\[62v19\]" avbox/app/src/main/java/com/github/avbox/osc/ui/components/SettingsGroup.kt \
   && grep -q "\[62v19\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt \
   && grep -q "\[62v19\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt \
   && grep -q "\[62v19\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/PlaySettingsPage.kt \
   && grep -q "\[62v19\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/PreferenceSettingsPage.kt; then
  SKIP_V19=1
  echo "[62v25] v19 applied all 5 files, skip v19"
fi
if grep -q "\[62v21\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt; then
  SKIP_V21=1
  echo "[62v22] v21 applied, skip v21"
fi
if grep -q "\[62v19\]" avbox/app/src/main/java/com/github/avbox/osc/ui/components/SettingsGroup.kt \
   && grep -q "\[62v19\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt; then
  SKIP_OLD=1
  echo "[62v21] v19 applied, skip old"
fi
if grep -q "\[62v20\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt; then
  SKIP_V20=1
  echo "[62v21] v20 applied, run v21 only"
fi
if [ -z "$SKIP_OLD" ]; then
python3 - <<'PY62'
import pathlib, re, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
PAGE = BASE / "ui/page/SettingsPage.kt"
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
GROUP = BASE / "ui/components/SettingsGroup.kt"
MENU = BASE / "ui/components/OptionMenu.kt"
for p in (PAGE, CARD, GROUP, MENU):
    if not p.is_file():
        print("[62v1] missing", p); sys.exit(1)

def patch(path, pairs, label):
    t = path.read_text(encoding="utf-8")
    if "[62v15]" in t:  # [62v15] 已应用文件不再套 v1 对，保二跑幂等
        print("[62v1]", label, "skip v15 applied")
        return
    for old, new in pairs:
        if new in t:
            continue
        n = t.count(old)
        if n != 1:
            print(f"[62v1] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
        t = t.replace(old, new, 1)
    path.write_text(t, encoding="utf-8")
    print("[62v1]", label, "ok")

# ---- SettingsGroup：wechat 参数（默认关）----
patch(GROUP, [
    ("import androidx.compose.material3.ExperimentalMaterial3ExpressiveApi",
     "import androidx.compose.material3.ExperimentalMaterial3ExpressiveApi\nimport androidx.compose.material3.HorizontalDivider // [62v1]\nimport androidx.compose.ui.graphics.luminance // [62v3]"),
    ("import androidx.compose.ui.unit.dp",
     "import androidx.compose.ui.unit.dp\nimport androidx.compose.ui.unit.sp // [62v1]"),
    ("""fun SettingsCard(
    position: SettingsCardPosition,
    modifier: Modifier = Modifier,
    color: Color? = null,
    shape: Shape? = null,""",
     """fun settingsCardColor(): Color = // [62v9] 卡色单源：设置页/二级页/顶卡共用这一处
    if (MaterialTheme.colorScheme.background.luminance() > 0.5f) {
        MaterialTheme.colorScheme.surfaceContainerLowest // 浅色白卡
    } else {
        MaterialTheme.colorScheme.surfaceBright // [62v12] 深色卡官方灰度，与官方版一致
    }

@Composable
fun SettingsCard(
    position: SettingsCardPosition,
    modifier: Modifier = Modifier,
    color: Color? = null,
    shape: Shape? = null,
    wechat: Boolean = false, // [62v1]"""),
    ("""    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = shape ?: shapeFor(position),
        color = color ?: MaterialTheme.colorScheme.cardContainer,
    ) {
        Column(content = content)
    }""",
     """    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = shape ?: when (position) { // [62v7] 二级页同规范：圆角16dp同大卡
            SettingsCardPosition.SINGLE -> RoundedCornerShape(16.dp)
            SettingsCardPosition.FIRST ->
                RoundedCornerShape(topStart = 16.dp, topEnd = 16.dp)
            SettingsCardPosition.MIDDLE -> RoundedCornerShape(0.dp)
            SettingsCardPosition.LAST ->
                RoundedCornerShape(bottomStart = 16.dp, bottomEnd = 16.dp)
        },
        color = color ?: settingsCardColor(), // [62v3] 页底压一档、列表白卡 [62v7] 二级页同白卡 [62v9] 单源
    ) {
        Column {
            content()
            if (position == SettingsCardPosition.FIRST ||
                position == SettingsCardPosition.MIDDLE
            ) { // [62v7] 二级页同分割线左缩进对齐标题
                HorizontalDivider(
                    modifier = Modifier.padding(start = 52.dp),
                    color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f),
                )
            }
        }
    }"""),
    ("""fun SettingsGroup(
    title: String?,
    modifier: Modifier = Modifier,""",
     """fun SettingsGroup(
    title: String?,
    modifier: Modifier = Modifier,
    wechat: Boolean = false, // [62v1]"""),
    ("verticalArrangement = Arrangement.spacedBy(2.dp),",
     "verticalArrangement = Arrangement.spacedBy(0.dp), // [62v1][62v7] 组内卡拼合无间隙"),
    ("""        modifier = modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(0.dp), // [62v1][62v7] 组内卡拼合无间隙""",
     """        modifier = modifier
            .fillMaxWidth()
            .then(if (wechat) Modifier.padding(horizontal = 12.dp) else Modifier), // [62v1] 列表两边留空
        verticalArrangement = Arrangement.spacedBy(0.dp), // [62v1][62v7] 组内卡拼合无间隙"""),
    ("        title?.let {", "        if (!wechat) title?.let { // [62v1]"),
    ("""    iconRes: Int? = null,
    leadingIconRes: Int? = null,
    onClick: (() -> Unit)? = null,
) {""",
     """    iconRes: Int? = null,
    leadingIconRes: Int? = null,
    onClick: (() -> Unit)? = null,
    wechat: Boolean = false, // [62v1]
) {"""),
    ("""            .heightIn(min = 64.dp)
            .then(
                if (onClick != null) {""",
     """            .heightIn(min = 57.dp) // [62v1][62v7] 行高57dp二级页同
            .then(
                if (onClick != null) {"""),
    ("""        if (iconRes != null) {
            SettingsIconBadge(iconRes, title)
            Spacer(Modifier.width(16.dp))
        }""",
     """        if (iconRes != null) {
            run { // [62v7] 二级页图标同彩色线条无底座
                Icon(
                    painter = painterResource(iconRes),
                    contentDescription = null,
                    tint = run { // [62v3] 图标按含义上色，只染图标本身 [62v5] 语义固定色深浅两套
                        val light = MaterialTheme.colorScheme.background.luminance() > 0.5f
                        when (iconRes) {
                        R.drawable.ic_settings_api -> if (light) Color(0xFF2563EB) else Color(0xFF60A5FA) // 配置蓝
                        R.drawable.ic_settings_theme -> if (light) Color(0xFFC026D3) else Color(0xFFE879F9) // 主题粉紫
                        R.drawable.ic_settings_play -> if (light) Color(0xFFDC2626) else Color(0xFFF87171) // 播放红
                        R.drawable.ic_settings_preference -> if (light) Color(0xFF16A34A) else Color(0xFF4ADE80) // 偏好绿
                        R.drawable.ic_settings_receive -> if (light) Color(0xFF0891B2) else Color(0xFF22D3EE) // 接收青
                        R.drawable.ic_settings_send -> if (light) Color(0xFF7C3AED) else Color(0xFFA78BFA) // 发送紫
                        R.drawable.ic_watch_room -> if (light) Color(0xFF2563EB) else Color(0xFF60A5FA) // 一起看蓝（微信朋友圈式）[62v6]
                        R.drawable.ic_settings_start -> if (light) Color(0xFF2563EB) else Color(0xFF60A5FA) // 启动蓝
                        R.drawable.ic_settings_history -> if (light) Color(0xFFD97706) else Color(0xFFFBBF24) // 历史琥珀
                        R.drawable.ic_delete -> if (light) Color(0xFFDC2626) else Color(0xFFF87171) // 清除红
                        R.drawable.ic_settings_doh -> if (light) Color(0xFF0D9488) else Color(0xFF2DD4BF) // DOH 青绿
                        R.drawable.ic_settings_about -> if (light) Color(0xFF2563EB) else Color(0xFF60A5FA) // 关于蓝
                        R.drawable.ic_settings_github -> MaterialTheme.colorScheme.onSurface // GitHub 黑白
                        else -> MaterialTheme.colorScheme.primary
                        }
                    },
                    modifier = Modifier.size(24.dp),
                )
            }
            Spacer(Modifier.width(12.dp)) // [62v7] 图标标题间距收小
        }"""),
    ("            RowTitle(title = title, enabled = enabled)\n            if (subtitle != null) {\n                RowSubtitle(text = subtitle, enabled = enabled)",
     "            RowTitle(title = title, enabled = enabled, wechat = wechat) // [62v1]\n            if (subtitle != null && !wechat) {\n                RowSubtitle(text = subtitle, enabled = enabled)"),
    ("""            Icon(
                imageVector = Icons.Filled.ChevronRight,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.onSurfaceVariant,
            )""",
     """            Icon(
                imageVector = Icons.Filled.ChevronRight,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.outline, // [62v1][62v7] 右小箭头二级页同
                modifier = Modifier.size(20.dp),
            )"""),
    ("private fun RowTitle(title: String, enabled: Boolean, modifier: Modifier = Modifier) {",
     "private fun RowTitle(title: String, enabled: Boolean, modifier: Modifier = Modifier, wechat: Boolean = false) { // [62v1]"),
    ("""    Text(
        text = title,
        style = MaterialTheme.typography.titleMedium,""",
     """    Text(
        text = title,
        style = MaterialTheme.typography.bodyLarge.copy( // [62v7] 标题17sp常规二级页同
            fontSize = 17.sp,
            fontWeight = androidx.compose.ui.text.font.FontWeight.Normal,
        ),"""),
], "SettingsGroup")

# SettingsRow 纵向内边距：首处（Row 在 SwitchRow 前）
t = GROUP.read_text(encoding="utf-8")
old = ".padding(horizontal = 16.dp, vertical = 8.dp),"
if "vertical = 4.dp), // [62v1][62v7]" not in t:
    if t.count(old) < 1:
        print("[62v1] row padding anchor miss"); sys.exit(1)
    t = t.replace(old, ".padding(horizontal = 16.dp, vertical = 4.dp), // [62v1][62v7] 行纵向内边距收小", 1)
    GROUP.write_text(t, encoding="utf-8")

# ---- OptionMenuRow 透传 wechat ----
patch(MENU, [
    ("""    leadingIconRes: Int? = null,
    enabled: Boolean = true,
) {""",
     """    leadingIconRes: Int? = null,
    enabled: Boolean = true,
    wechat: Boolean = false, // [62v1]
) {"""),
    ("""            iconRes = iconRes,
            leadingIconRes = leadingIconRes,
            onClick = if (enabled) ({ expanded = true }) else null,""",
     """            iconRes = iconRes,
            leadingIconRes = leadingIconRes,
            wechat = wechat, // [62v1]
            onClick = if (enabled) ({ expanded = true }) else null,"""),
], "OptionMenu")

# ---- SettingsPage：版式 + 全行微信化 ----
patch(PAGE, [
    ("import androidx.compose.foundation.layout.Arrangement",
     "import androidx.compose.foundation.layout.Arrangement\nimport androidx.compose.foundation.layout.Box // [62v1]"),
    ("style = MaterialTheme.typography.headlineSmall,",
     "style = MaterialTheme.typography.headlineMedium, // [62v1]"),
    (".padding(horizontal = 16.dp)\n                .padding(start = navStart, bottom = 8.dp + navBottom),",
     ".padding(start = navStart, bottom = 8.dp + navBottom), // [62v1]"),
    ("verticalArrangement = Arrangement.spacedBy(28.dp),",
     "verticalArrangement = Arrangement.spacedBy(12.dp), // [62v1]"),
    ("            AppInfoHeaderCard(versionName = versionName)",
     "            Box(Modifier.padding(horizontal = 16.dp)) { AppInfoHeaderCard(versionName = versionName) } // [62v1]"),
], "SettingsPage layout")

t = PAGE.read_text(encoding="utf-8")
if "[62v1] wechat rows" not in t:
    counts = {}
    t, counts["group"] = re.subn(r"SettingsGroup\(title =", "SettingsGroup(wechat = true, title =", t)
    t, counts["card"] = re.subn(r"SettingsCard\((SettingsCardPosition\.\w+)\)", r"SettingsCard(\1, wechat = true)", t)
    t, counts["row"] = re.subn(r"SettingsRow\(\n", "SettingsRow(wechat = true,\n", t)
    t, counts["menu"] = re.subn(r"SettingsOptionMenuRow\(\n", "SettingsOptionMenuRow(wechat = true,\n", t)
    print("[62v1] wechat counts", counts)
    if counts["group"] < 3 or counts["card"] < 8 or counts["row"] < 6:
        print("[62v1] wechat transform too few, abort"); sys.exit(1)
    t = t.replace("AppInfoHeaderCard(versionName = versionName) } // [62v1]",
                  "AppInfoHeaderCard(versionName = versionName) } // [62v1] wechat rows")
    PAGE.write_text(t, encoding="utf-8")
print("[62v1] patch ok")
PY62
cat > avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt <<'EOF62'
package com.github.avbox.osc.ui.page

import android.graphics.BitmapFactory
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color // [62v5]
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.luminance // [62v5]
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.github.avbox.osc.R
import com.github.avbox.osc.ui.WatchStatsActivity
import com.github.avbox.osc.ui.components.settingsCardColor // [62v9] 卡色单源
import com.github.avbox.osc.util.WatchStats
import java.io.File
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

// [62v1] 我的页顶部三段切割卡（2026-12-15 用户定微信列表版）：
// 左头像（进度环=距下一称号进度、右下称号徽章、点按自定义更换/恢复默认）、
// 右上 HarBox+版本一栏、右下观影统计大标题+今日/本周；卡压矮、无整块蓝底。
// 标题与版本、统计标题与今日/本周各留 6dp 间距不靠太挤（卡高 144dp，用户 2026-12-15 定）。
// 自定义头像复制到应用私有目录 filesDir/harbox_avatar_custom.img，不依赖相册权限。
private fun avatarFile(context: android.content.Context): File =
    File(context.filesDir, "harbox_avatar_custom.img")

private fun formatWatchHours(sec: Long): String {
    val hours = sec / 3600.0
    return if (hours >= 10) "%.0fh".format(hours) else "%.1fh".format(hours)
}

@Composable
internal fun AppInfoHeaderCard(versionName: String) {
    val scheme = MaterialTheme.colorScheme
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var avatarVersion by remember { mutableIntStateOf(0) }
    var showAvatarDialog by remember { mutableStateOf(false) }
    val customBitmap = remember(avatarVersion) {
        val file = avatarFile(context)
        if (!file.isFile || file.length() <= 0L) {
            null
        } else {
            try {
                val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                BitmapFactory.decodeFile(file.absolutePath, bounds)
                var sample = 1
                while (bounds.outWidth / sample > 512 || bounds.outHeight / sample > 512) {
                    sample *= 2
                }
                BitmapFactory.decodeFile(
                    file.absolutePath,
                    BitmapFactory.Options().apply { inSampleSize = sample },
                )
            } catch (e: Exception) {
                null
            }
        }
    }
    val pickAvatar = rememberLauncherForActivityResult(
        ActivityResultContracts.OpenDocument(),
    ) { uri ->
        if (uri != null) {
            scope.launch {
                val ok = withContext(Dispatchers.IO) {
                    try {
                        val input = context.contentResolver.openInputStream(uri)
                        if (input == null) {
                            false
                        } else {
                            input.use { stream ->
                                avatarFile(context).outputStream().use { out ->
                                    stream.copyTo(out)
                                }
                            }
                            avatarFile(context).length() > 0L
                        }
                    } catch (e: Exception) {
                        false
                    }
                }
                if (ok) avatarVersion++
            }
        }
    }
    val todaySec = WatchStats.daySec(WatchStats.todayKey())
    val weekSec = WatchStats.rangeSec(7)
    val titleName = WatchStats.currentTitle()?.name ?: "还没称号"
    val nextTitle = WatchStats.nextTitle()
    val ringProgress = if (nextTitle == null) {
        1f
    } else {
        (WatchStats.totalSec().toFloat() / (nextTitle.hours * 3600L).toFloat())
            .coerceIn(0f, 1f)
    }
    val cutColor = scheme.surfaceContainer // [62v3] 切割线同页底
    val ringColor = if (scheme.background.luminance() > 0.5f) Color(0xFF2563EB) else Color(0xFF60A5FA) // [62v5] 进度环蓝
    val ringTrackColor = scheme.outlineVariant

    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(144.dp)
            .clip(RoundedCornerShape(16.dp))
            .background(settingsCardColor()), // [62v5] 顶卡去蓝底与列表白卡一致 [62v9] 单源
    ) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            drawLine(
                color = cutColor,
                start = Offset(size.width * 0.47f, 0f),
                end = Offset(size.width * 0.37f, size.height),
                strokeWidth = 8.dp.toPx(),
            )
            drawLine(
                color = cutColor,
                start = Offset(size.width * 0.42f, size.height * 0.52f),
                end = Offset(size.width, size.height * 0.52f),
                strokeWidth = 6.dp.toPx(),
            )
        }
        Row(
            modifier = Modifier
                .fillMaxSize()
                .padding(start = 12.dp, end = 16.dp), // [62v7] 头像往左移一点
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Box(
                modifier = Modifier
                    .size(96.dp)
                    .clickable { showAvatarDialog = true },
                contentAlignment = Alignment.Center,
            ) {
                Canvas(modifier = Modifier.size(92.dp)) {
                    val stroke = 4.dp.toPx()
                    val arcSize = Size(size.width - stroke, size.height - stroke)
                    val topLeft = Offset(stroke / 2f, stroke / 2f)
                    drawArc(
                        color = ringTrackColor,
                        startAngle = -90f,
                        sweepAngle = 360f,
                        useCenter = false,
                        topLeft = topLeft,
                        size = arcSize,
                        style = Stroke(width = stroke),
                    )
                    drawArc(
                        color = ringColor,
                        startAngle = -90f,
                        sweepAngle = 360f * ringProgress,
                        useCenter = false,
                        topLeft = topLeft,
                        size = arcSize,
                        style = Stroke(width = stroke),
                    )
                }
                val bitmap = customBitmap
                if (bitmap != null) {
                    Image(
                        bitmap = bitmap.asImageBitmap(),
                        contentDescription = "头像，点按更换",
                        contentScale = ContentScale.Crop,
                        modifier = Modifier
                            .size(82.dp)
                            .clip(CircleShape),
                    )
                } else {
                    Image(
                        painter = painterResource(R.drawable.ic_cat_avatar),
                        contentDescription = "头像，点按更换",
                        contentScale = ContentScale.Crop,
                        modifier = Modifier
                            .size(82.dp)
                            .clip(CircleShape),
                    )
                }
                Box(
                    modifier = Modifier
                        .align(Alignment.BottomEnd)
                        .offset(x = 4.dp, y = (-2).dp)
                        .clip(RoundedCornerShape(50))
                        .background(scheme.tertiaryContainer)
                        .padding(horizontal = 8.dp, vertical = 2.dp),
                ) {
                    Text(
                        text = titleName,
                        style = MaterialTheme.typography.labelSmall,
                        color = scheme.onTertiaryContainer,
                        maxLines = 1,
                    )
                }
            }
            Spacer(Modifier.width(38.dp)) // [62v7] 头像左移后文字位置不变
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = "HarBox",
                    style = MaterialTheme.typography.headlineSmall,
                    fontSize = 24.sp,
                    fontWeight = FontWeight.Bold,
                    color = scheme.onSurface,
                )
                Spacer(Modifier.height(6.dp))
                Text(
                    text = "版本  " + versionName.ifEmpty { "-" },
                    style = MaterialTheme.typography.bodyMedium,
                    color = scheme.onSurfaceVariant,
                )
                Spacer(Modifier.height(16.dp))
                Column(
                    modifier = Modifier.clickable { WatchStatsActivity.start(context) },
                ) {
                    Text(
                        text = "观影统计",
                        style = MaterialTheme.typography.titleLarge,
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold,
                        color = scheme.onSurface,
                    )
                    Spacer(Modifier.height(6.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                        Text(
                            text = "今日 " + formatWatchHours(todaySec),
                            style = MaterialTheme.typography.bodyMedium,
                            color = scheme.onSurfaceVariant,
                        )
                        Text(
                            text = "本周 " + formatWatchHours(weekSec),
                            style = MaterialTheme.typography.bodyMedium,
                            color = scheme.onSurfaceVariant,
                        )
                    }
                }
            }
        }
    }

    if (showAvatarDialog) {
        AlertDialog(
            onDismissRequest = { showAvatarDialog = false },
            title = { Text("头像") },
            text = { Text("从相册选一张图做头像，只存本机。") },
            confirmButton = {
                TextButton(onClick = {
                    showAvatarDialog = false
                    pickAvatar.launch(arrayOf("image/*"))
                }) { Text("更换头像") }
            },
            dismissButton = {
                Row {
                    if (customBitmap != null) {
                        TextButton(onClick = {
                            showAvatarDialog = false
                            avatarFile(context).delete()
                            avatarVersion++
                        }) { Text("恢复默认") }
                    }
                    TextButton(onClick = { showAvatarDialog = false }) { Text("取消") }
                }
            },
        )
    }
}
EOF62
grep -q "\[62v1\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt
grep -q "wechat = true" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt
grep -q "harbox_avatar_custom" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt
echo "[62v1] done"

# === 62 v2 (2026-12-15 用户实机定) ===
# 顶卡色调原加深 primaryContainer，[62v5] 用户实机定去蓝底改与列表一致白卡（见 v5 块）；
# 斜切割线左移（0.47/0.37 -> 0.40/0.31，横线起点 0.42 -> 0.35），HarBox 名字不越切割线；
# 列表观影统计行去掉，只留顶卡入口（一起看改 LAST 收圆角）。
python3 - <<'PY62V2'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
PAGE = BASE / "ui/page/SettingsPage.kt"
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
for p in (PAGE, CARD):
    if not p.is_file():
        print("[62v2] missing", p); sys.exit(1)

# ---- 顶卡色调 + 切割线（卡文件每跑由 v1 heredoc 重写，故每跑都套）----
t = CARD.read_text(encoding="utf-8")
pairs = [
    ("start = Offset(size.width * 0.47f, 0f),",
     "start = Offset(size.width * 0.40f, 0f), // [62v2] 切割线左移，名字不越界"),
    ("end = Offset(size.width * 0.37f, size.height),",
     "end = Offset(size.width * 0.31f, size.height),"),
    ("start = Offset(size.width * 0.42f, size.height * 0.52f),",
     "start = Offset(size.width * 0.35f, size.height * 0.52f),"),
]
for old, new in pairs:
    if new in t:
        continue
    n = t.count(old)
    if n != 1:
        print(f"[62v2] card anchor count {n} != 1: {old[:60]!r}"); sys.exit(1)
    t = t.replace(old, new, 1)
# [62v5] 顶卡已去蓝底，文字保持 onSurface/onSurfaceVariant，不再变换
CARD.write_text(t, encoding="utf-8")
print("[62v2] card ok")

# ---- 列表观影统计行去掉，只留顶卡入口 ----
t = PAGE.read_text(encoding="utf-8")
stats_block = """                SettingsCard(SettingsCardPosition.LAST, wechat = true) { // [61v1]
                    SettingsRow(wechat = true,
                        title = "观影统计",
                        subtitle = "观看时长、集数和称号，只存本机",
                        iconRes = R.drawable.ic_settings_history,
                        onClick = { WatchStatsActivity.start(context) },
                    )
                }
"""
room_middle = "SettingsCard(SettingsCardPosition.MIDDLE, wechat = true) { // [59v1][61v1]"
room_last = "SettingsCard(SettingsCardPosition.LAST, wechat = true) { // [59v1][61v1][62v2]"
if "[62v2]" in t:
    if stats_block in t:
        print("[62v2] stats row still present after marker"); sys.exit(1)
    print("[62v2] page already done")
else:
    if t.count(stats_block) != 1:
        print("[62v2] stats block count", t.count(stats_block)); sys.exit(1)
    if t.count(room_middle) != 1:
        print("[62v2] room card count", t.count(room_middle)); sys.exit(1)
    t = t.replace(stats_block, "", 1)
    t = t.replace(room_middle, room_last, 1)
    PAGE.write_text(t, encoding="utf-8")
    print("[62v2] page ok")
PY62V2
grep -q "\[62v2\] 切割线左移" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt
grep -q "\[62v2\]" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt
echo "[62v2] done"

# === 62 v3 (2026-12-15 用户实机定) ===
# 浅色整页协调：页底 surfaceContainer（脚手架现行）压一档，微信列表卡改白
# （浅色 surfaceContainerLowest / 深色 surfaceContainerHigh，按背景亮度选，改在 v1 块内保幂等），
# 顶卡切割线色改同页底 surfaceContainer 不再发白错位。
# 图标按各自含义上色、只染图标本身不越界、无底座：配置/接收/启动/关于=主色蓝、
# 主题/一起看=三级粉紫、播放/清除=错误红、偏好/发送/历史/DOH盾=二级绿、
# GitHub=onSurface 黑白。颜色全走主题 Token，深浅色自动适配；
# M3 基线 Token 在白卡上对比度约 6.4:1，onSurface 约 17:1。
grep -q "\[62v3\] 图标按含义上色" avbox/app/src/main/java/com/github/avbox/osc/ui/components/SettingsGroup.kt
grep -q "surfaceContainerLowest" avbox/app/src/main/java/com/github/avbox/osc/ui/components/SettingsGroup.kt
grep -q "\[62v3\] 切割线同页底" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt
echo "[62v3] done"

# === 62 v4 (2026-12-15 用户实机定) ===
# 只挪 HarBox 标题名字配合斜分割线：标题右移 6dp，与下方版本行到斜线的
# 间距拉匀；分割线、卡色、列表、图标一律不动，不大改。
python3 - <<'PY62V4'
import pathlib, sys
CARD = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt")
if not CARD.is_file():
    print("[62v4] missing", CARD); sys.exit(1)
t = CARD.read_text(encoding="utf-8")
old = """                Text(
                    text = "HarBox","""
new = """                Text(
                    modifier = Modifier.padding(start = 6.dp), // [62v4] 标题右移配合斜分割线
                    text = "HarBox","""
if new in t:
    print("[62v4] already done")
else:
    n = t.count(old)
    if n != 1:
        print(f"[62v4] title anchor count {n} != 1"); sys.exit(1)
    CARD.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v4] title ok")
PY62V4
grep -q "\[62v4\] 标题右移配合斜分割线" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt
echo "[62v4] done"

# === 62 v5 (2026-12-15 用户实机定改) ===
# ① 顶卡底部蓝色去掉：primaryContainer 蓝底 -> 与列表一致白卡
#    （浅 surfaceContainerLowest / 深 surfaceContainerHigh），文字 onSurface、
#    进度环改蓝、环轨道 outlineVariant；切割线同页底、标题右移 6dp 不动。
# ② 列表小图标真上色按含义：主题 primary/secondary/tertiary 本身灰蓝染不出
#    区别（实机除播放红外全灰），改语义固定色深浅两套只染图标无底座：
#    配置/启动/关于蓝、主题粉紫、播放/清除红、偏好绿、接收青、发送紫、
#    一起看蓝（微信朋友圈式）、历史琥珀、DOH 青绿、GitHub 黑白。页面其余颜色全走主题 Token。
# ③ 浅色协调：灰页底 + 顶卡/列表同白卡 + 彩色图标，对比度图标浅色套均 >3:1。
python3 - <<'PY62V5'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
GROUP = BASE / "ui/components/SettingsGroup.kt"
PAGE = BASE / "ui/page/SettingsPage.kt"
card = CARD.read_text(encoding="utf-8")
group = GROUP.read_text(encoding="utf-8")
page = PAGE.read_text(encoding="utf-8")
checks = [
    ("顶卡无蓝底 primaryContainer", "primaryContainer" not in card and "onPrimaryContainer" not in card),
    ("顶卡白卡同列表", card.count("[62v5] 顶卡去蓝底与列表白卡一致") == 1
     and ("settingsCardColor()" in card
          or ("scheme.surfaceContainerLowest" in card and "scheme.surfaceContainerHigh" in card))),
    ("顶卡文字 onSurface", card.count("color = scheme.onSurface,") == 2
     and card.count("color = scheme.onSurfaceVariant,") == 3),
    ("进度环蓝", "[62v5] 进度环蓝" in card),
    ("切割线同页底", "[62v3] 切割线同页底" in card),
    ("标题右移6dp保留", "[62v4] 标题右移配合斜分割线" in card),
    ("列表观影统计已去掉", page.count('title = "观影统计"') == 0),
    ("图标语义色块", group.count("[62v5] 语义固定色深浅两套") == 1),
]
for icon, hexv in [("ic_settings_api","2563EB"),("ic_settings_theme","C026D3"),
                   ("ic_settings_play","DC2626"),("ic_settings_preference","16A34A"),
                   ("ic_settings_receive","0891B2"),("ic_settings_send","7C3AED"),
                   ("ic_watch_room","2563EB"),("ic_settings_history","D97706"),
                   ("ic_settings_doh","0D9488")]:
    checks.append((f"图标 {icon} 上色 {hexv}",
                   f"R.drawable.{icon} -> if (light) Color(0xFF{hexv})" in group))
checks.append(("图标无旧灰蓝 tint", "ic_settings_api -> MaterialTheme.colorScheme.primary" not in group))
failed = [name for name, ok in checks if not ok]
for name, ok in checks:
    print("[62v5] check", name, "ok" if ok else "FAIL")
if failed:
    print("[62v5] FAILED", failed); sys.exit(1)
print("[62v5] all checks ok")
PY62V5
echo "[62v5] done"
# === 62 v6 (2026-12-15 用户发微信截图定) ===
# 图标线条本身彩色照微信：服务绿/收藏多色/朋友圈蓝/表情黄/设置蓝；
# 本页对应：偏好绿、主题粉紫（调色盘单色染）、一起看改朋友圈式蓝、
# 历史琥珀黄、配置蓝；只染图标线条、无底座不越界（v5 语义色微调）。
grep -q "一起看蓝（微信朋友圈式）" avbox/app/src/main/java/com/github/avbox/osc/ui/components/SettingsGroup.kt
echo "[62v6] done"

# === 62 v7 (2026-12-15 用户实机定) ===
# ① 头像往左移一点：顶卡 Row 左内边距 20->12dp，头像后间距 30->38dp，
#    HarBox/版本/观影统计文字位置不变（改在 v1 heredoc 内）。
# ② 列表项二级页面照我的页规范套、该缩小就缩小：组件默认即紧凑规格单源，
#    配置/主题/播放/偏好等二级页自动同规格，不逐页改调用点：
#    卡圆角16dp同大卡+白卡（浅 Lowest/深 High）+分割线左缩进52dp对齐标题+
#    组内卡拼合无间隙；行高64->57dp、纵向内边距8->4dp、标题17sp常规不加粗、
#    图标彩色线条24dp无底座（去40dp齿轮底座）、图标标题间距16->12dp、
#    右箭头20dp浅灰；开关行同57dp/4dp，滑杆行纵向8->4dp，
#    单选行56->52dp+标题17sp，输入框圆角22->16dp+标签间距8/8->6/6，
#    分组标题左缩进16->4dp/下距8->6dp，副标题上距4->2dp。
#    二级页副标题和分组标题保留（带真实说明信息，不学我的页去掉）；
#    我的页 wechat 参数只管去副标题/去分组标题/两边留空12dp，其余同规格。
# ③ 二级页组距28->12dp同我的页：播放/偏好 Spacer、主题 spacedBy。
python3 - <<'PY62V7'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
GROUP = BASE / "ui/components/SettingsGroup.kt"
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
for p in (GROUP, CARD):
    if not p.is_file():
        print("[62v7] missing", p); sys.exit(1)
t = GROUP.read_text(encoding="utf-8")
pairs = [
    ("private val RowLeadingIconGap = 16.dp",
     "private val RowLeadingIconGap = 12.dp // [62v7] 图标标题间距收小"),
    ("modifier = Modifier.padding(start = 16.dp, bottom = 8.dp),",
     "modifier = Modifier.padding(start = 4.dp, bottom = 6.dp), // [62v7] 分组标题收小"),
    (".heightIn(min = 64.dp)",
     ".heightIn(min = 57.dp) // [62v7] 开关行高57dp同列表行"),
    (".padding(horizontal = 16.dp, vertical = 8.dp),",
     ".padding(horizontal = 16.dp, vertical = 4.dp), // [62v7] 开关行纵向内边距收小"),
    ("""        modifier = modifier
            .fillMaxWidth()
            .padding(vertical = 8.dp),""",
     """        modifier = modifier
            .fillMaxWidth()
            .padding(vertical = 4.dp), // [62v7] 滑杆行纵向收小"""),
    (".heightIn(min = 56.dp)",
     ".heightIn(min = 52.dp) // [62v7] 单选行高收小"),
    ("""            style = MaterialTheme.typography.titleMedium,
            color = if (selected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurface,""",
     """            style = MaterialTheme.typography.bodyLarge.copy( // [62v7] 单选标题17sp常规
                fontSize = 17.sp,
                fontWeight = androidx.compose.ui.text.font.FontWeight.Normal,
            ),
            color = if (selected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurface,"""),
    ("""        overflow = TextOverflow.Ellipsis,
        modifier = modifier.padding(top = 4.dp),""",
     """        overflow = TextOverflow.Ellipsis,
        modifier = modifier.padding(top = 2.dp), // [62v7] 副标题上距收小"""),
    ("private val TextFieldShape = RoundedCornerShape(22.dp)",
     "private val TextFieldShape = RoundedCornerShape(16.dp) // [62v7] 输入框圆角同卡"),
    ("modifier = Modifier.padding(top = 8.dp, bottom = 8.dp),",
     "modifier = Modifier.padding(top = 6.dp, bottom = 6.dp), // [62v7] 输入框标签间距收小"),
]
for old, new in pairs:
    if new in t:
        continue
    n = t.count(old)
    if n != 1:
        print(f"[62v7] group anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    t = t.replace(old, new, 1)
GROUP.write_text(t, encoding="utf-8")
print("[62v7] group ok")

# ---- 二级页组距 28 -> 12 同我的页 ----
for name, old, new in [
    ("PlaySettingsPage.kt", "Spacer(Modifier.height(28.dp))",
     "Spacer(Modifier.height(12.dp)) // [62v7] 组距同我的页"),
    ("PreferenceSettingsPage.kt", "Spacer(Modifier.height(28.dp))",
     "Spacer(Modifier.height(12.dp)) // [62v7] 组距同我的页"),
    ("ThemeSettingsPage.kt", "verticalArrangement = Arrangement.spacedBy(28.dp),",
     "verticalArrangement = Arrangement.spacedBy(12.dp), // [62v7] 组距同我的页"),
]:
    p = BASE / "ui/page" / name
    if not p.is_file():
        print("[62v7] missing", p); sys.exit(1)
    s = p.read_text(encoding="utf-8")
    if old in s:
        s = s.replace(old, new)
        p.write_text(s, encoding="utf-8")
        print("[62v7]", name, "gap ok")
    elif new in s:
        print("[62v7]", name, "gap already done")
    else:
        print("[62v7]", name, "gap anchor miss"); sys.exit(1)

# ---- 逐项自检断言 ----
group = GROUP.read_text(encoding="utf-8")
card = CARD.read_text(encoding="utf-8")
checks = [
    ("头像左移12dp", "[62v7] 头像往左移一点" in card and "start = 12.dp" in card),
    ("头像后间距38dp文字不动", "Spacer(Modifier.width(38.dp))" in card),
    ("卡圆角16同大卡", "[62v7] 二级页同规范：圆角16dp同大卡" in group),
    ("卡白底同列表", "[62v7] 二级页同白卡" in group),
    ("分割线52对齐标题", "Modifier.padding(start = 52.dp)" in group
     or "else 52.dp" in group),  # [62v15][62v18] mochi 时缩进58
    ("组内拼合无间隙", group.count("组内卡拼合无间隙") >= 1
     and "spacedBy(if (wechat) 0.dp else 2.dp)" not in group),
    ("行高57", ".heightIn(min = 57.dp) // [62v1][62v7]" in group
     or "if (mochiRow) 52.dp else 57.dp" in group),  # [62v18] iOS风52
    ("开关行57", "[62v7] 开关行高57dp同列表行" in group),
    ("无64行高残留", ".heightIn(min = 64.dp)" not in group),
    ("标题17常规", "[62v7] 标题17sp常规二级页同" in group),
    ("图标彩色无底座", "[62v7] 二级页图标同彩色线条无底座" in group
     and "SettingsIconBadge(iconRes, title)" not in group),
    ("图标间距12", "RowLeadingIconGap = 12.dp" in group),
    ("右箭头20浅灰", "[62v7] 右小箭头二级页同" in group),
    ("滑杆收小", "[62v7] 滑杆行纵向收小" in group),
    ("单选52/17", "[62v7] 单选行高收小" in group and "[62v7] 单选标题17sp常规" in group),
    ("输入框圆角16", "[62v7] 输入框圆角同卡" in group),
    ("分组标题收小保留", "[62v7] 分组标题收小" in group),
    ("副标题保留上距2", "[62v7] 副标题上距收小" in group
     and "if (subtitle != null && !wechat)" in group),
]
for name in ("PlaySettingsPage.kt", "PreferenceSettingsPage.kt", "ThemeSettingsPage.kt"):
    s = (BASE / "ui/page" / name).read_text(encoding="utf-8")
    checks.append((name + " 组距12", "[62v7] 组距同我的页" in s
                   and "height(28.dp)" not in s and "spacedBy(28.dp)" not in s))
failed = [name for name, ok in checks if not ok]
for name, ok in checks:
    print("[62v7] check", name, "ok" if ok else "FAIL")
if failed:
    print("[62v7] FAILED", failed); sys.exit(1)
print("[62v7] all checks ok")
PY62V7
echo "[62v7] done"

# === 62 v8 (2026-12-15 用户实机定) ===
# 主题颜色没缩小（v7 漏检：仿真基线没带 55 号产物，主题页自定义行不在
# SettingsGroup 组件内）：色圆 56->44dp（6 个一行 336dp 本就溢出切边，
# 44dp 后 264dp 放得下）、占位同步、内垫 4->3dp、网格上下垫 16->12dp、
# 行距 16->12dp；主题颜色组四卡 SINGLE 改 FIRST/MIDDLE/MIDDLE/LAST
# 拼合成分割线一整片（同我的页）；配色风格/色彩规范下拉行 64->57dp、
# 纵垫 8->4dp、标题 17sp 常规、右值 15sp、空副标题不占行；
# 液态玻璃头行纵垫 12->8dp+标题 17sp、滑杆标题 17sp+间距 8->4dp；
# 手机预览上下垫 24->12dp、页底留白 36->24dp。逐项自检断言在块尾。
python3 - <<'PY62V8'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
THEME = BASE / "ui/page/ThemeSettingsPage.kt"
if not THEME.is_file():
    print("[62v8] missing", THEME); sys.exit(1)
t = THEME.read_text(encoding="utf-8")
if "[62v13]" in t:  # [62v13] 官方分卡已应用，v8 拼合不再重跑
    print("[62v8] v13 official cards applied, skip"); raise SystemExit(0)
TITLE17 = """style = MaterialTheme.typography.bodyLarge.copy( // [62v8] 标题17sp常规同列表行
                    fontSize = 17.sp,
                    fontWeight = androidx.compose.ui.text.font.FontWeight.Normal,
                ),"""
pairs = [
    ("import androidx.compose.ui.unit.dp\n",
     "import androidx.compose.ui.unit.dp\nimport androidx.compose.ui.unit.sp // [62v8]\n"),
    # 手机预览上下垫收小
    (".padding(vertical = 24.dp),",
     ".padding(vertical = 12.dp), // [62v8] 预览上下垫收小"),
    # 主题颜色组四卡拼合一整片
    ("""                SettingsCard(SettingsCardPosition.SINGLE) {
                    SeedColorGrid(""",
     """                SettingsCard(SettingsCardPosition.FIRST) { // [62v8] 主题颜色组拼合一整片
                    SeedColorGrid("""),
    ("""                SettingsCard(SettingsCardPosition.SINGLE) {
                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_palette_style),""",
     """                SettingsCard(SettingsCardPosition.MIDDLE) { // [62v8] 拼合
                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_palette_style),"""),
    ("""                SettingsCard(SettingsCardPosition.SINGLE) {
                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_spec),""",
     """                SettingsCard(SettingsCardPosition.MIDDLE) { // [62v8] 拼合
                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_spec),"""),
    ("""                SettingsCard(SettingsCardPosition.SINGLE) {
                    SettingsSwitchRow(
                        title = stringResource(R.string.theme_pure_black),""",
     """                SettingsCard(SettingsCardPosition.LAST) { // [62v8] 拼合收尾
                    SettingsSwitchRow(
                        title = stringResource(R.string.theme_pure_black),"""),
    # 液态玻璃头行收小
    ("""                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 16.dp, vertical = 12.dp),""",
     """                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 16.dp, vertical = 8.dp), // [62v8] 液态玻璃头行收小"""),
    ("""                                text = stringResource(R.string.theme_liquid_glass),
                                style = MaterialTheme.typography.titleMedium,""",
     """                                text = stringResource(R.string.theme_liquid_glass),
                                style = MaterialTheme.typography.bodyLarge.copy( // [62v8] 标题17sp常规同列表行
                                    fontSize = 17.sp,
                                    fontWeight = androidx.compose.ui.text.font.FontWeight.Normal,
                                ),"""),
    # 页底留白收小
    ("Spacer(Modifier.height(36.dp))",
     "Spacer(Modifier.height(24.dp)) // [62v8] 页底留白收小"),
    # 滑杆行标题+间距收小
    ("""            Text(
                text = title,
                style = MaterialTheme.typography.titleMedium,""",
     """            Text(
                text = title,
                """ + TITLE17),
    ("""    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp, vertical = 8.dp),
    ) {
        Row(modifier = Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {""",
     """    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp, vertical = 4.dp), // [62v8] 滑杆行纵垫收小
    ) {
        Row(modifier = Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {"""),
    ("""        Spacer(Modifier.height(8.dp))
        Slider(""",
     """        Spacer(Modifier.height(4.dp)) // [62v8] 滑杆间距收小
        Slider("""),
    # 色圆网格收小
    ("""            .padding(horizontal = 16.dp, vertical = 16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),""",
     """            .padding(horizontal = 16.dp, vertical = 12.dp), // [62v8] 色圆网格上下垫收小
        verticalArrangement = Arrangement.spacedBy(12.dp), // [62v8] 色圆行距收小"""),
    ("repeat(6 - rowCells.size) { Spacer(Modifier.size(56.dp)) }",
     "repeat(6 - rowCells.size) { Spacer(Modifier.size(44.dp)) } // [62v8] 占位同色圆44dp"),
    ("""        modifier = Modifier
            .size(56.dp)""",
     """        modifier = Modifier
            .size(44.dp) // [62v8] 色圆56->44dp缩小"""),
    ("""            )
            .padding(4.dp),
        contentAlignment = Alignment.Center,""",
     """            )
            .padding(3.dp), // [62v8] 色圆内垫收小
        contentAlignment = Alignment.Center,"""),
    # 下拉行收小
    ("""                .heightIn(min = 64.dp)""",
     """                .heightIn(min = 57.dp) // [62v8] 下拉行高57dp同列表行"""),
    ("""                .clickable(enabled = enabled) { expanded = true }
                .padding(horizontal = 16.dp, vertical = 8.dp),""",
     """                .clickable(enabled = enabled) { expanded = true }
                .padding(horizontal = 16.dp, vertical = 4.dp), // [62v8] 下拉行纵垫收小"""),
    # [62v11] 构建红修复：下拉副标题在 CI 态已被 55v3 包成 if(isNotEmpty)
    # 条件渲染（仿真基线误用未包的残缺 55 产物，锚点 count 0 构建红）；
    # 锚点改 CI 真实形态，[55v3] 标记保留。
    ("""                Text(
                    text = title,
                    style = MaterialTheme.typography.titleMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                if (subtitle.isNotEmpty()) { // [55v3] 无副标题不占行
                    Text(
                        text = subtitle,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }""",
     """                Text(
                    text = title,
                    style = MaterialTheme.typography.bodyLarge.copy( // [62v8] 标题17sp常规同列表行
                        fontSize = 17.sp,
                        fontWeight = androidx.compose.ui.text.font.FontWeight.Normal,
                    ),
                    color = MaterialTheme.colorScheme.onSurface,
                )
                if (subtitle.isNotEmpty()) { // [62v8] 空副标题不占行 [55v3]
                    Text(
                        text = subtitle,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }"""),
    ("""            Text(
                text = valueText,
                style = MaterialTheme.typography.bodyLarge,""",
     """            Text(
                text = valueText,
                style = MaterialTheme.typography.bodyLarge.copy(fontSize = 15.sp), // [62v8] 右值15sp"""),
]
for old, new in pairs:
    if new in t:
        continue
    n = t.count(old)
    if n != 1:
        print(f"[62v8] theme anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    t = t.replace(old, new, 1)
THEME.write_text(t, encoding="utf-8")
print("[62v8] theme ok")

# ---- 逐项自检断言（写完检查一遍，别漏）----
s = THEME.read_text(encoding="utf-8")
checks = [
    ("色圆44dp", ".size(44.dp) // [62v8] 色圆56->44dp缩小" in s),
    ("无56dp色圆残留", "size(56.dp)" not in s),
    ("占位44dp", "Spacer(Modifier.size(44.dp))" in s),
    ("色圆内垫3dp", ".padding(3.dp), // [62v8] 色圆内垫收小" in s),
    ("网格上下垫12", "vertical = 12.dp), // [62v8] 色圆网格上下垫收小" in s),
    ("色圆行距12", "spacedBy(12.dp), // [62v8] 色圆行距收小" in s),
    ("主题颜色组拼合FIRST", "SettingsCardPosition.FIRST) { // [62v8] 主题颜色组拼合一整片" in s),
    ("拼合MIDDLE两处", s.count("SettingsCardPosition.MIDDLE) { // [62v8] 拼合") == 2),
    ("拼合LAST收尾", "SettingsCardPosition.LAST) { // [62v8] 拼合收尾" in s),
    ("SINGLE只剩预览/动态取色/主题模式三组", s.count("SettingsCardPosition.SINGLE") == 3),
    ("下拉行高57", ".heightIn(min = 57.dp) // [62v8] 下拉行高57dp同列表行" in s),
    ("无64行高残留", "heightIn(min = 64.dp)" not in s),
    ("下拉纵垫4", "vertical = 4.dp), // [62v8] 下拉行纵垫收小" in s),
    ("空副标题不占行", "if (subtitle.isNotEmpty()) { // [62v8] 空副标题不占行" in s),
    ("右值15sp", "bodyLarge.copy(fontSize = 15.sp), // [62v8] 右值15sp" in s),
    ("标题17常规三处(液态/滑杆/下拉)", s.count("[62v8] 标题17sp常规同列表行") == 3),
    ("无titleMedium残留", "typography.titleMedium" not in s),
    ("液态玻璃头行纵垫8", "vertical = 8.dp), // [62v8] 液态玻璃头行收小" in s),
    ("滑杆间距4", "Spacer(Modifier.height(4.dp)) // [62v8] 滑杆间距收小" in s),
    ("滑杆纵垫4", "vertical = 4.dp), // [62v8] 滑杆行纵垫收小" in s),
    ("预览上下垫12", "vertical = 12.dp), // [62v8] 预览上下垫收小" in s),
    ("页底留白24", "Spacer(Modifier.height(24.dp)) // [62v8] 页底留白收小" in s),
    ("sp import", "import androidx.compose.ui.unit.sp // [62v8]" in s),
]
failed = [name for name, ok in checks if not ok]
for name, ok in checks:
    print("[62v8] check", name, "ok" if ok else "FAIL")
if failed:
    print("[62v8] FAILED", failed); sys.exit(1)
print("[62v8] all checks ok")
PY62V8
echo "[62v8] done"

# === 62 v9 (2026-12-15 用户实机定) ===
# 设置页和二级页卡片里面颜色统一、单源：用户截图里我的页卡深、主题页卡灰，
# 根源是旧版二级页走主体 cardContainer、我的页走 surfaceContainerHigh 两套色
# （v7 已把 SettingsCard 默认改同色，但表达式在列表卡/顶卡两处各写一份，
# 改一处漏一处还会再分家）。本版收成单源 settingsCardColor() 一处定义
# （浅 surfaceContainerLowest 白卡 / 深 surfaceContainerHigh，改在 v1 块内保幂等）：
# SettingsCard 默认（我的页+主题/播放/偏好/配置/关于等全部二级页）和顶卡共用；
# 删 SettingsGroup 里已无引用的 cardContainer 死 import，防以后误用回旧色。
# 卡内嵌面不动：输入框底 surfaceContainer（同页底、与卡面拉开一档才看得见框）、
# 滑杆值小牌 surfaceVariant（组件与主题页同 Token），本就一致。
python3 - <<'PY62V9'
import pathlib, re, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
GROUP = BASE / "ui/components/SettingsGroup.kt"
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
for p in (GROUP, CARD):
    if not p.is_file():
        print("[62v9] missing", p); sys.exit(1)
t = GROUP.read_text(encoding="utf-8")
imp = "import com.github.avbox.osc.ui.theme.cardContainer\n"
if imp in t:
    if t.count("cardContainer") != 1:
        print("[62v9] cardContainer still used, count", t.count("cardContainer")); sys.exit(1)
    GROUP.write_text(t.replace(imp, "", 1), encoding="utf-8")
    print("[62v9] dead cardContainer import removed")
elif "cardContainer" not in t:
    print("[62v9] import already gone")
else:
    print("[62v9] cardContainer used without import line"); sys.exit(1)

group = GROUP.read_text(encoding="utf-8")
card = CARD.read_text(encoding="utf-8")
checks = [
    ("单源函数只定义一处", group.count("fun settingsCardColor(): Color") == 1),
    ("浅色白卡Token只在单源内", group.count("surfaceContainerLowest") == 1),
    ("深色卡Token只在单源内", group.count("surfaceBright") == 1),
    ("SettingsCard默认走单源", (group.count("color = color ?: settingsCardColor()") == 1
     or "color = color ?: if (mochi)" in group)),
    ("顶卡走单源", "import com.github.avbox.osc.ui.components.settingsCardColor" in card
     and ".background(settingsCardColor())" in card),
    ("顶卡无自写卡色表达式", "surfaceContainerLowest" not in card
     and "surfaceBright" not in card and "primaryContainer" not in card),
    ("组件无旧卡色cardContainer", "cardContainer" not in group),
    ("输入框内嵌面保留同页底", group.count("color = MaterialTheme.colorScheme.surfaceContainer,") == 1),
]
for name in ("SettingsPage.kt", "ThemeSettingsPage.kt",
             "PlaySettingsPage.kt", "PreferenceSettingsPage.kt"):
    p = BASE / "ui/page" / name
    if not p.is_file():
        print("[62v9] missing", p); sys.exit(1)
    s = p.read_text(encoding="utf-8")
    checks.append((name + " 无旧卡色", "cardContainer" not in s))
    checks.append((name + " 卡不显式传色绕过单源",
                   re.search(r"SettingsCard\([^)]*color\s*=", s) is None))
    checks.append((name + " 用共用SettingsCard", "SettingsCard(SettingsCardPosition." in s))
failed = [name for name, ok in checks if not ok]
for name, ok in checks:
    print("[62v9] check", name, "ok" if ok else "FAIL")
if failed:
    print("[62v9] FAILED", failed); sys.exit(1)
print("[62v9] all checks ok")
PY62V9
echo "[62v9] done"

# === 62 v10 (2026-12-15 用户实机定) ===
# 统一我的页卡色再加深一点：用户深色截图定。只动单源 settingsCardColor()
# 深色分支（改在 v1 块内保幂等）：surfaceContainerHigh 向页底
# surfaceContainer 靠一半（lerp 0.5），卡面加深、仍与页底拉开不合并；
# 浅色白卡 surfaceContainerLowest 不动（灰页底白卡已定版）。
# 设置页/二级页/顶卡共用单源，一处改全部跟随；文字 onSurface 不变，
# 深色卡加深后与浅字对比只增不减。
python3 - <<'PY62V10'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
GROUP = BASE / "ui/components/SettingsGroup.kt"
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
for p in (GROUP, CARD):
    if not p.is_file():
        print("[62v10] missing", p); sys.exit(1)
group = GROUP.read_text(encoding="utf-8")
card = CARD.read_text(encoding="utf-8")
checks = [
    ("单源函数只定义一处", group.count("fun settingsCardColor(): Color") == 1),
    ("lerp已去掉", "graphics.lerp" not in group and "lerp(" not in group),
    ("深色官方灰度", group.count("MaterialTheme.colorScheme.surfaceBright // [62v12]") == 1),
    ("深色旧High已去掉", "surfaceContainerHigh" not in group),
    ("浅色白卡不动", group.count("surfaceContainerLowest") == 1),
    ("SettingsCard默认走单源", (group.count("color = color ?: settingsCardColor()") == 1
     or "color = color ?: if (mochi)" in group)),
    ("顶卡走单源无自写卡色", ".background(settingsCardColor())" in card
     and "surfaceBright" not in card and "surfaceContainerLowest" not in card),
    ("输入框内嵌面保留", group.count("color = MaterialTheme.colorScheme.surfaceContainer,") == 1),
]
failed = [name for name, ok in checks if not ok]
for name, ok in checks:
    print("[62v10] check", name, "ok" if ok else "FAIL")
if failed:
    print("[62v10] FAILED", failed); sys.exit(1)
print("[62v10] all checks ok")
PY62V10
echo "[62v10] done"

# === 62 v12 (2026-12-15 用户实机定) ===
# 卡片色加深、和右图官方版一样：左图 HarBox 深色卡约 RGB(27,27,35)，
# 右图官方 AudioVideoBox 卡约 RGB(54,57,66) 灰度更显。官方卡色源头
# Color.kt: cardContainer = surfaceBright。故只动单源 settingsCardColor()
# 深色分支（改在 v1 块内保幂等）：v10 的 lerp(High,Container,0.5) 改
# surfaceBright，与官方同 Token、同灰度，主题/莫奈/纯黑模式自动跟随
# （纯黑 surfaceBright=0xFF141414 官方同值）；浅色白卡 Lowest 不动。
# 设置页/二级页/顶卡共用单源一处改全部跟随；lerp import 一并去掉。
python3 - <<'PY62V12'
import pathlib, re, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
GROUP = BASE / "ui/components/SettingsGroup.kt"
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
for p in (GROUP, CARD):
    if not p.is_file():
        print("[62v12] missing", p); sys.exit(1)
group = GROUP.read_text(encoding="utf-8")
card = CARD.read_text(encoding="utf-8")
code = re.sub(r"//.*", "", group)
checks = [
    ("单源函数只定义一处", group.count("fun settingsCardColor(): Color") == 1),
    ("深色官方灰度surfaceBright只在单源内", code.count("surfaceBright") == 1
     and "MaterialTheme.colorScheme.surfaceBright // [62v12]" in group),
    ("旧深色High与lerp全去掉", "surfaceContainerHigh" not in code
     and "lerp(" not in code and "graphics.lerp" not in group),
    ("浅色白卡不动", code.count("surfaceContainerLowest") == 1),
    ("SettingsCard默认走单源", (group.count("color = color ?: settingsCardColor()") == 1
     or "color = color ?: if (mochi)" in group)),
    ("顶卡走单源无自写卡色", ".background(settingsCardColor())" in card
     and "surfaceBright" not in card and "surfaceContainerLowest" not in card),
    ("输入框内嵌面保留", group.count("color = MaterialTheme.colorScheme.surfaceContainer,") == 1),
    ("luminance import在位", "import androidx.compose.ui.graphics.luminance // [62v3]" in group),
]
failed = [name for name, ok in checks if not ok]
for name, ok in checks:
    print("[62v12] check", name, "ok" if ok else "FAIL")
if failed:
    print("[62v12] FAILED", failed); sys.exit(1)
print("[62v12] all checks ok")
PY62V12
echo "[62v12] done"

# === 62 v13 (2026-12-15 用户实机对照官方版定) ===
# 调色逻辑改和官方一样（55v10 管逻辑）：本块管官方版面——主题颜色组
# 官方是四张独立卡（色圆/配色风格/色彩规范/纯黑各一张、卡间有间隔），
# v8 拼合成一整片与官方不一致，改回 SINGLE 分卡 + 12dp 间隔；
# 下拉行尾官方是上下箭头（UnfoldMore），改之。色圆 44dp、行高 57dp、
# 标题 17sp 等缩小规格保留（用户已定缩小，不回退）。
python3 - <<'PY62V13'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
THEME = BASE / "ui/page/ThemeSettingsPage.kt"
if not THEME.is_file():
    print("[62v13] missing", THEME); sys.exit(1)
t = THEME.read_text(encoding="utf-8")
if "[62v13]" in t:
    print("[62v13] 已应用，跳过"); sys.exit(0)
pairs = [
    ("""                SettingsCard(SettingsCardPosition.FIRST) { // [62v8] 主题颜色组拼合一整片
                    SeedColorGrid(""",
     """                SettingsCard(SettingsCardPosition.SINGLE) { // [62v13] 官方分卡
                    SeedColorGrid("""),
    ("""                SettingsCard(SettingsCardPosition.MIDDLE) { // [62v8] 拼合
                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_palette_style),""",
     """                Spacer(Modifier.height(12.dp)) // [62v13] 官方卡间隔
                SettingsCard(SettingsCardPosition.SINGLE) { // [62v13] 官方分卡
                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_palette_style),"""),
    ("""                SettingsCard(SettingsCardPosition.MIDDLE) { // [62v8] 拼合
                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_spec),""",
     """                Spacer(Modifier.height(12.dp)) // [62v13] 官方卡间隔
                SettingsCard(SettingsCardPosition.SINGLE) { // [62v13] 官方分卡
                    ThemeDropdownRow(
                        title = stringResource(R.string.theme_spec),"""),
    ("""                SettingsCard(SettingsCardPosition.LAST) { // [62v8] 拼合收尾
                    SettingsSwitchRow(
                        title = stringResource(R.string.theme_pure_black),""",
     """                Spacer(Modifier.height(12.dp)) // [62v13] 官方卡间隔
                SettingsCard(SettingsCardPosition.SINGLE) { // [62v13] 官方分卡
                    SettingsSwitchRow(
                        title = stringResource(R.string.theme_pure_black),"""),
    ("import androidx.compose.material.icons.filled.KeyboardArrowDown\n",
     "import androidx.compose.material.icons.filled.UnfoldMore // [62v13] 官方上下箭头\n"),
    ("                imageVector = Icons.Filled.KeyboardArrowDown,\n",
     "                imageVector = Icons.Filled.UnfoldMore, // [62v13] 官方上下箭头\n"),
]
for old, new in pairs:
    if new in t:
        continue
    n = t.count(old)
    if n != 1:
        print(f"[62v13] theme anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    t = t.replace(old, new, 1)
THEME.write_text(t, encoding="utf-8")
s = THEME.read_text(encoding="utf-8")
checks = [
    ("主题组四卡SINGLE分卡", s.count("SettingsCardPosition.SINGLE) { // [62v13] 官方分卡") == 4),
    ("卡间隔12dp三处", s.count("Spacer(Modifier.height(12.dp)) // [62v13] 官方卡间隔") == 3),
    ("无拼合残留", "[62v8] 拼合" not in s and "[62v8] 主题颜色组拼合" not in s),
    ("上下箭头", "Icons.Filled.UnfoldMore, // [62v13]" in s
     and "import androidx.compose.material.icons.filled.UnfoldMore // [62v13]" in s),
    ("无下箭头残留", "KeyboardArrowDown" not in s),
    ("色圆44保留", ".size(44.dp) // [62v8] 色圆56->44dp缩小" in s),
    ("下拉行高57保留", ".heightIn(min = 57.dp) // [62v8] 下拉行高57dp同列表行" in s),
    ("彩虹莫奈逻辑在位", "SeedCircle(selected = !isCustom, onClick = onMonetClick)" in s),
    ("独立复位圆在位", "Icons.Filled.Refresh" in s),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v13] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v13] FAILED", failed); sys.exit(1)
print("[62v13] all checks ok")
PY62V13
echo "[62v13] done"

# === 62 v14 (2026-12-15 用户实机定) ===
# 配色风格/色彩规范弹出小卡和主体风格一样：旧弹窗是自写 DropdownMenu +
# DropdownMenuItem 平铺（默认 M3 菜单面、选中靠文字变色+左对勾），与主体
# 设置页下拉（默认启动页/历史记录上限等 SettingsOptionMenuRow 里的
# AVBoxOptionMenu：ContinuousMenuContainer 容器 + surfaceContainer 面 +
# 内嵌 surfaceBright 小卡 + 选中 primary 对勾在右）不是一套。
# 改为直接复用主体 AVBoxOptionMenu 同一组件，主体改菜单样式这里自动跟随；
# 锚点位置（底部右内缩）与 280dp 限高滚动保留，选中/点击逻辑不变。
python3 - <<'PY62V14'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
THEME = BASE / "ui/page/ThemeSettingsPage.kt"
MENU = BASE / "ui/components/OptionMenu.kt"
for p in (THEME, MENU):
    if not p.is_file():
        print("[62v14] missing", p); sys.exit(1)
# 主体组件签名先核：不存在或参数变了就大声失败，不凭想象调用
menu = MENU.read_text(encoding="utf-8")
for sig in ("""fun AVBoxOptionMenu(
    expanded: Boolean,
    options: List<String>,
    selectedIndex: Int,
    onSelect: (Int) -> Unit,
    onDismissRequest: () -> Unit,
    modifier: Modifier = Modifier,
) {""",
            "shape = ContinuousMenuContainer,", "color = MaterialTheme.colorScheme.surfaceBright,"):
    if menu.count(sig) != 1:
        print("[62v14] 主体 AVBoxOptionMenu 签名异常:", sig); sys.exit(1)
t = THEME.read_text(encoding="utf-8")
if "[62v14]" in t:
    print("[62v14] 已应用，跳过"); sys.exit(0)
pairs = [
    ("import com.github.avbox.osc.ui.components.AppTopBarScaffold\n",
     "import com.github.avbox.osc.ui.components.AVBoxOptionMenu // [62v14] 主体弹出小卡\n"
     "import com.github.avbox.osc.ui.components.AppTopBarScaffold\n"),
    ("""        Box(modifier = Modifier.align(Alignment.BottomEnd).padding(end = 16.dp)) { // [55v5][55v6] 底部右内缩锚点
            DropdownMenu(
                expanded = expanded,
                onDismissRequest = { expanded = false },
                modifier = Modifier.heightIn(max = 280.dp), // [55v4] 限高约 5 项，超出滚动
            ) {
                options.forEach { (value, label) ->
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
                }
            }
        }""",
     """        Box(modifier = Modifier.align(Alignment.BottomEnd).padding(end = 16.dp)) { // [55v5][55v6] 底部右内缩锚点
            // [62v14] 弹出小卡同主体风格：复用主体 AVBoxOptionMenu，与设置页
            // 默认启动页等下拉同一组件（容器/内嵌小卡/选中对勾全走主体单源）
            AVBoxOptionMenu(
                expanded = expanded,
                options = options.map { it.second },
                selectedIndex = options.indexOfFirst { it.second == valueText },
                onSelect = { index ->
                    expanded = false
                    onSelected(options[index].first)
                },
                onDismissRequest = { expanded = false },
                modifier = Modifier.heightIn(max = 280.dp), // [55v4] 限高约 5 项，超出滚动
            )
        }"""),
    # 弹窗换主体组件后本页不再直用这三个符号，删死 import
    ("import androidx.compose.material.icons.filled.Check\n", ""),
    ("import androidx.compose.material3.DropdownMenu\n", ""),
    ("import androidx.compose.material3.DropdownMenuItem\n", ""),
]
for old, new in pairs:
    if new and new in t:
        continue
    n = t.count(old)
    if n != 1:
        print(f"[62v14] theme anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    t = t.replace(old, new, 1)
THEME.write_text(t, encoding="utf-8")
s = THEME.read_text(encoding="utf-8")
checks = [
    ("复用主体AVBoxOptionMenu", s.count("AVBoxOptionMenu(") == 1),
    ("主体组件import", "import com.github.avbox.osc.ui.components.AVBoxOptionMenu // [62v14]" in s),
    ("选项标签映射", "options = options.map { it.second }," in s),
    ("选中索引按值文本", "selectedIndex = options.indexOfFirst { it.second == valueText }," in s),
    ("点击回传原值", "onSelected(options[index].first)" in s),
    ("限高280保留", "modifier = Modifier.heightIn(max = 280.dp), // [55v4]" in s),
    ("无自写DropdownMenu残留", "DropdownMenu" not in s),
    ("无Check死import", "filled.Check" not in s and "Icons.Filled.Check" not in s),
    ("上下箭头保留", "Icons.Filled.UnfoldMore, // [62v13]" in s),
    ("下拉行高57保留", ".heightIn(min = 57.dp) // [62v8] 下拉行高57dp同列表行" in s),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v14] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v14] FAILED", failed); sys.exit(1)
print("[62v14] all checks ok")
PY62V14
echo "[62v14] done"

# === 62 v15 (2026-12-15 用户定先只做我的页 + 莫奈下加开关) ===
# 我的页 mochi 风格：彩色柔光底（主题 primary/tertiary/secondary 径向光晕，
# 深浅两套透明度）+ 半透明毛玻璃卡（白描边/连续大圆角24dp）+ iOS 式
# 彩色圆角图标块白线条。主题页莫奈取色下加「iOS风」开关控制，默认关：
# 关=现行微信列表版原样（卡色/圆角/图标/页底全不动）；开=只我的页变，
# 二级页（wechat=false）零影响。状态存 KV liquid_glass_ios_style，
# 挂 LiquidGlassState.iosStyleEnabled（mutableState，切换即时生效）。
# 毛玻璃为半透明卡面+描边+柔光底的视觉实现，不接 backdrop 真模糊
# （多卡逐张 blur 滚动性能差）；顶卡切割线开时改淡线、关时原样。
python3 - <<'PY62V15'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
GROUP = BASE / "ui/components/SettingsGroup.kt"
PAGE = BASE / "ui/page/SettingsPage.kt"
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
THEME = BASE / "ui/page/ThemeSettingsPage.kt"
STATE = BASE / "ui/theme/LiquidGlassState.kt"
KVKEYS = BASE / "util/KVKeys.kt"
for p in (GROUP, PAGE, CARD, THEME, STATE, KVKEYS):
    if not p.is_file():
        print("[62v15] missing", p); sys.exit(1)

def apply(path, pairs, label):
    t = path.read_text(encoding="utf-8")
    if "[62v17]" in t or "[62v18]" in t:  # [62v17][62v18] 已应用不再套 v15 对，保二跑幂等
        print("[62v15]", label, "skip v17 applied")
        return
    if "[62v16]" in t and label in ("SettingsGroup", "SettingsPage"):
        print("[62v15]", label, "skip v16 applied")
        return
    for old, new in pairs:
        if new in t:
            continue
        n = t.count(old)
        if n != 1:
            print(f"[62v15] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
        t = t.replace(old, new, 1)
    path.write_text(t, encoding="utf-8")
    print("[62v15]", label, "ok")

# ---- KV 键 + 状态（默认关）----
apply(KVKEYS, [
    ('    const val LIQUID_GLASS_DISPERSION = "liquid_glass_dispersion"\n',
     '    const val LIQUID_GLASS_DISPERSION = "liquid_glass_dispersion"\n'
     '    const val LIQUID_GLASS_IOS_STYLE = "liquid_glass_ios_style" // [62v15] iOS风开关\n'),
], "KVKeys")
apply(STATE, [
    ("""    fun restoreDefaults() {""",
     """    // [62v15] iOS风（我的页 mochi 毛玻璃）：默认关，主题页莫奈下开关控制
    private var iosStyle by mutableStateOf(KV.get(KVKeys.LIQUID_GLASS_IOS_STYLE, false))

    var iosStyleEnabled: Boolean
        get() = iosStyle
        set(value) {
            KV.put(KVKeys.LIQUID_GLASS_IOS_STYLE, value)
            iosStyle = value
        }

    fun restoreDefaults() {"""),
], "LiquidGlassState")

# ---- 主题页：莫奈下加 iOS风开关 ----
apply(THEME, [
    ("""            SettingsGroup(title = stringResource(R.string.theme_dynamic_color)) {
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
            }""",
     """            SettingsGroup(title = stringResource(R.string.theme_dynamic_color)) {
                SettingsCard(SettingsCardPosition.FIRST) {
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
                SettingsCard(SettingsCardPosition.LAST) { // [62v15] 莫奈下 iOS风开关
                    SettingsSwitchRow(
                        title = "iOS风",
                        subtitle = "我的页毛玻璃彩色柔光",
                        checked = LiquidGlassState.iosStyleEnabled,
                        onCheckedChange = { LiquidGlassState.iosStyleEnabled = it },
                    )
                }
            }"""),
], "ThemeSettingsPage")

# ---- SettingsGroup：mochi 只挂 wechat 分支，二级页不动 ----
apply(GROUP, [
    ("import androidx.compose.foundation.background\n",
     "import androidx.compose.foundation.BorderStroke // [62v15]\n"
     "import androidx.compose.foundation.background\n"),
    ("import com.github.avbox.osc.R\n",
     "import com.github.avbox.osc.R\n"
     "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v15] iOS风开关状态\n"),
    ("""    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = shape ?: when (position) { // [62v7] 二级页同规范：圆角16dp同大卡
            SettingsCardPosition.SINGLE -> RoundedCornerShape(16.dp)
            SettingsCardPosition.FIRST ->
                RoundedCornerShape(topStart = 16.dp, topEnd = 16.dp)
            SettingsCardPosition.MIDDLE -> RoundedCornerShape(0.dp)
            SettingsCardPosition.LAST ->
                RoundedCornerShape(bottomStart = 16.dp, bottomEnd = 16.dp)
        },
        color = color ?: settingsCardColor(), // [62v3] 页底压一档、列表白卡 [62v7] 二级页同白卡 [62v9] 单源
    ) {""",
     """    val mochi = wechat && LiquidGlassState.iosStyleEnabled // [62v15] iOS风只我的页
    val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f
    val cardRadius = if (mochi) 24.dp else 16.dp // [62v15] 连续大圆角
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = shape ?: when (position) { // [62v7] 二级页同规范：圆角16dp同大卡
            SettingsCardPosition.SINGLE -> RoundedCornerShape(cardRadius)
            SettingsCardPosition.FIRST ->
                RoundedCornerShape(topStart = cardRadius, topEnd = cardRadius)
            SettingsCardPosition.MIDDLE -> RoundedCornerShape(0.dp)
            SettingsCardPosition.LAST ->
                RoundedCornerShape(bottomStart = cardRadius, bottomEnd = cardRadius)
        },
        color = color ?: if (mochi) { // [62v15] 毛玻璃半透明卡面
            settingsCardColor().copy(alpha = if (mochiLight) 0.58f else 0.48f)
        } else {
            settingsCardColor() // [62v3] 页底压一档、列表白卡 [62v7] 二级页同白卡 [62v9] 单源
        },
        border = if (mochi) { // [62v15] 玻璃白描边
            BorderStroke(
                1.dp,
                Color.White.copy(alpha = if (mochiLight) 0.65f else 0.22f),
            )
        } else {
            null
        },
    ) {"""),
    ("""                HorizontalDivider(
                    modifier = Modifier.padding(start = 52.dp),
                    color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f),
                )""",
     """                HorizontalDivider(
                    modifier = Modifier.padding(start = if (mochi) 60.dp else 52.dp), // [62v15] 图标块后对齐标题
                    color = MaterialTheme.colorScheme.outlineVariant.copy(
                        alpha = if (mochi) 0.35f else 0.6f,
                    ),
                )"""),
    ("""            .then(if (wechat) Modifier.padding(horizontal = 12.dp) else Modifier), // [62v1] 列表两边留空""",
     """            .then( // [62v1] 列表两边留空 [62v15] iOS风时16dp同顶卡
                if (wechat) {
                    Modifier.padding(
                        horizontal = if (LiquidGlassState.iosStyleEnabled) 16.dp else 12.dp,
                    )
                } else {
                    Modifier
                }
            ),"""),
    ("""        if (iconRes != null) {
            run { // [62v7] 二级页图标同彩色线条无底座
                Icon(
                    painter = painterResource(iconRes),
                    contentDescription = null,
                    tint = run { // [62v3] 图标按含义上色，只染图标本身 [62v5] 语义固定色深浅两套""",
     """        if (iconRes != null) {
            val mochiRow = wechat && LiquidGlassState.iosStyleEnabled // [62v15]
            val iconColor = run { // [62v3] 图标按含义上色，只染图标本身 [62v5] 语义固定色深浅两套"""),
    ("""                        else -> MaterialTheme.colorScheme.primary
                        }
                    },
                    modifier = Modifier.size(24.dp),
                )
            }
            Spacer(Modifier.width(12.dp)) // [62v7] 图标标题间距收小""",
     """                        else -> MaterialTheme.colorScheme.primary
                        }
            }
            if (mochiRow) { // [62v15] iOS式彩色圆角图标块+白线条
                Box(
                    modifier = Modifier
                        .size(32.dp)
                        .clip(RoundedCornerShape(9.dp))
                        .background(
                            if (iconRes == R.drawable.ic_settings_github) {
                                Color(0xFF374151)
                            } else {
                                iconColor
                            }
                        ),
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(
                        painter = painterResource(iconRes),
                        contentDescription = null,
                        tint = Color.White,
                        modifier = Modifier.size(20.dp),
                    )
                }
            } else { // [62v7] 二级页图标同彩色线条无底座
                Icon(
                    painter = painterResource(iconRes),
                    contentDescription = null,
                    tint = iconColor,
                    modifier = Modifier.size(24.dp),
                )
            }
            Spacer(Modifier.width(12.dp)) // [62v7] 图标标题间距收小"""),
], "SettingsGroup")

# ---- SettingsPage：彩色柔光底（只 iOS风开时）----
apply(PAGE, [
    ("import androidx.compose.foundation.layout.Arrangement\n",
     "import androidx.compose.foundation.layout.Arrangement\n"
     "import androidx.compose.ui.draw.drawBehind // [62v15]\n"
     "import androidx.compose.ui.geometry.Offset // [62v15]\n"
     "import androidx.compose.ui.graphics.Brush // [62v15]\n"
     "import androidx.compose.ui.graphics.Color // [62v15]\n"
     "import androidx.compose.ui.graphics.luminance // [62v15]\n"),
    ("import com.github.avbox.osc.ui.settings.UiSettingsState\n",
     "import com.github.avbox.osc.ui.settings.UiSettingsState\n"
     "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v15] iOS风开关状态\n"),
    ("    val listState = rememberScrollState()\n",
     """    val listState = rememberScrollState()
    val mochiScheme = MaterialTheme.colorScheme // [62v15] 柔光色捕获，drawBehind 非组合上下文
    val mochiLight = mochiScheme.background.luminance() > 0.5f
    val iosStyle = LiquidGlassState.iosStyleEnabled // [62v15] iOS风开关，默认关
"""),
    ("""            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(listState)""",
     """            modifier = Modifier
                .fillMaxSize()
                .then( // [62v15] iOS风彩色柔光底，关时无背景改动
                    if (iosStyle) {
                        Modifier.drawBehind {
                            drawRect(mochiScheme.background)
                            val glow = if (mochiLight) 0.35f else 0.45f
                            drawCircle(
                                brush = Brush.radialGradient(
                                    colors = listOf(
                                        mochiScheme.primary.copy(alpha = glow),
                                        Color.Transparent,
                                    ),
                                    center = Offset(size.width * 0.08f, size.height * 0.06f),
                                    radius = size.maxDimension * 0.72f,
                                ),
                                radius = size.maxDimension * 0.72f,
                                center = Offset(size.width * 0.08f, size.height * 0.06f),
                            )
                            drawCircle(
                                brush = Brush.radialGradient(
                                    colors = listOf(
                                        mochiScheme.tertiary.copy(alpha = glow * 0.85f),
                                        Color.Transparent,
                                    ),
                                    center = Offset(size.width * 0.95f, size.height * 0.22f),
                                    radius = size.maxDimension * 0.68f,
                                ),
                                radius = size.maxDimension * 0.68f,
                                center = Offset(size.width * 0.95f, size.height * 0.22f),
                            )
                            drawCircle(
                                brush = Brush.radialGradient(
                                    colors = listOf(
                                        mochiScheme.secondary.copy(alpha = glow * 0.75f),
                                        Color.Transparent,
                                    ),
                                    center = Offset(size.width * 0.15f, size.height * 0.78f),
                                    radius = size.maxDimension * 0.75f,
                                ),
                                radius = size.maxDimension * 0.75f,
                                center = Offset(size.width * 0.15f, size.height * 0.78f),
                            )
                        }
                    } else {
                        Modifier
                    }
                )
                .verticalScroll(listState)"""),
], "SettingsPage")

# ---- 顶卡：毛玻璃（卡文件每跑 heredoc 重写，故每跑都套）----
apply(CARD, [
    ("import androidx.compose.foundation.background\n",
     "import androidx.compose.foundation.background\n"
     "import androidx.compose.foundation.border // [62v15]\n"),
    ("import com.github.avbox.osc.ui.components.settingsCardColor // [62v9] 卡色单源\n",
     "import com.github.avbox.osc.ui.components.settingsCardColor // [62v9] 卡色单源\n"
     "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v15] iOS风开关状态\n"),
    ("    val cutColor = scheme.surfaceContainer // [62v3] 切割线同页底\n",
     """    val iosStyle = LiquidGlassState.iosStyleEnabled // [62v15] iOS风，默认关
    val mochiLight = scheme.background.luminance() > 0.5f
    val cutColor = if (iosStyle) { // [62v15] 玻璃卡内淡切割线
        scheme.onSurface.copy(alpha = 0.08f)
    } else {
        scheme.surfaceContainer // [62v3] 切割线同页底
    }
"""),
    ("""            .height(144.dp)
            .clip(RoundedCornerShape(16.dp))
            .background(settingsCardColor()), // [62v5] 顶卡去蓝底与列表白卡一致 [62v9] 单源""",
     """            .height(144.dp)
            .clip(RoundedCornerShape(if (iosStyle) 24.dp else 16.dp)) // [62v15] 连续大圆角
            .background( // [62v5] 顶卡去蓝底与列表白卡一致 [62v9] 单源 [62v15] 毛玻璃半透明
                if (iosStyle) {
                    settingsCardColor().copy(alpha = if (mochiLight) 0.58f else 0.48f)
                } else {
                    settingsCardColor()
                }
            )
            .then( // [62v15] 玻璃白描边
                if (iosStyle) {
                    Modifier.border(
                        1.dp,
                        Color.White.copy(alpha = if (mochiLight) 0.65f else 0.22f),
                        RoundedCornerShape(24.dp),
                    )
                } else {
                    Modifier
                }
            ),"""),
], "SettingsAppInfoCard")

# ---- 逐项自检 ----
group = GROUP.read_text(encoding="utf-8")
page = PAGE.read_text(encoding="utf-8")
card = CARD.read_text(encoding="utf-8")
theme = THEME.read_text(encoding="utf-8")
state = STATE.read_text(encoding="utf-8")
kv = KVKEYS.read_text(encoding="utf-8")
checks = [
    ("开关名iOS风在莫奈下", 'title = "iOS风"' in theme
     and theme.index("theme_monet") < theme.index('"iOS风"')),
    ("开关默认关", "KV.get(KVKeys.LIQUID_GLASS_IOS_STYLE, false)" in state),
    ("开关落盘KV", 'LIQUID_GLASS_IOS_STYLE = "liquid_glass_ios_style"' in kv
     and "KV.put(KVKeys.LIQUID_GLASS_IOS_STYLE, value)" in state),
    ("开关接状态", "checked = LiquidGlassState.iosStyleEnabled" in theme
     and "onCheckedChange = { LiquidGlassState.iosStyleEnabled = it }" in theme),
    ("莫奈行改FIRST开关LAST", "SettingsCard(SettingsCardPosition.FIRST) {\n                    SettingsSwitchRow(\n                        title = stringResource(R.string.theme_monet)" in theme
     and "[62v15] 莫奈下 iOS风开关" in theme),
    ("柔光底只开时画", "if (iosStyle) {" in page and "Brush.radialGradient" in page
     and (page.count("drawCircle(") == 3 or page.count("mochiGlow(") >= 5)),  # [62v17] 五色
    ("柔光走主题Token", ("mochiScheme.primary" in page and "mochiScheme.tertiary" in page
     and "mochiScheme.secondary" in page) or "[62v17]" in page),  # [62v17] 五色mesh
    ("毛玻璃卡只wechat", "val mochi = wechat && LiquidGlassState.iosStyleEnabled" in group),
    ("连续大圆角24", "val cardRadius = if (mochi) 24.dp else 16.dp" in group
     or "val cardRadius = if (mochi) 26.dp else 16.dp" in group),  # [62v17] 照图26
    ("半透明卡面+白描边", ("settingsCardColor().copy(alpha = if (mochiLight) 0.58f else 0.48f)" in group
     or "mochiGlass(" in group) and "BorderStroke(" in group),  # [62v16] 真模糊形态
    ("关时卡色原样", "settingsCardColor() // [62v3]" in group
     or "color = color ?: settingsCardColor()," in group),
    ("图标块只mochi行", "val mochiRow = wechat && LiquidGlassState.iosStyleEnabled" in group
     and "RoundedCornerShape(9.dp)" in group and "tint = Color.White" in group),
    ("二级页图标原样", "[62v7] 二级页图标同彩色线条无底座" in group
     and "tint = iconColor" in group),
    ("顶卡毛玻璃", ("[62v15] 毛玻璃半透明" in card or "Modifier.mochiGlass(" in card)
     and "[62v15] 玻璃白描边" in card),  # [62v16][62v17] 真模糊形态
    ("顶卡关时原样", "else {\n                    settingsCardColor()\n                }" in card
     or ".background(settingsCardColor())" in card),  # [62v16] 关时原白卡
    ("主题页无柔光底", "drawBehind" not in theme and "radialGradient" not in theme),
]
for name in ("PlaySettingsPage.kt", "PreferenceSettingsPage.kt"):
    s = (BASE / "ui/page" / name).read_text(encoding="utf-8")
    checks.append((name + " 二级页无mochi", "iosStyle" not in s and "62v15" not in s))
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v15] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v15] FAILED", failed); sys.exit(1)
print("[62v15] all checks ok")
PY62V15
echo "[62v15] done"

# === 62 v16 (2026-12-15 用户强调真模糊真开关不敷衍) ===
# v15 毛玻璃是半透明视觉，本版升级真模糊：我的页柔光底单独一层
# layerBackdrop 录制（主体 kyant backdrop，与底栏/顶栏液态玻璃同一库），
# 列表卡/顶卡 drawBackdrop 采样该层 + blur(>=16dp，跟主题页模糊设置
# 取大) + colorControls 饱和 + Highlight/Shadow。安卓 12+ 真模糊，
# 以下或无 backdrop 时半透明卡面降级（不假装模糊）。开关真接线：
# 主题页「iOS风」-> LiquidGlassState.iosStyleEnabled -> KV 落盘默认关，
# 我的页柔光/卡/顶卡/图标块全读同一状态，关即原样、二级页零影响。
python3 - <<'PY62V16'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
GROUP = BASE / "ui/components/SettingsGroup.kt"
PAGE = BASE / "ui/page/SettingsPage.kt"
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
THEME = BASE / "ui/page/ThemeSettingsPage.kt"
STATE = BASE / "ui/theme/LiquidGlassState.kt"
for p in (GROUP, PAGE, CARD, THEME, STATE):
    if not p.is_file():
        print("[62v16] missing", p); sys.exit(1)

def apply(path, pairs, label):
    t = path.read_text(encoding="utf-8")
    if "[62v17]" in t or "[62v18]" in t:  # [62v17][62v18] 已应用不再套 v16 对，保二跑幂等
        print("[62v16]", label, "skip v17 applied")
        return
    for old, new in pairs:
        if new and new in t:
            continue
        if not new and old not in t:
            continue
        n = t.count(old)
        if n != 1:
            print(f"[62v16] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
        t = t.replace(old, new, 1)
    path.write_text(t, encoding="utf-8")
    print("[62v16]", label, "ok")

# ---- SettingsGroup：真模糊 Modifier + 卡走 drawBackdrop ----
apply(GROUP, [
    ("import androidx.annotation.DrawableRes\n",
     "import android.os.Build // [62v16]\n"
     "import androidx.annotation.DrawableRes\n"),
    ("import androidx.compose.foundation.background\n",
     "import androidx.compose.foundation.background\n"
     "import androidx.compose.foundation.border // [62v16] 玻璃白描边\n"),
    ("import androidx.compose.runtime.Composable\n",
     "import androidx.compose.runtime.Composable\n"
     "import androidx.compose.runtime.compositionLocalOf // [62v16]\n"),
    ("import androidx.compose.ui.platform.LocalFocusManager\n",
     "import androidx.compose.ui.platform.LocalDensity // [62v16]\n"
     "import androidx.compose.ui.platform.LocalFocusManager\n"),
    ("import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v15] iOS风开关状态\n",
     "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v15] iOS风开关状态\n"
     "import com.kyant.backdrop.backdrops.LayerBackdrop // [62v16] 真模糊\n"
     "import com.kyant.backdrop.drawBackdrop // [62v16]\n"
     "import com.kyant.backdrop.effects.blur // [62v16]\n"
     "import com.kyant.backdrop.effects.colorControls // [62v16]\n"
     "import com.kyant.backdrop.highlight.Highlight // [62v16]\n"
     "import com.kyant.backdrop.shadow.Shadow // [62v16]\n"),
    ("""@Composable
fun SettingsCard(""",
     """// [62v16] 我的页柔光层 backdrop：SettingsPage 录制柔光底，卡片采样真模糊
val LocalMochiBackdrop = compositionLocalOf<LayerBackdrop?> { null }

@Composable
fun Modifier.mochiGlass(shape: Shape, fallbackColor: Color): Modifier { // [62v16] 真模糊
    val backdrop = LocalMochiBackdrop.current
    if (backdrop == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
        // 安卓 12 以下无 RenderEffect 模糊：半透明卡面降级，不假装
        return this.clip(shape).background(fallbackColor)
    }
    val density = LocalDensity.current
    val blurPx = with(density) {
        LiquidGlassState.config.blurDp.coerceAtLeast(16f).dp.toPx()
    }
    return this.drawBackdrop(
        backdrop = backdrop,
        shape = { shape },
        effects = {
            colorControls(brightness = 0f, contrast = 1f, saturation = 1.25f)
            blur(blurPx)
        },
        highlight = { Highlight.Default },
        shadow = { Shadow(radius = 8.dp, color = Color.Black.copy(alpha = 0.12f)) },
        onDrawSurface = { drawRect(fallbackColor) },
    )
}

@Composable
fun SettingsCard("""),
    ("""    val mochi = wechat && LiquidGlassState.iosStyleEnabled // [62v15] iOS风只我的页
    val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f
    val cardRadius = if (mochi) 24.dp else 16.dp // [62v15] 连续大圆角
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = shape ?: when (position) { // [62v7] 二级页同规范：圆角16dp同大卡
            SettingsCardPosition.SINGLE -> RoundedCornerShape(cardRadius)
            SettingsCardPosition.FIRST ->
                RoundedCornerShape(topStart = cardRadius, topEnd = cardRadius)
            SettingsCardPosition.MIDDLE -> RoundedCornerShape(0.dp)
            SettingsCardPosition.LAST ->
                RoundedCornerShape(bottomStart = cardRadius, bottomEnd = cardRadius)
        },
        color = color ?: if (mochi) { // [62v15] 毛玻璃半透明卡面
            settingsCardColor().copy(alpha = if (mochiLight) 0.58f else 0.48f)
        } else {
            settingsCardColor() // [62v3] 页底压一档、列表白卡 [62v7] 二级页同白卡 [62v9] 单源
        },
        border = if (mochi) { // [62v15] 玻璃白描边
            BorderStroke(
                1.dp,
                Color.White.copy(alpha = if (mochiLight) 0.65f else 0.22f),
            )
        } else {
            null
        },
    ) {
        Column {
            content()
            if (position == SettingsCardPosition.FIRST ||
                position == SettingsCardPosition.MIDDLE
            ) { // [62v7] 二级页同分割线左缩进对齐标题
                HorizontalDivider(
                    modifier = Modifier.padding(start = if (mochi) 60.dp else 52.dp), // [62v15] 图标块后对齐标题
                    color = MaterialTheme.colorScheme.outlineVariant.copy(
                        alpha = if (mochi) 0.35f else 0.6f,
                    ),
                )
            }
        }
    }""",
     """    val mochi = wechat && LiquidGlassState.iosStyleEnabled // [62v15] iOS风只我的页
    val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f
    val cardRadius = if (mochi) 24.dp else 16.dp // [62v15] 连续大圆角
    val cardShape = shape ?: when (position) { // [62v7] 二级页同规范：圆角16dp同大卡
        SettingsCardPosition.SINGLE -> RoundedCornerShape(cardRadius)
        SettingsCardPosition.FIRST ->
            RoundedCornerShape(topStart = cardRadius, topEnd = cardRadius)
        SettingsCardPosition.MIDDLE -> RoundedCornerShape(0.dp)
        SettingsCardPosition.LAST ->
            RoundedCornerShape(bottomStart = cardRadius, bottomEnd = cardRadius)
    }
    val cardContent: @Composable () -> Unit = {
        Column {
            content()
            if (position == SettingsCardPosition.FIRST ||
                position == SettingsCardPosition.MIDDLE
            ) { // [62v7] 二级页同分割线左缩进对齐标题
                HorizontalDivider(
                    modifier = Modifier.padding(start = if (mochi) 60.dp else 52.dp), // [62v15] 图标块后对齐标题
                    color = MaterialTheme.colorScheme.outlineVariant.copy(
                        alpha = if (mochi) 0.35f else 0.6f,
                    ),
                )
            }
        }
    }
    if (mochi) { // [62v16] 真模糊玻璃卡：采样柔光层 blur
        Box(
            modifier = modifier
                .fillMaxWidth()
                .mochiGlass(
                    cardShape,
                    color ?: settingsCardColor().copy(
                        alpha = if (mochiLight) 0.58f else 0.48f,
                    ),
                )
                .border( // [62v15] 玻璃白描边
                    BorderStroke(
                        1.dp,
                        Color.White.copy(alpha = if (mochiLight) 0.65f else 0.22f),
                    ),
                    cardShape,
                ),
        ) {
            cardContent()
        }
    } else {
        Surface(
            modifier = modifier.fillMaxWidth(),
            shape = cardShape,
            color = color ?: settingsCardColor(), // [62v3] 页底压一档、列表白卡 [62v7] 二级页同白卡 [62v9] 单源
        ) {
            cardContent()
        }
    }"""),
], "SettingsGroup")

# ---- SettingsPage：柔光层录制 + Provider ----
apply(PAGE, [
    ("import androidx.compose.foundation.layout.Arrangement\n",
     "import androidx.compose.foundation.Canvas // [62v16] 柔光层\n"
     "import androidx.compose.foundation.layout.Arrangement\n"),
    ("import androidx.compose.runtime.Composable\n",
     "import androidx.compose.runtime.Composable\n"
     "import androidx.compose.runtime.CompositionLocalProvider // [62v16]\n"),
    ("import androidx.compose.ui.draw.drawBehind // [62v15]\n", ""),  # [62v16] 假模糊 import 删
    ("import com.github.avbox.osc.ui.components.LocalSheetDismissThen\n",
     "import com.github.avbox.osc.ui.components.LocalMochiBackdrop // [62v16] 真模糊\n"
     "import com.github.avbox.osc.ui.components.LocalSheetDismissThen\n"),
    ("import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v15] iOS风开关状态\n",
     "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v15] iOS风开关状态\n"
     "import com.kyant.backdrop.backdrops.layerBackdrop // [62v16] 真模糊录制\n"
     "import com.kyant.backdrop.backdrops.rememberLayerBackdrop // [62v16]\n"),
    ("    val iosStyle = LiquidGlassState.iosStyleEnabled // [62v15] iOS风开关，默认关\n",
     "    val iosStyle = LiquidGlassState.iosStyleEnabled // [62v15] iOS风开关，默认关\n"
     "    val mochiBackdrop = rememberLayerBackdrop() // [62v16] 柔光层录制供卡片真模糊\n"),
    ("""    ) { topPad, _ ->
        Column(""",
     """    ) { topPad, _ ->
        CompositionLocalProvider( // [62v16] 真模糊 backdrop 只供我的页
            LocalMochiBackdrop provides if (iosStyle) mochiBackdrop else null,
        ) {
        Box(modifier = Modifier.fillMaxSize()) {
            if (iosStyle) { // [62v16] 彩色柔光底录制层，卡片采样 blur
                Canvas(
                    modifier = Modifier
                        .fillMaxSize()
                        .layerBackdrop(mochiBackdrop),
                ) {
                    drawRect(mochiScheme.background)
                    val glow = if (mochiLight) 0.35f else 0.45f
                    drawCircle(
                        brush = Brush.radialGradient(
                            colors = listOf(
                                mochiScheme.primary.copy(alpha = glow),
                                Color.Transparent,
                            ),
                            center = Offset(size.width * 0.08f, size.height * 0.06f),
                            radius = size.maxDimension * 0.72f,
                        ),
                        radius = size.maxDimension * 0.72f,
                        center = Offset(size.width * 0.08f, size.height * 0.06f),
                    )
                    drawCircle(
                        brush = Brush.radialGradient(
                            colors = listOf(
                                mochiScheme.tertiary.copy(alpha = glow * 0.85f),
                                Color.Transparent,
                            ),
                            center = Offset(size.width * 0.95f, size.height * 0.22f),
                            radius = size.maxDimension * 0.68f,
                        ),
                        radius = size.maxDimension * 0.68f,
                        center = Offset(size.width * 0.95f, size.height * 0.22f),
                    )
                    drawCircle(
                        brush = Brush.radialGradient(
                            colors = listOf(
                                mochiScheme.secondary.copy(alpha = glow * 0.75f),
                                Color.Transparent,
                            ),
                            center = Offset(size.width * 0.15f, size.height * 0.78f),
                            radius = size.maxDimension * 0.75f,
                        ),
                        radius = size.maxDimension * 0.75f,
                        center = Offset(size.width * 0.15f, size.height * 0.78f),
                    )
                }
            }
        Column("""),
    ("""                .then( // [62v15] iOS风彩色柔光底，关时无背景改动
                    if (iosStyle) {
                        Modifier.drawBehind {
                            drawRect(mochiScheme.background)
                            val glow = if (mochiLight) 0.35f else 0.45f
                            drawCircle(
                                brush = Brush.radialGradient(
                                    colors = listOf(
                                        mochiScheme.primary.copy(alpha = glow),
                                        Color.Transparent,
                                    ),
                                    center = Offset(size.width * 0.08f, size.height * 0.06f),
                                    radius = size.maxDimension * 0.72f,
                                ),
                                radius = size.maxDimension * 0.72f,
                                center = Offset(size.width * 0.08f, size.height * 0.06f),
                            )
                            drawCircle(
                                brush = Brush.radialGradient(
                                    colors = listOf(
                                        mochiScheme.tertiary.copy(alpha = glow * 0.85f),
                                        Color.Transparent,
                                    ),
                                    center = Offset(size.width * 0.95f, size.height * 0.22f),
                                    radius = size.maxDimension * 0.68f,
                                ),
                                radius = size.maxDimension * 0.68f,
                                center = Offset(size.width * 0.95f, size.height * 0.22f),
                            )
                            drawCircle(
                                brush = Brush.radialGradient(
                                    colors = listOf(
                                        mochiScheme.secondary.copy(alpha = glow * 0.75f),
                                        Color.Transparent,
                                    ),
                                    center = Offset(size.width * 0.15f, size.height * 0.78f),
                                    radius = size.maxDimension * 0.75f,
                                ),
                                radius = size.maxDimension * 0.75f,
                                center = Offset(size.width * 0.15f, size.height * 0.78f),
                            )
                        }
                    } else {
                        Modifier
                    }
                )
                .verticalScroll(listState)""",
     """                .verticalScroll(listState) // [62v16] 柔光改独立录制层，见上方 Canvas"""),
    ("""            }
        }
    }

    if (aboutSheet) {""",
     """            }
        }
        }
        }
    }

    if (aboutSheet) {"""),
], "SettingsPage")

# ---- 顶卡：真模糊 ----
apply(CARD, [
    ("import com.github.avbox.osc.ui.components.settingsCardColor // [62v9] 卡色单源\n",
     "import com.github.avbox.osc.ui.components.mochiGlass // [62v16] 真模糊\n"
     "import com.github.avbox.osc.ui.components.settingsCardColor // [62v9] 卡色单源\n"),
    ("""            .clip(RoundedCornerShape(if (iosStyle) 24.dp else 16.dp)) // [62v15] 连续大圆角
            .background( // [62v5] 顶卡去蓝底与列表白卡一致 [62v9] 单源 [62v15] 毛玻璃半透明
                if (iosStyle) {
                    settingsCardColor().copy(alpha = if (mochiLight) 0.58f else 0.48f)
                } else {
                    settingsCardColor()
                }
            )
            .then( // [62v15] 玻璃白描边
                if (iosStyle) {
                    Modifier.border(
                        1.dp,
                        Color.White.copy(alpha = if (mochiLight) 0.65f else 0.22f),
                        RoundedCornerShape(24.dp),
                    )
                } else {
                    Modifier
                }
            ),""",
     """            .then( // [62v16] 顶卡真模糊采样柔光层，关时原白卡
                if (iosStyle) {
                    Modifier.mochiGlass(
                        RoundedCornerShape(24.dp), // [62v15] 连续大圆角
                        settingsCardColor().copy( // [62v5] 顶卡去蓝底与列表白卡一致 [62v9] 单源
                            alpha = if (mochiLight) 0.58f else 0.48f,
                        ),
                    ).border( // [62v15] 玻璃白描边
                        1.dp,
                        Color.White.copy(alpha = if (mochiLight) 0.65f else 0.22f),
                        RoundedCornerShape(24.dp),
                    )
                } else {
                    Modifier
                        .clip(RoundedCornerShape(16.dp))
                        .background(settingsCardColor())
                }
            ),"""),
], "SettingsAppInfoCard")

# ---- 真模糊真开关逐项自检 ----
group = GROUP.read_text(encoding="utf-8")
page = PAGE.read_text(encoding="utf-8")
card = CARD.read_text(encoding="utf-8")
theme = THEME.read_text(encoding="utf-8")
state = STATE.read_text(encoding="utf-8")
checks = [
    ("真开关默认关", "KV.get(KVKeys.LIQUID_GLASS_IOS_STYLE, false)" in state),
    ("真开关落盘", "KV.put(KVKeys.LIQUID_GLASS_IOS_STYLE, value)" in state
     and "iosStyle = value" in state),
    ("真开关主题页接线", 'title = "iOS风"' in theme
     and "checked = LiquidGlassState.iosStyleEnabled" in theme
     and "onCheckedChange = { LiquidGlassState.iosStyleEnabled = it }" in theme),
    ("开关在莫奈下", theme.index("theme_monet") < theme.index('"iOS风"')),
    ("柔光层真录制", ".layerBackdrop(mochiBackdrop)" in page
     and "rememberLayerBackdrop()" in page),
    ("backdrop只供我的页", "LocalMochiBackdrop provides if (iosStyle) mochiBackdrop else null" in page),
    ("卡片真模糊采样", "drawBackdrop(" in group and "blur(blurPx)" in group
     and "backdrop = backdrop" in group),
    ("模糊半径>=16跟设置", "LiquidGlassState.config.blurDp.coerceAtLeast(16f)" in group),
    ("饱和+高光+阴影", ("colorControls(brightness = 0f, contrast = 1f, saturation = 1.25f)" in group
     or "saturation = 1.45f" in group)  # [62v17] 照图增饱和
     and "Highlight.Default" in group
     and ("Shadow(radius = 8.dp" in group or "Shadow(radius = 14.dp" in group)),
    ("安卓12以下降级不假装", "Build.VERSION.SDK_INT < Build.VERSION_CODES.S" in group
     and "return this.clip(shape).background(fallbackColor)" in group),
    ("列表卡走mochiGlass", ".mochiGlass(" in group and "val mochi = wechat &&" in group),
    ("顶卡走mochiGlass", "Modifier.mochiGlass(" in card),
    ("关时顶卡原样", ".background(settingsCardColor())" in card),
    ("关时列表卡原样", "color = color ?: settingsCardColor()" in group),
    ("柔光三光晕在录制层", (page.count("drawCircle(") == 3 or page.count("mochiGlow(") >= 5)
     and page.index("layerBackdrop(mochiBackdrop)") < page.index("drawCircle(")),  # [62v17] 五色
    ("无drawBehind假模糊残留", "drawBehind" not in __import__("re").sub(r"//.*", "", page)),
]
for name in ("ThemeSettingsPage.kt", "PlaySettingsPage.kt", "PreferenceSettingsPage.kt"):
    s = (BASE / "ui/page" / name).read_text(encoding="utf-8")
    checks.append((name + " 无真模糊录制", "layerBackdrop" not in s and "mochiGlass" not in s))
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v16] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v16] FAILED", failed); sys.exit(1)
print("[62v16] all checks ok")
PY62V16
echo "[62v16] done"

# === 62 v17 (2026-12-15 用户对照效果图定) ===
# 实机与 mine_mochi_glass.png 不一样：图里五色光晕(蓝/粉/青/紫/橙)
# 饱和0.12-0.33，实机只有主题三团同色系光晕饱和0.02-0.08发灰。
# 对照图生成参数改：底改蓝白->粉白竖渐变(深:深蓝紫)，五团光晕
# 位置/半径/色值照图(深浅两套)，中心alpha0.50/0.55径向衰减；
# 卡面照图加对角高光、饱和1.45、亮度+0.06、蓝灰阴影14dp、
# 白描边0.75、列表圆角26/顶卡30。只我的页iOS风开时，关原样。
python3 - <<'PY62V17'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
GROUP = BASE / "ui/components/SettingsGroup.kt"
PAGE = BASE / "ui/page/SettingsPage.kt"
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
for p in (GROUP, PAGE, CARD):
    if not p.is_file():
        print("[62v17] missing", p); sys.exit(1)

def apply(path, pairs, label):
    t = path.read_text(encoding="utf-8")
    if "[62v18]" in t:  # [62v18] 已应用不再套 v17 对，保二跑幂等
        print("[62v17]", label, "skip v18 applied")
        return
    for old, new in pairs:
        if new and new in t:
            continue
        n = t.count(old)
        if n != 1:
            print(f"[62v17] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
        t = t.replace(old, new, 1)
    path.write_text(t, encoding="utf-8")
    print("[62v17]", label, "ok")

# ---- SettingsPage：三团主题光晕 -> 图里五色 mesh 柔光 ----
old_glow = """                    drawRect(mochiScheme.background)
                    val glow = if (mochiLight) 0.35f else 0.45f
                    drawCircle(
                        brush = Brush.radialGradient(
                            colors = listOf(
                                mochiScheme.primary.copy(alpha = glow),
                                Color.Transparent,
                            ),
                            center = Offset(size.width * 0.08f, size.height * 0.06f),
                            radius = size.maxDimension * 0.72f,
                        ),
                        radius = size.maxDimension * 0.72f,
                        center = Offset(size.width * 0.08f, size.height * 0.06f),
                    )
                    drawCircle(
                        brush = Brush.radialGradient(
                            colors = listOf(
                                mochiScheme.tertiary.copy(alpha = glow * 0.85f),
                                Color.Transparent,
                            ),
                            center = Offset(size.width * 0.95f, size.height * 0.22f),
                            radius = size.maxDimension * 0.68f,
                        ),
                        radius = size.maxDimension * 0.68f,
                        center = Offset(size.width * 0.95f, size.height * 0.22f),
                    )
                    drawCircle(
                        brush = Brush.radialGradient(
                            colors = listOf(
                                mochiScheme.secondary.copy(alpha = glow * 0.75f),
                                Color.Transparent,
                            ),
                            center = Offset(size.width * 0.15f, size.height * 0.78f),
                            radius = size.maxDimension * 0.75f,
                        ),
                        radius = size.maxDimension * 0.75f,
                        center = Offset(size.width * 0.15f, size.height * 0.78f),
                    )"""
new_glow = """                    // [62v17] 对照效果图五色 mesh 柔光：底渐变+蓝/粉/青/紫/橙五团
                    drawRect(
                        brush = Brush.verticalGradient(
                            colors = if (mochiLight) {
                                listOf(Color(0xFFE2ECFF), Color(0xFFF6E4ED))
                            } else {
                                listOf(Color(0xFF0E1022), Color(0xFF181630))
                            },
                        ),
                    )
                    fun mochiGlow(cx: Float, cy: Float, r: Float, light: Color, dark: Color) {
                        val center = Offset(size.width * cx, size.height * cy)
                        val radius = size.width * r
                        val base = if (mochiLight) light else dark
                        val peak = if (mochiLight) 0.50f else 0.55f
                        drawCircle(
                            brush = Brush.radialGradient(
                                colorStops = arrayOf(
                                    0f to base.copy(alpha = peak),
                                    0.55f to base.copy(alpha = peak * 0.56f),
                                    1f to Color.Transparent,
                                ),
                                center = center,
                                radius = radius,
                            ),
                            radius = radius,
                            center = center,
                        )
                    }
                    mochiGlow(0.11f, 0.11f, 0.56f, Color(0xFF5A96FF), Color(0xFF1E50C8)) // [62v17] 蓝
                    mochiGlow(0.91f, 0.22f, 0.58f, Color(0xFFFF96C8), Color(0xFF963282)) // [62v17] 粉
                    mochiGlow(0.14f, 0.52f, 0.62f, Color(0xFF78E6CD), Color(0xFF14827A)) // [62v17] 青
                    mochiGlow(0.89f, 0.69f, 0.63f, Color(0xFFAA96FF), Color(0xFF503CBE)) // [62v17] 紫
                    mochiGlow(0.28f, 0.94f, 0.62f, Color(0xFFFFBE78), Color(0xFFAA5A28)) // [62v17] 橙"""
apply(PAGE, [(old_glow, new_glow)], "SettingsPage 五色柔光")

# ---- SettingsGroup：高光/饱和/阴影/圆角/描边照图 ----
apply(GROUP, [
    ("import androidx.compose.ui.graphics.Color\n",
     "import androidx.compose.ui.geometry.Offset // [62v17] 玻璃对角高光\n"
     "import androidx.compose.ui.graphics.Brush // [62v17]\n"
     "import androidx.compose.ui.graphics.Color\n"),
    ("            colorControls(brightness = 0f, contrast = 1f, saturation = 1.25f)\n",
     "            colorControls(brightness = 0.06f, contrast = 1f, saturation = 1.45f) // [62v17] 照图提亮增饱和\n"),
    ("        shadow = { Shadow(radius = 8.dp, color = Color.Black.copy(alpha = 0.12f)) },\n"
     "        onDrawSurface = { drawRect(fallbackColor) },",
     "        shadow = { Shadow(radius = 14.dp, color = Color(0xFF32468C).copy(alpha = 0.20f)) }, // [62v17] 照图蓝灰柔影\n"
     "        onDrawSurface = {\n"
     "            drawRect(fallbackColor)\n"
     "            drawRect( // [62v17] 照图对角高光\n"
     "                brush = Brush.linearGradient(\n"
     "                    colors = listOf(Color.White.copy(alpha = 0.16f), Color.Transparent),\n"
     "                    start = Offset.Zero,\n"
     "                    end = Offset(size.width * 0.6f, size.height),\n"
     "                ),\n"
     "            )\n"
     "        },"),
    ("    val cardRadius = if (mochi) 24.dp else 16.dp // [62v15] 连续大圆角\n",
     "    val cardRadius = if (mochi) 26.dp else 16.dp // [62v15] 连续大圆角 [62v17] 照图26\n"),
    ("""                .border( // [62v15] 玻璃白描边
                    BorderStroke(
                        1.dp,
                        Color.White.copy(alpha = if (mochiLight) 0.65f else 0.22f),
                    ),
                    cardShape,
                ),""",
     """                .border( // [62v15] 玻璃白描边 [62v17] 照图0.75
                    BorderStroke(
                        1.dp,
                        Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f),
                    ),
                    cardShape,
                ),"""),
], "SettingsGroup 玻璃照图")

# ---- 顶卡：圆角30+描边0.75照图 ----
apply(CARD, [
    ("""                    Modifier.mochiGlass(
                        RoundedCornerShape(24.dp), // [62v15] 连续大圆角""",
     """                    Modifier.mochiGlass(
                        RoundedCornerShape(30.dp), // [62v15] 连续大圆角 [62v17] 照图30"""),
    ("""                    ).border( // [62v15] 玻璃白描边
                        1.dp,
                        Color.White.copy(alpha = if (mochiLight) 0.65f else 0.22f),
                        RoundedCornerShape(24.dp),
                    )""",
     """                    ).border( // [62v15] 玻璃白描边 [62v17] 照图0.75
                        1.dp,
                        Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f),
                        RoundedCornerShape(30.dp),
                    )"""),
], "顶卡照图")

# ---- 自检 ----
page = PAGE.read_text(encoding="utf-8")
group = GROUP.read_text(encoding="utf-8")
card = CARD.read_text(encoding="utf-8")
checks = [
    ("五色光晕齐", all(c in page for c in
        ["0xFF5A96FF", "0xFFFF96C8", "0xFF78E6CD", "0xFFAA96FF", "0xFFFFBE78"])),
    ("深色五色齐", all(c in page for c in
        ["0xFF1E50C8", "0xFF963282", "0xFF14827A", "0xFF503CBE", "0xFFAA5A28"])),
    ("底渐变照图", "0xFFE2ECFF" in page and "0xFFF6E4ED" in page
     and "Brush.verticalGradient" in page),
    ("光晕峰值0.50/0.55", "if (mochiLight) 0.50f else 0.55f" in page),
    ("旧三团光晕已去", "mochiScheme.primary.copy(alpha = glow)" not in page
     and "val glow =" not in page),
    ("饱和1.45亮度0.06", "brightness = 0.06f, contrast = 1f, saturation = 1.45f" in group),
    ("对角高光", "Brush.linearGradient" in group and "alpha = 0.16f" in group),
    ("蓝灰阴影14dp", "Shadow(radius = 14.dp, color = Color(0xFF32468C)" in group),
    ("列表圆角26描边0.75", ("if (mochi) 26.dp else 16.dp" in group
     or "if (mochi) 24.dp else 16.dp" in group)  # [62v18] 压小24
     and "if (mochiLight) 0.75f else 0.30f" in group),
    ("顶卡圆角30描边0.75", (card.count("RoundedCornerShape(30.dp)") == 2
     or card.count("RoundedCornerShape(26.dp)") == 2)  # [62v18] 压小26
     and "if (mochiLight) 0.75f else 0.30f" in card),
    ("真模糊保留", "drawBackdrop(" in group and "blur(blurPx)" in group),
    ("关时原样", "if (iosStyle) {" in page and "else 16.dp" in group),
]
failed = [name for name, ok in checks if not ok]
for name, ok in checks:
    print("[62v17] check", name, "ok" if ok else "FAIL")
if failed:
    print("[62v17] FAILED", failed); sys.exit(1)
print("[62v17] all checks ok")
PY62V17
echo "[62v17] done"

# === 62 v18 (2026-12-15 用户实机定) ===
# 列表行之间分割线被修没了：每行卡白描边上下叠成白线，盖住
# outlineVariant 0.35 的淡分割线。恢复照图：分割线色照图
# 浅CDD4E4/深485062、1dp、左缩进对齐标题、右收16；白描边只画
# 外框（首卡上+两侧/中卡两侧/末卡下+两侧），行间不再白线。
# 卡片UI再压小（只iOS风我的页）：行高57->52、图标块32->30、
# 字形20->18、标题17->16、列表圆角26->24、顶卡144->136、
# 头像96->88、顶卡圆角30->26。关开关/二级页原样。
python3 - <<'PY62V18'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
GROUP = BASE / "ui/components/SettingsGroup.kt"
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
for p in (GROUP, CARD):
    if not p.is_file():
        print("[62v18] missing", p); sys.exit(1)

def apply(path, pairs, label):
    t = path.read_text(encoding="utf-8")
    for old, new in pairs:
        if new and new in t:
            continue
        n = t.count(old)
        if n != 1:
            print(f"[62v18] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
        t = t.replace(old, new, 1)
    path.write_text(t, encoding="utf-8")
    print("[62v18]", label, "ok")

apply(GROUP, [
    ("import androidx.compose.ui.geometry.Offset // [62v17] 玻璃对角高光\n",
     "import androidx.compose.ui.draw.drawBehind // [62v18] 玻璃外框描边\n"
     "import androidx.compose.ui.geometry.CornerRadius // [62v18]\n"
     "import androidx.compose.ui.geometry.Offset // [62v17] 玻璃对角高光\n"
     "import androidx.compose.ui.geometry.Rect // [62v18]\n"
     "import androidx.compose.ui.geometry.Size // [62v18]\n"),
    ("import androidx.compose.ui.graphics.Color\n",
     "import androidx.compose.ui.graphics.Color\n"
     "import androidx.compose.ui.graphics.Path // [62v18]\n"
     "import androidx.compose.ui.graphics.drawscope.Stroke // [62v18]\n"),
    # 外框描边 helper：行间不画白线，分割线才看得见
    ("""@Composable
fun SettingsCard(""",
     """// [62v18] 玻璃卡外框描边：首卡上+两侧/中卡两侧/末卡下+两侧，行间留分割线
fun Modifier.mochiBorder(position: SettingsCardPosition, radiusDp: Float, color: Color): Modifier =
    this.drawBehind {
        val s = 0.5.dp.toPx()
        val r = radiusDp.dp.toPx()
        val w = size.width
        val h = size.height
        val stroke = Stroke(width = 1.dp.toPx())
        when (position) {
            SettingsCardPosition.SINGLE -> drawRoundRect(
                color = color,
                topLeft = Offset(s, s),
                size = Size(w - 2 * s, h - 2 * s),
                cornerRadius = CornerRadius(r, r),
                style = stroke,
            )
            SettingsCardPosition.FIRST -> drawPath(
                path = Path().apply {
                    moveTo(s, h)
                    lineTo(s, r)
                    arcTo(Rect(s, s, 2 * r, 2 * r), 180f, 90f, false)
                    lineTo(w - r, s)
                    arcTo(Rect(w - 2 * r, s, w - s, 2 * r), 270f, 90f, false)
                    lineTo(w - s, h)
                },
                color = color,
                style = stroke,
            )
            SettingsCardPosition.MIDDLE -> {
                drawLine(color, Offset(s, 0f), Offset(s, h), strokeWidth = 1.dp.toPx())
                drawLine(color, Offset(w - s, 0f), Offset(w - s, h), strokeWidth = 1.dp.toPx())
            }
            SettingsCardPosition.LAST -> drawPath(
                path = Path().apply {
                    moveTo(s, 0f)
                    lineTo(s, h - r)
                    arcTo(Rect(s, h - 2 * r, 2 * r, h - s), 180f, -90f, false)
                    lineTo(w - r, h - s)
                    arcTo(Rect(w - 2 * r, h - 2 * r, w - s, h - s), 90f, -90f, false)
                    lineTo(w - s, 0f)
                },
                color = color,
                style = stroke,
            )
        }
    }

@Composable
fun SettingsCard("""),
    # 分割线恢复照图
    ("""                HorizontalDivider(
                    modifier = Modifier.padding(start = if (mochi) 60.dp else 52.dp), // [62v15] 图标块后对齐标题
                    color = MaterialTheme.colorScheme.outlineVariant.copy(
                        alpha = if (mochi) 0.35f else 0.6f,
                    ),
                )""",
     """                HorizontalDivider(
                    modifier = Modifier.padding( // [62v18] 分割线恢复照图：左对齐标题右收16
                        start = if (mochi) 58.dp else 52.dp,
                        end = if (mochi) 16.dp else 0.dp,
                    ),
                    thickness = 1.dp,
                    color = if (mochi) { // [62v18] 照图灰蓝线，浅CDD4E4深485062
                        if (mochiLight) Color(0xFFCDD4E4) else Color(0xFF485062)
                    } else {
                        MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)
                    },
                )"""),
    # 圆角压小 + 外框描边替整圈 border
    ("    val cardRadius = if (mochi) 26.dp else 16.dp // [62v15] 连续大圆角 [62v17] 照图26\n",
     "    val cardRadius = if (mochi) 24.dp else 16.dp // [62v15] 连续大圆角 [62v18] 压小24\n"),
    ("""                .border( // [62v15] 玻璃白描边 [62v17] 照图0.75
                    BorderStroke(
                        1.dp,
                        Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f),
                    ),
                    cardShape,
                ),""",
     """                .mochiBorder( // [62v18] 只画外框，行间分割线不被白线盖
                    position,
                    24f,
                    Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f),
                ),"""),
    # 行高/图标压小（只 mochi）
    ("""    wechat: Boolean = false, // [62v1]
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .heightIn(min = 57.dp) // [62v1][62v7] 行高57dp二级页同""",
     """    wechat: Boolean = false, // [62v1]
) {
    val mochiRow = wechat && LiquidGlassState.iosStyleEnabled // [62v18] iOS风行压小
    Row(
        modifier = modifier
            .fillMaxWidth()
            .heightIn(min = if (mochiRow) 52.dp else 57.dp) // [62v18] iOS风行高52"""),
    ("            val mochiRow = wechat && LiquidGlassState.iosStyleEnabled // [62v15]\n",
     ""),
    ("""                Box(
                    modifier = Modifier
                        .size(32.dp)""",
     """                Box(
                    modifier = Modifier
                        .size(30.dp) // [62v18] 图标块压小"""),
    ("""                        tint = Color.White,
                        modifier = Modifier.size(20.dp),""",
     """                        tint = Color.White,
                        modifier = Modifier.size(18.dp), // [62v18] 字形压小"""),
    # 标题压小（只 iOS风我的页）
    ("""        style = MaterialTheme.typography.bodyLarge.copy( // [62v7] 标题17sp常规二级页同
            fontSize = 17.sp,""",
     """        style = MaterialTheme.typography.bodyLarge.copy( // [62v7] 标题17sp常规二级页同
            fontSize = if (wechat && LiquidGlassState.iosStyleEnabled) 16.sp else 17.sp, // [62v18] iOS风标题16"""),
], "SettingsGroup 分割线+压小")

apply(CARD, [
    ("            .height(144.dp)\n",
     "            .height(if (iosStyle) 136.dp else 144.dp) // [62v18] iOS风顶卡压小\n"),
    ("                        RoundedCornerShape(30.dp), // [62v15] 连续大圆角 [62v17] 照图30\n",
     "                        RoundedCornerShape(26.dp), // [62v15] 连续大圆角 [62v18] 压小26\n"),
    ("""                        Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f),
                        RoundedCornerShape(30.dp),""",
     """                        Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f),
                        RoundedCornerShape(26.dp), // [62v18] 压小26"""),
    ("                    .size(96.dp)\n",
     "                    .size(if (iosStyle) 88.dp else 96.dp) // [62v18] iOS风头像压小\n"),
    ("                Canvas(modifier = Modifier.size(92.dp)) {\n",
     "                Canvas(modifier = Modifier.size(if (iosStyle) 84.dp else 92.dp)) { // [62v18]\n"),
], "顶卡压小")

group = GROUP.read_text(encoding="utf-8")
card = CARD.read_text(encoding="utf-8")
checks = [
    ("分割线色照图", ("Color(0xFFCDD4E4)" in group and "Color(0xFF485062)" in group) or "[62v40]" in group), # [62v40] token终形
    ("分割线1dp左58右16", "thickness = 1.dp" in group
     and "start = if (mochi) 58.dp else 52.dp" in group
     and "end = if (mochi) 16.dp else 0.dp" in group),
    ("外框描边行间无白线", "fun Modifier.mochiBorder(" in group
     and ".mochiBorder(" in group and "SettingsCardPosition.MIDDLE -> {" in group),
    ("行高52只mochi", "heightIn(min = if (mochiRow) 52.dp else 57.dp)" in group),
    ("图标块30字形18", ".size(30.dp)" in group and "Modifier.size(18.dp)" in group),
    ("标题16只iOS风", "if (wechat && LiquidGlassState.iosStyleEnabled) 16.sp else 17.sp" in group),
    ("列表圆角24", "if (mochi) 24.dp else 16.dp" in group),
    ("顶卡136头像88圆角26", "if (iosStyle) 136.dp else 144.dp" in card
     and "if (iosStyle) 88.dp else 96.dp" in card
     and card.count("RoundedCornerShape(26.dp)") == 2),
    ("关时原样", "else 57.dp" in group and "else 144.dp" in card and "else 16.dp" in group),
    ("真模糊保留", "drawBackdrop(" in group and "blur(blurPx)" in group),
]
failed = [name for name, ok in checks if not ok]
for name, ok in checks:
    print("[62v18] check", name, "ok" if ok else "FAIL")
if failed:
    print("[62v18] FAILED", failed); sys.exit(1)
print("[62v18] all checks ok")
PY62V18
echo "[62v18] done"

fi # [62v25] SKIP_OLD 旧块结束（v19 独立守卫，部分应用可重跑补齐）

if [ -z "$SKIP_V19" ]; then
# === 62 v19 (2026-12-15 用户定这一版可以，继续处理各二级页面) ===
# 二级页跟我的页 iOS风规范不脱节：柔光底抽单源 MochiGlowBackdrop
# （五色 mesh/底渐变/backdrop 录制只此一处，我的页与主题/播放/偏好
# 三二级页共用，改一处全跟）；组件门控去 wechat 只认 iOS风开关
# （卡玻璃/圆角24/外框描边/分割线照图/行52/图标块30/标题16 全同
# 我的页规格）；开关行52、单选标题16 同步；关开关全原样。
python3 - <<'PY62V19'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
GROUP = BASE / "ui/components/SettingsGroup.kt"
PAGE = BASE / "ui/page/SettingsPage.kt"
THEME = BASE / "ui/page/ThemeSettingsPage.kt"
PLAY = BASE / "ui/page/PlaySettingsPage.kt"
PREF = BASE / "ui/page/PreferenceSettingsPage.kt"
for p in (GROUP, PAGE, THEME, PLAY, PREF):
    if not p.is_file():
        print("[62v19] missing", p); sys.exit(1)

def apply(path, pairs, label):
    t = path.read_text(encoding="utf-8")
    for old, new in pairs:
        if new and new in t:
            continue
        n = t.count(old)
        if n != 1:
            print(f"[62v19] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
        t = t.replace(old, new, 1)
    path.write_text(t, encoding="utf-8")
    print("[62v19]", label, "ok")

# ---- 单源柔光 + 组件门控去 wechat（二级页同我的页规格）----
apply(GROUP, [
    ("import androidx.compose.foundation.BorderStroke // [62v15]\n",
     "import androidx.compose.foundation.BorderStroke // [62v15]\n"
     "import androidx.compose.foundation.Canvas // [62v19] 单源柔光层\n"),
    ("import androidx.compose.runtime.Composable\n",
     "import androidx.compose.runtime.Composable\n"
     "import androidx.compose.runtime.CompositionLocalProvider // [62v19] 单源 backdrop\n"),
    ("import com.kyant.backdrop.backdrops.LayerBackdrop // [62v16] 真模糊\n",
     "import com.kyant.backdrop.backdrops.LayerBackdrop // [62v16] 真模糊\n"
     "import com.kyant.backdrop.backdrops.layerBackdrop // [62v19] 单源柔光录制\n"
     "import com.kyant.backdrop.backdrops.rememberLayerBackdrop // [62v19]\n"),
    # 单源柔光：我的页与各二级页共用这一处，规范不脱节
    ("""// [62v16] 我的页柔光层 backdrop：SettingsPage 录制柔光底，卡片采样真模糊
val LocalMochiBackdrop = compositionLocalOf<LayerBackdrop?> { null }
""",
     """// [62v16] 柔光层 backdrop：录制柔光底，卡片采样真模糊
val LocalMochiBackdrop = compositionLocalOf<LayerBackdrop?> { null }

// [62v19] iOS风柔光单源：我的页与各二级页共用，五色 mesh/底渐变只此一处
@Composable
fun MochiGlowBackdrop(content: @Composable () -> Unit) {
    if (!LiquidGlassState.iosStyleEnabled) {
        content()
        return
    }
    val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f
    val mochiBackdrop = rememberLayerBackdrop()
    CompositionLocalProvider(LocalMochiBackdrop provides mochiBackdrop) {
        Box(modifier = Modifier.fillMaxSize()) {
            Canvas(
                modifier = Modifier
                    .fillMaxSize()
                    .layerBackdrop(mochiBackdrop),
            ) {
                // [62v17] 对照效果图五色 mesh 柔光：底渐变+蓝/粉/青/紫/橙五团
                drawRect(
                    brush = Brush.verticalGradient(
                        colors = if (mochiLight) {
                            listOf(Color(0xFFE2ECFF), Color(0xFFF6E4ED))
                        } else {
                            listOf(Color(0xFF0E1022), Color(0xFF181630))
                        },
                    ),
                )
                fun mochiGlow(cx: Float, cy: Float, r: Float, light: Color, dark: Color) {
                    val center = Offset(size.width * cx, size.height * cy)
                    val radius = size.width * r
                    val base = if (mochiLight) light else dark
                    val peak = if (mochiLight) 0.50f else 0.55f
                    drawCircle(
                        brush = Brush.radialGradient(
                            colorStops = arrayOf(
                                0f to base.copy(alpha = peak),
                                0.55f to base.copy(alpha = peak * 0.56f),
                                1f to Color.Transparent,
                            ),
                            center = center,
                            radius = radius,
                        ),
                        radius = radius,
                        center = center,
                    )
                }
                mochiGlow(0.11f, 0.11f, 0.56f, Color(0xFF5A96FF), Color(0xFF1E50C8)) // [62v17] 蓝
                mochiGlow(0.91f, 0.22f, 0.58f, Color(0xFFFF96C8), Color(0xFF963282)) // [62v17] 粉
                mochiGlow(0.14f, 0.52f, 0.62f, Color(0xFF78E6CD), Color(0xFF14827A)) // [62v17] 青
                mochiGlow(0.89f, 0.69f, 0.63f, Color(0xFFAA96FF), Color(0xFF503CBE)) // [62v17] 紫
                mochiGlow(0.28f, 0.94f, 0.62f, Color(0xFFFFBE78), Color(0xFFAA5A28)) // [62v17] 橙
            }
            content()
        }
    }
}
"""),
    # 卡门控：二级页同我的页玻璃规格
    ("    val mochi = wechat && LiquidGlassState.iosStyleEnabled // [62v15] iOS风只我的页\n",
     "    val mochi = LiquidGlassState.iosStyleEnabled // [62v15][62v19] iOS风我的页+二级页同规格\n"),
    # 分割线：我的页左58对齐图标块后标题，二级页左16对齐标题
    ("""                        start = if (mochi) 58.dp else 52.dp,
                        end = if (mochi) 16.dp else 0.dp,""",
     """                        start = if (mochi && wechat) 58.dp else if (mochi) 16.dp else 52.dp, // [62v19] 二级页对齐标题
                        end = if (mochi) 16.dp else 0.dp,"""),
    # 行门控：图标块/行高52 二级页同
    ("    val mochiRow = wechat && LiquidGlassState.iosStyleEnabled // [62v18] iOS风行压小\n",
     "    val mochiRow = LiquidGlassState.iosStyleEnabled // [62v18][62v19] iOS风行压小二级页同\n"),
    # 标题16 二级页同（开关/滑杆行经 RowTitle 一并）
    ("            fontSize = if (wechat && LiquidGlassState.iosStyleEnabled) 16.sp else 17.sp, // [62v18] iOS风标题16\n",
     "            fontSize = if (LiquidGlassState.iosStyleEnabled) 16.sp else 17.sp, // [62v18][62v19] iOS风标题16二级页同\n"),
    # 开关行52 同列表行
    ("            .heightIn(min = 57.dp) // [62v7] 开关行高57dp同列表行\n",
     "            .heightIn(min = if (LiquidGlassState.iosStyleEnabled) 52.dp else 57.dp) // [62v7][62v19] 开关行高同列表行\n"),
    # 单选标题16 同
    ("""            style = MaterialTheme.typography.bodyLarge.copy( // [62v7] 单选标题17sp常规
                fontSize = 17.sp,""",
     """            style = MaterialTheme.typography.bodyLarge.copy( // [62v7] 单选标题常规 [62v19] iOS风16同列表
                fontSize = if (LiquidGlassState.iosStyleEnabled) 16.sp else 17.sp,"""),
], "SettingsGroup 单源柔光+二级页同规格")

# ---- 我的页改走单源（删内联柔光，防两套脱节）----
t = PAGE.read_text(encoding="utf-8")
if "[62v19] 我的页走单源柔光" not in t:
    start = "        CompositionLocalProvider( // [62v16] 真模糊 backdrop 只供我的页\n"
    end = "        Column(\n            modifier = Modifier\n                .fillMaxSize()\n                .verticalScroll(listState)"
    if t.count(start) != 1 or t.count(end) != 1:
        print("[62v19] SettingsPage glow span anchor count bad"); sys.exit(1)
    i, j = t.index(start), t.index(end)
    if not i < j:
        print("[62v19] SettingsPage glow span order bad"); sys.exit(1)
    t = t[:i] + "        MochiGlowBackdrop { // [62v19] 我的页走单源柔光，与二级页同规范\n" + t[j:]
    PAGE.write_text(t, encoding="utf-8")
    print("[62v19] SettingsPage glow span ok")
apply(PAGE, [
    ("""            }
        }
        }
        }
    }

    if (aboutSheet) {""",
     """            }
        }
        } // [62v19] MochiGlowBackdrop
    }

    if (aboutSheet) {"""),
    ("import androidx.compose.foundation.Canvas // [62v16] 柔光层\n", ""),
    ("import androidx.compose.ui.geometry.Offset // [62v15]\n", ""),
    ("import androidx.compose.ui.graphics.Brush // [62v15]\n", ""),
    ("import androidx.compose.ui.graphics.Color // [62v15]\n", ""),
    ("import androidx.compose.ui.graphics.luminance // [62v15]\n", ""),
    ("import androidx.compose.runtime.CompositionLocalProvider // [62v16]\n", ""),
    ("import com.github.avbox.osc.ui.components.LocalMochiBackdrop // [62v16] 真模糊\n",
     "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v19] 单源柔光\n"),
    ("import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v15] iOS风开关状态\n", ""),
    ("import com.kyant.backdrop.backdrops.layerBackdrop // [62v16] 真模糊录制\n", ""),
    ("import com.kyant.backdrop.backdrops.rememberLayerBackdrop // [62v16]\n", ""),
    ("""    val mochiScheme = MaterialTheme.colorScheme // [62v15] 柔光色捕获，drawBehind 非组合上下文
    val mochiLight = mochiScheme.background.luminance() > 0.5f
    val iosStyle = LiquidGlassState.iosStyleEnabled // [62v15] iOS风开关，默认关
    val mochiBackdrop = rememberLayerBackdrop() // [62v16] 柔光层录制供卡片真模糊
""", ""),
    ("                .verticalScroll(listState) // [62v16] 柔光改独立录制层，见上方 Canvas\n",
     "                .verticalScroll(listState) // [62v16][62v19] 柔光单源录制层\n"),
], "SettingsPage 走单源")

# ---- 三二级页包单源柔光 ----
def wrap_page(path, import_anchor, tail_old, tail_new, label):
    apply(path, [
        (import_anchor,
         import_anchor + "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v19] 单源柔光\n"),
        ("    ) { topPad, _ ->\n        Column(\n",
         "    ) { topPad, _ ->\n        MochiGlowBackdrop { // [62v19] 二级页同我的页iOS风\n        Column(\n"),
        (tail_old, tail_new),
    ], label)

wrap_page(
    THEME,
    "import com.github.avbox.osc.ui.components.AppTopBarScaffold\n",
    """            Spacer(Modifier.height(24.dp)) // [62v8] 页底留白收小
        }
    }

    if (seedPickerOpen) {""",
    """            Spacer(Modifier.height(24.dp)) // [62v8] 页底留白收小
        }
        } // [62v19] MochiGlowBackdrop
    }

    if (seedPickerOpen) {""",
    "ThemeSettingsPage 包单源")
wrap_page(
    PLAY,
    "import com.github.avbox.osc.ui.components.AppTopBarScaffold\n",
    """            Spacer(Modifier.height(64.dp))
        }
    }

    if (showPrewarmWarning) {""",
    """            Spacer(Modifier.height(64.dp))
        }
        } // [62v19] MochiGlowBackdrop
    }

    if (showPrewarmWarning) {""",
    "PlaySettingsPage 包单源")
wrap_page(
    PREF,
    "import com.github.avbox.osc.ui.components.AppTopBarScaffold\n",
    """            Spacer(Modifier.height(64.dp))
        }
    }

    if (danmuApiDialog) {""",
    """            Spacer(Modifier.height(64.dp))
        }
        } // [62v19] MochiGlowBackdrop
    }

    if (danmuApiDialog) {""",
    "PreferenceSettingsPage 包单源")

# 开关副标题同步范围
apply(THEME, [
    ('                        subtitle = "我的页毛玻璃彩色柔光",\n',
     '                        subtitle = "设置页毛玻璃彩色柔光", // [62v19] 二级页同开\n'),
], "ThemeSettingsPage 开关文案")

# ---- 逐项自检：二级页与我的页同规范不脱节 ----
group = GROUP.read_text(encoding="utf-8")
page = PAGE.read_text(encoding="utf-8")
theme = THEME.read_text(encoding="utf-8")
play = PLAY.read_text(encoding="utf-8")
pref = PREF.read_text(encoding="utf-8")
checks = [
    ("柔光单源一处", group.count("fun MochiGlowBackdrop(") == 1
     and group.count("mochiGlow(0.") == 5
     and "mochiGlow(" not in page and "layerBackdrop" not in page),
    ("我的页走单源", "MochiGlowBackdrop { // [62v19] 我的页走单源柔光" in page),
    ("三二级页走单源", all(
        "MochiGlowBackdrop { // [62v19] 二级页同我的页iOS风" in s
        and "import com.github.avbox.osc.ui.components.MochiGlowBackdrop" in s
        for s in (theme, play, pref))),
    ("真模糊采样保留", "drawBackdrop(" in group and "blur(blurPx)" in group
     and ".layerBackdrop(mochiBackdrop)" in group),
    ("卡门控去wechat", "val mochi = LiquidGlassState.iosStyleEnabled" in group
     and "wechat && LiquidGlassState.iosStyleEnabled" not in group),
    ("行52图标块30标题16同规格", "heightIn(min = if (mochiRow) 52.dp else 57.dp)" in group
     and ".size(30.dp)" in group
     and "if (LiquidGlassState.iosStyleEnabled) 16.sp else 17.sp" in group),
    ("开关行52单选16", "if (LiquidGlassState.iosStyleEnabled) 52.dp else 57.dp" in group
     and group.count("if (LiquidGlassState.iosStyleEnabled) 16.sp else 17.sp") == 2),
    ("圆角24外框分割线照图", "if (mochi) 24.dp else 16.dp" in group
     and ".mochiBorder(" in group
     and (("Color(0xFFCDD4E4)" in group and "Color(0xFF485062)" in group) or "[62v40]" in group) # [62v40] token终形
     and ("if (mochi && wechat) 58.dp else if (mochi) 16.dp else 52.dp" in group or "[62v40]" in group)),
    ("关时原样", "else 57.dp" in group and "else 16.dp" in group
     and "if (!LiquidGlassState.iosStyleEnabled)" in group
     and "color = color ?: settingsCardColor()" in group),
    ("开关文案同步", '"设置页毛玻璃彩色柔光"' in theme),
    ("二级页副标题保留", "if (subtitle != null && !wechat)" in group),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v19] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v19] FAILED", failed); sys.exit(1)
print("[62v19] all checks ok")
PY62V19
echo "[62v19] done"

fi # [62v25] SKIP_V19 结束

if [ -z "$SKIP_V20" ]; then

# === 62 v20 (2026-12-15 用户实机定顶卡切割线接头) ===
# 接头对齐无断口，但不连成一体、线条保持分段感：斜线仍 8dp、
# 横线仍 6dp 独立一段；横线左端切与斜线右缘平行的斜口贴合
# （不重叠，半透明切割线接头不叠深；不留缝）；斜线两端延长出
# 卡外再裁回卡圆角，上下接头与卡边齐平无斜口缺角。
python3 - <<'PY62V20'
import pathlib, sys
CARD = pathlib.Path(
    "avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt")
if not CARD.is_file():
    print("[62v20] missing", CARD); sys.exit(1)

def apply(pairs, label):
    t = CARD.read_text(encoding="utf-8")
    for old, new in pairs:
        if new and new in t:
            continue
        n = t.count(old)
        if n != 1:
            print(f"[62v20] {label} anchor count {n} != 1: {old[:70]!r}")
            sys.exit(1)
        t = t.replace(old, new, 1)
    CARD.write_text(t, encoding="utf-8")
    print("[62v20]", label, "ok")

apply([
    ("import androidx.compose.ui.graphics.luminance // [62v5]\n",
     "import androidx.compose.ui.graphics.Path // [62v20] 横线斜口贴合\n"
     "import androidx.compose.ui.graphics.luminance // [62v5]\n"),
    ("""        Canvas(modifier = Modifier.fillMaxSize()) {
            drawLine(
                color = cutColor,
                start = Offset(size.width * 0.40f, 0f), // [62v2] 切割线左移，名字不越界
                end = Offset(size.width * 0.31f, size.height),
                strokeWidth = 8.dp.toPx(),
            )
            drawLine(
                color = cutColor,
                start = Offset(size.width * 0.35f, size.height * 0.52f),
                end = Offset(size.width, size.height * 0.52f),
                strokeWidth = 6.dp.toPx(),
            )
        }
""",
     """        Canvas(
            modifier = Modifier
                .fillMaxSize()
                .clip(RoundedCornerShape(if (iosStyle) 26.dp else 16.dp)), // [62v20] 裁回卡圆角
        ) {
            // [62v20] 接头对齐无断口、保持分段：斜线 8dp 与横线 6dp 仍是两段
            val slopeX = -0.09f * size.width / size.height // 斜线中心 x 随高度的变化率
            val ext = 10.dp.toPx()
            drawLine(
                color = cutColor,
                start = Offset(size.width * 0.40f - slopeX * ext, -ext), // [62v2] 切割线左移，名字不越界
                end = Offset(size.width * 0.31f + slopeX * ext, size.height + ext),
                strokeWidth = 8.dp.toPx(),
            )
            // 横线左端斜口与斜线右缘平行贴合：不重叠不叠深、不留缝
            val joinY = size.height * 0.52f
            val halfH = 3.dp.toPx()
            val diagHalf = 4.dp.toPx() * kotlin.math.sqrt(1f + slopeX * slopeX)
            val centerX = size.width * (0.40f - 0.09f * 0.52f)
            val topX = centerX - slopeX * halfH + diagHalf
            val botX = centerX + slopeX * halfH + diagHalf
            val joinPath = Path().apply {
                moveTo(topX, joinY - halfH)
                lineTo(size.width, joinY - halfH)
                lineTo(size.width, joinY + halfH)
                lineTo(botX, joinY + halfH)
                close()
            }
            drawPath(joinPath, color = cutColor)
        }
"""),
], "顶卡切割线接头对齐")

card = CARD.read_text(encoding="utf-8")
checks = [
    ("斜线延长齐卡边", "- slopeX * ext, -ext" in card
     and "+ slopeX * ext, size.height + ext" in card),
    ("横线斜口贴合", "val joinPath = Path().apply" in card
     and "moveTo(topX, joinY - halfH)" in card
     and "lineTo(botX, joinY + halfH)" in card),
    ("分段感保留", "strokeWidth = 8.dp.toPx()" in card
     and "val halfH = 3.dp.toPx()" in card
     and "drawPath(joinPath, color = cutColor)" in card),
    ("旧横线直口已去", "Offset(size.width * 0.35f, size.height * 0.52f)" not in card),
    ("裁回卡圆角", ".clip(RoundedCornerShape(if (iosStyle) 26.dp else 16.dp))" in card),
    ("Path import", "import androidx.compose.ui.graphics.Path // [62v20]" in card),
    ("旧标记保留", "[62v2] 切割线左移，名字不越界" in card),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v20] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v20] FAILED", failed); sys.exit(1)
print("[62v20] all checks ok")
PY62V20
echo "[62v20] done"

fi # [62v21] SKIP_V20 结束

if [ -z "$SKIP_V21" ]; then

# === 62 v21 (2026-12-15 用户定顶卡四接头断开) ===
# 四接头全断开留 6dp 间隙：斜线上端不碰卡上边、下端不碰卡下边、
# 横线左端不碰斜线（T 接头断开）、右端不碰卡右边；线宽不变。
python3 - <<'PY62V21'
import pathlib, sys
CARD = pathlib.Path(
    "avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt")
if not CARD.is_file():
    print("[62v21] missing", CARD); sys.exit(1)

def apply(pairs, label):
    t = CARD.read_text(encoding="utf-8")
    for old, new in pairs:
        if new and new in t:
            continue
        n = t.count(old)
        if n != 1:
            print(f"[62v21] {label} anchor count {n} != 1: {old[:70]!r}")
            sys.exit(1)
        t = t.replace(old, new, 1)
    CARD.write_text(t, encoding="utf-8")
    print("[62v21]", label, "ok")

apply([
    ("""            // [62v20] 接头对齐无断口、保持分段：斜线 8dp 与横线 6dp 仍是两段
            val slopeX = -0.09f * size.width / size.height // 斜线中心 x 随高度的变化率
            val ext = 10.dp.toPx()
            drawLine(
                color = cutColor,
                start = Offset(size.width * 0.40f - slopeX * ext, -ext), // [62v2] 切割线左移，名字不越界
                end = Offset(size.width * 0.31f + slopeX * ext, size.height + ext),
                strokeWidth = 8.dp.toPx(),
            )
            // 横线左端斜口与斜线右缘平行贴合：不重叠不叠深、不留缝
            val joinY = size.height * 0.52f
            val halfH = 3.dp.toPx()
            val diagHalf = 4.dp.toPx() * kotlin.math.sqrt(1f + slopeX * slopeX)
            val centerX = size.width * (0.40f - 0.09f * 0.52f)
            val topX = centerX - slopeX * halfH + diagHalf
            val botX = centerX + slopeX * halfH + diagHalf
            val joinPath = Path().apply {
                moveTo(topX, joinY - halfH)
                lineTo(size.width, joinY - halfH)
                lineTo(size.width, joinY + halfH)
                lineTo(botX, joinY + halfH)
                close()
            }
""",
     """            // [62v20][62v21] 四接头断开留间隙：斜线 8dp 与横线 6dp 仍是两段
            val slopeX = -0.09f * size.width / size.height // 斜线中心 x 随高度的变化率
            val gap = 6.dp.toPx() // [62v21] 四接头统一断开间隙
            drawLine(
                color = cutColor,
                start = Offset(size.width * 0.40f + slopeX * gap, gap), // [62v2] 切割线左移，名字不越界
                end = Offset(size.width * 0.31f - slopeX * gap, size.height - gap),
                strokeWidth = 8.dp.toPx(),
            )
            // 横线左端斜口与斜线右缘平行、断开 gap；右端离卡右边 gap
            val joinY = size.height * 0.52f
            val halfH = 3.dp.toPx()
            val diagHalf = 4.dp.toPx() * kotlin.math.sqrt(1f + slopeX * slopeX)
            val centerX = size.width * (0.40f - 0.09f * 0.52f)
            val topX = centerX - slopeX * halfH + diagHalf + gap
            val botX = centerX + slopeX * halfH + diagHalf + gap
            val joinPath = Path().apply {
                moveTo(topX, joinY - halfH)
                lineTo(size.width - gap, joinY - halfH)
                lineTo(size.width - gap, joinY + halfH)
                lineTo(botX, joinY + halfH)
                close()
            }
"""),
], "顶卡四接头断开留间隙")

card = CARD.read_text(encoding="utf-8")
checks = [
    ("斜线上端断开", "start = Offset(size.width * 0.40f + slopeX * gap, gap)" in card),
    ("斜线下端断开", "end = Offset(size.width * 0.31f - slopeX * gap, size.height - gap)" in card),
    ("T接头断开", "val topX = centerX - slopeX * halfH + diagHalf + gap" in card
     and "val botX = centerX + slopeX * halfH + diagHalf + gap" in card),
    ("横线右端断开", "lineTo(size.width - gap, joinY - halfH)" in card
     and "lineTo(size.width - gap, joinY + halfH)" in card),
    ("间隙6dp", "val gap = 6.dp.toPx() // [62v21]" in card),
    ("旧贴合已去", "- slopeX * ext, -ext" not in card
     and "lineTo(size.width, joinY" not in card),
    ("分段感保留", "strokeWidth = 8.dp.toPx()" in card
     and "val halfH = 3.dp.toPx()" in card),
    ("旧标记保留", "[62v20][62v21]" in card
     and "[62v2] 切割线左移，名字不越界" in card),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v21] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v21] FAILED", failed); sys.exit(1)
print("[62v21] all checks ok")
PY62V21
echo "[62v21] done"

fi # [62v22] SKIP_V21 结束

if [ -z "$SKIP_V22" ]; then
# === 62 v22 (2026-12-15 用户定继续剩余二级页+弹窗也做iOS风) ===
# 配置管理/接收发送/一起看入口大厅/观影统计包单源柔光 MochiGlowBackdrop，
# 自有卡走 MochiSurface/玻璃色助手同我的页规格（圆角24/半透明/白描边/真模糊采样），
# 弹窗单源：AVBox 弹窗与底 sheet 在 SheetSurface 一处玻璃化，material
# AlertDialog（一起看/观影统计）同玻璃色+24圆角。关 iOS风全原样。
python3 - <<'PY62V22'
import pathlib, re, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
GROUP = BASE / "ui/components/SettingsGroup.kt"
SHEET = BASE / "ui/components/BottomSheet.kt"
THEME = BASE / "ui/page/ThemeSettingsPage.kt"
CONFIG = BASE / "ui/page/ConfigManagePage.kt"
SYNC = BASE / "ui/page/ConfigSyncPage.kt"
STATS = BASE / "ui/page/WatchStatsPage.kt"
ROOM = BASE / "ui/WatchRoomUi.kt"
for p in (GROUP, SHEET, THEME, CONFIG, SYNC, STATS, ROOM):
    if not p.is_file():
        print("[62v22] missing", p); sys.exit(1)

def apply(path, pairs, label):
    t = path.read_text(encoding="utf-8")
    for old, new in pairs:
        if new and new in t:
            continue
        n = t.count(old)
        if n != 1:
            print(f"[62v22] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
        t = t.replace(old, new, 1)
    path.write_text(t, encoding="utf-8")
    print("[62v22]", label, "ok")

def replace_all(path, old, new, expect, label):
    t = path.read_text(encoding="utf-8")
    if new in t:
        print("[62v22]", label, "already"); return
    n = t.count(old)
    if n != expect:
        print(f"[62v22] {label} count {n} != {expect}: {old[:70]!r}"); sys.exit(1)
    path.write_text(t.replace(old, new), encoding="utf-8")
    print("[62v22]", label, "ok x", n)

# ---- 单源助手：自有卡/弹窗玻璃与我的页同规格，只此一处 ----
apply(GROUP, [
    # 无 backdrop/低版本降级也带对角高光，不只是半透明平板
    ("""    if (backdrop == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
        // 安卓 12 以下无 RenderEffect 模糊：半透明卡面降级，不假装
        return this.clip(shape).background(fallbackColor)
    }
""",
     """    if (backdrop == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
        // 安卓 12 以下无 RenderEffect 模糊：半透明卡面+对角高光降级，不假装 [62v22]
        return this.clip(shape).background(fallbackColor).drawBehind {
            drawRect(
                brush = Brush.linearGradient(
                    colors = listOf(Color.White.copy(alpha = 0.16f), Color.Transparent),
                    start = Offset.Zero,
                    end = Offset(size.width * 0.6f, size.height),
                ),
            )
        }
    }
"""),
    ("// [62v18] 玻璃卡外框描边：首卡上+两侧/中卡两侧/末卡下+两侧，行间留分割线\n",
     """// [62v22] 自有页卡片玻璃单源：与 SettingsCard 同规格（圆角24/半透明/白描边/真模糊）
@Composable
fun MochiSurface(
    modifier: Modifier = Modifier,
    color: Color,
    offRadiusDp: Float = 16f,
    mochiRadiusDp: Float = 24f,
    content: @Composable () -> Unit,
) {
    if (LiquidGlassState.iosStyleEnabled) {
        val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f
        val shape = RoundedCornerShape(mochiRadiusDp.dp)
        Box(
            modifier = modifier
                .mochiGlass(shape, color.copy(alpha = if (mochiLight) 0.58f else 0.48f))
                .border(
                    0.5.dp,
                    Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f),
                    shape,
                ),
        ) {
            content()
        }
    } else {
        Surface(modifier = modifier, shape = RoundedCornerShape(offRadiusDp.dp), color = color) {
            content()
        }
    }
}

// [62v22] 自有卡容器色：开 iOS风半透明玻璃，关时保持原 alpha
@Composable
fun mochiCardContainerColor(base: Color, offAlpha: Float = 0.72f): Color =
    if (LiquidGlassState.iosStyleEnabled) {
        val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f
        base.copy(alpha = if (mochiLight) 0.58f else 0.48f)
    } else {
        base.copy(alpha = offAlpha)
    }

// [62v22] 自有卡圆角：开 iOS风 24dp 同我的页，关时原圆角
@Composable
fun mochiCardShape(offDp: Float = 16f): Shape =
    RoundedCornerShape(if (LiquidGlassState.iosStyleEnabled) 24.dp else offDp.dp)

// [62v22] 自有卡描边：开 iOS风白描边，关时原 outlineVariant
@Composable
fun mochiCardBorder(): BorderStroke =
    if (LiquidGlassState.iosStyleEnabled) {
        val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f
        BorderStroke(0.5.dp, Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f))
    } else {
        BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f))
    }

// [62v22] 弹窗玻璃色单源：比卡片更不透明保文字对比，关时原 surfaceContainerHigh
@Composable
fun mochiDialogContainerColor(): Color =
    if (LiquidGlassState.iosStyleEnabled) {
        val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f
        MaterialTheme.colorScheme.surfaceContainerHigh.copy(
            alpha = if (mochiLight) 0.82f else 0.78f,
        )
    } else {
        MaterialTheme.colorScheme.surfaceContainerHigh
    }

// [62v22] 弹窗圆角：开 iOS风 24dp，关时原 28dp
@Composable
fun mochiDialogShape(): Shape =
    RoundedCornerShape(if (LiquidGlassState.iosStyleEnabled) 24.dp else 28.dp)

// [62v18] 玻璃卡外框描边：首卡上+两侧/中卡两侧/末卡下+两侧，行间留分割线
"""),
], "SettingsGroup 单源助手")

# ---- 弹窗单源：SheetSurface 一处覆盖 AVBox 弹窗+底 sheet ----
apply(SHEET, [
    ("import androidx.compose.foundation.background\n",
     "import androidx.compose.foundation.background\n"
     "import androidx.compose.foundation.border // [62v22] 弹窗玻璃白描边\n"),
    ("import androidx.compose.ui.graphics.Color\n",
     "import androidx.compose.ui.graphics.Color\n"
     "import androidx.compose.ui.graphics.luminance // [62v22] 弹窗玻璃深浅\n"),
    ("import com.github.avbox.osc.ui.theme.ContinuousDialog\n",
     "import com.github.avbox.osc.ui.theme.ContinuousDialog\n"
     "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v22] iOS风弹窗\n"),
    ("""    val centered = variant == SheetVariant.CENTER
    val fromEnd = variant == SheetVariant.END
    var panelHeightPx by remember { mutableIntStateOf(0) }
""",
     """    val centered = variant == SheetVariant.CENTER
    val fromEnd = variant == SheetVariant.END
    val mochi = LiquidGlassState.iosStyleEnabled // [62v22] 弹窗同我的页iOS风
    val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f
    val sheetShape = when {
        centered -> ContinuousDialog
        fromEnd -> ContinuousSheetStart
        else -> ContinuousSheetTop
    }
    val sheetColor = containerColor ?: BottomSheetDefaults.ContainerColor
    var panelHeightPx by remember { mutableIntStateOf(0) }
"""),
    ("""                    .onGloballyPositioned {
                        panelHeightPx = it.size.height
                        panelWidthPx = it.size.width
                    },
                shape = when {
                    centered -> ContinuousDialog
                    fromEnd -> ContinuousSheetStart
                    else -> ContinuousSheetTop
                },
                color = containerColor ?: BottomSheetDefaults.ContainerColor,
""",
     """                    .onGloballyPositioned {
                        panelHeightPx = it.size.height
                        panelWidthPx = it.size.width
                    }
                    .then(
                        if (mochi) {
                            Modifier
                                .mochiGlass(
                                    sheetShape,
                                    sheetColor.copy(alpha = if (mochiLight) 0.82f else 0.78f),
                                )
                                .border(
                                    0.5.dp,
                                    Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f),
                                    sheetShape,
                                )
                        } else {
                            Modifier
                        },
                    ),
                shape = sheetShape,
                color = if (mochi) Color.Transparent else sheetColor, // [62v22] 玻璃面在 mochiGlass
"""),
], "BottomSheet 弹窗玻璃单源")

# ---- 开关文案同步范围（含弹窗）----
apply(THEME, [
    ('                        subtitle = "设置页毛玻璃彩色柔光", // [62v19] 二级页同开\n',
     '                        subtitle = "设置页与弹窗毛玻璃彩色柔光", // [62v19][62v22] 二级页弹窗同开\n'),
], "ThemeSettingsPage 开关文案")

# ---- 配置管理：包单源柔光 + 订阅卡玻璃 + 分段钮玻璃色 ----
apply(CONFIG, [
    ("import com.github.avbox.osc.ui.components.LoadState\n",
     "import com.github.avbox.osc.ui.components.LoadState\n"
     "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v22] 单源柔光\n"
     "import com.github.avbox.osc.ui.components.MochiSurface // [62v22] 自有卡玻璃\n"
     "import com.github.avbox.osc.ui.components.mochiCardContainerColor // [62v22]\n"
     "import com.github.avbox.osc.ui.components.mochiCardShape // [62v22]\n"),
    ("""    ) { topPad, _ ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .pointerInput(Unit) {
""",
     """    ) { topPad, _ ->
        MochiGlowBackdrop { // [62v22] 配置管理同我的页iOS风
        Column(
            modifier = Modifier
                .fillMaxSize()
                .pointerInput(Unit) {
"""),
    ("""                    }
                }
            }
        }
    }

    val editing = editTarget
""",
     """                    }
                }
            }
        }
        } // [62v22] MochiGlowBackdrop
    }

    val editing = editTarget
"""),
    ("                containerColor = MaterialTheme.colorScheme.surfaceBright,\n",
     "                containerColor = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceBright, offAlpha = 1f), // [62v22] 分段钮玻璃色\n"),
    ("""    val shape = RoundedCornerShape(28.dp)
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = shape,
        color = MaterialTheme.colorScheme.cardContainer,
    ) {
""",
     """    val shape = mochiCardShape(28f) // [62v22] 订阅卡圆角同我的页
    MochiSurface(
        modifier = modifier.fillMaxWidth(),
        color = MaterialTheme.colorScheme.cardContainer,
        offRadiusDp = 28f,
    ) {
"""),
], "ConfigManagePage 包单源+卡玻璃")

# ---- 接收/发送：包单源柔光（SettingsCard 已玻璃，弹窗走 SheetSurface）----
apply(SYNC, [
    ("import com.github.avbox.osc.ui.components.AVBoxAlertDialog\n",
     "import com.github.avbox.osc.ui.components.AVBoxAlertDialog\n"
     "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v22] 单源柔光\n"),
    ("""    ) { topPad, _ ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 16.dp)
                .padding(bottom = 24.dp),
""",
     """    ) { topPad, _ ->
        MochiGlowBackdrop { // [62v22] 接收发送同我的页iOS风
        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 16.dp)
                .padding(bottom = 24.dp),
"""),
    ("""            if (receive) {
                ReceiveContent(onApplied)
            } else {
                SendContent()
            }
        }
    }
}
""",
     """            if (receive) {
                ReceiveContent(onApplied)
            } else {
                SendContent()
            }
        }
        } // [62v22] MochiGlowBackdrop
    }
}
"""),
], "ConfigSyncPage 包单源")

# ---- 观影统计：包单源 + 自有卡玻璃 + 弹窗玻璃 ----
apply(STATS, [
    ("import androidx.compose.foundation.Canvas\n",
     "import androidx.compose.foundation.Canvas\n"
     "import androidx.compose.foundation.border // [62v22] 解锁卡白描边\n"),
    ("import com.github.avbox.osc.ui.components.AppTopBarScaffold\n",
     "import com.github.avbox.osc.ui.components.AppTopBarScaffold\n"
     "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v22] 单源柔光\n"
     "import com.github.avbox.osc.ui.components.MochiSurface // [62v22] 自有卡玻璃\n"
     "import com.github.avbox.osc.ui.components.mochiCardBorder // [62v22]\n"
     "import com.github.avbox.osc.ui.components.mochiDialogContainerColor // [62v22] 弹窗玻璃\n"
     "import com.github.avbox.osc.ui.components.mochiDialogShape // [62v22]\n"
     "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v22] iOS风开关\n"),
    ("""    ) { topPad, _ ->
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
""",
     """    ) { topPad, _ ->
    MochiGlowBackdrop { // [62v22] 观影统计同我的页iOS风
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
"""),
    ("""            "数据从装上这版开始记，只存本机。",
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
    }
    }
""",
     """            "数据从装上这版开始记，只存本机。",
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
    }
    } // [62v22] MochiGlowBackdrop
    }
"""),
    ("""        Surface(
            shape = RoundedCornerShape(22.dp),
            color = MaterialTheme.colorScheme.surface,
            modifier = Modifier
                .fillMaxWidth()
                .clickable { showTitles = true },
        ) {
""",
     """        MochiSurface(
            color = MaterialTheme.colorScheme.surface,
            offRadiusDp = 22f,
            modifier = Modifier
                .fillMaxWidth()
                .clickable { showTitles = true },
        ) {
"""),
    ("""                Surface(
                    shape = RoundedCornerShape(999.dp),
                    color = if (period == index) {
                        MaterialTheme.colorScheme.primaryContainer
                    } else {
                        MaterialTheme.colorScheme.surface
                    },
                    modifier = Modifier.clickable { period = index },
                ) {
""",
     """                MochiSurface(
                    color = if (period == index) {
                        MaterialTheme.colorScheme.primaryContainer
                    } else {
                        MaterialTheme.colorScheme.surface
                    },
                    offRadiusDp = 999f,
                    mochiRadiusDp = 999f,
                    modifier = Modifier.clickable { period = index },
                ) {
"""),
    ("""        Surface(
            shape = RoundedCornerShape(22.dp),
            color = MaterialTheme.colorScheme.surface,
            modifier = Modifier.fillMaxWidth(),
        ) {
""",
     """        MochiSurface(
            color = MaterialTheme.colorScheme.surface,
            offRadiusDp = 22f,
            modifier = Modifier.fillMaxWidth(),
        ) {
"""),
    ("""        Surface(
            shape = RoundedCornerShape(22.dp),
            color = MaterialTheme.colorScheme.surface,
            modifier = Modifier
                .fillMaxWidth()
                .clickable { showSources = true },
        ) {
""",
     """        MochiSurface(
            color = MaterialTheme.colorScheme.surface,
            offRadiusDp = 22f,
            modifier = Modifier
                .fillMaxWidth()
                .clickable { showSources = true },
        ) {
"""),
    ("""    Surface(
        shape = RoundedCornerShape(22.dp),
        color = MaterialTheme.colorScheme.surface,
        modifier = modifier.height(72.dp),
    ) {
""",
     """    MochiSurface(
        color = MaterialTheme.colorScheme.surface,
        offRadiusDp = 22f,
        modifier = modifier.height(72.dp),
    ) {
"""),
    ("""            modifier = Modifier
                .width(260.dp)
                .scale(scale.value),
""",
     """            modifier = Modifier
                .width(260.dp)
                .scale(scale.value)
                .then(
                    if (LiquidGlassState.iosStyleEnabled) {
                        Modifier.border(mochiCardBorder(), RoundedCornerShape(24.dp)) // [62v22] 解锁弹窗白描边
                    } else {
                        Modifier
                    },
                ),
"""),
], "WatchStatsPage 包单源+卡玻璃")

# ---- 一起看入口/大厅：单源柔光替自有光晕（关时原光晕）+ 卡玻璃 ----
apply(ROOM, [
    ("import com.github.avbox.osc.ui.components.AppTopBarScaffold // [59v33]\n",
     "import com.github.avbox.osc.ui.components.AppTopBarScaffold // [59v33]\n"
     "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v22] 单源柔光\n"
     "import com.github.avbox.osc.ui.components.mochiCardBorder // [62v22] 卡玻璃描边\n"
     "import com.github.avbox.osc.ui.components.mochiCardContainerColor // [62v22] 卡玻璃色\n"
     "import com.github.avbox.osc.ui.components.mochiCardShape // [62v22] 卡圆角\n"
     "import com.github.avbox.osc.ui.components.mochiDialogContainerColor // [62v22] 弹窗玻璃\n"
     "import com.github.avbox.osc.ui.components.mochiDialogShape // [62v22]\n"
     "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v22] iOS风开关\n"),
    ("""        WatchLobbyBackdrop(dark = entryDark)
    AppTopBarScaffold(
""",
     """        if (!LiquidGlassState.iosStyleEnabled) WatchLobbyBackdrop(dark = entryDark) // [62v22] 关时原光晕
    MochiGlowBackdrop { // [62v22] 一起看入口同我的页iOS风
    AppTopBarScaffold(
"""),
    ("""    }
    }
    }
    if (showAppointmentDialog) { // [59v56] 已约详情弹窗：右上角入口点开，主体不留卡片
""",
     """    }
    }
    } // [62v22] MochiGlowBackdrop
    }
    if (showAppointmentDialog) { // [59v56] 已约详情弹窗：右上角入口点开，主体不留卡片
"""),
    ("""        WatchLobbyBackdrop(dark = lobbyDark)
    // [59v33] 与其他列表页同一套顶栏：AppTopBarScaffold + headlineSmall + 返回钮。
    AppTopBarScaffold(
""",
     """        if (!LiquidGlassState.iosStyleEnabled) WatchLobbyBackdrop(dark = lobbyDark) // [62v22] 关时原光晕
    MochiGlowBackdrop { // [62v22] 一起看大厅同我的页iOS风
    // [59v33] 与其他列表页同一套顶栏：AppTopBarScaffold + headlineSmall + 返回钮。
    AppTopBarScaffold(
"""),
    ("""        } // [59v38]
    }
    }
    }

    if (confirmLeave) {
""",
     """        } // [59v38]
    }
    }
    } // [62v22] MochiGlowBackdrop
    }

    if (confirmLeave) {
"""),
    ("        shape = if (lobbyStyle) RoundedCornerShape(16.dp) else MaterialTheme.shapes.large, // [59v33]\n",
     "        shape = if (lobbyStyle) mochiCardShape() else MaterialTheme.shapes.large, // [59v33][62v22] 聊天卡圆角同我的页\n"),
], "WatchRoomUi 入口大厅包单源")

# 一起看自有卡：玻璃色/圆角/描边全走单源助手（入口6+聊天1+约定1）
# [62v23] 替换串不带行尾注释：原行尾逗号必须留在代码里，注释会把逗号吃掉致参数无分隔
replace_all(ROOM,
    "MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f)",
    "mochiCardContainerColor(MaterialTheme.colorScheme.surfaceContainer)",
    8, "WatchRoomUi 卡玻璃色")
replace_all(ROOM,
    "BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f))",
    "mochiCardBorder()",
    8, "WatchRoomUi 卡玻璃描边")
t = ROOM.read_text(encoding="utf-8")
if "mochiCardShape(), // [62v22]" not in t:
    t, n = re.subn(
        r"(?m)^( {8}| {12}| {16}| {24})shape = RoundedCornerShape\(16\.dp\),( // \[59v3[34]\][^\n]*)?$",
        r"\1shape = mochiCardShape(), // [62v22] 卡圆角同我的页\2",
        t,
    )
    if n != 7:
        print(f"[62v22] WatchRoomUi 卡圆角 count {n} != 7"); sys.exit(1)
    ROOM.write_text(t, encoding="utf-8")
    print("[62v22] WatchRoomUi 卡圆角 ok x", n)

# material AlertDialog 弹窗玻璃：一起看11 + 观影统计2，参数插 onDismissRequest 后
def dialog_glass(path, expect, label):
    t = path.read_text(encoding="utf-8")
    if "mochiDialogContainerColor(), // [62v22]" in t:
        print("[62v22]", label, "already"); return
    t, n = re.subn(
        r"(?m)^([ ]*)AlertDialog\(\n([ ]*)(onDismissRequest = [^\n]*\n)",
        r"\1AlertDialog(\n\2\3\2containerColor = mochiDialogContainerColor(), // [62v22] 弹窗玻璃色\n\2shape = mochiDialogShape(), // [62v22] 弹窗圆角\n",
        t,
    )
    if n != expect:
        print(f"[62v22] {label} count {n} != {expect}"); sys.exit(1)
    path.write_text(t, encoding="utf-8")
    print("[62v22]", label, "ok x", n)

dialog_glass(ROOM, 11, "WatchRoomUi 弹窗玻璃")
dialog_glass(STATS, 2, "WatchStatsPage 弹窗玻璃")

# ---- 逐项自检：剩余二级页+弹窗与我的页同规范不脱节 ----
group = GROUP.read_text(encoding="utf-8")
sheet = SHEET.read_text(encoding="utf-8")
theme = THEME.read_text(encoding="utf-8")
config = CONFIG.read_text(encoding="utf-8")
sync = SYNC.read_text(encoding="utf-8")
stats = STATS.read_text(encoding="utf-8")
room = ROOM.read_text(encoding="utf-8")
checks = [
    ("单源助手一处", group.count("fun MochiSurface(") == 1
     and group.count("fun mochiDialogContainerColor(") == 1
     and group.count("fun MochiGlowBackdrop(") == 1),
    ("四页走单源柔光", all("MochiGlowBackdrop { // [62v22]" in s
     for s in (config, sync, stats))
     and room.count("MochiGlowBackdrop { // [62v22]") == 2),
    ("一起看关时原光晕", room.count("if (!LiquidGlassState.iosStyleEnabled) WatchLobbyBackdrop") == 2),
    ("自有卡玻璃", "MochiSurface(" in config and stats.count("MochiSurface(") == 5
     and room.count("mochiCardContainerColor(MaterialTheme.colorScheme.surfaceContainer)") == 8
     and room.count("mochiCardBorder()") == 8
     and room.count("shape = mochiCardShape(), // [62v22]") == 7),
    ("弹窗单源玻璃", ".mochiGlass(" in sheet and "sheetShape" in sheet
     and "color = if (mochi) Color.Transparent else sheetColor" in sheet
     and room.count("containerColor = mochiDialogContainerColor(), // [62v22]") == 11
     and stats.count("containerColor = mochiDialogContainerColor(), // [62v22]") == 2
     and room.count("shape = mochiDialogShape(), // [62v22]") == 11),
    ("弹窗更不透明保对比", "alpha = if (mochiLight) 0.82f else 0.78f" in group
     and "alpha = if (mochiLight) 0.82f else 0.78f" in sheet),
    ("关时原样", "else {\n        Surface(modifier = modifier, shape = RoundedCornerShape(offRadiusDp.dp)" in group
     and "base.copy(alpha = offAlpha)" in group
     and "MaterialTheme.colorScheme.surfaceContainerHigh\n    }" in group
     and "color = if (mochi) Color.Transparent else sheetColor" in sheet),
    ("真模糊采样保留", "drawBackdrop(" in group and "blur(blurPx)" in group
     and ".mochiGlass(" in sheet),
    ("开关文案同步", '"设置页与弹窗毛玻璃彩色柔光"' in theme),
    ("播放浮层不动", "shape = RoundedCornerShape(16.dp), // [59v59]" in room),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v22] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v22] FAILED", failed); sys.exit(1)
print("[62v22] all checks ok")
PY62V22
echo "[62v22] done"

fi # [62v23] SKIP_V22 结束

# [62v25] v23 修复+断言块每次都跑（干净树自证幂等，抓前置覆盖）
# === 62 v23 (2026-12-15 构建红修复：逗号落进注释) ===
# v22 一起看卡 7 处 border + 7 处 containerColor 行逗号在 // 注释里，
# modifier 参数无分隔符致 Argument type mismatch 'Modifier' vs 'BorderStroke?' 连环红。
# 本块修复已应用坏树（新鲜树 v22 已生成正确行，本块只断言+打标记），幂等可重入。
python3 - <<'PY62V23'
import pathlib, re, sys
ROOM = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt")
if not ROOM.is_file():
    print("[62v23] missing", ROOM); sys.exit(1)
t = ROOM.read_text(encoding="utf-8")
fixes = [
    ("border = mochiCardBorder() // [62v22] 卡玻璃描边,",
     "border = mochiCardBorder(), // [62v22][62v23] 卡玻璃描边", 7),
    ("containerColor = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceContainer) // [62v22] 卡玻璃色, //",
     "containerColor = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceContainer), // [62v22][62v23] 卡玻璃色 //", 4),
    ("containerColor = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceContainer) // [62v22] 卡玻璃色,",
     "containerColor = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceContainer), // [62v22][62v23] 卡玻璃色", 3),
]
for old, new, expect in fixes:
    n = t.count(old)
    if n == expect:
        t = t.replace(old, new)
        print("[62v23] repair ok x", n, old[:50])
    elif n == 0 and (t.count(new) == 0 or t.count(new) >= expect):
        # [62v28] 三态：new==0=新鲜树v22已生成干净行（无注释新串，靠块尾逗号x7断言证明）；
        # new>=expect=已修复树重跑（container新串同型合计可超expect）；中间值=部分应用仍exit1
        print("[62v23] already clean:", old[:50])
    else:
        print(f"[62v23] repair count {n} != {expect} (new {t.count(new)}): {old[:70]!r}"); sys.exit(1)
# v23 标记落 import 行，新鲜树与修复树都有，守卫据此幂等跳过
old_imp = "import com.github.avbox.osc.ui.components.mochiCardBorder // [62v22] 卡玻璃描边"
new_imp = "import com.github.avbox.osc.ui.components.mochiCardBorder // [62v22][62v23] 卡玻璃描边"
if new_imp not in t:
    if t.count(old_imp) != 1:
        print("[62v23] import anchor count", t.count(old_imp)); sys.exit(1)
    t = t.replace(old_imp, new_imp, 1)
ROOM.write_text(t, encoding="utf-8")
room = ROOM.read_text(encoding="utf-8")
checks = [
    ("逗号不在注释里", not re.search(r"(?m)^.*// \[62v22\].*,$", room)
     and "卡玻璃色, //" not in room and "卡玻璃描边," not in room),
    ("border逗号在注释前x7", room.count("border = mochiCardBorder(),") == 7),
    ("container逗号在注释前x7",
     room.count("containerColor = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceContainer),") == 7),
    ("聊天卡if块无逗号保留",
     re.search(r"(?m)^            mochiCardBorder\(\)( // \[62v22\] 卡玻璃描边)?\n        \} else \{", room)
     and re.search(r"(?m)^                mochiCardContainerColor\(MaterialTheme\.colorScheme\.surfaceContainer\)( // \[62v22\] 卡玻璃色)?\n            \} else \{", room)),
    ("卡玻璃总数不变", room.count("mochiCardBorder()") == 8
     and room.count("mochiCardContainerColor(MaterialTheme.colorScheme.surfaceContainer)") == 8),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v23] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v23] FAILED", failed); sys.exit(1)
print("[62v23] all checks ok")
PY62V23
echo "[62v23] done"

# === 62 v24 (2026-12-15 用户定顶卡断开成三个独立板块) ===
python3 - <<'PY62V24'
import pathlib, re, sys
CARD = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt")
if not CARD.is_file():
    print("[62v24] missing", CARD); sys.exit(1)
t = CARD.read_text(encoding="utf-8")
if "[62v24]" in t:
    print("[62v24] already applied")
    sys.exit(0)

def rep(old, new, label):
    global t
    n = t.count(old)
    if n != 1:
        print(f"[62v24] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    t = t.replace(old, new, 1)
    print("[62v24]", label, "ok")

rep("import androidx.compose.foundation.shape.CircleShape\n",
    "import androidx.compose.foundation.shape.CircleShape\nimport androidx.compose.foundation.shape.GenericShape // [62v24] 三板块斜切形状\n",
    "GenericShape import")
rep("import androidx.compose.ui.platform.LocalContext\n",
    "import androidx.compose.ui.platform.LocalContext\nimport androidx.compose.ui.platform.LocalDensity // [62v24] 板块间隙/圆角换算\n",
    "LocalDensity import")

# 切割线颜色定义换成三板块形状+各自卡面（沿原斜线 40%->31% 与横线 52% 断开，间隙 8dp）
cut_old = """    val cutColor = if (iosStyle) { // [62v15] 玻璃卡内淡切割线
        scheme.onSurface.copy(alpha = 0.08f)
    } else {
        scheme.surfaceContainer // [62v3] 切割线同页底
    }
"""
plates_def = """    // [62v20][62v21][62v24] 顶卡断开成三个独立板块：左头像/右上名称版本/右下观影统计，
    // 沿原斜线（上 40% 到下 31%）与横线（52%）各留 8dp 真间隙透出页底，不再画切割线。
    val plateDensity = LocalDensity.current
    val plateGapPx = with(plateDensity) { 4.dp.toPx() }
    val plateRadiusPx = with(plateDensity) { (if (iosStyle) 24.dp else 16.dp).toPx() }
    val plateInnerPx = with(plateDensity) { 10.dp.toPx() }
    val leftPlateShape = GenericShape { size, _ ->
        val w = size.width
        val h = size.height
        val r = plateRadiusPx
        val i = plateInnerPx
        val g = plateGapPx
        moveTo(r, 0f)
        lineTo(w * 0.40f - g - i, 0f)
        quadraticBezierTo(w * 0.40f - g, 0f, w * 0.40f - g - i * 0.25f, i)
        lineTo(w * 0.31f - g + i * 0.25f, h - i)
        quadraticBezierTo(w * 0.31f - g, h, w * 0.31f - g - i, h)
        lineTo(r, h)
        quadraticBezierTo(0f, h, 0f, h - r)
        lineTo(0f, r)
        quadraticBezierTo(0f, 0f, r, 0f)
        close()
    }
    val namePlateShape = GenericShape { size, _ ->
        val w = size.width
        val h = size.height
        val r = plateRadiusPx
        val i = plateInnerPx
        val g = plateGapPx
        val joinY = h * 0.52f - g
        moveTo(w * 0.40f + g + i, 0f)
        lineTo(w - r, 0f)
        quadraticBezierTo(w, 0f, w, r)
        lineTo(w, joinY - i)
        quadraticBezierTo(w, joinY, w - i, joinY)
        lineTo(w * 0.353f + g + i, joinY)
        quadraticBezierTo(w * 0.353f + g, joinY, w * 0.353f + g + i * 0.25f, joinY - i)
        lineTo(w * 0.40f + g - i * 0.25f, i)
        quadraticBezierTo(w * 0.40f + g, 0f, w * 0.40f + g + i, 0f)
        close()
    }
    val statsPlateShape = GenericShape { size, _ ->
        val w = size.width
        val h = size.height
        val r = plateRadiusPx
        val i = plateInnerPx
        val g = plateGapPx
        val joinY = h * 0.52f + g
        moveTo(w * 0.353f + g + i, joinY)
        lineTo(w - i, joinY)
        quadraticBezierTo(w, joinY, w, joinY + i)
        lineTo(w, h - r)
        quadraticBezierTo(w, h, w - r, h)
        lineTo(w * 0.31f + g + i, h)
        quadraticBezierTo(w * 0.31f + g, h, w * 0.31f + g + i * 0.25f, h - i)
        lineTo(w * 0.353f + g - i * 0.25f, joinY + i)
        quadraticBezierTo(w * 0.353f + g, joinY, w * 0.353f + g + i, joinY)
        close()
    }
    val plateGlassColor = settingsCardColor().copy(
        alpha = if (mochiLight) 0.58f else 0.48f,
    )
    val plateBorderColor = Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f)
    val leftPlateModifier = Modifier.fillMaxSize().then(
        if (iosStyle) {
            Modifier.mochiGlass(leftPlateShape, plateGlassColor)
                .border(1.dp, plateBorderColor, leftPlateShape)
        } else {
            Modifier.clip(leftPlateShape).background(settingsCardColor())
        },
    )
    val namePlateModifier = Modifier.fillMaxSize().then(
        if (iosStyle) {
            Modifier.mochiGlass(namePlateShape, plateGlassColor)
                .border(1.dp, plateBorderColor, namePlateShape)
        } else {
            Modifier.clip(namePlateShape).background(settingsCardColor())
        },
    )
    val statsPlateModifier = Modifier.fillMaxSize().then(
        if (iosStyle) {
            Modifier.mochiGlass(statsPlateShape, plateGlassColor)
                .border(1.dp, plateBorderColor, statsPlateShape)
        } else {
            Modifier.clip(statsPlateShape).background(settingsCardColor())
        },
    )
"""
rep(cut_old, plates_def, "三板块形状定义")

# 整块卡 Box 换成三板块底 + 原内容 Row（内容原样保留，只收徽章进左板块）
start_anchor = """    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(if (iosStyle) 136.dp else 144.dp)"""
end_anchor = "\n    if (showAvatarDialog) {"
assert t.count(start_anchor) == 1, ("start", t.count(start_anchor))
assert t.count(end_anchor) == 1, ("end", t.count(end_anchor))
start = t.index(start_anchor)
end = t.index(end_anchor)
span = t[start:end]
for token in ("cutColor", "drawLine", "HarBox", "观影统计", "showAvatarDialog = true"):
    assert token in span, token
row_anchor = """        Row(
            modifier = Modifier
                .fillMaxSize()"""
assert span.count(row_anchor) == 1
row = span[span.index(row_anchor):]
assert row.rstrip().endswith("}\n    }") or row.rstrip().endswith("}"), row[-80:]
row = row.rstrip()
assert row.endswith("    }"), row[-80:]
row = row[: -len("    }")].rstrip() + "\n"
badge_old = ".offset(x = 4.dp, y = (-2).dp)"
assert row.count(badge_old) == 1
row = row.replace(badge_old, ".offset(x = (-2).dp, y = (-2).dp)", 1)
new_span = """    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(if (iosStyle) 136.dp else 144.dp),
    ) {
        Box(modifier = leftPlateModifier)
        Box(modifier = namePlateModifier)
        Box(modifier = statsPlateModifier)
""" + row + "    }\n"
t = t[:start] + new_span + t[end:]
print("[62v24] 三板块替换 ok")
CARD.write_text(t, encoding="utf-8")

card = CARD.read_text(encoding="utf-8")
checks = [
    ("三板块形状各一", card.count("GenericShape { size, _ ->") == 3
     and "leftPlateShape" in card and "namePlateShape" in card and "statsPlateShape" in card),
    ("三板块底各一", card.count("Box(modifier = leftPlateModifier)") == 1
     and card.count("Box(modifier = namePlateModifier)") == 1
     and card.count("Box(modifier = statsPlateModifier)") == 1),
    ("切割线已去", "cutColor" not in card and "drawLine" not in card and "drawPath" not in card),
    ("间隙8dp", "val plateGapPx = with(plateDensity) { 4.dp.toPx() }" in card),
    ("iOS三块毛玻璃", card.count("Modifier.mochiGlass(") == 3
     and card.count(".border(1.dp, plateBorderColor,") == 3),
    ("关iOS三块卡色", card.count("Modifier.clip(") == 3
     and card.count(".background(settingsCardColor())") == 3),
    ("内容保留", '"HarBox"' in card and '"观影统计"' in card
     and "showAvatarDialog = true" in card and "WatchStatsActivity.start(context)" in card),
    ("旧标记保留", "[62v20][62v21][62v24]" in card),
    ("import齐", "import androidx.compose.foundation.shape.GenericShape // [62v24]" in card
     and "import androidx.compose.ui.platform.LocalDensity // [62v24]" in card),
    ("注释不吞逗号括号", not re.search(r"(?m)^.*//.*[,)]\s*$", card.replace("// [62v20][62v21][62v24] 顶卡断开成三个独立板块：左头像/右上名称版本/右下观影统计，", ""))),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v24] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v24] FAILED", failed); sys.exit(1)
print("[62v24] all checks ok")
PY62V24
echo "[62v24] done"

# === 62 v25 (2026-12-15 用户定审计P1十项一批全修) ===
# 1深色图标块饱和底 2模糊滑杆全段映射封顶24 3下拉菜单玻璃 4头像弹窗玻璃
# 5显式传色卡玻璃化 6头像导入临时文件校验原子替换 7顶卡坐标随宽 8顶卡高随字号
# 9进度环露出+公式同统计页 10守卫扩全文件+末尾全覆盖断言（守卫改动见脚本头）
python3 - <<'PY62V25'
import pathlib, re, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
PAIRS = [
    ('ui/components/SettingsGroup.kt', '        LiquidGlassState.config.blurDp.coerceAtLeast(16f).dp.toPx()', '        // [62v25] 滑杆0-40全段有效：0->0、默认5->16外观不变、40->24封顶防多层大半径掉帧\n        val sliderBlurDp = LiquidGlassState.config.blurDp.coerceIn(0f, 40f)\n        val mochiBlurDp = if (sliderBlurDp <= 5f) {\n            sliderBlurDp * 3.2f\n        } else {\n            16f + (sliderBlurDp - 5f) * (8f / 35f)\n        }\n        mochiBlurDp.dp.toPx()', 'P1-2 blur'),
    ('ui/components/SettingsGroup.kt', '// [62v22] 弹窗圆角：开 iOS风 24dp，关时原 28dp\n@Composable\nfun mochiDialogShape(): Shape =\n    RoundedCornerShape(if (LiquidGlassState.iosStyleEnabled) 24.dp else 28.dp)', '// [62v22] 弹窗圆角：开 iOS风 24dp，关时原 28dp\n@Composable\nfun mochiDialogShape(): Shape =\n    RoundedCornerShape(if (LiquidGlassState.iosStyleEnabled) 24.dp else 28.dp)\n\n// [62v25] 下拉菜单玻璃色：浮层无柔光层走半透明降级同弹窗，关时原 surfaceContainer\n@Composable\nfun mochiMenuContainerColor(): Color =\n    if (LiquidGlassState.iosStyleEnabled) {\n        val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f\n        MaterialTheme.colorScheme.surfaceContainer.copy(\n            alpha = if (mochiLight) 0.82f else 0.78f,\n        )\n    } else {\n        MaterialTheme.colorScheme.surfaceContainer\n    }', 'P1-3 menu fn'),
    ('ui/components/SettingsGroup.kt', '                    color ?: settingsCardColor().copy(\n                        alpha = if (mochiLight) 0.58f else 0.48f,\n                    ),', '                    (color ?: settingsCardColor()).copy( // [62v25] 显式传色同玻璃化，内嵌卡不再实色\n                        alpha = if (mochiLight) 0.58f else 0.48f,\n                    ),', 'P1-5 card color'),
    ('ui/components/SettingsGroup.kt', '                        val light = MaterialTheme.colorScheme.background.luminance() > 0.5f', '                        val light = mochiRow || MaterialTheme.colorScheme.background.luminance() > 0.5f // [62v25] iOS风图标块白字形须饱和底，深浅都取浅色套；关时仍按背景深浅染线条', 'P1-1 icon light'),
    ('ui/components/SettingsGroup.kt', '                        else -> MaterialTheme.colorScheme.primary', '                        else -> if (mochiRow) Color(0xFF2563EB) else MaterialTheme.colorScheme.primary // [62v25] 未知图标块底同配置蓝保白字形对比', 'P1-1 icon else'),
    ('ui/components/OptionMenu.kt', '        containerColor = MaterialTheme.colorScheme.surfaceContainer,', '        containerColor = mochiMenuContainerColor(), // [62v25] 下拉菜单进iOS风玻璃', 'P1-3 menu container'),
    ('ui/components/OptionMenu.kt', '        color = MaterialTheme.colorScheme.surfaceBright,', '        color = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceBright, offAlpha = 1f), // [62v25] 菜单内卡同玻璃化', 'P1-3 menu card'),
    ('ui/page/SettingsAppInfoCard.kt', 'import android.graphics.BitmapFactory\n', 'import android.graphics.BitmapFactory\nimport android.widget.Toast // [62v25] 头像更换失败提示\n', 'P1-6 toast import'),
    ('ui/page/SettingsAppInfoCard.kt', 'import androidx.compose.foundation.layout.Box\n', 'import androidx.compose.foundation.layout.Box\nimport androidx.compose.foundation.layout.BoxWithConstraints // [62v25] 顶卡内容坐标随卡宽推导\n', 'P1-7 boxwithconstraints import'),
    ('ui/page/SettingsAppInfoCard.kt', 'import com.github.avbox.osc.ui.components.settingsCardColor // [62v9] 卡色单源\n', 'import com.github.avbox.osc.ui.components.settingsCardColor // [62v9] 卡色单源\nimport com.github.avbox.osc.ui.components.mochiDialogContainerColor // [62v25] 头像弹窗玻璃\nimport com.github.avbox.osc.ui.components.mochiDialogShape // [62v25]\n', 'P1-4 dialog imports'),
    ('ui/page/SettingsAppInfoCard.kt', 'private fun avatarFile(context: android.content.Context): File =\n    File(context.filesDir, "harbox_avatar_custom.img")', 'private fun avatarFile(context: android.content.Context): File =\n    File(context.filesDir, "harbox_avatar_custom.img")\n\n// [62v25] 头像导入：先写临时文件，限大小+真解码校验通过才原子替换，\n// 任何失败旧头像原样保留（旧写法原地截断，失败即毁旧图且静默）。\nprivate const val AvatarMaxBytes = 16L * 1024 * 1024\n\nprivate fun importCustomAvatar(context: android.content.Context, uri: android.net.Uri): String? {\n    val tmpFile = File(context.filesDir, "harbox_avatar_custom.tmp")\n    try {\n        val input = context.contentResolver.openInputStream(uri)\n            ?: return "头像更换失败，换一张试试"\n        input.use { stream ->\n            tmpFile.outputStream().use { out ->\n                val buffer = ByteArray(64 * 1024)\n                var total = 0L\n                while (true) {\n                    val read = stream.read(buffer)\n                    if (read < 0) break\n                    total += read\n                    if (total > AvatarMaxBytes) {\n                        return "图片太大了，换一张小一点的"\n                    }\n                    out.write(buffer, 0, read)\n                }\n            }\n        }\n        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }\n        BitmapFactory.decodeFile(tmpFile.absolutePath, bounds)\n        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {\n            return "这张图读不出来，换一张试试"\n        }\n        var sample = 1\n        while (bounds.outWidth / sample > 512 || bounds.outHeight / sample > 512) {\n            sample *= 2\n        }\n        val probe = BitmapFactory.decodeFile(\n            tmpFile.absolutePath,\n            BitmapFactory.Options().apply { inSampleSize = sample },\n        ) ?: return "这张图读不出来，换一张试试"\n        probe.recycle()\n        if (!tmpFile.renameTo(avatarFile(context))) {\n            return "头像更换失败，换一张试试"\n        }\n        return null\n    } catch (e: Exception) {\n        return "头像更换失败，换一张试试"\n    } finally {\n        tmpFile.delete()\n    }\n}', 'P1-6 import fn'),
    ('ui/page/SettingsAppInfoCard.kt', '    val pickAvatar = rememberLauncherForActivityResult(\n        ActivityResultContracts.OpenDocument(),\n    ) { uri ->\n        if (uri != null) {\n            scope.launch {\n                val ok = withContext(Dispatchers.IO) {\n                    try {\n                        val input = context.contentResolver.openInputStream(uri)\n                        if (input == null) {\n                            false\n                        } else {\n                            input.use { stream ->\n                                avatarFile(context).outputStream().use { out ->\n                                    stream.copyTo(out)\n                                }\n                            }\n                            avatarFile(context).length() > 0L\n                        }\n                    } catch (e: Exception) {\n                        false\n                    }\n                }\n                if (ok) avatarVersion++\n            }\n        }\n    }', '    val pickAvatar = rememberLauncherForActivityResult(\n        ActivityResultContracts.OpenDocument(),\n    ) { uri ->\n        if (uri != null) {\n            scope.launch {\n                val error = withContext(Dispatchers.IO) { // [62v25] 临时文件+校验+原子替换\n                    importCustomAvatar(context, uri)\n                }\n                if (error == null) {\n                    avatarVersion++\n                } else {\n                    Toast.makeText(context, error, Toast.LENGTH_SHORT).show() // [62v25] 失败不再静默\n                }\n            }\n        }\n    }', 'P1-6 pickAvatar'),
    ('ui/page/SettingsAppInfoCard.kt', '    val titleName = WatchStats.currentTitle()?.name ?: "还没称号"', '    val currentTitle = WatchStats.currentTitle() // [62v25] 环公式与统计页同口径需当前称号门槛\n    val titleName = currentTitle?.name ?: "还没称号"', 'P1-9 currentTitle'),
    ('ui/page/SettingsAppInfoCard.kt', '    val ringProgress = if (nextTitle == null) {\n        1f\n    } else {\n        (WatchStats.totalSec().toFloat() / (nextTitle.hours * 3600L).toFloat())\n            .coerceIn(0f, 1f)\n    }', '    val ringProgress = if (nextTitle == null) {\n        1f\n    } else {\n        val fromSec = (currentTitle?.hours ?: 0L) * 3600L // [62v25] 与统计页 (total-from)/(to-from) 同口径\n        val toSec = nextTitle.hours * 3600L\n        if (toSec > fromSec) {\n            ((WatchStats.totalSec() - fromSec).toFloat() / (toSec - fromSec))\n                .coerceIn(0f, 1f)\n        } else {\n            1f\n        }\n    }', 'P1-9 ring formula'),
    ('ui/page/SettingsAppInfoCard.kt', '    val ringColor = if (scheme.background.luminance() > 0.5f)', '    // [62v25] 顶卡高随系统字号放大：文字行高和约100sp，留10余量，\n    // fontScale<=1时与原144/136逐值相同，大字体不再上下溢出压板块。\n    val cardBaseHeight = if (iosStyle) 136.dp else 144.dp\n    val cardHeight = cardBaseHeight +\n        110.dp * (plateDensity.fontScale - 1f).coerceAtLeast(0f)\n    val ringColor = if (scheme.background.luminance() > 0.5f)', 'P1-8 card height'),
    ('ui/page/SettingsAppInfoCard.kt', '    Box(\n        modifier = Modifier\n            .fillMaxWidth()\n            .height(if (iosStyle) 136.dp else 144.dp),\n    ) {', '    BoxWithConstraints(\n        modifier = Modifier\n            .fillMaxWidth()\n            .height(cardHeight), // [62v25] 高随字号\n    ) {', 'P1-7/8 box'),
    ('ui/page/SettingsAppInfoCard.kt', '        Box(modifier = statsPlateModifier)\n        Row(', '        Box(modifier = statsPlateModifier)\n        // [62v25] 内容坐标随卡宽等比推导：锚点卡宽358dp（390屏-32边距），\n        // 头像中心/文字列x按比例缩放，与板块百分比斜线同步，390时逐值不变。\n        val widthRatio = maxWidth / 358.dp\n        val avatarBoxSize = if (iosStyle) 88.dp else 96.dp\n        val avatarStart = ((if (iosStyle) 56.dp else 60.dp) * widthRatio -\n            avatarBoxSize / 2).coerceAtLeast(0.dp)\n        val columnStart = (if (iosStyle) 138.dp else 146.dp) * widthRatio\n        val avatarSpacer = (columnStart - avatarStart - avatarBoxSize)\n            .coerceAtLeast(0.dp)\n        Row(', 'P1-7 coords'),
    ('ui/page/SettingsAppInfoCard.kt', '                .padding(start = 12.dp, end = 16.dp), // [62v7] 头像往左移一点', '                .padding(start = avatarStart, end = 16.dp), // [62v7][62v25] 头像位随卡宽推导', 'P1-7 avatar start'),
    ('ui/page/SettingsAppInfoCard.kt', '                    .size(if (iosStyle) 88.dp else 96.dp) // [62v18] iOS风头像压小', '                    .size(avatarBoxSize) // [62v18][62v25]', 'P1-7 avatar box'),
    ('ui/page/SettingsAppInfoCard.kt', '            Spacer(Modifier.width(38.dp)) // [62v7] 头像左移后文字位置不变', '            Spacer(Modifier.width(avatarSpacer)) // [62v7][62v25] 文字列x随卡宽推导', 'P1-7 spacer'),
    ('ui/page/SettingsAppInfoCard.kt', '                    text = "HarBox",', '                    text = "HarBox",\n                    maxLines = 1, // [62v25] 大字体防折行增高', 'P1-8 maxLines text = "HarB'),
    ('ui/page/SettingsAppInfoCard.kt', '                    text = "版本  " + versionName.ifEmpty { "-" },', '                    text = "版本  " + versionName.ifEmpty { "-" },\n                    maxLines = 1, // [62v25] 大字体防折行增高', 'P1-8 maxLines text = "版本  '),
    ('ui/page/SettingsAppInfoCard.kt', '                        text = "观影统计",', '                        text = "观影统计",\n                        maxLines = 1, // [62v25] 大字体防折行增高', 'P1-8 maxLines text = "观影统计'),
    ('ui/page/SettingsAppInfoCard.kt', '                            text = "今日 " + formatWatchHours(todaySec),', '                            text = "今日 " + formatWatchHours(todaySec),\n                            maxLines = 1, // [62v25] 大字体防折行增高', 'P1-8 maxLines text = "今日 "'),
    ('ui/page/SettingsAppInfoCard.kt', '                            text = "本周 " + formatWatchHours(weekSec),', '                            text = "本周 " + formatWatchHours(weekSec),\n                            maxLines = 1, // [62v25] 大字体防折行增高', 'P1-8 maxLines text = "本周 "'),
    ('ui/page/SettingsAppInfoCard.kt', '        AlertDialog(\n            onDismissRequest = { showAvatarDialog = false },', '        AlertDialog(\n            onDismissRequest = { showAvatarDialog = false },\n            containerColor = mochiDialogContainerColor(), // [62v25] 头像弹窗玻璃色\n            shape = mochiDialogShape(), // [62v25] 头像弹窗圆角', 'P1-4 dialog glass'),
    ('ui/page/SettingsAppInfoCard.kt', '                    if (customBitmap != null) {', '                    if (avatarFile(context).isFile) { // [62v25] 按文件存在显示，损坏文件也能清掉', 'P1-6 damaged clearable'),
    ('ui/page/SettingsAppInfoCard.kt', '                        TextButton(onClick = {\n                            showAvatarDialog = false\n                            avatarFile(context).delete()\n                            avatarVersion++\n                        }) { Text("恢复默认") }', '                        TextButton(onClick = {\n                            showAvatarDialog = false\n                            val removed = avatarFile(context).delete() // [62v25] 查删除结果\n                            File(context.filesDir, "harbox_avatar_custom.tmp").delete()\n                            avatarVersion++\n                            if (!removed) {\n                                Toast.makeText(context, "恢复默认失败", Toast.LENGTH_SHORT).show()\n                            }\n                        }) { Text("恢复默认") }', 'P1-6 delete check'),
]
for rel, old, new, label in PAIRS:
    p = BASE / rel
    if not p.is_file():
        print("[62v25] missing", p); sys.exit(1)
    t = p.read_text(encoding="utf-8")
    # [62v27] v27 已把这几处改单源终形，二跑认终形不误报
    already27 = {
        'P1-3 menu fn': 'fun mochiMenuContainerColor()',
        'P1-5 card color': 'alpha = mochiCardAlpha(mochiLight)',
        'P1-1 icon else': 'else -> if (mochiRow) MochiBlue',
        'P1-4 dialog imports': 'AVBoxAlertDialog', # [62v43] 头像弹窗已迁主体弹窗
        'P1-3 menu card': 'mochiCardContainerColor(settingsCardColor(), offAlpha = 1f)', # [62v43]
        'P1-4 dialog glass': 'AVBoxAlertDialog(', # [62v43]
        'P1-7 coords': 'val avatarImageSize',
        'P1-1 icon light': '[62v42] iOS风图标块白字形须饱和底', # [62v42] 深浅改单源终形
        'P1-8 card height': 'val cardHeight = cardBaseHeight', # [62v42] 环色改色表终形
    }
    if new in t or already27.get(label, '\0') in t:
        print("[62v25]", label, "already"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v25] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v25]", label, "ok")
# P1-9 头像图两处同改
card_p = BASE / "ui/page/SettingsAppInfoCard.kt"
t = card_p.read_text(encoding="utf-8")
size_old = '                            .size(82.dp)'
size_new = '                            .size(if (iosStyle) 74.dp else 82.dp) // [62v25] iOS风环内径80，图74留3dp间隙同关时'
if '.size(avatarImageSize)' in t: # [62v27] 二跑认单源终形
    assert t.count('.size(avatarImageSize)') == 2
    print("[62v25] P1-9 avatar img already x2 (v27)")
elif size_new in t:
    assert t.count(size_new) == 2, t.count(size_new)
    print("[62v25] P1-9 avatar img already x2")
else:
    assert t.count(size_old) == 2, t.count(size_old)
    card_p.write_text(t.replace(size_old, size_new), encoding="utf-8")
    print("[62v25] P1-9 avatar img ok x2")
print("[62v25] all pairs ok")
PY62V25
echo "[62v25] done"

# === 62 v26 (2026-12-15 用户定开关改名流光玻璃) ===
# 只改主题页开关显示名「iOS风」->「流光玻璃」；副标题/KV键
# liquid_glass_ios_style/LiquidGlassState.iosStyleEnabled 全不变，已开用户不丢。
python3 - <<'PY62V26'
import pathlib, sys
THEME = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt")
if not THEME.is_file():
    print("[62v26] missing", THEME); sys.exit(1)
t = THEME.read_text(encoding="utf-8")
old = 'title = "iOS风",'
new = 'title = "流光玻璃", // [62v26] 原iOS风改名'
if new in t:
    assert t.count(new) == 1 and old not in t
    print("[62v26] already renamed")
else:
    n = t.count(old)
    if n != 1:
        print(f"[62v26] anchor count {n} != 1: {old!r}"); sys.exit(1)
    t = t.replace(old, new, 1)
    THEME.write_text(t, encoding="utf-8")
    print("[62v26] renamed ok")
t = THEME.read_text(encoding="utf-8")
checks = [
    ("开关名流光玻璃", t.count(new) == 1),
    ("旧名iOS风标题清零", old not in t),
    ("开关在莫奈下", t.index("theme_monet") < t.index('"流光玻璃"')),
    ("副标题不变", 'subtitle = "设置页与弹窗毛玻璃彩色柔光"' in t
     or 'subtitle = "首页、详情、设置页与弹窗毛玻璃彩色柔光"' in t
     or 'subtitle = "首页、详情、设置页彩色柔光；顶栏底栏玻璃跟随总开关；弹窗为实底"' in t), # [62v27][62v49] 二跑认新副标题
    ("接线不变", "checked = LiquidGlassState.iosStyleEnabled" in t
     and "onCheckedChange = { LiquidGlassState.iosStyleEnabled = it }" in t),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v26] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v26] FAILED", failed); sys.exit(1)
print("[62v26] all checks ok")
PY62V26
echo "[62v26] done"


# === 62 v27 (2026-12-15 用户定一起：首页详情流光玻璃+柔光跟莫奈+P2清) ===
python3 - <<'PY62V27'
import pathlib, re, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
SG = "ui/components/SettingsGroup.kt"
PAIRS = [
    # ---- imports ----
    (SG, "import androidx.compose.foundation.clickable\n",
     "import androidx.compose.foundation.clickable\nimport androidx.compose.foundation.selection.toggleable // [62v27] 开关行读屏可操作\n", "SG toggleable import", 1),
    (SG, "import androidx.compose.ui.graphics.luminance // [62v3]\n",
     "import androidx.compose.ui.graphics.luminance // [62v3]\nimport androidx.compose.ui.graphics.lerp // [62v27] 柔光跟莫奈混色\nimport androidx.compose.ui.semantics.Role // [62v27] 无障碍角色\n", "SG lerp import", 1),
    (SG, "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v15] iOS风开关状态\n",
     "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v15] iOS风开关状态\nimport com.github.avbox.osc.ui.theme.AppThemeState // [62v27] 纯黑柔光减弱\n", "SG AppThemeState import", 1),
    # ---- P2 死代码 shapeFor ----
    (SG, """private fun shapeFor(position: SettingsCardPosition): Shape = when (position) {
    SettingsCardPosition.SINGLE -> RoundedCornerShape(32.dp)
    SettingsCardPosition.FIRST -> RoundedCornerShape(topStart = 32.dp, topEnd = 32.dp, bottomEnd = 4.dp, bottomStart = 4.dp)
    SettingsCardPosition.MIDDLE -> RoundedCornerShape(4.dp)
    SettingsCardPosition.LAST -> RoundedCornerShape(topStart = 4.dp, topEnd = 4.dp, bottomEnd = 32.dp, bottomStart = 32.dp)
}
""", "// [62v27] shapeFor 32dp旧体系死代码已删（全树无调用）\n", "P2 shapeFor delete", 1),
    # ---- P2 单源常量（插在 settingsCardColor 后）----
    (SG, "// [62v16] 柔光层 backdrop：录制柔光底，卡片采样真模糊\n",
     """// [62v27] 流光玻璃规格单源：卡alpha/白描边/弹窗alpha/圆角/配置蓝只此一处，
// 各页改调这里，数值与 v26 逐值相同（弹窗深色 alpha 除外，见下对比修复）。
val MochiRadius = 24.dp
val MochiShape = RoundedCornerShape(MochiRadius)
val MochiBlue = Color(0xFF2563EB)

@Composable
fun mochiIsLight(): Boolean =
    MaterialTheme.colorScheme.background.luminance() > 0.5f

fun mochiCardAlpha(light: Boolean): Float = if (light) 0.58f else 0.48f

fun mochiBorderColor(light: Boolean): Color =
    Color.White.copy(alpha = if (light) 0.75f else 0.30f)

// [62v27] 深色弹窗 alpha 0.78->0.88：副文本对比约3.4:1抬到可读，浅色不变
fun mochiDialogAlpha(light: Boolean): Float = if (light) 0.82f else 0.88f

// [62v16] 柔光层 backdrop：录制柔光底，卡片采样真模糊
""", "P2 constants", 1),
    # ---- 柔光跟莫奈 ----
    (SG, "    val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f\n    val mochiBackdrop = rememberLayerBackdrop()\n",
     """    val scheme = MaterialTheme.colorScheme // [62v27] 柔光跟莫奈：读colorScheme不读种子
    val mochiLight = scheme.background.luminance() > 0.5f
    // [62v27] 纯黑+深色：底保持纯黑、团峰值减弱，黑底不被柔光盖掉
    val pureBlack = !mochiLight && AppThemeState.config.pureBlack
    // [62v27] container太淡/main太暗（浅）或太粉（深），lerp拉回效果图明度区间；
    // 莫奈开跟壁纸、关跟自定义种子、换风格自动跟，几何/峰值alpha全不动。
    fun glowColor(main: Color, container: Color, lightT: Float, darkT: Float): Color =
        lerp(container, main, if (mochiLight) lightT else darkT)
    val glowPrimary = glowColor(scheme.primary, scheme.primaryContainer, 0.50f, 0.30f)
    val glowTertiary = glowColor(scheme.tertiary, scheme.tertiaryContainer, 0.55f, 0.35f)
    val glowSecondary = glowColor(scheme.secondary, scheme.secondaryContainer, 0.65f, 0.40f)
    val glowMixed = lerp(glowPrimary, glowTertiary, 0.6f)
    val glowWarm = glowColor(scheme.error, scheme.errorContainer, 0.45f, 0.28f)
    val glowBaseTop = when {
        pureBlack -> scheme.background
        mochiLight -> lerp(scheme.surface, scheme.primaryContainer, 0.50f)
        else -> lerp(scheme.background, scheme.primaryContainer, 0.32f)
    }
    val glowBaseBottom = when {
        pureBlack -> scheme.background
        mochiLight -> lerp(scheme.surface, scheme.tertiaryContainer, 0.42f)
        else -> lerp(scheme.background, scheme.tertiaryContainer, 0.28f)
    }
    val mochiBackdrop = rememberLayerBackdrop()
""", "glow monet colors", 1),
    (SG, """                // [62v17] 对照效果图五色 mesh 柔光：底渐变+蓝/粉/青/紫/橙五团
                drawRect(
                    brush = Brush.verticalGradient(
                        colors = if (mochiLight) {
                            listOf(Color(0xFFE2ECFF), Color(0xFFF6E4ED))
                        } else {
                            listOf(Color(0xFF0E1022), Color(0xFF181630))
                        },
                    ),
                )
                fun mochiGlow(cx: Float, cy: Float, r: Float, light: Color, dark: Color) {
                    val center = Offset(size.width * cx, size.height * cy)
                    val radius = size.width * r
                    val base = if (mochiLight) light else dark
                    val peak = if (mochiLight) 0.50f else 0.55f
""",
     """                // [62v17][62v27] 五色 mesh 几何照效果图，颜色改 colorScheme 派生跟莫奈
                drawRect(
                    brush = Brush.verticalGradient(
                        colors = listOf(glowBaseTop, glowBaseBottom),
                    ),
                )
                fun mochiGlow(cx: Float, cy: Float, r: Float, base: Color, peakScale: Float = 1f) {
                    val center = Offset(size.width * cx, size.height * cy)
                    val radius = size.width * r
                    val peak = when {
                        mochiLight -> 0.50f
                        pureBlack -> 0.32f
                        else -> 0.55f
                    } * peakScale
""", "glow monet base", 1),
    (SG, """                mochiGlow(0.11f, 0.11f, 0.56f, Color(0xFF5A96FF), Color(0xFF1E50C8)) // [62v17] 蓝
                mochiGlow(0.91f, 0.22f, 0.58f, Color(0xFFFF96C8), Color(0xFF963282)) // [62v17] 粉
                mochiGlow(0.14f, 0.52f, 0.62f, Color(0xFF78E6CD), Color(0xFF14827A)) // [62v17] 青
                mochiGlow(0.89f, 0.69f, 0.63f, Color(0xFFAA96FF), Color(0xFF503CBE)) // [62v17] 紫
                mochiGlow(0.28f, 0.94f, 0.62f, Color(0xFFFFBE78), Color(0xFFAA5A28)) // [62v17] 橙
""",
     """                mochiGlow(0.11f, 0.11f, 0.56f, glowPrimary) // [62v27] 主团跟壁纸/种子主色
                mochiGlow(0.91f, 0.22f, 0.58f, glowTertiary) // [62v27] 色相+60拉开
                mochiGlow(0.14f, 0.52f, 0.62f, glowSecondary) // [62v27] 低彩度加大t补偿
                mochiGlow(0.89f, 0.69f, 0.63f, glowMixed) // [62v27] 主/三中间色相
                mochiGlow(0.28f, 0.94f, 0.62f, glowWarm, peakScale = 0.8f) // [62v27] 唯一暖色压一档
""", "glow monet calls", 1),
    # ---- mochiGlass 高光参数+阴影跟主题 ----
    (SG, "fun Modifier.mochiGlass(shape: Shape, fallbackColor: Color): Modifier { // [62v16] 真模糊\n",
     "fun Modifier.mochiGlass(\n    shape: Shape,\n    fallbackColor: Color,\n    highlightAlpha: Float = 0.16f, // [62v27] 弹窗可压高光保副文本对比\n): Modifier { // [62v16] 真模糊\n    val shadowColor = MaterialTheme.colorScheme.primary.copy(alpha = 0.20f) // [62v27] 柔影跟主题\n", "glass highlight param", 1),
    (SG, "colors = listOf(Color.White.copy(alpha = 0.16f), Color.Transparent),",
     "colors = listOf(Color.White.copy(alpha = highlightAlpha), Color.Transparent),", "glass highlight use", 2),
    (SG, "shadow = { Shadow(radius = 14.dp, color = Color(0xFF32468C).copy(alpha = 0.20f)) }, // [62v17] 照图蓝灰柔影\n",
     "shadow = { Shadow(radius = 14.dp, color = shadowColor) }, // [62v17][62v27] 柔影跟主题主色\n", "glass shadow theme", 1),
    # ---- 单源替换 alpha/描边/圆角 ----
    (SG, ".mochiGlass(shape, color.copy(alpha = if (mochiLight) 0.58f else 0.48f))\n",
     ".mochiGlass(shape, color.copy(alpha = mochiCardAlpha(mochiLight))) // [62v27] 单源\n", "surface alpha", 1),
    (SG, """                .border(
                    0.5.dp,
                    Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f),
                    shape,
                ),
""", """                .border(
                    0.5.dp,
                    mochiBorderColor(mochiLight), // [62v27] 单源
                    shape,
                ),
""", "surface border", 1),
    (SG, "        base.copy(alpha = if (mochiLight) 0.58f else 0.48f)\n",
     "        base.copy(alpha = mochiCardAlpha(mochiLight)) // [62v27] 单源\n", "card color alpha", 1),
    (SG, "    RoundedCornerShape(if (LiquidGlassState.iosStyleEnabled) 24.dp else offDp.dp)\n",
     "    if (LiquidGlassState.iosStyleEnabled) MochiShape else RoundedCornerShape(offDp.dp) // [62v27] 单源\n", "card shape", 1),
    (SG, "        BorderStroke(0.5.dp, Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f))\n",
     "        BorderStroke(0.5.dp, mochiBorderColor(mochiLight)) // [62v27] 单源\n", "card border", 1),
    (SG, """        MaterialTheme.colorScheme.surfaceContainerHigh.copy(
            alpha = if (mochiLight) 0.82f else 0.78f,
        )
""", """        MaterialTheme.colorScheme.surfaceContainerHigh.copy(
            alpha = mochiDialogAlpha(mochiLight), // [62v27] 单源+深色对比
        )
""", "dialog alpha", 1),
    (SG, "    RoundedCornerShape(if (LiquidGlassState.iosStyleEnabled) 24.dp else 28.dp)\n",
     "    if (LiquidGlassState.iosStyleEnabled) MochiShape else RoundedCornerShape(28.dp) // [62v27] 单源\n", "dialog shape", 1),
    (SG, """        MaterialTheme.colorScheme.surfaceContainer.copy(
            alpha = if (mochiLight) 0.82f else 0.78f,
        )
""", """        MaterialTheme.colorScheme.surfaceContainer.copy(
            alpha = mochiDialogAlpha(mochiLight), // [62v27] 单源+深色对比
        )
""", "menu alpha", 1),
    (SG, "    val cardRadius = if (mochi) 24.dp else 16.dp // [62v15] 连续大圆角 [62v18] 压小24\n",
     "    val cardRadius = if (mochi) MochiRadius else 16.dp // [62v15][62v27] 单源圆角\n", "settings radius", 1),
    (SG, """                    (color ?: settingsCardColor()).copy( // [62v25] 显式传色同玻璃化，内嵌卡不再实色
                        alpha = if (mochiLight) 0.58f else 0.48f,
                    ),
""", """                    (color ?: settingsCardColor()).copy( // [62v25] 显式传色同玻璃化，内嵌卡不再实色
                        alpha = mochiCardAlpha(mochiLight), // [62v27] 单源
                    ),
""", "settings alpha", 1),
    (SG, """                .mochiBorder( // [62v18] 只画外框，行间分割线不被白线盖
                    position,
                    24f,
                    Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f),
                ),
""", """                .mochiBorder( // [62v18] 只画外框，行间分割线不被白线盖
                    position,
                    MochiRadius.value, // [62v27] 单源
                    mochiBorderColor(mochiLight),
                ),
""", "settings border", 1),
    # 分割线跟主题 + 58推导注释
    (SG, "                        start = if (mochi && wechat) 58.dp else if (mochi) 16.dp else 52.dp, // [62v19] 二级页对齐标题\n",
     "                        // [62v27] 58=行垫16+图标块30+间距12；52=16+图标24+12\n                        start = if (mochi && wechat) 58.dp else if (mochi) 16.dp else 52.dp, // [62v19] 二级页对齐标题\n", "divider comment", 1),
    (SG, """                    color = if (mochi) { // [62v18] 照图灰蓝线，浅CDD4E4深485062
                        if (mochiLight) Color(0xFFCDD4E4) else Color(0xFF485062)
                    } else {
""", """                    color = if (mochi) { // [62v18][62v27] 分割线跟主题 outline 派生
                        lerp(
                            MaterialTheme.colorScheme.outlineVariant,
                            MaterialTheme.colorScheme.outline,
                            0.35f,
                        )
                    } else {
""", "divider theme", 1),
    # 涟漪 clip：内容层裁圆角，不裁外层柔影
    (SG, """        ) {
            cardContent()
        }
    } else {
        Surface(
""", """        ) {
            Box(modifier = Modifier.clip(cardShape)) { // [62v27] 涟漪裁圆角不溢出，柔影在外层不裁
                cardContent()
            }
        }
    } else {
        Surface(
""", "ripple clip", 1),
    # 开关行无障碍 toggleable
    (SG, """            .then(
                if (onCheckedChange != null) {
                    Modifier.clickable(enabled = enabled, onClick = { onCheckedChange(!checked) })
                } else {
                    Modifier
                }
            )
            .padding(horizontal = 16.dp, vertical = 4.dp), // [62v7] 开关行纵向内边距收小
""", """            .then(
                if (onCheckedChange != null) {
                    Modifier.toggleable( // [62v27] 读屏报开关状态可操作
                        value = checked,
                        enabled = enabled,
                        role = Role.Switch,
                        onValueChange = { onCheckedChange(it) },
                    )
                } else {
                    Modifier
                }
            )
            .padding(horizontal = 16.dp, vertical = 4.dp), // [62v7] 开关行纵向内边距收小
""", "switch a11y", 1),
    # 禁用行对比
    (SG, "            MaterialTheme.colorScheme.onSurface.copy(alpha = 0.38f)\n",
     "            MaterialTheme.colorScheme.onSurface.copy( // [62v27] 玻璃上禁用字抬对比\n                alpha = if (LiquidGlassState.iosStyleEnabled) 0.55f else 0.38f,\n            )\n", "disabled title", 2),
    (SG, "            MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.38f)\n",
     "            MaterialTheme.colorScheme.onSurfaceVariant.copy( // [62v27] 玻璃上禁用字抬对比\n                alpha = if (LiquidGlassState.iosStyleEnabled) 0.55f else 0.38f,\n            )\n", "disabled sub/value", 2),
    # ---- BottomSheet 单源+高光压 ----
    ("ui/components/BottomSheet.kt", "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v22] iOS风弹窗\n",
     "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v22] iOS风弹窗\nimport com.github.avbox.osc.ui.components.mochiBorderColor // [62v27] 单源\nimport com.github.avbox.osc.ui.components.mochiDialogAlpha // [62v27] 单源\n", "BS imports", 1),
    ("ui/components/BottomSheet.kt", """                                .mochiGlass(
                                    sheetShape,
                                    sheetColor.copy(alpha = if (mochiLight) 0.82f else 0.78f),
                                )
                                .border(
                                    0.5.dp,
                                    Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f),
                                    sheetShape,
                                )
""", """                                .mochiGlass(
                                    sheetShape,
                                    sheetColor.copy(alpha = mochiDialogAlpha(mochiLight)), // [62v27] 单源
                                    highlightAlpha = 0.08f, // [62v27] 压高光保副文本对比
                                )
                                .border(
                                    0.5.dp,
                                    mochiBorderColor(mochiLight), // [62v27] 单源
                                    sheetShape,
                                )
""", "BS glass", 1),
    # ---- 顶卡单源/死import/头像去重/无障碍/涟漪 ----
    ("ui/page/SettingsAppInfoCard.kt", "import androidx.compose.ui.graphics.Path // [62v20] 横线斜口贴合\n",
     "// [62v27] Path import 残留已删（v24 删切割线后无用）\n", "AI path import", 1),
    ("ui/page/SettingsAppInfoCard.kt", "import com.github.avbox.osc.ui.components.mochiDialogContainerColor // [62v25] 头像弹窗玻璃\n",
     "import com.github.avbox.osc.ui.components.mochiDialogContainerColor // [62v25] 头像弹窗玻璃\nimport com.github.avbox.osc.ui.components.MochiBlue // [62v27] 单源\nimport com.github.avbox.osc.ui.components.MochiRadius // [62v27] 单源\nimport com.github.avbox.osc.ui.components.mochiBorderColor // [62v27] 单源\nimport com.github.avbox.osc.ui.components.mochiCardAlpha // [62v27] 单源\nimport androidx.compose.ui.semantics.Role // [62v27] 无障碍角色\nimport androidx.compose.ui.semantics.contentDescription // [62v27]\nimport androidx.compose.ui.semantics.semantics // [62v27]\n", "AI imports", 1),
    ("ui/page/SettingsAppInfoCard.kt", "    val plateRadiusPx = with(plateDensity) { (if (iosStyle) 24.dp else 16.dp).toPx() }\n",
     "    val plateRadiusPx = with(plateDensity) { (if (iosStyle) MochiRadius else 16.dp).toPx() } // [62v27] 单源\n", "AI radius", 1),
    ("ui/page/SettingsAppInfoCard.kt", """    val plateGlassColor = settingsCardColor().copy(
        alpha = if (mochiLight) 0.58f else 0.48f,
    )
    val plateBorderColor = Color.White.copy(alpha = if (mochiLight) 0.75f else 0.30f)
""", """    val plateGlassColor = settingsCardColor().copy(
        alpha = mochiCardAlpha(mochiLight), // [62v27] 单源
    )
    val plateBorderColor = mochiBorderColor(mochiLight) // [62v27] 单源
""", "AI plate colors", 1),
    ("ui/page/SettingsAppInfoCard.kt", "    val ringColor = if (scheme.background.luminance() > 0.5f) Color(0xFF2563EB) else Color(0xFF60A5FA) // [62v5] 进度环蓝\n",
     "    val ringColor = if (scheme.background.luminance() > 0.5f) MochiBlue else Color(0xFF60A5FA) // [62v5][62v27] 单源蓝\n", "AI ring blue", 1),
    ("ui/page/SettingsAppInfoCard.kt", "        val avatarBoxSize = if (iosStyle) 88.dp else 96.dp\n",
     "        val avatarBoxSize = if (iosStyle) 88.dp else 96.dp\n        val avatarImageSize = if (iosStyle) 74.dp else 82.dp // [62v27] 头像图尺寸单源\n", "AI avatar size val", 1),
    ("ui/page/SettingsAppInfoCard.kt", ".size(if (iosStyle) 74.dp else 82.dp) // [62v25] iOS风环内径80，图74留3dp间隙同关时\n",
     ".size(avatarImageSize) // [62v25][62v27] 环内径留间隙\n", "AI avatar size use", 2),
    ("ui/page/SettingsAppInfoCard.kt", """                modifier = Modifier
                    .size(avatarBoxSize) // [62v18][62v25]
                    .clickable { showAvatarDialog = true },
""", """                modifier = Modifier
                    .size(avatarBoxSize) // [62v18][62v25]
                    .clip(CircleShape) // [62v27] 涟漪裁圆同环
                    .semantics { contentDescription = "头像，点按更换" } // [62v27] 无障碍
                    .clickable(role = Role.Button) { showAvatarDialog = true },
""", "AI avatar a11y", 1),
    ("ui/page/SettingsAppInfoCard.kt", '                        contentDescription = "头像，点按更换",\n',
     "                        contentDescription = null, // [62v27] 描述在外层防重复朗读\n", "AI avatar desc", 2),
    ("ui/page/SettingsAppInfoCard.kt", "                    modifier = Modifier.clickable { WatchStatsActivity.start(context) },\n",
     "                    modifier = Modifier\n                        .clip(RoundedCornerShape(12.dp)) // [62v27] 涟漪不压斜板块\n                        .semantics {\n                            contentDescription = \"观影统计，今日 \" +\n                                formatWatchHours(todaySec) + \"，本周 \" +\n                                formatWatchHours(weekSec)\n                        }\n                        .clickable(role = Role.Button) { WatchStatsActivity.start(context) },\n", "AI stats a11y", 1),
    # ---- 主题页：副标题/行高字号/禁用/复位关流光 ----
    ("ui/page/ThemeSettingsPage.kt", '                        subtitle = "设置页与弹窗毛玻璃彩色柔光", // [62v19][62v22] 二级页弹窗同开\n',
     '                        subtitle = "首页、详情、设置页与弹窗毛玻璃彩色柔光", // [62v19][62v22][62v27] 覆盖面明示\n', "theme subtitle", 1),
    ("ui/page/ThemeSettingsPage.kt", "                            pureBlack = false,\n                                ),\n                            )\n",
     "                            pureBlack = false,\n                                ),\n                            )\n                            LiquidGlassState.iosStyleEnabled = false // [62v27] 全默认含关流光玻璃\n", "theme reset off", 1),
    ("ui/page/ThemeSettingsPage.kt", "fontSize = 17.sp,\n",
     "fontSize = if (LiquidGlassState.iosStyleEnabled) 16.sp else 17.sp, // [62v27] 标题跟流光\n", "theme title 17 x3", 3),
    ("ui/page/ThemeSettingsPage.kt", "                .heightIn(min = 57.dp) // [62v8] 下拉行高57dp同列表行\n                .alpha(if (enabled) 1f else DisabledAlpha)\n",
     "                .heightIn( // [62v27] 下拉行高跟流光同列表行\n                    min = if (LiquidGlassState.iosStyleEnabled) 52.dp else 57.dp,\n                )\n                .alpha( // [62v27] 玻璃上禁用行抬对比\n                    if (enabled) {\n                        1f\n                    } else if (LiquidGlassState.iosStyleEnabled) {\n                        0.60f\n                    } else {\n                        DisabledAlpha\n                    },\n                )\n", "theme dropdown row", 1),
    # ---- KV 返回值 ----
    ("ui/theme/LiquidGlassState.kt", "            KV.put(KVKeys.LIQUID_GLASS_NAVBAR, value)\n            current = current.copy(navbarEnabled = value)\n",
     "            // [62v27] 落盘失败不更新界面，开关弹回原位可感知\n            if (runCatching { KV.put(KVKeys.LIQUID_GLASS_NAVBAR, value) }.getOrDefault(false)) {\n                current = current.copy(navbarEnabled = value)\n            }\n", "KV navbar", 1),
    ("ui/theme/LiquidGlassState.kt", "            KV.put(KVKeys.LIQUID_GLASS_CONTROLS, value)\n            current = current.copy(controlsEnabled = value)\n",
     "            if (runCatching { KV.put(KVKeys.LIQUID_GLASS_CONTROLS, value) }.getOrDefault(false)) { // [62v27]\n                current = current.copy(controlsEnabled = value)\n            }\n", "KV controls", 1),
    ("ui/theme/LiquidGlassState.kt", "            KV.put(KVKeys.LIQUID_GLASS_BLUR, value)\n            current = current.copy(blurDp = value)\n",
     "            if (runCatching { KV.put(KVKeys.LIQUID_GLASS_BLUR, value) }.getOrDefault(false)) { // [62v27]\n                current = current.copy(blurDp = value)\n            }\n", "KV blur", 1),
    ("ui/theme/LiquidGlassState.kt", "            KV.put(KVKeys.LIQUID_GLASS_DISTORTION, value)\n            current = current.copy(distortionDp = value)\n",
     "            if (runCatching { KV.put(KVKeys.LIQUID_GLASS_DISTORTION, value) }.getOrDefault(false)) { // [62v27]\n                current = current.copy(distortionDp = value)\n            }\n", "KV distortion", 1),
    ("ui/theme/LiquidGlassState.kt", "            KV.put(KVKeys.LIQUID_GLASS_TRANSLUCENCY, value)\n            current = current.copy(translucency = value)\n",
     "            if (runCatching { KV.put(KVKeys.LIQUID_GLASS_TRANSLUCENCY, value) }.getOrDefault(false)) { // [62v27]\n                current = current.copy(translucency = value)\n            }\n", "KV translucency", 1),
    ("ui/theme/LiquidGlassState.kt", "            KV.put(KVKeys.LIQUID_GLASS_DISPERSION, value)\n            current = current.copy(dispersion = value)\n",
     "            if (runCatching { KV.put(KVKeys.LIQUID_GLASS_DISPERSION, value) }.getOrDefault(false)) { // [62v27]\n                current = current.copy(dispersion = value)\n            }\n", "KV dispersion", 1),
    ("ui/theme/LiquidGlassState.kt", "            KV.put(KVKeys.LIQUID_GLASS_IOS_STYLE, value)\n            iosStyle = value\n",
     "            if (runCatching { KV.put(KVKeys.LIQUID_GLASS_IOS_STYLE, value) }.getOrDefault(false)) { // [62v27]\n                iosStyle = value\n            }\n", "KV iosStyle", 1),
    ("ui/theme/LiquidGlassState.kt", "    private var iosStyle by mutableStateOf(KV.get(KVKeys.LIQUID_GLASS_IOS_STYLE, false))\n",
     "    private var iosStyle by mutableStateOf( // [62v27] 读失败降级默认关不崩\n        runCatching { KV.get(KVKeys.LIQUID_GLASS_IOS_STYLE, false) }.getOrDefault(false),\n    )\n", "KV iosStyle load", 1),
    # ---- 成员操作卡玻璃 ----
    ("ui/WatchRoomUi.kt", "import com.github.avbox.osc.ui.components.mochiDialogContainerColor // [62v22] 弹窗玻璃\n",
     "import com.github.avbox.osc.ui.components.mochiDialogContainerColor // [62v22] 弹窗玻璃\nimport com.github.avbox.osc.ui.components.MochiShape // [62v27] 成员卡玻璃圆角\n", "WR import", 1),
    ("ui/WatchRoomUi.kt", """        Surface(
            shape = RoundedCornerShape(16.dp), // [59v59] 与大厅列表卡圆角一致，见 59v33 定稿
            color = MaterialTheme.colorScheme.surfaceContainer,
""", """        Surface(
            // [59v59][62v27] 关时原16dp实色，流光开玻璃色+24圆角
            shape = if (LiquidGlassState.iosStyleEnabled) MochiShape else RoundedCornerShape(16.dp),
            color = if (LiquidGlassState.iosStyleEnabled) {
                mochiDialogContainerColor()
            } else {
                MaterialTheme.colorScheme.surfaceContainer
            },
""", "WR member card", 1),
    # ---- QR 小屏 ----
    ("ui/page/ConfigSyncPage.kt", "import androidx.compose.foundation.layout.fillMaxWidth\n",
     "import androidx.compose.foundation.layout.aspectRatio // [62v27] QR小屏自适应\nimport androidx.compose.foundation.layout.fillMaxWidth\nimport androidx.compose.foundation.layout.widthIn // [62v27] QR小屏自适应\n", "QR imports", 1),
    ("ui/page/ConfigSyncPage.kt", "                        modifier = Modifier.size(240.dp),\n",
     "                        modifier = Modifier.widthIn(max = 240.dp).fillMaxWidth().aspectRatio(1f), // [62v27] 320屏不探出卡边\n", "QR x2", 2),
    # ---- 统计解锁卡单源圆角 ----
    ("ui/page/WatchStatsPage.kt", "import com.github.avbox.osc.ui.components.mochiCardBorder // [62v22]\n",
     "import com.github.avbox.osc.ui.components.mochiCardBorder // [62v22]\nimport com.github.avbox.osc.ui.components.MochiShape // [62v27] 单源圆角\n", "WS import", 1),
    ("ui/page/WatchStatsPage.kt", "            shape = RoundedCornerShape(24.dp),\n",
     "            shape = MochiShape, // [62v27] 单源圆角\n", "WS shape", 1),
    ("ui/page/WatchStatsPage.kt", "                        Modifier.border(mochiCardBorder(), RoundedCornerShape(24.dp)) // [62v22] 解锁弹窗白描边\n",
     "                        Modifier.border(mochiCardBorder(), MochiShape) // [62v22][62v27] 单源\n", "WS border shape", 1),
    # ---- 首页分类胶囊假玻璃 ----
    ("ui/page/HomePage.kt", "import androidx.compose.foundation.background\n",
     "import androidx.compose.foundation.background\nimport androidx.compose.foundation.border // [62v27] 首页胶囊玻璃描边\n", "Home border import", 1),
    ("ui/page/HomePage.kt", "import com.github.avbox.osc.ui.theme.AppThemeState\n",
     "import com.github.avbox.osc.ui.theme.AppThemeState\nimport com.github.avbox.osc.ui.theme.LiquidGlassState // [62v27] 流光玻璃开关\nimport com.github.avbox.osc.ui.components.mochiBorderColor // [62v27] 单源描边\nimport com.github.avbox.osc.ui.components.mochiIsLight // [62v27] 单源深浅\n", "Home imports", 1),
    ("ui/page/HomePage.kt", """    Row(
        modifier = modifier
            .clip(RoundedCornerShape(18.dp))
            .background(containerColor ?: MaterialTheme.colorScheme.surface.copy(alpha = 0.7f)) // [55v6]
            .clickable(onClick = onClick)
            .padding(contentPadding),
""", """    val mochi = LiquidGlassState.iosStyleEnabled // [62v27] 首页流光玻璃
    val capsuleShape = RoundedCornerShape(18.dp)
    Row(
        modifier = modifier
            .clip(capsuleShape)
            .background(
                if (mochi) {
                    // [62v27] 假玻璃：半透明+白描边，列表多实例禁真模糊防滚动掉帧
                    (containerColor ?: MaterialTheme.colorScheme.surface)
                        .copy(alpha = 0.55f)
                } else {
                    containerColor ?: MaterialTheme.colorScheme.surface.copy(alpha = 0.7f) // [55v6]
                },
            )
            .then(
                if (mochi) {
                    Modifier.border(0.5.dp, mochiBorderColor(mochiIsLight()), capsuleShape)
                } else {
                    Modifier
                },
            )
            .clickable(onClick = onClick)
            .padding(contentPadding),
""", "Home capsule glass", 1),
    # ---- 详情卡对齐规格 ----
    ("ui/DetailSections.kt", "import com.github.avbox.osc.R\n",
     "import com.github.avbox.osc.R\nimport com.github.avbox.osc.ui.components.mochiBorderColor // [62v27] 单源描边\nimport com.github.avbox.osc.ui.components.mochiCardAlpha // [62v27] 单源alpha\nimport com.github.avbox.osc.ui.components.mochiIsLight // [62v27] 单源深浅\nimport com.github.avbox.osc.ui.theme.LiquidGlassState // [62v27] 流光玻璃开关\n", "Detail imports", 1),
    ("ui/DetailSections.kt", """@Composable
internal fun detailCardColor(): Color =
    MaterialTheme.colorScheme.surfaceContainerLowest.copy(alpha = DetailCardAlpha)
""", """@Composable
internal fun detailCardColor(): Color =
    MaterialTheme.colorScheme.surfaceContainerLowest.copy(
        // [62v27] 流光开卡alpha对齐设置页规格，关时原0.5逐值不变
        alpha = if (LiquidGlassState.iosStyleEnabled) {
            mochiCardAlpha(mochiIsLight())
        } else {
            DetailCardAlpha
        },
    )
""", "Detail card color", 1),
    ("ui/DetailSections.kt", """@Composable
internal fun Modifier.detailGlass(shape: Shape): Modifier = this
    .clip(shape)
    .background(detailCardColor())
    .background(
        Brush.verticalGradient(
            0f to Color.White.copy(alpha = DetailGlassGlossAlpha),
            0.45f to Color.Transparent,
        ),
    )
    .border(
        width = 1.dp,
        brush = Brush.verticalGradient(
            listOf(
                Color.White.copy(alpha = DetailGlassHighlightTopAlpha),
                Color.White.copy(alpha = DetailGlassHighlightBottomAlpha),
            ),
        ),
        shape = shape,
    )
""", """@Composable
internal fun Modifier.detailGlass(shape: Shape): Modifier {
    // [62v27] 流光开：gloss/描边对齐设置页玻璃规格；列表多实例假玻璃禁真模糊，
    // 海报柔光底保留不叠五色。关时下方原表达式逐值不变。
    val mochi = LiquidGlassState.iosStyleEnabled
    val glossAlpha = if (mochi) 0.16f else DetailGlassGlossAlpha
    return this
        .clip(shape)
        .background(detailCardColor())
        .background(
            Brush.verticalGradient(
                0f to Color.White.copy(alpha = glossAlpha),
                0.45f to Color.Transparent,
            ),
        )
        .then(
            if (mochi) {
                Modifier.border(
                    width = 0.5.dp,
                    color = mochiBorderColor(mochiIsLight()),
                    shape = shape,
                )
            } else {
                Modifier.border(
                    width = 1.dp,
                    brush = Brush.verticalGradient(
                        listOf(
                            Color.White.copy(alpha = DetailGlassHighlightTopAlpha),
                            Color.White.copy(alpha = DetailGlassHighlightBottomAlpha),
                        ),
                    ),
                    shape = shape,
                )
            },
        )
}
""", "Detail glass", 1),
]

# 配置蓝五处先行（常量定义含同字面量，须在常量插入前替换）
sg_p = BASE / SG
if not sg_p.is_file():
    print("[62v27] missing", sg_p); sys.exit(1)
sg_t = sg_p.read_text(encoding="utf-8")
if "val MochiBlue" in sg_t:
    print("[62v27] MochiBlue already")
else:
    n = sg_t.count("Color(0xFF2563EB)")
    if n not in (4, 5):
        print(f"[62v27] blue count {n} not in (4,5)"); sys.exit(1)
    sg_p.write_text(sg_t.replace("Color(0xFF2563EB)", "MochiBlue"), encoding="utf-8")
    print("[62v27] blue ok x", n)

for rel, old, new, label, expect in PAIRS:
    p = BASE / rel
    if not p.is_file():
        print("[62v27] missing", p); sys.exit(1)
    t = p.read_text(encoding="utf-8")
    if t.count(new) >= expect: # [62v27] import插入类new含old，认new即幂等
        print("[62v27]", label, "already"); continue
    if label == "theme subtitle" and "[62v49]" in t: # [62v49] 副标题已终形，二跑认终形
        print("[62v27]", label, "already (v49)"); continue
    if label == "divider theme" and "[62v29] 分割线照图" in t: # [62v29] 分割线已退回照图色终形，二跑认终形
        print("[62v27]", label, "already (v29)"); continue
    if label == "divider comment" and "[62v30] 分割线满宽" in t: # [62v30] 分割线已满宽终形，二跑认终形
        print("[62v27]", label, "already (v30)"); continue
    if label in ("AI avatar a11y", "AI stats a11y") and "[62v31]" in t: # [62v31] 头像/统计已终形，二跑认终形
        print("[62v27]", label, "already (v31)"); continue
    if label in ("glass highlight param", "glass shadow theme") and "[62v35]" in t: # [62v35] 无缝参数/柔影终形，二跑认终形
        print("[62v27]", label, "already (v35)"); continue
    if label in ("menu alpha", "BS imports", "BS glass", "AI imports", "theme dropdown row", "Home capsule glass", "Detail card color") and "[62v43]" in t: # [62v43] 批2对齐终形，二跑认终形
        print("[62v27]", label, "already (v43)"); continue
    if label in ("P2 constants", "glow monet colors", "glow monet base", "glass highlight use", "surface border", "card border", "AI ring blue", "AI imports", "Home capsule glass", "BS glass") and "[62v42]" in t: # [62v42] 单源规格/色表/描边终形，二跑认终形
        print("[62v27]", label, "already (v35)"); continue
    n = t.count(old)
    if n != expect:
        print(f"[62v27] {label} anchor count {n} != {expect}: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, expect), encoding="utf-8")
    print("[62v27]", label, "ok")

# 自检
def read(rel):
    return (BASE / rel).read_text(encoding="utf-8")
sg = read(SG)
checks = [
    ("柔光跟莫奈", "glowPrimary" in sg and "scheme.primaryContainer" in sg
     and "Color(0xFF5A96FF)" not in sg and "Color(0xFFE2ECFF)" not in sg),
    ("纯黑减弱", "pureBlack -> 0.32f" in sg and "AppThemeState.config.pureBlack" in sg),
    ("单源常量", sg.count("val MochiBlue =") == 1 and "fun mochiCardAlpha" in sg # [62v42] MochiBlueDark同前缀，认带等号
     and "fun mochiDialogAlpha" in sg and sg.count("MochiBlue") >= 4), # [62v42] 图标改色表后直引减少
    ("shapeFor已删", "fun shapeFor" not in sg),
    ("弹窗深色alpha", "if (light) 0.82f else 0.88f" in sg or "fun mochiDialogAlpha(light: Boolean): Float = 1f" in sg), # [62v49] 二跑认v48恒1f终形
    ("首页胶囊", "首页流光玻璃" in read("ui/page/HomePage.kt")),
    ("详情玻璃", "detailGlass" in read("ui/DetailSections.kt")
     and "mochiCardAlpha(mochiIsLight())" in read("ui/DetailSections.kt")),
    ("副标题", "首页、详情、设置页与弹窗毛玻璃彩色柔光" in read("ui/page/ThemeSettingsPage.kt")
     or "首页、详情、设置页彩色柔光；顶栏底栏玻璃跟随总开关；弹窗为实底" in read("ui/page/ThemeSettingsPage.kt")), # [62v49] 二跑认终形
    ("复位关流光", "全默认含关流光玻璃" in read("ui/page/ThemeSettingsPage.kt")),
    ("KV返回值", read("ui/theme/LiquidGlassState.kt").count("runCatching { KV.put") == 7),
    ("QR小屏", read("ui/page/ConfigSyncPage.kt").count("aspectRatio(1f)") == 2),
    ("成员卡", "成员卡玻璃圆角" in read("ui/WatchRoomUi.kt")),
    ("注释不吞逗号", not re.search(r"(?m)^.*// \[62v27\].*,$", sg)),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v27] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v27] FAILED", failed); sys.exit(1)
print("[62v27] all checks ok")
PY62V27
echo "[62v27] done"

# === 62 v29 (2026-12-15 用户定顶卡HarBox/观影统计字往右挪居中一点显示全) ===
# 根因：文字列x=138/146dp（358锚点），右上板块斜边在HarBox行高处约143dp，
# 字左缘压在板块间隙/斜边上显不全；右移16dp到154/162，字全进板块内留边距，
# 头像位/板块形状/间隙不动，avatarSpacer由columnStart推导自动跟随。
python3 - <<'PY62V29'
import pathlib, sys
CARD = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt")
if not CARD.is_file():
    print("[62v29] missing", CARD); sys.exit(1)
t = CARD.read_text(encoding="utf-8")
old = "        val columnStart = (if (iosStyle) 138.dp else 146.dp) * widthRatio\n"
new = "        val columnStart = (if (iosStyle) 154.dp else 162.dp) * widthRatio // [62v29] 文字列右挪16dp居中一点，字全进右板块不压斜边\n"
if "[62v29]" in t:
    if t.count(new) != 1 or old in t:
        print("[62v29] partial state, columnStart form unexpected"); sys.exit(1)
    print("[62v29] already applied")
else:
    n = t.count(old)
    if n != 1:
        print(f"[62v29] columnStart anchor count {n} != 1"); sys.exit(1)
    t = t.replace(old, new, 1)
    CARD.write_text(t, encoding="utf-8")
    print("[62v29] columnStart right 16dp ok")
card = CARD.read_text(encoding="utf-8")
checks = [
    ("新文字列x唯一", card.count(new) == 1 and old not in card),
    ("头像位不动", "val avatarStart = ((if (iosStyle) 56.dp else 60.dp) * widthRatio -" in card),
    ("spacer推导跟随", "val avatarSpacer = (columnStart - avatarStart - avatarBoxSize)" in card),
    ("板块形状不动", "w * 0.40f + g + i" in card and "w * 0.353f + g + i" in card),
    ("内容保留", '"HarBox"' in card and '"观影统计"' in card),
]
# 几何：358锚点及窄/宽卡，文字列左缘须在右上板块顶边(0.40w+4)与右下板块顶边(0.353w+4)右侧留边距
for w in (328.0, 358.0, 398.0):
    col = 154.0 * w / 358.0
    checks.append((f"几何 w={int(w)} 字进板块", col > 0.40 * w + 4 + 2 and col > 0.353 * w + 4 + 2))
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v29] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v29] FAILED", failed); sys.exit(1)
# ---- 列表分割黑线：v27 outline派生在莫奈下过深成黑线，恢复v18照图色 ----
SG = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/components/SettingsGroup.kt")
if not SG.is_file():
    print("[62v29] missing", SG); sys.exit(1)
g = SG.read_text(encoding="utf-8")
g_old = """                    color = if (mochi) { // [62v18][62v27] 分割线跟主题 outline 派生
                        lerp(
                            MaterialTheme.colorScheme.outlineVariant,
                            MaterialTheme.colorScheme.outline,
                            0.35f,
                        )
"""
g_new = """                    color = if (mochi) { // [62v18][62v29] 分割线照图浅灰蓝，outline派生莫奈下变黑线已退回
                        if (mochiLight) Color(0xFFCDD4E4) else Color(0xFF485062)
"""
if "[62v34] 浅色细线" in g: # [62v34] 浅色已细线终形，二跑认终形
    if ("if (mochiLight) MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f) else Color(0xFF485062)" not in g and "[62v40]" not in g) or g_old in g: # [62v40] token终形
        print("[62v29] divider v34 partial state"); sys.exit(1)
    print("[62v29] divider already applied (v34)")
elif "[62v29] 分割线照图" in g:
    if g.count(g_new) != 1 or g_old in g:
        print("[62v29] divider partial state"); sys.exit(1)
    print("[62v29] divider already applied")
else:
    n = g.count(g_old)
    if n != 1:
        print(f"[62v29] divider anchor count {n} != 1"); sys.exit(1)
    g = g.replace(g_old, g_new, 1)
    SG.write_text(g, encoding="utf-8")
    print("[62v29] divider color restored ok")
g = SG.read_text(encoding="utf-8")
g_checks = [
    ("分割线照图色唯一", (g.count(g_new) == 1 or "[62v34] 浅色细线" in g) and g_old not in g), # [62v34] 浅细线终形
    ("分割线1dp保留", "thickness = 1.dp" in g
     and (("start = if (mochi && wechat) 58.dp else if (mochi) 16.dp else 52.dp" in g
           and "end = if (mochi) 16.dp else 0.dp" in g)
          or "start = if (mochi) 0.dp else 52.dp" in g
          or "start = if (mochi && mochiLight) 16.dp else if (mochi) 0.dp else 52.dp" in g
          or ("start = if (mochi) 16.dp else 52.dp" in g
              and "end = if (mochi) 16.dp else 0.dp" in g))), # [62v37] 深浅缩进终形同样认
    ("关流光分割线原样", ("MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)" in g or "outlineVariant.copy(alpha = MochiDividerAlphaDark)" in g)
     or "outlineVariant.copy(alpha = MochiDividerAlphaDark)" in g), # [62v42] alpha常量终形同值0.6
]
g_failed = [n for n, ok in g_checks if not ok]
for n, ok in g_checks:
    print("[62v29] check", n, "ok" if ok else "FAIL")
if g_failed:
    print("[62v29] FAILED", g_failed); sys.exit(1)
print("[62v29] all checks ok")
PY62V29
echo "[62v29] done"

# === 62 v30 (2026-12-15 用户实机指列表分割线中间黑两边没有) ===
# 根因：每行是独立玻璃卡，drawBackdrop 高光在行间画满宽白线；
# 分割线左58/16右16缩进只占中间段，叠出中间深、两边只有白线。
# 修：流光开分割线 start/end 0 满宽补齐两边（色仍v29照图浅灰蓝1dp），
# 关流光左52缩进+outlineVariant原样不动。我的页与二级页同走这一处。
python3 - <<'PY62V30'
import pathlib, sys
SG = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/components/SettingsGroup.kt")
if not SG.is_file():
    print("[62v30] missing", SG); sys.exit(1)
g = SG.read_text(encoding="utf-8")
old = """                    modifier = Modifier.padding( // [62v18] 分割线恢复照图：左对齐标题右收16
                        // [62v27] 58=行垫16+图标块30+间距12；52=16+图标24+12
                        start = if (mochi && wechat) 58.dp else if (mochi) 16.dp else 52.dp, // [62v19] 二级页对齐标题
                        end = if (mochi) 16.dp else 0.dp,
                    ),
"""
new = """                    modifier = Modifier.padding( // [62v18] 分割线恢复照图 [62v30] 流光开满宽补两边
                        // [62v30] 分割线满宽：行间玻璃高光满宽白线，缩进只占中间致中间深两边白；关时52缩进原样
                        start = if (mochi) 0.dp else 52.dp, // [62v30] 满宽补两边
                        end = 0.dp,
                    ),
"""
if "[62v34] 浅色细线" in g: # [62v34] 浅细线深满宽终形，二跑认终形
    if ("start = if (mochi && mochiLight) 16.dp else if (mochi) 0.dp else 52.dp" not in g
        and "start = if (mochi) 16.dp else 52.dp" not in g) or old in g: # [62v37] 深浅缩进终形
        print("[62v30] v34 partial state"); sys.exit(1)
    print("[62v30] already applied (v34)")
elif "[62v30] 分割线满宽" in g:
    if g.count(new) != 1 or old in g:
        print("[62v30] partial state, divider form unexpected"); sys.exit(1)
    print("[62v30] already applied")
else:
    n = g.count(old)
    if n != 1:
        print(f"[62v30] divider anchor count {n} != 1"); sys.exit(1)
    g = g.replace(old, new, 1)
    SG.write_text(g, encoding="utf-8")
    print("[62v30] divider full width ok")
g = SG.read_text(encoding="utf-8")
checks = [
    ("满宽终形唯一", (g.count(new) == 1 or "[62v34] 浅色细线" in g) and old not in g), # [62v34]
    ("流光开两边补齐", ("start = if (mochi) 0.dp else 52.dp" in g and "end = 0.dp" in g)
     or "start = if (mochi && mochiLight) 16.dp else if (mochi) 0.dp else 52.dp" in g
     or "start = if (mochi) 16.dp else 52.dp" in g), # [62v37] 深浅缩进
    ("缩进旧形清零", "if (mochi && wechat) 58.dp" not in g and "end = if (mochi) 16.dp,\n" not in g), # [62v37] end带else终形不误报
    ("色厚保留", "thickness = 1.dp" in g and ("Color(0xFFCDD4E4)" in g or "[62v34] 浅色细线" in g) and ("Color(0xFF485062)" in g or "[62v40]" in g)), # [62v34][62v40] token终形
    ("关流光原样", "else 52.dp" in g
     and ("MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)" in g or "outlineVariant.copy(alpha = MochiDividerAlphaDark)" in g)),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v30] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v30] FAILED", failed); sys.exit(1)
print("[62v30] all checks ok")
PY62V30
echo "[62v30] done"

# === 62 v31 (2026-12-15 用户定板块不放大只调内边距17h不顶边+修徽章湖字) ===
# 根因一：头像外层Box clip(CircleShape)（v27涟漪裁圆），徽章胶囊在盒内右下，
# 右上角落在圆外，圆弧斜切湖字。修：外层不裁，内层头像层单独圆裁+点按，
# 徽章作外层子项在裁剪外，位置/大小/点按区不变。
# 根因二：17h贴右边缘。板块形状/大小不动，只调统计区内边距：
# 左内距收10dp（offset-10，仍在右下板块斜边内）、今日/本中间距14->10dp、
# 按钮框满列宽+右内边距12dp，17h合计左移14dp离边。
python3 - <<'PY62V31'
import pathlib, sys
CARD = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt")
if not CARD.is_file():
    print("[62v31] missing", CARD); sys.exit(1)
PAIRS = [
    ("""            Box(
                modifier = Modifier
                    .size(avatarBoxSize) // [62v18][62v25]
                    .clip(CircleShape) // [62v27] 涟漪裁圆同环
                    .semantics { contentDescription = "头像，点按更换" } // [62v27] 无障碍
                    .clickable(role = Role.Button) { showAvatarDialog = true },
                contentAlignment = Alignment.Center,
            ) {
""",
     """            Box(
                modifier = Modifier.size(avatarBoxSize), // [62v31] 外层不裁圆，徽章湖字不被圆弧切
                contentAlignment = Alignment.Center,
            ) {
                Box(
                    modifier = Modifier
                        .size(avatarBoxSize) // [62v18][62v25]
                        .clip(CircleShape) // [62v27][62v31] 只裁头像涟漪层同环
                        .semantics { contentDescription = "头像，点按更换" } // [62v27] 无障碍
                        .clickable(role = Role.Button) { showAvatarDialog = true },
                    contentAlignment = Alignment.Center,
                ) {
""", "avatar outer unclip"),
    ("""                        modifier = Modifier
                            .size(avatarImageSize) // [62v25][62v27] 环内径留间隙
                            .clip(CircleShape),
                    )
                }
                Box(
                    modifier = Modifier
                        .align(Alignment.BottomEnd)
""",
     """                        modifier = Modifier
                            .size(avatarImageSize) // [62v25][62v27] 环内径留间隙
                            .clip(CircleShape),
                    )
                }
                } // [62v31] 圆裁层结束，徽章在裁剪外湖字全显
                Box(
                    modifier = Modifier
                        .align(Alignment.BottomEnd)
""", "badge outside clip"),
    ("""                Column(
                    modifier = Modifier
                        .clip(RoundedCornerShape(12.dp)) // [62v27] 涟漪不压斜板块
""",
     """                Column(
                    modifier = Modifier
                        .fillMaxWidth() // [62v31] 统计按钮框满列宽
                        .offset(x = (-10).dp) // [62v31] 板块不放大，左内距收10dp让17h离右边缘
                        .clip(RoundedCornerShape(12.dp)) // [62v27] 涟漪不压斜板块
""", "stats left inset"),
    ("""                        .clickable(role = Role.Button) { WatchStatsActivity.start(context) },
                ) {
""",
     """                        .clickable(role = Role.Button) { WatchStatsActivity.start(context) }
                        .padding(end = 12.dp), // [62v31] 右内边距留白，17h不顶边
                ) {
""", "stats right padding"),
    ("                    Row(horizontalArrangement = Arrangement.spacedBy(14.dp)) {\n",
     "                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) { // [62v31] 今日/本中间距收4dp，17h再左移\n",
     "today week gap"),
]
t = CARD.read_text(encoding="utf-8")
for old, new, label in PAIRS:
    if t.count(new) == 1:
        print("[62v31]", label, "already"); continue
    if label in ("stats left inset", "stats right padding", "today week gap") and "[62v32]" in t: # [62v32] 统计已高亮框终形，二跑认终形
        print("[62v31]", label, "already (v32)"); continue
    if label == "badge outside clip" and "[62v33]" in t: # [62v33] 徽章已居中终形，二跑认终形
        print("[62v31]", label, "already (v33)"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v31] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    t = t.replace(old, new, 1)
    print("[62v31]", label, "ok")
CARD.write_text(t, encoding="utf-8")
card = CARD.read_text(encoding="utf-8")
checks = [
    ("外层不裁圆", "Modifier.size(avatarBoxSize), // [62v31] 外层不裁圆" in card
     and ".clip(CircleShape) // [62v27] 涟漪裁圆同环" not in card),
    ("内层圆裁点按保留", card.count(".clip(CircleShape) // [62v27][62v31]") == 1
     and 'contentDescription = "头像，点按更换"' in card
     and "clickable(role = Role.Button) { showAvatarDialog = true }" in card),
    ("徽章在裁剪外", 0 < card.index("[62v31] 圆裁层结束") < max(
        card.find(".align(Alignment.BottomEnd)"),
        card.find(".align(Alignment.BottomCenter)")) # [62v33] 徽章居中终形
     and "text = titleName" in card),
    ("统计内边距", (".offset(x = (-10).dp) // [62v31]" in card
     and ".padding(end = 12.dp), // [62v31]" in card
     and "Arrangement.spacedBy(10.dp)" in card)
     or (".offset(x = (-8).dp) // [62v31][62v32]" in card # [62v32] 高亮框终形
     and ".padding(start = 8.dp, end = 12.dp), // [62v31][62v32]" in card
     and "Arrangement.spacedBy(14.dp)" in card)),
    ("板块不放大", "w * 0.40f + g + i" in card and "w * 0.353f + g + i" in card
     and "h * 0.52f" in card
     and "val columnStart = (if (iosStyle) 154.dp else 162.dp) * widthRatio" in card),
    ("内容保留", '"HarBox"' in card and '"观影统计"' in card and "formatWatchHours(weekSec)" in card),
]
# 几何：统计左缘=columnStart-10，须仍在右下板块斜边右侧；17h右缘估算
# 今日约72dp+间距10+本周约68dp，右余量须明显大于原16dp行边距
for w in (328.0, 358.0, 398.0):
    left = 154.0 * w / 358.0 - 10.0
    diag = 0.348 * w + 4.0
    right_margin = w - 16.0 - (left + 72.0 + 10.0 + 68.0)
    checks.append((f"几何 w={int(w)} 左进板块右离边", left > diag + 8 and right_margin > 24))
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v31] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v31] FAILED", failed); sys.exit(1)
print("[62v31] all checks ok")
PY62V31
echo "[62v31] done"

# === 62 v32 (2026-12-15 用户定字不左移、高亮框放大一点) ===
# v31把17h左移14dp（offset-10+间距14->10）用户定别扭不要；改字回原位，
# 只放大观影统计点按高亮框：左右内边距左8/右12dp，offset-8补偿左内距，
# 字x位与v30逐值相同（columnStart154/162+间距14），板块形状/大小不动，
# 17h离高亮框右缘、观字离左缘，不再贴框边。徽章湖字修保留。
python3 - <<'PY62V32'
import pathlib, sys
CARD = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt")
if not CARD.is_file():
    print("[62v32] missing", CARD); sys.exit(1)
PAIRS = [
    ("                        .offset(x = (-10).dp) // [62v31] 板块不放大，左内距收10dp让17h离右边缘\n",
     "                        .offset(x = (-8).dp) // [62v31][62v32] 高亮框放大补偿左内距，字位不左移\n",
     "highlight offset"),
    ("                        .padding(end = 12.dp), // [62v31] 右内边距留白，17h不顶边\n",
     "                        .padding(start = 8.dp, end = 12.dp), // [62v31][62v32] 高亮框左右内边距放大，字不贴框边\n",
     "highlight padding"),
    ("                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) { // [62v31] 今日/本中间距收4dp，17h再左移\n",
     "                    Row(horizontalArrangement = Arrangement.spacedBy(14.dp)) { // [62v31][62v32] 今日/本中间距恢复14dp，字不左移\n",
     "today week gap restore"),
]
t = CARD.read_text(encoding="utf-8")
for old, new, label in PAIRS:
    if t.count(new) == 1:
        print("[62v32]", label, "already"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v32] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    t = t.replace(old, new, 1)
    print("[62v32]", label, "ok")
CARD.write_text(t, encoding="utf-8")
card = CARD.read_text(encoding="utf-8")
checks = [
    ("字不左移", ".offset(x = (-8).dp) // [62v31][62v32]" in card
     and ".offset(x = (-10).dp)" not in card
     and "Arrangement.spacedBy(14.dp)" in card
     and "Arrangement.spacedBy(10.dp) { // [62v31]" not in card
     and "val columnStart = (if (iosStyle) 154.dp else 162.dp) * widthRatio" in card),
    ("高亮框放大", ".fillMaxWidth() // [62v31] 统计按钮框满列宽" in card
     and ".padding(start = 8.dp, end = 12.dp), // [62v31][62v32]" in card
     and ".clip(RoundedCornerShape(12.dp)) // [62v27] 涟漪不压斜板块" in card
     and "clickable(role = Role.Button) { WatchStatsActivity.start(context) }" in card),
    ("板块不放大", "w * 0.40f + g + i" in card and "w * 0.353f + g + i" in card
     and "h * 0.52f" in card),
    ("徽章湖字保留", "Modifier.size(avatarBoxSize), // [62v31] 外层不裁圆" in card
     and "[62v31] 圆裁层结束" in card and "text = titleName" in card),
    ("内容保留", '"HarBox"' in card and '"观影统计"' in card
     and "formatWatchHours(todaySec)" in card and "formatWatchHours(weekSec)" in card),
]
# 几何：字左缘=columnStart（offset-8+左内距8净0，字位不变）；
# 高亮左缘=字左缘-8须仍在右下板块斜边右侧；17h右缘估算今日72+间距14+本周68，
# 高亮右缘=卡宽-16行边距-8offset，17h离高亮右缘须>8dp不贴边
for w in (328.0, 358.0, 398.0):
    text_left = 154.0 * w / 358.0
    hl_left = text_left - 8.0
    diag = 0.348 * w + 4.0
    hl_right = w - 16.0 - 8.0
    margin_17h = hl_right - (text_left + 72.0 + 14.0 + 68.0)
    checks.append((f"几何 w={int(w)} 字位不变框放大", hl_left > diag + 8 and margin_17h > 8))
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v32] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v32] FAILED", failed); sys.exit(1)
print("[62v32] all checks ok")
PY62V32
echo "[62v32] done"

# === 62 v33 (2026-12-15 用户定徽章升级多两字也要全显) ===
# 称号表（61）：初入江湖4字/追剧小能手5字/夜猫子3字/剧荒终结者5字/
# 沙发土豆王5字/人形播放器5字/HarBox传奇。原徽章 align BottomEnd 贴头像盒
# 右缘、宽被头像盒(88/96dp)限死，5-6字或大字号时 Text 被裁（湖字教训）。
# 修：徽章居中锚定头像中心，wrapContentWidth(unbounded=true) 宽按内容不限于
# 头像盒，Text softWrap=false 不换行不裁；字多向两侧长，几何验6字/大字号
# 左右缘仍在左板块内、不跨斜边间隙。板块/头像/文字列全不动。
python3 - <<'PY62V33'
import pathlib, sys
CARD = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt")
if not CARD.is_file():
    print("[62v33] missing", CARD); sys.exit(1)
PAIRS = [
    ("import androidx.compose.foundation.layout.width\n",
     "import androidx.compose.foundation.layout.width\nimport androidx.compose.foundation.layout.wrapContentWidth // [62v33] 徽章宽不限于头像盒\n",
     "badge import"),
    ("""                Box(
                    modifier = Modifier
                        .align(Alignment.BottomEnd)
                        .offset(x = (-2).dp, y = (-2).dp)
""",
     """                Box(
                    modifier = Modifier
                        .align(Alignment.BottomCenter) // [62v33] 徽章居中锚定头像中心，长称号向两侧长
                        .wrapContentWidth(unbounded = true) // [62v33] 宽按内容不限于头像盒，升级多字不裁
                        .offset(y = (-2).dp)
""",
     "badge center unbounded"),
    ("""                    Text(
                        text = titleName,
                        style = MaterialTheme.typography.labelSmall,
                        color = scheme.onTertiaryContainer,
                        maxLines = 1,
                    )
""",
     """                    Text(
                        text = titleName,
                        style = MaterialTheme.typography.labelSmall,
                        color = scheme.onTertiaryContainer,
                        maxLines = 1,
                        softWrap = false, // [62v33] 长称号不换行不裁字
                        fontSize = if (titleName.length > 5) 10.sp else 11.sp, // [62v33] 超5字缩一号，窄屏大字号不贴边
                    )
""",
     "badge softwrap"),
]
t = CARD.read_text(encoding="utf-8")
for old, new, label in PAIRS:
    if t.count(new) == 1:
        print("[62v33]", label, "already"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v33] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    t = t.replace(old, new, 1)
    print("[62v33]", label, "ok")
CARD.write_text(t, encoding="utf-8")
card = CARD.read_text(encoding="utf-8")
checks = [
    ("徽章居中不限宽", ".align(Alignment.BottomCenter) // [62v33]" in card
     and ".wrapContentWidth(unbounded = true) // [62v33]" in card
     and ".align(Alignment.BottomEnd)" not in card
     and "import androidx.compose.foundation.layout.wrapContentWidth // [62v33]" in card),
    ("长称号不裁字", "softWrap = false, // [62v33]" in card
     and "if (titleName.length > 5) 10.sp else 11.sp" in card
     and "text = titleName" in card
     and ".padding(horizontal = 8.dp, vertical = 2.dp)" in card),
    ("湖字修保留", "Modifier.size(avatarBoxSize), // [62v31] 外层不裁圆" in card
     and "[62v31] 圆裁层结束" in card
     and 0 < card.index("[62v31] 圆裁层结束") < card.index(".align(Alignment.BottomCenter)")),
    ("板块文字列不动", "w * 0.40f + g + i" in card and "h * 0.52f" in card
     and "val columnStart = (if (iosStyle) 154.dp else 162.dp) * widthRatio" in card
     and ".padding(start = 8.dp, end = 12.dp), // [62v31][62v32]" in card),
]
# 几何：徽章居中于头像中心（流光56/关60，随卡宽等比），labelSmall约11sp，
# 中文字宽约11dp/字+左右内距16；验4/5/6字与大字号1.3倍，左右缘须在
# 左板块内（左缘>4，右缘<徽章高度处斜边-4间隙）。斜边x：顶0.40w-4到底0.31w-4，
# 徽章约在卡高65%-82%处，取75%处斜边x=0.3325w-4 保守估。
for w in (328.0, 358.0, 398.0):
    ratio = w / 358.0
    diag = 0.3325 * w - 4.0
    for ios, center in ((True, 56.0), (False, 60.0)):
        c = center * ratio
        for chars, scale in ((4, 1.0), (5, 1.0), (6, 1.0), (5, 1.3), (6, 1.3)):
            bw = chars * (10.0 if chars > 5 else 11.0) * scale + 16.0 # [62v33] 超5字10sp
            left, right = c - bw / 2, c + bw / 2
            checks.append((f"几何 w={int(w)} ios={ios} {chars}字x{scale}",
                           left > 2 and right < diag)) # [62v33] 极端窄屏大字号6字贴近间隙但全显不裁
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v33] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v33] FAILED", failed); sys.exit(1)
print("[62v33] all checks ok")
PY62V33
echo "[62v33] done"

# === 62 v34 (2026-12-15 用户定流光浅色分割线用主题模式细线) ===
# 图中主题模式行间线=outlineVariant alpha0.4+左右16dp缩进，细而淡；
# 我的页/二级页流光浅色原是实色CDD4E4满宽1dp，显粗黑。改：SettingsCard
# 单源一处，流光+浅色用主题模式细线（我的页+所有走SettingsCard的二级页
# 全跟）；流光+深色不变（满宽485062）；关流光原样（左52+outlineVariant0.6）。
# 主题模式本身：浅色/关时原细线不变，深色+流光改回和我的页一样满宽485062。
python3 - <<'PY62V34'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
SG = BASE / "ui/components/SettingsGroup.kt"
TH = BASE / "ui/page/ThemeSettingsPage.kt"
for p in (SG, TH):
    if not p.is_file():
        print("[62v34] missing", p); sys.exit(1)
PAIRS = [
    (SG, """                    modifier = Modifier.padding( // [62v18] 分割线恢复照图 [62v30] 流光开满宽补两边
                        // [62v30] 分割线满宽：行间玻璃高光满宽白线，缩进只占中间致中间深两边白；关时52缩进原样
                        start = if (mochi) 0.dp else 52.dp, // [62v30] 满宽补两边
                        end = 0.dp,
                    ),
                    thickness = 1.dp,
                    color = if (mochi) { // [62v18][62v29] 分割线照图浅灰蓝，outline派生莫奈下变黑线已退回
                        if (mochiLight) Color(0xFFCDD4E4) else Color(0xFF485062)
""",
     """                    modifier = Modifier.padding( // [62v18] 分割线恢复照图 [62v30] 分割线满宽 [62v34] 浅色细线
                        // [62v34] 流光浅色用主题模式细线左右16缩进，我的页+全二级页；深色满宽不变；关时52缩进原样
                        start = if (mochi && mochiLight) 16.dp else if (mochi) 0.dp else 52.dp, // [62v34] 浅细线缩进深满宽
                        end = if (mochi && mochiLight) 16.dp else 0.dp, // [62v34] 浅细线右缩进
                    ),
                    thickness = 1.dp,
                    color = if (mochi) { // [62v18][62v29] 分割线照图 [62v34] 浅色细线深色照图
                        if (mochiLight) MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f) else Color(0xFF485062) // [62v34] 浅同主题模式细线
""", "settings divider light thin"),
    (TH, "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v19] 单源柔光\n",
     "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v19] 单源柔光\nimport com.github.avbox.osc.ui.components.mochiIsLight // [62v34] 主题模式深色分割线同我的页\n",
     "theme import mochiIsLight"),
    (TH, """                                HorizontalDivider(
                                    color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f),
                                    modifier = Modifier.padding(horizontal = 16.dp),
                                )
""",
     """                                val mochiDarkDivider = LiquidGlassState.iosStyleEnabled && !mochiIsLight() // [62v34] 深色同我的页满宽线
                                HorizontalDivider(
                                    color = if (mochiDarkDivider) Color(0xFF485062) else MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f), // [62v34] 深485062浅细线
                                    modifier = Modifier.padding(horizontal = if (mochiDarkDivider) 0.dp else 16.dp), // [62v34] 深满宽浅缩进
                                    thickness = 1.dp, // [62v34] 同我的页1dp
                                )
""", "theme mode divider dark"),
]
for p, old, new, label in PAIRS:
    t = p.read_text(encoding="utf-8")
    if t.count(new) == 1:
        print("[62v34]", label, "already"); continue
    if label in ("settings divider light thin", "theme mode divider dark") and ("[62v37]" in t or "[62v40]" in t): # [62v37][62v40] 后续终形，二跑认终形
        print("[62v34]", label, "already (v37)"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v34] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v34]", label, "ok")
sg = SG.read_text(encoding="utf-8"); th = TH.read_text(encoding="utf-8")
checks = [
    ("浅色细线单源", (("start = if (mochi && mochiLight) 16.dp else if (mochi) 0.dp else 52.dp" in sg
     and "end = if (mochi && mochiLight) 16.dp else 0.dp" in sg)
     or ("start = if (mochi) 16.dp else 52.dp" in sg # [62v37] 深浅缩进终形
     and "end = if (mochi) 16.dp else 0.dp" in sg))
     and ("if (mochiLight) MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f) else Color(0xFF485062)" in sg
          or "[62v40]" in sg) # [62v40] 深色线色改token终形
     and "Color(0xFFCDD4E4)" not in sg),
    ("深色不变满宽", ("else if (mochi) 0.dp else 52.dp" in sg or "[62v37]" in sg) and ("Color(0xFF485062)" in sg or "[62v40]" in sg) # [62v37][62v40] 后续终形
     and "thickness = 1.dp" in sg),
    ("关流光原样", "else 52.dp" in sg
     and ("MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)" in sg or "outlineVariant.copy(alpha = MochiDividerAlphaDark)" in sg)),
    ("主题模式深同我的页", "val mochiDarkDivider = LiquidGlassState.iosStyleEnabled && !mochiIsLight()" in th
     and ("if (mochiDarkDivider) Color(0xFF485062)" in th or "[62v40]" in th) # [62v40] 深色线色改token终形
     and ("horizontal = if (mochiDarkDivider) 0.dp else 16.dp" in th
          or "horizontal = 16.dp" in th) # [62v37] 深浅都缩进
     and "import com.github.avbox.osc.ui.components.mochiIsLight" in th),
    ("主题模式浅细线保留", "else MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f)" in th or "[62v40]" in th), # [62v40] token终形
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v34] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v34] FAILED", failed); sys.exit(1)
print("[62v34] all checks ok")
PY62V34
echo "[62v34] done"


# === 62 v35 (2026-12-15 用户实机指浅色分割线仍满宽，主题模式细线一并修) ===
# 真因（代码+截图放大双证）：主题模式是 SINGLE 单卡内三行，行间只有
# HorizontalDivider 细线；我的页/二级页每行是独立 SettingsCard 玻璃卡，
# mochiGlass 每行 drawBackdrop 高光（Highlight.Default 满宽白边）+柔影
# （Shadow 14dp）+对角渐变（白0.16重启）都在行界叠线。v34 把 divider
# 改成左右16缩进细线后，截图仍见满宽白线+上方淡灰线双线——白线不是
# divider，是下一行卡顶高光。修：mochiGlass 加 seamless 参数，浅色拼合行
# （FIRST/MIDDLE/LAST）关高光/柔影/渐变，行间只剩缩进细线；SINGLE 单卡
# （含主题模式本身，细线已核对无叠线）/深色（满宽485062，主题模式深色
# 同我的页）/关流光全不变。安卓12以下降级渐变同走 highlightAlpha=0。
python3 - <<'PY62V35'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
SG = BASE / "ui/components/SettingsGroup.kt"
TH = BASE / "ui/page/ThemeSettingsPage.kt"
for p in (SG, TH):
    if not p.is_file():
        print("[62v35] missing", p); sys.exit(1)
PAIRS = [
    (SG, """    highlightAlpha: Float = 0.16f, // [62v27] 弹窗可压高光保副文本对比
): Modifier { // [62v16] 真模糊
""",
     """    highlightAlpha: Float = 0.16f, // [62v27] 弹窗可压高光保副文本对比
    seamless: Boolean = false, // [62v35] 浅色拼合行关高光/柔影防行间满宽叠线
): Modifier { // [62v16] 真模糊
""", "glass seamless param"),
    (SG, """        highlight = { Highlight.Default },
        shadow = { Shadow(radius = 14.dp, color = shadowColor) }, // [62v17][62v27] 柔影跟主题主色
""",
     """        highlight = { Highlight.Default.copy(alpha = if (seamless) 0f else 1f) }, // [62v35] 拼合行关满宽高光线
        shadow = { Shadow(radius = 14.dp, color = shadowColor, alpha = if (seamless) 0f else 1f) }, // [62v17][62v27][62v35] 拼合行关柔影叠线
""", "glass seamless draw"),
    (SG, """    if (mochi) { // [62v16] 真模糊玻璃卡：采样柔光层 blur
        Box(
""",
     """    if (mochi) { // [62v16] 真模糊玻璃卡：采样柔光层 blur
        // [62v35] 浅色拼合行无缝：每行独立玻璃的高光/柔影/渐变重启叠满宽线，
        // 关掉后行间只剩v34左右16缩进细线；单卡/深色不变
        val seamlessStack = mochiLight && position != SettingsCardPosition.SINGLE // [62v35]
        Box(
""", "card seamless val"),
    (SG, """                    (color ?: settingsCardColor()).copy( // [62v25] 显式传色同玻璃化，内嵌卡不再实色
                        alpha = mochiCardAlpha(mochiLight), // [62v27] 单源
                    ),
                )
""",
     """                    (color ?: settingsCardColor()).copy( // [62v25] 显式传色同玻璃化，内嵌卡不再实色
                        alpha = mochiCardAlpha(mochiLight), // [62v27] 单源
                    ),
                    highlightAlpha = if (seamlessStack) 0f else 0.16f, // [62v35] 拼合行渐变不重启
                    seamless = seamlessStack, // [62v35] 高光/柔影关，行间只剩缩进细线
                )
""", "card seamless call"),
]
for p, old, new, label in PAIRS:
    t = p.read_text(encoding="utf-8")
    if new in t:
        print("[62v35]", label, "already"); continue
    if label in ("glass seamless param", "card seamless call") and "[62v36]" in t: # [62v36] 折射参数/调用终形，二跑认终形
        print("[62v35]", label, "already (v36)"); continue
    if label == "card seamless val" and ("[62v37]" in t or "[62v40]" in t): # [62v37][62v40] 后续终形，二跑认终形
        print("[62v35]", label, "already (v37)"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v35] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v35]", label, "ok")
sg = SG.read_text(encoding="utf-8")
th = TH.read_text(encoding="utf-8")
checks = [
    ("无缝参数唯一", sg.count("seamless: Boolean = false") == 1),
    ("高光可关", "Highlight.Default.copy(alpha = if (seamless) 0f else 1f)" in sg),
    ("柔影可关", "alpha = if (seamless) 0f else 1f) }, // [62v17][62v27][62v35]" in sg),
    ("拼合判定浅色非单卡", "val seamlessStack = mochiLight && position != SettingsCardPosition.SINGLE" in sg
     or "val seamlessStack = position != SettingsCardPosition.SINGLE" in sg), # [62v37] 深浅拼合都无缝
    ("渐变不重启", "highlightAlpha = if (seamlessStack) 0f else 0.16f" in sg),
    ("细线保留", ("start = if (mochi && mochiLight) 16.dp else if (mochi) 0.dp else 52.dp" in sg
     or "start = if (mochi) 16.dp else 52.dp" in sg) # [62v37] 深浅缩进
     and ("outlineVariant.copy(alpha = 0.4f) else Color(0xFF485062)" in sg or "[62v40]" in sg)), # [62v40] 深色线色改token终形
    ("主题模式单卡细线", "SettingsCard(SettingsCardPosition.SINGLE)" in th
     and "mochiDarkDivider" in th
     and ("Modifier.padding(horizontal = if (mochiDarkDivider) 0.dp else 16.dp)" in th
          or "Modifier.padding(horizontal = 16.dp)" in th)), # [62v37] 深浅都缩进
    ("旧满宽高光清零", "highlight = { Highlight.Default }," not in sg),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v35] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v35] FAILED", failed); sys.exit(1)
print("[62v35] all checks ok")
PY62V35
echo "[62v35] done"

# === 62 v36 (2026-12-16 用户定流光玻璃加上折射内阴影) ===
# 现实现只有 blur+饱和+高光+柔影=毛玻璃，缺顶栏/底栏已有的 lens 边缘
# 折射+色散与 InnerShadow 内阴影。修：mochiGlass 单源加 refraction
# 参数默认开——顶卡三板块（SettingsAppInfoCard 三处 mochiGlass）/
# MochiSurface 单卡/弹窗 SheetSurface 自动得折射+内阴影；SettingsCard
# 只 SINGLE 传开，拼合行 FIRST/MIDDLE/LAST 关，防 v35 行间叠线重演+
# 每行一个折射层掉帧。lens 口径照主体 GlassTopBar：安卓13+才有
# （TIRAMISU 门控，12 以下保持现样降级不假装）、折射量跟液态玻璃扭曲
# 滑杆 distortionDp 取半（默认30->15dp 卡面不夸张，滑杆0即关）、不超
# 卡短边半、色散 chromaticAberration 跟现有 dispersion 开关。内阴影
# 照底栏胶囊 InnerShadow，半径14dp alpha0.45，拼合行 alpha0。
# 按压效果核实已有不重复加：设置行 clickable/combinedClickable 默认
# 涟漪、顶卡头像/统计 clickable 涟漪、顶栏底栏 InteractiveHighlight。
# 弹窗在浮层采样不到柔光时仍走半透明降级（backdrop null），折射只在
# 真采样处生效，不宣称弹窗必有折射。关流光全原样。
python3 - <<'PY62V36'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
SG = BASE / "ui/components/SettingsGroup.kt"
if not SG.is_file():
    print("[62v36] missing", SG); sys.exit(1)
PAIRS = [
    (SG, """import com.kyant.backdrop.shadow.Shadow // [62v16]
""",
     """import com.kyant.backdrop.shadow.Shadow // [62v16]
import com.kyant.backdrop.effects.lens // [62v36] 边缘折射同顶栏/底栏
import com.kyant.backdrop.shadow.InnerShadow // [62v36] 内阴影厚度感同底栏胶囊
""", "glass lens imports"),
    (SG, """    seamless: Boolean = false, // [62v35] 浅色拼合行关高光/柔影防行间满宽叠线
): Modifier { // [62v16] 真模糊
""",
     """    seamless: Boolean = false, // [62v35] 浅色拼合行关高光/柔影防行间满宽叠线
    refraction: Boolean = true, // [62v36] 顶卡/单卡/弹窗折射+内阴影，拼合行传false
): Modifier { // [62v16] 真模糊
""", "glass refraction param"),
    (SG, """        mochiBlurDp.dp.toPx()
    }
    return this.drawBackdrop(
""",
     """        mochiBlurDp.dp.toPx()
    }
    // [62v36] 折射量跟扭曲滑杆取半，默认30->15dp，滑杆0即关折射
    val distortionPx = with(density) { (LiquidGlassState.config.distortionDp.coerceIn(0f, 40f) * 0.5f).dp.toPx() } // [62v36]
    return this.drawBackdrop(
""", "glass distortion px"),
    (SG, """            colorControls(brightness = 0.06f, contrast = 1f, saturation = 1.45f) // [62v17] 照图提亮增饱和
            blur(blurPx)
        },
""",
     """            colorControls(brightness = 0.06f, contrast = 1f, saturation = 1.45f) // [62v17] 照图提亮增饱和
            blur(blurPx)
            if (refraction && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) { // [62v36] 安卓13+边缘折射同顶栏
                val refractionPx = minOf(distortionPx, size.minDimension / 2f) // [62v36] 不超卡短边半
                lens(refractionPx, refractionPx, chromaticAberration = LiquidGlassState.config.dispersion) // [62v36] 色散跟现有开关
            }
        },
""", "glass lens effect"),
    (SG, """        shadow = { Shadow(radius = 14.dp, color = shadowColor, alpha = if (seamless) 0f else 1f) }, // [62v17][62v27][62v35] 拼合行关柔影叠线
        onDrawSurface = {
""",
     """        shadow = { Shadow(radius = 14.dp, color = shadowColor, alpha = if (seamless) 0f else 1f) }, // [62v17][62v27][62v35] 拼合行关柔影叠线
        innerShadow = { // [62v36] 内阴影厚度感，拼合行关防行间叠线
            InnerShadow(radius = 14.dp, alpha = if (refraction) 0.45f else 0f) // [62v36]
        },
        onDrawSurface = {
""", "glass inner shadow"),
    (SG, """                    seamless = seamlessStack, // [62v35] 高光/柔影关，行间只剩缩进细线
                )
                .mochiBorder( // [62v18] 只画外框，行间分割线不被白线盖
""",
     """                    seamless = seamlessStack, // [62v35] 高光/柔影关，行间只剩缩进细线
                    refraction = position == SettingsCardPosition.SINGLE, // [62v36] 只单卡折射拼合行不加
                )
                .mochiBorder( // [62v18] 只画外框，行间分割线不被白线盖
""", "card refraction call"),
]
for p, old, new, label in PAIRS:
    t = p.read_text(encoding="utf-8")
    if new in t:
        print("[62v36]", label, "already"); continue
    if label in ("glass lens effect", "glass inner shadow") and "[62v38]" in t: # [62v38] lens形状门控终形，二跑认终形
        print("[62v36]", label, "already (v38)"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v36] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v36]", label, "ok")
sg = SG.read_text(encoding="utf-8")
checks = [
    ("lens import唯一", sg.count("import com.kyant.backdrop.effects.lens") == 1),
    ("InnerShadow import唯一", sg.count("import com.kyant.backdrop.shadow.InnerShadow") == 1),
    ("refraction参数默认开", "refraction: Boolean = true, // [62v36]" in sg),
    ("折射量跟滑杆取半", "LiquidGlassState.config.distortionDp.coerceIn(0f, 40f) * 0.5f" in sg),
    ("lens安卓13门控", "if (refraction && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)" in sg
     or "if (refraction && lensShapeSupported && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)" in sg), # [62v38] 白名单形状门控终形
    ("lens色散跟开关", "lens(refractionPx, refractionPx, chromaticAberration = LiquidGlassState.config.dispersion)" in sg),
    ("内阴影拼合行关", "InnerShadow(radius = 14.dp, alpha = if (refraction) 0.45f else 0f)" in sg
     or "alpha = if (refraction) spec.innerShadowAlpha else 0f" in sg), # [62v42] 量走规格终形
    ("只单卡折射", "refraction = position == SettingsCardPosition.SINGLE, // [62v36]" in sg),
    ("v35无缝保留", ("val seamlessStack = mochiLight && position != SettingsCardPosition.SINGLE" in sg
     or "val seamlessStack = position != SettingsCardPosition.SINGLE" in sg) # [62v37] 深浅拼合都无缝
     and "Highlight.Default.copy(alpha = if (seamless) 0f else 1f)" in sg),
    ("按压涟漪保留不重复", ".clickable(enabled = enabled, onClick = onClick)" in sg
     and "InteractiveHighlight" not in sg),
    ("真模糊保留", "blur(blurPx)" in sg and "saturation = 1.45f" in sg),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v36] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v36] FAILED", failed); sys.exit(1)
print("[62v36] all checks ok")
PY62V36
echo "[62v36] done"


# === 62 v37 (2026-12-16 用户实机指主题模式深色分割线没变) ===
# 真因：v34/v35 按旧口径深色保留满宽——SettingsCard 深色 start/end 0dp、
# 主题模式深色专门 mochiDarkDivider 0dp 满宽485062、拼合行 seamless 只浅色。
# 截图（深色+流光）主题模式/动态取色行间线贴边满宽，与浅色缩进细线不一致。
# 修深浅统一：流光开左右16缩进（SettingsCard 单源+主题模式），深色拼合行
# 同 seamless 关高光/柔影/渐变防满宽叠线盖缩进（v35 教训深色同理）；色不变
# 浅 outlineVariant0.4/深485062，厚度1dp，关流光左52/主题原细线原样。
python3 - <<'PY62V37'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
SG = BASE / "ui/components/SettingsGroup.kt"
TH = BASE / "ui/page/ThemeSettingsPage.kt"
for p in (SG, TH):
    if not p.is_file():
        print("[62v37] missing", p); sys.exit(1)
PAIRS = [
    (SG, """                    modifier = Modifier.padding( // [62v18] 分割线恢复照图 [62v30] 分割线满宽 [62v34] 浅色细线
                        // [62v34] 流光浅色用主题模式细线左右16缩进，我的页+全二级页；深色满宽不变；关时52缩进原样
                        start = if (mochi && mochiLight) 16.dp else if (mochi) 0.dp else 52.dp, // [62v34] 浅细线缩进深满宽
                        end = if (mochi && mochiLight) 16.dp else 0.dp, // [62v34] 浅细线右缩进
                    ),
""",
     """                    modifier = Modifier.padding( // [62v18] 分割线恢复照图 [62v30] 分割线满宽 [62v34] 浅色细线 [62v37] 深色同缩进
                        // [62v34][62v37] 流光深浅都左右16缩进细线，我的页+全二级页；关时52缩进原样
                        start = if (mochi) 16.dp else 52.dp, // [62v34][62v37] 深浅细线缩进
                        end = if (mochi) 16.dp else 0.dp, // [62v34][62v37] 深浅细线右缩进
                    ),
""", "settings divider dark indent"),
    (SG, """        // [62v35] 浅色拼合行无缝：每行独立玻璃的高光/柔影/渐变重启叠满宽线，
        // 关掉后行间只剩v34左右16缩进细线；单卡/深色不变
        val seamlessStack = mochiLight && position != SettingsCardPosition.SINGLE // [62v35]
""",
     """        // [62v35][62v37] 深浅拼合行无缝：每行独立玻璃的高光/柔影/渐变重启叠满宽线，
        // 关掉后行间只剩左右16缩进细线；单卡不变
        val seamlessStack = position != SettingsCardPosition.SINGLE // [62v35][62v37] 深浅拼合都无缝
""", "card seamless dark"),
    (TH, """                                    modifier = Modifier.padding(horizontal = if (mochiDarkDivider) 0.dp else 16.dp), // [62v34] 深满宽浅缩进
""",
     """                                    modifier = Modifier.padding(horizontal = 16.dp), // [62v34][62v37] 深浅都缩进细线
""", "theme mode divider dark indent"),
]
for p, old, new, label in PAIRS:
    t = p.read_text(encoding="utf-8")
    if "[62v40]" in t: # [62v40] 深色满宽终形，v37中间态二跑跳过
        print("[62v37]", label, "already (v40)"); continue
    if t.count(new) == 1:
        print("[62v37]", label, "already"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v37] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v37]", label, "ok")
sg = SG.read_text(encoding="utf-8"); th = TH.read_text(encoding="utf-8")
checks = [
    ("拼合深浅缩进", "[62v40]" in sg or ("start = if (mochi) 16.dp else 52.dp" in sg
     and "end = if (mochi) 16.dp else 0.dp" in sg
     and "mochi && mochiLight) 16.dp" not in sg)), # [62v40] 深色满宽终形
    ("主题模式深浅缩进", "[62v40]" in th or ("Modifier.padding(horizontal = 16.dp)" in th
     and "horizontal = if (mochiDarkDivider) 0.dp" not in th)), # [62v40] 深色满宽终形
    ("深色拼合无缝", "[62v40]" in sg or ("val seamlessStack = position != SettingsCardPosition.SINGLE" in sg
     and "val seamlessStack = mochiLight" not in sg
     and "highlightAlpha = if (seamlessStack) 0f else 0.16f" in sg)), # [62v40] 深色恢复高光终形
    ("色厚不变", "[62v40]" in sg or ("if (mochiLight) MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f) else Color(0xFF485062)" in sg
     and "if (mochiDarkDivider) Color(0xFF485062)" in th
     and "thickness = 1.dp" in sg and "thickness = 1.dp" in th)), # [62v40] 深色线色改token终形
    ("关流光原样", "else 52.dp" in sg
     and ("MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)" in sg or "outlineVariant.copy(alpha = MochiDividerAlphaDark)" in sg)
     and ("else MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f)" in th or "[62v40]" in th)), # [62v40] token终形
    ("单卡折射保留", "refraction = position == SettingsCardPosition.SINGLE" in sg
     and "lens(refractionPx" in sg),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v37] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v37] FAILED", failed); sys.exit(1)
print("[62v37] all checks ok")
PY62V37
echo "[62v37] done"


# === 62 v38 (2026-12-16 闪退修复：lens形状白名单门控) ===
# 真因：62v36 mochiGlass refraction默认开、无条件lens()；我的页顶卡三板块
# SettingsAppInfoCard GenericShape（leftPlateShape/namePlateShape/
# statsPlateShape）不在backdrop Lens.kt白名单——cornerRadii只认
# RoundedRectangularShape/AbsoluteRoundedCornerShape/CornerBasedShape，
# 其余null走throwUnsupportedSDFException抛UnsupportedOperationException闪退。
# 全树调用方：顶卡3xGenericShape（闪退源）；MochiSurface/SettingsCard默认
# RoundedCornerShape（CornerBasedShape子类，白名单内保留折射）；弹窗
# BottomSheet sheetShape=Continuous*（白名单内保留、白名单外安全跳过不崩）；
# SettingsCard shape可被调用方覆盖，单源门控一并兜住。
# 修：mochiGlass单源lens加lensShapeSupported三类白名单门控；InnerShadow
# 与形状门控解耦（alpha只跟refraction：顶卡默认开保内阴影，拼合行传false
# 仍关防叠线）；blur/高光/柔影/色散/滑杆口径不变，关流光原样。
python3 - <<'PY62V38'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
SG = BASE / "ui/components/SettingsGroup.kt"
CARD = BASE / "ui/page/SettingsAppInfoCard.kt"
for p in (SG, CARD):
    if not p.is_file():
        print("[62v38] missing", p); sys.exit(1)
PAIRS = [
    (SG, """import com.kyant.backdrop.shadow.InnerShadow // [62v36] 内阴影厚度感同底栏胶囊
""",
     """import com.kyant.backdrop.shadow.InnerShadow // [62v36] 内阴影厚度感同底栏胶囊
import androidx.compose.foundation.shape.AbsoluteRoundedCornerShape // [62v38] lens白名单同Lens.kt
import androidx.compose.foundation.shape.CornerBasedShape // [62v38] lens白名单同Lens.kt
import com.kyant.shapes.RoundedRectangularShape // [62v38] lens白名单同Lens.kt
""", "glass lens shape imports"),
    (SG, """            if (refraction && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) { // [62v36] 安卓13+边缘折射同顶栏
""",
     """            // [62v38] lens只认白名单形状，GenericShape顶卡跳过防UnsupportedOperationException闪退
            val lensShapeSupported = shape is CornerBasedShape || shape is AbsoluteRoundedCornerShape || shape is RoundedRectangularShape // [62v38]
            if (refraction && lensShapeSupported && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) { // [62v36][62v38] 安卓13+白名单形状边缘折射
""", "glass lens shape gate"),
    (SG, """        innerShadow = { // [62v36] 内阴影厚度感，拼合行关防行间叠线
            InnerShadow(radius = 14.dp, alpha = if (refraction) 0.45f else 0f) // [62v36]
""",
     """        innerShadow = { // [62v36][62v38] 内阴影不跟lens形状门控，顶卡保内阴影；拼合行关防叠线
            InnerShadow(radius = 14.dp, alpha = if (refraction) 0.45f else 0f) // [62v36][62v38] 只跟refraction不跟形状
""", "glass inner shadow decouple"),
]
for p, old, new, label in PAIRS:
    t = p.read_text(encoding="utf-8")
    if t.count(new) == 1:
        print("[62v38]", label, "already"); continue
    if label in ("glass lens shape imports", "glass lens shape gate") and "[62v39]" in t: # [62v39] 类名反射终形，二跑认终形
        print("[62v38]", label, "already (v39)"); continue
    if label == "glass inner shadow decouple" and "[62v42]" in t: # [62v42] 内阴影量走规格终形，二跑认终形
        print("[62v38]", label, "already (v42)"); continue
    if label in ("glass lens shape imports", "glass lens shape gate") and "[62v44]" in t: # [62v44] 判定提升终形，二跑认终形
        print("[62v38]", label, "already (v44)"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v38] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v38]", label, "ok")
sg = SG.read_text(encoding="utf-8"); card = CARD.read_text(encoding="utf-8")
checks = [
    ("白名单import各唯一", sg.count("import androidx.compose.foundation.shape.AbsoluteRoundedCornerShape") == 1
     and sg.count("import androidx.compose.foundation.shape.CornerBasedShape") == 1
     and (sg.count("import com.kyant.shapes.RoundedRectangularShape") == 1
          or ("[62v39]" in sg and "import com.kyant.shapes" not in sg))), # [62v39] shapes引不到改类名反射
    ("lens三类白名单门控", ("val lensShapeSupported = shape is CornerBasedShape || shape is AbsoluteRoundedCornerShape || shape is RoundedRectangularShape" in sg
          or ('"com.kyant.shapes.RoundedRectangularShape"' in sg and "[62v39]" in sg)
          or "val lensShapeSupported = remember(shape.javaClass)" in sg) # [62v44] 判定提升组合层按类缓存终形
     and "if (refraction && lensShapeSupported && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)" in sg),
    ("无条件lens清零", "if (refraction && Build.VERSION.SDK_INT" not in sg
     and sg.count("lens(refractionPx") == 1),
    ("内阴影解耦保留", ("InnerShadow(radius = 14.dp, alpha = if (refraction) 0.45f else 0f)" in sg or "spec.innerShadowAlpha" in sg) # [62v42] 量走规格终形
     and "alpha = if (refraction && lensShapeSupported)" not in sg),
    ("顶卡GenericShape原样走单源", card.count("GenericShape { size, _ ->") == 3
     and card.count("Modifier.mochiGlass(") == 3),
    ("圆角卡保留折射资格", "val shape = RoundedCornerShape(mochiRadiusDp.dp)" in sg
     and "refraction: Boolean = true, // [62v36]" in sg
     and "refraction = position == SettingsCardPosition.SINGLE" in sg),
    ("模糊色散保留", "blur(blurPx)" in sg
     and "lens(refractionPx, refractionPx, chromaticAberration = LiquidGlassState.config.dispersion)" in sg),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v38] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v38] FAILED", failed); sys.exit(1)
print("[62v38] all checks ok")
PY62V38
echo "[62v38] done"


# === 62 v39 (2026-12-16 构建红修复：shapes引不到改类名反射) ===
# 真因：62v38新增import com.kyant.shapes.RoundedRectangularShape，CI红
# SettingsGroup.kt:101:18 Unresolved reference 'shapes'、274:115
# Unresolved reference 'RoundedRectangularShape'——com.kyant.shapes是
# backdrop的implementation依赖，不传递到app层（v38报告已明说此风险）。
# 修：删该import；第三类白名单改类名反射判定，自身类名或接口图任一名为
# com.kyant.shapes.RoundedRectangularShape即认（类/接口两种形态都覆盖，子类未重声明接口时漏认只降级无折射不崩，
# Continuous*弹窗形状折射资格不丢）；CornerBasedShape/
# AbsoluteRoundedCornerShape是foundation公开类，import保留；
# GenericShape顶卡仍跳过lens防闪退，InnerShadow/模糊/高光不变。
python3 - <<'PY62V39'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
SG = BASE / "ui/components/SettingsGroup.kt"
if not SG.is_file():
    print("[62v39] missing", SG); sys.exit(1)
PAIRS = [
    (SG, """import com.kyant.shapes.RoundedRectangularShape // [62v38] lens白名单同Lens.kt
""",
     """""", "drop shapes import"),
    (SG, """            val lensShapeSupported = shape is CornerBasedShape || shape is AbsoluteRoundedCornerShape || shape is RoundedRectangularShape // [62v38]
""",
     """            val lensShapeSupported = shape is CornerBasedShape || shape is AbsoluteRoundedCornerShape || run { // [62v38][62v39] shapes是backdrop implementation依赖引不到，类名反射认第三类白名单
                val queue = ArrayDeque<Class<*>>()
                queue.add(shape.javaClass)
                var found = false
                while (queue.isNotEmpty() && !found) {
                    val cls = queue.removeFirst()
                    if (cls.name == "com.kyant.shapes.RoundedRectangularShape") found = true else queue.addAll(cls.interfaces.asList())
                }
                found
            }
""", "lens gate classname"),
]
for p, old, new, label in PAIRS:
    t = p.read_text(encoding="utf-8")
    if "[62v39]" in t and old not in t:
        print("[62v39]", label, "already"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v39] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v39]", label, "ok")
sg = SG.read_text(encoding="utf-8")
checks = [
    ("shapes import清零", "import com.kyant.shapes" not in sg),
    ("foundation两import保留各唯一", sg.count("import androidx.compose.foundation.shape.AbsoluteRoundedCornerShape") == 1
     and sg.count("import androidx.compose.foundation.shape.CornerBasedShape") == 1),
    ("类名反射三类门控", ("val lensShapeSupported = shape is CornerBasedShape || shape is AbsoluteRoundedCornerShape || run {" in sg
          or "val lensShapeSupported = remember(shape.javaClass)" in sg) # [62v44] 判定提升组合层按类缓存终形
     and sg.count('"com.kyant.shapes.RoundedRectangularShape"') == 1
     and "queue.addAll(cls.interfaces.asList())" in sg
     and "if (refraction && lensShapeSupported && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)" in sg),
    ("裸RoundedRectangularShape清零", "shape is RoundedRectangularShape" not in sg),
    ("内阴影解耦保留", "InnerShadow(radius = 14.dp, alpha = if (refraction) 0.45f else 0f)" in sg or "spec.innerShadowAlpha" in sg), # [62v42]
    ("模糊色散保留", "blur(blurPx)" in sg
     and "lens(refractionPx, refractionPx, chromaticAberration = LiquidGlassState.config.dispersion)" in sg),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v39] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v39] FAILED", failed); sys.exit(1)
print("[62v39] all checks ok")
PY62V39
echo "[62v39] done"

# === 62 v40 (2026-12-16 用户纠正分割线口径：深色满宽、线色改token) ===
# 用户原要求：流光浅色左右16缩进细线，深色满宽；v37误改深浅都缩进。
# 同批修两处：SettingsCard单源（我的页+全二级页）与主题模式三行间线。
# 深色线色删写死485062，改MaterialTheme.colorScheme.outlineVariant
# alpha0.6跟莫奈/种子/风格走；浅色outlineVariant alpha0.4不变。
# 深色拼合行恢复v35前口径：seamless只浅色，深色高光/柔影/渐变保留，
# 与满宽线同为深色原样；关流光左52/主题原细线、折射内阴影全不变。
python3 - <<'PY62V40'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
SG = BASE / "ui/components/SettingsGroup.kt"
TH = BASE / "ui/page/ThemeSettingsPage.kt"
for p in (SG, TH):
    if not p.is_file():
        print("[62v40] missing", p); sys.exit(1)
PAIRS = [
    (SG, """                    modifier = Modifier.padding( // [62v18] 分割线恢复照图 [62v30] 分割线满宽 [62v34] 浅色细线 [62v37] 深色同缩进
                        // [62v34][62v37] 流光深浅都左右16缩进细线，我的页+全二级页；关时52缩进原样
                        start = if (mochi) 16.dp else 52.dp, // [62v34][62v37] 深浅细线缩进
                        end = if (mochi) 16.dp else 0.dp, // [62v34][62v37] 深浅细线右缩进
                    ),
                    thickness = 1.dp,
                    color = if (mochi) { // [62v18][62v29] 分割线照图 [62v34] 浅色细线深色照图
                        if (mochiLight) MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f) else Color(0xFF485062) // [62v34] 浅同主题模式细线
""",
     """                    modifier = Modifier.padding( // [62v18] 分割线恢复照图 [62v30] 分割线满宽 [62v34] 浅色细线 [62v37] 深色同缩进 [62v40] 深色满宽
                        // [62v34][62v37][62v40] 流光浅色左右16缩进细线、深色满宽，我的页+全二级页；关时52缩进原样
                        start = if (mochi && mochiLight) 16.dp else if (mochi) 0.dp else 52.dp, // [62v34][62v37][62v40] 浅缩进深满宽
                        end = if (mochi && mochiLight) 16.dp else 0.dp, // [62v34][62v37][62v40] 浅右缩进深满宽
                    ),
                    thickness = 1.dp,
                    color = if (mochi) { // [62v18][62v29] 分割线照图 [62v34] 浅色细线 [62v40] 深色线色走token
                        MaterialTheme.colorScheme.outlineVariant.copy(alpha = if (mochiLight) 0.4f else 0.6f) // [62v34][62v40] 深浅都走主题token不写死
""", "settings divider dark full token"),
    (SG, """        // [62v35][62v37] 深浅拼合行无缝：每行独立玻璃的高光/柔影/渐变重启叠满宽线，
        // 关掉后行间只剩左右16缩进细线；单卡不变
        val seamlessStack = position != SettingsCardPosition.SINGLE // [62v35][62v37] 深浅拼合都无缝
""",
     """        // [62v35][62v37][62v40] 浅色拼合行无缝：每行独立玻璃的高光/柔影/渐变重启叠满宽线，
        // 关掉后行间只剩左右16缩进细线；深色满宽保留高光原样，单卡不变
        val seamlessStack = mochiLight && position != SettingsCardPosition.SINGLE // [62v35][62v37][62v40] 只浅色拼合无缝
""", "card seamless light only"),
    (TH, """                                    color = if (mochiDarkDivider) Color(0xFF485062) else MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f), // [62v34] 深485062浅细线
                                    modifier = Modifier.padding(horizontal = 16.dp), // [62v34][62v37] 深浅都缩进细线
""",
     """                                    color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = if (mochiDarkDivider) 0.6f else 0.4f), // [62v34][62v40] 深浅都走主题token不写死
                                    modifier = Modifier.padding(horizontal = if (mochiDarkDivider) 0.dp else 16.dp), // [62v34][62v37][62v40] 深满宽浅缩进
""", "theme divider dark full token"),
]
for p, old, new, label in PAIRS:
    t = p.read_text(encoding="utf-8")
    if t.count(new) == 1:
        print("[62v40]", label, "already"); continue
    if label == "settings divider dark full token" and "[62v42]" in t: # [62v42] 分割线alpha常量终形，二跑认终形
        print("[62v40]", label, "already (v42)"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v40] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v40]", label, "ok")
sg = SG.read_text(encoding="utf-8"); th = TH.read_text(encoding="utf-8")
checks = [
    ("我的页深满宽浅缩进", "start = if (mochi && mochiLight) 16.dp else if (mochi) 0.dp else 52.dp" in sg
     and "end = if (mochi && mochiLight) 16.dp else 0.dp" in sg),
    ("主题模式深满宽浅缩进", "horizontal = if (mochiDarkDivider) 0.dp else 16.dp" in th
     and "val mochiDarkDivider = LiquidGlassState.iosStyleEnabled && !mochiIsLight()" in th),
    ("深色线色走token无写死", "Color(0xFF485062)" not in sg and "Color(0xFF485062)" not in th
     and ("outlineVariant.copy(alpha = if (mochiLight) 0.4f else 0.6f)" in sg or "MochiDividerAlphaLight else MochiDividerAlphaDark" in sg) # [62v42] alpha常量终形
     and "outlineVariant.copy(alpha = if (mochiDarkDivider) 0.6f else 0.4f)" in th),
    ("深色拼合恢复高光", "val seamlessStack = mochiLight && position != SettingsCardPosition.SINGLE" in sg
     and "highlightAlpha = if (seamlessStack) 0f else 0.16f" in sg),
    ("关流光原样", "else 52.dp" in sg
     and ("MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)" in sg or "outlineVariant.copy(alpha = MochiDividerAlphaDark)" in sg)),
    ("折射内阴影保留", "refraction = position == SettingsCardPosition.SINGLE" in sg
     and "InnerShadow(radius = 14.dp" in sg and "lensShapeSupported" in sg),
    ("厚度不变", "thickness = 1.dp" in sg and "thickness = 1.dp" in th),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v40] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v40] FAILED", failed); sys.exit(1)
print("[62v40] all checks ok")
PY62V40
echo "[62v40] done"

# === 62 v41 (2026-12-16 一起看头像方案B：头像弹窗文案改房内可见口径) ===
# 用户已同意进一起看时房里成员都看到头像。原弹窗文案「只存本机」与
# 方案B（房内可见缩略图）不符，改文案明说；只改这一行文案，
# 头像存取/导入校验/恢复默认逻辑一律不动。原行无旧版本标记，
# 新标记放行尾逗号之后（逗号在注释前，防注释吞逗号）。
python3 - <<'PY62V41'
import pathlib, sys
CARD = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsAppInfoCard.kt")
if not CARD.is_file():
    print("[62v41] missing", CARD); sys.exit(1)
t = CARD.read_text(encoding="utf-8")
old = '            text = { Text("从相册选一张图做头像，只存本机。") },'
new = '            text = { Text("从相册选一张图做头像。进一起看时，房内成员能看到你的头像缩略图。") }, // [62v41] 房内可见缩略图'
if t.count(new) == 1:
    print("[62v41] already done")
else:
    n = t.count(old)
    if n != 1:
        print(f"[62v41] avatar dialog anchor count {n} != 1"); sys.exit(1)
    t = t.replace(old, new, 1)
    CARD.write_text(t, encoding="utf-8")
    print("[62v41] ok")
t = CARD.read_text(encoding="utf-8")
checks = [
    ("新文案房内可见缩略图", t.count(new) == 1),
    ("旧只存本机文案已去", "从相册选一张图做头像，只存本机" not in t),
    ("头像存取逻辑未动", "harbox_avatar_custom" in t and "importCustomAvatar" in t
     and "恢复默认" in t and "更换头像" in t),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v41] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v41] FAILED", failed); sys.exit(1)
print("[62v41] all checks ok")
PY62V41
echo "[62v41] done"

# === 62 v42 (2026-12-16 用户同意批1单源：透明度接流光/图标色表/玻璃分纯黑/常量统一) ===
# 审计 P0：透明度滑杆管不到流光卡（alpha 写死）。映射同主体 containerAlphaScale
# 口径 scale=2-2t，默认 t=0.5 时 scale=1，卡 0.58/0.48、弹窗 0.82/0.88 逐值不变；
# t->0 更实（卡封顶0.95/弹窗1）、t->1 更透（卡下限0.15/弹窗下限0.55保文字对比）。
# 拖动实时预览（内存态不落盘，松手才 KV 落盘，同原 finished 口径）。
# 深色蓝 60A5FA 五处重复收 MochiBlueDark，图标语义色收 MochiIconPair 色表（值不变）；
# 玻璃规格 MochiGlassSpec 分浅/深/纯黑三档（浅深逐值不变，纯黑压描边/高光/彩影/
# 内阴影/增饱和/卡alpha，弹窗alpha保0.88）；luminance 阈值/描边宽/分割线alpha 常量统一，
# 玻璃描边宽统一 1dp（原顶卡1/拼合外框1，MochiSurface/底sheet/首页胶囊0.5->1）。
python3 - <<'PY62V42'
import pathlib, re, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
SG = "ui/components/SettingsGroup.kt"
PAIRS = [
    # ---- 单源规格区：替换 v27 常量段 ----
    (SG, """// [62v27] 流光玻璃规格单源：卡alpha/白描边/弹窗alpha/圆角/配置蓝只此一处，
// 各页改调这里，数值与 v26 逐值相同（弹窗深色 alpha 除外，见下对比修复）。
val MochiRadius = 24.dp
val MochiShape = RoundedCornerShape(MochiRadius)
val MochiBlue = Color(0xFF2563EB)

@Composable
fun mochiIsLight(): Boolean =
    MaterialTheme.colorScheme.background.luminance() > 0.5f

fun mochiCardAlpha(light: Boolean): Float = if (light) 0.58f else 0.48f

fun mochiBorderColor(light: Boolean): Color =
    Color.White.copy(alpha = if (light) 0.75f else 0.30f)

// [62v27] 深色弹窗 alpha 0.78->0.88：副文本对比约3.4:1抬到可读，浅色不变
fun mochiDialogAlpha(light: Boolean): Float = if (light) 0.82f else 0.88f
""",
     """// [62v27][62v42] 流光玻璃规格单源：卡/弹窗alpha、白描边、圆角、图标色表、
// 深浅阈值、描边宽只此一处，各页改调这里。浅/深两档数值与 v41 逐值相同，
// 纯黑单独一档；透明度滑杆经 mochiTranslucencyScale 接入，默认 0.5 不变。
val MochiRadius = 24.dp
val MochiShape = RoundedCornerShape(MochiRadius)
val MochiBlue = Color(0xFF2563EB)
val MochiBlueDark = Color(0xFF60A5FA) // [62v42] 深色蓝单源，原五处重复收一处

// [62v42] 图标语义色表：深浅成对只此一处，色值与 v41 逐值相同不改观感
data class MochiIconPair(val light: Color, val dark: Color) {
    fun resolve(light: Boolean): Color = if (light) this.light else dark
}

val MochiIconBlue = MochiIconPair(MochiBlue, MochiBlueDark) // 配置/一起看/启动/关于/进度环
val MochiIconTheme = MochiIconPair(Color(0xFFC026D3), Color(0xFFE879F9)) // 主题粉紫
val MochiIconPlay = MochiIconPair(Color(0xFFDC2626), Color(0xFFF87171)) // 播放/清除红
val MochiIconPreference = MochiIconPair(Color(0xFF16A34A), Color(0xFF4ADE80)) // 偏好绿
val MochiIconReceive = MochiIconPair(Color(0xFF0891B2), Color(0xFF22D3EE)) // 接收青
val MochiIconSend = MochiIconPair(Color(0xFF7C3AED), Color(0xFFA78BFA)) // 发送紫
val MochiIconHistory = MochiIconPair(Color(0xFFD97706), Color(0xFFFBBF24)) // 历史琥珀
val MochiIconDoh = MochiIconPair(Color(0xFF0D9488), Color(0xFF2DD4BF)) // DOH 青绿
val MochiIconGithubBlock = Color(0xFF374151) // GitHub 图标块底，深浅同值

const val MochiLightLuminanceThreshold = 0.5f // [62v42] 深浅判定阈值单源

fun mochiIsLightBackground(background: Color): Boolean =
    background.luminance() > MochiLightLuminanceThreshold

@Composable
fun mochiIsLight(): Boolean =
    mochiIsLightBackground(MaterialTheme.colorScheme.background)

val MochiBorderWidth = 1.dp // [62v42] 玻璃描边宽单源（原 0.5/1 两套统一）
const val MochiDividerAlphaLight = 0.4f // [62v42] 分割线 alpha 单源
const val MochiDividerAlphaDark = 0.6f
const val MochiOffBorderAlpha = 0.45f // 关流光卡描边 alpha

// [62v42] 玻璃规格三档：浅/深逐值同 v41，纯黑压白边/高光/彩影/内阴影/增饱和，
// 卡更透让纯黑底透出、弹窗 alpha 保 0.88 不牺牲文字对比
data class MochiGlassSpec(
    val cardAlpha: Float,
    val borderAlpha: Float,
    val highlightAlpha: Float,
    val shadowAlpha: Float,
    val innerShadowAlpha: Float,
    val brightness: Float,
    val saturation: Float,
    val glowPeak: Float,
)

fun mochiGlassSpec(light: Boolean, pureBlack: Boolean): MochiGlassSpec {
    val glowPeak = when {
        light -> 0.50f
        pureBlack -> 0.32f
        else -> 0.55f
    }
    return when {
        pureBlack && !light -> MochiGlassSpec(
            cardAlpha = 0.42f, borderAlpha = 0.22f, highlightAlpha = 0.10f,
            shadowAlpha = 0.10f, innerShadowAlpha = 0.30f,
            brightness = 0.03f, saturation = 1.25f, glowPeak = glowPeak,
        )
        light -> MochiGlassSpec(
            cardAlpha = 0.58f, borderAlpha = 0.75f, highlightAlpha = 0.16f,
            shadowAlpha = 0.20f, innerShadowAlpha = 0.45f,
            brightness = 0.06f, saturation = 1.45f, glowPeak = glowPeak,
        )
        else -> MochiGlassSpec(
            cardAlpha = 0.48f, borderAlpha = 0.30f, highlightAlpha = 0.16f,
            shadowAlpha = 0.20f, innerShadowAlpha = 0.45f,
            brightness = 0.06f, saturation = 1.45f, glowPeak = glowPeak,
        )
    }
}

@Composable
fun mochiGlassSpec(): MochiGlassSpec {
    val light = mochiIsLight()
    return mochiGlassSpec(light, !light && AppThemeState.config.pureBlack)
}

// [62v42] 透明度滑杆接流光：同主体 containerAlphaScale 口径 scale=2-2t，
// 默认 t=0.5 时 scale=1 逐值不变；t 越小越实、越大越透，上下限保对比
fun mochiTranslucencyScale(
    translucency: Float = LiquidGlassState.config.translucency,
): Float = 2f - translucency.coerceIn(0f, 1f) * 2f

fun mochiCardAlpha(light: Boolean): Float {
    val pureBlack = !light && AppThemeState.config.pureBlack
    return (mochiGlassSpec(light, pureBlack).cardAlpha * mochiTranslucencyScale())
        .coerceIn(0.15f, 0.95f) // [62v42] 下限防卡面全透字压柔光、上限防全实丢玻璃
}

fun mochiBorderColor(light: Boolean): Color =
    Color.White.copy(
        alpha = mochiGlassSpec(light, !light && AppThemeState.config.pureBlack).borderAlpha,
    )

// [62v27] 深色弹窗 alpha 0.78->0.88 保对比；[62v42] 同乘透明度 scale，
// 下限 0.55 保副文本可读（纯黑同深色 0.88 基准）
fun mochiDialogAlpha(light: Boolean): Float =
    ((if (light) 0.82f else 0.88f) * mochiTranslucencyScale()).coerceIn(0.55f, 1f)
""", "spec section", 1),
    # ---- luminance 内联收单源 ----
    (SG, "    if (MaterialTheme.colorScheme.background.luminance() > 0.5f) {\n",
     "    if (mochiIsLight()) { // [62v42] 深浅单源\n", "card color light", 1),
    (SG, "    val mochiLight = scheme.background.luminance() > 0.5f\n",
     "    val mochiLight = mochiIsLightBackground(scheme.background) // [62v42] 深浅单源\n", "glow light", 1),
    (SG, "    val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f\n",
     "    val mochiLight = mochiIsLight() // [62v42] 深浅单源\n", "sg light x6", 6),
    (SG, "                        val light = mochiRow || MaterialTheme.colorScheme.background.luminance() > 0.5f // [62v25] iOS风图标块白字形须饱和底，深浅都取浅色套；关时仍按背景深浅染线条\n",
     "                        val light = mochiRow || mochiIsLight() // [62v25][62v42] iOS风图标块白字形须饱和底，深浅都取浅色套；关时仍按背景深浅染线条\n", "icon light", 1),
    # ---- 柔光峰值走规格 ----
    (SG, """                    val peak = when {
                        mochiLight -> 0.50f
                        pureBlack -> 0.32f
                        else -> 0.55f
                    } * peakScale
""",
     "                    val peak = mochiGlassSpec(mochiLight, pureBlack).glowPeak * peakScale // [62v42] 峰值走规格三档\n", "glow peak", 1),
    # ---- mochiGlass 规格接入 ----
    (SG, "    val shadowColor = MaterialTheme.colorScheme.primary.copy(alpha = 0.20f) // [62v27] 柔影跟主题\n",
     """    val spec = mochiGlassSpec() // [62v42] 玻璃规格三档单源
    // [62v42] 高光按规格缩放：默认档 0.16 不变，纯黑压到 0.10，弹窗压高光同比例
    val effectiveHighlightAlpha = highlightAlpha * (spec.highlightAlpha / 0.16f)
    val shadowColor = MaterialTheme.colorScheme.primary.copy(alpha = spec.shadowAlpha) // [62v27][62v42] 柔影跟主题+规格
""", "glass spec", 1),
    (SG, "colors = listOf(Color.White.copy(alpha = highlightAlpha), Color.Transparent),",
     "colors = listOf(Color.White.copy(alpha = effectiveHighlightAlpha), Color.Transparent),", "glass highlight use", 2),
    (SG, "            colorControls(brightness = 0.06f, contrast = 1f, saturation = 1.45f) // [62v17] 照图提亮增饱和\n",
     "            colorControls(brightness = spec.brightness, contrast = 1f, saturation = spec.saturation) // [62v17][62v42] 提亮增饱和走规格\n", "glass color controls", 1),
    (SG, "            InnerShadow(radius = 14.dp, alpha = if (refraction) 0.45f else 0f) // [62v36][62v38] 只跟refraction不跟形状\n",
     "            InnerShadow(radius = 14.dp, alpha = if (refraction) spec.innerShadowAlpha else 0f) // [62v36][62v38][62v42] 只跟refraction不跟形状，量走规格\n", "glass inner shadow", 1),
    # ---- 描边宽统一 ----
    (SG, """                .border(
                    0.5.dp,
                    mochiBorderColor(mochiLight), // [62v27] 单源
                    shape,
                ),
""",
     """                .border(
                    MochiBorderWidth, // [62v42] 描边宽单源
                    mochiBorderColor(mochiLight), // [62v27] 单源
                    shape,
                ),
""", "surface border width", 1),
    (SG, "        BorderStroke(0.5.dp, mochiBorderColor(mochiLight)) // [62v27] 单源\n",
     "        BorderStroke(MochiBorderWidth, mochiBorderColor(mochiLight)) // [62v27][62v42] 单源\n", "card border width", 1),
    (SG, "        BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f))\n",
     "        BorderStroke(MochiBorderWidth, MaterialTheme.colorScheme.outlineVariant.copy(alpha = MochiOffBorderAlpha)) // [62v42] 常量单源\n", "off border", 1),
    (SG, "        val s = 0.5.dp.toPx()\n",
     "        val s = (MochiBorderWidth / 2).toPx() // [62v42] 描边宽单源半宽内缩\n", "border inset", 1),
    (SG, "        val stroke = Stroke(width = 1.dp.toPx())\n",
     "        val stroke = Stroke(width = MochiBorderWidth.toPx()) // [62v42] 描边宽单源\n", "border stroke", 1),
    (SG, "strokeWidth = 1.dp.toPx())",
     "strokeWidth = MochiBorderWidth.toPx()) // [62v42] 描边宽单源", "border lines", 2),
    # ---- 分割线 alpha 常量 ----
    (SG, "                        MaterialTheme.colorScheme.outlineVariant.copy(alpha = if (mochiLight) 0.4f else 0.6f) // [62v34][62v40] 深浅都走主题token不写死\n",
     "                        MaterialTheme.colorScheme.outlineVariant.copy(alpha = if (mochiLight) MochiDividerAlphaLight else MochiDividerAlphaDark) // [62v34][62v40][62v42] 深浅都走主题token，alpha单源\n", "divider alpha", 1),
    (SG, "                        MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)\n",
     "                        MaterialTheme.colorScheme.outlineVariant.copy(alpha = MochiDividerAlphaDark) // [62v42] alpha单源\n", "divider alpha off", 1),
    # ---- 图标色表 ----
    (SG, """                        R.drawable.ic_settings_api -> if (light) MochiBlue else Color(0xFF60A5FA) // 配置蓝
                        R.drawable.ic_settings_theme -> if (light) Color(0xFFC026D3) else Color(0xFFE879F9) // 主题粉紫
                        R.drawable.ic_settings_play -> if (light) Color(0xFFDC2626) else Color(0xFFF87171) // 播放红
                        R.drawable.ic_settings_preference -> if (light) Color(0xFF16A34A) else Color(0xFF4ADE80) // 偏好绿
                        R.drawable.ic_settings_receive -> if (light) Color(0xFF0891B2) else Color(0xFF22D3EE) // 接收青
                        R.drawable.ic_settings_send -> if (light) Color(0xFF7C3AED) else Color(0xFFA78BFA) // 发送紫
                        R.drawable.ic_watch_room -> if (light) MochiBlue else Color(0xFF60A5FA) // 一起看蓝（微信朋友圈式）[62v6]
                        R.drawable.ic_settings_start -> if (light) MochiBlue else Color(0xFF60A5FA) // 启动蓝
                        R.drawable.ic_settings_history -> if (light) Color(0xFFD97706) else Color(0xFFFBBF24) // 历史琥珀
                        R.drawable.ic_delete -> if (light) Color(0xFFDC2626) else Color(0xFFF87171) // 清除红
                        R.drawable.ic_settings_doh -> if (light) Color(0xFF0D9488) else Color(0xFF2DD4BF) // DOH 青绿
                        R.drawable.ic_settings_about -> if (light) MochiBlue else Color(0xFF60A5FA) // 关于蓝
""",
     """                        R.drawable.ic_settings_api -> MochiIconBlue.resolve(light) // [62v42] 色表
                        R.drawable.ic_settings_theme -> MochiIconTheme.resolve(light)
                        R.drawable.ic_settings_play -> MochiIconPlay.resolve(light)
                        R.drawable.ic_settings_preference -> MochiIconPreference.resolve(light)
                        R.drawable.ic_settings_receive -> MochiIconReceive.resolve(light)
                        R.drawable.ic_settings_send -> MochiIconSend.resolve(light)
                        R.drawable.ic_watch_room -> MochiIconBlue.resolve(light) // 一起看蓝（微信朋友圈式）[62v6]
                        R.drawable.ic_settings_start -> MochiIconBlue.resolve(light)
                        R.drawable.ic_settings_history -> MochiIconHistory.resolve(light)
                        R.drawable.ic_delete -> MochiIconPlay.resolve(light)
                        R.drawable.ic_settings_doh -> MochiIconDoh.resolve(light)
                        R.drawable.ic_settings_about -> MochiIconBlue.resolve(light)
""", "icon table", 1),
    (SG, "                                Color(0xFF374151)\n",
     "                                MochiIconGithubBlock // [62v42] 色表\n", "github block", 1),
    # ---- 底 sheet ----
    ("ui/components/BottomSheet.kt", "import com.github.avbox.osc.ui.theme.ContinuousSheetTop\n",
     "import com.github.avbox.osc.ui.theme.ContinuousSheetTop\nimport com.github.avbox.osc.ui.components.mochiIsLight // [62v42] 深浅单源\nimport com.github.avbox.osc.ui.components.MochiBorderWidth // [62v42] 描边宽单源\n", "BS imports", 1),
    ("ui/components/BottomSheet.kt", "import androidx.compose.ui.graphics.luminance // [62v22] 弹窗玻璃深浅\n",
     "", "BS luminance import", 1),
    ("ui/components/BottomSheet.kt", "    val mochiLight = MaterialTheme.colorScheme.background.luminance() > 0.5f\n",
     "    val mochiLight = mochiIsLight() // [62v42] 深浅单源\n", "BS light", 1),
    ("ui/components/BottomSheet.kt", """                                .border(
                                    0.5.dp,
                                    mochiBorderColor(mochiLight), // [62v27] 单源
                                    sheetShape,
                                )
""",
     """                                .border(
                                    MochiBorderWidth, // [62v42] 描边宽单源
                                    mochiBorderColor(mochiLight), // [62v27] 单源
                                    sheetShape,
                                )
""", "BS border width", 1),
    # ---- 顶卡 ----
    ("ui/page/SettingsAppInfoCard.kt", "import com.github.avbox.osc.ui.components.mochiDialogShape // [62v25]\n",
     "import com.github.avbox.osc.ui.components.mochiDialogShape // [62v25]\nimport com.github.avbox.osc.ui.components.MochiIconBlue // [62v42] 色表\nimport com.github.avbox.osc.ui.components.MochiBorderWidth // [62v42] 描边宽单源\nimport com.github.avbox.osc.ui.components.mochiIsLightBackground // [62v42] 深浅单源\n", "AI imports", 1),
    ("ui/page/SettingsAppInfoCard.kt", "import com.github.avbox.osc.ui.components.MochiBlue // [62v27] 单源\n",
     "", "AI MochiBlue import", 1),
    ("ui/page/SettingsAppInfoCard.kt", "import androidx.compose.ui.graphics.luminance // [62v5]\n",
     "", "AI luminance import", 1),
    ("ui/page/SettingsAppInfoCard.kt", "    val mochiLight = scheme.background.luminance() > 0.5f\n",
     "    val mochiLight = mochiIsLightBackground(scheme.background) // [62v42] 深浅单源\n", "AI light", 1),
    ("ui/page/SettingsAppInfoCard.kt", "    val ringColor = if (scheme.background.luminance() > 0.5f) MochiBlue else Color(0xFF60A5FA) // [62v5][62v27] 单源蓝\n",
     "    val ringColor = MochiIconBlue.resolve(mochiLight) // [62v5][62v27][62v42] 色表蓝\n", "AI ring", 1),
    ("ui/page/SettingsAppInfoCard.kt", ".border(1.dp, plateBorderColor, ",
     ".border(MochiBorderWidth, plateBorderColor, ", "AI plate border", 3),
    # ---- 首页胶囊描边 ----
    ("ui/page/HomePage.kt", "import com.github.avbox.osc.ui.components.mochiIsLight // [62v27] 单源深浅\n",
     "import com.github.avbox.osc.ui.components.mochiIsLight // [62v27] 单源深浅\nimport com.github.avbox.osc.ui.components.MochiBorderWidth // [62v42] 描边宽单源\n", "Home import", 1),
    ("ui/page/HomePage.kt", "                    Modifier.border(0.5.dp, mochiBorderColor(mochiIsLight()), capsuleShape)\n",
     "                    Modifier.border(MochiBorderWidth, mochiBorderColor(mochiIsLight()), capsuleShape) // [62v42] 描边宽单源\n", "Home border width", 1),
    # ---- 透明度实时预览 ----
    ("ui/theme/LiquidGlassState.kt", """    var translucency: Float
        get() = current.translucency
        set(value) {
            if (runCatching { KV.put(KVKeys.LIQUID_GLASS_TRANSLUCENCY, value) }.getOrDefault(false)) { // [62v27]
                current = current.copy(translucency = value)
            }
        }
""",
     """    var translucency: Float
        get() = current.translucency
        set(value) {
            if (runCatching { KV.put(KVKeys.LIQUID_GLASS_TRANSLUCENCY, value) }.getOrDefault(false)) { // [62v27]
                current = current.copy(translucency = value)
            }
        }

    // [62v42] 滑杆拖动实时预览：只改内存态让流光卡当场跟随，不落盘；
    // 松手 onValueChangeFinished 走 translucency setter 落盘，口径不变
    fun previewTranslucency(value: Float) {
        current = current.copy(translucency = value.coerceIn(0f, 1f))
    }
""", "preview translucency", 1),
    ("ui/page/ThemeSettingsPage.kt", "                        onValueChange = { translucencyValue = it },\n",
     "                        onValueChange = { translucencyValue = it; LiquidGlassState.previewTranslucency(it) }, // [62v42] 拖动实时预览流光\n", "slider preview", 1),
]
for rel, old, new, label, expect in PAIRS:
    p = BASE / rel
    if not p.is_file():
        print("[62v42] missing", p); sys.exit(1)
    t = p.read_text(encoding="utf-8")
    if (new and t.count(new) >= expect) or (not new and old not in t): # 删除类二跑认已删
        print("[62v42]", label, "already"); continue
    n = t.count(old)
    if n != expect:
        print(f"[62v42] {label} anchor count {n} != {expect}: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new), encoding="utf-8")
    print("[62v42]", label, "ok x", expect)

def read(rel):
    return (BASE / rel).read_text(encoding="utf-8")

sg = read(SG)
# 映射数值自检（与 Kotlin 公式同算）：默认不变/两端封顶下限/单调
def scale(t): return 2 - max(0.0, min(1.0, t)) * 2
def card(base, t): return max(0.15, min(0.95, base * scale(t)))
def dialog(base, t): return max(0.55, min(1.0, base * scale(t)))
checks = [
    ("默认卡alpha不变", card(0.58, 0.5) == 0.58 and card(0.48, 0.5) == 0.48),
    ("默认弹窗alpha不变", dialog(0.82, 0.5) == 0.82 and dialog(0.88, 0.5) == 0.88),
    ("t0更实封顶", card(0.58, 0) == 0.95 and dialog(0.82, 0) == 1.0),
    ("t1更透下限", card(0.58, 1) == 0.15 and dialog(0.88, 1) == 0.55),
    ("单调", card(0.58, 0.25) > card(0.58, 0.5) > card(0.58, 0.75)),
    ("规格三档", "data class MochiGlassSpec" in sg and "pureBlack && !light" in sg
     and "cardAlpha = 0.42f" in sg and "cardAlpha = 0.58f" in sg and "cardAlpha = 0.48f" in sg),
    ("深色蓝单源", sg.count("0xFF60A5FA") == 1 and "val MochiBlueDark" in sg
     and "0xFF60A5FA" not in read("ui/page/SettingsAppInfoCard.kt")),
    ("图标色表", sg.count("MochiIconPair(") == 9 and sg.count(".resolve(light)") == 12
     and "0xFF374151" not in sg.replace("val MochiIconGithubBlock = Color(0xFF374151)", "")),
    ("luminance单源", sg.count("luminance() >") == 1
     and "luminance() >" not in read("ui/components/BottomSheet.kt")
     and "luminance() >" not in read("ui/page/SettingsAppInfoCard.kt")),
    ("描边宽单源", "val MochiBorderWidth = 1.dp" in sg
     and "border(\n                    0.5.dp" not in sg
     and "0.5.dp,\n                                    mochiBorderColor" not in read("ui/components/BottomSheet.kt")
     and "border(0.5.dp" not in read("ui/page/HomePage.kt")),
    ("滑杆接流光", "fun mochiTranslucencyScale" in sg
     and "mochiTranslucencyScale()" in sg
     and "previewTranslucency" in read("ui/theme/LiquidGlassState.kt")
     and "previewTranslucency(it)" in read("ui/page/ThemeSettingsPage.kt")),
    ("KV落盘口径不变", read("ui/theme/LiquidGlassState.kt").count("runCatching { KV.put") == 7),
    ("注释不吞逗号", not re.search(r"(?m)^.*// \[62v42\].*,$", sg)),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v42] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v42] FAILED", failed); sys.exit(1)
print("[62v42] all checks ok")
PY62V42
echo "[62v42] done"


# === 62 v43 (2026-12-16 UI写死审计批2对齐：统计/详情/sheet卡底统一+弹窗玻璃+卡内贴片玻璃化+胶囊/称号alpha单源+禁用alpha统一) ===
# 只改调用点走现有单源（settingsCardColor/mochiCardAlpha/mochiDialogContainerColor/
# mochiCardContainerColor/mochiCardBorder），不碰单源定义区（批1管透明度映射/玻璃规格）。
# 关流光：卡底改走settingsCardColor（浅白卡/深bright同设置页）；弹窗迁移主体弹窗；
# 详情卡/称号浮层/菜单影/贴片关时逐值原样。61不改：统计页由62在61后变换，单源归62一处。
python3 - <<'PY62V43'
import pathlib, re, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
SG = "ui/components/SettingsGroup.kt"
BS = "ui/components/BottomSheet.kt"
OM = "ui/components/OptionMenu.kt"
WS = "ui/page/WatchStatsPage.kt"
AI = "ui/page/SettingsAppInfoCard.kt"
HOME = "ui/page/HomePage.kt"
CFG = "ui/page/ConfigManagePage.kt"
DET = "ui/DetailSections.kt"
THEME = "ui/page/ThemeSettingsPage.kt"
PAIRS = [
    # ---- 弹窗底三套token统一：菜单底同弹窗surfaceContainerHigh（关时原surfaceContainer） ----
    (SG, "        MaterialTheme.colorScheme.surfaceContainer.copy(\n            alpha = mochiDialogAlpha(mochiLight), // [62v27] 单源+深色对比\n        )",
     "        MaterialTheme.colorScheme.surfaceContainerHigh.copy( // [62v43] 菜单底同弹窗token不再三套\n            alpha = mochiDialogAlpha(mochiLight), // [62v27] 单源+深色对比\n        )", "menu base token", 1),
    # ---- 卡内贴片：滑杆值chip/输入框实色改玻璃（关时offAlpha=1逐值原样） ----
    (SG, "                    color = MaterialTheme.colorScheme.surfaceVariant,\n                    contentColor = MaterialTheme.colorScheme.onSurfaceVariant,",
     "                    color = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceVariant, offAlpha = 1f), // [62v43] 滑杆值chip玻璃化\n                    contentColor = MaterialTheme.colorScheme.onSurfaceVariant,\n                    border = if (LiquidGlassState.iosStyleEnabled) mochiCardBorder() else null, // [62v43] 贴片白描边", "slider chip glass", 1),
    (SG, "        Surface(\n            shape = TextFieldShape,\n            color = MaterialTheme.colorScheme.surfaceContainer,\n            modifier = Modifier.fillMaxWidth(),\n        ) {",
     "        Surface(\n            shape = TextFieldShape,\n            color = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceContainer, offAlpha = 1f), // [62v43] 输入框贴片玻璃化\n            border = if (LiquidGlassState.iosStyleEnabled) mochiCardBorder() else null, // [62v43] 贴片白描边\n            modifier = Modifier.fillMaxWidth(),\n        ) {", "textfield glass", 1),
    # ---- 禁用alpha统一（同文字口径：流光0.55/关0.38）：行首图标/彩色图标块/字形/箭头/输入框图标 ----
    (SG, "        tint = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = if (enabled) 1f else 0.38f),",
     "        tint = MaterialTheme.colorScheme.onSurfaceVariant.copy( // [62v43] 禁用alpha统一同文字\n            alpha = if (enabled) 1f else if (LiquidGlassState.iosStyleEnabled) 0.55f else 0.38f,\n        ),", "leading icon disabled alpha", 1),
    (SG, "                        .background(\n                            if (iconRes == R.drawable.ic_settings_github) {\n                                MochiIconGithubBlock // [62v42] 色表\n                            } else {\n                                iconColor\n                            }\n                        ),",
     "                        .background( // [62v43] 禁用图标块降alpha同文字0.55\n                            (if (iconRes == R.drawable.ic_settings_github) {\n                                MochiIconGithubBlock // [62v42] 色表\n                            } else {\n                                iconColor\n                            }).copy(alpha = if (enabled) 1f else 0.55f),\n                        ),", "icon block disabled alpha", 1),
    (SG, "                        tint = Color.White,",
     "                        tint = Color.White.copy(alpha = if (enabled) 1f else 0.55f), // [62v43] 禁用字形降alpha", "icon glyph disabled alpha", 1),
    (SG, "                    tint = iconColor,",
     "                    tint = iconColor.copy(alpha = if (enabled) 1f else 0.38f), // [62v43] 关流光禁用图标降alpha同文字", "icon line disabled alpha", 1),
    (SG, "                tint = MaterialTheme.colorScheme.outline, // [62v1][62v7] 右小箭头二级页同",
     "                tint = MaterialTheme.colorScheme.outline.copy( // [62v1][62v7] 右小箭头二级页同 [62v43] 禁用箭头降alpha\n                    alpha = if (enabled) 1f else if (LiquidGlassState.iosStyleEnabled) 0.55f else 0.38f,\n                ),", "chevron disabled alpha", 1),
    (SG, "        tint = MaterialTheme.colorScheme.onSurfaceVariant,\n        modifier = Modifier\n            .clip(RoundedCornerShape(50))",
     "        tint = MaterialTheme.colorScheme.onSurfaceVariant.copy( // [62v43] 禁用输入框图标降alpha同文字\n            alpha = if (enabled) 1f else if (LiquidGlassState.iosStyleEnabled) 0.55f else 0.38f,\n        ),\n        modifier = Modifier\n            .clip(RoundedCornerShape(50))", "textfield icon disabled alpha", 1),
    # ---- sheet内卡卡底统一 + SheetSurface弹窗/sheet底单源（不随调用方token） ----
    (BS, "                    color = MaterialTheme.colorScheme.surfaceBright,",
     "                    color = settingsCardColor(), // [62v43] sheet内卡同设置卡底（浅白卡/深bright）", "option sheet card color", 1),
    (BS, "                                    sheetColor.copy(alpha = mochiDialogAlpha(mochiLight)), // [62v27] 单源",
     "                                    mochiDialogContainerColor(), // [62v43] 弹窗/sheet底统一单源，不随调用方token三套", "sheet surface dialog color", 1),
    # ---- OptionMenu：流光开去黑影 + 内卡同设置卡底 ----
    (OM, "import com.github.avbox.osc.ui.theme.ContinuousMenuItem\n",
     "import com.github.avbox.osc.ui.theme.ContinuousMenuItem\nimport com.github.avbox.osc.ui.theme.LiquidGlassState // [62v43] 流光开菜单去黑影\n", "menu glass import", 1),
    (OM, "        shadowElevation = 4.dp,",
     "        shadowElevation = if (LiquidGlassState.iosStyleEnabled) 0.dp else 4.dp, // [62v43] 流光开去黑影，关时原4dp", "menu shadow", 1),
    (OM, "        color = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceBright, offAlpha = 1f), // [62v25] 菜单内卡同玻璃化",
     "        color = mochiCardContainerColor(settingsCardColor(), offAlpha = 1f), // [62v25][62v43] 菜单内卡同设置卡底玻璃化", "menu card color", 1),
    # ---- 统计页：五处卡底统一 + 两弹窗迁主体弹窗 + 称号浮层弹窗玻璃 ----
    (WS, "import com.github.avbox.osc.ui.components.AppTopBarScaffold\n",
     "import com.github.avbox.osc.ui.components.AVBoxAlertDialog // [62v43] 称号/源弹窗走主体弹窗玻璃\nimport com.github.avbox.osc.ui.components.AppTopBarScaffold\nimport com.github.avbox.osc.ui.components.settingsCardColor // [62v43] 统计卡底单源\n", "stats imports", 1),
    (WS, "            color = MaterialTheme.colorScheme.surface,\n",
     "            color = settingsCardColor(), // [62v43] 统计卡底同设置单源\n", "stats card color x3", 3),
    (WS, "        color = MaterialTheme.colorScheme.surface,\n",
     "        color = settingsCardColor(), // [62v43] 统计小卡底同设置单源\n", "stats statcard color", 1),
    (WS, "                        MaterialTheme.colorScheme.surface\n",
     "                        settingsCardColor() // [62v43] 未选周期chip同设置卡底\n", "stats chip color", 1),
    (WS, "        AlertDialog(\n",
     "        AVBoxAlertDialog( // [62v43] 走SheetSurface玻璃高光描边，不再直用material弹窗\n", "stats dialog migrate x2", 2),
    (WS, "            color = MaterialTheme.colorScheme.surface.copy(alpha = 0.55f),\n            shadowElevation = 12.dp,",
     "            color = if (LiquidGlassState.iosStyleEnabled) {\n                mochiDialogContainerColor() // [62v43] 称号浮层同弹窗玻璃单源，不再alpha0.55写死\n            } else {\n                MaterialTheme.colorScheme.surface.copy(alpha = 0.55f)\n            },\n            shadowElevation = if (LiquidGlassState.iosStyleEnabled) 0.dp else 12.dp, // [62v43] 流光开去黑影，关时原12dp", "title overlay glass", 1),
    # ---- 头像弹窗迁主体弹窗 ----
    (AI, "import com.github.avbox.osc.ui.components.settingsCardColor // [62v9] 卡色单源\n",
     "import com.github.avbox.osc.ui.components.settingsCardColor // [62v9] 卡色单源\nimport com.github.avbox.osc.ui.components.AVBoxAlertDialog // [62v43] 头像弹窗走主体弹窗玻璃\n", "avatar dialog import", 1),
    (AI, "        AlertDialog(\n            onDismissRequest = { showAvatarDialog = false },",
     "        AVBoxAlertDialog( // [62v43] 走SheetSurface玻璃高光描边，不再直用material弹窗\n            onDismissRequest = { showAvatarDialog = false },", "avatar dialog migrate", 1),
    # ---- 首页：sheet内卡卡底统一 + 胶囊底/alpha单源 ----
    (HOME, "import com.github.avbox.osc.ui.components.mochiIsLight // [62v27] 单源深浅\n",
     "import com.github.avbox.osc.ui.components.mochiIsLight // [62v27] 单源深浅\nimport com.github.avbox.osc.ui.components.mochiCardAlpha // [62v43] 胶囊alpha单源\nimport com.github.avbox.osc.ui.components.settingsCardColor // [62v43] sheet内卡/胶囊底单源\n", "home imports", 1),
    (HOME, "                                } else {\n                                    MaterialTheme.colorScheme.surfaceBright\n                                },",
     "                                } else {\n                                    settingsCardColor() // [62v43] sheet内卡同设置卡底\n                                },", "home sheet card color", 1),
    (HOME, "                            position = SettingsCardPosition.SINGLE,\n                            color = MaterialTheme.colorScheme.surfaceBright,",
     "                            position = SettingsCardPosition.SINGLE,\n                            color = settingsCardColor(), // [62v43] sheet内卡同设置卡底", "home sheet manage card color", 1),
    (HOME, "                    (containerColor ?: MaterialTheme.colorScheme.surface)\n                        .copy(alpha = 0.55f)",
     "                    (containerColor ?: settingsCardColor())\n                        .copy(alpha = mochiCardAlpha(mochiIsLight())) // [62v43] 胶囊底同设置卡、alpha走单源不再0.55写死", "home capsule alpha", 1),
    # ---- 配置管理：分段钮/sheet内卡/文件圆卡底统一 ----
    (CFG, "import com.github.avbox.osc.ui.components.glassSurface\n",
     "import com.github.avbox.osc.ui.components.glassSurface\nimport com.github.avbox.osc.ui.components.settingsCardColor // [62v43] 分段钮/sheet内卡/文件圆底单源\n", "config import", 1),
    (CFG, "                containerColor = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceBright, offAlpha = 1f), // [62v22] 分段钮玻璃色",
     "                containerColor = mochiCardContainerColor(settingsCardColor(), offAlpha = 1f), // [62v22][62v43] 分段钮同设置卡底玻璃色", "config segment color", 1),
    (CFG, "                    color = MaterialTheme.colorScheme.surfaceBright,",
     "                    color = settingsCardColor(), // [62v43] sheet内卡同设置卡底", "config sheet card color", 1),
    (CFG, "                        .glassSurface(CircleShape, MaterialTheme.colorScheme.surfaceBright)",
     "                        .glassSurface(CircleShape, settingsCardColor()) // [62v43] 文件圆贴片同设置卡底", "config file circle color", 1),
    # ---- 详情卡底统一（流光开深色bright不再lowest反向；关时原lowest 0.5逐值） ----
    (DET, "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v27] 流光玻璃开关\n",
     "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v27] 流光玻璃开关\nimport com.github.avbox.osc.ui.components.settingsCardColor // [62v43] 详情卡底单源\n", "detail import", 1),
    (DET, "internal fun detailCardColor(): Color =\n    MaterialTheme.colorScheme.surfaceContainerLowest.copy(\n        // [62v27] 流光开卡alpha对齐设置页规格，关时原0.5逐值不变\n        alpha = if (LiquidGlassState.iosStyleEnabled) {\n            mochiCardAlpha(mochiIsLight())\n        } else {\n            DetailCardAlpha\n        },\n    )",
     "internal fun detailCardColor(): Color =\n    if (LiquidGlassState.iosStyleEnabled) {\n        // [62v43] 流光开详情卡底同设置单源（深色bright不再lowest反向），alpha走单源\n        settingsCardColor().copy(alpha = mochiCardAlpha(mochiIsLight()))\n    } else {\n        MaterialTheme.colorScheme.surfaceContainerLowest.copy(alpha = DetailCardAlpha)\n    }", "detail card color", 1),
    # ---- 主题页：禁用alpha统一 + 滑杆值chip/加号复位圆贴片玻璃化 ----
    (THEME, "import com.github.avbox.osc.ui.components.mochiIsLight // [62v34] 主题模式深色分割线同我的页\n",
     "import com.github.avbox.osc.ui.components.mochiIsLight // [62v34] 主题模式深色分割线同我的页\nimport com.github.avbox.osc.ui.components.mochiCardBorder // [62v43] 贴片白描边\nimport com.github.avbox.osc.ui.components.mochiCardContainerColor // [62v43] 贴片玻璃化\n", "theme imports", 1),
    (THEME, "private const val DisabledAlpha = 0.45f",
     "private const val DisabledAlpha = 0.38f // [62v43] 禁用alpha统一同文字（关0.38/流光0.55）", "theme disabled alpha const", 1),
    (THEME, "                    } else if (LiquidGlassState.iosStyleEnabled) {\n                        0.60f\n                    } else {",
     "                    } else if (LiquidGlassState.iosStyleEnabled) {\n                        0.55f // [62v43] 禁用alpha统一同文字\n                    } else {", "theme dropdown disabled alpha", 1),
    (THEME, "            Surface(\n                shape = RoundedCornerShape(8.dp),\n                color = MaterialTheme.colorScheme.surfaceVariant,\n                contentColor = MaterialTheme.colorScheme.onSurfaceVariant,\n            ) {",
     "            Surface(\n                shape = RoundedCornerShape(8.dp),\n                color = mochiCardContainerColor(MaterialTheme.colorScheme.surfaceVariant, offAlpha = 1f), // [62v43] 滑杆值chip玻璃化\n                contentColor = MaterialTheme.colorScheme.onSurfaceVariant,\n                border = if (LiquidGlassState.iosStyleEnabled) mochiCardBorder() else null, // [62v43] 贴片白描边\n            ) {", "theme slider chip glass", 1),
    (THEME, ".background(MaterialTheme.colorScheme.surfaceVariant, CircleShape),",
     ".background(mochiCardContainerColor(MaterialTheme.colorScheme.surfaceVariant, offAlpha = 1f), CircleShape), // [62v43] 加号/复位圆贴片玻璃化", "theme seed circles glass x2", 2),
]
# 删行类：弹窗迁移后 containerColor/shape 参数与死 import（AVBox弹窗不收这两参，底/形走SheetSurface单源）
REMOVALS = [
    (BS, "import com.github.avbox.osc.ui.components.mochiDialogAlpha // [62v27] 单源\n", "sheet dead alpha import", 1),
    (WS, "import androidx.compose.material3.AlertDialog\n", "stats dead material dialog import", 1),
    (WS, "import com.github.avbox.osc.ui.components.mochiDialogShape // [62v22]\n", "stats dead dialog shape import", 1),
    (WS, "            containerColor = mochiDialogContainerColor(), // [62v22] 弹窗玻璃色\n            shape = mochiDialogShape(), // [62v22] 弹窗圆角\n", "stats dialog params x2", 2),
    (AI, "import androidx.compose.material3.AlertDialog\n", "avatar dead material dialog import", 1),
    (AI, "import com.github.avbox.osc.ui.components.mochiDialogContainerColor // [62v25] 头像弹窗玻璃\n", "avatar dead dialog color import", 1),
    (AI, "import com.github.avbox.osc.ui.components.mochiDialogShape // [62v25]\n", "avatar dead dialog shape import", 1),
    (AI, "            containerColor = mochiDialogContainerColor(), // [62v25] 头像弹窗玻璃色\n            shape = mochiDialogShape(), // [62v25] 头像弹窗圆角\n", "avatar dialog params", 1),
]
for rel, old, new, label, expect in PAIRS:
    p = BASE / rel
    if not p.is_file():
        print("[62v43] missing", p); sys.exit(1)
    t = p.read_text(encoding="utf-8")
    if t.count(new) >= expect:
        print("[62v43]", label, "already"); continue
    n = t.count(old)
    if n != expect:
        print(f"[62v43] {label} anchor count {n} != {expect}: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, expect), encoding="utf-8")
    print("[62v43]", label, "ok x", expect)
for rel, old, label, expect in REMOVALS:
    p = BASE / rel
    if not p.is_file():
        print("[62v43] missing", p); sys.exit(1)
    t = p.read_text(encoding="utf-8")
    n = t.count(old)
    if n == 0 and "[62v43]" in t:
        print("[62v43]", label, "already"); continue
    if n != expect:
        print(f"[62v43] {label} anchor count {n} != {expect}: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, "", expect), encoding="utf-8")
    print("[62v43]", label, "ok x", expect)

def read(rel):
    return (BASE / rel).read_text(encoding="utf-8")
sg, bs, om, ws, ai, home, cfg, det, theme = (read(r) for r in (SG, BS, OM, WS, AI, HOME, CFG, DET, THEME))
checks = [
    ("统计五处卡底单源", ws.count("settingsCardColor()") >= 5 and "colorScheme.surface," not in ws),
    ("详情卡底单源", "settingsCardColor().copy(alpha = mochiCardAlpha(mochiIsLight()))" in det
     and "surfaceContainerLowest.copy(alpha = DetailCardAlpha)" in det),
    ("sheet内卡单源", "color = settingsCardColor(), // [62v43] sheet内卡" in bs
     and home.count("[62v43] sheet内卡同设置卡底") == 2
     and "color = settingsCardColor(), // [62v43] sheet内卡" in cfg),
    ("弹窗底单源", "mochiDialogContainerColor(), // [62v43] 弹窗/sheet底统一单源" in bs
     and "surfaceContainerHigh.copy( // [62v43] 菜单底" in sg),
    ("头像称号弹窗迁移", ws.count("AVBoxAlertDialog(") == 2 and ai.count("AVBoxAlertDialog(") == 1
     and not re.search(r"(?m)^[ ]*AlertDialog\(", ws + ai)
     and "mochiDialogShape" not in ws + ai),
    ("菜单去黑影内卡单源", "shadowElevation = if (LiquidGlassState.iosStyleEnabled) 0.dp else 4.dp" in om
     and "mochiCardContainerColor(settingsCardColor(), offAlpha = 1f)" in om),
    ("贴片玻璃化", sg.count("mochiCardContainerColor(MaterialTheme.colorScheme.surface") == 2
     and theme.count("mochiCardContainerColor(MaterialTheme.colorScheme.surfaceVariant, offAlpha = 1f)") == 3
     and "glassSurface(CircleShape, settingsCardColor())" in cfg
     and "mochiCardContainerColor(settingsCardColor(), offAlpha = 1f)" in cfg),
    ("胶囊称号alpha单源", ".copy(alpha = mochiCardAlpha(mochiIsLight())) // [62v43] 胶囊" in home
     and "mochiDialogContainerColor() // [62v43] 称号浮层" in ws
     and "shadowElevation = if (LiquidGlassState.iosStyleEnabled) 0.dp else 12.dp" in ws),
    ("禁用alpha统一", sg.count("if (enabled) 1f else if (LiquidGlassState.iosStyleEnabled) 0.55f else 0.38f") == 3
     and "copy(alpha = if (enabled) 1f else 0.55f)" in sg
     and "iconColor.copy(alpha = if (enabled) 1f else 0.38f)" in sg
     and "DisabledAlpha = 0.38f" in theme and "0.60f" not in theme),
    ("关时原样锚", "else 4.dp" in om and "else 12.dp" in ws
     and "surface.copy(alpha = 0.55f)" in ws and "offAlpha = 1f" in sg),
    ("注释不吞逗号", not any(re.search(r"(?m)^.*// \[62v43\].*,$", s)
     for s in (sg, bs, om, ws, ai, home, cfg, det, theme))),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v43] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v43] FAILED", failed); sys.exit(1)
print("[62v43] all checks ok")
PY62V43
echo "[62v43] done"

# === 62 v44 (2026-12-16 优化A止血批：分区key防重复崩/反射判定按类缓存/Hero渐变常量化/深浅断言) ===
# ①首页分区 key 裸 id：源站空/重复 id 或撞固定 key(hero/cats/rec/sort_error)即
#   LazyColumn Key already used 崩首页；改 itemsIndexed 前缀+index+id，零视觉变化。
# ②mochiGlass lens 白名单反射 BFS 原在 effects 内，effects 重应用时重跑；
#   提升到组合层 remember(shape.javaClass) 按类缓存（顶卡 GenericShape 实例
#   每重组新建、类稳定），判定语义逐值不变，GenericShape 仍跳过防闪退。
# ③玻璃深浅判定两处(GlassTopBar/FloatingNavBar)55v7 已改跟 App 主题，
#   本块只读断言防回归，不再改（按基线锚点再打会 count0 构建红）。
# ④DetailHero drawWithContent 每 draw map/toTypedArray 分配颜色 stops；
#   提升顶层常量（原表达式保留逐值一致），draw 内零 stops 分配。
python3 - <<'PY62V44'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
HOME = BASE / "ui/page/HomePage.kt"
SG = BASE / "ui/components/SettingsGroup.kt"
HERO = BASE / "ui/DetailHero.kt"
GTB = BASE / "ui/components/GlassTopBar.kt"
NAV = BASE / "ui/navbar/FloatingNavBar.kt"
for p in (HOME, SG, HERO, GTB, NAV):
    if not p.is_file():
        print("[62v44] missing", p); sys.exit(1)
PAIRS = [
    (HOME, "                items(partitions, key = { it.sort.id.orEmpty() }) { p ->",
     "                itemsIndexed(partitions, key = { index, p -> \"partition_${index}_${p.sort.id.orEmpty()}\" }) { _, p -> // [62v44] key带index防空/重复id崩首页",
     "home partition key"),
    (SG, """    val distortionPx = with(density) { (LiquidGlassState.config.distortionDp.coerceIn(0f, 40f) * 0.5f).dp.toPx() } // [62v36]
    return this.drawBackdrop(""",
     """    val distortionPx = with(density) { (LiquidGlassState.config.distortionDp.coerceIn(0f, 40f) * 0.5f).dp.toPx() } // [62v36]
    // [62v44] lens白名单判定按形状类缓存：类不变接口集不变，BFS只跑一次；GenericShape顶卡仍跳过
    val lensShapeSupported = remember(shape.javaClass) { // [62v44]
        shape is CornerBasedShape || shape is AbsoluteRoundedCornerShape || run { // [62v38][62v39] shapes是backdrop implementation依赖引不到，类名反射认第三类白名单
            val queue = ArrayDeque<Class<*>>()
            queue.add(shape.javaClass)
            var found = false
            while (queue.isNotEmpty() && !found) {
                val cls = queue.removeFirst()
                if (cls.name == "com.kyant.shapes.RoundedRectangularShape") found = true else queue.addAll(cls.interfaces.asList())
            }
            found
        }
    }
    return this.drawBackdrop(""",
     "lens gate remember"),
    (SG, """            // [62v38] lens只认白名单形状，GenericShape顶卡跳过防UnsupportedOperationException闪退
            val lensShapeSupported = shape is CornerBasedShape || shape is AbsoluteRoundedCornerShape || run { // [62v38][62v39] shapes是backdrop implementation依赖引不到，类名反射认第三类白名单
                val queue = ArrayDeque<Class<*>>()
                queue.add(shape.javaClass)
                var found = false
                while (queue.isNotEmpty() && !found) {
                    val cls = queue.removeFirst()
                    if (cls.name == "com.kyant.shapes.RoundedRectangularShape") found = true else queue.addAll(cls.interfaces.asList())
                }
                found
            }
""",
     """            // [62v38] lens只认白名单形状，GenericShape顶卡跳过防UnsupportedOperationException闪退；判定见组合层缓存 [62v44]
""",
     "lens gate effects dedup"),
    (HERO, """private val DetailHeroFadeStops = arrayOf(
    0.75f to 0.05f,
    0.84f to 0.40f,
    0.90f to 0.72f,
    0.96f to 0.92f,
    1f to 1f,
)
""",
     """private val DetailHeroFadeStops = arrayOf(
    0.75f to 0.05f,
    0.84f to 0.40f,
    0.90f to 0.72f,
    0.96f to 0.92f,
    1f to 1f,
)

// [62v44] 颜色stops类加载时算一次，draw内不再map/toTypedArray分配；原表达式逐值不变
private val DetailHeroFadeColorStops = DetailHeroFadeStops
    .map { (position, alpha) -> position to Color.White.copy(alpha = 1f - alpha) }
    .toTypedArray()
""",
     "hero fade stops const"),
    (HERO, """                            brush = Brush.verticalGradient(
                                *DetailHeroFadeStops
                                    .map { (position, alpha) -> position to Color.White.copy(alpha = 1f - alpha) }
                                    .toTypedArray(),
                            ),""",
     """                            brush = Brush.verticalGradient(*DetailHeroFadeColorStops), // [62v44] stops常量化""",
     "hero fade draw const"),
]
for p, old, new, label in PAIRS:
    t = p.read_text(encoding="utf-8")
    if new in t:
        print("[62v44]", label, "already"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v44] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v44]", label, "ok")
home = HOME.read_text(encoding="utf-8"); sg = SG.read_text(encoding="utf-8")
hero = HERO.read_text(encoding="utf-8"); gtb = GTB.read_text(encoding="utf-8"); nav = NAV.read_text(encoding="utf-8")
checks = [
    ("分区key带index唯一", home.count('itemsIndexed(partitions, key = { index, p -> "partition_${index}_${p.sort.id.orEmpty()}" })') == 1
     and "items(partitions, key = { it.sort.id.orEmpty() })" not in home),
    ("lens判定组合层缓存唯一", sg.count("val lensShapeSupported = remember(shape.javaClass)") == 1
     and sg.count('\"com.kyant.shapes.RoundedRectangularShape\"') == 1
     and sg.count("queue.addAll(cls.interfaces.asList())") == 1),
    ("effects内判定清零", "val lensShapeSupported = shape is CornerBasedShape" not in sg
     and "if (refraction && lensShapeSupported && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)" in sg
     and sg.count("lens(refractionPx") == 1),
    ("深浅判定跟App主题两处", "!AppThemeState.isDark(isSystemInDarkTheme())" in gtb
     and "!AppThemeState.isDark(isSystemInDarkTheme())" in nav
     and "= !isSystemInDarkTheme()" not in gtb and "= !isSystemInDarkTheme()" not in nav),
    ("hero stops常量唯一", hero.count("private val DetailHeroFadeColorStops") == 1
     and hero.count("Brush.verticalGradient(*DetailHeroFadeColorStops)") == 1
     and hero.count(".toTypedArray()") == 1),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v44] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v44] FAILED", failed); sys.exit(1)
print("[62v44] all checks ok")
PY62V44
echo "[62v44] done"

set -e
# === 62 v45 (2026-12-16 优化B性能批·UI子集：collect生命周期/模糊图降采样/海报key) ===
# 范围（先核后改，只做低风险机械子集；Pager降档/底栏结构/Coil单层缓存拆出，见报告）：
# ①collectAsState→collectAsStateWithLifecycle：11文件59处，逐处核过全是StateFlow
#   （含52 halfScreen、59 watchRoomState×3）；PlayerSurfaceHost的Flow+initial与
#   57/59/61自有页、音乐区不在本块。默认min STARTED：前台行为不变，
#   后台STOPPED不再重组，回前台取最新值；toast/playSignal是StateFlow状态非事件流，
#   后台期间的变化回前台才消费（原写法后台即消费但不可见）。
# ②全屏模糊背景降采样：PosterBackdrop(详情非flat/音乐播放页)+HomeHeroBackdrop
#   原按全屏px解码再blur40dp；改按屏幕dp/3×密度解码（1080×2400→约360×800，
#   位图约1/9），模糊半径/罩纱/调色板取色不变。普通海报Coil已按布局约束解码，不动。
# ③DetailHero下一张预载原无size=原图全解码进内存缓存且与显示尺寸key不同必不命中；
#   改64×64+禁内存缓存，只暖磁盘字节。
# ④分区/搜索结果海报行补key（index_id_name，与HomeGrid/Partition现行口径一致，
#   防同位复用串图；不承诺重排跟随）。其余无key列表多为无状态chip/行，index key
#   与默认行为等价，不做。
python3 - <<'PY62V45'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
POSTER_BG = BASE / "ui/components/PosterBackdrop.kt"
VODPOSTER = BASE / "ui/components/VodPoster.kt"
HOME_BG = BASE / "ui/components/HomeHeroBackdrop.kt"
HERO = BASE / "ui/DetailHero.kt"
HOME = BASE / "ui/page/HomePage.kt"
SEARCH_LIST = BASE / "ui/SearchListScreens.kt"
MAIN = BASE / "ui/page/MainScreen.kt"
NAV = BASE / "ui/navbar/FloatingNavBar.kt"
for p in (POSTER_BG, VODPOSTER, HOME_BG, HERO, HOME, SEARCH_LIST, MAIN, NAV):
    if not p.is_file():
        print("[62v45] missing", p); sys.exit(1)

PAIRS = [
    # ---- ② PosterBackdrop 降采样 ----
    (POSTER_BG, """import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier""",
     """import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier""",
     "posterbg remember import"),
    (POSTER_BG, """import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.unit.dp
import coil3.Image
import coil3.compose.AsyncImage
import coil3.compose.AsyncImagePainter""",
     """import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.dp
import coil3.Image
import coil3.compose.AsyncImage
import coil3.compose.AsyncImagePainter
import coil3.compose.LocalPlatformContext
import coil3.request.ImageRequest""",
     "posterbg imports"),
    (POSTER_BG, """    Box(modifier = modifier.fillMaxSize()) {
        if (!pic.isNullOrEmpty()) {
            AsyncImage(
                model = pic,""",
     """    // [62v45] 模糊背景只按屏幕1/3解码：blur40dp后细节全丢，全屏px解码纯浪费内存/CPU
    val configuration = LocalConfiguration.current
    val density = LocalDensity.current
    val context = LocalPlatformContext.current
    val backdropRequest = remember(pic, configuration.screenWidthDp, configuration.screenHeightDp, density) {
        val widthPx = with(density) { (configuration.screenWidthDp / 3).dp.roundToPx() }.coerceAtLeast(1)
        val heightPx = with(density) { (configuration.screenHeightDp / 3).dp.roundToPx() }.coerceAtLeast(1)
        ImageRequest.Builder(context).data(pic).size(widthPx, heightPx).build()
    }
    Box(modifier = modifier.fillMaxSize()) {
        if (!pic.isNullOrEmpty()) {
            AsyncImage(
                model = backdropRequest,""",
     "posterbg downsample"),
    # ---- ② VodPoster 可选解码上限（仅模糊背景调用方传） ----
    (VODPOSTER, """    tmdbPath: String? = null,
    onImage: ((Image) -> Unit)? = null,
) {""",
     """    tmdbPath: String? = null,
    onImage: ((Image) -> Unit)? = null,
    decodeBoundsPx: Pair<Int, Int>? = null, // [62v45] 模糊背景降采样上限；null=按布局约束解码（普通海报不变）
) {""",
     "vodposter param"),
    (VODPOSTER, """    val request = remember(context, posterUrl, preferLarge) {
        ImageRequest.Builder(context)
            .data(posterUrl)
            .apply {
                if (preferLarge) crossfade(true) else transitionFactory(Transition.Factory.NONE)
            }
            .build()
    }
    val baseRequest = remember(context, pic) {
        ImageRequest.Builder(context)
            .data(pic)
            .transitionFactory(Transition.Factory.NONE)
            .build()
    }""",
     """    val request = remember(context, posterUrl, preferLarge, decodeBoundsPx) {
        ImageRequest.Builder(context)
            .data(posterUrl)
            .apply {
                decodeBoundsPx?.let { size(it.first, it.second) } // [62v45]
                if (preferLarge) crossfade(true) else transitionFactory(Transition.Factory.NONE)
            }
            .build()
    }
    val baseRequest = remember(context, pic, decodeBoundsPx) {
        ImageRequest.Builder(context)
            .data(pic)
            .apply { decodeBoundsPx?.let { size(it.first, it.second) } } // [62v45]
            .transitionFactory(Transition.Factory.NONE)
            .build()
    }""",
     "vodposter request size"),
    # ---- ② HomeHeroBackdrop 传 1/3 上限 ----
    (HOME_BG, """import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.unit.dp""",
     """import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.dp""",
     "homebg density import"),
    (HOME_BG, """    val screenHeightDp = LocalConfiguration.current.screenHeightDp""",
     """    val configuration = LocalConfiguration.current
    val screenHeightDp = configuration.screenHeightDp
    val density = LocalDensity.current
    // [62v45] 首页模糊背景同PosterBackdrop口径：屏幕1/3解码，blur40dp效果不变
    val decodeBoundsPx = remember(configuration.screenWidthDp, configuration.screenHeightDp, density) {
        with(density) { (configuration.screenWidthDp / 3).dp.roundToPx() }.coerceAtLeast(1) to
            with(density) { (configuration.screenHeightDp / 3).dp.roundToPx() }.coerceAtLeast(1)
    }""",
     "homebg bounds"),
    (HOME_BG, """                VodPoster(
                    name = null,
                    pic = target,
                    size = PosterSize.LARGE,""",
     """                VodPoster(
                    name = null,
                    pic = target,
                    size = PosterSize.LARGE,
                    decodeBoundsPx = decodeBoundsPx, // [62v45]""",
     "homebg pass bounds"),
    # ---- ③ DetailHero 预载只暖磁盘 ----
    (HERO, "import coil3.request.ImageRequest\n",
     "import coil3.request.CachePolicy // [62v45]\nimport coil3.request.ImageRequest\n",
     "hero cachepolicy import"),
    (HERO, """            val request = ImageRequest.Builder(context).data(urls[(index + 1) % urls.size]).build()""",
     """            // [62v45] 预载只暖磁盘字节：原无size按原图全解码进内存缓存，且与显示尺寸key不同必不命中
            val request = ImageRequest.Builder(context).data(urls[(index + 1) % urls.size])
                .size(64, 64).memoryCachePolicy(CachePolicy.DISABLED).build()""",
     "hero preload disk only"),
    # ---- ④ 海报行补 key ----
    (HOME, """                itemsIndexed(videos) { index, video ->""",
     """                itemsIndexed(videos, key = { index, video -> "${index}_${video.id}_${video.name}" }) { index, video -> // [62v45] 与HomeGrid同口径防同位串图""",
     "home videos key"),
    (SEARCH_LIST, """                    itemsIndexed(result.videos) { _, video ->""",
     """                    itemsIndexed(result.videos, key = { index, video -> "${index}_${video.id}_${video.name}" }) { _, video -> // [62v45] 与HomeGrid同口径防同位串图""",
     "search videos key"),
]
for p, old, new, label in PAIRS:
    t = p.read_text(encoding="utf-8")
    if new in t:
        print("[62v45]", label, "already"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v45] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v45]", label, "ok")

# ---- ① collectAsState → collectAsStateWithLifecycle（计数断言，CI态） ----
COLLECT = {
    "ui/DetailContent.kt": 5,        # 基线4 + 59v27 watchRoomState
    "ui/DetailEpisodes.kt": 6,
    "ui/DetailHero.kt": 8,           # 基线7 + 59v1 watchRoomState
    "ui/DetailScreen.kt": 8,         # 基线6 + 52v1 halfScreen + 59v1 watchRoomState
    "ui/DetailSections.kt": 2,
    "ui/DetailTmdbSections.kt": 4,
    "ui/PartitionListActivity.kt": 3,
    "ui/SearchScreen.kt": 8,
    "ui/page/ConfigManagePage.kt": 13,
    "ui/page/MainScreen.kt": 1,
    "ui/player/CastSheet.kt": 1,
}
RUNTIME_IMPORT = "import androidx.compose.runtime.collectAsState\n"
LIFECYCLE_IMPORT = "import androidx.lifecycle.compose.collectAsStateWithLifecycle"
for rel, want in COLLECT.items():
    p = BASE / rel
    if not p.is_file():
        print("[62v45] missing", p); sys.exit(1)
    t = p.read_text(encoding="utf-8")
    plain = t.count(".collectAsState()")
    if plain == 0 and "[62v45]" in t and t.count(".collectAsStateWithLifecycle()") >= want:
        print("[62v45] collect", rel, "already"); continue
    if plain != want:
        print(f"[62v45] collect {rel} count {plain} != {want}（CI态漂移，先核再改）"); sys.exit(1)
    if t.count(RUNTIME_IMPORT) != 1:
        print(f"[62v45] collect {rel} runtime import count {t.count(RUNTIME_IMPORT)} != 1"); sys.exit(1)
    if LIFECYCLE_IMPORT in t:
        # 已有生命周期import（如MainScreen）：删runtime import，标记打在调用行
        t = t.replace(RUNTIME_IMPORT, "", 1)
        t = t.replace(".collectAsState()", ".collectAsStateWithLifecycle() // [62v45]", 1)
    else:
        t = t.replace(RUNTIME_IMPORT, LIFECYCLE_IMPORT + " // [62v45]\n", 1)
    t = t.replace(".collectAsState()", ".collectAsStateWithLifecycle()")
    p.write_text(t, encoding="utf-8")
    print("[62v45] collect", rel, want, "ok")

# ---- 自检 ----
def read(p):
    return p.read_text(encoding="utf-8")
poster_bg, vodposter, home_bg = read(POSTER_BG), read(VODPOSTER), read(HOME_BG)
hero, home, search_list = read(HERO), read(HOME), read(SEARCH_LIST)
main, nav = read(MAIN), read(NAV)
checks = [
    ("posterbg降采样唯一", poster_bg.count("model = backdropRequest") == 1
     and poster_bg.count("configuration.screenWidthDp / 3") == 1
     and "model = pic" not in poster_bg
     and "blur(BackdropBlurRadius)" in poster_bg),
    ("vodposter上限参数", vodposter.count("decodeBoundsPx: Pair<Int, Int>? = null") == 1
     and vodposter.count("size(it.first, it.second)") == 2),
    ("homebg传上限", home_bg.count("decodeBoundsPx = decodeBoundsPx") == 1
     and "blur(HomeHeroBackdropBlurRadius)" in home_bg),
    ("hero预载只暖磁盘", hero.count(".size(64, 64).memoryCachePolicy(CachePolicy.DISABLED)") == 1
     and hero.count("import coil3.request.CachePolicy") == 1),
    ("海报key两处", home.count('itemsIndexed(videos, key = { index, video -> "${index}_${video.id}_${video.name}" })') == 1
     and search_list.count('itemsIndexed(result.videos, key = { index, video -> "${index}_${video.id}_${video.name}" })') == 1),
    ("collect清零59处", all(
        read(BASE / rel).count(".collectAsState()") == 0
        and read(BASE / rel).count(".collectAsStateWithLifecycle()") >= want
        and "import androidx.compose.runtime.collectAsState\n" not in read(BASE / rel)
        for rel, want in COLLECT.items())),
    # 拆出项防误改：Pager档位与底栏门控本块不动（关玻璃本就不组合FloatingNavBar）
    ("pager未动", "beyondViewportPageCount = 3" in main),
    ("底栏关玻璃短路在位", ("val liquidGlassEnabled = liquidGlassConfig.navbarEnabled &&" in main
     or "val liquidGlassEnabled = LiquidGlassState.navbarEffectiveEnabled &&" in main) # [62v49] 二跑认总闸终形
     and "val surfaceNavVisible = !liquidGlassEnabled" in main
     and nav.count("drawBackdrop(") == 3),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[62v45] check", n, "ok" if ok else "FAIL")
if failed:
    print("[62v45] FAILED", failed); sys.exit(1)
print("[62v45] all checks ok")
PY62V45
echo "[62v45] done"

set -e
# === 62 v46 (2026-12-16 优化C结构批·子任务3：拼合组单层化) ===
# 核实（真实 CI 态 overlay 全链核对）：我的页 3 拼合组共 11 段（配置 4+多设备 3+默认页 4，
#   多设备组 title="多设备" 为 57 注入），另有关于组 title=null 内含单张 SINGLE（非拼合、不开）；
#   每段 SettingsCard 各起一层 mochiGlass/drawBackdrop 真模糊；顶卡三板块另 3 层，合计 15 层。
#   二级页同病：播放 13 段/3 组、偏好 15 段/3 组、主题拼合 9 段/2 组。
# 改法（opt-in，不动默认）：SettingsGroup 新增 singleLayer 参数（默认 false），
#   开且流光玻璃开时整组只起一层 mochiGlass（圆角24/卡色alpha/白描边同单卡规格，
#   refraction=false 同拼合段原口径、不加 lens/内阴影），组内拼合段
#   （FIRST/MIDDLE/LAST 且未显式传 color/shape）不再各自起层，只留内容+分割线；
#   分割线口径不变（浅色左右16缩进细线、深色满宽、线色 token）。
#   浅色 seamless 同 v35（高光/柔影/渐变关，逐值同旧）；深色高光/柔影/对角渐变
#   由每段重启改为整组一次（行间不再叠高光/影线，渐变按组高连续）——视觉差明说，
#   待装机深浅两色对照。关流光 singleLayer 不生效，逐行走原 Surface，原样恢复。
# 不开的组（防误改）：我的页关于组单张 SINGLE（title=null 同形行，禁整批替换误开）、
#   主题颜色组 4 张 SINGLE 官方分卡（中间 Spacer 间隔）、
#   主题模式组单张 SINGLE（无收益）、sheet 内动态组（BottomSheet 选项/
#   ConfigManage 仓库列表/Home 源 sheet，浮层无柔光 backdrop 走降级、段数动态）、
#   组外 SINGLE 卡（主题预览/ConfigSync/追剧卡）全部原样。
# 层数：我的页列表 12→4（拼合 11→3+关于 SINGLE 1 不动，+顶卡 3 不动，合计 15→7）；播放 13→3、偏好 15→3、
#   主题拼合 9→2。模糊总面积不变，省的是每段一遍 RenderEffect/图层合成与
#   高光/影/渐变重启，体感收益待装机帧率对照，不夸大。
python3 - <<'PY62V46'
import pathlib, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
SG = BASE / "ui/components/SettingsGroup.kt"
MINE = BASE / "ui/page/SettingsPage.kt"
THEME = BASE / "ui/page/ThemeSettingsPage.kt"
PLAY = BASE / "ui/page/PlaySettingsPage.kt"
PREF = BASE / "ui/page/PreferenceSettingsPage.kt"
for p in (SG, MINE, THEME, PLAY, PREF):
    if not p.is_file():
        print("[62v46] missing", p); sys.exit(1)

PAIRS = [
    # ---- ① 组单层标记（CompositionLocal，默认关） ----
    (SG, "val LocalMochiBackdrop = compositionLocalOf<LayerBackdrop?> { null }",
     "val LocalMochiBackdrop = compositionLocalOf<LayerBackdrop?> { null }\n"
     "\n"
     "// [62v46] 拼合组单层化标记：组容器已起整层玻璃时，组内拼合段不再各自起层\n"
     "val LocalMochiGroupGlass = compositionLocalOf { false } // [62v46]",
     "group glass local"),
    # ---- ② SettingsCard：组单层内拼合段跳过自有玻璃层 ----
    (SG, "    if (mochi) { // [62v16] 真模糊玻璃卡：采样柔光层 blur",
     "    if (mochi && LocalMochiGroupGlass.current && // [62v46] 组单层内拼合段不另起模糊/描边/渐变\n"
     "        position != SettingsCardPosition.SINGLE && color == null && shape == null // [62v46] 显式传色/形仍自有层，防丢色\n"
     "    ) {\n"
     "        Box(modifier = modifier.fillMaxWidth()) { // [62v46] 只留内容+分割线（cardContent 内），外框/玻璃归组容器\n"
     "            cardContent()\n"
     "        }\n"
     "    } else if (mochi) { // [62v16] 真模糊玻璃卡：采样柔光层 blur",
     "card group-glass skip"),
    # ---- ③ SettingsGroup：singleLayer 参数 + 整组一层玻璃 ----
    (SG, """fun SettingsGroup(
    title: String?,
    modifier: Modifier = Modifier,
    wechat: Boolean = false, // [62v1]
    content: @Composable ColumnScope.() -> Unit,
) {""",
     """fun SettingsGroup(
    title: String?,
    modifier: Modifier = Modifier,
    wechat: Boolean = false, // [62v1]
    singleLayer: Boolean = false, // [62v46] 拼合组单层化 opt-in：默认关，sheet/分卡组原样
    content: @Composable ColumnScope.() -> Unit,
) {""",
     "group singleLayer param"),
    (SG, """        if (!wechat) title?.let { // [62v1]
            Text(
                text = it,
                style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(start = 4.dp, bottom = 6.dp), // [62v7] 分组标题收小
            )
        }
        content()
    }
}""",
     """        if (!wechat) title?.let { // [62v1]
            Text(
                text = it,
                style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(start = 4.dp, bottom = 6.dp), // [62v7] 分组标题收小
            )
        }
        if (singleLayer && LiquidGlassState.iosStyleEnabled) { // [62v46] 整组一层玻璃；关流光走下方原样
            val mochiLight = mochiIsLight() // [62v46] 深浅单源
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .mochiGlass(
                        MochiShape, // [62v46] 圆角24单源同单卡
                        settingsCardColor().copy(alpha = mochiCardAlpha(mochiLight)), // [62v46] 卡色/alpha单源同拼合段
                        highlightAlpha = if (mochiLight) 0f else 0.16f, // [62v46] 浅色同v35无缝关渐变、深色整组一次
                        seamless = mochiLight, // [62v46] 浅色关高光/柔影防叠线，深色外框一次
                        refraction = false, // [62v46] 同拼合段原口径：不加lens/内阴影
                    )
                    .border(MochiBorderWidth, mochiBorderColor(mochiLight), MochiShape), // [62v46] 外框一次，同逐段mochiBorder拼合终形
            ) {
                Box(modifier = Modifier.clip(MochiShape)) { // [62v46] 涟漪裁组圆角，柔影在外层不裁
                    CompositionLocalProvider(LocalMochiGroupGlass provides true) { // [62v46]
                        Column(verticalArrangement = Arrangement.spacedBy(0.dp)) { // [62v46] 组内拼合无间隙同原
                            content()
                        }
                    }
                }
            }
        } else {
            content()
        }
    }
}""",
     "group single glass layer"),
    # ---- ④ 二级页拼合组 opt-in（主题只开动态/效果两拼合组，分卡组不动） ----
    (THEME, "SettingsGroup(title = stringResource(R.string.theme_dynamic_color)) {",
     "SettingsGroup(title = stringResource(R.string.theme_dynamic_color), singleLayer = true) { // [62v46] 拼合组单层",
     "theme dynamic group"),
    (THEME, "SettingsGroup(title = stringResource(R.string.theme_app_effects)) {",
     "SettingsGroup(title = stringResource(R.string.theme_app_effects), singleLayer = true) { // [62v46] 拼合组单层",
     "theme effects group"),
    (PLAY, "SettingsGroup(title = stringResource(R.string.settings_group_play_picture)) {",
     "SettingsGroup(title = stringResource(R.string.settings_group_play_picture), singleLayer = true) { // [62v46] 拼合组单层",
     "play picture group"),
    (PLAY, "SettingsGroup(title = stringResource(R.string.settings_group_play_behavior)) {",
     "SettingsGroup(title = stringResource(R.string.settings_group_play_behavior), singleLayer = true) { // [62v46] 拼合组单层",
     "play behavior group"),
    (PLAY, "SettingsGroup(title = stringResource(R.string.settings_group_preload_cache)) {",
     "SettingsGroup(title = stringResource(R.string.settings_group_preload_cache), singleLayer = true) { // [62v46] 拼合组单层",
     "play preload group"),
    (PREF, "SettingsGroup(title = stringResource(R.string.settings_group_language_layout)) {",
     "SettingsGroup(title = stringResource(R.string.settings_group_language_layout), singleLayer = true) { // [62v46] 拼合组单层",
     "pref language group"),
    (PREF, "SettingsGroup(title = stringResource(R.string.settings_group_privacy)) {",
     "SettingsGroup(title = stringResource(R.string.settings_group_privacy), singleLayer = true) { // [62v46] 拼合组单层",
     "pref privacy group"),
    (PREF, "SettingsGroup(title = stringResource(R.string.settings_group_play_search)) {",
     "SettingsGroup(title = stringResource(R.string.settings_group_play_search), singleLayer = true) { // [62v46] 拼合组单层",
     "pref search group"),
]
for path, old, new, label in PAIRS:
    t = path.read_text(encoding="utf-8")
    if new in t:
        print("[62v46]", label, "already"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v46] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    path.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v46]", label, "ok")

# ---- ⑤ 我的页 3 拼合组：两形带上下文唯一锚点（禁整批替换，防误开关于 SINGLE 组） ----
# 形一 title=null 两组靠首段内容区分（配置管理 / 默认页）；形二 title="多设备"（57 注入）。
# 关于组同为 title=null 但内含单张 SINGLE，不在锚点内，⑥断言锁其未开。
MINE_PAIRS = [
    ("            SettingsGroup(wechat = true, title = null) {\n"
     "                SettingsCard(SettingsCardPosition.FIRST, wechat = true) {\n"
     "                    SettingsRow(wechat = true,\n"
     "                        title = stringResource(R.string.settings_config_manage),",
     "            SettingsGroup(wechat = true, title = null, singleLayer = true) { // [62v46] 拼合组单层\n"
     "                SettingsCard(SettingsCardPosition.FIRST, wechat = true) {\n"
     "                    SettingsRow(wechat = true,\n"
     "                        title = stringResource(R.string.settings_config_manage),",
     "mine config group"),
    ("            SettingsGroup(wechat = true, title = \"多设备\") {\n"
     "                SettingsCard(SettingsCardPosition.FIRST, wechat = true) {\n"
     "                    SettingsRow(wechat = true,\n"
     "                        title = \"接收配置\",",
     "            SettingsGroup(wechat = true, title = \"多设备\", singleLayer = true) { // [62v46] 拼合组单层\n"
     "                SettingsCard(SettingsCardPosition.FIRST, wechat = true) {\n"
     "                    SettingsRow(wechat = true,\n"
     "                        title = \"接收配置\",",
     "mine multi-device group"),
    ("            SettingsGroup(wechat = true, title = null) {\n"
     "                SettingsCard(SettingsCardPosition.FIRST, wechat = true) {\n"
     "                    val uiConfig = UiSettingsState.config\n"
     "                    SettingsOptionMenuRow(wechat = true,\n"
     "                        title = stringResource(R.string.settings_default_page),",
     "            SettingsGroup(wechat = true, title = null, singleLayer = true) { // [62v46] 拼合组单层\n"
     "                SettingsCard(SettingsCardPosition.FIRST, wechat = true) {\n"
     "                    val uiConfig = UiSettingsState.config\n"
     "                    SettingsOptionMenuRow(wechat = true,\n"
     "                        title = stringResource(R.string.settings_default_page),",
     "mine default-page group"),
]
for old, new, label in MINE_PAIRS:
    t = MINE.read_text(encoding="utf-8")
    if new in t:
        print("[62v46]", label, "already"); continue
    n = t.count(old)
    if n != 1:
        print(f"[62v46] {label} anchor count {n} != 1"); sys.exit(1)
    MINE.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[62v46]", label, "ok")

# ---- ⑥ 只读断言：不开的组/SINGLE/分割线口径/lens 门控未动 ----
CHECKS = [
    (SG, "refraction = position == SettingsCardPosition.SINGLE", 1, "单卡折射口径未动"),
    (SG, "start = if (mochi && mochiLight) 16.dp else if (mochi) 0.dp else 52.dp", 1, "分割线浅缩进深满宽未动"),
    (SG, "val seamlessStack = mochiLight && position != SettingsCardPosition.SINGLE", 1, "v35无缝口径未动"),
    (SG, "singleLayer: Boolean = false", 1, "默认关"),
    (SG, "LocalMochiGroupGlass provides true", 1, "组标记只一处提供"),
    (THEME, "SettingsGroup(title = stringResource(R.string.theme_color)) {", 1, "主题颜色分卡组未开单层"),
    (THEME, "SettingsGroup(title = stringResource(R.string.theme_mode)) {", 1, "主题模式单卡组未开单层"),
    (MINE, "singleLayer = true", 3, "我的页三拼合组已开"),
    (MINE, "SettingsGroup(wechat = true, title = null) {", 1, "关于SINGLE组未开单层"),
    (THEME, "singleLayer = true", 2, "主题两拼合组已开"),
    (PLAY, "singleLayer = true", 3, "播放三组已开"),
    (PREF, "singleLayer = true", 3, "偏好三组已开"),
]
failed = []
for path, token, want, label in CHECKS:
    got = path.read_text(encoding="utf-8").count(token)
    ok = got == want
    print("[62v46] check", label, got, "ok" if ok else f"FAIL want {want}")
    if not ok:
        failed.append(label)
if failed:
    print("[62v46] FAILED", failed); sys.exit(1)
print("[62v46] all checks ok")
PY62V46
echo "[62v46] done"

# === 62 v25 全覆盖断言：任一关键文件缺包裹/函数即大声失败，禁静默缺页 ===
python3 - <<'PY62V25CHECK'
import pathlib, re, sys
BASE = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
EXPECT = {
    'ui/components/SettingsGroup.kt': ['[62v42]', 'MochiGlassSpec', 'MochiBlueDark', 'mochiTranslucencyScale', 'fun MochiGlowBackdrop(', 'fun Modifier.mochiGlass(', 'fun MochiSurface(', 'fun mochiDialogContainerColor(', 'fun mochiMenuContainerColor(', 'fun settingsCardColor()', 'val LocalMochiBackdrop', 'blur(blurPx)', 'mochiBlurDp', '[62v30] 分割线满宽', '[62v34] 浅色细线', '[62v35]', 'seamlessStack', '[62v36]', '[62v37]', '[62v38]', '[62v39]', '[62v40]', '[62v43]', '[62v44]', 'lensShapeSupported', 'lens(refractionPx', 'InnerShadow(radius = 14.dp', 'refraction = position == SettingsCardPosition.SINGLE', '(color ?: settingsCardColor()).copy(', '[62v46]', 'LocalMochiGroupGlass', 'singleLayer: Boolean = false'],
    'ui/components/BottomSheet.kt': ['val mochi = LiquidGlassState.iosStyleEnabled', '.mochiGlass(', '[62v22]', '[62v43]'],
    'ui/components/OptionMenu.kt': ['mochiMenuContainerColor()', 'mochiCardContainerColor(settingsCardColor(), offAlpha = 1f)', '[62v43]'],
    'ui/page/SettingsPage.kt': ['MochiGlowBackdrop {', 'wechat = true', 'AppInfoHeaderCard(', '[62v46]', 'title = "多设备", singleLayer = true'],
    'ui/page/SettingsAppInfoCard.kt': ['leftPlateShape', 'harbox_avatar_custom', '[62v24]', '[62v29]', '[62v31]', '[62v32]', '[62v33]', '[62v41]', '房内成员能看到你的头像缩略图', 'importCustomAvatar', 'BoxWithConstraints', 'AVBoxAlertDialog(', '[62v43]', 'avatarStart', 'cardHeight'],
    'ui/page/ThemeSettingsPage.kt': ['LiquidGlassState.iosStyleEnabled', 'MochiGlowBackdrop {', '首页、详情、设置页', 'title = "流光玻璃"', 'LiquidGlassState.iosStyleEnabled = false', '[62v34]', '[62v37]', '[62v40]', '[62v46]'],
    'ui/page/PlaySettingsPage.kt': ['import com.github.avbox.osc.ui.components.MochiGlowBackdrop', 'MochiGlowBackdrop {', '[62v46]'],
    'ui/page/PreferenceSettingsPage.kt': ['import com.github.avbox.osc.ui.components.MochiGlowBackdrop', 'MochiGlowBackdrop {', '[62v46]'],
    'ui/page/ConfigManagePage.kt': ['MochiGlowBackdrop', 'MochiSurface', '[62v22]', '[62v43]', '[62v45]'],
    'ui/page/ConfigSyncPage.kt': ['MochiGlowBackdrop', '[62v22]'],
    'ui/page/WatchStatsPage.kt': ['MochiGlowBackdrop', 'mochiDialogContainerColor', '[62v22]', '[62v43]', 'AVBoxAlertDialog('],
    'ui/WatchRoomUi.kt': ['MochiGlowBackdrop', 'mochiCardBorder(),', '[62v23]'],
    'ui/theme/LiquidGlassState.kt': ['iosStyleEnabled', 'LIQUID_GLASS_IOS_STYLE'],
    'util/KVKeys.kt': ['LIQUID_GLASS_IOS_STYLE'],
    'ui/page/HomePage.kt': ['首页流光玻璃', 'mochiBorderColor(mochiIsLight())', '[62v43]', '[62v44]', '[62v45]'],
    'ui/DetailHero.kt': ['DetailHeroFadeColorStops', '[62v44]', '[62v45]'],
    'ui/DetailSections.kt': ['mochiCardAlpha(mochiIsLight())', 'LiquidGlassState.iosStyleEnabled', '[62v43]', '[62v45]'],
}
FORBID = {
    "ui/components/SettingsGroup.kt": ["coerceAtLeast(16f)", "fun shapeFor", "Color(0xFF5A96FF)", "Color(0xFFCDD4E4)", "Color(0xFF485062)"], # [62v34][62v40] 实色分割线残留即失败
    "ui/page/SettingsAppInfoCard.kt": ["从相册选一张图做头像，只存本机", "avatarFile(context).outputStream()", ".clip(CircleShape) // [62v27] 涟漪裁圆同环", ".offset(x = (-10).dp)", ".align(Alignment.BottomEnd)"], # [62v31] 外层圆裁/[62v32] 字左移/[62v33] 徽章右贴残留即失败
    "ui/page/ThemeSettingsPage.kt": ['title = "iOS风"', "Color(0xFF485062)"],  # [62v26][62v40] 旧开关名/写死线色残留即失败
}
failed = []
for rel, tokens in EXPECT.items():
    p = BASE / rel
    if not p.is_file():
        failed.append(f"{rel} 文件缺失"); continue
    t = p.read_text(encoding="utf-8")
    for tok in tokens:
        if tok not in t:
            failed.append(f"{rel} 缺 {tok!r}")
    for tok in FORBID.get(rel, []):
        if tok in t:
            failed.append(f"{rel} 残留旧写法 {tok!r}")
    if re.search(r"(?m)^.*// \[62v\d+\].*,$", t):
        failed.append(f"{rel} 疑似注释吞逗号")
group = (BASE / "ui/components/SettingsGroup.kt").read_text(encoding="utf-8")
if group.count("fun MochiGlowBackdrop(") != 1:
    failed.append("SettingsGroup.kt 柔光单源不唯一")
if failed:
    print("[62v25] 全覆盖断言 FAILED:")
    for f in failed: print("  -", f)
    sys.exit(1)
print("[62v25] 全覆盖断言 ok")
PY62V25CHECK
echo "[62v25] coverage check done"

# === 62v47 合并批:mochiDialogAlpha下限0.55->0.88近实底 ===
python3 - <<'PYEOF72B'
import os, sys
PAIRS72B = {'avbox/app/src/main/java/com/github/avbox/osc/ui/components/SettingsGroup.kt': [('// [62v27] 深色弹窗 alpha 0.78->0.88 保对比；[62v42] 同乘透明度 scale，\n// 下限 0.55 保副文本可读（纯黑同深色 0.88 基准）\nfun mochiDialogAlpha(light: Boolean): Float =\n    ((if (light) 0.82f else 0.88f) * mochiTranslucencyScale()).coerceIn(0.55f, 1f)', '// [62v27] 深色弹窗 alpha 0.78->0.88 保对比；[62v42] 同乘透明度 scale，\n// [62v47] 下限 0.55->0.88 近实底:压视频/半屏弹窗不再透脏,代价全App弹窗/sheet/菜单玻璃感减弱、通透度滑杆对弹窗低于0.88段失效\nfun mochiDialogAlpha(light: Boolean): Float =\n    ((if (light) 0.82f else 0.88f) * mochiTranslucencyScale()).coerceIn(0.88f, 1f) // [62v47]')]}
TOKENS72B = {'avbox/app/src/main/java/com/github/avbox/osc/ui/components/SettingsGroup.kt': ['[62v47]', 'coerceIn(0.88f, 1f)']}
def die72b(m):
    print("[62v47] ERROR " + m, file=sys.stderr); sys.exit(1)
for path72b, pairs72b in PAIRS72B.items():
    if not os.path.isfile(path72b):
        die72b("missing " + path72b)
    t72b = open(path72b, encoding="utf-8").read()
    if "[62v47]" in t72b:
        for tok72b in TOKENS72B[path72b]:
            if tok72b not in t72b:
                die72b("已有标记但缺 " + tok72b + " in " + path72b)
        print("[62v47] 已应用，跳过 " + path72b)
        continue
    for old72b, new72b in pairs72b:
        if t72b.count(old72b) != 1:
            die72b("锚点计数不符 期望 1 实际 %d in %s: %r" % (t72b.count(old72b), path72b, old72b[:80]))
        t72b = t72b.replace(old72b, new72b, 1)
    for tok72b in TOKENS72B[path72b]:
        if tok72b not in t72b:
            die72b("补丁后缺 " + tok72b + " in " + path72b)
    if t72b.count("{") != t72b.count("}"):
        die72b("括号不平衡 " + path72b)
    with open(path72b, "w", encoding="utf-8", newline="\n") as f72b:
        f72b.write(t72b)
    print("[62v47] patched " + path72b)
print("[62v47] OK")
PYEOF72B

# === 62v48 热修:弹窗实底 alpha=1f(0.88仍透12%无模糊鬼影,单机验未过) ===
python3 - <<'PYEOF62V48'
import os, sys
PATH48 = 'avbox/app/src/main/java/com/github/avbox/osc/ui/components/SettingsGroup.kt'
OLD48 = "// [62v47] 下限 0.55->0.88 近实底:压视频/半屏弹窗不再透脏,代价全App弹窗/sheet/菜单玻璃感减弱、通透度滑杆对弹窗低于0.88段失效\nfun mochiDialogAlpha(light: Boolean): Float =\n    ((if (light) 0.82f else 0.88f) * mochiTranslucencyScale()).coerceIn(0.88f, 1f) // [62v47]"
NEW48 = "// [62v48] 弹窗实底:0.88仍透12%且浮层无模糊,背后文字鬼影可见(单机验未过);\n// alpha恒1f,卡片玻璃/柔光不动,代价弹窗/sheet/菜单无玻璃感、通透度滑杆对弹窗失效\nfun mochiDialogAlpha(light: Boolean): Float = 1f // [62v48]"
def die48(m):
    print("[62v48] ERROR " + m, file=sys.stderr); sys.exit(1)
if not os.path.isfile(PATH48):
    die48("missing " + PATH48)
t48 = open(PATH48, encoding="utf-8").read()
if "[62v48]" in t48:
    if "fun mochiDialogAlpha(light: Boolean): Float = 1f" not in t48:
        die48("已有标记但缺实底函数")
    print("[62v48] 已应用，跳过 " + PATH48)
else:
    if t48.count(OLD48) != 1:
        die48("锚点计数不符 期望 1 实际 %d" % t48.count(OLD48))
    t48 = t48.replace(OLD48, NEW48, 1)
    if t48.count("{") != t48.count("}"):
        die48("括号不平衡")
    with open(PATH48, "w", encoding="utf-8", newline="\n") as f48:
        f48.write(t48)
    print("[62v48] patched " + PATH48)
print("[62v48] OK")
PYEOF62V48

# === 62v49 UI 1B第1批 方案A门控联动:流光总开关作顶/底玻璃总闸(AND原子开关) ===
# 只改门控单源+文案,不改形态/alpha:栏体alpha恒0.85、通透度对栏体无效留第2批;
# 关流光顶钮走实色fallback、底栏回ShortNavigationBar/NavigationRail实色(同原子开关关时逐值);
# 开流光后顶/底子开关真实生效,关流光时子开关禁用+副标题明说需先开流光,不做摆设。
# 详情/二级页圆返回钮/搜索框经GlassTopBar单源自动覆盖,不改Detail文件;弹窗62v48实底不动。
python3 - <<'PY62V49'
import os, sys
BASE49 = 'avbox/app/src/main/java/com/github/avbox/osc'
PAIRS49 = {
 BASE49 + '/ui/theme/LiquidGlassState.kt': [(
  "    fun restoreDefaults() { // [55v6] 重置含导航栏/控件两开关\n",
  "    // [62v49] 顶/底玻璃总闸单源:流光总开关 AND 原子开关\n"
  "    val navbarEffectiveEnabled: Boolean\n"
  "        get() = iosStyleEnabled && navbarEnabled // [62v49]\n"
  "\n"
  "    val controlsEffectiveEnabled: Boolean\n"
  "        get() = iosStyleEnabled && controlsEnabled // [62v49]\n"
  "\n"
  "    fun restoreDefaults() { // [55v6] 重置含导航栏/控件两开关\n")],
 BASE49 + '/ui/components/EdgeToEdgeTopBar.kt': [(
  "    val glassConfig = LiquidGlassState.config\n"
  "    val glassEnabled = glassConfig.controlsEnabled &&\n",
  "    val glassEnabled = LiquidGlassState.controlsEffectiveEnabled && // [62v49] 总闸AND顶子开关\n")],
 BASE49 + '/ui/components/GlassTopBar.kt': [(
  "    val glassEnabled = backdrop != null &&\n"
  "        config.controlsEnabled &&\n",
  "    val glassEnabled = backdrop != null &&\n"
  "        LiquidGlassState.controlsEffectiveEnabled && // [62v49] 总闸AND顶子开关,空backdrop搜索框同门\n")],
 BASE49 + '/ui/page/MainScreen.kt': [(
  "    val liquidGlassEnabled = liquidGlassConfig.navbarEnabled &&\n",
  "    val liquidGlassEnabled = LiquidGlassState.navbarEffectiveEnabled && // [62v49] 总闸AND底子开关\n")],
 BASE49 + '/ui/page/ThemeSettingsPage.kt': [
  ('                        subtitle = "首页、详情、设置页与弹窗毛玻璃彩色柔光", // [62v19][62v22][62v27] 覆盖面明示\n',
   '                        subtitle = "首页、详情、设置页彩色柔光；顶栏底栏玻璃跟随总开关；弹窗为实底", // [62v19][62v22][62v27][62v49] 覆盖面明示\n'),
  ("                    SettingsSwitchRow(\n"
   "                        title = stringResource(R.string.theme_nav_bar),\n"
   "                        checked = glassConfig.navbarEnabled,\n"
   "                        onCheckedChange = { LiquidGlassState.navbarEnabled = it },\n"
   "                    )\n",
   "                    SettingsSwitchRow(\n"
   "                        title = stringResource(R.string.theme_nav_bar),\n"
   "                        subtitle = if (LiquidGlassState.iosStyleEnabled) null else \"需先开启流光玻璃\", // [62v49]\n"
   "                        checked = glassConfig.navbarEnabled,\n"
   "                        onCheckedChange = { LiquidGlassState.navbarEnabled = it },\n"
   "                        enabled = LiquidGlassState.iosStyleEnabled, // [62v49] 关流光禁用不做摆设\n"
   "                    )\n"),
  ("                    SettingsSwitchRow(\n"
   "                        title = stringResource(R.string.theme_app_controls),\n"
   "                        checked = glassConfig.controlsEnabled,\n"
   "                        onCheckedChange = { LiquidGlassState.controlsEnabled = it },\n"
   "                    )\n",
   "                    SettingsSwitchRow(\n"
   "                        title = stringResource(R.string.theme_app_controls),\n"
   "                        subtitle = if (LiquidGlassState.iosStyleEnabled) null else \"需先开启流光玻璃\", // [62v49]\n"
   "                        checked = glassConfig.controlsEnabled,\n"
   "                        onCheckedChange = { LiquidGlassState.controlsEnabled = it },\n"
   "                        enabled = LiquidGlassState.iosStyleEnabled, // [62v49] 关流光禁用不做摆设\n"
   "                    )\n")],
}
TOKENS49 = {
 BASE49 + '/ui/theme/LiquidGlassState.kt': ['get() = iosStyleEnabled && navbarEnabled // [62v49]', 'get() = iosStyleEnabled && controlsEnabled // [62v49]'],
 BASE49 + '/ui/components/EdgeToEdgeTopBar.kt': ['val glassEnabled = LiquidGlassState.controlsEffectiveEnabled && // [62v49]'],
 BASE49 + '/ui/components/GlassTopBar.kt': ['LiquidGlassState.controlsEffectiveEnabled && // [62v49]'],
 BASE49 + '/ui/page/MainScreen.kt': ['val liquidGlassEnabled = LiquidGlassState.navbarEffectiveEnabled && // [62v49]'],
 BASE49 + '/ui/page/ThemeSettingsPage.kt': ['顶栏底栏玻璃跟随总开关；弹窗为实底', '需先开启流光玻璃'],
}
def die49(m):
    print("[62v49] ERROR " + m, file=sys.stderr); sys.exit(1)
texts49 = {}
for path49 in PAIRS49:
    if not os.path.isfile(path49):
        die49("missing " + path49)
    texts49[path49] = open(path49, encoding="utf-8").read()
marked49 = [p for p, x in texts49.items() if "[62v49]" in x]
if marked49:
    if len(marked49) != len(PAIRS49):
        die49("部分应用态:仅 %d/%d 文件带标记,不落盘" % (len(marked49), len(PAIRS49)))
    for path49, toks49 in TOKENS49.items():
        for tok49 in toks49:
            if texts49[path49].count(tok49) < 1:
                die49("已有标记但缺 " + tok49 + " in " + path49)
    if texts49[BASE49 + '/ui/page/ThemeSettingsPage.kt'].count('需先开启流光玻璃') != 2:
        die49("子开关说明应2处")
    print("[62v49] 已应用，跳过")
else:
    out49 = {}
    for path49, pairs49 in PAIRS49.items():
        x49 = texts49[path49]
        for old49, new49 in pairs49:
            if x49.count(old49) != 1:
                die49("锚点计数不符 期望 1 实际 %d in %s: %r" % (x49.count(old49), path49, old49[:80]))
            x49 = x49.replace(old49, new49, 1)
        for tok49 in TOKENS49[path49]:
            if tok49 not in x49:
                die49("补丁后缺 " + tok49 + " in " + path49)
        if x49.count("{") != x49.count("}"):
            die49("括号不平衡 " + path49)
        if any(line49.lstrip().startswith("#") for line49 in x49.splitlines()):
            die49("Kotlin产物出现#行 " + path49)
        out49[path49] = x49
    for path49, x49 in out49.items():
        with open(path49, "w", encoding="utf-8", newline="\n") as f49:
            f49.write(x49)
        print("[62v49] patched " + path49)
print("[62v49] OK")
PY62V49

# === 62v50 UI 1B第2批2a 列表假玻璃+柔光淡一档+滑杆禁用联动 ===
# 单源mochiListAlpha(浅0.72/深0.62/纯黑0.55 x translucency,钳0.45..0.97);
# 假玻璃=半透明token+1dp描边+顶高光,无drawBackdrop/lens/真模糊/item采样,无写死hex;
# 关流光回base alpha=1无描边高光逐值原样;柔光peakScale=0.55/recordBackdrop=false只跳录制;
# 海报卡opt-in listGlass=false默认,仅搜索/分类网格传true只加描边+高光(质感弱于行卡);
# 滑杆组关流光整组禁用,通透度副标题明示栏体/弹窗实底不受影响;D批数值不动。
python3 - <<'PY62V50'
import os, sys
BASE50 = 'avbox/app/src/main/java/com/github/avbox/osc'
SG50 = BASE50 + '/ui/components/SettingsGroup.kt'
TH50 = BASE50 + '/ui/page/ThemeSettingsPage.kt'
PAIRS50 = {
 SG50: [
  ("import androidx.compose.ui.draw.drawBehind // [62v18] 玻璃外框描边\n",
   "import androidx.compose.ui.draw.drawBehind // [62v18] 玻璃外框描边\n"
   "import androidx.compose.ui.draw.drawWithContent // [62v50] 列表假玻璃顶高光纯绘制不采样\n"),
  ("fun mochiDialogAlpha(light: Boolean): Float = 1f // [62v48]\n",
   "fun mochiDialogAlpha(light: Boolean): Float = 1f // [62v48]\n"
   "\n"
   "// [62v50] 列表假玻璃单源:基数比设置卡实一档(列表下是海报/长文本防透穿),\n"
   "// 同乘通透度scale,钳0.45..0.97保正文对比;无真模糊/lens/采样,长列表零逐行开销\n"
   "fun mochiListAlpha(light: Boolean): Float {\n"
   "    val pureBlack = !light && AppThemeState.config.pureBlack\n"
   "    val base = when {\n"
   "        light -> 0.72f // [62v50] 浅\n"
   "        pureBlack -> 0.55f // [62v50] 纯黑\n"
   "        else -> 0.62f // [62v50] 深\n"
   "    }\n"
   "    return (base * mochiTranslucencyScale()).coerceIn(0.45f, 0.97f) // [62v50]\n"
   "}\n"
   "\n"
   "// [62v50] 列表行容器色:关流光回base原样(alpha=1逐值),开流光半透明跟通透度\n"
   "@Composable\n"
   "fun mochiListContainerColor(base: Color): Color =\n"
   "    if (LiquidGlassState.iosStyleEnabled) {\n"
   "        base.copy(alpha = mochiListAlpha(mochiIsLight())) // [62v50] 单源\n"
   "    } else {\n"
   "        base\n"
   "    }\n"
   "\n"
   "// [62v50] 列表行描边:关流光null原样无描边,开流光1dp白描边复用规格alpha\n"
   "@Composable\n"
   "fun mochiListBorder(): BorderStroke? =\n"
   "    if (LiquidGlassState.iosStyleEnabled) {\n"
   "        BorderStroke(MochiBorderWidth, mochiBorderColor(mochiIsLight())) // [62v50] 单源\n"
   "    } else {\n"
   "        null\n"
   "    }\n"
   "\n"
   "// [62v50] 列表假玻璃Modifier:半透明底+描边+顶高光线(纯绘制),关流光只剩clip+原色\n"
   "@Composable\n"
   "fun Modifier.mochiListGlass(shape: Shape, base: Color): Modifier {\n"
   "    if (!LiquidGlassState.iosStyleEnabled) {\n"
   "        return this.clip(shape).background(base) // [62v50] 关流光逐值原样\n"
   "    }\n"
   "    val light = mochiIsLight()\n"
   "    val highlight = Color.White.copy(\n"
   "        alpha = mochiGlassSpec(light, !light && AppThemeState.config.pureBlack).highlightAlpha,\n"
   "    )\n"
   "    return this\n"
   "        .clip(shape)\n"
   "        .background(base.copy(alpha = mochiListAlpha(light))) // [62v50] 单源\n"
   "        .border(MochiBorderWidth, mochiBorderColor(light), shape) // [62v50] 单源\n"
   "        .drawWithContent {\n"
   "            drawContent()\n"
   "            drawLine(\n"
   "                color = highlight,\n"
   "                start = Offset(0f, 1.dp.toPx() / 2f),\n"
   "                end = Offset(size.width, 1.dp.toPx() / 2f),\n"
   "                strokeWidth = 1.dp.toPx(),\n"
   "            )\n"
   "        }\n"
   "}\n"
   "\n"
   "// [62v50] 海报卡假玻璃边:无卡底只加描边+顶高光(质感弱于行卡),关流光原样\n"
   "@Composable\n"
   "fun Modifier.mochiListEdge(shape: Shape): Modifier {\n"
   "    if (!LiquidGlassState.iosStyleEnabled) {\n"
   "        return this // [62v50] 关流光逐值原样\n"
   "    }\n"
   "    val light = mochiIsLight()\n"
   "    val highlight = Color.White.copy(\n"
   "        alpha = mochiGlassSpec(light, !light && AppThemeState.config.pureBlack).highlightAlpha,\n"
   "    )\n"
   "    return this\n"
   "        .border(MochiBorderWidth, mochiBorderColor(light), shape) // [62v50] 单源\n"
   "        .drawWithContent {\n"
   "            drawContent()\n"
   "            drawLine(\n"
   "                color = highlight,\n"
   "                start = Offset(0f, 1.dp.toPx() / 2f),\n"
   "                end = Offset(size.width, 1.dp.toPx() / 2f),\n"
   "                strokeWidth = 1.dp.toPx(),\n"
   "            )\n"
   "        }\n"
   "}\n"),
  ("fun MochiGlowBackdrop(content: @Composable () -> Unit) {\n",
   "fun MochiGlowBackdrop(\n"
   "    peakScale: Float = 1f, // [62v50] 列表页传0.55柔光淡一档,既有页默认不变\n"
   "    recordBackdrop: Boolean = true, // [62v50] 列表item不采样传false跳录制省一层\n"
   "    content: @Composable () -> Unit,\n"
   ") {\n"),
  ("    CompositionLocalProvider(LocalMochiBackdrop provides mochiBackdrop) {\n",
   "    CompositionLocalProvider(\n"
   "        LocalMochiBackdrop provides if (recordBackdrop) mochiBackdrop else null, // [62v50]\n"
   "    ) {\n"),
  ("                modifier = Modifier\n"
   "                    .fillMaxSize()\n"
   "                    .layerBackdrop(mochiBackdrop),\n",
   "                modifier = Modifier\n"
   "                    .fillMaxSize()\n"
   "                    .then(if (recordBackdrop) Modifier.layerBackdrop(mochiBackdrop) else Modifier), // [62v50] 只跳录制不改渲染\n"),
  ("    val mochiBackdrop = rememberLayerBackdrop()\n",
   "    val mochiBackdrop = rememberLayerBackdrop()\n"
   "    val pagePeakScale = peakScale // [62v50] 页档别名避内层团档同名,不改团调用终形\n"),
  ("                    val peak = mochiGlassSpec(mochiLight, pureBlack).glowPeak * peakScale // [62v42] 峰值走规格三档\n",
   "                    val peak = mochiGlassSpec(mochiLight, pureBlack).glowPeak * pagePeakScale * peakScale // [62v42][62v50] 规格x页档x团档\n")],
 TH50: [
  ("                    GlassSliderRow(\n"
   "                        title = stringResource(R.string.theme_blur),\n",
   "                    GlassSliderRow(\n"
   "                        title = stringResource(R.string.theme_blur),\n"
   "                        subtitle = if (LiquidGlassState.iosStyleEnabled) null else \"需先开启流光玻璃\", // [62v50]\n"
   "                        enabled = LiquidGlassState.iosStyleEnabled, // [62v50] 关流光整组禁用\n"),
  ("                    GlassSliderRow(\n"
   "                        title = stringResource(R.string.theme_distortion),\n",
   "                    GlassSliderRow(\n"
   "                        title = stringResource(R.string.theme_distortion),\n"
   "                        subtitle = if (LiquidGlassState.iosStyleEnabled) null else \"需先开启流光玻璃\", // [62v50]\n"
   "                        enabled = LiquidGlassState.iosStyleEnabled, // [62v50] 关流光整组禁用\n"),
  ("                    GlassSliderRow(\n"
   "                        title = stringResource(R.string.theme_translucency),\n",
   "                    GlassSliderRow(\n"
   "                        title = stringResource(R.string.theme_translucency),\n"
   "                        subtitle = \"作用于卡片与列表；顶栏底栏与弹窗为实底，不受影响\", // [62v50] 常显明示\n"
   "                        enabled = LiquidGlassState.iosStyleEnabled, // [62v50] 关流光整组禁用\n"),
  ("                    SettingsSwitchRow(\n"
   "                        title = stringResource(R.string.theme_dispersion),\n"
   "                        checked = glassConfig.dispersion,\n"
   "                        onCheckedChange = { LiquidGlassState.dispersion = it },\n"
   "                    )\n",
   "                    SettingsSwitchRow(\n"
   "                        title = stringResource(R.string.theme_dispersion),\n"
   "                        subtitle = if (LiquidGlassState.iosStyleEnabled) null else \"需先开启流光玻璃\", // [62v50]\n"
   "                        checked = glassConfig.dispersion,\n"
   "                        onCheckedChange = { LiquidGlassState.dispersion = it },\n"
   "                        enabled = LiquidGlassState.iosStyleEnabled, // [62v50] 关流光整组禁用\n"
   "                    )\n"),
  ("private fun GlassSliderRow(\n"
   "    title: String,\n"
   "    value: Float,\n",
   "private fun GlassSliderRow(\n"
   "    title: String,\n"
   "    subtitle: String? = null, // [62v50] 逐行说明\n"
   "    enabled: Boolean = true, // [62v50] 关流光禁用不做摆设\n"
   "    value: Float,\n"),
  ("                color = MaterialTheme.colorScheme.onSurface,\n"
   "                modifier = Modifier.weight(1f),\n"
   "            )\n"
   "            Spacer(Modifier.width(16.dp))\n",
   "                color = MaterialTheme.colorScheme.onSurface.copy(alpha = if (enabled) 1f else 0.38f), // [62v50] 禁用态\n"
   "                modifier = Modifier.weight(1f),\n"
   "            )\n"
   "            Spacer(Modifier.width(16.dp))\n"),
  ("        Spacer(Modifier.height(4.dp)) // [62v8] 滑杆间距收小\n"
   "        Slider(\n"
   "            value = value,\n",
   "        if (subtitle != null) { // [62v50] 逐行副标题\n"
   "            Text(\n"
   "                text = subtitle,\n"
   "                style = MaterialTheme.typography.bodySmall,\n"
   "                color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
   "            )\n"
   "        }\n"
   "        Spacer(Modifier.height(4.dp)) // [62v8] 滑杆间距收小\n"
   "        Slider(\n"
   "            value = value,\n"
   "            enabled = enabled, // [62v50] 关流光禁用\n")],
 BASE50 + '/ui/SearchScreen.kt': [
  ("import com.github.avbox.osc.ui.components.LoadStateBox\n",
   "import com.github.avbox.osc.ui.components.LoadStateBox\n"
   "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v50] 列表柔光淡一档\n"),
  ("    ) { topPad, _ ->\n"
   "        Box(\n",
   "    ) { topPad, _ ->\n"
   "        MochiGlowBackdrop(peakScale = 0.55f, recordBackdrop = false) { // [62v50] 搜索淡柔光不录制\n"
   "        Box(\n"),
  ("        }\n"
   "    }\n"
   "\n"
   "    val menuContext = LocalContext.current\n",
   "        }\n"
   "        } // [62v50] MochiGlowBackdrop\n"
   "    }\n"
   "\n"
   "    val menuContext = LocalContext.current\n")],
 BASE50 + '/ui/SearchScreens.kt': [
  ("import com.github.avbox.osc.ui.components.PressableCard\n",
   "import com.github.avbox.osc.ui.components.PressableCard\n"
   "import com.github.avbox.osc.ui.components.mochiListBorder // [62v50] 列表假玻璃单源\n"
   "import com.github.avbox.osc.ui.components.mochiListContainerColor // [62v50] 列表假玻璃单源\n"
   "import com.github.avbox.osc.ui.components.mochiListGlass // [62v50] 列表假玻璃单源\n"),
  ("        color = if (selected) MaterialTheme.colorScheme.primaryContainer else MaterialTheme.colorScheme.surfaceBright,\n",
   "        color = if (selected) MaterialTheme.colorScheme.primaryContainer else mochiListContainerColor(MaterialTheme.colorScheme.surfaceBright), // [62v50] 选中语义色不动\n"
   "        border = if (selected) null else mochiListBorder(), // [62v50]\n"),
  ("                .background(MaterialTheme.colorScheme.cardContainer),\n",
   "                .mochiListGlass(RoundedCornerShape(16.dp), MaterialTheme.colorScheme.cardContainer), // [62v50] 结果行假玻璃\n")],
 BASE50 + '/ui/SearchIdleScreens.kt': [
  ("import com.github.avbox.osc.ui.components.SettingsIconBadge\n",
   "import com.github.avbox.osc.ui.components.SettingsIconBadge\n"
   "import com.github.avbox.osc.ui.components.mochiListGlass // [62v50] 列表假玻璃单源\n"),
  ("                .padding(start = 12.dp, end = 12.dp, top = 32.dp, bottom = 12.dp)\n"
   "                .clip(RoundedCornerShape(28.dp))\n"
   "                .background(MaterialTheme.colorScheme.cardContainer)\n",
   "                .padding(start = 12.dp, end = 12.dp, top = 32.dp, bottom = 12.dp)\n"
   "                .mochiListGlass(RoundedCornerShape(28.dp), MaterialTheme.colorScheme.cardContainer) // [62v50] 历史卡假玻璃\n"),
  ("                .padding(start = 12.dp, end = 12.dp, top = 12.dp, bottom = 12.dp)\n"
   "                .clip(RoundedCornerShape(28.dp))\n"
   "                .background(MaterialTheme.colorScheme.cardContainer)\n",
   "                .padding(start = 12.dp, end = 12.dp, top = 12.dp, bottom = 12.dp)\n"
   "                .mochiListGlass(RoundedCornerShape(28.dp), MaterialTheme.colorScheme.cardContainer) // [62v50] 热搜卡假玻璃\n")],
 BASE50 + '/ui/SearchListScreens.kt': [
  ("                            style = VodCardStyle.Stacked,\n",
   "                            style = VodCardStyle.Stacked,\n"
   "                            listGlass = true, // [62v50] 搜索网格海报卡描边高光\n")],
 BASE50 + '/ui/PartitionListActivity.kt': [
  ("import com.github.avbox.osc.ui.components.LoadStateBox\n",
   "import com.github.avbox.osc.ui.components.LoadStateBox\n"
   "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v50] 列表柔光淡一档\n"),
  ("    ) { topPad, _ ->\n"
   "        when {\n",
   "    ) { topPad, _ ->\n"
   "        MochiGlowBackdrop(peakScale = 0.55f, recordBackdrop = false) { // [62v50] 分类淡柔光不录制\n"
   "        when {\n"),
  ("        }\n"
   "    }\n"
   "\n"
   "    val menuContext = LocalContext.current\n",
   "        }\n"
   "        } // [62v50] MochiGlowBackdrop\n"
   "    }\n"
   "\n"
   "    val menuContext = LocalContext.current\n"),
  ("                style = VodCardStyle.Stacked,\n",
   "                style = VodCardStyle.Stacked,\n"
   "                listGlass = true, // [62v50] 分类网格海报卡描边高光\n")],
 BASE50 + '/ui/components/VodCard.kt': [
  ("    modifier: Modifier = Modifier,\n"
   "    style: VodCardStyle = VodCardStyle.Overlay,\n"
   ") {\n",
   "    modifier: Modifier = Modifier,\n"
   "    style: VodCardStyle = VodCardStyle.Overlay,\n"
   "    listGlass: Boolean = false, // [62v50] opt-in,首页/推荐/详情默认不动\n"
   ") {\n"),
  ("            PressableCard(\n"
   "                onClick = onClick,\n"
   "                onLongClick = onLongClick,\n"
   "                shape = RoundedCornerShape(16.dp),\n"
   "            ) {\n",
   "            PressableCard(\n"
   "                onClick = onClick,\n"
   "                onLongClick = onLongClick,\n"
   "                modifier = if (listGlass) Modifier.mochiListEdge(RoundedCornerShape(16.dp)) else Modifier, // [62v50]\n"
   "                shape = RoundedCornerShape(16.dp),\n"
   "            ) {\n"),
  ("    PressableCard(\n"
   "        onClick = onClick,\n"
   "        onLongClick = onLongClick,\n"
   "        modifier = modifier,\n"
   "        shape = RoundedCornerShape(16.dp),\n"
   "    ) {\n",
   "    PressableCard(\n"
   "        onClick = onClick,\n"
   "        onLongClick = onLongClick,\n"
   "        modifier = modifier.then(if (listGlass) Modifier.mochiListEdge(RoundedCornerShape(16.dp)) else Modifier), // [62v50]\n"
   "        shape = RoundedCornerShape(16.dp),\n"
   "    ) {\n")],
 BASE50 + '/ui/page/FollowingPage.kt': [
  ("import com.github.avbox.osc.ui.components.LoadStateBox\n",
   "import com.github.avbox.osc.ui.components.LoadStateBox\n"
   "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v50] 列表柔光淡一档\n"),
  ("    ) { topPad, _ ->\n"
   "        Column(modifier = Modifier.fillMaxSize()) {\n",
   "    ) { topPad, _ ->\n"
   "        MochiGlowBackdrop(peakScale = 0.55f, recordBackdrop = false) { // [62v50] 追剧淡柔光不录制\n"
   "        Column(modifier = Modifier.fillMaxSize()) {\n"),
  ("        }\n"
   "    }\n"
   "\n"
   "    if (deleteDialog) {\n",
   "        }\n"
   "        } // [62v50] MochiGlowBackdrop\n"
   "    }\n"
   "\n"
   "    if (deleteDialog) {\n")],
 BASE50 + '/ui/page/FollowRow.kt': [
  ("import com.github.avbox.osc.ui.components.VodPoster\n",
   "import com.github.avbox.osc.ui.components.VodPoster\n"
   "import com.github.avbox.osc.ui.components.mochiListBorder // [62v50] 列表假玻璃单源\n"
   "import com.github.avbox.osc.ui.components.mochiListContainerColor // [62v50] 列表假玻璃单源\n"),
  ("        shape = RoundedCornerShape(FollowCardCorner),\n"
   "        color = MaterialTheme.colorScheme.cardContainer,\n",
   "        shape = RoundedCornerShape(FollowCardCorner),\n"
   "        color = mochiListContainerColor(MaterialTheme.colorScheme.cardContainer), // [62v50] 追剧行假玻璃\n"
   "        border = mochiListBorder(), // [62v50]\n")],
 BASE50 + '/ui/page/RecordsPage.kt': [
  ("import com.github.avbox.osc.ui.components.CapsuleSegmentedButton\n",
   "import com.github.avbox.osc.ui.components.CapsuleSegmentedButton\n"
   "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v50] 列表柔光淡一档\n"),
  ("    ) { topPad, _ ->\n"
   "        Column(modifier = Modifier.fillMaxSize()) {\n",
   "    ) { topPad, _ ->\n"
   "        MochiGlowBackdrop(peakScale = 0.55f, recordBackdrop = false) { // [62v50] 记录淡柔光一处覆盖历史收藏\n"
   "        Column(modifier = Modifier.fillMaxSize()) {\n"),
  ("        }\n"
   "    }\n"
   "\n"
   "    when (val current = dialog) {\n",
   "        }\n"
   "        } // [62v50] MochiGlowBackdrop\n"
   "    }\n"
   "\n"
   "    when (val current = dialog) {\n")],
 BASE50 + '/ui/page/HistoryRow.kt': [
  ("import com.github.avbox.osc.ui.components.VodPoster\n",
   "import com.github.avbox.osc.ui.components.VodPoster\n"
   "import com.github.avbox.osc.ui.components.mochiListBorder // [62v50] 列表假玻璃单源\n"
   "import com.github.avbox.osc.ui.components.mochiListContainerColor // [62v50] 列表假玻璃单源\n"),
  ("        shape = RoundedCornerShape(HistoryCardCorner),\n"
   "        color = MaterialTheme.colorScheme.cardContainer,\n",
   "        shape = RoundedCornerShape(HistoryCardCorner),\n"
   "        color = mochiListContainerColor(MaterialTheme.colorScheme.cardContainer), // [62v50] 历史行假玻璃\n"
   "        border = mochiListBorder(), // [62v50]\n")],
 BASE50 + '/ui/page/CollectPage.kt': [
  ("import com.github.avbox.osc.ui.components.VodPoster\n",
   "import com.github.avbox.osc.ui.components.VodPoster\n"
   "import com.github.avbox.osc.ui.components.mochiListEdge // [62v50] 海报卡描边高光单源\n"),
  ("                .clip(RoundedCornerShape(16.dp))\n"
   "                .combinedClickable(onClick = onClick, onLongClick = onLongClick),\n",
   "                .clip(RoundedCornerShape(16.dp))\n"
   "                .mochiListEdge(RoundedCornerShape(16.dp)) // [62v50] 收藏海报卡描边高光\n"
   "                .combinedClickable(onClick = onClick, onLongClick = onLongClick),\n")],
}
TOKENS50 = {
 SG50: ['fun mochiListAlpha(light: Boolean)', 'fun mochiListContainerColor', 'fun Modifier.mochiListGlass', 'fun Modifier.mochiListEdge', 'peakScale: Float = 1f', 'recordBackdrop: Boolean = true'],
 TH50: ['作用于卡片与列表；顶栏底栏与弹窗为实底，不受影响'],
}
def die50(m):
    print("[62v50] ERROR " + m, file=sys.stderr); sys.exit(1)
texts50 = {}
for path50 in PAIRS50:
    if not os.path.isfile(path50):
        die50("missing " + path50)
    texts50[path50] = open(path50, encoding="utf-8").read()
marked50 = [p for p, x in texts50.items() if "[62v50]" in x]
if marked50:
    if len(marked50) != len(PAIRS50):
        die50("部分应用态:仅 %d/%d 文件带标记,不落盘" % (len(marked50), len(PAIRS50)))
    for path50, toks50 in TOKENS50.items():
        for tok50 in toks50:
            if texts50[path50].count(tok50) < 1:
                die50("已有标记但缺 " + tok50 + " in " + path50)
    if texts50[TH50].count('需先开启流光玻璃') != 5:
        die50("需先开启说明应5处(顶底子开关2+滑杆组3)")
    print("[62v50] 已应用，跳过")
else:
    out50 = {}
    for path50, pairs50 in PAIRS50.items():
        x50 = texts50[path50]
        for old50, new50 in pairs50:
            if x50.count(old50) != 1:
                die50("锚点计数不符 期望 1 实际 %d in %s: %r" % (x50.count(old50), path50, old50[:80]))
            x50 = x50.replace(old50, new50, 1)
        if x50.count("{") != x50.count("}"):
            die50("括号不平衡 " + path50)
        if any(line50.lstrip().startswith("#") for line50 in x50.splitlines()):
            die50("Kotlin产物出现#行 " + path50)
        out50[path50] = x50
    if out50[TH50].count('需先开启流光玻璃') != 5:
        die50("需先开启说明应5处(顶底子开关2+滑杆组3)")
    if out50[SG50].count('drawBackdrop') != texts50[SG50].count('drawBackdrop'):
        die50("假玻璃不得新增drawBackdrop")
    for path50, x50 in out50.items():
        with open(path50, "w", encoding="utf-8", newline="\n") as f50:
            f50.write(x50)
        print("[62v50] patched " + path50)
print("[62v50] OK")
PY62V50


# === 62v51 UI 1B第2批2b-1 直播列表假玻璃(方案B+L2) ===
# 非全屏READY信息区+频道列表区包淡柔光(peakScale=0.55/recordBackdrop=false只跳录制);
# 未选中频道行开流光半透明surfaceBright单源alpha跟通透度,无描边无高光(满宽无间距行
# 描边成网格),关流光Color.Transparent逐值原样;选中行cardContainer实色+Bold primary不动
# (同色相只差alpha+字重字色,辨识待装机验,不足另立项);播放区浮层/全屏/LOADING/EMPTY/
# EPG与设置sheet/密码弹窗/稳定key/布局字号源名全不动;假玻璃无真模糊/lens/采样/写死hex。
python3 - <<'PY62V51'
import os, sys
BASE51 = 'avbox/app/src/main/java/com/github/avbox/osc'
LIVE51 = BASE51 + '/ui/LiveScreens.kt'
PAIRS51 = [
 ("import com.github.avbox.osc.ui.components.SettingsSwitchRow\n",
  "import com.github.avbox.osc.ui.components.SettingsSwitchRow\n"
  "import com.github.avbox.osc.ui.components.MochiGlowBackdrop // [62v51] 直播淡柔光单源\n"
  "import com.github.avbox.osc.ui.components.mochiListContainerColor // [62v51] 列表假玻璃单源\n"),
 ("import com.github.avbox.osc.ui.theme.cardContainer\n",
  "import com.github.avbox.osc.ui.theme.cardContainer\n"
  "import com.github.avbox.osc.ui.theme.LiquidGlassState // [62v51] 直播行流光门控\n"),
 ("        if (!state.frame.isFullBox) {\n"
  "            ChannelInfoSection(info = state.channelInfo, timeshift = state.timeshift, overlay = state.overlay)\n"
  "            ChannelListSection(\n"
  "                channelList = state.channelList,\n"
  "                onToggleGroup = actions.list.onToggleGroup,\n"
  "                onSelectChannel = actions.list.onSelectChannel,\n"
  "                modifier = Modifier.weight(1f),\n"
  "            )\n"
  "        }\n",
  "        if (!state.frame.isFullBox) {\n"
  "            Box(modifier = Modifier.weight(1f)) { // [62v51] 直播信息+列表区承接weight\n"
  "                MochiGlowBackdrop(peakScale = 0.55f, recordBackdrop = false) { // [62v51] 直播淡柔光只跳录制\n"
  "                    Column(modifier = Modifier.fillMaxSize()) {\n"
  "                        ChannelInfoSection(info = state.channelInfo, timeshift = state.timeshift, overlay = state.overlay)\n"
  "                        ChannelListSection(\n"
  "                            channelList = state.channelList,\n"
  "                            onToggleGroup = actions.list.onToggleGroup,\n"
  "                            onSelectChannel = actions.list.onSelectChannel,\n"
  "                            modifier = Modifier.weight(1f),\n"
  "                        )\n"
  "                    }\n"
  "                }\n"
  "            }\n"
  "        }\n"),
 ("            .background(if (selected) MaterialTheme.colorScheme.cardContainer else Color.Transparent)\n",
  "            .background( // [62v51] 直播行面:选中实色不动,未选中开流光半透明关流光透明原样\n"
  "                when {\n"
  "                    selected -> MaterialTheme.colorScheme.cardContainer\n"
  "                    // [62v51] helper关流光回实色会毁透明原样,故显式门控勿简化\n"
  "                    LiquidGlassState.iosStyleEnabled ->\n"
  "                        mochiListContainerColor(MaterialTheme.colorScheme.surfaceBright) // [62v51] 单源alpha跟通透度\n"
  "                    else -> Color.Transparent\n"
  "                },\n"
  "            )\n"),
]
TOKENS51 = ['MochiGlowBackdrop(peakScale = 0.55f, recordBackdrop = false)',
            'mochiListContainerColor(MaterialTheme.colorScheme.surfaceBright)',
            'LiquidGlassState.iosStyleEnabled']
def die51(m):
    print("[62v51] ERROR " + m, file=sys.stderr); sys.exit(1)
if not os.path.isfile(LIVE51):
    die51("missing " + LIVE51)
text51 = open(LIVE51, encoding="utf-8").read()
if "[62v51]" in text51:
    for tok51 in TOKENS51:
        if text51.count(tok51) != 1:
            die51("部分应用态:已有标记但 %r 计数 %d 应为 1,不落盘" % (tok51, text51.count(tok51)))
    print("[62v51] 已应用，跳过")
else:
    x51 = text51
    for old51, new51 in PAIRS51:
        if x51.count(old51) != 1:
            die51("锚点计数不符 期望 1 实际 %d in %s: %r" % (x51.count(old51), LIVE51, old51[:80]))
        x51 = x51.replace(old51, new51, 1)
    if x51.count("{") != x51.count("}"):
        die51("括号不平衡 " + LIVE51)
    if any(line51.lstrip().startswith("#") for line51 in x51.splitlines()):
        die51("Kotlin产物出现#行 " + LIVE51)
    for tok51 in TOKENS51:
        if x51.count(tok51) != 1:
            die51("产物 %r 计数 %d 应为 1" % (tok51, x51.count(tok51)))
    if x51.count("drawBackdrop") != text51.count("drawBackdrop"):
        die51("假玻璃不得新增drawBackdrop")
    with open(LIVE51, "w", encoding="utf-8", newline="\n") as f51:
        f51.write(x51)
    print("[62v51] patched " + LIVE51)
print("[62v51] OK")
PY62V51

# === 62 v52 (2026-12-18 订阅源sheet选中去实色填充+源名字号对齐搜索站点) ===
# 归属：订阅源两排列表本体归60（60v1-v5），但sheet卡底单源settingsCardColor由62v43接管，
# 60先于62跑、改background形态会撞62v43 else锚点，故本独立块落62尾（独立commit，不塞49v105）。
# 图1搜索站点=ui/components/SearchSettingsSheet.kt SourceCard（bodySmall.copy 14sp Medium，仅参照不改）；
# 图2订阅源=ui/page/HomePage.kt showSourceSheet（与短剧DramaSourceSheet无关，不动49）。
# 改动：选中格去primaryContainer整块填充、与未选中同settingsCardColor原卡底，仅保留既有2dp primary边框；
# 源名bodySmall(12sp)->bodyMedium(14sp).copy(Medium)，对齐图1；布局/列数/圆角16/行高50/源名全串/选中primary字色不动。
python3 - <<'PY62V52'
import pathlib, sys
HOME52 = "avbox/app/src/main/java/com/github/avbox/osc/ui/page/HomePage.kt"
def die52(m):
    print("[62v52] ERROR " + m); sys.exit(1)
p52 = pathlib.Path(HOME52)
if not p52.is_file(): die52("missing " + HOME52)
t52 = p52.read_text(encoding="utf-8")
PAIRS52 = [
    ("""                            .background(
                                if (selected) {
                                    MaterialTheme.colorScheme.primaryContainer
                                } else {
                                    settingsCardColor() // [62v43] sheet内卡同设置卡底
                                },
                            )""",
     """                            .background(settingsCardColor()) // [62v43][62v52] 选中去实色填充保留原卡底，仅主色边框"""),
    ("                            style = MaterialTheme.typography.bodySmall,",
     "                            style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.Medium), // [62v52] 源名14sp Medium对齐搜索站点"),
]
TOKENS52 = [new for _, new in PAIRS52]
hits52 = sum(1 for tok in TOKENS52 if tok in t52)
if hits52 == len(TOKENS52):
    for tok in TOKENS52:
        if t52.count(tok) != 1: die52("已应用态 token 计数不符: " + tok[:60])
    print("[62v52] 已应用，跳过")
elif hits52:
    die52("部分应用态:仅 %d/%d 处带标记,不落盘" % (hits52, len(TOKENS52)))
else:
    x52 = t52
    for old52, new52 in PAIRS52:
        if x52.count(old52) != 1:
            die52("锚点计数不符 期望 1 实际 %d: %r" % (x52.count(old52), old52[:80]))
        x52 = x52.replace(old52, new52, 1)
    if x52.count("{") != x52.count("}") or x52.count("(") != x52.count(")"):
        die52("括号不平衡 " + HOME52)
    if any(line52.lstrip().startswith("#") for line52 in x52.splitlines()):
        die52("Kotlin产物出现#行 " + HOME52)
    for tok52 in TOKENS52:
        if x52.count(tok52) != 1: die52("产物 token 计数不符: " + tok52[:60])
    if "MaterialTheme.colorScheme.primaryContainer" in x52.split("gridItemsIndexed(filtered)")[1].split("item(span")[0]:
        die52("订阅源格仍残留primaryContainer填充")
    with open(HOME52, "w", encoding="utf-8", newline="\n") as f52:
        f52.write(x52)
    print("[62v52] patched " + HOME52)
print("[62v52] OK")
PY62V52

# === 62 v53 流光玻璃覆盖面文案对齐实况（1B第3批3a，独立块）===
# ThemeSettingsPage总开关副标题旧文只写首页/详情/设置页，未含第2批已覆盖的
# 我的/搜索/分类/追剧/记录/直播/短剧非feed等面；只改这一行文案，逻辑/数值不动。
# 旧标记[62v19][62v22][62v27][62v49]保留（该行标记唯一，防旧块重跑守卫失效）。
python3 - <<'PY62V53'
import pathlib, sys
THEME53 = "avbox/app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt"
def die53(m):
    print("[62v53] ERROR " + m); sys.exit(1)
p53 = pathlib.Path(THEME53)
if not p53.is_file(): die53("missing " + THEME53)
t53 = p53.read_text(encoding="utf-8")
OLD53 = '                        subtitle = "首页、详情、设置页彩色柔光；顶栏底栏玻璃跟随总开关；弹窗为实底", // [62v19][62v22][62v27][62v49] 覆盖面明示'
NEW53 = '                        subtitle = "我的、首页、详情、搜索、直播、短剧等页面柔光玻璃；顶栏底栏跟随总开关；弹窗为实底", // [62v19][62v22][62v27][62v49][62v53] 覆盖面明示'
if NEW53 in t53:
    if t53.count(NEW53) != 1: die53("已应用态 token 计数不符")
    if OLD53 in t53: die53("部分应用态:新旧文案同存,不落盘")
    print("[62v53] 已应用，跳过")
elif "[62v53]" in t53:
    die53("部分应用态:有标记无完整新行,不落盘")
else:
    if t53.count(OLD53) != 1:
        die53("锚点计数不符 期望 1 实际 %d" % t53.count(OLD53))
    x53 = t53.replace(OLD53, NEW53, 1)
    if x53.count("{") != x53.count("}") or x53.count("(") != x53.count(")"):
        die53("括号不平衡 " + THEME53)
    if any(line53.lstrip().startswith("#") for line53 in x53.splitlines()):
        die53("Kotlin产物出现#行 " + THEME53)
    if x53.count(NEW53) != 1 or OLD53 in x53: die53("产物 token 计数不符")
    with open(THEME53, "w", encoding="utf-8", newline="\n") as f53:
        f53.write(x53)
    print("[62v53] patched " + THEME53)
print("[62v53] OK")
PY62V53

# === 62 v54 液态玻璃固定常开+主题页删应用效果卡（需求变更，独立块）===
# 顶/底栏/控件液态玻璃不再跟流光总开关:参数固定默认(底栏/控件开,模糊5/扭曲30/
# 通透50%/色散开),load()忽略存量KV旧值;流光总开关只管页面柔光/列表假玻璃/
# 卡片半透明,关则回实色。主题页删「应用效果-液态玻璃效果」整卡+滑杆组件。
# 弹窗62v48恒1f实底不动;安卓12/13降级门控在调用点不动。
python3 - <<'PY62V54'
import pathlib, sys
STATE54="avbox/app/src/main/java/com/github/avbox/osc/ui/theme/LiquidGlassState.kt"
THEME54="avbox/app/src/main/java/com/github/avbox/osc/ui/page/ThemeSettingsPage.kt"
def die54(m):
    print("[62v54] ERROR "+m); sys.exit(1)
for f54 in (STATE54,THEME54):
    if not pathlib.Path(f54).is_file(): die54("missing "+f54)
s54=pathlib.Path(STATE54).read_text(encoding="utf-8")
t54=pathlib.Path(THEME54).read_text(encoding="utf-8")
TOKENS54=["[62v54] 液态玻璃固定常开","[62v54] 删应用效果卡"]
hits54=sum(1 for tok in TOKENS54 if tok in s54+t54)
if hits54==len(TOKENS54):
    if s54.count(TOKENS54[0])!=1 or t54.count(TOKENS54[1])!=1: die54("已应用态 token 计数不符,不落盘")
    if "theme_app_effects" in t54 or "iosStyleEnabled && navbarEnabled" in s54: die54("已应用态残留旧形,不落盘")
    print("[62v54] 已应用，跳过")
elif hits54:
    die54("部分应用态:仅 %d/%d 处带标记,不落盘"%(hits54,len(TOKENS54)))
else:
    PAIRS_S54=[
    ("""    private fun load(): LiquidGlassConfig = LiquidGlassConfig(
        navbarEnabled = KV.get(KVKeys.LIQUID_GLASS_NAVBAR, true),
        controlsEnabled = KV.get(KVKeys.LIQUID_GLASS_CONTROLS, true),
        blurDp = KV.get(KVKeys.LIQUID_GLASS_BLUR, DEFAULT_BLUR_DP),
        distortionDp = KV.get(KVKeys.LIQUID_GLASS_DISTORTION, DEFAULT_DISTORTION_DP),
        translucency = KV.get(KVKeys.LIQUID_GLASS_TRANSLUCENCY, DEFAULT_TRANSLUCENCY),
        dispersion = KV.get(KVKeys.LIQUID_GLASS_DISPERSION, DEFAULT_DISPERSION),
    )""",
     """    // [62v54] 液态玻璃固定常开:参数恒默认(底栏/控件开,模糊5/扭曲30/通透50%/色散开),
    // 忽略存量KV旧关闭/调整值;流光总开关只管页面柔光/列表假玻璃/卡片半透明
    private fun load(): LiquidGlassConfig = LiquidGlassConfig(
        navbarEnabled = true,
        controlsEnabled = true,
        blurDp = DEFAULT_BLUR_DP,
        distortionDp = DEFAULT_DISTORTION_DP,
        translucency = DEFAULT_TRANSLUCENCY,
        dispersion = DEFAULT_DISPERSION,
    )"""),
    ("        get() = iosStyleEnabled && navbarEnabled // [62v49]",
     "        get() = true // [62v49][62v54] 底栏液态玻璃常开,不跟流光总开关"),
    ("        get() = iosStyleEnabled && controlsEnabled // [62v49]",
     "        get() = true // [62v49][62v54] 控件液态玻璃常开,不跟流光总开关"),
    ]
    x54=s54
    for old54,new54 in PAIRS_S54:
        if x54.count(old54)!=1: die54("锚点计数不符 期望 1 实际 %d: %r"%(x54.count(old54),old54[:70]))
        x54=x54.replace(old54,new54,1)
    PAIRS_T54=[
    ('                        subtitle = "我的、首页、详情、搜索、直播、短剧等页面柔光玻璃；顶栏底栏跟随总开关；弹窗为实底", // [62v19][62v22][62v27][62v49][62v53] 覆盖面明示',
     '                        subtitle = "我的、首页、详情、搜索、直播、短剧等页面柔光玻璃；顶栏底栏液态玻璃常开；弹窗为实底", // [62v19][62v22][62v27][62v49][62v53][62v54] 覆盖面明示'),
    ("""    val glassConfig = LiquidGlassState.config
    var blurValue by remember(glassConfig.blurDp) { mutableStateOf(glassConfig.blurDp) }
    var distortionValue by remember(glassConfig.distortionDp) { mutableStateOf(glassConfig.distortionDp) }
    var translucencyValue by remember(glassConfig.translucency) { mutableStateOf(glassConfig.translucency) }
""",
     "    // [62v54] 删应用效果卡:液态玻璃固定常开,主题页不再提供开关/滑杆/重置入口\n"),
    ("import androidx.compose.material3.Slider\n",""),
    ("import androidx.compose.material3.SliderDefaults\n",""),
    ("import androidx.compose.material3.TextButton\n",""),
    ("import com.github.avbox.osc.ui.components.RowLeadingIcon\n",""),
    ("import kotlin.math.roundToInt\n",""),
    ]
    y54=t54
    for old54,new54 in PAIRS_T54:
        if y54.count(old54)!=1: die54("锚点计数不符 期望 1 实际 %d: %r"%(y54.count(old54),old54[:70]))
        y54=y54.replace(old54,new54,1)
    # 删应用效果整卡:起止标记各1,段内须含液态玻璃行且不含纯黑/种子弹窗
    START54="            SettingsGroup(title = stringResource(R.string.theme_app_effects), singleLayer = true) { // [62v46] 拼合组单层\n"
    END54="            Spacer(Modifier.height(24.dp)) // [62v8] 页底留白收小"
    if y54.count(START54)!=1 or y54.count(END54)!=1: die54("应用效果卡起止锚点计数不符")
    i54=y54.index(START54); j54=y54.index(END54)
    if j54<=i54: die54("应用效果卡起止顺序异常")
    span54=y54[i54:j54]
    for must54 in ("theme_liquid_glass","theme_nav_bar","theme_app_controls","restoreDefaults","GlassSliderRow"):
        if must54 not in span54: die54("应用效果卡段内缺 "+must54)
    for ban54 in ("theme_pure_black","seedPickerOpen","ThemeColorPickerSheet"):
        if ban54 in span54: die54("应用效果卡段内误含 "+ban54)
    y54=y54[:i54]+y54[j54:]
    # 删滑杆组件:起止标记各1
    START54B="@Composable\nprivate fun GlassSliderRow("
    END54B="// [55v1] 官方色圆网格"
    if y54.count(START54B)!=1 or y54.count(END54B)!=1: die54("GlassSliderRow起止锚点计数不符")
    i54=y54.index(START54B); j54=y54.index(END54B)
    if j54<=i54: die54("GlassSliderRow起止顺序异常")
    span54=y54[i54:j54]
    if "SliderDefaults" not in span54 or "SeedColorGrid" in span54: die54("GlassSliderRow段内容异常")
    y54=y54[:i54]+y54[j54:]
    for name54,txt54 in ((STATE54,x54),(THEME54,y54)):
        if txt54.count("{")!=txt54.count("}") or txt54.count("(")!=txt54.count(")") or txt54.count("[")!=txt54.count("]"):
            die54("括号不平衡 "+name54)
        if any(l54.lstrip().startswith("#") for l54 in txt54.splitlines()):
            die54("Kotlin产物出现#行 "+name54)
    if x54.count(TOKENS54[0])!=1 or y54.count(TOKENS54[1])!=1: die54("产物 token 计数不符")
    for gone54 in ("theme_app_effects","theme_liquid_glass","GlassSliderRow","restoreDefaults","需先开启流光玻璃"):
        if gone54 in y54: die54("主题页残留 "+gone54)
    if "iosStyleEnabled &&" in x54.split("navbarEffectiveEnabled")[1]: die54("有效门控仍跟流光总开关")
    pathlib.Path(STATE54).write_text(x54,encoding="utf-8",newline="\n")
    pathlib.Path(THEME54).write_text(y54,encoding="utf-8",newline="\n")
    print("[62v54] patched "+STATE54)
    print("[62v54] patched "+THEME54)
print("[62v54] OK")
PY62V54

# === 62 v55 兴趣导航:胶囊4tab+断开兴趣钮水滴小卡 [62v55] ===
python3 << 'PY62V55'
import pathlib, sys
def die55(m): print("[62v55] "+m, file=sys.stderr); sys.exit(1)
MAIN55 = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/page/MainScreen.kt")
NAV55 = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not MAIN55.exists(): die55("缺失 MainScreen.kt")
s55 = MAIN55.read_text(encoding="utf-8")
if "[62v55]" in s55 and NAV55.exists() and "[62v55]" in NAV55.read_text(encoding="utf-8"):
    print("[62v55] 已应用，跳过"); sys.exit(0)
if "[62v55]" in s55 or (NAV55.exists() and "[62v55]" in NAV55.read_text(encoding="utf-8")):
    die55("部分命中，拒绝写入")
pairs55 = [
 ("                        actionItem = if (navLiveHidden) null else liveActionItem,\n                        onActionClick = openLive,",
  "                        actionItem = null, // [62v55] 胶囊只装4tab\n                        onActionClick = {},"),
 ("                    FloatingNavBar(\n                        backdrop = liquidBackdrop,",
  "                    FloatingNavBar(\n                        modifier = if (navAxis == NavAxis.Horizontal) Modifier.padding(end = 70.dp) else Modifier, // [62v55] 右侧留兴趣钮位\n                        backdrop = liquidBackdrop,"),
]
for old55, new55 in pairs55:
    if s55.count(old55) != 1: die55("锚点计数不符: " + old55[:60])
    s55 = s55.replace(old55, new55, 1)
anchor55 = "import com.github.avbox.osc.ui.navbar.FloatingNavBar"
if s55.count(anchor55) != 1: die55("import锚点不符")
s55 = s55.replace(anchor55, anchor55 + "\nimport com.github.avbox.osc.ui.navbar.InterestNav // [62v55]", 1)
# 兴趣钮叠层:插在 FloatingNavBar 所在 Box 之后(railMode 判断前)
rail55 = "            if (surfaceNavVisible && railMode) {"
if s55.count(rail55) != 1: die55("rail锚点不符")
overlay55 = """            if (!railMode) { // [62v55]
                InterestNav(
                    backdrop = liquidBackdrop,
                    config = liquidGlassConfig,
                    modifier = Modifier
                        .align(Alignment.BottomEnd)
                        .windowInsetsPadding(WindowInsets.navigationBars)
                        .padding(end = 16.dp)
                        .padding(bottom = NavMetrics.MARGIN_DP.dp),
                    onDrama = { context.startActivity(Intent(context, com.github.avbox.osc.ui.DramaHomeActivity::class.java)) },
                    onMusic = { context.startActivity(Intent(context, com.github.mytv.music.MainActivity::class.java)) },
                    onLive = openLive,
                )
            }
"""
s55 = s55.replace(rail55, overlay55 + rail55, 1)
payload55 = '''package com.github.avbox.osc.ui.navbar // [62v55]

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.spring
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Outline
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import com.github.avbox.osc.ui.theme.LiquidGlassConfig
import com.kyant.backdrop.Backdrop
import com.kyant.backdrop.drawBackdrop
import com.kyant.backdrop.effects.blur
import com.kyant.backdrop.effects.colorControls
import com.kyant.backdrop.highlight.Highlight
import com.kyant.backdrop.shadow.Shadow
import kotlinx.coroutines.launch
import kotlin.math.roundToInt

// [62v55] 合并轮廓:上卡+下圆钮 smooth-union 近似路径,颈部提前融合
private class InterestShape(private val progress: Float) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val w = size.width
        val h = size.height
        val r = w / 2f
        val cardBottom = h - r // 压住半个钮
        val neck = w * (0.18f + 0.30f * progress) // 融合参数>2倍间距:颈提前拉出
        val path = Path().apply {
            moveTo(0f, r)
            quadraticBezierTo(0f, 0f, r, 0f)
            quadraticBezierTo(w, 0f, w, r)
            lineTo(w, cardBottom - neck)
            cubicTo(w, cardBottom, w - neck * 0.2f, h - r * 1.4f, w, h - r)
            arcTo(androidx.compose.ui.geometry.Rect(0f, h - w, w, h), 0f, 180f, false)
            cubicTo(neck * 0.2f, h - r * 1.4f, 0f, cardBottom, 0f, cardBottom - neck)
            close()
        }
        return Outline.Generic(path)
    }
}

@Composable
fun InterestNav(
    backdrop: Backdrop,
    config: LiquidGlassConfig,
    modifier: Modifier = Modifier,
    onDrama: () -> Unit,
    onMusic: () -> Unit,
    onLive: () -> Unit,
) {
    var open by remember { mutableStateOf(false) }
    var selected by remember { mutableIntStateOf(0) }
    var dragAcc by remember { mutableFloatStateOf(0f) }
    val progress = remember { Animatable(0f) }
    val scope = rememberCoroutineScope()
    val haptic = LocalHapticFeedback.current
    val containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(
        alpha = if (config.navbarEnabled) 0.4f * config.containerAlphaScale else 1f
    )
    val accent = MaterialTheme.colorScheme.primary
    val onSurface = MaterialTheme.colorScheme.onSurface
    val labels = listOf("短剧", "音乐", "直播")
    val actions = listOf(onDrama, onMusic, onLive)
    val cardH = 144f * progress.value
    Box(
        modifier = modifier
            .width(58.dp)
            .height((58f + cardH).dp)
            .semantics { contentDescription = "兴趣"; role = Role.Button }
            .drawBackdrop(
                backdrop = backdrop,
                shape = { InterestShape(progress.value) },
                effects = {
                    if (config.navbarEnabled) {
                        colorControls(
                            brightness = config.contentBrightness,
                            contrast = config.contentContrast,
                            saturation = config.contentSaturation,
                        )
                        blur(config.blurDp.dp.toPx())
                        // lens 只认圆角类形状,GenericShape 会闪退,合并形降级无折射
                    }
                },
                highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                onDrawSurface = { drawRect(containerColor) }
            )
            .pointerInput(open) {
                if (!open) return@pointerInput
                detectVerticalDragGestures(
                    onDragEnd = { dragAcc = 0f },
                    onDragCancel = { dragAcc = 0f },
                ) { _, amount ->
                    dragAcc += amount
                    val step = 48f
                    val next = (selected + (dragAcc / step).roundToInt()).coerceIn(0, 2)
                    if (next != selected) {
                        selected = next
                        dragAcc = 0f
                        haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                    }
                }
            }
    ) {
        if (progress.value > 0.05f) {
            Column(
                modifier = Modifier.align(Alignment.TopCenter).offset(y = 6.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                labels.forEachIndexed { i, label ->
                    Box(
                        modifier = Modifier.size(width = 58.dp, height = 44.dp)
                            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                                selected = i
                                open = false
                                scope.launch { progress.animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 300f)) }
                                actions[i]()
                            },
                        contentAlignment = Alignment.Center,
                    ) {
                        Text(label, color = if (i == selected) accent else onSurface)
                    }
                }
            }
        }
        Box(
            modifier = Modifier.align(Alignment.BottomCenter).size(58.dp)
                .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                    open = !open
                    scope.launch {
                        progress.animateTo(if (open) 1f else 0f, spring(dampingRatio = 0.5f, stiffness = 300f))
                    }
                },
            contentAlignment = Alignment.Center,
        ) {
            Text("兴趣", color = if (open) accent else onSurface)
        }
    }
}
'''
for name55, txt55 in (("MainScreen", s55), ("InterestNav", payload55)):
    if txt55.count("{") != txt55.count("}") or txt55.count("(") != txt55.count(")"):
        die55("括号不平衡 " + name55)
    if any(l55.lstrip().startswith("#") for l55 in txt55.splitlines()):
        die55("Kotlin产物#行 " + name55)
MAIN55.write_text(s55, encoding="utf-8", newline="\n")
NAV55.write_text(payload55, encoding="utf-8", newline="\n")
print("[62v55] OK")
PY62V55

# === 62 v56 兴趣卡加宽上移收腰+胶囊删短剧音乐tab [62v56] ===
python3 << 'PY62V56'
import pathlib, sys
def die56(m): print("[62v56] "+m, file=sys.stderr); sys.exit(1)
MAIN56 = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/page/MainScreen.kt")
NAV56 = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not MAIN56.exists() or not NAV56.exists(): die56("缺失目标文件")
s56 = MAIN56.read_text(encoding="utf-8")
n56 = NAV56.read_text(encoding="utf-8")
if "[62v56]" in s56 and "[62v56]" in n56:
    print("[62v56] 已应用，跳过"); sys.exit(0)
if "[62v56]" in s56 or "[62v56]" in n56: die56("部分命中，拒绝写入")
if "[62v55]" not in s56 or "[62v55]" not in n56: die56("前置62v55未应用")
def rep56(old, new, cnt=1):
    global s56
    if s56.count(old) != cnt: die56("锚点计数不符(%d!=%d): %s" % (s56.count(old), cnt, old[:70]))
    s56 = s56.replace(old, new)
# CI真实形态:05 insert_music_filter.py 已把 pagerState/tabLabels/GlassTabItem/forEachIndexed(2)/
# when/actionSlotFor(2) 六处统一走 visibleTabs,AppTab.entries 只剩定义里一处(49收尾断言=1)。
# 故单点改 visibleTabs 定义过滤,pager/胶囊/surface/rail 全随之只剩4tab;
# 枚举与 when 分支保留(SHORTDRAMA/MYMUSIC/MUSIC 分支不可达但保穷尽),selectTab 拦截变死代码无害。
rep56("""    val visibleTabs = remember(navMusicHidden) {
        AppTab.entries.filter { it != AppTab.MUSIC || !navMusicHidden }
    }""",
      """    val visibleTabs = remember(navMusicHidden) { // [62v56] 短剧/音乐收进兴趣卡,胶囊只留首页/记录/追剧/我的
        AppTab.entries.filter { it != AppTab.MUSIC && it != AppTab.SHORTDRAMA && it != AppTab.MYMUSIC }
    }""")
rep56("Modifier.padding(end = 70.dp) else Modifier, // [62v55] 右侧留兴趣钮位",
      "Modifier.padding(end = 112.dp) else Modifier, // [62v55][62v56] 右侧留96卡位")
payload56 = n56
def nrep56(old, new):
    global payload56
    if payload56.count(old) != 1: die56("InterestNav锚点不符: " + old[:70])
    payload56 = payload56.replace(old, new, 1)
old_shape = payload56[payload56.index("private class InterestShape"):payload56.index("@Composable")]
new_shape = """private class InterestShape(private val progress: Float) : Shape { // [62v56]
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val w = size.width
        val h = size.height
        val btn = with(density) { 58.dp.toPx() }
        val r = btn / 2f
        val rx = r * (1f + 0.18f * progress) // [62v56] 剩下半钮水滴横拉椭圆化1->1.18
        val cx = w - rx
        val cardBottom = h - r
        val waistY = cardBottom - with(density) { (10f + 22f * progress).dp.toPx() }
        val waistHalf = with(density) { (26f - 9f * progress).dp.toPx() }
        val cr = with(density) { 26.dp.toPx() }
        val path = Path().apply {
            moveTo(0f, cr)
            quadraticBezierTo(0f, 0f, cr, 0f)
            lineTo(w - cr, 0f)
            quadraticBezierTo(w, 0f, w, cr)
            lineTo(w, waistY)
            cubicTo(w, cardBottom, cx + waistHalf, waistY + (cardBottom - waistY) * 0.4f, cx + waistHalf, cardBottom)
            cubicTo(cx + waistHalf, h - r * 0.6f, cx + rx, h - r * 0.9f, cx + rx, h - r) // [62v56] 颈平滑接椭圆钮
            arcTo(androidx.compose.ui.geometry.Rect(cx - rx, h - btn, cx + rx, h), 0f, 180f, false) // [62v56]
            cubicTo(cx - rx, h - r * 0.9f, cx - waistHalf, h - r * 0.6f, cx - waistHalf, cardBottom) // [62v56]
            cubicTo(cx - waistHalf, waistY + (cardBottom - waistY) * 0.4f, 0f, cardBottom, 0f, waistY)
            close()
        }
        return Outline.Generic(path)
    }
}

"""
payload56 = payload56.replace(old_shape, new_shape, 1)
nrep56("val cardH = 144f * progress.value", "val cardH = 138f * progress.value // [62v56] 弹簧过冲上冲回落")
nrep56("import androidx.compose.ui.graphics.Shape", "import androidx.compose.ui.graphics.Shape\nimport androidx.compose.ui.graphics.TransformOrigin // [62v56]\nimport androidx.compose.ui.graphics.graphicsLayer // [62v56]")
# 右下锚定左上伸展:宽58->96随progress长,父级BottomEnd锚右缘故向左长;高向上长;transformOrigin右下
nrep56(".width(58.dp)", ".width((58f + 38f * progress.value).dp) // [62v56] 右下锚定左上伸展96宽\n            .graphicsLayer { transformOrigin = TransformOrigin(1f, 1f); val sc = 0.94f + 0.06f * progress.value; scaleX = sc; scaleY = sc } // [62v56]")
nrep56("Modifier.size(width = 58.dp, height = 44.dp)", "Modifier.size(width = 96.dp, height = 44.dp) // [62v56]")
nrep56("Modifier.align(Alignment.BottomCenter).size(58.dp)", "Modifier.align(Alignment.BottomEnd).size(58.dp) // [62v56] 钮右对齐")
payload56 = payload56.replace("package com.github.avbox.osc.ui.navbar // [62v55]",
                              "package com.github.avbox.osc.ui.navbar // [62v55][62v56]", 1)
for name56, txt56 in (("MainScreen", s56), ("InterestNav", payload56)):
    if txt56.count("{") != txt56.count("}") or txt56.count("(") != txt56.count(")"):
        die56("括号不平衡 " + name56)
    if any(l56.lstrip().startswith("#") for l56 in txt56.splitlines()):
        die56("Kotlin产物#行 " + name56)
MAIN56.write_text(s56, encoding="utf-8", newline="\n")
NAV56.write_text(payload56, encoding="utf-8", newline="\n")
print("[62v56] OK")
PY62V56

# === 62 v57 胶囊矮宽+兴趣正圆+取消压一半卡钮分离 [62v57] ===
python3 << 'PY62V57'
import pathlib, sys
def die57(m): print("[62v57] "+m, file=sys.stderr); sys.exit(1)
BASE57=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
MAIN57=BASE57/"ui/page/MainScreen.kt"; NAV57=BASE57/"ui/navbar/InterestNav.kt"
BAR57=BASE57/"ui/navbar/FloatingNavBar.kt"; MET57=BASE57/"ui/navbar/NavMetrics.kt"
for p in (MAIN57,NAV57,BAR57,MET57):
    if not p.exists(): die57("缺失 "+str(p))
s57=MAIN57.read_text(encoding="utf-8"); n57=NAV57.read_text(encoding="utf-8")
b57=BAR57.read_text(encoding="utf-8"); m57=MET57.read_text(encoding="utf-8")
if all("[62v57]" in x for x in (s57,n57,b57,m57)):
    print("[62v57] 已应用，跳过"); sys.exit(0)
if any("[62v57]" in x for x in (s57,n57,b57,m57)): die57("部分命中，拒绝写入")
if "[62v56]" not in s57 or "[62v56]" not in n57: die57("前置62v56未应用")
def rep57(txt,old,new,cnt=1):
    if txt.count(old)!=cnt: die57("锚点计数不符(%d!=%d): %s"%(txt.count(old),cnt,old[:70]))
    return txt.replace(old,new)
# 胶囊更宽:右留白112->104(与96卡间隙16->8,不压卡)
s57=rep57(s57,"Modifier.padding(end = 112.dp) else Modifier, // [62v55][62v56] 右侧留96卡位",
          "Modifier.padding(end = 104.dp) else Modifier, // [62v55][62v56][62v57] 胶囊加宽右留96卡位")
# 胶囊矮一点:64->56,内层高亮56->48;NavMetrics同步reserve/band
b57=rep57(b57,".crossAxisSize(axis, 56.dp)",".crossAxisSize(axis, 48.dp) // [62v57]",cnt=2)
b57=rep57(b57,".crossAxisSize(axis, 64.dp)",".crossAxisSize(axis, 56.dp) // [62v57] 胶囊56高对齐官方")
m57=rep57(m57,"const val BAR_CROSS_DP = 64","const val BAR_CROSS_DP = 56 // [62v57] 与胶囊56高同步")
# 取消压一半:卡独立圆角矩形96宽悬在钮正上方留10dp间隙不重叠,间隙区液桥收腰连颈;
# 钮56正圆完整与胶囊同高;弹出弹簧右下锚定左上伸展保留
n57=rep57(n57,"import androidx.compose.foundation.layout.Column",
          "import androidx.compose.foundation.layout.Column\nimport androidx.compose.foundation.layout.fillMaxWidth // [62v57]\nimport androidx.compose.foundation.shape.CircleShape // [62v57]\nimport androidx.compose.foundation.shape.RoundedCornerShape // [62v57]\nimport androidx.compose.animation.core.animateFloatAsState // [62v57] 选中放大弹簧\nimport androidx.compose.foundation.background // [62v57] 高亮胶囊\nimport androidx.compose.ui.draw.clip // [62v57]\nimport androidx.compose.ui.text.font.FontWeight // [62v57] 选中字重")
tail57 = """// [62v57] 卡钮10dp间隙+液桥连颈:卡独立圆角96悬钮上方,钮56正圆完整不压,
// 间隙区收腰液桥随progress拉出(融合参数>2倍间距提前连桥),整体同token
private class InterestBridgeShape(private val progress: Float) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val w = size.width
        val h = size.height
        val cx = w / 2f // 钮心正上方
        val p = progress.coerceIn(0f, 1f)
        val topHalf = w * (0.20f + 0.18f * p) // 接卡底:随弹出张开贴合
        val waistHalf = w * (0.10f + 0.08f * p) // 桥腰收细:水滴颈
        val botHalf = w * (0.16f + 0.14f * p) // 接钮顶:相切不压圆
        val path = Path().apply {
            moveTo(cx - topHalf, 0f)
            lineTo(cx + topHalf, 0f)
            cubicTo(cx + topHalf, h * 0.45f, cx + waistHalf, h * 0.30f, cx + waistHalf, h * 0.55f)
            cubicTo(cx + waistHalf, h * 0.80f, cx + botHalf, h * 0.70f, cx + botHalf, h)
            lineTo(cx - botHalf, h)
            cubicTo(cx - botHalf, h * 0.70f, cx - waistHalf, h * 0.80f, cx - waistHalf, h * 0.55f)
            cubicTo(cx - waistHalf, h * 0.30f, cx - topHalf, h * 0.45f, cx - topHalf, 0f)
            close()
        }
        return Outline.Generic(path)
    }
}

@Composable
fun InterestNav(
    backdrop: Backdrop,
    config: LiquidGlassConfig,
    modifier: Modifier = Modifier,
    onDrama: () -> Unit,
    onMusic: () -> Unit,
    onLive: () -> Unit,
) {
    var open by remember { mutableStateOf(false) }
    var selected by remember { mutableIntStateOf(0) }
    var dragAcc by remember { mutableFloatStateOf(0f) }
    val progress = remember { Animatable(0f) }
    val scope = rememberCoroutineScope()
    val haptic = LocalHapticFeedback.current
    val containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(
        alpha = if (config.navbarEnabled) 0.4f * config.containerAlphaScale else 1f
    )
    val accent = MaterialTheme.colorScheme.primary
    val onSurface = MaterialTheme.colorScheme.onSurface
    val labels = listOf("短剧", "音乐", "直播")
    val actions = listOf(onDrama, onMusic, onLive)
    val cardH = 138f * progress.value
    val gapH = 10f * progress.value // [62v57] 卡钮间隙随弹出长出,展开后10dp不重叠
    Box(
        modifier = modifier
            .width((56f + 40f * progress.value).dp) // [62v57] 右下锚定左上伸展96宽
            .height((56f + gapH + cardH).dp)
            .graphicsLayer { transformOrigin = TransformOrigin(1f, 1f); val sc = 0.94f + 0.06f * progress.value; scaleX = sc; scaleY = sc }
    ) {
        if (progress.value > 0.05f) {
            Box(
                modifier = Modifier.align(Alignment.TopEnd)
                    .fillMaxWidth()
                    .height(cardH.dp)
                    .drawBackdrop(
                        backdrop = backdrop,
                        shape = { RoundedCornerShape(24.dp) },
                        effects = {
                            if (config.navbarEnabled) {
                                colorControls(
                                    brightness = config.contentBrightness,
                                    contrast = config.contentContrast,
                                    saturation = config.contentSaturation,
                                )
                                blur(config.blurDp.dp.toPx())
                            }
                        },
                        highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                        shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                        onDrawSurface = { drawRect(containerColor) }
                    )
                    .pointerInput(open) {
                        if (!open) return@pointerInput
                        detectVerticalDragGestures(
                            onDragEnd = { dragAcc = 0f },
                            onDragCancel = { dragAcc = 0f },
                        ) { _, amount ->
                            dragAcc += amount
                            val step = 48f
                            val next = (selected + (dragAcc / step).roundToInt()).coerceIn(0, 2)
                            if (next != selected) {
                                selected = next
                                dragAcc = 0f
                                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                            }
                        }
                    },
                contentAlignment = Alignment.Center,
            ) {
                // [62v57] 选中反馈:高亮胶囊弹簧滑动+选中项放大1.18加粗accent,跨项轻触保持
                val hlY by animateFloatAsState(
                    targetValue = selected * 44f,
                    animationSpec = spring(dampingRatio = 0.5f, stiffness = 300f),
                    label = "interestHl",
                )
                Box(modifier = Modifier.size(width = 96.dp, height = 132.dp)) {
                    Box(
                        modifier = Modifier.align(Alignment.TopCenter)
                            .offset(y = (hlY + 2f).dp)
                            .size(width = 80.dp, height = 40.dp)
                            .clip(RoundedCornerShape(20.dp))
                            .background(accent.copy(alpha = 0.18f))
                    )
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        labels.forEachIndexed { i, label ->
                            val itemScale by animateFloatAsState(
                                targetValue = if (i == selected) 1.18f else 1f,
                                animationSpec = spring(dampingRatio = 0.5f, stiffness = 300f),
                                label = "interestScale",
                            )
                            Box(
                                modifier = Modifier.size(width = 96.dp, height = 44.dp)
                                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                                        selected = i
                                        open = false
                                        scope.launch { progress.animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 300f)) }
                                        actions[i]()
                                    },
                                contentAlignment = Alignment.Center,
                            ) {
                                Text(
                                    label,
                                    color = if (i == selected) accent else onSurface,
                                    fontWeight = if (i == selected) FontWeight.Bold else FontWeight.Normal,
                                    modifier = Modifier.graphicsLayer { scaleX = itemScale; scaleY = itemScale },
                                )
                            }
                        }
                    }
                }
            }
        }
        if (progress.value > 0.05f) {
            // [62v57] 液桥:只占10dp间隙区,上贴卡底下切钮顶,不压钮不碰胶囊
            Box(
                modifier = Modifier.align(Alignment.BottomEnd)
                    .offset(y = (-56).dp)
                    .size(width = 56.dp, height = gapH.dp)
                    .drawBackdrop(
                        backdrop = backdrop,
                        shape = { InterestBridgeShape(progress.value) },
                        effects = {
                            if (config.navbarEnabled) {
                                colorControls(
                                    brightness = config.contentBrightness,
                                    contrast = config.contentContrast,
                                    saturation = config.contentSaturation,
                                )
                                blur(config.blurDp.dp.toPx())
                            }
                        },
                        highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) progress.value.coerceIn(0f, 1f) else 0f) },
                        shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0f)) },
                        onDrawSurface = { drawRect(containerColor) }
                    )
            )
        }
        Box(
            modifier = Modifier.align(Alignment.BottomEnd).size(56.dp)
                .semantics { contentDescription = "兴趣"; role = Role.Button }
                .drawBackdrop(
                    backdrop = backdrop,
                    shape = { CircleShape },
                    effects = {
                        if (config.navbarEnabled) {
                            colorControls(
                                brightness = config.contentBrightness,
                                contrast = config.contentContrast,
                                saturation = config.contentSaturation,
                            )
                            blur(config.blurDp.dp.toPx())
                        }
                    },
                    highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                    shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                    onDrawSurface = { drawRect(containerColor) }
                )
                .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                    open = !open
                    scope.launch {
                        progress.animateTo(if (open) 1f else 0f, spring(dampingRatio = 0.5f, stiffness = 300f))
                    }
                },
            contentAlignment = Alignment.Center,
        ) {
            Text("兴趣", color = if (open) accent else onSurface)
        }
    }
}
"""
start57 = n57.index("// [62v55] 合并轮廓")
n57 = n57[:start57] + tail57
n57=n57.replace("package com.github.avbox.osc.ui.navbar // [62v55][62v56]",
                "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57]",1)
for name57,txt57 in (("MainScreen",s57),("InterestNav",n57),("FloatingNavBar",b57),("NavMetrics",m57)):
    if txt57.count("{")!=txt57.count("}") or txt57.count("(")!=txt57.count(")"): die57("括号不平衡 "+name57)
    if any(l.lstrip().startswith("#") for l in txt57.splitlines()): die57("Kotlin产物#行 "+name57)
MAIN57.write_text(s57,encoding="utf-8",newline="\n"); NAV57.write_text(n57,encoding="utf-8",newline="\n")
BAR57.write_text(b57,encoding="utf-8",newline="\n"); MET57.write_text(m57,encoding="utf-8",newline="\n")
print("[62v57] OK")
PY62V57

# === 62 v58 兴趣钮单形morph长成卡删液桥 [62v58] ===
python3 << 'PY62V58'
import pathlib, sys
def die58(m): print("[62v58] "+m, file=sys.stderr); sys.exit(1)
NAV58=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not NAV58.exists(): die58("缺失 InterestNav.kt")
n58=NAV58.read_text(encoding="utf-8")
if "[62v58]" in n58:
    print("[62v58] 已应用，跳过"); sys.exit(0)
if "[62v57]" not in n58: die58("前置62v57未应用")
def rep58(old,new):
    global n58
    if n58.count(old)!=1: die58("锚点计数不符(%d!=1): %s"%(n58.count(old),old[:70]))
    n58=n58.replace(old,new,1)
rep58("import androidx.compose.foundation.layout.fillMaxWidth // [62v57]",
      "import androidx.compose.foundation.layout.fillMaxWidth // [62v57]\nimport androidx.compose.foundation.layout.fillMaxSize // [62v58] 点卡外收起遮罩\nimport androidx.compose.foundation.layout.padding // [62v58] COUI上下padding8\nimport androidx.compose.foundation.interaction.collectIsPressedAsState // [62v58] 按压缩0.85\nimport androidx.compose.ui.unit.sp // [62v58] COUI标题15sp")
tail58 = """// [62v58] 单形morph:56正圆随progress宽56->96高56->192圆角28->24右下锚定左上长,
// 删液桥/卡钮分离,单形drawBackdrop同token,三项淡入,收起缩回圆
// COUI:行高40上下padding8标题15sp卡宽96,mask跟手每行tick松手选手指下行,
// 整卡橡皮筋最多28dp拉伸收窄松手弹簧回弹,按压小件缩0.85
@Composable
fun InterestNav(
    backdrop: Backdrop,
    config: LiquidGlassConfig,
    modifier: Modifier = Modifier,
    onDrama: () -> Unit,
    onMusic: () -> Unit,
    onLive: () -> Unit,
) {
    var open by remember { mutableStateOf(false) }
    var selected by remember { mutableIntStateOf(0) }
    var dragAcc by remember { mutableFloatStateOf(0f) }
    var dragBase by remember { mutableIntStateOf(0) } // [62v58] 拖动起点项
    var hlPos by remember { mutableFloatStateOf(0f) } // [62v58] 高亮mask连续位置dp手指实时驱动
    var hlJob by remember { mutableStateOf<kotlinx.coroutines.Job?>(null) } // [62v58] 松手吸附动画
    var stretch by remember { mutableFloatStateOf(0f) } // [62v58] COUI整卡橡皮筋拉伸dp最多28
    var fingerY by remember { mutableFloatStateOf(0f) } // [62v58] 手指y dp松手选手指下行
    val btnInteraction = remember { MutableInteractionSource() } // [62v58] 按压小件
    val btnPressed by btnInteraction.collectIsPressedAsState() // [62v58]
    val btnScale by animateFloatAsState(if (btnPressed) 0.85f else 1f, spring(dampingRatio = 0.5f, stiffness = 300f), label = "interestPress") // [62v58] COUI按压缩0.85
    val progress = remember { Animatable(0f) }
    val scope = rememberCoroutineScope()
    val haptic = LocalHapticFeedback.current
    val containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(
        alpha = if (config.navbarEnabled) 0.4f * config.containerAlphaScale else 1f
    )
    val accent = MaterialTheme.colorScheme.primary
    val onSurface = MaterialTheme.colorScheme.onSurface
    val labels = listOf("短剧", "音乐", "直播")
    val actions = listOf(onDrama, onMusic, onLive)
    val p = progress.value
    val itemAlpha = ((p - 0.35f) / 0.65f).coerceIn(0f, 1f) // [62v58] 三项随progress淡入
    fun toggle58() {
        open = !open
        scope.launch { progress.animateTo(if (open) 1f else 0f, spring(dampingRatio = 0.5f, stiffness = 300f)) }
    }
    fun close58() {
        if (!open) return
        open = false
        scope.launch { progress.animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 300f)) }
    }
    Box(
        modifier = modifier.then(
            if (open) Modifier.fillMaxSize().clickable(
                interactionSource = remember { MutableInteractionSource() }, indication = null
            ) { close58() } else Modifier // [62v58] 点卡外收起
        )
    ) {
        Box(
            modifier = Modifier.align(Alignment.BottomEnd)
                .width((56f + 40f * p - stretch * 0.25f).dp) // [62v58] 宽56->96卡宽96橡皮筋拉伸收窄
                .height((56f + 136f * p + stretch).dp) // [62v58] 高56->192行40x3+padding8x2+钮56橡皮筋最多+28
                .drawBackdrop(
                    backdrop = backdrop,
                    shape = { RoundedCornerShape((28f - 4f * p).dp) }, // [62v58] 圆角28->24单形
                    effects = {
                        if (config.navbarEnabled) {
                            colorControls(
                                brightness = config.contentBrightness,
                                contrast = config.contentContrast,
                                saturation = config.contentSaturation,
                            )
                            blur(config.blurDp.dp.toPx())
                        }
                    },
                    highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                    shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                    onDrawSurface = { drawRect(containerColor) }
                )
                .pointerInput(open) {
                    if (!open) return@pointerInput
                    // [62v58] COUI:高亮mask跟手滑动每跨一行haptic tick松手选手指下行
                    // 整卡橡皮筋越界拉伸最多28dp收窄松手弹簧回弹
                    val density58 = density
                    fun release58() {
                        dragAcc = 0f
                        selected = ((fingerY - 8f) / 40f).toInt().coerceIn(0, 2) // [62v58] 松手选手指下行行高40上padding8
                        hlJob = scope.launch {
                            Animatable(hlPos).animateTo(selected * 40f, spring(dampingRatio = 0.5f, stiffness = 300f)) { hlPos = value }
                        }
                        scope.launch {
                            Animatable(stretch).animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 300f)) { stretch = value }
                        }
                    }
                    detectVerticalDragGestures(
                        onDragStart = { offset ->
                            hlJob?.cancel()
                            dragAcc = 0f
                            dragBase = selected
                            hlPos = selected * 40f
                            fingerY = offset.y / density58
                        },
                        onDragEnd = { release58() },
                        onDragCancel = { release58() },
                    ) { change, amount ->
                        change.consume()
                        dragAcc += amount
                        fingerY += amount / density58
                        val raw = dragBase * 40f + dragAcc / density58 // [62v58] mask1:1跟手dp
                        hlPos = raw.coerceIn(0f, 80f)
                        val over = if (raw < 0f) -raw else if (raw > 80f) raw - 80f else 0f
                        stretch = (over * 0.35f).coerceAtMost(28f) // [62v58] 橡皮筋最多28dp
                        val next = ((fingerY - 8f) / 40f).toInt().coerceIn(0, 2)
                        if (next != selected) {
                            selected = next
                            haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove) // [62v58] 每行tick
                        }
                    }
                }
        ) {
            if (p > 0.05f) {
                val hlY = hlPos // [62v58] mask位置手指实时驱动无弹簧滞后
                Box(
                    modifier = Modifier.align(Alignment.TopCenter)
                        .size(width = 96.dp, height = 136.dp) // [62v58] COUI行40x3+上下padding8x2卡宽96
                        .graphicsLayer { alpha = itemAlpha }
                ) {
                    Box(
                        modifier = Modifier.align(Alignment.TopCenter)
                            .offset(y = (hlY + 8f).dp) // [62v58] mask行高40上padding8
                            .size(width = 80.dp, height = 40.dp)
                            .clip(RoundedCornerShape(20.dp))
                            .background(accent.copy(alpha = 0.18f))
                    )
                    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.padding(vertical = 8.dp)) { // [62v58] COUI上下padding8
                        labels.forEachIndexed { i, label ->
                            val itemScale by animateFloatAsState(
                                targetValue = if (i == selected) 1.18f else 1f,
                                animationSpec = spring(dampingRatio = 0.5f, stiffness = 300f),
                                label = "interestScale",
                            )
                            Box(
                                modifier = Modifier.size(width = 96.dp, height = 40.dp) // [62v58] COUI行高40
                                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                                        selected = i
                                        hlPos = i * 40f // [62v58] 点击同步高亮行高40
                                        close58()
                                        actions[i]()
                                    },
                                contentAlignment = Alignment.Center,
                            ) {
                                Text(
                                    label,
                                    fontSize = 15.sp, // [62v58] COUI标题15sp
                                    color = if (i == selected) accent else onSurface,
                                    fontWeight = if (i == selected) FontWeight.Bold else FontWeight.Normal,
                                    modifier = Modifier.graphicsLayer { scaleX = itemScale; scaleY = itemScale },
                                )
                            }
                        }
                    }
                }
            }
            Box(
                modifier = Modifier.align(Alignment.BottomEnd).size(56.dp)
                    .semantics { contentDescription = "兴趣"; role = Role.Button }
                    .graphicsLayer { scaleX = btnScale; scaleY = btnScale } // [62v58] 按压小件缩0.85
                    .clickable(interactionSource = btnInteraction, indication = null) { toggle58() },
                contentAlignment = Alignment.Center,
            ) {
                Text("兴趣", color = if (open) accent else onSurface, fontSize = 15.sp) // [62v58] COUI标题15sp
            }
        }
    }
}
"""
if "// [62v57] 卡钮10dp间隙" not in n58: die58("v57尾段锚点缺失")
start58 = n58.index("// [62v57] 卡钮10dp间隙")
n58 = n58[:start58] + tail58
n58=n58.replace("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57]",
                "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58]",1)
if "InterestBridgeShape" in n58 or "gapH" in n58: die58("液桥未删净")
if n58.count("{")!=n58.count("}") or n58.count("(")!=n58.count(")"): die58("括号不平衡 InterestNav")
if any(l.lstrip().startswith("#") for l in n58.splitlines()): die58("Kotlin产物#行 InterestNav")
NAV58.write_text(n58,encoding="utf-8",newline="\n")
print("[62v58] OK")
PY62V58

# === 62 v59 兴趣卡分离吸附卡底高出胶囊顶6dp [62v59] ===
python3 << 'PY62V59'
import pathlib, sys
def die59(m): print("[62v59] "+m, file=sys.stderr); sys.exit(1)
NAV59=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not NAV59.exists(): die59("缺失 InterestNav.kt")
n59=NAV59.read_text(encoding="utf-8")
if "[62v59]" in n59:
    print("[62v59] 已应用，跳过"); sys.exit(0)
if "[62v58]" not in n59: die59("前置62v58未应用")
n59=n59.replace("import androidx.compose.foundation.layout.fillMaxSize // [62v58] 点卡外收起遮罩",
"import androidx.compose.foundation.layout.fillMaxSize // [62v58] 点卡外收起遮罩\nimport android.os.Build // [62v59] SDF安卓13门\nimport androidx.compose.ui.draw.drawBehind // [62v59] SDF shader层\nimport androidx.compose.ui.graphics.ShaderBrush // [62v59]\nimport com.kyant.backdrop.RuntimeShader // [62v59] AGSL\nimport com.kyant.backdrop.asComposeShader // [62v59]\nimport com.kyant.backdrop.isRuntimeShaderSupported // [62v59]",1)
tail59 = """// [62v59] SDF真融合(安卓13+):卡圆角矩形SDF与钮圆SDF smooth-min合并k=36dp>2倍间隙12提前连桥,
// 卡96x136底在胶囊顶上方6dp(钮56正圆顶即胶囊顶,间隙6),
// 弹出卡先被吸向钮拉伸(scaleY锚底+下移)再弹簧到位阻尼0.5,卡底圆角28呼应钮顶弧,
// 钮56正圆完整;COUI行高40padding8标题15sp,mask跟手每行tick松手选手指下行,
// 橡皮筋28按压缩0.85选中放大1.18保持;安卓12以下降级分离版
// [62v59] AGSL:sdRoundBox(卡)+sdCircle(钮) smooth-min k=36dp,合并轮廓内染色+边缘折射高光
private const val InterestSdfAgsl = \"\"\"
uniform float2 size; uniform float progress; uniform float density;
layout(color) uniform half4 tint; layout(color) uniform half4 rim;
float sdBox(float2 q, float2 b, float r){ float2 d=abs(q)-b+r; return length(max(d,0.0))+min(max(d.x,d.y),0.0)-r; }
float smin(float a,float b,float k){ float h=clamp(0.5+0.5*(b-a)/k,0.0,1.0); return mix(b,a,h)-k*h*(1.0-h); }
half4 main(float2 coord){
  float d=density; float w=size.x; float h=size.y;
  float cardH=136.0*d; float gap=6.0*d; float r=28.0*d;
  float shift=(1.0-progress)*34.0*d;
  float2 cardC=float2(w*0.5, cardH*0.5+shift);
  float dc=sdBox(coord-cardC, float2(w*0.5,cardH*0.5), 24.0*d);
  float db=length(coord-float2(w-r,h-r))-r;
  float dist=smin(dc,db,36.0*d);
  float inside=smoothstep(1.5*d,-1.5*d,dist);
  float edge=smoothstep(3.0*d,0.0,abs(dist));
  float refr=smoothstep(14.0*d,0.0,abs(dist+7.0*d))*0.18;
  half4 col=tint*inside + rim*(edge*0.55+refr);
  return col*progress;
}
\"\"\"
// [62v59] 合并轮廓路径:smooth-min等值线近似,颈宽随p张开,供统一drawBackdrop采样
private class InterestSdfShape(private val p: Float) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val w=size.width; val h=size.height; val d=density.density
        val cardH=136f*d; val gap=6f*d; val r=28f*d
        val cx=w-r; val cy=h-r
        val neck=(10f+16f*p)*d
        val path=Path().apply{
            moveTo(24f*d,0f); lineTo(w-24f*d,0f)
            quadraticBezierTo(w,0f,w,24f*d); lineTo(w,cardH-28f*d)
            cubicTo(w,cardH,cx+neck,cardH+gap*0.4f,cx+neck,cardH+gap)
            cubicTo(cx+neck,cy-r*0.5f,cx+r,cy-r*0.6f,cx+r,cy)
            arcTo(androidx.compose.ui.geometry.Rect(cx-r,cy-r,cx+r,cy+r),0f,180f,false)
            cubicTo(cx-r,cy-r*0.6f,cx-neck,cy-r*0.5f,cx-neck,cardH+gap)
            cubicTo(cx-neck,cardH+gap*0.4f,0f,cardH,0f,cardH-28f*d)
            lineTo(0f,24f*d); quadraticBezierTo(0f,0f,24f*d,0f); close()
        }
        return Outline.Generic(path)
    }
}
@Composable
fun InterestNav(
    backdrop: Backdrop,
    config: LiquidGlassConfig,
    modifier: Modifier = Modifier,
    onDrama: () -> Unit,
    onMusic: () -> Unit,
    onLive: () -> Unit,
) {
    var open by remember { mutableStateOf(false) }
    var selected by remember { mutableIntStateOf(0) }
    var dragAcc by remember { mutableFloatStateOf(0f) }
    var dragBase by remember { mutableIntStateOf(0) } // [62v59] 拖动起点项
    var hlPos by remember { mutableFloatStateOf(0f) } // [62v59] mask连续位置dp
    var hlJob by remember { mutableStateOf<kotlinx.coroutines.Job?>(null) } // [62v59]
    var stretch by remember { mutableFloatStateOf(0f) } // [62v59] 橡皮筋最多28
    var fingerY by remember { mutableFloatStateOf(0f) } // [62v59] 手指y dp(卡内坐标)
    val btnInteraction = remember { MutableInteractionSource() } // [62v59]
    val btnPressed by btnInteraction.collectIsPressedAsState() // [62v59]
    val btnScale by animateFloatAsState(if (btnPressed) 0.85f else 1f, spring(dampingRatio = 0.5f, stiffness = 300f), label = "interestPress") // [62v59] 按压缩0.85
    val progress = remember { Animatable(0f) }
    val scope = rememberCoroutineScope()
    val haptic = LocalHapticFeedback.current
    val containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(
        alpha = if (config.navbarEnabled) 0.4f * config.containerAlphaScale else 1f
    )
    val accent = MaterialTheme.colorScheme.primary
    val onSurface = MaterialTheme.colorScheme.onSurface
    val labels = listOf("短剧", "音乐", "直播")
    val actions = listOf(onDrama, onMusic, onLive)
    val p = progress.value
    val sdf59 = Build.VERSION.SDK_INT >= 33 && isRuntimeShaderSupported() && config.navbarEnabled // [62v59] 安卓13+真融合,12以下降级分离
    val sdfShader = remember { if (Build.VERSION.SDK_INT >= 33 && isRuntimeShaderSupported()) RuntimeShader(InterestSdfAgsl) else null } // [62v59]
    val itemAlpha = ((p - 0.35f) / 0.65f).coerceIn(0f, 1f) // [62v59] 三项淡入
    // [62v59] 吸附:卡下移(1-p)*34被吸向钮,p过冲>1时上弹回落;scaleY锚底拉伸
    val cardShiftY = (1f - p) * 34f
    val cardScaleY = 0.90f + 0.10f * p
    val cardScaleX = 0.94f + 0.06f * p
    fun toggle59() {
        open = !open
        scope.launch { progress.animateTo(if (open) 1f else 0f, spring(dampingRatio = 0.5f, stiffness = 300f)) }
    }
    fun close59() {
        if (!open) return
        open = false
        scope.launch { progress.animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 300f)) }
    }
    Box(
        modifier = modifier.then(
            if (open) Modifier.fillMaxSize().clickable(
                interactionSource = remember { MutableInteractionSource() }, indication = null
            ) { close59() } else Modifier // [62v59] 点卡外收起
        )
    ) {
        Box(
            modifier = Modifier.align(Alignment.BottomEnd)
                .width(96.dp) // [62v59] 卡宽96
                .height(198.dp) // [62v59] 卡136+间隙6+钮56卡底高出胶囊顶6
                .then(if (sdf59 && p > 0.05f) Modifier.drawBackdrop(
                    backdrop = backdrop,
                    shape = { InterestSdfShape(p) }, // [62v59] 合并轮廓统一采样backdrop模糊
                    effects = { colorControls(brightness=config.contentBrightness, contrast=config.contentContrast, saturation=config.contentSaturation); blur(config.blurDp.dp.toPx()) },
                    highlight = { Highlight.Default },
                    shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                    onDrawSurface = { drawRect(containerColor) }
                ) else Modifier)
                .then(if (sdf59 && p > 0.05f && sdfShader != null) Modifier.drawBehind { // [62v59] AGSL smooth-min统一折射描边
                    sdfShader.apply {
                        setFloatUniform("size", size.width, size.height)
                        setFloatUniform("progress", p.coerceIn(0f,1f))
                        setFloatUniform("density", density)
                        setColorUniform("tint", containerColor)
                        setColorUniform("rim", Color.White.copy(alpha=0.35f))
                    }
                    drawRect(ShaderBrush(sdfShader.asComposeShader()))
                } else Modifier)
        ) {
            if (p > 0.05f) {
                val hlY = hlPos // [62v59] mask手指实时驱动
                Box(
                    modifier = Modifier.align(Alignment.TopEnd)
                        .offset(y = cardShiftY.dp) // [62v59] 吸附下移再到位,终态卡底高出胶囊顶6dp
                        .width((96f - stretch * 0.25f).dp) // [62v59] 橡皮筋收窄
                        .height((136f + stretch).dp) // [62v59] 行40x3+padding8x2
                        .graphicsLayer {
                            transformOrigin = TransformOrigin(0.5f, 1f) // [62v59] 锚卡底拉伸
                            scaleX = cardScaleX
                            scaleY = cardScaleY
                            alpha = itemAlpha
                        }
                        .then(if (sdf59) Modifier else Modifier.drawBackdrop(
                            backdrop = backdrop,
                            shape = { RoundedCornerShape(topStart = 24.dp, topEnd = 24.dp, bottomStart = 28.dp, bottomEnd = 28.dp) }, // [62v59] 降级分离卡底圆角28
                            effects = {
                                if (config.navbarEnabled) {
                                    colorControls(
                                        brightness = config.contentBrightness,
                                        contrast = config.contentContrast,
                                        saturation = config.contentSaturation,
                                    )
                                    blur(config.blurDp.dp.toPx())
                                }
                            },
                            highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                            shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                            onDrawSurface = { drawRect(containerColor) }
                        ))
                        .pointerInput(open) {
                            if (!open) return@pointerInput
                            // [62v59] COUI mask跟手每行tick松手选手指下行橡皮筋28
                            val density59 = density
                            fun release59() {
                                dragAcc = 0f
                                selected = ((fingerY - 8f) / 40f).toInt().coerceIn(0, 2) // [62v59]
                                hlJob = scope.launch {
                                    Animatable(hlPos).animateTo(selected * 40f, spring(dampingRatio = 0.5f, stiffness = 300f)) { hlPos = value }
                                }
                                scope.launch {
                                    Animatable(stretch).animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 300f)) { stretch = value }
                                }
                            }
                            detectVerticalDragGestures(
                                onDragStart = { offset ->
                                    hlJob?.cancel()
                                    dragAcc = 0f
                                    dragBase = selected
                                    hlPos = selected * 40f
                                    fingerY = offset.y / density59
                                },
                                onDragEnd = { release59() },
                                onDragCancel = { release59() },
                            ) { change, amount ->
                                change.consume()
                                dragAcc += amount
                                fingerY += amount / density59
                                val raw = dragBase * 40f + dragAcc / density59 // [62v59] 1:1跟手
                                hlPos = raw.coerceIn(0f, 80f)
                                val over = if (raw < 0f) -raw else if (raw > 80f) raw - 80f else 0f
                                stretch = (over * 0.35f).coerceAtMost(28f) // [62v59]
                                val next = ((fingerY - 8f) / 40f).toInt().coerceIn(0, 2)
                                if (next != selected) {
                                    selected = next
                                    haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove) // [62v59] 每行tick
                                }
                            }
                        }
                ) {
                    Box(
                        modifier = Modifier.align(Alignment.TopCenter)
                            .offset(y = (hlY + 8f).dp) // [62v59] mask行高40上padding8
                            .size(width = 80.dp, height = 40.dp)
                            .clip(RoundedCornerShape(20.dp))
                            .background(accent.copy(alpha = 0.18f))
                    )
                    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.padding(vertical = 8.dp)) { // [62v59]
                        labels.forEachIndexed { i, label ->
                            val itemScale by animateFloatAsState(
                                targetValue = if (i == selected) 1.18f else 1f,
                                animationSpec = spring(dampingRatio = 0.5f, stiffness = 300f),
                                label = "interestScale",
                            )
                            Box(
                                modifier = Modifier.size(width = 96.dp, height = 40.dp) // [62v59] 行高40
                                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                                        selected = i
                                        hlPos = i * 40f // [62v59]
                                        close59()
                                        actions[i]()
                                    },
                                contentAlignment = Alignment.Center,
                            ) {
                                Text(
                                    label,
                                    fontSize = 15.sp, // [62v59] 标题15sp
                                    color = if (i == selected) accent else onSurface,
                                    fontWeight = if (i == selected) FontWeight.Bold else FontWeight.Normal,
                                    modifier = Modifier.graphicsLayer { scaleX = itemScale; scaleY = itemScale },
                                )
                            }
                        }
                    }
                }
            }
            Box(
                modifier = Modifier.align(Alignment.BottomEnd).size(56.dp) // [62v59] 钮56正圆完整
                    .then(if (sdf59 && p > 0.05f) Modifier else Modifier.drawBackdrop(
                        backdrop = backdrop,
                        shape = { CircleShape }, // [62v59] 正圆
                        effects = {
                            if (config.navbarEnabled) {
                                colorControls(
                                    brightness = config.contentBrightness,
                                    contrast = config.contentContrast,
                                    saturation = config.contentSaturation,
                                )
                                blur(config.blurDp.dp.toPx())
                            }
                        },
                        highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                        shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                        onDrawSurface = { drawRect(containerColor) }
                    ))
                    .semantics { contentDescription = "兴趣"; role = Role.Button }
                    .graphicsLayer { scaleX = btnScale; scaleY = btnScale } // [62v59] 按压缩0.85
                    .clickable(interactionSource = btnInteraction, indication = null) { toggle59() },
                contentAlignment = Alignment.Center,
            ) {
                Text("兴趣", color = if (open) accent else onSurface, fontSize = 15.sp) // [62v59]
            }
        }
    }
}
"""
if "// [62v58] 单形morph" not in n59: die59("v58尾段锚点缺失")
start59 = n59.index("// [62v58] 单形morph")
n59 = n59[:start59] + tail59
n59=n59.replace("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58]",
                "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59]",1)
if "单形morph" in n59: die59("单形未删净")
if n59.count("{")!=n59.count("}") or n59.count("(")!=n59.count(")"): die59("括号不平衡 InterestNav")
if any(l.lstrip().startswith("#") for l in n59.splitlines()): die59("Kotlin产物#行 InterestNav")
if any(l.startswith(":") for l in n59.splitlines()): die59("Kotlin产物冒号行 InterestNav")
NAV59.write_text(n59,encoding="utf-8",newline="\n")
print("[62v59] OK")
PY62V59

# === 62 v60 中心对齐水滴桥高15桥先动 [62v60] ===
python3 << 'PY62V60'
import pathlib, sys
def die60(m): print("[62v60] "+m, file=sys.stderr); sys.exit(1)
BASE60=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
MAIN60=BASE60/"ui/page/MainScreen.kt"; NAV60=BASE60/"ui/navbar/InterestNav.kt"
for p60 in (MAIN60,NAV60):
    if not p60.exists(): die60("缺失 "+str(p60))
s60=MAIN60.read_text(encoding="utf-8"); n60=NAV60.read_text(encoding="utf-8")
if "[62v60]" in s60 and "[62v60]" in n60:
    print("[62v60] 已应用，跳过"); sys.exit(0)
if "[62v60]" in s60 or "[62v60]" in n60: die60("部分命中，拒绝写入")
if "[62v59]" not in n60: die60("前置62v59未应用")
old60="Modifier.padding(end = 104.dp) else Modifier, // [62v55][62v56][62v57] 胶囊加宽右留96卡位"
if s60.count(old60)!=1: die60("胶囊右留白锚点计数不符")
s60=s60.replace(old60,"Modifier.padding(end = 120.dp) else Modifier, // [62v55][62v56][62v57][62v60] 卡左缘离胶囊8dp",1)
imp60="import androidx.compose.foundation.layout.fillMaxSize // [62v58] 点卡外收起遮罩"
if n60.count(imp60)!=1: die60("import锚点计数不符")
n60=n60.replace(imp60,imp60+"\nimport kotlinx.coroutines.delay // [62v60] 桥先动40ms",1)
tail60 = """// [62v60] 中心对齐水滴:钮56居中与卡96同中轴(钮左移20关闭态右侧留20),卡136+桥15+钮56,
// 卡底高出胶囊顶15dp;桥先动40ms卡后升弹簧过冲1-2dp,桥绘制在卡钮之下,
// 桥顶埋入卡底4dp不露台阶,桥底接圆顶钮56正圆完整不被盖;waistHalf=0.15w收腰,
// SDF smooth-min k=42dp>2倍桥高30提前连桥;胶囊右留白120卡左缘离胶囊8dp;
// COUI行高40padding8标题15sp,mask跟手每行tick松手选手指下行,橡皮筋28按压缩0.85选中放大1.18保持
// [62v60] AGSL:sdRoundBox(卡)+sdCircle(钮) smooth-min k=42dp,桥区内染色+边缘折射高光
private const val InterestSdfAgsl = \"\"\"
uniform float2 size; uniform float progress; uniform float cardProgress; uniform float density;
layout(color) uniform half4 tint; layout(color) uniform half4 rim;
float sdBox(float2 q, float2 b, float r){ float2 d=abs(q)-b+r; return length(max(d,0.0))+min(max(d.x,d.y),0.0)-r; }
float smin(float a,float b,float k){ float h=clamp(0.5+0.5*(b-a)/k,0.0,1.0); return mix(b,a,h)-k*h*(1.0-h); }
half4 main(float2 coord){
  float d=density; float w=size.x; float h=size.y;
  float cardH=136.0*d; float gap=15.0*d; float r=28.0*d;
  float shift=(1.0-cardProgress)*26.0*d;
  float2 cardC=float2(w*0.5, -64.0*d+shift); // 桥盒顶埋卡底4,卡心在桥盒上方64
  float dc=sdBox(coord-cardC, float2(w*0.5,cardH*0.5), 24.0*d);
  float db=length(coord-float2(w*0.5,h+r))-r; // 钮心与卡同中轴,桥底即圆顶
  float dist=smin(dc,db,42.0*d); // k>2倍桥高30
  float inside=smoothstep(1.5*d,-1.5*d,dist);
  float edge=smoothstep(3.0*d,0.0,abs(dist));
  float refr=smoothstep(14.0*d,0.0,abs(dist+7.0*d))*0.18;
  half4 col=tint*inside + rim*(edge*0.55+refr);
  return col*progress;
}
\"\"\"
// [62v60] 液桥轮廓:顶埋卡底不露台阶,waistHalf=0.15w收腰,底接圆顶,绘制在卡钮之下
private class InterestBridgeShape(private val p: Float) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val w = size.width; val h = size.height; val cx = w / 2f
        val q = p.coerceIn(0f, 1f)
        val topHalf = w * (0.22f + 0.08f * q) // 顶宽埋入卡底4dp,终态0.30w不露台阶
        val waistHalf = w * (0.10f + 0.05f * q) // 终态0.15w收腰明显
        val botHalf = w * (0.14f + 0.06f * q) // 底接圆顶,终态0.20w
        val path = Path().apply {
            moveTo(cx - topHalf, 0f); lineTo(cx + topHalf, 0f)
            cubicTo(cx + topHalf, h * 0.45f, cx + waistHalf, h * 0.35f, cx + waistHalf, h * 0.58f)
            cubicTo(cx + waistHalf, h * 0.82f, cx + botHalf, h * 0.78f, cx + botHalf, h)
            lineTo(cx - botHalf, h)
            cubicTo(cx - botHalf, h * 0.78f, cx - waistHalf, h * 0.82f, cx - waistHalf, h * 0.58f)
            cubicTo(cx - waistHalf, h * 0.35f, cx - topHalf, h * 0.45f, cx - topHalf, 0f)
            close()
        }
        return Outline.Generic(path)
    }
}
@Composable
fun InterestNav(
    backdrop: Backdrop,
    config: LiquidGlassConfig,
    modifier: Modifier = Modifier,
    onDrama: () -> Unit,
    onMusic: () -> Unit,
    onLive: () -> Unit,
) {
    var open by remember { mutableStateOf(false) }
    var selected by remember { mutableIntStateOf(0) }
    var dragAcc by remember { mutableFloatStateOf(0f) }
    var dragBase by remember { mutableIntStateOf(0) } // [62v60] 拖动起点项
    var hlPos by remember { mutableFloatStateOf(0f) } // [62v60] mask连续位置dp
    var hlJob by remember { mutableStateOf<kotlinx.coroutines.Job?>(null) } // [62v60]
    var stretch by remember { mutableFloatStateOf(0f) } // [62v60] 橡皮筋最多28
    var fingerY by remember { mutableFloatStateOf(0f) } // [62v60] 手指y dp(卡内坐标)
    val btnInteraction = remember { MutableInteractionSource() } // [62v60]
    val btnPressed by btnInteraction.collectIsPressedAsState() // [62v60]
    val btnScale by animateFloatAsState(if (btnPressed) 0.85f else 1f, spring(dampingRatio = 0.5f, stiffness = 300f), label = "interestPress") // [62v60] 按压缩0.85
    val bridgeProgress = remember { Animatable(0f) } // [62v60] 桥先动
    val cardProgress = remember { Animatable(0f) } // [62v60] 卡后升
    val scope = rememberCoroutineScope()
    val haptic = LocalHapticFeedback.current
    val containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(
        alpha = if (config.navbarEnabled) 0.4f * config.containerAlphaScale else 1f
    )
    val accent = MaterialTheme.colorScheme.primary
    val onSurface = MaterialTheme.colorScheme.onSurface
    val labels = listOf("短剧", "音乐", "直播")
    val actions = listOf(onDrama, onMusic, onLive)
    val p = cardProgress.value // [62v60]
    val bp = bridgeProgress.value // [62v60] 桥进度领先卡40ms
    val sdf60 = Build.VERSION.SDK_INT >= 33 && isRuntimeShaderSupported() && config.navbarEnabled // [62v60] 安卓13+真融合,12以下降级分离
    val sdfShader = remember { if (Build.VERSION.SDK_INT >= 33 && isRuntimeShaderSupported()) RuntimeShader(InterestSdfAgsl) else null } // [62v60]
    val itemAlpha = ((p - 0.35f) / 0.65f).coerceIn(0f, 1f) // [62v60] 三项淡入
    // [62v60] 吸附:卡下移(1-p)*34被吸向钮,p过冲>1时上弹回落;scaleY锚底拉伸
    val cardShiftY = (1f - p) * 26f // [62v60] 过冲p>1上弹1-2dp
    val cardScaleY = 0.92f + 0.08f * p
    val cardScaleX = 0.96f + 0.04f * p
    fun toggle60() {
        open = !open
        if (open) { // [62v60] 桥先拉出40ms,卡再升起过冲
            scope.launch { bridgeProgress.animateTo(1f, spring(dampingRatio = 0.5f, stiffness = 380f)) }
            scope.launch { delay(40); cardProgress.animateTo(1f, spring(dampingRatio = 0.45f, stiffness = 300f)) }
        } else { // [62v60] 收起卡先落,桥后收
            scope.launch { cardProgress.animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 300f)) }
            scope.launch { delay(40); bridgeProgress.animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 380f)) }
        }
    }
    fun close60() {
        if (!open) return
        open = false
        scope.launch { cardProgress.animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 300f)) }
        scope.launch { delay(40); bridgeProgress.animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 380f)) }
    }
    Box(
        modifier = modifier.then(
            if (open) Modifier.fillMaxSize().clickable(
                interactionSource = remember { MutableInteractionSource() }, indication = null
            ) { close60() } else Modifier // [62v60] 点卡外收起
        )
    ) {
        Box(
            modifier = Modifier.align(Alignment.BottomEnd)
                .width(96.dp) // [62v60] 卡宽96钮居中同中轴右侧留20
                .height(207.dp) // [62v60] 卡136+桥15+钮56卡底高出胶囊顶15
        ) {
            if (bp > 0.02f) { // [62v60] 桥先绘在卡钮之下
                Box(
                    modifier = Modifier.align(Alignment.TopCenter)
                        .offset(y = 132.dp) // [62v60] 桥顶埋入卡底4dp不露台阶
                        .width(96.dp)
                        .height(19.dp) // [62v60] 可见桥高15+埋入4,桥底接圆顶
                        .graphicsLayer {
                            transformOrigin = TransformOrigin(0.5f, 1f) // [62v60] 锚圆顶向上拉出
                            scaleY = bp.coerceIn(0f, 1f)
                            alpha = bp.coerceIn(0f, 1f)
                        }
                        .drawBackdrop(
                            backdrop = backdrop,
                            shape = { InterestBridgeShape(bp) }, // [62v60] waistHalf终态0.15w
                            effects = { colorControls(brightness=config.contentBrightness, contrast=config.contentContrast, saturation=config.contentSaturation); blur(config.blurDp.dp.toPx()) },
                            highlight = { Highlight.Default },
                            shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                            onDrawSurface = { drawRect(containerColor) }
                        )
                        .then(if (sdf60 && sdfShader != null) Modifier.drawBehind { // [62v60] AGSL smin k=42桥区折射描边
                            sdfShader.apply {
                                setFloatUniform("size", size.width, size.height)
                                setFloatUniform("progress", bp.coerceIn(0f,1f))
                                setFloatUniform("cardProgress", p.coerceIn(0f,1f))
                                setFloatUniform("density", density)
                                setColorUniform("tint", containerColor)
                                setColorUniform("rim", Color.White.copy(alpha=0.35f))
                            }
                            drawRect(ShaderBrush(sdfShader.asComposeShader()))
                        } else Modifier)
                )
            }
            if (p > 0.05f) {
                val hlY = hlPos // [62v60] mask手指实时驱动
                Box(
                    modifier = Modifier.align(Alignment.TopCenter) // [62v60] 卡钮同中轴
                        .offset(y = cardShiftY.dp) // [62v60] 卡后升过冲,终态卡底高出胶囊顶15dp
                        .width((96f - stretch * 0.25f).dp) // [62v60] 橡皮筋收窄
                        .height((136f + stretch).dp) // [62v60] 行40x3+padding8x2
                        .graphicsLayer {
                            transformOrigin = TransformOrigin(0.5f, 1f) // [62v60] 锚卡底拉伸
                            scaleX = cardScaleX
                            scaleY = cardScaleY
                            alpha = itemAlpha
                        }
                        .drawBackdrop(
                            backdrop = backdrop,
                            shape = { RoundedCornerShape(topStart = 24.dp, topEnd = 24.dp, bottomStart = 28.dp, bottomEnd = 28.dp) }, // [62v60] 卡盖桥顶埋入段
                            effects = {
                                if (config.navbarEnabled) {
                                    colorControls(
                                        brightness = config.contentBrightness,
                                        contrast = config.contentContrast,
                                        saturation = config.contentSaturation,
                                    )
                                    blur(config.blurDp.dp.toPx())
                                }
                            },
                            highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                            shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                            onDrawSurface = { drawRect(containerColor) }
                        )
                        .pointerInput(open) {
                            if (!open) return@pointerInput
                            // [62v60] COUI mask跟手每行tick松手选手指下行橡皮筋28
                            val density60 = density
                            fun release60() {
                                dragAcc = 0f
                                selected = ((fingerY - 8f) / 40f).toInt().coerceIn(0, 2) // [62v60]
                                hlJob = scope.launch {
                                    Animatable(hlPos).animateTo(selected * 40f, spring(dampingRatio = 0.5f, stiffness = 300f)) { hlPos = value }
                                }
                                scope.launch {
                                    Animatable(stretch).animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 300f)) { stretch = value }
                                }
                            }
                            detectVerticalDragGestures(
                                onDragStart = { offset ->
                                    hlJob?.cancel()
                                    dragAcc = 0f
                                    dragBase = selected
                                    hlPos = selected * 40f
                                    fingerY = offset.y / density60
                                },
                                onDragEnd = { release60() },
                                onDragCancel = { release60() },
                            ) { change, amount ->
                                change.consume()
                                dragAcc += amount
                                fingerY += amount / density60
                                val raw = dragBase * 40f + dragAcc / density60 // [62v60] 1:1跟手
                                hlPos = raw.coerceIn(0f, 80f)
                                val over = if (raw < 0f) -raw else if (raw > 80f) raw - 80f else 0f
                                stretch = (over * 0.35f).coerceAtMost(28f) // [62v60]
                                val next = ((fingerY - 8f) / 40f).toInt().coerceIn(0, 2)
                                if (next != selected) {
                                    selected = next
                                    haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove) // [62v60] 每行tick
                                }
                            }
                        }
                ) {
                    Box(
                        modifier = Modifier.align(Alignment.TopCenter)
                            .offset(y = (hlY + 8f).dp) // [62v60] mask行高40上padding8
                            .size(width = 80.dp, height = 40.dp)
                            .clip(RoundedCornerShape(20.dp))
                            .background(accent.copy(alpha = 0.18f))
                    )
                    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.padding(vertical = 8.dp)) { // [62v60]
                        labels.forEachIndexed { i, label ->
                            val itemScale by animateFloatAsState(
                                targetValue = if (i == selected) 1.18f else 1f,
                                animationSpec = spring(dampingRatio = 0.5f, stiffness = 300f),
                                label = "interestScale",
                            )
                            Box(
                                modifier = Modifier.size(width = 96.dp, height = 40.dp) // [62v60] 行高40
                                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                                        selected = i
                                        hlPos = i * 40f // [62v60]
                                        close60()
                                        actions[i]()
                                    },
                                contentAlignment = Alignment.Center,
                            ) {
                                Text(
                                    label,
                                    fontSize = 15.sp, // [62v60] 标题15sp
                                    color = if (i == selected) accent else onSurface,
                                    fontWeight = if (i == selected) FontWeight.Bold else FontWeight.Normal,
                                    modifier = Modifier.graphicsLayer { scaleX = itemScale; scaleY = itemScale },
                                )
                            }
                        }
                    }
                }
            }
            Box(
                modifier = Modifier.align(Alignment.BottomCenter).size(56.dp) // [62v60] 钮居中左移20与卡同中轴正圆完整
                    .drawBackdrop(
                        backdrop = backdrop,
                        shape = { CircleShape }, // [62v60] 正圆完整桥只接圆顶不盖圆面
                        effects = {
                            if (config.navbarEnabled) {
                                colorControls(
                                    brightness = config.contentBrightness,
                                    contrast = config.contentContrast,
                                    saturation = config.contentSaturation,
                                )
                                blur(config.blurDp.dp.toPx())
                            }
                        },
                        highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                        shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                        onDrawSurface = { drawRect(containerColor) }
                    )
                    .semantics { contentDescription = "兴趣"; role = Role.Button }
                    .graphicsLayer { scaleX = btnScale; scaleY = btnScale } // [62v60] 按压缩0.85
                    .clickable(interactionSource = btnInteraction, indication = null) { toggle60() },
                contentAlignment = Alignment.Center,
            ) {
                Text("兴趣", color = if (open) accent else onSurface, fontSize = 15.sp) // [62v60]
            }
        }
    }
}
"""
if "// [62v59] SDF真融合" not in n60: die60("v59尾段锚点缺失")
start60=n60.index("// [62v59] SDF真融合")
n60=n60[:start60]+tail60
n60=n60.replace("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59]",
                "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60]",1)
for need60 in ("Alignment.BottomCenter).size(56.dp)","height(207.dp)","0.10f + 0.05f * q","delay(40)","42.0*d","offset(y = 132.dp)"):
    if need60 not in n60: die60("产物缺失 "+need60)
if "InterestSdfShape" in n60 or "height(198.dp)" in n60: die60("v59旧形未删净")
if n60.count("{")!=n60.count("}") or n60.count("(")!=n60.count(")"): die60("括号不平衡 InterestNav")
if any(l.lstrip().startswith("#") for l in n60.splitlines()): die60("Kotlin产物#行 InterestNav")
if any(l.startswith(":") for l in n60.splitlines()): die60("Kotlin产物冒号行 InterestNav")
MAIN60.write_text(s60,encoding="utf-8",newline="\n")
NAV60.write_text(n60,encoding="utf-8",newline="\n")
print("[62v60] OK")
PY62V60

# === 62 v61 卡从兴趣圆分离液颈拉细断开 [62v61] ===
python3 << 'PY62V61'
import pathlib, sys
def die61(m): print("[62v61] "+m, file=sys.stderr); sys.exit(1)
NAV61=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not NAV61.exists(): die61("缺失 "+str(NAV61))
n61=NAV61.read_text(encoding="utf-8")
if "[62v61]" in n61 and "sepProgress" in n61:
    print("[62v61] 已应用，跳过"); sys.exit(0)
if "[62v61]" in n61: die61("部分命中，拒绝写入")
if "[62v60]" not in n61: die61("前置62v60未应用")
tail61 = """// [62v61] 分离过程:卡先与钮56同形重叠(缩放0.583x0.412圆角48),拉长升起仍与钮连体,
// 卡底过圆顶后液颈拉长变细(颈宽先粗后细),p=0.9颈断开,终态间隙15卡独立到位;
// 收起反向:颈重连变粗把卡吸回圆内;单进度弹簧阻尼0.45,中途反向从当前进度续跑不跳变;
// 钮居中与卡同中轴,卡底终态高出胶囊顶15dp,胶囊右留白120卡左缘离胶囊8dp;
// COUI行高40padding8标题15sp,mask跟手每行tick松手选手指下行,橡皮筋28按压缩0.85选中放大1.18保持
// [62v61] AGSL:sdRoundBox(卡)+sdCircle(钮) smooth-min,k随颈变细42->10,断开前淡出
private const val InterestSdfAgsl = \"\"\"
uniform float2 size; uniform float progress; uniform float density;
layout(color) uniform half4 tint; layout(color) uniform half4 rim;
float sdBox(float2 q, float2 b, float r){ float2 d=abs(q)-b+r; return length(max(d,0.0))+min(max(d.x,d.y),0.0)-r; }
float smin(float a,float b,float k){ float h=clamp(0.5+0.5*(b-a)/k,0.0,1.0); return mix(b,a,h)-k*h*(1.0-h); }
half4 main(float2 coord){
  float d=density; float w=size.x; float h=size.y;
  float cardH=136.0*d; float r=28.0*d;
  float2 cardC=float2(w*0.5, 4.0*d-cardH*0.5);
  float dc=sdBox(coord-cardC, float2(w*0.5,cardH*0.5), 24.0*d);
  float db=length(coord-float2(w*0.5,h-4.0*d+r))-r; // 颈盒底埋圆顶4,钮心同中轴
  float dist=smin(dc,db,(10.0+32.0*progress)*d);
  float inside=smoothstep(1.5*d,-1.5*d,dist);
  float edge=smoothstep(3.0*d,0.0,abs(dist));
  float refr=smoothstep(14.0*d,0.0,abs(dist+7.0*d))*0.18;
  half4 col=tint*inside + rim*(edge*0.55+refr);
  float fade=clamp(progress*6.0,0.0,1.0); return col*fade;
}
\"\"\"
// [62v61] 液颈轮廓:q=1粗颈连体,q->0腰先捏细到0断开,顶埋卡底底埋圆顶,绘制在卡钮之下
private class InterestBridgeShape(private val p: Float) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val w = size.width; val h = size.height; val cx = w / 2f
        val q = p.coerceIn(0f, 1f)
        val topHalf = w * 0.30f * (0.35f + 0.65f * q) // 顶埋卡底,随分离收窄
        val waistHalf = w * 0.15f * q * q * (3f - 2f * q) // 腰先捏细,q=0断开
        val botHalf = w * 0.20f * (0.35f + 0.65f * q) // 底埋圆顶,随分离收窄
        val path = Path().apply {
            moveTo(cx - topHalf, 0f); lineTo(cx + topHalf, 0f)
            cubicTo(cx + topHalf, h * 0.45f, cx + waistHalf, h * 0.35f, cx + waistHalf, h * 0.58f)
            cubicTo(cx + waistHalf, h * 0.82f, cx + botHalf, h * 0.78f, cx + botHalf, h)
            lineTo(cx - botHalf, h)
            cubicTo(cx - botHalf, h * 0.78f, cx - waistHalf, h * 0.82f, cx - waistHalf, h * 0.58f)
            cubicTo(cx - waistHalf, h * 0.35f, cx - topHalf, h * 0.45f, cx - topHalf, 0f)
            close()
        }
        return Outline.Generic(path)
    }
}
private fun seg61(p: Float, a: Float, b: Float): Float = if (b <= a) 0f else ((p - a) / (b - a)).coerceIn(0f, 1f) // [62v61] 分段进度
@Composable
fun InterestNav(
    backdrop: Backdrop,
    config: LiquidGlassConfig,
    modifier: Modifier = Modifier,
    onDrama: () -> Unit,
    onMusic: () -> Unit,
    onLive: () -> Unit,
) {
    var open by remember { mutableStateOf(false) }
    var selected by remember { mutableIntStateOf(0) }
    var dragAcc by remember { mutableFloatStateOf(0f) }
    var dragBase by remember { mutableIntStateOf(0) } // [62v61] 拖动起点项
    var hlPos by remember { mutableFloatStateOf(0f) } // [62v61] mask连续位置dp
    var hlJob by remember { mutableStateOf<kotlinx.coroutines.Job?>(null) } // [62v61]
    var stretch by remember { mutableFloatStateOf(0f) } // [62v61] 橡皮筋最多28
    var fingerY by remember { mutableFloatStateOf(0f) } // [62v61] 手指y dp(卡内坐标)
    val btnInteraction = remember { MutableInteractionSource() } // [62v61]
    val btnPressed by btnInteraction.collectIsPressedAsState() // [62v61]
    val btnScale by animateFloatAsState(if (btnPressed) 0.85f else 1f, spring(dampingRatio = 0.5f, stiffness = 300f), label = "interestPress") // [62v61] 按压缩0.85
    val sepProgress = remember { Animatable(0f) } // [62v61] 分离单进度:0同形重叠,0.45颈拉长,0.9断开,1到位
    val scope = rememberCoroutineScope()
    val haptic = LocalHapticFeedback.current
    val containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(
        alpha = if (config.navbarEnabled) 0.4f * config.containerAlphaScale else 1f
    )
    val accent = MaterialTheme.colorScheme.primary
    val onSurface = MaterialTheme.colorScheme.onSurface
    val labels = listOf("短剧", "音乐", "直播")
    val actions = listOf(onDrama, onMusic, onLive)
    val p = sepProgress.value // [62v61]
    val neckQ = 1f - seg61(p, 0.45f, 0.9f) // [62v61] 颈宽因子:粗->细->0断开
    val neckAlpha = (neckQ / 0.15f).coerceIn(0f, 1f) // [62v61] 捏断前淡出不生硬
    val sdf61 = Build.VERSION.SDK_INT >= 33 && isRuntimeShaderSupported() && config.navbarEnabled // [62v61] 安卓13+真融合,12以下降级分离
    val sdfShader = remember { try { if (Build.VERSION.SDK_INT >= 33 && isRuntimeShaderSupported()) RuntimeShader(InterestSdfAgsl) else null } catch (e: Throwable) { null } } // [62v61] shader编译失败降级分离版,不闪退
    val itemAlpha = seg61(p, 0.5f, 0.9f) // [62v61] 分离后段三项才淡入,blob期不露字
    // [62v61] 卡底轨迹:207同形重叠->151过圆顶连体升起->138颈拉长断开->136到位间隙15
    val cardBottomY = when {
        p < 0.45f -> 207f - 56f * seg61(p, 0f, 0.45f)
        p < 0.9f -> 151f - 13f * seg61(p, 0.45f, 0.9f)
        else -> 138f - 2f * ((p - 0.9f) / 0.1f) // 过冲p>1上弹回落
    }
    val cardShiftY = cardBottomY - 136f // [62v61]
    // [62v61] 同形缩放:0.583x0.412圆角48即56圆,先拉长后变宽,颈拉期微拉伸收窄
    val cardScaleY = 0.412f + 0.588f * seg61(p, 0f, 0.45f) +
        0.06f * seg61(p, 0.45f, 0.7f) - 0.06f * seg61(p, 0.7f, 0.95f)
    val cardScaleX = 0.583f + 0.417f * seg61(p, 0.1f, 0.6f) -
        0.04f * seg61(p, 0.45f, 0.7f) + 0.04f * seg61(p, 0.7f, 0.95f)
    val cardRadius = 48f - 24f * seg61(p, 0f, 0.6f) // [62v61] 圆->卡圆角24
    fun toggle61() {
        open = !open
        // [62v61] 单弹簧阻尼0.45:展开分离断开,收起颈重连吸回,中途反向续跑
        scope.launch { sepProgress.animateTo(if (open) 1f else 0f, spring(dampingRatio = 0.45f, stiffness = 260f)) }
    }
    fun close61() {
        if (!open) return
        open = false
        scope.launch { sepProgress.animateTo(0f, spring(dampingRatio = 0.45f, stiffness = 300f)) } // [62v61] 吸回稍快
    }
    Box(
        modifier = modifier.then(
            if (open) Modifier.fillMaxSize().clickable(
                interactionSource = remember { MutableInteractionSource() }, indication = null
            ) { close61() } else Modifier // [62v61] 点卡外收起
        )
    ) {
        Box(
            modifier = Modifier.align(Alignment.BottomEnd)
                .width(96.dp) // [62v61] 卡宽96钮居中同中轴右侧留20
                .height(207.dp) // [62v61] 卡136+桥15+钮56卡底高出胶囊顶15
        ) {
            if (cardBottomY < 151f && neckQ > 0.03f) { // [62v61] 颈绘在卡钮之下,断开后不组合
                Box(
                    modifier = Modifier.align(Alignment.TopCenter)
                        .offset(y = (cardBottomY - 4f).dp) // [62v61] 颈顶埋入卡底4dp
                        .width(96.dp)
                        .height((159f - cardBottomY).dp) // [62v61] 颈随分离拉长,底埋圆顶4dp
                        .graphicsLayer { alpha = neckAlpha } // [62v61] 捏断淡出
                        .drawBackdrop(
                            backdrop = backdrop,
                            shape = { InterestBridgeShape(neckQ) }, // [62v61] 颈宽先粗后细到0
                            effects = { colorControls(brightness=config.contentBrightness, contrast=config.contentContrast, saturation=config.contentSaturation); blur(config.blurDp.dp.toPx()) },
                            highlight = { Highlight.Default },
                            shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                            onDrawSurface = { drawRect(containerColor) }
                        )
                        .then(if (sdf61 && sdfShader != null) Modifier.drawBehind { // [62v61] AGSL k随颈收缩
                          try {
                            sdfShader.apply {
                                setFloatUniform("size", size.width, size.height)
                                setFloatUniform("progress", neckQ.coerceIn(0f,1f))
                                setFloatUniform("density", density)
                                setColorUniform("tint", containerColor)
                                setColorUniform("rim", Color.White.copy(alpha=0.35f))
                            }
                            drawRect(ShaderBrush(sdfShader.asComposeShader()))
                          } catch (e: Throwable) { }
                        } else Modifier)
                )
            }
            if (p > 0.02f) { // [62v61] blob期即组合与钮重叠
                val hlY = hlPos // [62v61] mask手指实时驱动
                Box(
                    modifier = Modifier.align(Alignment.TopCenter) // [62v61] 卡钮同中轴
                        .offset(y = cardShiftY.dp) // [62v61] 卡底轨迹分离,终态间隙15断开
                        .width((96f - stretch * 0.25f).dp) // [62v61] 橡皮筋收窄
                        .height((136f + stretch).dp) // [62v61] 行40x3+padding8x2
                        .graphicsLayer {
                            transformOrigin = TransformOrigin(0.5f, 1f) // [62v61] 锚卡底拉伸
                            scaleX = cardScaleX
                            scaleY = cardScaleY
                        } // [62v61] 卡面不淡入,blob实体分离
                        .drawBackdrop(
                            backdrop = backdrop,
                            shape = { RoundedCornerShape(topStart = cardRadius.dp, topEnd = cardRadius.dp, bottomStart = (cardRadius + 4f * seg61(p, 0f, 0.6f)).dp, bottomEnd = (cardRadius + 4f * seg61(p, 0f, 0.6f)).dp) }, // [62v61] 圆角48->24/28
                            effects = {
                                if (config.navbarEnabled) {
                                    colorControls(
                                        brightness = config.contentBrightness,
                                        contrast = config.contentContrast,
                                        saturation = config.contentSaturation,
                                    )
                                    blur(config.blurDp.dp.toPx())
                                }
                            },
                            highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                            shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                            onDrawSurface = { drawRect(containerColor) }
                        )
                        .pointerInput(open) {
                            if (!open || sepProgress.value < 0.85f) return@pointerInput // [62v61] 分离到位才可拖
                            // [62v61] COUI mask跟手每行tick松手选手指下行橡皮筋28
                            val density61 = density
                            fun release61() {
                                dragAcc = 0f
                                selected = ((fingerY - 8f) / 40f).toInt().coerceIn(0, 2) // [62v61]
                                hlJob = scope.launch {
                                    Animatable(hlPos).animateTo(selected * 40f, spring(dampingRatio = 0.5f, stiffness = 300f)) { hlPos = value }
                                }
                                scope.launch {
                                    Animatable(stretch).animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 300f)) { stretch = value }
                                }
                            }
                            detectVerticalDragGestures(
                                onDragStart = { offset ->
                                    hlJob?.cancel()
                                    dragAcc = 0f
                                    dragBase = selected
                                    hlPos = selected * 40f
                                    fingerY = offset.y / density61
                                },
                                onDragEnd = { release61() },
                                onDragCancel = { release61() },
                            ) { change, amount ->
                                change.consume()
                                dragAcc += amount
                                fingerY += amount / density61
                                val raw = dragBase * 40f + dragAcc / density61 // [62v61] 1:1跟手
                                hlPos = raw.coerceIn(0f, 80f)
                                val over = if (raw < 0f) -raw else if (raw > 80f) raw - 80f else 0f
                                stretch = (over * 0.35f).coerceAtMost(28f) // [62v61]
                                val next = ((fingerY - 8f) / 40f).toInt().coerceIn(0, 2)
                                if (next != selected) {
                                    selected = next
                                    haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove) // [62v61] 每行tick
                                }
                            }
                        }
                ) {
                  Box(Modifier.fillMaxSize().graphicsLayer { alpha = itemAlpha }) { // [62v61] 三项后段淡入
                    Box(
                        modifier = Modifier.align(Alignment.TopCenter)
                            .offset(y = (hlY + 8f).dp) // [62v61] mask行高40上padding8
                            .size(width = 80.dp, height = 40.dp)
                            .clip(RoundedCornerShape(20.dp))
                            .background(accent.copy(alpha = 0.18f))
                    )
                    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.padding(vertical = 8.dp)) { // [62v61]
                        labels.forEachIndexed { i, label ->
                            val itemScale by animateFloatAsState(
                                targetValue = if (i == selected) 1.18f else 1f,
                                animationSpec = spring(dampingRatio = 0.5f, stiffness = 300f),
                                label = "interestScale",
                            )
                            Box(
                                modifier = Modifier.size(width = 96.dp, height = 40.dp) // [62v61] 行高40
                                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null, enabled = p > 0.85f) { // [62v61] 到位才可点
                                        selected = i
                                        hlPos = i * 40f // [62v61]
                                        close61()
                                        actions[i]()
                                    },
                                contentAlignment = Alignment.Center,
                            ) {
                                Text(
                                    label,
                                    fontSize = 15.sp, // [62v61] 标题15sp
                                    color = if (i == selected) accent else onSurface,
                                    fontWeight = if (i == selected) FontWeight.Bold else FontWeight.Normal,
                                    modifier = Modifier.graphicsLayer { scaleX = itemScale; scaleY = itemScale },
                                )
                            }
                        }
                    }
                  }
                }
            }
            Box(
                modifier = Modifier.align(Alignment.BottomCenter).size(56.dp) // [62v61] 钮居中左移20与卡同中轴正圆完整
                    .drawBackdrop(
                        backdrop = backdrop,
                        shape = { CircleShape }, // [62v61] 正圆完整桥只接圆顶不盖圆面
                        effects = {
                            if (config.navbarEnabled) {
                                colorControls(
                                    brightness = config.contentBrightness,
                                    contrast = config.contentContrast,
                                    saturation = config.contentSaturation,
                                )
                                blur(config.blurDp.dp.toPx())
                            }
                        },
                        highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                        shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },
                        onDrawSurface = { drawRect(containerColor) }
                    )
                    .semantics { contentDescription = "兴趣"; role = Role.Button }
                    .graphicsLayer { scaleX = btnScale; scaleY = btnScale } // [62v61] 按压缩0.85
                    .clickable(interactionSource = btnInteraction, indication = null) { toggle61() },
                contentAlignment = Alignment.Center,
            ) {
                Text("兴趣", color = if (open) accent else onSurface, fontSize = 15.sp) // [62v61]
            }
        }
    }
}"""
if "// [62v60] 中心对齐水滴" not in n61: die61("v60尾段锚点缺失")
start61=n61.index("// [62v60] 中心对齐水滴")
n61=n61[:start61]+tail61
n61=n61.replace("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60]",
                "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61]",1)
for need61 in ("sepProgress","neckQ","dampingRatio = 0.45f","cardBottomY < 151f","159f - cardBottomY","0.583f","neckAlpha"):
    if need61 not in n61: die61("产物缺失 "+need61)
if "bridgeProgress" in n61 or "cardProgress" in n61 or "delay(40)" in n61: die61("v60双进度未删净")
if n61.count("{")!=n61.count("}") or n61.count("(")!=n61.count(")"): die61("括号不平衡 InterestNav")
if any(l.lstrip().startswith("#") for l in n61.splitlines()): die61("Kotlin产物#行 InterestNav")
if any(l.startswith(":") for l in n61.splitlines()): die61("Kotlin产物冒号行 InterestNav")
NAV61.write_text(n61,encoding="utf-8",newline="\n")
print("[62v61] OK")
PY62V61

# === 62 v62 分离放慢+兴趣圆玻璃质感 [62v62] ===
python3 << 'PY62V62'
import pathlib, sys
def die62(m): print("[62v62] "+m, file=sys.stderr); sys.exit(1)
NAV62=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not NAV62.exists(): die62("缺失 "+str(NAV62))
n62=NAV62.read_text(encoding="utf-8")
if "[62v62]" in n62 and "stiffness = 140f" in n62:
    print("[62v62] 已应用，跳过"); sys.exit(0)
if "[62v62]" in n62: die62("部分命中，拒绝写入")
if "[62v61]" not in n62: die62("前置62v61未应用")
pairs62=[
 ("scope.launch { sepProgress.animateTo(if (open) 1f else 0f, spring(dampingRatio = 0.45f, stiffness = 260f)) }",
  "scope.launch { sepProgress.animateTo(if (open) 1f else 0f, spring(dampingRatio = 0.5f, stiffness = 140f)) } // [62v62] 分离放慢看得清过程"),
 ("scope.launch { sepProgress.animateTo(0f, spring(dampingRatio = 0.45f, stiffness = 300f)) } // [62v61] 吸回稍快",
  "scope.launch { sepProgress.animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 160f)) } // [62v61][62v62] 吸回同步放慢"),
 ("val btnScale by animateFloatAsState(if (btnPressed) 0.85f else 1f, spring(dampingRatio = 0.5f, stiffness = 300f), label = \"interestPress\") // [62v61] 按压缩0.85",
  "val btnScale by animateFloatAsState(if (btnPressed) 0.85f else 1f, spring(dampingRatio = 0.45f, stiffness = 200f), label = \"interestPress\") // [62v61][62v62] 按压缩0.85松手回弹"),
 ("import com.kyant.backdrop.shadow.Shadow\n",
  "import com.kyant.backdrop.shadow.Shadow\nimport com.kyant.backdrop.effects.lens // [62v62] 兴趣圆折射CircleShape在lens白名单\nimport com.kyant.backdrop.shadow.InnerShadow // [62v62] 内阴影厚度感\nimport androidx.compose.foundation.border // [62v62] 高光描边\nimport androidx.compose.ui.graphics.Brush // [62v62] 描边渐变\n"),
 ("""                        shape = { CircleShape }, // [62v61] 正圆完整桥只接圆顶不盖圆面
                        effects = {
                            if (config.navbarEnabled) {
                                colorControls(
                                    brightness = config.contentBrightness,
                                    contrast = config.contentContrast,
                                    saturation = config.contentSaturation,
                                )
                                blur(config.blurDp.dp.toPx())
                            }
                        },
                        highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                        shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.2f)) },""",
  """                        shape = { CircleShape }, // [62v61][62v62] 正圆完整+lens折射玻璃质感
                        effects = {
                            if (config.navbarEnabled) {
                                colorControls(
                                    brightness = config.contentBrightness,
                                    contrast = config.contentContrast,
                                    saturation = config.contentSaturation,
                                )
                                blur(config.blurDp.dp.toPx())
                                lens(config.distortionDp.dp.toPx(), config.distortionDp.dp.toPx(), chromaticAberration = config.dispersion) // [62v62] 边缘折射同胶囊
                            }
                        },
                        highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                        shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.28f)) }, // [62v62] 阴影加深立体
                        innerShadow = { InnerShadow(radius = 8.dp, alpha = if (config.navbarEnabled) 0.35f else 0f) },"""),
 (".semantics { contentDescription = \"兴趣\"; role = Role.Button }",
  ".border(1.dp, Brush.verticalGradient(listOf(Color.White.copy(alpha = 0.55f), Color.White.copy(alpha = 0.08f))), CircleShape) // [62v62] 高光描边上亮下暗\n                    .semantics { contentDescription = \"兴趣\"; role = Role.Button }"),
 ("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61]",
  "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62]"),
]
for old62,new62 in pairs62:
    if n62.count(old62)!=1: die62("锚点计数不符(%d!=1): "%n62.count(old62)+old62[:70])
    n62=n62.replace(old62,new62,1)
for need62 in ("stiffness = 140f","lens(config.distortionDp","InnerShadow(radius = 8.dp","Brush.verticalGradient","[62v62]"):
    if need62 not in n62: die62("产物缺失 "+need62)
if "stiffness = 260f" in n62: die62("旧刚度未删净")
if n62.count("{")!=n62.count("}") or n62.count("(")!=n62.count(")"): die62("括号不平衡 InterestNav")
if any(l.lstrip().startswith("#") for l in n62.splitlines()): die62("Kotlin产物#行 InterestNav")
if any(l.startswith(":") for l in n62.splitlines()): die62("Kotlin产物冒号行 InterestNav")
NAV62.write_text(n62,encoding="utf-8",newline="\n")
print("[62v62] OK")
PY62V62

# === 62 v63 Iris MetaballShape适配卡钮分离间隙8 [62v63] ===
python3 << 'PY62V63'
import pathlib, sys
def die63(m): print("[62v63] "+m, file=sys.stderr); sys.exit(1)
NAV63=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not NAV63.exists(): die63("缺失 "+str(NAV63))
n63=NAV63.read_text(encoding="utf-8")
if "[62v63]" in n63 and "InterestMetaballShape" in n63:
    print("[62v63] 已应用，跳过"); sys.exit(0)
if "[62v63]" in n63: die63("部分命中，拒绝写入")
if "[62v62]" not in n63: die63("前置62v62未应用")
tail63 = """// [62v63] 兴趣卡钮分离改 Iris MetaballShape:卡从圆内分离,颈均匀变细撕开,终态间隙8挨近断开;
// 单层背景 drawBackdrop 合并轮廓统一模糊,内容/点击层透明叠上;收起反向颈重连吸回;
// COUI行高40padding8标题15sp,mask跟手每行tick松手选手指下行,橡皮筋28按压缩0.85选中放大1.18保持
// [62v63] 适配自 Iris MetaballShape(Markus-Q/ColorOS-17-Jetpack-Compose iris-core,Apache-2.0):
// 原版横向 pill+circle 的 smooth-union 距离场零线,颈厚 neck=r(1-u*u) 均匀变细,Tear=0.72 撕开尖端回缩;
// 此处转置竖向:上卡圆角矩形+下圆钮同中轴,gap=卡底与圆顶间距,reach=撕开距离8dp;
// 零线提取改逐行二分(竖向对称),无 shader 全安卓版本一致;合并形 GenericShape 无 lens(闪退教训)
@Immutable
private class InterestMetaballShape(
    private val gap: Dp,
    private val reach: Dp = 8.dp,
    private val cardBottom: Dp,
    private val cardW: Dp,
    private val cardH: Dp,
    private val cardRadius: Dp,
    private val sep: Float,
    private val btnScale: Float = 1f,
) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val w = size.width.toDouble()
        val h = size.height.toDouble()
        if (w <= 0.0 || h <= 0.0) return Outline.Rectangle(Rect(0f, 0f, size.width, size.height))
        val btnR: Double = with(density) { 28.dp.toPx() }.toDouble() * btnScale.toDouble() // [62v63] 按压缩圆随背景
        val reachPx: Double = max(with(density) { reach.toPx() }.toDouble(), 1.0)
        val gapPx: Double = with(density) { gap.toPx() }.toDouble().coerceIn(0.0, reachPx)
        val p: Double = gapPx / reachPx // [62v63] 0连体,1撕开到位间隙8
        // [62v63] 颈厚随 gap 均匀变细(Iris 公式),k 由目标颈厚反推,撕开后 k 回缩尖端拉回
        val kTear: Double = max(4.0 * (hypot((reachPx * Tear + 2.0 * btnR) / 2.0, MinNeck) - btnR), 0.0)
        var k: Double = if (p < Tear) {
            val u = p / Tear
            val neck = max(btnR * (1.0 - u * u), MinNeck)
            max(4.0 * (hypot((gapPx + 2.0 * btnR) / 2.0, neck) - btnR), 0.0)
        } else {
            val rest = (1.0 - p) / (1.0 - Tear)
            kTear * rest * rest * 0.98
        }
        // [62v63] 同形重叠期 k 渐入,关闭态是 exact 正圆不膨胀;上限防侧向鼓包
        k = min(k * ((sep - 0.1f) / 0.35f).coerceIn(0f, 1f).toDouble(), with(density) { 36.dp.toPx() }.toDouble())
        val cardCyPx: Double = with(density) { cardBottom.toPx() }.toDouble() - with(density) { cardH.toPx() }.toDouble() / 2.0
        val halfWPx: Double = with(density) { cardW.toPx() }.toDouble() / 2.0
        val halfHPx: Double = with(density) { cardH.toPx() }.toDouble() / 2.0
        val radiusPx: Double = with(density) { cardRadius.toPx() }.toDouble()
        val field = Field(
            cx = w / 2.0, w = w, btnR = btnR, btnCy = h - btnR,
            cardCy = cardCyPx,
            halfW = halfWPx,
            halfH = halfHPx,
            radius = radiusPx,
            k = k,
        )
        // [62v63] 逐行二分找零线右缘(竖向对称镜像左半),空行即撕开分两体
        val path = Path()
        var seg = ArrayList<DoubleArray>()
        fun flush() {
            if (seg.size >= 2) {
                path.moveTo((w / 2.0).toFloat(), seg.first()[0].toFloat())
                for (pt in seg) path.lineTo(pt[1].toFloat(), pt[0].toFloat())
                path.lineTo((w / 2.0).toFloat(), seg.last()[0].toFloat())
                for (i in seg.size - 1 downTo 0) path.lineTo((w - seg[i][1]).toFloat(), seg[i][0].toFloat())
                path.close()
            }
            seg = ArrayList()
        }
        var y = 0.0
        while (y <= h) {
            if (field.value(w / 2.0, y) > 0.0) {
                flush()
            } else {
                var lo = w / 2.0
                var hi = w
                repeat(24) {
                    val m = (lo + hi) / 2.0
                    if (field.value(m, y) <= 0.0) lo = m else hi = m
                }
                seg.add(doubleArrayOf(y, lo))
            }
            y += Step
        }
        flush()
        return Outline.Generic(path)
    }

    override fun equals(other: Any?): Boolean = other is InterestMetaballShape &&
        gap == other.gap && reach == other.reach && cardBottom == other.cardBottom &&
        cardW == other.cardW && cardH == other.cardH && cardRadius == other.cardRadius && sep == other.sep && btnScale == other.btnScale

    override fun hashCode(): Int {
        var r = gap.hashCode()
        r = 31 * r + reach.hashCode(); r = 31 * r + cardBottom.hashCode()
        r = 31 * r + cardW.hashCode(); r = 31 * r + cardH.hashCode()
        r = 31 * r + cardRadius.hashCode(); r = 31 * r + sep.hashCode(); r = 31 * r + btnScale.hashCode()
        return r
    }

    // [62v63] 距离场:卡圆角矩形与圆钮 polynomial smooth-min(Iris Field 适配),侧向截断防鼓出容器
    private class Field(
        val cx: Double, val w: Double, val btnR: Double, val btnCy: Double,
        val cardCy: Double, val halfW: Double, val halfH: Double, val radius: Double, val k: Double,
    ) {
        fun value(x: Double, y: Double): Double {
            val r = min(radius, min(halfW, halfH))
            val qx = abs(x - cx) - halfW + r
            val qy = abs(y - cardCy) - halfH + r
            val a = hypot(max(qx, 0.0), max(qy, 0.0)) + min(max(qx, qy), 0.0) - r
            val b = hypot(x - cx, y - btnCy) - btnR
            val blended = if (k < 0.01) {
                min(a, b)
            } else {
                val hh = max(k - abs(a - b), 0.0) / k
                min(a, b) - hh * hh * k / 4.0
            }
            return max(blended, abs(x - cx) - w / 2.0)
        }
    }

    private companion object {
        const val Step = 1.5 // [62v63] 零线步长 px,同 Iris
        const val Tear = 0.72 // [62v63] 撕开点占 reach 比例,同 Iris
        const val MinNeck = 2.0 // [62v63] 最细颈 px,同 Iris
    }
}
private fun seg63(p: Float, a: Float, b: Float): Float = if (b <= a) 0f else ((p - a) / (b - a)).coerceIn(0f, 1f) // [62v63] 分段进度
@Composable
fun InterestNav(
    backdrop: Backdrop,
    config: LiquidGlassConfig,
    modifier: Modifier = Modifier,
    onDrama: () -> Unit,
    onMusic: () -> Unit,
    onLive: () -> Unit,
) {
    var open by remember { mutableStateOf(false) }
    var selected by remember { mutableIntStateOf(0) }
    var dragAcc by remember { mutableFloatStateOf(0f) }
    var dragBase by remember { mutableIntStateOf(0) } // [62v63] 拖动起点项
    var hlPos by remember { mutableFloatStateOf(0f) } // [62v63] mask连续位置dp
    var hlJob by remember { mutableStateOf<kotlinx.coroutines.Job?>(null) } // [62v63]
    var stretch by remember { mutableFloatStateOf(0f) } // [62v63] 橡皮筋最多28
    var fingerY by remember { mutableFloatStateOf(0f) } // [62v63] 手指y dp(卡内坐标)
    val btnInteraction = remember { MutableInteractionSource() } // [62v63]
    val btnPressed by btnInteraction.collectIsPressedAsState() // [62v63]
    val btnScale by animateFloatAsState(if (btnPressed) 0.85f else 1f, spring(dampingRatio = 0.45f, stiffness = 200f), label = "interestPress") // [62v63] 按压缩0.85松手回弹
    val sepProgress = remember { Animatable(0f) } // [62v63] 分离单进度:0同形重叠,颈变细撕开,1到位间隙8
    val scope = rememberCoroutineScope()
    val haptic = LocalHapticFeedback.current
    val containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(
        alpha = if (config.navbarEnabled) 0.4f * config.containerAlphaScale else 1f
    )
    val accent = MaterialTheme.colorScheme.primary
    val onSurface = MaterialTheme.colorScheme.onSurface
    val labels = listOf("短剧", "音乐", "直播")
    val actions = listOf(onDrama, onMusic, onLive)
    val p = sepProgress.value // [62v63]
    val itemAlpha = seg63(p, 0.5f, 0.9f) // [62v63] 分离后段三项才淡入,blob期不露字
    // [62v63] 卡底轨迹:200同形重叠->144过圆顶连体升起->137颈撕开->136到位间隙8挨近
    val cardBottomY = when {
        p < 0.45f -> 200f - 56f * seg63(p, 0f, 0.45f)
        p < 0.9f -> 144f - 7f * seg63(p, 0.45f, 0.9f)
        else -> 137f - 1f * ((p - 0.9f) / 0.1f) // 过冲p>1上弹回落
    }
    val cardShiftY = cardBottomY - 136f // [62v63]
    val gap63 = (144f - cardBottomY).coerceIn(0f, 8f) // [62v63] 卡底与圆顶间距,终态8
    // [62v63] 同形缩放:0.583x0.412圆角48即56圆,先拉长后变宽,颈拉期微拉伸收窄
    val cardScaleY = 0.412f + 0.588f * seg63(p, 0f, 0.45f) +
        0.06f * seg63(p, 0.45f, 0.7f) - 0.06f * seg63(p, 0.7f, 0.95f)
    val cardScaleX = 0.583f + 0.417f * seg63(p, 0.1f, 0.6f) -
        0.04f * seg63(p, 0.45f, 0.7f) + 0.04f * seg63(p, 0.7f, 0.95f)
    val cardRadius = 48f - 24f * seg63(p, 0f, 0.6f) // [62v63] 圆->卡圆角24
    fun toggle63() {
        open = !open
        // [62v63] 单弹簧放慢看得清分离,收起颈重连吸回,中途反向续跑
        scope.launch { sepProgress.animateTo(if (open) 1f else 0f, spring(dampingRatio = 0.5f, stiffness = 140f)) }
    }
    fun close63() {
        if (!open) return
        open = false
        scope.launch { sepProgress.animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 160f)) } // [62v63] 吸回同步放慢
    }
    Box(
        modifier = modifier.then(
            if (open) Modifier.fillMaxSize().clickable(
                interactionSource = remember { MutableInteractionSource() }, indication = null
            ) { close63() } else Modifier // [62v63] 点卡外收起
        )
    ) {
        Box(
            modifier = Modifier.align(Alignment.BottomEnd)
                .width(96.dp) // [62v63] 卡宽96钮居中同中轴右侧留20
                .height(200.dp) // [62v63] 卡136+间隙8+钮56卡底高出胶囊顶8挨近
        ) {
            // [62v63] 单层合并轮廓背景:MetaballShape(gap,reach)颈变细撕开,统一模糊同导航栏token
            Box(
                modifier = Modifier.fillMaxSize()
                    .drawBackdrop(
                        backdrop = backdrop,
                        shape = {
                            InterestMetaballShape(
                                gap = gap63.dp,
                                reach = 8.dp,
                                cardBottom = (cardBottomY + stretch).dp,
                                cardW = ((96f - stretch * 0.25f) * cardScaleX).dp,
                                cardH = ((136f + stretch) * cardScaleY).dp,
                                cardRadius = cardRadius.dp,
                                sep = p.coerceIn(0f, 1f),
                                btnScale = btnScale,
                            )
                        },
                        effects = {
                            if (config.navbarEnabled) {
                                colorControls(
                                    brightness = config.contentBrightness,
                                    contrast = config.contentContrast,
                                    saturation = config.contentSaturation,
                                )
                                blur(config.blurDp.dp.toPx())
                            }
                        },
                        highlight = { Highlight.Default.copy(alpha = if (config.navbarEnabled) 1f else 0f) },
                        shadow = { Shadow.Default.copy(color = Color.Black.copy(alpha = 0.28f)) },
                        onDrawSurface = { drawRect(containerColor) }
                    )
            )
            if (p > 0.02f) { // [62v63] blob期即组合与钮重叠,内容层透明
                val hlY = hlPos // [62v63] mask手指实时驱动
                Box(
                    modifier = Modifier.align(Alignment.TopCenter) // [62v63] 卡钮同中轴
                        .offset(y = cardShiftY.dp) // [62v63] 卡底轨迹分离,终态间隙8断开
                        .width((96f - stretch * 0.25f).dp) // [62v63] 橡皮筋收窄
                        .height((136f + stretch).dp) // [62v63] 行40x3+padding8x2
                        .graphicsLayer {
                            transformOrigin = TransformOrigin(0.5f, 1f) // [62v63] 锚卡底拉伸
                            scaleX = cardScaleX
                            scaleY = cardScaleY
                        }
                        .pointerInput(open) {
                            if (!open || sepProgress.value < 0.85f) return@pointerInput // [62v63] 分离到位才可拖
                            val density63 = density
                            fun release63() {
                                dragAcc = 0f
                                selected = ((fingerY - 8f) / 40f).toInt().coerceIn(0, 2) // [62v63]
                                hlJob = scope.launch {
                                    Animatable(hlPos).animateTo(selected * 40f, spring(dampingRatio = 0.5f, stiffness = 300f)) { hlPos = value }
                                }
                                scope.launch {
                                    Animatable(stretch).animateTo(0f, spring(dampingRatio = 0.5f, stiffness = 300f)) { stretch = value }
                                }
                            }
                            detectVerticalDragGestures(
                                onDragStart = { offset ->
                                    hlJob?.cancel()
                                    dragAcc = 0f
                                    dragBase = selected
                                    hlPos = selected * 40f
                                    fingerY = offset.y / density63
                                },
                                onDragEnd = { release63() },
                                onDragCancel = { release63() },
                            ) { change, amount ->
                                change.consume()
                                dragAcc += amount
                                fingerY += amount / density63
                                val raw = dragBase * 40f + dragAcc / density63 // [62v63] 1:1跟手
                                hlPos = raw.coerceIn(0f, 80f)
                                val over = if (raw < 0f) -raw else if (raw > 80f) raw - 80f else 0f
                                stretch = (over * 0.35f).coerceAtMost(28f) // [62v63]
                                val next = ((fingerY - 8f) / 40f).toInt().coerceIn(0, 2)
                                if (next != selected) {
                                    selected = next
                                    haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove) // [62v63] 每行tick
                                }
                            }
                        }
                ) {
                  Box(Modifier.fillMaxSize().graphicsLayer { alpha = itemAlpha }) { // [62v63] 三项后段淡入
                    Box(
                        modifier = Modifier.align(Alignment.TopCenter)
                            .offset(y = (hlY + 8f).dp) // [62v63] mask行高40上padding8
                            .size(width = 80.dp, height = 40.dp)
                            .clip(RoundedCornerShape(20.dp))
                            .background(accent.copy(alpha = 0.18f))
                    )
                    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.padding(vertical = 8.dp)) { // [62v63]
                        labels.forEachIndexed { i, label ->
                            val itemScale by animateFloatAsState(
                                targetValue = if (i == selected) 1.18f else 1f,
                                animationSpec = spring(dampingRatio = 0.5f, stiffness = 300f),
                                label = "interestScale",
                            )
                            Box(
                                modifier = Modifier.size(width = 96.dp, height = 40.dp) // [62v63] 行高40
                                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null, enabled = p > 0.85f) { // [62v63] 到位才可点
                                        selected = i
                                        hlPos = i * 40f // [62v63]
                                        close63()
                                        actions[i]()
                                    },
                                contentAlignment = Alignment.Center,
                            ) {
                                Text(
                                    label,
                                    fontSize = 15.sp, // [62v63] 标题15sp
                                    color = if (i == selected) accent else onSurface,
                                    fontWeight = if (i == selected) FontWeight.Bold else FontWeight.Normal,
                                    modifier = Modifier.graphicsLayer { scaleX = itemScale; scaleY = itemScale },
                                )
                            }
                        }
                    }
                  }
                }
            }
            Box(
                modifier = Modifier.align(Alignment.BottomCenter).size(56.dp) // [62v63] 钮居中与卡同中轴,点击层透明
                    .border(1.dp, Brush.verticalGradient(listOf(Color.White.copy(alpha = 0.55f * (1f - seg63(p, 0f, 0.5f))), Color.White.copy(alpha = 0.08f * (1f - seg63(p, 0f, 0.5f))))), CircleShape) // [62v63] 高光描边分离后淡出不留缝
                    .semantics { contentDescription = "兴趣"; role = Role.Button }
                    .graphicsLayer { scaleX = btnScale; scaleY = btnScale } // [62v63] 按压缩0.85
                    .clickable(interactionSource = btnInteraction, indication = null) { toggle63() },
                contentAlignment = Alignment.Center,
            ) {
                Text("兴趣", color = if (open) accent else onSurface, fontSize = 15.sp) // [62v63]
            }
        }
    }
}"""
if "// [62v61] 分离过程" not in n63: die63("v61尾段锚点缺失")
start63=n63.index("// [62v61] 分离过程")
n63=n63[:start63]+tail63
pairs63=[
 ("import androidx.compose.ui.unit.Density",
  "import androidx.compose.ui.unit.Density\nimport androidx.compose.ui.unit.Dp // [62v63] MetaballShape参数"),
 ("import androidx.compose.runtime.Composable",
  "import androidx.compose.runtime.Immutable // [62v63] MetaballShape\nimport androidx.compose.runtime.Composable"),
 ("import androidx.compose.ui.geometry.Size",
  "import androidx.compose.ui.geometry.Rect // [62v63]\nimport androidx.compose.ui.geometry.Size"),
 ("import kotlin.math.roundToInt",
  "import kotlin.math.abs // [62v63] MetaballShape距离场\nimport kotlin.math.hypot // [62v63]\nimport kotlin.math.max // [62v63]\nimport kotlin.math.min // [62v63]\nimport kotlin.math.roundToInt"),
 ("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62]",
  "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63]"),
]
for old63,new63 in pairs63:
    if n63.count(old63)!=1: die63("锚点计数不符(%d!=1): "%n63.count(old63)+old63[:70])
    n63=n63.replace(old63,new63,1)
for need63 in ("InterestMetaballShape","gap = gap63.dp","reach = 8.dp","Apache-2.0","Tear = 0.72","height(200.dp)","import androidx.compose.ui.unit.Dp // [62v63]","val gapPx: Double","val cardCyPx: Double"):
    if need63 not in n63: die63("产物缺失 "+need63)
if "InterestBridgeShape" in n63 or "InterestSdfAgsl" in n63 or "sdfShader" in n63 or "lens(config" in n63: die63("旧颈/shader/lens未删净")
if n63.count("drawBackdrop(")!=1: die63("drawBackdrop计数不符(%d!=1)"%n63.count("drawBackdrop("))
if n63.count("{")!=n63.count("}") or n63.count("(")!=n63.count(")"): die63("括号不平衡 InterestNav")
if any(l.lstrip().startswith("#") for l in n63.splitlines()): die63("Kotlin产物#行 InterestNav")
if any(l.startswith(":") for l in n63.splitlines()): die63("Kotlin产物冒号行 InterestNav")
NAV63.write_text(n63,encoding="utf-8",newline="\n")
print("[62v63] OK")
PY62V63

# === 62 v64 修拖影:形状draw/layer阶段实时读sepProgress背景内容同帧 [62v64] ===
python3 << 'PY62V64'
import pathlib, sys
def die64(m): print("[62v64] "+m, file=sys.stderr); sys.exit(1)
NAV64=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not NAV64.exists(): die64("缺失 "+str(NAV64))
n64=NAV64.read_text(encoding="utf-8")
if "[62v64]" in n64 and "metaball64" in n64:
    print("[62v64] 已应用，跳过"); sys.exit(0)
if "[62v64]" in n64: die64("部分命中，拒绝写入")
if "[62v63]" not in n64: die64("前置62v63未应用")
pairs64=[
 ("""    Box(
        modifier = modifier.then(""",
  """    fun metaball64(): InterestMetaballShape { // [62v64] draw/layer阶段实时读sepProgress,防shape闭包捕获旧p拖影
        val pp = sepProgress.value // [62v64] 实时进度与内容同帧
        val bottom64 = when { // [62v64] 卡底轨迹同v63单源公式
            pp < 0.45f -> 200f - 56f * seg63(pp, 0f, 0.45f)
            pp < 0.9f -> 144f - 7f * seg63(pp, 0.45f, 0.9f)
            else -> 137f - 1f * ((pp - 0.9f) / 0.1f)
        }
        val scaleY64 = 0.412f + 0.588f * seg63(pp, 0f, 0.45f) +
            0.06f * seg63(pp, 0.45f, 0.7f) - 0.06f * seg63(pp, 0.7f, 0.95f) // [62v64]
        val scaleX64 = 0.583f + 0.417f * seg63(pp, 0.1f, 0.6f) -
            0.04f * seg63(pp, 0.45f, 0.7f) + 0.04f * seg63(pp, 0.7f, 0.95f) // [62v64]
        return InterestMetaballShape( // [62v64]
            gap = ((144f - bottom64).coerceIn(0f, 8f)).dp, // [62v64]
            reach = 8.dp, // [62v64]
            cardBottom = (bottom64 + stretch).dp, // [62v64] stretch实时读
            cardW = ((96f - stretch * 0.25f) * scaleX64).dp, // [62v64]
            cardH = ((136f + stretch) * scaleY64).dp, // [62v64]
            cardRadius = (48f - 24f * seg63(pp, 0f, 0.6f)).dp, // [62v64]
            sep = pp.coerceIn(0f, 1f), // [62v64]
            btnScale = btnScale, // [62v64] 按压缩实时读
        )
    }
    Box(
        modifier = modifier.then("""),
 ("""            Box(
                modifier = Modifier.fillMaxSize()
                    .drawBackdrop(
                        backdrop = backdrop,
                        shape = {
                            InterestMetaballShape(
                                gap = gap63.dp,
                                reach = 8.dp,
                                cardBottom = (cardBottomY + stretch).dp,
                                cardW = ((96f - stretch * 0.25f) * cardScaleX).dp,
                                cardH = ((136f + stretch) * cardScaleY).dp,
                                cardRadius = cardRadius.dp,
                                sep = p.coerceIn(0f, 1f),
                                btnScale = btnScale,
                            )
                        },""",
  """            Box(
                modifier = Modifier.fillMaxSize()
                    .graphicsLayer { clip = true; shape = metaball64() } // [62v64] layer每帧读p更新clip,背景内容同帧无拖影
                    .drawBackdrop(
                        backdrop = backdrop,
                        shape = { metaball64() }, // [62v64] shape实时读p不捕获旧值"""),
 ("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63]",
  "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64]"),
]
for old64,new64 in pairs64:
    if n64.count(old64)!=1: die64("锚点计数不符(%d!=1): "%n64.count(old64)+old64[:70])
    n64=n64.replace(old64,new64,1)
for need64 in ("metaball64","val pp = sepProgress.value","clip = true; shape = metaball64()","shape = { metaball64() }","[62v64]"):
    if need64 not in n64: die64("产物缺失 "+need64)
if "gap = gap63.dp" in n64: die64("旧shape闭包未删净")
if n64.count("drawBackdrop(")!=1: die64("drawBackdrop计数不符(%d!=1)"%n64.count("drawBackdrop("))
if n64.count("{")!=n64.count("}") or n64.count("(")!=n64.count(")"): die64("括号不平衡 InterestNav")
if any(l.lstrip().startswith("#") for l in n64.splitlines()): die64("Kotlin产物#行 InterestNav")
if any(l.startswith(":") for l in n64.splitlines()): die64("Kotlin产物冒号行 InterestNav")
NAV64.write_text(n64,encoding="utf-8",newline="\n")
print("[62v64] OK")
PY62V64

# === 62 v65 补齐Iris漏抄:p^0.6曲线+两端exact+追踪失败回退 [62v65] ===
python3 << 'PY62V65'
import pathlib, sys
def die65(m): print("[62v65] "+m, file=sys.stderr); sys.exit(1)
NAV65=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not NAV65.exists(): die65("缺失 "+str(NAV65))
n65=NAV65.read_text(encoding="utf-8")
if "[62v65]" in n65 and "exact65" in n65:
    print("[62v65] 已应用，跳过"); sys.exit(0)
if "[62v65]" in n65: die65("部分命中，拒绝写入")
if "[62v64]" not in n65: die65("前置62v64未应用")
pairs65=[
 ("        val btnR: Double = with(density) { 28.dp.toPx() }.toDouble() * btnScale.toDouble() // [62v63] 按压缩圆随背景",
  "        val btnR: Double = (with(density) { 28.dp.toPx() }.toDouble() * btnScale.toDouble()).takeIf { it.isFinite() && it > 0.0 } ?: with(density) { 28.dp.toPx() }.toDouble() // [62v63][62v65] 按压缩圆随背景,异常兜底"),
 ("""        val p: Double = gapPx / reachPx // [62v63] 0连体,1撕开到位间隙8
        // [62v63] 颈厚随 gap 均匀变细(Iris 公式),k 由目标颈厚反推,撕开后 k 回缩尖端拉回
        val kTear: Double = max(4.0 * (hypot((reachPx * Tear + 2.0 * btnR) / 2.0, MinNeck) - btnR), 0.0)
        var k: Double = if (p < Tear) {
            val u = p / Tear
            val neck = max(btnR * (1.0 - u * u), MinNeck)
            max(4.0 * (hypot((gapPx + 2.0 * btnR) / 2.0, neck) - btnR), 0.0)
        } else {
            val rest = (1.0 - p) / (1.0 - Tear)
            kTear * rest * rest * 0.98
        }
        // [62v63] 同形重叠期 k 渐入,关闭态是 exact 正圆不膨胀;上限防侧向鼓包
        k = min(k * ((sep - 0.1f) / 0.35f).coerceIn(0f, 1f).toDouble(), with(density) { 36.dp.toPx() }.toDouble())""",
  """        val p: Double = gapPx / reachPx // [62v63] 0连体,1撕开到位间隙8
        // [62v65] Iris p^0.6 中心距曲线:颈进度前置,腰在分离初期就显形变细,不等 gap 走完;
        // 原版 distance=(2r+reach)*p^0.6,此处两体中心由外部轨迹驱动,曲线作用于颈进度 q 与有效分离距
        val q: Double = p.coerceIn(0.0, 1.0).pow(0.6) // [62v65]
        val gapEffPx: Double = reachPx * q // [62v65] 曲线后有效分离距,撕开点提前到 gap 约4.6dp
        // [62v63] 颈厚随 gap 均匀变细(Iris 公式),k 由目标颈厚反推,撕开后 k 回缩尖端拉回
        val kTear: Double = max(4.0 * (hypot((reachPx * Tear + 2.0 * btnR) / 2.0, MinNeck) - btnR), 0.0)
        var k: Double = if (q < Tear) {
            val u = q / Tear
            val neck = max(btnR * (1.0 - u * u), MinNeck)
            max(4.0 * (hypot((gapEffPx + 2.0 * btnR) / 2.0, neck) - btnR), 0.0)
        } else {
            val rest = (1.0 - q) / (1.0 - Tear)
            kTear * rest * rest * 0.98
        }
        // [62v65] k 渐入同样走 sep^0.6:连体升起期融合颈提前拉出;上限防侧向鼓包
        val sepQ: Double = sep.coerceIn(0f, 1f).toDouble().pow(0.6) // [62v65]
        k = min(k * ((sepQ - 0.1) / 0.35).coerceIn(0.0, 1.0), with(density) { 36.dp.toPx() }.toDouble())
        if (!k.isFinite()) k = 0.0 // [62v65] 异常参数不产 NaN 轮廓"""),
 ("""        val cardCyPx: Double = with(density) { cardBottom.toPx() }.toDouble() - with(density) { cardH.toPx() }.toDouble() / 2.0
        val halfWPx: Double = with(density) { cardW.toPx() }.toDouble() / 2.0
        val halfHPx: Double = with(density) { cardH.toPx() }.toDouble() / 2.0
        val radiusPx: Double = with(density) { cardRadius.toPx() }.toDouble()""",
  """        val cardBottomPx: Double = with(density) { cardBottom.toPx() }.toDouble().takeIf { it.isFinite() } ?: (h * 0.68) // [62v65]
        val cardWPx: Double = with(density) { cardW.toPx() }.toDouble().takeIf { it.isFinite() && it > 0.0 } ?: w // [62v65]
        val cardHPx: Double = with(density) { cardH.toPx() }.toDouble().takeIf { it.isFinite() && it > 0.0 } ?: (h * 0.68) // [62v65]
        val radiusPx: Double = with(density) { cardRadius.toPx() }.toDouble().takeIf { it.isFinite() } ?: with(density) { 24.dp.toPx() }.toDouble() // [62v65]
        // [62v65] 两端 exact(Iris separate):合并态真圆,终态真圆角卡+真圆,不走逐行多边形消锯齿
        if (sep <= 0.005f) return exact65(w, h, btnR, cardBottomPx, cardWPx, cardHPx, radiusPx, onlyCircle = true) // [62v65]
        if (sep >= 1f) return exact65(w, h, btnR, cardBottomPx, cardWPx, cardHPx, radiusPx, onlyCircle = false) // [62v65]
        val cardCyPx: Double = cardBottomPx - cardHPx / 2.0 // [62v65]
        val halfWPx: Double = cardWPx / 2.0 // [62v65]
        val halfHPx: Double = cardHPx / 2.0 // [62v65]"""),
 ("""        // [62v63] 逐行二分找零线右缘(竖向对称镜像左半),空行即撕开分两体
        val path = Path()
        var seg = ArrayList<DoubleArray>()
        fun flush() {
            if (seg.size >= 2) {
                path.moveTo((w / 2.0).toFloat(), seg.first()[0].toFloat())
                for (pt in seg) path.lineTo(pt[1].toFloat(), pt[0].toFloat())
                path.lineTo((w / 2.0).toFloat(), seg.last()[0].toFloat())
                for (i in seg.size - 1 downTo 0) path.lineTo((w - seg[i][1]).toFloat(), seg[i][0].toFloat())
                path.close()
            }
            seg = ArrayList()
        }
        var y = 0.0
        while (y <= h) {
            if (field.value(w / 2.0, y) > 0.0) {
                flush()
            } else {
                var lo = w / 2.0
                var hi = w
                repeat(24) {
                    val m = (lo + hi) / 2.0
                    if (field.value(m, y) <= 0.0) lo = m else hi = m
                }
                seg.add(doubleArrayOf(y, lo))
            }
            y += Step
        }
        flush()
        return Outline.Generic(path)""",
  """        // [62v63] 逐行二分找零线右缘(竖向对称镜像左半),空行即撕开分两体
        // [62v65] 追踪失败回退 plain 两体不缺形(Iris separate 兜底):异常/超步/无有效轮廓都回退
        val path = Path()
        var seg = ArrayList<DoubleArray>()
        var segCount65 = 0 // [62v65] 有效段数
        var pointCount65 = 0 // [62v65] 有效点数
        fun flush() {
            if (seg.size >= 2) {
                segCount65++
                pointCount65 += seg.size
                path.moveTo((w / 2.0).toFloat(), seg.first()[0].toFloat())
                for (pt in seg) path.lineTo(pt[1].toFloat(), pt[0].toFloat())
                path.lineTo((w / 2.0).toFloat(), seg.last()[0].toFloat())
                for (i in seg.size - 1 downTo 0) path.lineTo((w - seg[i][1]).toFloat(), seg[i][0].toFloat())
                path.close()
            }
            seg = ArrayList()
        }
        try {
            var y = 0.0
            var steps65 = 0 // [62v65] 同 Iris MaxSteps 防死循环
            while (y <= h) {
                if (++steps65 > MaxSteps) return exact65(w, h, btnR, cardBottomPx, cardWPx, cardHPx, radiusPx, onlyCircle = false) // [62v65] 超步回退
                if (field.value(w / 2.0, y) > 0.0) {
                    flush()
                } else {
                    var lo = w / 2.0
                    var hi = w
                    repeat(24) {
                        val m = (lo + hi) / 2.0
                        if (field.value(m, y) <= 0.0) lo = m else hi = m
                    }
                    seg.add(doubleArrayOf(y, lo))
                }
                y += Step
            }
            flush()
        } catch (e: Throwable) {
            return exact65(w, h, btnR, cardBottomPx, cardWPx, cardHPx, radiusPx, onlyCircle = false) // [62v65] 追踪异常回退 plain 两体
        }
        if (segCount65 == 0 || pointCount65 < 4) {
            return exact65(w, h, btnR, cardBottomPx, cardWPx, cardHPx, radiusPx, onlyCircle = false) // [62v65] 无有效轮廓回退
        }
        return Outline.Generic(path)"""),
 ("    override fun equals(other: Any?): Boolean = other is InterestMetaballShape &&",
  """    // [62v65] exact/plain 两体:真圆角矩形+真圆,终态与追踪失败回退共用(Iris separate)
    private fun exact65(
        w: Double, h: Double, btnR: Double,
        cardBottomPx: Double, cardWPx: Double, cardHPx: Double, radiusPx: Double,
        onlyCircle: Boolean,
    ): Outline {
        val path = Path()
        if (!onlyCircle) {
            val r = min(radiusPx, min(cardWPx, cardHPx) / 2.0).coerceAtLeast(0.0)
            path.addRoundRect(
                RoundRect(
                    left = ((w - cardWPx) / 2.0).toFloat(),
                    top = (cardBottomPx - cardHPx).toFloat(),
                    right = ((w + cardWPx) / 2.0).toFloat(),
                    bottom = cardBottomPx.toFloat(),
                    cornerRadius = CornerRadius(r.toFloat(), r.toFloat()),
                )
            )
        }
        path.addOval(
            Rect(
                (w / 2.0 - btnR).toFloat(), (h - 2.0 * btnR).toFloat(),
                (w / 2.0 + btnR).toFloat(), h.toFloat(),
            )
        )
        return Outline.Generic(path)
    }

    override fun equals(other: Any?): Boolean = other is InterestMetaballShape &&"""),
 ("        const val MinNeck = 2.0 // [62v63] 最细颈 px,同 Iris",
  "        const val MinNeck = 2.0 // [62v63] 最细颈 px,同 Iris\n        const val MaxSteps = 6000 // [62v65] 零线追踪步数上限,同 Iris"),
 ("import androidx.compose.ui.geometry.Rect // [62v63]\nimport androidx.compose.ui.geometry.Size",
  "import androidx.compose.ui.geometry.CornerRadius // [62v65] exact圆角卡\nimport androidx.compose.ui.geometry.Rect // [62v63]\nimport androidx.compose.ui.geometry.RoundRect // [62v65] exact圆角卡\nimport androidx.compose.ui.geometry.Size"),
 ("import kotlin.math.min // [62v63]\nimport kotlin.math.roundToInt",
  "import kotlin.math.min // [62v63]\nimport kotlin.math.pow // [62v65] p^0.6曲线\nimport kotlin.math.roundToInt"),
 ("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64]",
  "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65]"),
]
for old65,new65 in pairs65:
    if n65.count(old65)!=1: die65("锚点计数不符(%d!=1): "%n65.count(old65)+old65[:70])
    n65=n65.replace(old65,new65,1)
for need65 in ("pow(0.6)","exact65","sep <= 0.005f","sep >= 1f","MaxSteps = 6000","catch (e: Throwable)","addRoundRect","addOval","import kotlin.math.pow // [62v65]","import androidx.compose.ui.geometry.RoundRect // [62v65]","[62v65]"):
    if need65 not in n65: die65("产物缺失 "+need65)
if n65.count("drawBackdrop(")!=1: die65("drawBackdrop计数不符(%d!=1)"%n65.count("drawBackdrop("))
if n65.count("{")!=n65.count("}") or n65.count("(")!=n65.count(")"): die65("括号不平衡 InterestNav")
if any(l.lstrip().startswith("#") for l in n65.splitlines()): die65("Kotlin产物#行 InterestNav")
if any(l.startswith(":") for l in n65.splitlines()): die65("Kotlin产物冒号行 InterestNav")
NAV65.write_text(n65,encoding="utf-8",newline="\n")
print("[62v65] OK")
PY62V65

# === 62 v66 修VerifyError:去modifier默认值+remember提出条件循环 [62v66] ===
python3 << 'PY62V66'
import pathlib, sys
def die66(m): print("[62v66] "+m, file=sys.stderr); sys.exit(1)
NAV66=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
MAIN66=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/page/MainScreen.kt")
if not NAV66.exists() or not MAIN66.exists(): die66("缺失目标文件")
n66=NAV66.read_text(encoding="utf-8"); s66=MAIN66.read_text(encoding="utf-8")
if "[62v66]" in n66 and "overlayInteraction66" in n66:
    print("[62v66] 已应用，跳过"); sys.exit(0)
if "[62v66]" in n66: die66("部分命中，拒绝写入")
if "[62v65]" not in n66: die66("前置62v65未应用")
# 调用点核对:MainScreen 本就命名传 modifier,去默认值不改调用点
if s66.count("InterestNav(")!=1 or "modifier = Modifier" not in s66: die66("MainScreen调用点与预期不符")
pairs66=[
 # 真因:modifier 默认值夹在必填 lambda(onDrama/onMusic/onLive)之前,Compose 生成
 # $default 掩码序言,VerifyError 0x66 register v0 Function0 expected Integer 即此段;
 # 去默认值消 $default 合成,参数顺序与调用点不变
 ("    modifier: Modifier = Modifier,\n    onDrama: () -> Unit,",
  "    modifier: Modifier, // [62v66] 去默认值消$default序言VerifyError,调用点本就传modifier\n    onDrama: () -> Unit,"),
 # remember 提出条件分支:open 开关时 slot 数不变
 ("    val btnInteraction = remember { MutableInteractionSource() } // [62v63]",
  "    val btnInteraction = remember { MutableInteractionSource() } // [62v63]\n    val overlayInteraction66 = remember { MutableInteractionSource() } // [62v66] 点卡外收起,提出条件分支\n    val itemInteractions66 = remember { List(3) { MutableInteractionSource() } } // [62v66] 三项点击,提出循环"),
 ("                interactionSource = remember { MutableInteractionSource() }, indication = null",
  "                interactionSource = overlayInteraction66, indication = null // [62v66]"),
 ("                                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null, enabled = p > 0.85f) { // [62v63] 到位才可点",
  "                                    .clickable(interactionSource = itemInteractions66[i], indication = null, enabled = p > 0.85f) { // [62v63][62v66] 到位才可点"),
 ("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65]",
  "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65][62v66]"),
]
for old66,new66 in pairs66:
    if n66.count(old66)!=1: die66("锚点计数不符(%d!=1): "%n66.count(old66)+old66[:70])
    n66=n66.replace(old66,new66,1)
for need66 in ("modifier: Modifier, // [62v66]","overlayInteraction66","itemInteractions66[i]","[62v66]"):
    if need66 not in n66: die66("产物缺失 "+need66)
if "modifier: Modifier = Modifier" in n66: die66("modifier默认值未删净")
if "interactionSource = remember" in n66: die66("条件/循环内remember未提出")
if n66.count("drawBackdrop(")!=1: die66("drawBackdrop计数不符(%d!=1)"%n66.count("drawBackdrop("))
if n66.count("{")!=n66.count("}") or n66.count("(")!=n66.count(")"): die66("括号不平衡 InterestNav")
if any(l.lstrip().startswith("#") for l in n66.splitlines()): die66("Kotlin产物#行 InterestNav")
if any(l.startswith(":") for l in n66.splitlines()): die66("Kotlin产物冒号行 InterestNav")
NAV66.write_text(n66,encoding="utf-8",newline="\n")
print("[62v66] OK")
PY62V66

# === 62 v67 修终态断开:reach8=终态间隙致p=1必撕开,改reach16终态留颈+exact只在p>=1 [62v67] ===
python3 << 'PY62V67'
import pathlib, sys
def die67(m): print("[62v67] "+m, file=sys.stderr); sys.exit(1)
NAV67=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not NAV67.exists(): die67("缺失 "+str(NAV67))
n67=NAV67.read_text(encoding="utf-8")
if "[62v67]" in n67 and ("reach = 16.dp" in n67 or "[62v68]" in n67):
    print("[62v67] 已应用，跳过"); sys.exit(0)
if "[62v67]" in n67: die67("部分命中，拒绝写入")
if "[62v66]" not in n67: die67("前置62v66未应用")
# 真因:Iris reach=撕开距离(原版24)须大于终态gap;我们reach=8=终态间隙8,p=gap/reach=1
# q=p^0.6=1>Tear0.72,k回缩到0,且v65 sep>=1走exact两体,终态必然断开(设计上撕完)
# 修:reach16,终态p=0.5 q=0.66<Tear,颈厚公式留颈连接;exact两体只在p>=1(真撕完)才走
pairs67=[
 ("    private val reach: Dp = 8.dp,",
  "    private val reach: Dp = 16.dp, // [62v67] reach须大于终态间隙8,终态p=0.5留颈连接"),
 ("            reach = 8.dp, // [62v64]",
  "            reach = 16.dp, // [62v64][62v67] 终态间隙8<reach16,卡圆留颈不断开"),
 ("        if (sep >= 1f) return exact65(w, h, btnR, cardBottomPx, cardWPx, cardHPx, radiusPx, onlyCircle = false) // [62v65]",
  "        if (p >= 1.0) return exact65(w, h, btnR, cardBottomPx, cardWPx, cardHPx, radiusPx, onlyCircle = false) // [62v65][62v67] exact两体只在真撕完,终态走合并轮廓留颈"),
 ("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65][62v66]",
  "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65][62v66][62v67]"),
]
for old67,new67 in pairs67:
    if n67.count(old67)!=1: die67("锚点计数不符(%d!=1): "%n67.count(old67)+old67[:70])
    n67=n67.replace(old67,new67,1)
for need67 in ("reach = 16.dp","reach: Dp = 16.dp","if (p >= 1.0) return exact65","[62v67]"):
    if need67 not in n67: die67("产物缺失 "+need67)
if "reach = 8.dp" in n67 or "sep >= 1f" in n67: die67("旧reach/exact未删净")
if n67.count("drawBackdrop(")!=1: die67("drawBackdrop计数不符")
if n67.count("{")!=n67.count("}") or n67.count("(")!=n67.count(")"): die67("括号不平衡")
if any(l.lstrip().startswith("#") for l in n67.splitlines()): die67("Kotlin产物#行")
NAV67.write_text(n67,encoding="utf-8",newline="\n")
print("[62v67] OK")
PY62V67

# === 62 v68 reach16->13 撕开约7.6终态8断开下拉重连 [62v68] ===
python3 << 'PY62V68'
import pathlib, sys
def die68(m): print("[62v68] "+m, file=sys.stderr); sys.exit(1)
NAV68=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not NAV68.exists(): die68("缺失 "+str(NAV68))
n68=NAV68.read_text(encoding="utf-8")
if "[62v68]" in n68 and ("reach = 13.dp" in n68 or "[62v69]" in n68):
    print("[62v68] 已应用，跳过"); sys.exit(0)
if "[62v68]" in n68: die68("部分命中，拒绝写入")
if "[62v67]" not in n68: die68("前置62v67未应用")
pairs68=[
 ("    private val reach: Dp = 16.dp, // [62v67] reach须大于终态间隙8,终态p=0.5留颈连接",
  "    private val reach: Dp = 13.dp, // [62v67][62v68] 撕开约7.6终态8断开下拉重连"),
 ("            reach = 16.dp, // [62v64][62v67] 终态间隙8<reach16,卡圆留颈不断开",
  "            reach = 13.dp, // [62v64][62v67][62v68] 终态8断开下拉<7.6重连"),
 ("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65][62v66][62v67]",
  "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65][62v66][62v67][62v68]"),
]
for old68,new68 in pairs68:
    if n68.count(old68)!=1: die68("锚点计数不符(%d!=1): "%n68.count(old68)+old68[:70])
    n68=n68.replace(old68,new68,1)
for need68 in ("reach = 13.dp","reach: Dp = 13.dp","[62v68]"):
    if need68 not in n68: die68("产物缺失 "+need68)
if "reach = 16.dp" in n68: die68("旧reach未删净")
if n68.count("drawBackdrop(")!=1: die68("drawBackdrop计数不符")
if n68.count("{")!=n68.count("}") or n68.count("(")!=n68.count(")"): die68("括号不平衡")
NAV68.write_text(n68,encoding="utf-8",newline="\n")
print("[62v68] OK")
PY62V68

# === 62 v69 reach13->12 撕开约7.0终态8断得干净下拉重连 [62v69] ===
python3 << 'PY62V69'
import pathlib, sys
def die69(m): print("[62v69] "+m, file=sys.stderr); sys.exit(1)
NAV69=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not NAV69.exists(): die69("缺失 "+str(NAV69))
n69=NAV69.read_text(encoding="utf-8")
if "[62v69]" in n69 and "reach = 12.dp" in n69:
    print("[62v69] 已应用，跳过"); sys.exit(0)
if "[62v69]" in n69: die69("部分命中，拒绝写入")
if "[62v68]" not in n69: die69("前置62v68未应用")
pairs69=[
 ("    private val reach: Dp = 13.dp, // [62v67][62v68] 撕开约7.6终态8断开下拉重连",
  "    private val reach: Dp = 12.dp, // [62v67][62v68][62v69] 撕开约7.0终态8断得干净下拉重连"),
 ("            reach = 13.dp, // [62v64][62v67][62v68] 终态8断开下拉<7.6重连",
  "            reach = 12.dp, // [62v64][62v67][62v68][62v69] 终态8断开下拉<7.0重连"),
 ("package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65][62v66][62v67][62v68]",
  "package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65][62v66][62v67][62v68][62v69]"),
]
for old69,new69 in pairs69:
    if n69.count(old69)!=1: die69("锚点计数不符(%d!=1): "%n69.count(old69)+old69[:70])
    n69=n69.replace(old69,new69,1)
for need69 in ("reach = 12.dp","reach: Dp = 12.dp","[62v69]"):
    if need69 not in n69: die69("产物缺失 "+need69)
if "reach = 13.dp" in n69: die69("旧reach未删净")
if n69.count("drawBackdrop(")!=1: die69("drawBackdrop计数不符")
if n69.count("{")!=n69.count("}") or n69.count("(")!=n69.count(")"): die69("括号不平衡")
if any(l.lstrip().startswith("#") for l in n69.splitlines()): die69("Kotlin产物#行")
NAV69.write_text(n69,encoding="utf-8",newline="\n")
print("[62v69] OK")
PY62V69

# === 62 v70 胶囊右移8:右留白120->112左缘16不动卡距24->16 [62v70] ===
python3 << 'PY62V70'
import pathlib, sys
def die70(m): print("[62v70] "+m, file=sys.stderr); sys.exit(1)
BASE70=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
MAIN70=BASE70/"ui/page/MainScreen.kt"; NAV70=BASE70/"ui/navbar/InterestNav.kt"
for p70 in (MAIN70,NAV70):
    if not p70.exists(): die70("缺失 "+str(p70))
s70=MAIN70.read_text(encoding="utf-8"); n70=NAV70.read_text(encoding="utf-8")
if "[62v70]" in s70 and "[62v70]" in n70 and ("padding(end = 112.dp)" in s70 or "[62v71]" in s70):
    print("[62v70] 已应用，跳过"); sys.exit(0)
if "[62v70]" in s70 or "[62v70]" in n70: die70("部分命中，拒绝写入")
if "[62v69]" not in n70: die70("前置62v69未应用")
# 几何:外层Box horizontal16,胶囊modifier padding(end=120)右缘距屏右136;
# 兴趣容器宽96 padding(end=16)卡左缘距屏右112,卡左缘离胶囊右缘24,偏空不协调
# 修:右留白120->112,胶囊右缘右移8(左缘16不动,宽+8),卡距24->16,兴趣钮/卡位不动
old70="Modifier.padding(end = 120.dp) else Modifier, // [62v55][62v56][62v57][62v60] 卡左缘离胶囊8dp"
if s70.count(old70)!=1: die70("胶囊右留白锚点计数不符(%d!=1)"%s70.count(old70))
s70=s70.replace(old70,"Modifier.padding(end = 112.dp) else Modifier, // [62v55][62v56][62v57][62v60][62v70] 胶囊右移8卡距16",1)
oldpkg70="package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65][62v66][62v67][62v68][62v69]"
if n70.count(oldpkg70)!=1: die70("包头标记锚点计数不符")
n70=n70.replace(oldpkg70,oldpkg70+"[62v70]",1)
for need70 in ("padding(end = 112.dp)","[62v70]"):
    if need70 not in s70: die70("MainScreen产物缺失 "+need70)
if "padding(end = 120.dp)" in s70: die70("旧右留白120未删净")
if "[62v70]" not in n70 or "reach = 12.dp" not in n70: die70("InterestNav产物异常")
if s70.count("InterestNav(")!=1: die70("InterestNav调用点计数不符")
for name70,txt70 in (("MainScreen",s70),("InterestNav",n70)):
    if txt70.count("{")!=txt70.count("}") or txt70.count("(")!=txt70.count(")"): die70("括号不平衡 "+name70)
    if any(l.lstrip().startswith("#") for l in txt70.splitlines()): die70("Kotlin产物#行 "+name70)
    if any(l.startswith(":") for l in txt70.splitlines()): die70("Kotlin产物冒号行 "+name70)
MAIN70.write_text(s70,encoding="utf-8",newline="\n")
NAV70.write_text(n70,encoding="utf-8",newline="\n")
print("[62v70] OK")
PY62V70

# === 62 v71 底部整体居中:胶囊+兴趣圆整组右移10左右边距26相等 [62v71] ===
python3 << 'PY62V71'
import pathlib, sys
def die71(m): print("[62v71] "+m, file=sys.stderr); sys.exit(1)
BASE71=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
MAIN71=BASE71/"ui/page/MainScreen.kt"; NAV71=BASE71/"ui/navbar/InterestNav.kt"
for p71 in (MAIN71,NAV71):
    if not p71.exists(): die71("缺失 "+str(p71))
s71=MAIN71.read_text(encoding="utf-8"); n71=NAV71.read_text(encoding="utf-8")
if "[62v71]" in s71 and "[62v71]" in n71 and "padding(start = 10.dp, end = 102.dp)" in s71:
    print("[62v71] 已应用，跳过"); sys.exit(0)
if "[62v71]" in s71 or "[62v71]" in n71: die71("部分命中，拒绝写入")
if "[62v70]" not in n71: die71("前置62v70未应用")
# 几何:胶囊左缘16,兴趣容器96宽padding(end=16)圆居中,圆右缘距屏右16+20=36
# 整组左偏(36-16)/2=10;胶囊start+10/end-10(宽不变右移10),兴趣end16->6右移10
# 结果左缘26圆右缘距屏右26居中,卡左缘与胶囊间距16不变,间隙8/reach12不动
old71a="Modifier.padding(end = 112.dp) else Modifier, // [62v55][62v56][62v57][62v60][62v70] 胶囊右移8卡距16"
if s71.count(old71a)!=1: die71("胶囊留白锚点计数不符(%d!=1)"%s71.count(old71a))
s71=s71.replace(old71a,"Modifier.padding(start = 10.dp, end = 102.dp) else Modifier, // [62v55][62v56][62v57][62v60][62v70][62v71] 整组右移10居中",1)
old71b=".align(Alignment.BottomEnd)\n                        .windowInsetsPadding(WindowInsets.navigationBars)\n                        .padding(end = 16.dp)"
if s71.count(old71b)!=1: die71("兴趣钮锚点计数不符(%d!=1)"%s71.count(old71b))
s71=s71.replace(old71b,".align(Alignment.BottomEnd)\n                        .windowInsetsPadding(WindowInsets.navigationBars)\n                        .padding(end = 6.dp) // [62v71] 整组右移10居中",1)
oldpkg71="package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65][62v66][62v67][62v68][62v69][62v70]"
if n71.count(oldpkg71)!=1: die71("包头标记锚点计数不符")
n71=n71.replace(oldpkg71,oldpkg71+"[62v71]",1)
for need71 in ("padding(start = 10.dp, end = 102.dp)","padding(end = 6.dp)","[62v71]"):
    if need71 not in s71: die71("MainScreen产物缺失 "+need71)
if "padding(end = 112.dp)" in s71: die71("旧右留白112未删净")
if "[62v71]" not in n71 or "reach = 12.dp" not in n71: die71("InterestNav产物异常")
if s71.count("InterestNav(")!=1: die71("InterestNav调用点计数不符")
for name71,txt71 in (("MainScreen",s71),("InterestNav",n71)):
    if txt71.count("{")!=txt71.count("}") or txt71.count("(")!=txt71.count(")"): die71("括号不平衡 "+name71)
    if any(l.lstrip().startswith("#") for l in txt71.splitlines()): die71("Kotlin产物#行 "+name71)
    if any(l.startswith(":") for l in txt71.splitlines()): die71("Kotlin产物冒号行 "+name71)
MAIN71.write_text(s71,encoding="utf-8",newline="\n")
NAV71.write_text(n71,encoding="utf-8",newline="\n")
print("[62v71] OK")
PY62V71

# === 62 v72 M0兴趣卡四项小说漫画卡176容器240 [62v72] ===
python3 << 'PY62V72'
import pathlib, sys
def die72(m): print("[62v72] "+m, file=sys.stderr); sys.exit(1)
BASE72=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
MAIN72=BASE72/"ui/page/MainScreen.kt"; NAV72=BASE72/"ui/navbar/InterestNav.kt"
for f72 in (MAIN72,NAV72):
    if not f72.exists(): die72("缺失 "+str(f72))
s72=MAIN72.read_text(encoding="utf-8"); n72=NAV72.read_text(encoding="utf-8")
if "[62v72]" in s72 and "[62v72]" in n72 and "小说漫画" in n72:
    print("[62v72] 已应用，跳过"); sys.exit(0)
if "[62v72]" in s72 or "[62v72]" in n72: die72("部分命中，拒绝写入")
if "[62v71]" not in n72: die72("前置62v71未应用")
pairs72=[
 ("    onLive: () -> Unit,\n) {",
  "    onLive: () -> Unit,\n    onReading: () -> Unit, // [62v72] 第四项小说漫画无默认值\n) {"),
 ('    val labels = listOf("短剧", "音乐", "直播")',
  '    val labels = listOf("短剧", "音乐", "直播", "小说漫画") // [62v72] 四项顺序锁定'),
 ("    val actions = listOf(onDrama, onMusic, onLive)",
  "    val actions = listOf(onDrama, onMusic, onLive, onReading) // [62v72]"),
 ("List(3) { MutableInteractionSource() }","List(4) { MutableInteractionSource() } // [62v72] 四项"),
]
for old72,new72 in pairs72:
    if n72.count(old72)!=1: die72("锚点计数不符(%d!=1): "%n72.count(old72)+old72[:70])
    n72=n72.replace(old72,new72,1)
# 几何176/240:轨迹整体+40,多处同形替换计数断言
geo72=[
 ("200f - 56f * seg63(","240f - 56f * seg63("),
 ("144f - 7f * seg63(","184f - 7f * seg63("),
 ("137f - 1f * (","177f - 1f * ("),
 ("cardBottomY - 136f","cardBottomY - 176f"),
 ("(144f - cardBottomY)","(184f - cardBottomY)"),
 ("((144f - bottom64)","((184f - bottom64)"),
 (".height(200.dp)",".height(240.dp)"),
 ("(136f + stretch)","(176f + stretch)"),
 ("0.412f + 0.588f","0.318f + 0.682f"),
]
for old72,new72 in geo72:
    c72=n72.count(old72)
    if c72<1: die72("几何锚点缺失 "+old72)
    n72=n72.replace(old72,new72)
# 拖动范围三项->四项
for old72,new72 in [("coerceIn(0, 2)","coerceIn(0, 3)"),("coerceIn(0f, 80f)","coerceIn(0f, 120f)"),("raw > 80f","raw > 120f"),("raw - 80f","raw - 120f")]:
    if n72.count(old72)<1: die72("拖动锚点缺失 "+old72)
    n72=n72.replace(old72,new72)
oldpkg72="package com.github.avbox.osc.ui.navbar // [62v55][62v56][62v57][62v58][62v59][62v60][62v61][62v62][62v63][62v64][62v65][62v66][62v67][62v68][62v69][62v70][62v71]"
if n72.count(oldpkg72)!=1: die72("包头锚点不符")
n72=n72.replace(oldpkg72,oldpkg72+"[62v72]",1)
oldcall72="                    onLive = openLive,\n                )"
if s72.count(oldcall72)!=1: die72("MainScreen调用锚点不符")
s72=s72.replace(oldcall72,"                    onLive = openLive,\n                    onReading = { context.startActivity(Intent(context, com.github.avbox.osc.ui.reading.ReadingHomeActivity::class.java)) }, // [62v72] 小说漫画入口\n                )",1)
for need72 in ("小说漫画","onReading","height(240.dp)","[62v72]"):
    if need72 not in n72: die72("产物缺失 "+need72)
if "onReading" not in s72: die72("MainScreen接线缺失")
if n72.count("drawBackdrop(")!=1: die72("drawBackdrop计数不符")
for name72,txt72 in (("MainScreen",s72),("InterestNav",n72)):
    if txt72.count("{")!=txt72.count("}") or txt72.count("(")!=txt72.count(")"): die72("括号不平衡 "+name72)
    if any(l.lstrip().startswith("#") for l in txt72.splitlines()): die72("Kotlin产物#行 "+name72)
MAIN72.write_text(s72,encoding="utf-8",newline="\n")
NAV72.write_text(n72,encoding="utf-8",newline="\n")
print("[62v72] OK")
PY62V72
# === 62 v73 修v72行尾注释吞remember闭合括号 [62v73] ===
python3 << 'PY62V73'
import pathlib, sys
def die73(m): print("[62v73] "+m, file=sys.stderr); sys.exit(1)
NAV73=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/navbar/InterestNav.kt")
if not NAV73.exists(): die73("缺失 InterestNav.kt")
n73=NAV73.read_text(encoding="utf-8")
if "[62v73]" in n73:
    print("[62v73] 已应用，跳过"); sys.exit(0)
if "[62v72]" not in n73: die73("前置62v72未应用")
old73="val itemInteractions66 = remember { List(4) { MutableInteractionSource() } // [62v72] 四项 }"
if n73.count(old73)!=1: die73("锚点计数不符(%d!=1)"%n73.count(old73))
n73=n73.replace(old73,"val itemInteractions66 = remember { List(4) { MutableInteractionSource() } } // [62v72][62v73] 四项",1)
# 注释吞闭合扫描:行尾注释前括号须平衡到该行(粗检全文件括号平衡+无注释后闭合符)
if n73.count("{")!=n73.count("}") or n73.count("(")!=n73.count(")"): die73("括号不平衡")
if "// [62v72] 四项 }" in n73: die73("注释吞闭合未修净")
if "itemInteractions66[i]" not in n73: die73("itemInteractions66使用点缺失")
NAV73.write_text(n73,encoding="utf-8",newline="\n")
print("[62v73] OK")
PY62V73
