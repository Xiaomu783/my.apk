#!/usr/bin/env bash
# [59v1] HarBox 观影室（一起看）App 端。
# [59v2] 服务器地址内置固定，不在页面显示或编辑，避免误删。
# [59v3] 取消二维码、扫码、复制邀请与刷新按钮，只显示 6 位纯数字房间码。
# [59v4] 公开房间列表：默认公开可关；剧名默认不显示，房主可单独打开。
# [59v5] 房间简介（创建可选、房主可改、公开卡片显示）与按住说话语音消息。
# [59v6] 创建页顶部留白/页签不换行；横屏弹窗紧凑保聊天区；语音播放压低电影声。
# [59v7] 按住说话录音时同样压低电影声，松开恢复。
# [59v8] 全屏横屏直播式布局：左下透明聊天，右下成员头像。
# [59v9] 无真实头像时按成员生成彩色首字头像。
# [59v10] 修 DetailScreen 覆盖层多余闭合括号导致的构建红。
# [59v11] 全屏聊天按参考图排版：大字气泡、胶囊输入框内真实表情/语音按钮。
# [59v12] 聊天文字气泡与语音气泡一起调小，输入框保持大字。
# [59v13] 右下头像右划收起后只留房主头像，点房主展开。
# [59v14] 只有右上一起看随控制栏隐身，左右不变；点一起看关闭/展开左右。
# [59v15] 去掉顶栏正上方一起看，开关缩小移到正上方；进横屏全屏自动打开一起看。
# [59v16] 左下输入框调矮调短，底色变淡。
# [59v17] 右下成员区右划阈值降到 28dp 并消费拖动，贴边也能收起；左下输入框调矮调短底色变浅，右边收起圆钮不改。
# [59v18] 对照腾讯：控制栏显示时左右一起看淡出，只留正上方开关；气泡透明描边，字号调小能放五条；输入框更小更淡；一起看开关移右上图标下方不压标题。
# [59v19] 半屏一起看小条缩小变淡，放视频内左下不盖剧名。
# [59v20] 半屏小条与半屏播放器全屏钮同排同色同高，大小不突兀。
# [59v21] 控制栏出现时左右一起看变淡不消失，控制栏隐藏恢复正常。
# [59v22] 半屏一起看小条移到剧名行右侧对齐，再调小、黑底调淡。
# [59v23] 成员同名回落：源对不上时搜成员自己的源，候选逐个试，用不了换下一条。
# [59v24] 创建页说明收成一句备注。
# [59v25] 房主状态显示播放中，不显示等待同步。
# [59v26] 成员只有声音没画面修复：强制重进详情页拉回前台，大厅与首页小条加进入播放入口。
# [59v27] 一起看播放中半屏：视频下方换观影室面板（聊天/成员/退出），不显示选集/线路/换源/演员。
# [59v28] 半屏观影室整体排版：房间信息卡/成员头像排/聊天卡/退出，贴满视频下方无详情残留。
# [59v29] 同步收敛：seek 阈值 1800ms、平滑追赶按偏差比例放大、缓冲中不 seek、本地纠偏 1 秒一次。
# [59v30] 修分钟级偏差：同集不同线路也纠偏、缓冲中大偏差照样 seek、房主位置读到 0 不覆盖权威进度。
# [59v31] 全场景同步审计：导航失败有限重试、同名回落每集重置、房主换线/换源发布新身份、快照防旧覆盖。
# [59v32] 大厅花哨抽象改版：光晕底+毛玻璃卡一页看完、简介大胶囊、聊天一条胶囊输入框、开播按钮并排。
# [59v33] 大厅对齐其他列表页规范：统一 AppTopBarScaffold 顶栏、卡片圆角 16dp、内边距 16/12dp、字号层级与按钮高 48dp，光晕调淡不脱离其他页面。
# [59v34] 一起看入口页（创建/加入/公开）对齐其他列表页规范：统一顶栏、调淡光晕底、卡片圆角 16dp、开关 titleMedium、按钮高 48dp，不做单独一页。
# [59v35] 大厅聊天消息区让高：房间码收字号、简介与编辑按钮并排、当前剧目单行、卡间距与面板头栏收紧，消息区能看 4-5 条。
# [59v36] 大厅胶囊输入编辑区收小：高 44→40dp、图标盒/发送 pill/字号同步收，省高给消息区。
# [59v38] 大厅键盘弹起输入框可见：WatchRoomActivity 加 adjustResize（原默认 adjustPan 整窗上推把聊天顶没）、大厅面板去双重 imePadding、键盘弹起隐藏底部按钮区保胶囊输入贴键盘上方。
# [59v37] 大厅消息字体收小一档、气泡内边距同步收，整页字号层级与间距协调；半屏/抽屉/全屏不变。
# [59v39] 半屏编辑区合一条胶囊输入框（表情/麦克风框内、发送右侧）+消息字号同大厅；键盘弹起隐藏房间卡与退出行、去双重 imePadding，胶囊贴键盘上方。
# [59v40] 半屏键盘态胶囊输入被键盘盖住修复：DetailActivity 是 edge-to-edge，adjustResize 不缩 Compose 高度，半屏面板加回 imePadding（外层无 imePadding，非双重），消息区 weight 压缩、胶囊贴键盘上方；大厅不动。
# [59v41] 一起看审计客户端整改（终端态/代次/可见性确认/聊天保留/真禁用等），排版不动。
# [59v42] 修 v41 守卫误伤：halfScreen 进全屏不清零致全屏浮层永不组合，恢复 halfActive。
# [59v43] 拍一拍 + 约看：成员面板拍一拍/静音/勿扰、邀请链接带密码、约胶囊、本地提醒、最后停播位置起播。
# [59v44] 拍一拍双向留着（删顶部胶囊/2 秒定时，收发都进聊天列表系统消息）+ 全屏成员卡 220x200dp、黑底 0.55。
# [59v45] 约定房审计 12 项整改：约定房强制私密只容 2 人、深链去 pwd 与自动进房、邀请凭证只放内存、拍一拍回显只认服务端 ack、快照待领拍一拍遵勿扰/静音、过期约定不挡新约定与不置顶、过期卡保留删除钮、胶囊文案方向修、全屏成员卡白字分支+280dp、半屏聊天头加约胶囊、全屏系统气泡加深到 0.45；后端 room.password 房主改密/撤销、旧 SHA-256 密码成功加入后静默升 PBKDF2。
# [59v46] 59v45 复查 4 项整改：M1 约定持久化到本机、入口页“为这次约定建房”直达；M2 约定房身份白名单（被约人昵称首次绑定 memberId，满员/昵称不符 APPOINTMENT_ONLY）；M3 邀请凭证 24 小时 TTL + 房主改密/撤销 UI 入口（ack 后旧凭证失效）+ 清旧版 invite_cred_* 落盘键；M4 全屏系统气泡 0.45→0.55；后端 room.js 约定房昵称白名单（需重部署 Worker）。
# [59v47] 约定房上限保留、房内房主可调 2-8 人：默认上限仍为 2；房内大厅房主调上限（room.capacity，仅房主、仅约定房，2-8 整数、不得小于当前人数）；昵称白名单只占约定席位，上限调大后知密码者可作普通成员进房；公开开关与密码进房照旧不封死。后端 room.js 同步改，需重部署 Worker。
#
# 入口：我的 -> 多设备 -> 一起看；详情页播放下圆钮排第四个一起看。
# 未进房：创建/加入切换（昵称、可选密码、6 位纯数字房间码）。
# 已进房：大厅（房间码/成员状态/当前剧目/聊天/退出或解散），
# 房主可离开大厅去选剧且房间不退出，浏览时有小房间条显示人数与未读。
# 房主独占播放/暂停/拖动/倍速/切集/换线路/换剧；成员本地可调音量/亮度/
# 弹幕/字幕/全屏，自动跳同一 sourceKey/vodId/lineFlag/episode，找不到明确
# 失败停大厅可重试。半屏底部抽屉、全屏顶栏人数未读、横屏右侧面板、
# 竖屏底部抽屉。容量 8 人，聊天 text/emoji/按住说话语音/未读/系统消息；
# 语音最长 30 秒、点按播放、音频只实时广播不进历史。无实时语音/屏幕共享。
#
# 后端协议严格对齐 backend/README.md：POST /api/rooms 创建并返回
# session/snapshot；WS /api/rooms/:code/ws 后发 room.join；客户端消息
# room.join/ping/room.snapshot/room.leave/room.dissolve/room.transfer/
# playback.set/playback.control/playback.sync/member.status/chat.send；
# 服务端 room.snapshot/member 与 owner 事件/playback.updated/chat.message/
# ack/error/pong。房主主动离开默认转移房主，room.dissolve 才解散。
# resume/owner token 只存本机私有存储，不进日志/UI/邀请链接。
# 同步与成员状态 2 秒一次，控制动作立即发；按服务端时间估算目标位置，
# 小偏差平滑追赶、大偏差 seek，忽略旧 seq。
#
# 服务器固定连已部署的 Pages 入口，页面不显示地址。
# build.yml 调用行由用户后续在网页端添加（放 58 之后）。
set -e
cd "$(dirname "$0")/../.."

if [ ! -d avbox/app/src/main ]; then
  echo "[59v1] ERROR 缺 avbox/app/src/main" >&2
  exit 1
fi

python3 - <<'PYEOF'

import pathlib
import sys

ROOT = pathlib.Path("avbox")
MARK = "[59v1]"

def die(message):
    print("[59v1] ERROR " + message, file=sys.stderr)
    sys.exit(1)

def load(rel):
    path = ROOT / rel
    if not path.is_file():
        die("缺文件 " + rel)
    return path, path.read_text(encoding="utf-8")

def save(path, text, required):
    for token in required:
        if token not in text:
            die("写入后缺 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

def patch_file(rel, required, replacements):
    path, text = load(rel)
    if MARK in text:
        for token in required:
            if token not in text:
                die(rel + " 已有 [59v1] 但缺 " + token)
        print("[59v1] 已应用，跳过 " + rel)
        return
    for label, old, new in replacements:
        count = text.count(old)
        if count != 1:
            die(rel + " " + label + " 锚点异常（期望 1，实际 " + str(count) + "）")
        text = text.replace(old, new, 1)
    save(path, text, required + [MARK])
    print("[59v1] patched " + rel)

# 设置页：多设备新增一起看，发送行 LAST -> MIDDLE，一起看为 LAST
patch_file(
    "app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt",
    ["WatchRoomActivity", "一起看", "ic_watch_room"],
    [
        (
            "SettingsPage import",
            "import com.github.avbox.osc.ui.ConfigSyncActivity // [57v1]\n",
            "import com.github.avbox.osc.ui.ConfigSyncActivity // [57v1]\n"
            "import com.github.avbox.osc.ui.WatchRoomActivity // [59v1]\n",
        ),
        (
            "发送行位置",
            "                SettingsCard(SettingsCardPosition.LAST) { // [57v9] 中转已内置默认开启，设置页不再显示中转卡片\n",
            "                SettingsCard(SettingsCardPosition.MIDDLE) { // [57v9][59v1] 中转已内置默认开启；一起看接在后面\n",
        ),
        (
            "一起看行",
            "                        onClick = { ConfigSyncActivity.start(context, receive = false) },\n"
            "                    )\n"
            "                }\n"
            "            }\n",
            "                        onClick = { ConfigSyncActivity.start(context, receive = false) },\n"
            "                    )\n"
            "                }\n"
            "                SettingsCard(SettingsCardPosition.LAST) { // [59v1]\n"
            "                    SettingsRow(\n"
            "                        title = \"一起看\",\n"
            "                        subtitle = \"创建或加入观影室，和朋友同步看同一集\",\n"
            "                        iconRes = R.drawable.ic_watch_room,\n"
            "                        onClick = { WatchRoomActivity.start(context) },\n"
            "                    )\n"
            "                }\n"
            "            }\n",
        ),
    ],
)

# Manifest 注册观影室 Activity（CAMERA 权限已由 57 提供）
patch_file(
    "app/src/main/AndroidManifest.xml",
    ["WatchRoomActivity"],
    [
        (
            "Manifest Activity",
            '        <activity android:name=".ui.ConfigSyncActivity" android:exported="false" /> <!-- [57v1] -->\n',
            '        <activity android:name=".ui.ConfigSyncActivity" android:exported="false" /> <!-- [57v1] -->\n'
            '        <activity android:name=".ui.WatchRoomActivity" android:exported="false" android:windowSoftInputMode="adjustResize" /> <!-- [59v1][59v38] -->\n',
        ),
    ],
)

# 详情 Hero：播放下圆钮排第四个一起看
patch_file(
    "app/src/main/java/com/github/avbox/osc/ui/DetailHero.kt",
    ["onWatchRoom", "ic_watch_room", "WatchRoomManager"],
    [
        (
            "DetailHero import",
            "import com.github.avbox.osc.R\n",
            "import com.github.avbox.osc.R\n"
            "import com.github.avbox.osc.player.WatchRoomManager // [59v1]\n",
        ),
        (
            "DetailHero 参数",
            "    onCollect: () -> Unit,\n"
            "    onFollow: () -> Unit,\n"
            "    vm: DetailViewModel,\n",
            "    onCollect: () -> Unit,\n"
            "    onFollow: () -> Unit,\n"
            "    onWatchRoom: () -> Unit, // [59v1]\n"
            "    vm: DetailViewModel,\n",
        ),
        (
            "flat InfoBlock 调用",
            "                    onMusic = onMusic,\n"
            "                    onCast = onCast,\n"
            "                    onFollow = onFollow,\n"
            "                    captionColor = captionColor,\n"
            "                    flat = true,\n",
            "                    onMusic = onMusic,\n"
            "                    onCast = onCast,\n"
            "                    onFollow = onFollow,\n"
            "                    onWatchRoom = onWatchRoom, // [59v1]\n"
            "                    captionColor = captionColor,\n"
            "                    flat = true,\n",
        ),
        (
            "普通 InfoBlock 调用",
            "            onMusic = onMusic,\n"
            "            onCast = onCast,\n"
            "            onFollow = onFollow,\n"
            "            captionColor = captionColor,\n"
            "            modifier = Modifier.padding(\n",
            "            onMusic = onMusic,\n"
            "            onCast = onCast,\n"
            "            onFollow = onFollow,\n"
            "            onWatchRoom = onWatchRoom, // [59v1]\n"
            "            captionColor = captionColor,\n"
            "            modifier = Modifier.padding(\n",
        ),
        (
            "InfoBlock 参数",
            "    onMusic: () -> Unit,\n"
            "    onCast: () -> Unit,\n"
            "    onFollow: () -> Unit,\n"
            "    captionColor: Color,\n"
            "    flat: Boolean = false,\n",
            "    onMusic: () -> Unit,\n"
            "    onCast: () -> Unit,\n"
            "    onFollow: () -> Unit,\n"
            "    onWatchRoom: () -> Unit, // [59v1]\n"
            "    captionColor: Color,\n"
            "    flat: Boolean = false,\n",
        ),
        (
            "ActionRow 调用",
            "        DetailActionRow(\n"
            "            followed = followed,\n"
            "            onMusic = onMusic,\n"
            "            onCast = onCast,\n"
            "            onFollow = onFollow,\n"
            "            modifier = Modifier.padding(top = HeroButtonRowSpacing),\n"
            "        )\n",
            "        DetailActionRow(\n"
            "            followed = followed,\n"
            "            onMusic = onMusic,\n"
            "            onCast = onCast,\n"
            "            onFollow = onFollow,\n"
            "            onWatchRoom = onWatchRoom, // [59v1]\n"
            "            modifier = Modifier.padding(top = HeroButtonRowSpacing),\n"
            "        )\n",
        ),
        (
            "ActionRow 参数与状态",
            "internal fun DetailActionRow(\n"
            "    followed: Boolean,\n"
            "    onMusic: () -> Unit,\n"
            "    onCast: () -> Unit,\n"
            "    onFollow: () -> Unit,\n"
            "    modifier: Modifier = Modifier,\n"
            ") {\n"
            "    Row(\n",
            "internal fun DetailActionRow(\n"
            "    followed: Boolean,\n"
            "    onMusic: () -> Unit,\n"
            "    onCast: () -> Unit,\n"
            "    onFollow: () -> Unit,\n"
            "    onWatchRoom: () -> Unit, // [59v1]\n"
            "    modifier: Modifier = Modifier,\n"
            ") {\n"
            "    val watchRoomState by WatchRoomManager.state.collectAsState() // [59v1]\n"
            "    Row(\n",
        ),
        (
            "第四个圆钮",
            "        HeroCircleButton(\n"
            "            iconRes = R.drawable.ic_tab_following,\n"
            "            contentDescription = stringResource(R.string.tab_following),\n"
            "            selected = followed,\n"
            "            onClick = onFollow,\n"
            "        )\n"
            "    }\n"
            "}\n",
            "        HeroCircleButton(\n"
            "            iconRes = R.drawable.ic_tab_following,\n"
            "            contentDescription = stringResource(R.string.tab_following),\n"
            "            selected = followed,\n"
            "            onClick = onFollow,\n"
            "        )\n"
            "        HeroCircleButton( // [59v1] 一起看\n"
            "            iconRes = R.drawable.ic_watch_room,\n"
            "            contentDescription = \"一起看\",\n"
            "            selected = watchRoomState.inRoom,\n"
            "            onClick = onWatchRoom,\n"
            "        )\n"
            "    }\n"
            "}\n",
        ),
    ],
)

# 详情内容：未进房用当前剧建房，已在房打开面板
patch_file(
    "app/src/main/java/com/github/avbox/osc/ui/DetailContent.kt",
    ["onWatchRoom", "WatchRoomManager.requestPanel", "WatchRoomActivity.startForDetail", "WatchRoomBar"],
    [
        (
            "DetailContent import",
            "import com.github.avbox.osc.R\n",
            "import com.github.avbox.osc.R\n"
            "import com.github.avbox.osc.player.WatchRoomManager // [59v1]\n",
        ),
        (
            "DetailHero 一起看回调",
            "                onCollect = { vm.toggleCollect() },\n"
            "                onFollow = { followScheduleOpen = true },\n"
            "                vm = vm,\n",
            "                onCollect = { vm.toggleCollect() },\n"
            "                onFollow = { followScheduleOpen = true },\n"
            "                onWatchRoom = { // [59v1]\n"
            "                    if (WatchRoomManager.state.value.inRoom) {\n"
            "                        WatchRoomManager.requestPanel()\n"
            "                    } else {\n"
            "                        WatchRoomActivity.startForDetail(\n"
            "                            context = activity,\n"
            "                            sourceKey = vm.sourceKey.ifEmpty { info.sourceKey.orEmpty() },\n"
            "                            vodId = info.id.orEmpty(),\n"
            "                            title = info.name.orEmpty(),\n"
            "                            pic = info.pic.orEmpty(),\n"
            "                            year = info.year,\n"
            "                            lineFlag = currentFlag.orEmpty(),\n"
            "                            episodeIndex = playIndex,\n"
            "                            episodeName = episodes.getOrNull(playIndex)?.name.orEmpty(),\n"
            "                        )\n"
            "                    }\n"
            "                },\n"
            "                vm = vm,\n",
        ),
        (
            "半屏剧名行一起看小条",
            "                    Text(\n"
            "                        text = info.name ?: \"TVBox\",\n"
            "                        style = MaterialTheme.typography.titleLarge,\n"
            "                        fontWeight = FontWeight.SemiBold,\n"
            "                        color = MaterialTheme.colorScheme.onSurface,\n"
            "                        maxLines = 1,\n"
            "                        overflow = TextOverflow.Ellipsis,\n"
            "                    )\n",
            "                    Row(\n"
            "                        verticalAlignment = Alignment.CenterVertically,\n"
            "                        modifier = Modifier.fillMaxWidth(),\n"
            "                    ) {\n"
            "                        Text(\n"
            "                            text = info.name ?: \"TVBox\",\n"
            "                            style = MaterialTheme.typography.titleLarge,\n"
            "                            fontWeight = FontWeight.SemiBold,\n"
            "                            color = MaterialTheme.colorScheme.onSurface,\n"
            "                            maxLines = 1,\n"
            "                            overflow = TextOverflow.Ellipsis,\n"
            "                            modifier = Modifier.weight(1f),\n"
            "                        )\n"
            "                        // [59v22] 半屏一起看小条与剧名同排右侧对齐，随详情滚动。\n"
            "                        WatchRoomBar(\n"
            "                            modifier = Modifier.padding(start = 8.dp),\n"
            "                            showRoomCode = false,\n"
            "                            onClick = { WatchRoomManager.requestPanel() },\n"
            "                        )\n"
            "                    }\n",
        ),
    ],
)

# 详情页：半屏小房间条、半屏/竖屏底部抽屉、横屏右侧面板
patch_file(
    "app/src/main/java/com/github/avbox/osc/ui/DetailScreen.kt",
    ["WatchRoomPanel", "WatchRoomBar", "roomPanelOpen"],
    [
        (
            "DetailScreen imports",
            "import androidx.compose.foundation.layout.fillMaxWidth // [52v1]\n",
            "import androidx.compose.foundation.layout.fillMaxHeight // [59v1]\n"
            "import androidx.compose.foundation.layout.fillMaxWidth // [52v1]\n",
        ),
        (
            "DetailScreen manager import",
            "import com.github.avbox.osc.R\n",
            "import com.github.avbox.osc.R\n"
            "import com.github.avbox.osc.player.WatchRoomManager // [59v1]\n",
        ),
        (
            "DetailScreen 房间状态",
            "    val halfActive = halfScreen && !full && !enteringFullscreen && !exitingFullscreen // [52v1]\n",
            "    val halfActive = halfScreen && !full && !enteringFullscreen && !exitingFullscreen // [52v1]\n"
            "    val watchRoomState by WatchRoomManager.state.collectAsState() // [59v1]\n"
            "    var roomPanelOpen by remember { mutableStateOf(false) } // [59v1]\n"
            "    LaunchedEffect(watchRoomState.panelRequested) { // [59v1]\n"
            "        if (watchRoomState.panelRequested) {\n"
            "            roomPanelOpen = true\n"
            "            WatchRoomManager.clearPanelRequest()\n"
            "        }\n"
            "    }\n",
        ),
        (
            "DetailScreen 横屏自动打开一起看",
            "    val inTransition = enteringFullscreen || exitingFullscreen\n",
            "    val inTransition = enteringFullscreen || exitingFullscreen\n"
            "    // [59v15] 进房后进横屏全屏自动打开一起看，不再靠顶栏入口点开。\n"
            "    LaunchedEffect(watchRoomState.inRoom, fullBox, isLandscapeNow) {\n"
            "        if (watchRoomState.inRoom && fullBox && isLandscapeNow) roomPanelOpen = true\n"
            "    }\n",
        ),
        (
            "DetailScreen 房间覆盖层",
            "            container?.uiState()?.let { PlayerCastOverlay(it) }\n",
            "            container?.uiState()?.let { PlayerCastOverlay(it) }\n"
            "\n"
            "            if (watchRoomState.inRoom && roomPanelOpen) { // [59v1]\n"
            "                if (fullBox && isLandscapeNow) {\n"
            "                    // [59v8] 横屏直播式：左下透明聊天，右下成员头像。\n"
            "                    WatchRoomOverlay(\n"
            "                        state = watchRoomState,\n"
            "                        controlsVisible = container?.uiState()?.controlsVisible == true,\n"
            "                        modifier = Modifier.fillMaxSize(),\n"
            "                    )\n"
            "                } else {\n"
            "                    Box(\n"
            "                        modifier = Modifier\n"
            "                            .align(Alignment.BottomCenter)\n"
            "                            .fillMaxWidth()\n"
            "                            .fillMaxHeight(0.62f)\n"
            "                            .padding(horizontal = 12.dp, vertical = 12.dp),\n"
            "                    ) {\n"
            "                        WatchRoomPanel(\n"
            "                            state = watchRoomState,\n"
            "                            modifier = Modifier.fillMaxSize(),\n"
            "                            onClose = { roomPanelOpen = false },\n"
            "                        )\n"
            "                    }\n"
            "                }\n"
            "            } else if (watchRoomState.inRoom && !full && !halfActive) { // [59v1][59v22] 半屏小条在剧名行，这里只管非半屏浏览\n"
            "                WatchRoomBar(\n"
            "                    modifier = Modifier\n"
            "                        .align(Alignment.BottomCenter)\n"
            "                        .padding(bottom = 24.dp),\n"
            "                    onClick = { roomPanelOpen = true },\n"
            "                )\n"
            "            }\n",
        ),
    ],
)

# DetailViewModel：成员自动跳同一源/剧/线路/集，失败明确报错；成员本地控制拦截
patch_file(
    "app/src/main/java/com/github/avbox/osc/ui/DetailViewModel.kt",
    ["pendingWatchRoom", "applyPendingWatchRoomSelection", "blockMemberControl"],
    [
        (
            "DetailViewModel import",
            "import com.github.avbox.osc.player.PlaybackSession\n",
            "import com.github.avbox.osc.player.PlaybackSession\n"
            "import com.github.avbox.osc.player.WatchRoomManager // [59v1]\n",
        ),
        (
            "待处理房间目标字段",
            "    var firstsourceKey = \"\"; private set\n",
            "    var firstsourceKey = \"\"; private set\n"
            "\n"
            "    private data class PendingWatchRoom( // [59v1]\n"
            "        val sourceKey: String,\n"
            "        val vodId: String,\n"
            "        val lineFlag: String,\n"
            "        val episodeIndex: Int,\n"
            "        val episodeName: String,\n"
            "    )\n"
            "\n"
            "    private var pendingWatchRoom: PendingWatchRoom? = null // [59v1]\n",
        ),
        (
            "parseTarget 记录房间目标",
            "    private fun parseTarget(intent: Intent?): DetailNavStack.Target? {\n"
            "        val bundle = intent?.extras ?: return null\n"
            "        return DetailNavStack.Target(\n",
            "    private fun parseTarget(intent: Intent?): DetailNavStack.Target? {\n"
            "        val bundle = intent?.extras ?: return null\n"
            "        pendingWatchRoom = if (bundle.getBoolean(WatchRoomManager.EXTRA_WATCH_ROOM, false)) { // [59v1]\n"
            "            PendingWatchRoom(\n"
            "                sourceKey = bundle.getString(\"sourceKey\", \"\").orEmpty(),\n"
            "                vodId = bundle.getString(\"id\", \"\").orEmpty(),\n"
            "                lineFlag = bundle.getString(WatchRoomManager.EXTRA_WATCH_LINE, \"\").orEmpty(),\n"
            "                episodeIndex = bundle.getInt(WatchRoomManager.EXTRA_WATCH_EPISODE_INDEX, 0),\n"
            "                episodeName = bundle.getString(WatchRoomManager.EXTRA_WATCH_EPISODE_NAME, \"\").orEmpty(),\n"
            "            )\n"
            "        } else {\n"
            "            null\n"
            "        }\n"
            "        return DetailNavStack.Target(\n",
        ),
        (
            "同详情页房间目标与校验方法",
            "    private fun applyTarget(target: DetailNavStack.Target) {\n",
            "    fun applyWatchRoomIntent(intent: Intent?) { // [59v1]\n"
            "        val bundle = intent?.extras ?: return\n"
            "        if (!bundle.getBoolean(WatchRoomManager.EXTRA_WATCH_ROOM, false)) return\n"
            "        pendingWatchRoom = PendingWatchRoom(\n"
            "            sourceKey = bundle.getString(\"sourceKey\", \"\").orEmpty(),\n"
            "            vodId = bundle.getString(\"id\", \"\").orEmpty(),\n"
            "            lineFlag = bundle.getString(WatchRoomManager.EXTRA_WATCH_LINE, \"\").orEmpty(),\n"
            "            episodeIndex = bundle.getInt(WatchRoomManager.EXTRA_WATCH_EPISODE_INDEX, 0),\n"
            "            episodeName = bundle.getString(WatchRoomManager.EXTRA_WATCH_EPISODE_NAME, \"\").orEmpty(),\n"
            "        )\n"
            "        if (vodInfo != null) applyPendingWatchRoomSelection()\n"
            "    }\n"
            "\n"
            "    private fun applyPendingWatchRoomSelection() { // [59v1]\n"
            "        val pending = pendingWatchRoom ?: return\n"
            "        val info = vodInfo ?: return\n"
            "        pendingWatchRoom = null\n"
            "        val actualSource = sourceKey.ifEmpty { info.sourceKey.orEmpty() }\n"
            "        if (actualSource != pending.sourceKey || vodId != pending.vodId) {\n"
            "            WatchRoomManager.reportSyncError(\"找不到房主同一源或同一剧，已停在大厅可重试\")\n"
            "            return\n"
            "        }\n"
            "        val list = info.seriesMap?.get(pending.lineFlag)\n"
            "        if (list.isNullOrEmpty()) {\n"
            "            WatchRoomManager.reportSyncError(\"找不到房主同一线路：\" + pending.lineFlag + \"，已停在大厅可重试\")\n"
            "            return\n"
            "        }\n"
            "        val index = if (pending.episodeName.isNotEmpty()) {\n"
            "            list.indexOfFirst { it.name == pending.episodeName }\n"
            "        } else {\n"
            "            pending.episodeIndex\n"
            "        }\n"
            "        if (index !in list.indices) {\n"
            "            WatchRoomManager.reportSyncError(\"找不到房主同一集：\" + pending.episodeName + \"，已停在大厅可重试\")\n"
            "            return\n"
            "        }\n"
            "        WatchRoomManager.clearSyncError()\n"
            "        commitVodInfo(info.copy(playFlag = pending.lineFlag, playIndex = index))\n"
            "        applyPlaybackEntry(DetailPlaybackEntry.Episode)\n"
            "        WatchRoomManager.applyRemoteSoon()\n"
            "    }\n"
            "\n"
            "    private fun applyTarget(target: DetailNavStack.Target) {\n",
        ),
        (
            "详情加载后校验房间目标",
            "                _pageState.value = PageState.Ready\n"
            "                bumpRevision()\n"
            "                if (playingList.isNullOrEmpty()) {\n",
            "                _pageState.value = PageState.Ready\n"
            "                bumpRevision()\n"
            "                applyPendingWatchRoomSelection() // [59v1]\n"
            "                if (playingList.isNullOrEmpty()) {\n",
        ),
        (
            "详情空态报告房间失败",
            "    private fun enterEmpty(msg: String? = null) {\n"
            "        sendCommand(PlaybackCommand.ClearSourceSwitchTip)\n",
            "    private fun enterEmpty(msg: String? = null) {\n"
            "        if (pendingWatchRoom != null) { // [59v1]\n"
            "            pendingWatchRoom = null\n"
            "            WatchRoomManager.reportSyncError(\"找不到房主同一源或同一剧，已停在大厅可重试\")\n"
            "        }\n"
            "        sendCommand(PlaybackCommand.ClearSourceSwitchTip)\n",
        ),
        (
            "房间目标禁止换源搜索",
            "    private fun startSourceSearch() {\n"
            "        val title = searchTitle.ifEmpty { vodName.trim() }\n",
            "    private fun startSourceSearch() {\n"
            "        if (pendingWatchRoom != null) return // [59v1] 成员必须同源，不自动换源\n"
            "        val title = searchTitle.ifEmpty { vodName.trim() }\n",
        ),
        (
            "房间目标禁止 fallback 换源",
            "    private fun startFallbackIfNeeded(auto: Boolean, fromLinesExhausted: Boolean = false): Boolean {\n"
            "        val currentSource = ApiConfig.get().getSource(sourceKey)\n",
            "    private fun startFallbackIfNeeded(auto: Boolean, fromLinesExhausted: Boolean = false): Boolean {\n"
            "        if (pendingWatchRoom != null) return false // [59v1]\n"
            "        val currentSource = ApiConfig.get().getSource(sourceKey)\n",
        ),
        (
            "播放请求成员拦截与房主发布",
            "    internal fun onPlayRequested(entry: DetailPlaybackEntry) {\n"
            "        val list = vodInfo?.seriesMap?.get(vodInfo?.playFlag)\n"
            "        if (list.isNullOrEmpty()) {\n"
            "            _toastEvent.tryEmit(str(R.string.detail_no_playable_content))\n"
            "            return\n"
            "        }\n"
            "        applyPlaybackEntry(entry)\n"
            "    }\n",
            "    internal fun onPlayRequested(entry: DetailPlaybackEntry) {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        val list = vodInfo?.seriesMap?.get(vodInfo?.playFlag)\n"
            "        if (list.isNullOrEmpty()) {\n"
            "            _toastEvent.tryEmit(str(R.string.detail_no_playable_content))\n"
            "            return\n"
            "        }\n"
            "        applyPlaybackEntry(entry)\n"
            "        WatchRoomManager.scheduleOwnerPublish() // [59v1]\n"
            "    }\n",
        ),
        (
            "切集成员拦截",
            "    fun onEpisodeClick(position: Int) {\n"
            "        val info = vodInfo ?: return\n",
            "    fun onEpisodeClick(position: Int) {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        val info = vodInfo ?: return\n",
        ),
        (
            "换线路成员拦截",
            "    fun onFlagClick(flagName: String) {\n"
            "        val info = vodInfo ?: return\n",
            "    fun onFlagClick(flagName: String) {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        val info = vodInfo ?: return\n",
        ),
        (
            "倒序成员拦截",
            "    fun toggleReverse() {\n"
            "        val info = vodInfo ?: return\n",
            "    fun toggleReverse() {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        val info = vodInfo ?: return\n",
        ),
        (
            "换源成员拦截",
            "    fun switchSource(video: Movie.Video) {\n"
            "        stopPlaybackForSwitch()\n",
            "    fun switchSource(video: Movie.Video) {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        stopPlaybackForSwitch()\n",
        ),
    ],
)

# DetailActivity：同一详情页收到房间切集时不退出全屏，直接校验选集
patch_file(
    "app/src/main/java/com/github/avbox/osc/ui/DetailActivity.kt",
    ["applyWatchRoomIntent", "WatchRoomManager.EXTRA_WATCH_ROOM"],
    [
        (
            "DetailActivity import",
            "import com.github.avbox.osc.player.PlaybackService\n",
            "import com.github.avbox.osc.player.PlaybackService\n"
            "import com.github.avbox.osc.player.WatchRoomManager // [59v1]\n",
        ),
        (
            "onNewIntent 房间同页处理",
            "    override fun onNewIntent(intent: Intent) {\n"
            "        super.onNewIntent(intent)\n"
            "        setIntent(intent)\n"
            "        pendingEpisodeSync = false\n",
            "    override fun onNewIntent(intent: Intent) {\n"
            "        super.onNewIntent(intent)\n"
            "        setIntent(intent)\n"
            "        if (intent.getBooleanExtra(WatchRoomManager.EXTRA_WATCH_ROOM, false) && // [59v1]\n"
            "            vm.vodId == intent.getStringExtra(\"id\").orEmpty() &&\n"
            "            vm.sourceKey == intent.getStringExtra(\"sourceKey\").orEmpty()\n"
            "        ) {\n"
            "            vm.applyWatchRoomIntent(intent)\n"
            "            return\n"
            "        }\n"
            "        pendingEpisodeSync = false\n",
        ),
    ],
)

# 主界面浏览小房间条：覆盖在底部导航上方
patch_file(
    "app/src/main/java/com/github/avbox/osc/ui/page/MainScreen.kt",
    ["WatchRoomBar", "WatchRoomActivity.start"],
    [
        (
            "MainScreen imports",
            "import com.github.avbox.osc.ui.DramaHomeActivity\n",
            "import com.github.avbox.osc.ui.DramaHomeActivity\n"
            "import com.github.avbox.osc.ui.WatchRoomActivity // [59v1]\n"
            "import com.github.avbox.osc.ui.WatchRoomBar // [59v1]\n",
        ),
        (
            "MainScreen 小房间条",
            "            SheetHost(sheetHost)\n",
            "            WatchRoomBar( // [59v1]\n"
            "                modifier = Modifier\n"
            "                    .align(Alignment.BottomCenter)\n"
            "                    .padding(bottom = navReserve + 16.dp),\n"
            "                onClick = { WatchRoomActivity.start(context) },\n"
            "            )\n"
            "            SheetHost(sheetHost)\n",
        ),
    ],
)

# 播放器按钮：成员拦截，房主立即广播
patch_file(
    "app/src/main/java/com/github/avbox/osc/player/controller/PlayerActionsDelegate.kt",
    ["blockMemberControl", "ownerControl"],
    [
        (
            "PlayerActions import",
            "import com.github.avbox.osc.player.ExoPlayer\n",
            "import com.github.avbox.osc.player.ExoPlayer\n"
            "import com.github.avbox.osc.player.WatchRoomManager // [59v1]\n",
        ),
        (
            "下一集拦截与广播",
            "    override fun onNextClicked() {\n"
            "        host.listener?.playNext(false)\n"
            "        keepControlsAlive()\n"
            "    }\n",
            "    override fun onNextClicked() {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        host.listener?.playNext(false)\n"
            "        WatchRoomManager.scheduleOwnerPublish() // [59v1]\n"
            "        keepControlsAlive()\n"
            "    }\n",
        ),
        (
            "上一集拦截与广播",
            "    override fun onPreClicked() {\n"
            "        host.listener?.playPre()\n"
            "        keepControlsAlive()\n"
            "    }\n",
            "    override fun onPreClicked() {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        host.listener?.playPre()\n"
            "        WatchRoomManager.scheduleOwnerPublish() // [59v1]\n"
            "        keepControlsAlive()\n"
            "    }\n",
        ),
        (
            "播放暂停拦截与广播",
            "    override fun onPlayPauseClicked() {\n"
            "        if (host.state.tipVisible && !host.isInPlaybackState()) return\n"
            "        host.videoView?.togglePlay()\n"
            "        keepControlsAlive()\n"
            "    }\n",
            "    override fun onPlayPauseClicked() {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        if (host.state.tipVisible && !host.isInPlaybackState()) return\n"
            "        val willPlay = host.videoView?.isPlaying != true\n"
            "        host.videoView?.togglePlay()\n"
            "        WatchRoomManager.ownerControl( // [59v1]\n"
            "            action = if (willPlay) \"play\" else \"pause\",\n"
            "            playing = willPlay,\n"
            "        )\n"
            "        keepControlsAlive()\n"
            "    }\n",
        ),
        (
            "倍速入口拦截",
            "    override fun onSpeedClicked() {\n"
            "        keepControlsAlive()\n"
            "        host.config.showSpeedDialog()\n"
            "    }\n",
            "    override fun onSpeedClicked() {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        keepControlsAlive()\n"
            "        host.config.showSpeedDialog()\n"
            "    }\n",
        ),
        (
            "倍速长按拦截",
            "    override fun onSpeedLongClicked() {\n"
            "        keepControlsAlive()\n"
            "        host.config.applySpeed(1.0f)\n"
            "    }\n",
            "    override fun onSpeedLongClicked() {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        keepControlsAlive()\n"
            "        host.config.applySpeed(1.0f)\n"
            "    }\n",
        ),
        (
            "选集入口拦截",
            "    override fun onEpisodeClicked() {\n"
            "        host.listener?.showEpisodes()\n"
            "        keepControlsAlive()\n"
            "    }\n",
            "    override fun onEpisodeClicked() {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        host.listener?.showEpisodes()\n"
            "        keepControlsAlive()\n"
            "    }\n",
        ),
        (
            "拖动开始拦截",
            "    override fun onSeekStarted() {\n"
            "        if (!host.state.controlsVisible) applyShowBottom()\n",
            "    override fun onSeekStarted() {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        if (!host.state.controlsVisible) applyShowBottom()\n",
        ),
        (
            "拖动完成拦截与广播",
            "    override fun onSeekFinished(progress: Int) {\n"
            "        keepControlsAlive()\n",
            "    override fun onSeekFinished(progress: Int) {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        keepControlsAlive()\n",
        ),
        (
            "拖动完成广播位置",
            "        if (seekTarget >= 0) host.state.updatePosition(seekTarget)\n"
            "        host.state.updateDragging(false)\n"
            "        keySeekProgress = 0\n"
            "        host.startProgress()\n"
            "        keepControlsAlive()\n"
            "    }\n"
            "\n"
            "    override fun onSeekCancelled() {\n",
            "        if (seekTarget >= 0) host.state.updatePosition(seekTarget)\n"
            "        if (seekTarget >= 0) { // [59v1]\n"
            "            WatchRoomManager.ownerControl(\"seek\", positionMs = seekTarget.toLong())\n"
            "        }\n"
            "        host.state.updateDragging(false)\n"
            "        keySeekProgress = 0\n"
            "        host.startProgress()\n"
            "        keepControlsAlive()\n"
            "    }\n"
            "\n"
            "    override fun onSeekCancelled() {\n",
        ),
        (
            "键盘拖动拦截",
            "    override fun onSeekStep(dir: Int) {\n"
            "        val snapshot = host.progressSnapshot() ?: return\n",
            "    override fun onSeekStep(dir: Int) {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        val snapshot = host.progressSnapshot() ?: return\n",
        ),
        (
            "相对拖动拦截",
            "    override fun onSeekRelative(deltaMs: Long) {\n"
            "        val view = host.videoView ?: return\n",
            "    override fun onSeekRelative(deltaMs: Long) {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        val view = host.videoView ?: return\n",
        ),
        (
            "相对拖动广播",
            "        view.seekTo(target)\n"
            "        host.state.updatePosition(target.toInt())\n",
            "        view.seekTo(target)\n"
            "        WatchRoomManager.ownerControl(\"seek\", positionMs = target) // [59v1]\n"
            "        host.state.updatePosition(target.toInt())\n",
        ),
    ],
)

# 倍速真正落点：成员拦截，房主立即广播
patch_file(
    "app/src/main/java/com/github/avbox/osc/player/controller/PlayerConfigDelegate.kt",
    ["blockMemberControl", "ownerControl"],
    [
        (
            "PlayerConfig import",
            "import com.github.avbox.osc.R\n",
            "import com.github.avbox.osc.R\n"
            "import com.github.avbox.osc.player.WatchRoomManager // [59v1]\n",
        ),
        (
            "applySpeed 拦截与广播",
            "    fun applySpeed(value: Float) {\n"
            "        host.actions.keepControlsAlive()\n"
            "        host.listener?.updatePlayerCfg { it.put(\"sp\", value.toDouble()) }\n"
            "        host.state.updateSpeedOld(value)\n"
            "        host.videoView?.setSpeed(value)\n"
            "    }\n",
            "    fun applySpeed(value: Float) {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        host.actions.keepControlsAlive()\n"
            "        host.listener?.updatePlayerCfg { it.put(\"sp\", value.toDouble()) }\n"
            "        host.state.updateSpeedOld(value)\n"
            "        host.videoView?.setSpeed(value)\n"
            "        WatchRoomManager.ownerControl(\"rate\", speed = value.toDouble()) // [59v1]\n"
            "    }\n",
        ),
    ],
)

# 手势：双击/长按倍速/横滑 seek 拦截；竖滑音量亮度完全不动
patch_file(
    "app/src/main/java/com/github/avbox/osc/player/controller/VideoGestureActionsImpl.kt",
    ["blockMemberControl", "ownerControl"],
    [
        (
            "Gesture import",
            "import com.github.avbox.osc.player.BasePlayerView\n",
            "import com.github.avbox.osc.player.BasePlayerView\n"
            "import com.github.avbox.osc.player.WatchRoomManager // [59v1]\n",
        ),
        (
            "双击拦截与广播",
            "    override fun onDoubleTapTogglePlay() {\n"
            "        if (host.isLocked) return\n"
            "        if (!host.isInPlaybackState()) return\n"
            "        host.togglePlayFromGesture()\n"
            "    }\n",
            "    override fun onDoubleTapTogglePlay() {\n"
            "        if (host.isLocked) return\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        if (!host.isInPlaybackState()) return\n"
            "        val willPlay = host.videoView?.isPlaying != true\n"
            "        host.togglePlayFromGesture()\n"
            "        WatchRoomManager.ownerControl( // [59v1]\n"
            "            action = if (willPlay) \"play\" else \"pause\",\n"
            "            playing = willPlay,\n"
            "        )\n"
            "    }\n",
        ),
        (
            "长按倍速拦截与广播",
            "    override fun onLongPressStart() {\n"
            "        if (host.isLocked) return\n"
            "        host.state.updateSpeedOld(host.currentSpeed())\n"
            "        val boost = KV.get(KVKeys.LONG_PRESS_SPEED, KVKeys.LONG_PRESS_SPEED_DEFAULT).toFloat()\n"
            "        host.setSpeedFromGesture(boost)\n",
            "    override fun onLongPressStart() {\n"
            "        if (host.isLocked) return\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        host.state.updateSpeedOld(host.currentSpeed())\n"
            "        val boost = KV.get(KVKeys.LONG_PRESS_SPEED, KVKeys.LONG_PRESS_SPEED_DEFAULT).toFloat()\n"
            "        host.setSpeedFromGesture(boost)\n"
            "        WatchRoomManager.ownerControl(\"rate\", speed = boost.toDouble()) // [59v1]\n",
        ),
        (
            "长按结束拦截与广播",
            "    override fun onLongPressEnd() {\n"
            "        host.setSpeedFromGesture(host.state.speedOld)\n"
            "        host.state.updateSpeedBoostVisible(false)\n"
            "    }\n",
            "    override fun onLongPressEnd() {\n"
            "        if (WatchRoomManager.isMemberLocked()) return // [59v1]\n"
            "        host.setSpeedFromGesture(host.state.speedOld)\n"
            "        WatchRoomManager.ownerControl(\"rate\", speed = host.state.speedOld.toDouble()) // [59v1]\n"
            "        host.state.updateSpeedBoostVisible(false)\n"
            "    }\n",
        ),
        (
            "横滑 seek 预览拦截",
            "    override fun onSeekPreview(totalDeltaX: Float) {\n"
            "        if (host.isLocked) return\n",
            "    override fun onSeekPreview(totalDeltaX: Float) {\n"
            "        if (host.isLocked) return\n"
            "        if (WatchRoomManager.isMemberLocked()) return // [59v1]\n",
        ),
        (
            "横滑 seek 提交拦截与广播",
            "        if (host.progressSnapshot() == null) return\n"
            "        host.seekToFromGesture(target.toLong())\n"
            "        host.saveProgressFromView()\n",
            "        if (host.progressSnapshot() == null) return\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        host.seekToFromGesture(target.toLong())\n"
            "        WatchRoomManager.ownerControl(\"seek\", positionMs = target.toLong()) // [59v1]\n"
            "        host.saveProgressFromView()\n",
        ),
    ],
)

# 媒体会话：成员不能用通知/车机绕过控制锁，房主动作立即广播
patch_file(
    "app/src/main/java/com/github/avbox/osc/player/PlaybackEngine.kt",
    ["blockMemberControl", "ownerControl"],
    [
        (
            "媒体会话恢复",
            "    override fun resumeFromMediaSession() {\n"
            "        videoView.start()\n"
            "        controller.updateMusicSession()\n"
            "    }\n",
            "    override fun resumeFromMediaSession() {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        videoView.start()\n"
            "        WatchRoomManager.ownerControl(\"play\", playing = true) // [59v1]\n"
            "        controller.updateMusicSession()\n"
            "    }\n",
        ),
        (
            "媒体会话暂停",
            "    override fun pauseFromMediaSession() {\n"
            "        videoView.pause()\n"
            "        controller.updateMusicSession()\n"
            "    }\n",
            "    override fun pauseFromMediaSession() {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        videoView.pause()\n"
            "        WatchRoomManager.ownerControl(\"pause\", playing = false) // [59v1]\n"
            "        controller.updateMusicSession()\n"
            "    }\n",
        ),
        (
            "媒体会话 seek",
            "    override fun seekFromMediaSession(position: Long) {\n"
            "        videoView.seekTo(position)\n"
            "        controller.updateMusicSession()\n"
            "    }\n",
            "    override fun seekFromMediaSession(position: Long) {\n"
            "        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n"
            "        videoView.seekTo(position)\n"
            "        WatchRoomManager.ownerControl(\"seek\", positionMs = position) // [59v1]\n"
            "        controller.updateMusicSession()\n"
            "    }\n",
        ),
    ],
)

print("[59v1] 接线补丁完成")

PYEOF

mkdir -p avbox/app/src/main/java/com/github/avbox/osc/player
mkdir -p avbox/app/src/main/java/com/github/avbox/osc/ui
mkdir -p avbox/app/src/main/res/drawable

cat > avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt <<'EOF59'
package com.github.avbox.osc.player

import android.content.Context
import android.content.Intent
import android.widget.Toast
import com.github.avbox.osc.player.core.PlayState
import com.github.avbox.osc.util.AppContextHolder
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import kotlin.math.abs
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import okhttp3.Response
import okhttp3.WebSocket
import okhttp3.WebSocketListener
import org.json.JSONArray
import org.json.JSONObject

// [59v1] 观影室客户端核心：严格对齐 backend/README.md 协议。
// resume/owner token 只存本机私有 SharedPreferences，绝不进日志/UI/邀请链接。

data class WatchPlaybackInput(
    val sourceKey: String,
    val vodId: String,
    val title: String,
    val pic: String = "",
    val year: Int = 0,
    val lineFlag: String = "",
    val episodeIndex: Int = 0,
    val episodeName: String = "",
    val positionMs: Long = 0L,
    val durationMs: Long = 0L,
    val playing: Boolean = false,
    val speed: Double = 1.0,
)

data class WatchPlayback(
    val sourceKey: String,
    val vodId: String,
    val title: String,
    val pic: String,
    val year: Int,
    val lineFlag: String,
    val episodeIndex: Int,
    val episodeName: String,
    val positionMs: Long,
    val durationMs: Long,
    val playing: Boolean,
    val speed: Double,
    val seq: Long,
    val serverTimeMs: Long,
    val envelopeServerTimeMs: Long,
    val updatedBy: String,
) {
    val identityKey: String
        get() = listOf(sourceKey, vodId, lineFlag, episodeIndex.toString(), episodeName).joinToString("|")
}

data class WatchMember(
    val memberId: String,
    val nickname: String,
    val isOwner: Boolean,
    val online: Boolean,
    val ready: Boolean,
    val buffering: Boolean,
    val positionMs: Long,
    val durationMs: Long,
    val error: String?,
)

data class WatchChat(
    val id: String,
    val seq: Long,
    val kind: String,
    val memberId: String?,
    val nickname: String,
    val content: String,
    val serverTimeMs: Long,
    val durationMs: Long = 0L, // [59v5] 按住说话
    val audioBase64: String = "", // [59v5] 只保留实时广播音频，不进历史快照
)

data class WatchPublicRoom(
    val roomCode: String,
    val ownerNickname: String,
    val onlineCount: Int,
    val capacity: Int,
    val hasPassword: Boolean,
    val showTitle: Boolean,
    val title: String,
    val episodeName: String,
    val description: String = "", // [59v5] 房间简介
)

data class WatchRoomState(
    val serverUrl: String = WatchRoomManager.DEFAULT_SERVER_URL,
    val nickname: String = "",
    val roomCode: String = "",
    val capacity: Int = 8,
    val selfId: String = "",
    val isOwner: Boolean = false,
    val isPublic: Boolean = true,
    val showTitle: Boolean = false,
    val description: String = "", // [59v5] 房间简介
    val connected: Boolean = false,
    val connecting: Boolean = false,
    val members: List<WatchMember> = emptyList(),
    val playback: WatchPlayback? = null,
    val chats: List<WatchChat> = emptyList(),
    val unread: Int = 0,
    val error: String? = null,
    val syncError: String? = null,
    val panelRequested: Boolean = false,
) {
    val inRoom: Boolean get() = roomCode.isNotEmpty()
    val onlineCount: Int get() = members.count { it.online }
}

object WatchRoomManager {
    const val DEFAULT_SERVER_URL = "https://harbox-watch-room.pages.dev"
    const val EXTRA_WATCH_ROOM = "watchRoom"
    const val EXTRA_WATCH_LINE = "watchLine"
    const val EXTRA_WATCH_EPISODE_INDEX = "watchEpisodeIndex"
    const val EXTRA_WATCH_EPISODE_NAME = "watchEpisodeName"

    private const val PREFS = "watch_room_private"
    private const val KEY_SERVER = "server_url"
    private const val KEY_NICKNAME = "nickname"
    private const val KEY_ROOM = "room_code"
    private const val KEY_MEMBER = "member_id"
    private const val KEY_RESUME = "resume_token"
    private const val KEY_OWNER = "owner_token"
    private const val KEY_IS_OWNER = "is_owner"

    private val _state = MutableStateFlow(WatchRoomState())
    val state: StateFlow<WatchRoomState> = _state.asStateFlow()

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val requestSeq = AtomicInteger(0)
    private val client = OkHttpClient.Builder()
        .connectTimeout(10, TimeUnit.SECONDS)
        .readTimeout(15, TimeUnit.SECONDS)
        .writeTimeout(10, TimeUnit.SECONDS)
        .pingInterval(20, TimeUnit.SECONDS)
        .build()

    @Volatile private var initialized = false
    @Volatile private var socket: WebSocket? = null
    @Volatile private var socketGeneration = 0
    @Volatile private var intentionalClose = false
    @Volatile private var joinedOnce = false
    @Volatile private var chatVisible = false
    @Volatile private var resumeToken: String = ""
    @Volatile private var ownerToken: String = ""
    @Volatile private var serverOffsetMs: Long = 0L
    @Volatile private var bestRttMs: Long = Long.MAX_VALUE // [59v29] 时钟偏移只认最小往返样本
    @Volatile private var offsetUpdatedAtMs: Long = 0L // [59v29]
    @Volatile private var lastSeekAtMs: Long = 0L // [59v29] seek 冷却，防频繁跳
    @Volatile private var lastSeq: Long = Long.MIN_VALUE
    @Volatile private var lastNavigationIdentity: String = ""
    @Volatile private var ownerPublishArmed = false
    @Volatile private var reconnectAttempt = 0
    @Volatile private var lastBlockToastAt = 0L

    private var reconnectJob: Job? = null
    private var periodicJob: Job? = null
    private var ownerPublishJob: Job? = null
    private var correctionJob: Job? = null

    fun ensureInit(context: Context? = AppContextHolder.context()) {
        val ctx = context?.applicationContext ?: return
        if (!initialized) {
            initialized = true
            val prefs = prefs(ctx)
            resumeToken = prefs.getString(KEY_RESUME, "").orEmpty()
            ownerToken = prefs.getString(KEY_OWNER, "").orEmpty()
            _state.update {
                it.copy(
                    serverUrl = DEFAULT_SERVER_URL, // [59v2] 内置固定，忽略旧保存值
                    nickname = prefs.getString(KEY_NICKNAME, "").orEmpty(),
                    roomCode = prefs.getString(KEY_ROOM, "").orEmpty(),
                    selfId = prefs.getString(KEY_MEMBER, "").orEmpty(),
                    isOwner = prefs.getBoolean(KEY_IS_OWNER, false),
                )
            }
            startPeriodic()
        }
        val current = _state.value
        if (current.roomCode.isNotEmpty() && resumeToken.isNotEmpty() &&
            socket == null && !current.connecting && !current.connected
        ) {
            connect(ctx, current.roomCode, joinPayload(resume = true))
        }
    }

    fun configureServer(context: Context, rawUrl: String): Boolean {
        ensureInit(context)
        val url = DEFAULT_SERVER_URL // [59v2] 不接受页面改写服务器
        if (normalizeServerUrl(url) == null) {
            setError("观影室服务器配置异常")
            return false
        }
        prefs(context).edit().putString(KEY_SERVER, url).apply()
        _state.update { it.copy(serverUrl = url, error = null) }
        return true
    }

    fun createRoom(
        context: Context,
        nickname: String,
        password: String,
        initialPlayback: WatchPlaybackInput?,
        isPublic: Boolean = true,
        showTitle: Boolean = false,
        description: String = "",
    ) {
        ensureInit(context)
        val cleanNickname = nickname.trim().take(24)
        if (cleanNickname.isEmpty()) {
            setError("请填写昵称")
            return
        }
        val server = usableServer() ?: return
        saveNickname(context, cleanNickname)
        _state.update { it.copy(connecting = true, error = null, syncError = null) }
        scope.launch {
            val result = withContext(Dispatchers.IO) {
                runCatching {
                    val body = JSONObject()
                        .put("nickname", cleanNickname)
                        .put("isPublic", isPublic)
                        .put("showTitle", showTitle)
                        .put("description", description.trim().take(80)) // [59v5]
                    if (password.isNotEmpty()) body.put("password", password.take(64))
                    if (initialPlayback != null) body.put("playback", playbackInputJson(initialPlayback))
                    val request = Request.Builder()
                        .url(server + "/api/rooms")
                        .post(body.toString().toRequestBody("application/json; charset=utf-8".toMediaType()))
                        .build()
                    client.newCall(request).execute().use { response ->
                        val text = response.body?.string().orEmpty()
                        val json = if (text.isBlank()) JSONObject() else JSONObject(text)
                        if (!response.isSuccessful) {
                            throw IllegalStateException(errorMessage(json, "创建房间失败（HTTP ${response.code}）"))
                        }
                        json
                    }
                }
            }
            result.onSuccess { json ->
                val code = json.optStringClean("roomCode").uppercase()
                val session = json.optJSONObject("session")
                resumeToken = session?.optStringClean("resumeToken").orEmpty()
                ownerToken = session?.optStringClean("ownerToken").orEmpty()
                val memberId = session?.optStringClean("memberId").orEmpty()
                if (code.isEmpty() || resumeToken.isEmpty()) {
                    _state.update { it.copy(connecting = false, error = "创建房间失败：服务端返回不完整") }
                    return@onSuccess
                }
                joinedOnce = false
                lastSeq = Long.MIN_VALUE
                lastNavigationIdentity = ""
                ownerPublishArmed = false
                _state.update {
                    it.copy(
                        roomCode = code,
                        selfId = memberId,
                        isOwner = true,
                        isPublic = json.optBoolean("isPublic", isPublic),
                        showTitle = json.optBoolean("showTitle", showTitle),
                        description = json.optStringClean("description"),
                        connected = false,
                        connecting = true,
                        members = emptyList(),
                        playback = null,
                        chats = emptyList(),
                        unread = 0,
                        error = null,
                        syncError = null,
                    )
                }
                saveSession(context)
                json.optJSONObject("snapshot")?.let { applySnapshot(it) }
                connect(context, code, joinPayload(resume = true))
            }.onFailure { error ->
                _state.update {
                    it.copy(connecting = false, error = error.message ?: "创建房间失败")
                }
            }
        }
    }

    fun joinRoom(context: Context, roomCode: String, nickname: String, password: String) {
        ensureInit(context)
        val code = roomCode.trim()
        val cleanNickname = nickname.trim().take(24)
        if (!code.matches(Regex("[0-9]{6}"))) { // [59v3]
            setError("房间码应为 6 位数字")
            return
        }
        if (cleanNickname.isEmpty()) {
            setError("请填写昵称")
            return
        }
        usableServer() ?: return
        saveNickname(context, cleanNickname)
        resumeToken = ""
        ownerToken = ""
        joinedOnce = false
        lastSeq = Long.MIN_VALUE
        lastNavigationIdentity = ""
        ownerPublishArmed = false
        _state.update {
            it.copy(
                roomCode = code,
                selfId = "",
                isOwner = false,
                description = "",
                connected = false,
                connecting = true,
                members = emptyList(),
                playback = null,
                chats = emptyList(),
                unread = 0,
                error = null,
                syncError = null,
            )
        }
        val payload = JSONObject()
            .put("type", "room.join")
            .put("nickname", cleanNickname)
            .put("requestId", nextRequestId("join"))
        if (password.isNotEmpty()) payload.put("password", password.take(64))
        connect(context, code, payload)
    }

    fun fetchPublicRooms(onResult: (List<WatchPublicRoom>, String?) -> Unit) {
        val server = usableServer() ?: run {
            onResult(emptyList(), _state.value.error)
            return
        }
        scope.launch {
            val result = withContext(Dispatchers.IO) {
                runCatching {
                    val request = Request.Builder().url(server + "/api/public-rooms").get().build()
                    client.newCall(request).execute().use { response ->
                        val text = response.body?.string().orEmpty()
                        val json = if (text.isBlank()) JSONObject() else JSONObject(text)
                        if (!response.isSuccessful) {
                            throw IllegalStateException(errorMessage(json, "公开房间加载失败（HTTP ${response.code}）"))
                        }
                        val rooms = json.optJSONArray("rooms") ?: JSONArray()
                        buildList {
                            for (i in 0 until rooms.length()) {
                                val room = rooms.optJSONObject(i) ?: continue
                                val code = room.optStringClean("roomCode")
                                if (code.isEmpty()) continue
                                add(
                                    WatchPublicRoom(
                                        roomCode = code,
                                        ownerNickname = room.optStringClean("ownerNickname").ifEmpty { "房主" },
                                        onlineCount = room.optInt("onlineCount", 0),
                                        capacity = room.optInt("capacity", 8),
                                        hasPassword = room.optBoolean("hasPassword", false),
                                        showTitle = room.optBoolean("showTitle", false),
                                        title = room.optStringClean("title"),
                                        episodeName = room.optStringClean("episodeName"),
                                        description = room.optStringClean("description"),
                                    ),
                                )
                            }
                        }
                    }
                }
            }
            result.onSuccess { onResult(it, null) }
                .onFailure { onResult(emptyList(), it.message ?: "公开房间加载失败") }
        }
    }

    fun setVisibility(context: Context, isPublic: Boolean? = null, showTitle: Boolean? = null, description: String? = null) { // [59v5]
        ensureInit(context)
        val current = _state.value
        if (!current.isOwner || current.roomCode.isEmpty() || ownerToken.isEmpty()) return
        val server = usableServer() ?: return
        scope.launch {
            val result = withContext(Dispatchers.IO) {
                runCatching {
                    val body = JSONObject().put("ownerToken", ownerToken)
                    if (isPublic != null) body.put("isPublic", isPublic)
                    if (showTitle != null) body.put("showTitle", showTitle)
                    if (description != null) body.put("description", description.trim().take(80))
                    val request = Request.Builder()
                        .url(server + "/api/rooms/" + current.roomCode + "/visibility")
                        .post(body.toString().toRequestBody("application/json; charset=utf-8".toMediaType()))
                        .build()
                    client.newCall(request).execute().use { response ->
                        val text = response.body?.string().orEmpty()
                        val json = if (text.isBlank()) JSONObject() else JSONObject(text)
                        if (!response.isSuccessful) {
                            throw IllegalStateException(errorMessage(json, "公开状态修改失败（HTTP ${response.code}）"))
                        }
                        json.optJSONObject("room")
                    }
                }
            }
            result.onSuccess { room ->
                _state.update {
                    it.copy(
                        isPublic = room?.optBoolean("isPublic", isPublic ?: it.isPublic) ?: (isPublic ?: it.isPublic),
                        showTitle = room?.optBoolean("showTitle", showTitle ?: it.showTitle) ?: (showTitle ?: it.showTitle),
                        description = room?.optStringClean("description") ?: (description?.trim()?.take(80) ?: it.description),
                        error = null,
                    )
                }
            }.onFailure { error ->
                _state.update { it.copy(error = error.message ?: "公开状态修改失败") }
            }
        }
    }

    fun leaveRoom() {
        val wasInRoom = _state.value.inRoom
        if (!wasInRoom) return
        send(JSONObject().put("type", "room.leave"))
        clearLocalRoom("已离开房间")
    }

    fun dissolveRoom() {
        if (!_state.value.isOwner) return
        send(JSONObject().put("type", "room.dissolve"))
        clearLocalRoom("房间已解散")
    }

    fun transferOwner(memberId: String) {
        if (!_state.value.isOwner || memberId.isEmpty()) return
        send(
            JSONObject()
                .put("type", "room.transfer")
                .put("memberId", memberId),
        )
    }

    fun sendChat(kind: String, content: String) {
        val clean = content.trim()
        if (clean.isEmpty() || !_state.value.connected) return
        val safeKind = if (kind == "emoji") "emoji" else "text"
        send(
            JSONObject()
                .put("type", "chat.send")
                .put("kind", safeKind)
                .put("content", clean.take(if (safeKind == "emoji") 32 else 500)),
        )
    }

    fun sendVoice(durationMs: Long, audioBase64: String): Boolean { // [59v5] 按住说话
        if (!_state.value.connected) return false
        if (durationMs !in 500L..30_000L) return false
        if (audioBase64.length !in 100..90_000) return false
        send(
            JSONObject()
                .put("type", "chat.send")
                .put("kind", "voice")
                .put("durationMs", durationMs)
                .put("audioFormat", "amr")
                .put("audioBase64", audioBase64),
        )
        return true
    }

    fun clearError() { // [59v6] 切页签时清残留错误
        if (_state.value.error != null) _state.update { it.copy(error = null) }
    }

    fun requestSnapshot() {
        send(JSONObject().put("type", "room.snapshot"))
    }

    fun setChatVisible(visible: Boolean) {
        chatVisible = visible
        if (visible) _state.update { it.copy(unread = 0) }
    }

    fun requestPanel() {
        if (_state.value.inRoom) {
            _state.update { it.copy(panelRequested = true, unread = 0) }
        }
    }

    fun clearPanelRequest() {
        _state.update { it.copy(panelRequested = false) }
    }

    fun isMemberLocked(): Boolean {
        val current = _state.value
        return current.inRoom && !current.isOwner
    }

    fun blockMemberControl(): Boolean {
        if (!isMemberLocked()) return false
        val now = System.currentTimeMillis()
        if (now - lastBlockToastAt > 1500L) {
            lastBlockToastAt = now
            AppContextHolder.context()?.let { ctx ->
                Toast.makeText(ctx, "观影室成员不能控制播放", Toast.LENGTH_SHORT).show()
            }
        }
        return true
    }

    fun ownerControl(
        action: String,
        positionMs: Long? = null,
        playing: Boolean? = null,
        speed: Double? = null,
    ) {
        val current = _state.value
        if (!current.inRoom || !current.isOwner || !current.connected) return
        ownerPublishArmed = true
        val local = localPlaybackInput()
        val authoritative = current.playback
        if (local == null) {
            scheduleOwnerPublish(700L)
            return
        }
        if (authoritative == null || !sameIdentity(local, authoritative)) {
            if (action == "episode" || action == "line" || action == "change") {
                scheduleOwnerPublish(700L)
            } else {
                publishOwnerPlayback(local, forceSet = true)
            }
            return
        }
        val message = JSONObject()
            .put("type", "playback.control")
            .put("action", action)
            // [59v30] 本地位置读到 0（准备中）时用权威位置兜底，不把成员拉回片头。
            .put(
                "positionMs",
                positionMs ?: if (local.positionMs <= 0L && local.durationMs <= 0L) {
                    authoritative.positionMs
                } else {
                    local.positionMs
                },
            )
            .put("durationMs", local.durationMs)
            .put("playing", playing ?: local.playing)
            .put("speed", safeSpeed(speed ?: local.speed))
        if (action == "episode" || action == "line" || action == "change" || action == "update") {
            putIdentity(message, local)
        }
        send(message)
    }

    fun scheduleOwnerPublish(delayMs: Long = 700L) {
        val current = _state.value
        if (!current.inRoom || !current.isOwner) return
        ownerPublishArmed = true
        ownerPublishJob?.cancel()
        ownerPublishJob = scope.launch {
            delay(delayMs)
            publishOwnerIfNeeded(forceIdentity = true)
        }
    }

    fun reportSyncError(message: String) {
        if (!_state.value.inRoom || _state.value.isOwner) return
        _state.update { it.copy(syncError = message) }
        sendMemberStatus(error = message)
    }

    fun clearSyncError() {
        if (_state.value.syncError != null) {
            _state.update { it.copy(syncError = null) }
        }
    }

    fun retrySync() {
        val playback = _state.value.playback ?: return
        _state.update { it.copy(syncError = null) }
        lastNavigationIdentity = ""
        navigateOrCorrect(playback, force = true)
        requestSnapshot()
    }

    // [59v26] 大厅/小条“进入播放”入口：把正在跟随的详情页拉回前台看画面。
    fun enterPlayback() {
        val playback = _state.value.playback ?: return
        _state.update { it.copy(syncError = null) }
        lastNavigationIdentity = ""
        navigateOrCorrect(playback, force = true)
    }

    fun applyRemoteSoon() {
        correctionJob?.cancel()
        correctionJob = scope.launch {
            for (wait in listOf(300L, 900L, 1800L)) {
                delay(wait)
                val playback = _state.value.playback ?: return@launch
                if (!_state.value.isOwner) correctMemberPlayback(playback)
            }
        }
    }

    private fun connect(context: Context, roomCode: String, joinPayload: JSONObject) {
        val server = usableServer() ?: return
        intentionalClose = false
        reconnectJob?.cancel()
        val generation = ++socketGeneration
        socket?.close(1000, "reconnect")
        socket = null
        _state.update { it.copy(connecting = true, connected = false) }
        val wsBase = when {
            server.startsWith("https://") -> "wss://" + server.removePrefix("https://")
            server.startsWith("http://") -> "ws://" + server.removePrefix("http://")
            else -> server
        }
        val request = Request.Builder()
            .url(wsBase + "/api/rooms/" + roomCode + "/ws")
            .build()
        socket = client.newWebSocket(request, object : WebSocketListener() {
            override fun onOpen(webSocket: WebSocket, response: Response) {
                if (generation != socketGeneration) return
                webSocket.send(joinPayload.toString())
            }

            override fun onMessage(webSocket: WebSocket, text: String) {
                if (generation != socketGeneration) return
                scope.launch { handleMessage(context, text) }
            }

            override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) {
                if (generation != socketGeneration) return
                scope.launch { handleSocketClosed(context, t.message ?: "连接失败") }
            }

            override fun onClosed(webSocket: WebSocket, code: Int, reason: String) {
                if (generation != socketGeneration) return
                scope.launch { handleSocketClosed(context, reason.ifEmpty { "连接已关闭" }) }
            }
        })
    }

    private fun handleSocketClosed(context: Context, reason: String) {
        socket = null
        if (intentionalClose || !_state.value.inRoom) return
        _state.update { it.copy(connected = false, connecting = false) }
        if (resumeToken.isNotEmpty() && (joinedOnce || _state.value.selfId.isNotEmpty())) {
            reconnectAttempt += 1
            val wait = minOf(15_000L, 2_000L shl minOf(reconnectAttempt - 1, 3))
            _state.update {
                it.copy(connecting = true, error = "连接已断开，正在重连")
            }
            reconnectJob?.cancel()
            reconnectJob = scope.launch {
                delay(wait)
                if (_state.value.inRoom && resumeToken.isNotEmpty() && socket == null) {
                    connect(context, _state.value.roomCode, joinPayload(resume = true))
                }
            }
        } else {
            _state.update {
                it.copy(error = if (it.error.isNullOrEmpty()) reason else it.error)
            }
        }
    }

    private fun handleMessage(context: Context, text: String) {
        val json = runCatching { JSONObject(text) }.getOrNull() ?: return
        val type = json.optStringClean("type")
        val serverTime = json.optLong("serverTimeMs", 0L)
        if (serverTime > 0L && type != "pong") {
            // 普通消息只能近似估算；pong 会用往返中点再校准。
            if (serverOffsetMs == 0L) {
                serverOffsetMs = serverTime - System.currentTimeMillis()
            }
        }
        when (type) {
            "room.snapshot" -> {
                joinedOnce = true
                reconnectAttempt = 0
                applySnapshot(json)
                saveSession(context)
            }
            "room.updated",
            "room.member_joined", "room.member_reconnected",
            "room.member_disconnected", "room.member_left",
            "room.owner_disconnected", "room.owner_transferred" -> {
                applyRoomAndMembers(json)
                if (type == "room.owner_transferred") {
                    val ownerId = json.optStringClean("ownerId")
                    val selfId = _state.value.selfId
                    _state.update { it.copy(isOwner = ownerId.isNotEmpty() && ownerId == selfId) }
                    saveSession(context)
                }
            }
            "room.member_updated" -> {
                json.optJSONObject("member")?.let { memberJson ->
                    val member = parseMember(memberJson)
                    _state.update { current ->
                        val members = current.members.map {
                            if (it.memberId == member.memberId) member else it
                        }
                        current.copy(members = members)
                    }
                }
            }
            "room.owner_token" -> {
                val token = json.optStringClean("ownerToken")
                if (token.isNotEmpty()) ownerToken = token
                _state.update { it.copy(isOwner = true) }
                saveSession(context)
            }
            "room.left" -> clearLocalRoom("已离开房间")
            "room.dissolved" -> clearLocalRoom("房间已解散或过期")
            "playback.updated" -> {
                val playback = parsePlayback(json.optJSONObject("playback"), serverTime) ?: return
                acceptPlayback(playback)
            }
            "chat.message" -> {
                val chat = parseChat(json.optJSONObject("message")) ?: return
                _state.update { current ->
                    if (current.chats.any { it.id == chat.id }) {
                        current
                    } else {
                        current.copy(
                            chats = trimVoiceAudio((current.chats + chat).takeLast(100)),
                            unread = if (!chatVisible && chat.memberId != current.selfId) {
                                current.unread + 1
                            } else {
                                current.unread
                            },
                        )
                    }
                }
            }
            "ack" -> {
                val playback = parsePlayback(json.optJSONObject("playback"), serverTime)
                if (playback != null && playback.seq >= lastSeq) {
                    lastSeq = playback.seq
                    _state.update { it.copy(playback = playback) }
                }
            }
            "error" -> handleError(context, json)
            "pong" -> {
                val sentAt = json.optLong("clientSentAt", 0L)
                if (sentAt > 0L && serverTime > 0L) {
                    // [59v29] 只认最小往返样本的偏移，网络抖动样本会把目标位置估偏。
                    val nowMs = System.currentTimeMillis()
                    val rtt = nowMs - sentAt
                    if (rtt in 0..bestRttMs || nowMs - offsetUpdatedAtMs > 60_000L) {
                        bestRttMs = rtt
                        offsetUpdatedAtMs = nowMs
                        serverOffsetMs = serverTime - (sentAt + nowMs) / 2L
                    }
                }
            }
        }
    }

    private fun handleError(context: Context, json: JSONObject) {
        val code = json.optStringClean("code")
        val message = when (code) {
            "ROOM_NOT_FOUND" -> "房间不存在或已过期"
            "ROOM_FULL" -> "房间已满（最多 8 人）"
            "PASSWORD_WRONG" -> "房间密码错误"
            "RATE_LIMITED" -> "操作太频繁，请稍后再试"
            "FORBIDDEN" -> "只有房主可以这样操作"
            "SESSION_INVALID" -> "成员会话已失效，请重新加入"
            "NO_PLAYBACK" -> "房主尚未选择要播放的剧集"
            else -> json.optStringClean("message").ifEmpty { "观影室请求失败" }
        }
        if (code == "SESSION_INVALID") {
            resumeToken = ""
            ownerToken = ""
            prefs(context).edit()
                .remove(KEY_ROOM)
                .remove(KEY_MEMBER)
                .remove(KEY_RESUME)
                .remove(KEY_OWNER)
                .remove(KEY_IS_OWNER)
                .apply()
            intentionalClose = true
            socket?.close(1000, "session invalid")
            socket = null
            _state.update {
                it.copy(
                    roomCode = "",
                    selfId = "",
                    isOwner = false,
                    connected = false,
                    connecting = false,
                    members = emptyList(),
                    playback = null,
                    chats = emptyList(),
                    error = message,
                )
            }
            return
        }
        val joining = !joinedOnce && _state.value.connecting
        _state.update {
            it.copy(
                connecting = if (joining) false else it.connecting,
                error = message,
            )
        }
        if (joining && resumeToken.isEmpty()) {
            intentionalClose = true
            socket?.close(1000, "join failed")
            socket = null
            _state.update { it.copy(roomCode = "", connected = false) }
        }
    }

    private fun applySnapshot(json: JSONObject) {
        val room = json.optJSONObject("room")
        val self = json.optJSONObject("self")
        val session = self?.optJSONObject("session")
        val sessionResume = session?.optStringClean("resumeToken").orEmpty()
        val sessionOwner = session?.optStringClean("ownerToken").orEmpty()
        if (sessionResume.isNotEmpty()) resumeToken = sessionResume
        if (sessionOwner.isNotEmpty()) ownerToken = sessionOwner
        val members = parseMembers(json.optJSONArray("members"))
        val oldAudio = _state.value.chats
            .filter { it.audioBase64.isNotEmpty() }
            .associate { it.id to it.audioBase64 }
        val chats = trimVoiceAudio(parseChats(json.optJSONArray("chats")).map { chat ->
            if (chat.audioBase64.isEmpty() && oldAudio.containsKey(chat.id)) {
                chat.copy(audioBase64 = oldAudio.getValue(chat.id))
            } else {
                chat
            }
        })
        val playback = parsePlayback(
            json.optJSONObject("playback"),
            json.optLong("serverTimeMs", 0L),
        )
        if (playback != null && playback.seq >= lastSeq) lastSeq = playback.seq
        _state.update { current ->
            current.copy(
                roomCode = room?.optStringClean("roomCode")?.uppercase()
                    ?.ifEmpty { current.roomCode } ?: current.roomCode,
                capacity = room?.optInt("capacity", current.capacity) ?: current.capacity,
                selfId = self?.optStringClean("memberId")?.ifEmpty { current.selfId }
                    ?: current.selfId,
                isOwner = self?.optBoolean("isOwner", current.isOwner) ?: current.isOwner,
                isPublic = room?.optBoolean("isPublic", current.isPublic) ?: current.isPublic,
                showTitle = room?.optBoolean("showTitle", current.showTitle) ?: current.showTitle,
                description = room?.optStringClean("description") ?: current.description,
                connected = true,
                connecting = false,
                members = members,
                playback = playback ?: current.playback,
                chats = chats,
                error = null,
            )
        }
        if (playback != null && !_state.value.isOwner) {
            navigateOrCorrect(playback, force = false)
        }
    }

    private fun applyRoomAndMembers(json: JSONObject) {
        val room = json.optJSONObject("room")
        val members = parseMembers(json.optJSONArray("members"))
        _state.update { current ->
            current.copy(
                capacity = room?.optInt("capacity", current.capacity) ?: current.capacity,
                isPublic = room?.optBoolean("isPublic", current.isPublic) ?: current.isPublic,
                showTitle = room?.optBoolean("showTitle", current.showTitle) ?: current.showTitle,
                description = room?.optStringClean("description") ?: current.description,
                members = if (members.isEmpty()) current.members else members,
            )
        }
    }

    private fun acceptPlayback(playback: WatchPlayback) {
        if (playback.seq < lastSeq) return
        lastSeq = playback.seq
        _state.update { it.copy(playback = playback) }
        if (!_state.value.isOwner) {
            navigateOrCorrect(playback, force = false)
        }
    }

    private fun navigateOrCorrect(playback: WatchPlayback, force: Boolean) {
        val local = localPlaybackInput()
        // [59v26] force 时本地已在播同一集也要重进详情页：成员退回大厅/首页后只有声音没画面，
        // 不能只纠偏不导航。
        if (!force && local != null && sameIdentity(local, playback)) {
            clearSyncError()
            correctMemberPlayback(playback)
            return
        }
        if (!force && !playback.playing && playback.positionMs <= 1000L) return
        if (!force && lastNavigationIdentity == playback.identityKey) {
            // [59v30] 已导航过同一集不再重复跳页，但纠偏不能停，否则差几分钟没人拉回。
            correctMemberPlayback(playback)
            return
        }
        val context = AppContextHolder.context() ?: return
        lastNavigationIdentity = playback.identityKey
        val intent = Intent()
            .setClassName(context.packageName, "com.github.avbox.osc.ui.DetailActivity")
            .putExtra("id", playback.vodId)
            .putExtra("sourceKey", playback.sourceKey)
            .putExtra("title", playback.title)
            .putExtra("picture", playback.pic)
            .putExtra(EXTRA_WATCH_ROOM, true)
            .putExtra(EXTRA_WATCH_LINE, playback.lineFlag)
            .putExtra(EXTRA_WATCH_EPISODE_INDEX, playback.episodeIndex)
            .putExtra(EXTRA_WATCH_EPISODE_NAME, playback.episodeName)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP) // [59v26] 拉回已有详情页，不让大厅压在上面
        runCatching { context.startActivity(intent) }
            .onFailure {
                reportSyncError("无法打开房主正在播放的剧集，请重试")
            }
        applyRemoteSoon()
    }

    private fun correctMemberPlayback(playback: WatchPlayback) {
        val engine = PlaybackService.peek() ?: return
        val local = localPlaybackInput() ?: return
        if (!sameIdentity(local, playback)) return
        val player = engine.player()
        val estimatedServerNow = System.currentTimeMillis() + serverOffsetMs
        var target = playback.positionMs
        if (playback.playing) {
            // 后端 positionMs 已外推到信封 serverTimeMs，不能再减 playback.serverTimeMs。
            target += ((estimatedServerNow - playback.envelopeServerTimeMs) * playback.speed).toLong()
        }
        if (target < 0L) target = 0L
        if (playback.durationMs > 0L && target > playback.durationMs) {
            target = playback.durationMs
        }
        val diff = target - player.currentPosition
        val buffering = player.playState == PlayState.BUFFERING
        if (!playback.playing) {
            player.setSpeed(playback.speed.toFloat())
            if (abs(diff) > 800L) player.seekTo(target)
            if (player.isPlaying) player.pause()
            return
        }
        if (!player.isPlaying && player.playState != PlayState.BUFFERING) {
            player.resume()
        }
        // [59v29] 缓冲中不 seek 不变速，等缓冲结束再纠偏，免得越跳越卡。
        // [59v30] 但偏差超 6 秒（中途加入/重连差几分钟）缓冲中也要 seek 对齐，
        // 否则成员卡在缓冲态时永远不纠偏；seekTo 在 BUFFERING 态是允许的。
        if (buffering && abs(diff) <= 6000L) {
            player.setSpeed(playback.speed.toFloat())
            return
        }
        when {
            // [59v29] 偏差超 1.8 秒直接 seek 对齐；4 秒冷却防频繁跳，超 6 秒不等冷却。
            abs(diff) > 1800L &&
                (System.currentTimeMillis() - lastSeekAtMs > 4000L || abs(diff) > 6000L) -> {
                lastSeekAtMs = System.currentTimeMillis()
                player.seekTo(target)
                player.setSpeed(playback.speed.toFloat())
            }
            // [59v29] 平滑追赶按偏差比例放大（旧固定 ±8% 时 2 秒偏差要 25 秒才追平）。
            abs(diff) > 250L -> {
                val adjust = (abs(diff) / 4000.0).coerceIn(0.06, 0.25)
                val factor = if (diff > 0L) 1.0 + adjust else 1.0 - adjust
                player.setSpeed((playback.speed * factor).toFloat())
            }
            else -> player.setSpeed(playback.speed.toFloat())
        }
    }

    private fun startPeriodic() {
        if (periodicJob?.isActive == true) return
        periodicJob = scope.launch {
            var tick = 0
            while (isActive) {
                delay(1000L) // [59v29] 本地纠偏 1 秒一次（不发网络），上报仍 2 秒一次
                tick += 1
                val current = _state.value
                if (!current.inRoom || !current.connected) continue
                if (tick % 10 == 0) {
                    send(
                        JSONObject()
                            .put("type", "ping")
                            .put("clientSentAt", System.currentTimeMillis()),
                    )
                }
                if (current.isOwner) {
                    if (tick % 2 == 0) publishOwnerIfNeeded(forceIdentity = false)
                } else {
                    current.playback?.let { correctMemberPlayback(it) }
                    if (tick % 2 == 0) sendMemberStatus(error = current.syncError)
                }
            }
        }
    }

    private fun publishOwnerIfNeeded(forceIdentity: Boolean) {
        val current = _state.value
        if (!current.inRoom || !current.isOwner || !current.connected) return
        val local = localPlaybackInput() ?: return
        val authoritative = current.playback
        if (authoritative == null || !sameIdentity(local, authoritative)) {
            val shouldPublish = forceIdentity || ownerPublishArmed ||
                (local.playing && (authoritative == null || authoritative.playing))
            if (shouldPublish) publishOwnerPlayback(local, forceSet = true)
            return
        }
        // [59v30] 房主切集/重连准备中 currentPosition/duration 读到 0 时不上报，
        // 免得把权威进度覆盖成 0、成员被拉回片头差几分钟。
        if (local.positionMs <= 0L && local.durationMs <= 0L &&
            authoritative.positionMs > 5000L
        ) {
            return
        }
        send(
            JSONObject()
                .put("type", "playback.sync")
                .put("positionMs", local.positionMs)
                .put("durationMs", local.durationMs)
                .put("playing", local.playing)
                .put("speed", safeSpeed(local.speed)),
        )
    }

    private fun publishOwnerPlayback(local: WatchPlaybackInput, forceSet: Boolean) {
        if (forceSet) {
            send(
                JSONObject()
                    .put("type", "playback.set")
                    .put("playback", playbackInputJson(local)),
            )
        } else {
            send(
                JSONObject()
                    .put("type", "playback.sync")
                    .put("positionMs", local.positionMs)
                    .put("durationMs", local.durationMs)
                    .put("playing", local.playing)
                    .put("speed", safeSpeed(local.speed)),
            )
        }
    }

    private fun sendMemberStatus(error: String?) {
        val current = _state.value
        if (!current.inRoom || !current.connected) return
        val playback = current.playback
        val local = localPlaybackInput()
        val engine = PlaybackService.peek()
        val player = engine?.player()
        val identityMatches = playback != null && local != null && sameIdentity(local, playback)
        val ready = identityMatches && player != null && when (player.playState) {
            PlayState.PREPARED, PlayState.PLAYING, PlayState.PAUSED, PlayState.BUFFERED -> true
            else -> false
        }
        val message = JSONObject()
            .put("type", "member.status")
            .put("ready", ready)
            .put("buffering", player?.playState == PlayState.BUFFERING)
            .put("positionMs", player?.currentPosition ?: 0L)
            .put("durationMs", player?.duration ?: 0L)
        if (error.isNullOrEmpty()) {
            message.put("error", JSONObject.NULL)
        } else {
            message.put("error", error.take(200))
        }
        send(message)
    }

    private fun localPlaybackInput(): WatchPlaybackInput? {
        val engine = PlaybackService.peek() ?: return null
        val controller = engine.controller()
        val vod = controller.vod() ?: return null
        val player = engine.player()
        val selection = controller.selection.value
        val lineFlag = selection.flag ?: vod.playFlag.orEmpty()
        val episodeIndex = selection.index
        val episodeName = vod.seriesMap?.get(lineFlag)?.getOrNull(episodeIndex)?.name.orEmpty()
        val sourceKey = controller.sourceKey().ifEmpty { vod.sourceKey.orEmpty() }
        val vodId = vod.id.orEmpty()
        if (sourceKey.isEmpty() || vodId.isEmpty()) return null
        return WatchPlaybackInput(
            sourceKey = sourceKey,
            vodId = vodId,
            title = vod.name.orEmpty(),
            pic = vod.pic.orEmpty(),
            year = vod.year,
            lineFlag = lineFlag,
            episodeIndex = episodeIndex,
            episodeName = episodeName,
            positionMs = player.currentPosition.coerceAtLeast(0L),
            durationMs = player.duration.coerceAtLeast(0L),
            playing = player.isPlaying,
            speed = player.speed.toDouble(),
        )
    }

    private fun sameIdentity(local: WatchPlaybackInput, playback: WatchPlayback): Boolean {
        val episodeMatches = local.episodeIndex == playback.episodeIndex ||
            (local.episodeName.isNotEmpty() && local.episodeName == playback.episodeName)
        if (local.sourceKey == playback.sourceKey && local.vodId == playback.vodId) {
            // [59v30] 线路名两边可能不同（夸克原画#编号/回落线路），同源同剧同集就纠偏；
            // 旧版要求 lineFlag 全等，成员选了别的线路时 sameIdentity 常假、永不纠偏，差几分钟。
            return episodeMatches
        }
        // [59v23] 同名回落：成员用自己的源播同名同集，也算跟上，不再反复跳转。
        return playback.title.isNotEmpty() && local.title.trim() == playback.title.trim() && episodeMatches
    }

    private fun joinPayload(resume: Boolean): JSONObject {
        val payload = JSONObject()
            .put("type", "room.join")
            .put("nickname", _state.value.nickname.ifEmpty { "观众" })
            .put("requestId", nextRequestId("join"))
        if (resume && resumeToken.isNotEmpty()) {
            payload.put("resumeToken", resumeToken)
            if (ownerToken.isNotEmpty()) payload.put("ownerToken", ownerToken)
        }
        return payload
    }

    private fun send(message: JSONObject) {
        val currentSocket = socket ?: return
        if (!message.has("requestId")) {
            message.put("requestId", nextRequestId("req"))
        }
        runCatching { currentSocket.send(message.toString()) }
    }

    private fun clearLocalRoom(message: String?) {
        intentionalClose = true
        reconnectJob?.cancel()
        ownerPublishJob?.cancel()
        correctionJob?.cancel()
        socket?.close(1000, "leave room")
        socket = null
        socketGeneration += 1
        resumeToken = ""
        ownerToken = ""
        joinedOnce = false
        lastSeq = Long.MIN_VALUE
        lastNavigationIdentity = ""
        ownerPublishArmed = false
        AppContextHolder.context()?.let { ctx ->
            prefs(ctx).edit()
                .remove(KEY_ROOM)
                .remove(KEY_MEMBER)
                .remove(KEY_RESUME)
                .remove(KEY_OWNER)
                .remove(KEY_IS_OWNER)
                .apply()
        }
        _state.update {
            it.copy(
                roomCode = "",
                selfId = "",
                isOwner = false,
                description = "",
                connected = false,
                connecting = false,
                members = emptyList(),
                playback = null,
                chats = emptyList(),
                unread = 0,
                error = message,
                syncError = null,
                panelRequested = false,
            )
        }
    }

    private fun saveSession(context: Context) {
        val current = _state.value
        prefs(context).edit()
            .putString(KEY_SERVER, current.serverUrl)
            .putString(KEY_NICKNAME, current.nickname)
            .putString(KEY_ROOM, current.roomCode)
            .putString(KEY_MEMBER, current.selfId)
            .putString(KEY_RESUME, resumeToken)
            .putString(KEY_OWNER, ownerToken)
            .putBoolean(KEY_IS_OWNER, current.isOwner)
            .apply()
    }

    private fun saveNickname(context: Context, nickname: String) {
        prefs(context).edit().putString(KEY_NICKNAME, nickname).apply()
        _state.update { it.copy(nickname = nickname) }
    }

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun usableServer(): String? {
        val server = normalizeServerUrl(_state.value.serverUrl)
        if (server == null || server.contains(".example.") || server.contains("example.workers.dev")) {
            setError("观影室服务器配置异常")
            return null
        }
        return server
    }

    private fun normalizeServerUrl(raw: String): String? {
        var url = raw.trim().trimEnd('/')
        if (url.startsWith("wss://")) url = "https://" + url.removePrefix("wss://")
        if (url.startsWith("ws://")) url = "http://" + url.removePrefix("ws://")
        if (!url.startsWith("https://") && !url.startsWith("http://")) return null
        if (url.substringAfter("://").isBlank()) return null
        return url
    }

    private fun setError(message: String) {
        _state.update { it.copy(error = message, connecting = false) }
    }

    private fun nextRequestId(prefix: String): String =
        prefix + "-" + requestSeq.incrementAndGet()

    private fun playbackInputJson(input: WatchPlaybackInput): JSONObject =
        JSONObject()
            .put("sourceKey", input.sourceKey.take(128))
            .put("vodId", input.vodId.take(256))
            .put("title", input.title.ifEmpty { "当前剧" }.take(200))
            .put("pic", input.pic.take(2048))
            .put("year", input.year.coerceIn(0, 9999))
            .put("lineFlag", input.lineFlag.take(128))
            .put("episodeIndex", input.episodeIndex.coerceIn(0, 100000))
            .put("episodeName", input.episodeName.take(200))
            .put("positionMs", input.positionMs.coerceAtLeast(0L))
            .put("durationMs", input.durationMs.coerceAtLeast(0L))
            .put("playing", input.playing)
            .put("speed", safeSpeed(input.speed))

    private fun safeSpeed(speed: Double): Double =
        if (speed.isFinite()) speed.coerceIn(0.25, 4.0) else 1.0

    private fun putIdentity(message: JSONObject, input: WatchPlaybackInput) {
        message
            .put("sourceKey", input.sourceKey)
            .put("vodId", input.vodId)
            .put("title", input.title)
            .put("pic", input.pic)
            .put("year", input.year)
            .put("lineFlag", input.lineFlag)
            .put("episodeIndex", input.episodeIndex)
            .put("episodeName", input.episodeName)
    }

    private fun parsePlayback(json: JSONObject?, envelopeServerTimeMs: Long): WatchPlayback? {
        if (json == null) return null
        return WatchPlayback(
            sourceKey = json.optStringClean("sourceKey"),
            vodId = json.optStringClean("vodId"),
            title = json.optStringClean("title"),
            pic = json.optStringClean("pic"),
            year = json.optInt("year", 0),
            lineFlag = json.optStringClean("lineFlag"),
            episodeIndex = json.optInt("episodeIndex", 0),
            episodeName = json.optStringClean("episodeName"),
            positionMs = json.optLong("positionMs", 0L),
            durationMs = json.optLong("durationMs", 0L),
            playing = json.optBoolean("playing", false),
            speed = json.optDouble("speed", 1.0),
            seq = json.optLong("seq", 0L),
            serverTimeMs = json.optLong("serverTimeMs", envelopeServerTimeMs),
            envelopeServerTimeMs = if (envelopeServerTimeMs > 0L) {
                envelopeServerTimeMs
            } else {
                json.optLong("serverTimeMs", System.currentTimeMillis())
            },
            updatedBy = json.optStringClean("updatedBy"),
        )
    }

    private fun parseMembers(array: JSONArray?): List<WatchMember> {
        if (array == null) return emptyList()
        val result = ArrayList<WatchMember>()
        for (i in 0 until array.length()) {
            array.optJSONObject(i)?.let { result.add(parseMember(it)) }
        }
        return result
    }

    private fun parseMember(json: JSONObject): WatchMember {
        val status = json.optJSONObject("status")
        return WatchMember(
            memberId = json.optStringClean("memberId"),
            nickname = json.optStringClean("nickname").ifEmpty { "观众" },
            isOwner = json.optBoolean("isOwner", false),
            online = json.optBoolean("online", false),
            ready = status?.optBoolean("ready", false) ?: false,
            buffering = status?.optBoolean("buffering", false) ?: false,
            positionMs = status?.optLong("positionMs", 0L) ?: 0L,
            durationMs = status?.optLong("durationMs", 0L) ?: 0L,
            error = status?.optStringClean("error")?.ifEmpty { null },
        )
    }

    private fun parseChats(array: JSONArray?): List<WatchChat> {
        if (array == null) return emptyList()
        val result = ArrayList<WatchChat>()
        for (i in 0 until array.length()) {
            parseChat(array.optJSONObject(i))?.let { result.add(it) }
        }
        return result.takeLast(100)
    }

    private fun parseChat(json: JSONObject?): WatchChat? {
        if (json == null) return null
        return WatchChat(
            id = json.optStringClean("id"),
            seq = json.optLong("seq", 0L),
            kind = json.optStringClean("kind").ifEmpty { "text" },
            memberId = json.optStringClean("memberId").ifEmpty { null },
            nickname = json.optStringClean("nickname").ifEmpty { "系统" },
            content = json.optStringClean("content"),
            serverTimeMs = json.optLong("serverTimeMs", 0L),
            durationMs = json.optLong("durationMs", 0L),
            audioBase64 = json.optStringClean("audioBase64"),
        )
    }

    private fun trimVoiceAudio(chats: List<WatchChat>): List<WatchChat> {
        // [59v5] 内存里最多留最近 10 条语音音频，旧的只留时长占位。
        val keepIds = chats.asReversed()
            .filter { it.kind == "voice" && it.audioBase64.isNotEmpty() }
            .take(10)
            .map { it.id }
            .toSet()
        return chats.map { chat ->
            if (chat.kind == "voice" && chat.audioBase64.isNotEmpty() && chat.id !in keepIds) {
                chat.copy(audioBase64 = "")
            } else {
                chat
            }
        }
    }

    private fun errorMessage(json: JSONObject, fallback: String): String {
        val code = json.optStringClean("code")
        return when (code) {
            "ROOM_FULL" -> "房间已满（最多 8 人）"
            "PASSWORD_WRONG" -> "房间密码错误"
            "RATE_LIMITED" -> "操作太频繁，请稍后再试"
            else -> json.optStringClean("message").ifEmpty { fallback }
        }
    }
}

private fun JSONObject.optStringClean(name: String): String {
    if (!has(name) || isNull(name)) return ""
    val value = optString(name, "")
    return if (value == "null") "" else value
}
EOF59

cat > avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt <<'EOF59'
package com.github.avbox.osc.ui

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.os.Build
import android.util.Base64
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.horizontalScroll // [59v28]
import androidx.compose.foundation.isSystemInDarkTheme // [59v32]
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.WindowInsets // [59v38]
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.isImeVisible // [59v38]
import androidx.compose.foundation.layout.offset // [59v32]
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults // [59v28]
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.ui.Alignment
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.RectangleShape // [59v32]
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.input.pointer.changedToDown
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.ComposeView
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource // [59v33]
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.github.avbox.osc.R
import com.github.avbox.osc.player.WatchChat
import com.github.avbox.osc.player.WatchMember
import com.github.avbox.osc.player.WatchPlaybackInput
import com.github.avbox.osc.player.WatchPublicRoom
import com.github.avbox.osc.player.WatchRoomManager
import com.github.avbox.osc.player.WatchRoomState
import com.github.avbox.osc.ui.base.BaseActivity
import com.github.avbox.osc.ui.components.AppTopBarScaffold // [59v33]
import com.github.avbox.osc.ui.components.SheetHostScaffold
import com.github.avbox.osc.ui.components.TopBarActionBox // [59v33]
import com.github.avbox.osc.ui.theme.AVBoxTheme
import com.github.avbox.osc.ui.theme.AppThemeState // [59v32]
import com.github.avbox.osc.ui.theme.enableTransparentEdgeToEdge
import java.io.File
import kotlinx.coroutines.delay

// [59v1] 观影室页面：创建/加入、大厅、聊天/成员面板、浏览小房间条。
// [59v5] 房间简介与按住说话：简介进公开卡片/大厅，语音点按播放。
// [59v6] 顶部留白、弹窗紧凑排版保聊天区、语音播放压低播放器声音。
// [59v7] 按住说话录音时同样压低播放器声音，松开恢复。
// [59v8] 全屏横屏直播式布局：左下透明聊天，右下成员头像。
// [59v9] 无真实头像时按成员生成彩色首字头像。
// [59v11] 全屏聊天按参考图排版：大字气泡、胶囊输入框内真实表情/语音按钮。
// [59v12] 聊天文字气泡与语音气泡一起调小，输入框保持大字。
// [59v13] 右下头像右划收起后只留房主头像，点房主展开。
// [59v14] 只有右上一起看随控制栏隐身，左右不变；点一起看关闭/展开左右。
// [59v15] 去掉顶栏正上方一起看，开关缩小移到正上方并沿用控制栏显隐。
// [59v16] 左下输入框调矮调短，底色变淡。
// [59v17] 右下成员区右划阈值降到 28dp 并消费拖动，贴边也能收起；左下输入框调矮调短底色变浅，右边收起圆钮不改。
// [59v18] 对照腾讯：控制栏显示时左右一起看淡出，只留正上方开关；气泡透明描边，字号调小能放五条；输入框更小更淡；一起看开关移右上图标下方不压标题。
// [59v19] 半屏一起看小条缩小变淡，不抢选集位置。
// [59v20] 半屏小条与半屏播放器全屏钮同排同色同高，大小不突兀。
// [59v21] 控制栏出现时左右一起看变淡不消失，控制栏隐藏恢复正常。
// [59v22] 半屏一起看小条移到剧名行右侧对齐，再调小、黑底调淡。
// [59v27] 半屏播放中视频下方观影室面板，聊天/成员/退出都在下面。
// [59v28] 半屏观影室按房间页结构排：信息卡、成员排、聊天流、输入、退出。
// [59v32] 大厅花哨抽象：光晕底+毛玻璃卡一页看完，聊天一条胶囊输入框。
// [59v33] 大厅对齐其他列表页：统一顶栏/卡片圆角 16dp/内边距 16dp/按钮高 48dp，光晕调淡。
// 颜色全部走 MaterialTheme.colorScheme，不写死颜色。

class WatchRoomActivity : BaseActivity() {

    companion object {
        private const val EXTRA_SOURCE_KEY = "watchSourceKey"
        private const val EXTRA_VOD_ID = "watchVodId"
        private const val EXTRA_TITLE = "watchTitle"
        private const val EXTRA_PIC = "watchPic"
        private const val EXTRA_YEAR = "watchYear"
        private const val EXTRA_LINE = "watchLine"
        private const val EXTRA_EPISODE_INDEX = "watchEpisodeIndex"
        private const val EXTRA_EPISODE_NAME = "watchEpisodeName"

        fun start(context: Context) {
            context.startActivity(Intent(context, WatchRoomActivity::class.java))
        }

        fun startForDetail(
            context: Context,
            sourceKey: String,
            vodId: String,
            title: String,
            pic: String,
            year: Int,
            lineFlag: String,
            episodeIndex: Int,
            episodeName: String,
        ) {
            context.startActivity(
                Intent(context, WatchRoomActivity::class.java)
                    .putExtra(EXTRA_SOURCE_KEY, sourceKey)
                    .putExtra(EXTRA_VOD_ID, vodId)
                    .putExtra(EXTRA_TITLE, title)
                    .putExtra(EXTRA_PIC, pic)
                    .putExtra(EXTRA_YEAR, year)
                    .putExtra(EXTRA_LINE, lineFlag)
                    .putExtra(EXTRA_EPISODE_INDEX, episodeIndex)
                    .putExtra(EXTRA_EPISODE_NAME, episodeName),
            )
        }
    }

    override fun shouldRefreshAutoSize(): Boolean = true

    override fun hideSysBar() {
    }

    override fun init() {
        enableTransparentEdgeToEdge()
        WatchRoomManager.ensureInit(this)
        val initialPlayback = initialPlaybackFromIntent()
        findViewById<ComposeView>(R.id.compose_view).setContent {
            AVBoxTheme {
                SheetHostScaffold {
                    WatchRoomScreen(
                        initialPlayback = initialPlayback,
                        onBrowse = { finish() },
                        onBack = { finish() },
                    )
                }
            }
        }
    }

    private fun initialPlaybackFromIntent(): WatchPlaybackInput? {
        val sourceKey = intent?.getStringExtra(EXTRA_SOURCE_KEY).orEmpty()
        val vodId = intent?.getStringExtra(EXTRA_VOD_ID).orEmpty()
        if (sourceKey.isEmpty() || vodId.isEmpty()) return null
        return WatchPlaybackInput(
            sourceKey = sourceKey,
            vodId = vodId,
            title = intent?.getStringExtra(EXTRA_TITLE).orEmpty(),
            pic = intent?.getStringExtra(EXTRA_PIC).orEmpty(),
            year = intent?.getIntExtra(EXTRA_YEAR, 0) ?: 0,
            lineFlag = intent?.getStringExtra(EXTRA_LINE).orEmpty(),
            episodeIndex = intent?.getIntExtra(EXTRA_EPISODE_INDEX, 0) ?: 0,
            episodeName = intent?.getStringExtra(EXTRA_EPISODE_NAME).orEmpty(),
            playing = false,
        )
    }
}

private class WatchDuckFocus(context: Context) {
    private val audioManager =
        context.applicationContext.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
    private val listener = AudioManager.OnAudioFocusChangeListener { }
    private var focusRequest: AudioFocusRequest? = null

    fun request() {
        runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val request = AudioFocusRequest.Builder(
                    AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK,
                )
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_MEDIA)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                            .build(),
                    )
                    .setOnAudioFocusChangeListener(listener)
                    .build()
                focusRequest = request
                audioManager?.requestAudioFocus(request)
            } else {
                @Suppress("DEPRECATION")
                audioManager?.requestAudioFocus(
                    listener,
                    AudioManager.STREAM_MUSIC,
                    AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK,
                )
            }
        }
    }

    fun abandon() {
        runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                focusRequest?.let { audioManager?.abandonAudioFocusRequest(it) }
            } else {
                @Suppress("DEPRECATION")
                audioManager?.abandonAudioFocus(listener)
            }
        }
        focusRequest = null
    }
}

@Composable
private fun WatchRoomScreen(
    initialPlayback: WatchPlaybackInput?,
    onBrowse: () -> Unit,
    onBack: () -> Unit,
) {
    val context = LocalContext.current
    val state by WatchRoomManager.state.collectAsState()
    LaunchedEffect(Unit) { WatchRoomManager.ensureInit(context) }

    Surface(
        modifier = Modifier.fillMaxSize(),
        color = MaterialTheme.colorScheme.background,
    ) {
        if (state.inRoom) {
            WatchRoomLobby(
                state = state,
                onBrowse = onBrowse,
                onBack = onBack,
            )
        } else {
            WatchRoomEntry(
                state = state,
                initialPlayback = initialPlayback,
                onBack = onBack,
            )
        }
    }
}

@Composable
private fun WatchRoomEntry(
    state: WatchRoomState,
    initialPlayback: WatchPlaybackInput?,
    onBack: () -> Unit,
) {
    val context = LocalContext.current
    var mode by rememberSaveable { mutableStateOf(0) } // 0 创建，1 加入，2 公开房间
    var nickname by rememberSaveable(state.nickname) { mutableStateOf(state.nickname) }
    var password by rememberSaveable { mutableStateOf("") }
    var roomCode by rememberSaveable { mutableStateOf("") }
    var isPublic by rememberSaveable { mutableStateOf(true) }
    var showTitle by rememberSaveable { mutableStateOf(false) }
    var description by rememberSaveable { mutableStateOf("") } // [59v5] 房间简介
    var publicRooms by remember { mutableStateOf<List<WatchPublicRoom>>(emptyList()) }
    var publicLoading by remember { mutableStateOf(false) }
    var publicError by remember { mutableStateOf<String?>(null) }
    LaunchedEffect(mode) {
        if (mode != 2) return@LaunchedEffect
        while (true) {
            publicLoading = publicRooms.isEmpty()
            WatchRoomManager.fetchPublicRooms { rooms, error ->
                publicRooms = rooms
                publicError = error
                publicLoading = false
            }
            delay(10_000L)
        }
    }
    // [59v34] 入口页与大厅同一套：调淡光晕底 + 统一顶栏，不做单独一页。
    val entryDark = AppThemeState.isDark(isSystemInDarkTheme())
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .clip(RectangleShape),
    ) {
        WatchLobbyBackdrop(dark = entryDark)
    AppTopBarScaffold(
        containerColor = Color.Transparent,
        collapseEnabled = false,
        titleContent = {
            Text(
                text = "一起看",
                style = MaterialTheme.typography.headlineSmall,
                color = MaterialTheme.colorScheme.onSurface,
            )
        },
        navigationIcon = {
            TopBarActionBox(R.drawable.ic_arrow_left, stringResource(R.string.common_back), onClick = onBack)
        },
        actions = {
            if (state.connecting) {
                CircularProgressIndicator(modifier = Modifier.size(22.dp), strokeWidth = 2.dp)
            }
        },
    ) { topPad, _ ->
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .imePadding()
            .padding(start = 16.dp, end = 16.dp, top = topPad + 8.dp, bottom = 14.dp),
    ) {
        Text(
            text = "最多 8 人，房主控制播放，成员自动跟随。",
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        Spacer(Modifier.height(4.dp))
        Text(
            text = "备注：成员同订阅源最稳；不同源会自动搜同名剧集跟随。",
            style = MaterialTheme.typography.labelSmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        if (initialPlayback != null) {
            Spacer(Modifier.height(16.dp))
            Card(
                colors = CardDefaults.cardColors(
                    containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f), // [59v34]
                ),
                shape = RoundedCornerShape(16.dp), // [59v34] 与列表卡圆角一致
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),
                modifier = Modifier.fillMaxWidth(),
            ) {
                Column(Modifier.padding(horizontal = 16.dp, vertical = 12.dp)) {
                    Text(
                        text = "将用当前剧创建房间",
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.primary,
                    )
                    Spacer(Modifier.height(4.dp))
                    Text(
                        text = initialPlayback.title.ifEmpty { "当前剧" } +
                            if (initialPlayback.episodeName.isEmpty()) "" else " · " + initialPlayback.episodeName,
                        style = MaterialTheme.typography.titleMedium,
                        color = MaterialTheme.colorScheme.onSurface,
                        maxLines = 2,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
            }
        }
        Spacer(Modifier.height(20.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) { // [59v34]
            listOf("创建房间", "加入房间", "公开房间").forEachIndexed { index, label ->
                if (mode == index) {
                    Button(
                        onClick = {
                            mode = index
                            WatchRoomManager.clearError()
                        },
                        modifier = Modifier.weight(1f).height(48.dp), // [59v34] 按钮高与其他页一致
                        contentPadding = androidx.compose.foundation.layout.PaddingValues(
                            horizontal = 4.dp,
                            vertical = 8.dp,
                        ),
                    ) {
                        Text(label, maxLines = 1, softWrap = false)
                    }
                } else {
                    OutlinedButton(
                        onClick = {
                            mode = index
                            WatchRoomManager.clearError()
                        },
                        modifier = Modifier.weight(1f).height(48.dp), // [59v34] 按钮高与其他页一致
                        contentPadding = androidx.compose.foundation.layout.PaddingValues(
                            horizontal = 4.dp,
                            vertical = 8.dp,
                        ),
                    ) {
                        Text(label, maxLines = 1, softWrap = false)
                    }
                }
            }
        }
        Spacer(Modifier.height(16.dp))
        OutlinedTextField(
            value = nickname,
            onValueChange = { nickname = it.take(24) },
            label = { Text("昵称") },
            singleLine = true,
            modifier = Modifier.fillMaxWidth(),
        )
        if (mode == 1) {
            Spacer(Modifier.height(12.dp))
            OutlinedTextField(
                value = roomCode,
                onValueChange = {
                    roomCode = it.filter { ch -> ch.isDigit() }.take(6) // [59v3]
                },
                label = { Text("6 位数字房间码") },
                singleLine = true,
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                modifier = Modifier.fillMaxWidth(),
            )
        }
        if (mode != 2) {
            Spacer(Modifier.height(12.dp))
            OutlinedTextField(
                value = password,
                onValueChange = { password = it.take(64) },
                label = { Text(if (mode == 0) "房间密码（可选）" else "房间密码（无密码可空）") },
                singleLine = true,
                visualTransformation = PasswordVisualTransformation(),
                modifier = Modifier.fillMaxWidth(),
            )
        }
        if (mode == 0) {
            Spacer(Modifier.height(12.dp))
            OutlinedTextField(
                value = description,
                onValueChange = { description = it.take(80) },
                label = { Text("房间简介（可选）") },
                placeholder = { Text("例如：周末一起看悬疑片") },
                supportingText = { Text("${description.length}/80，公开房间卡片会显示") },
                minLines = 1,
                maxLines = 2,
                modifier = Modifier.fillMaxWidth(),
            )
            Spacer(Modifier.height(4.dp))
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Column(Modifier.weight(1f)) {
                    Text("公开房间", style = MaterialTheme.typography.titleMedium) // [59v34]
                    Text(
                        "别人能在公开房间里看到并加入",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
                Switch(checked = isPublic, onCheckedChange = { isPublic = it })
            }
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Column(Modifier.weight(1f)) {
                    Text("显示剧名", style = MaterialTheme.typography.titleMedium) // [59v34]
                    Text(
                        if (showTitle) "公开列表会显示正在看的剧" else "公开列表不显示剧名",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
                Switch(
                    checked = showTitle,
                    onCheckedChange = { showTitle = it },
                    enabled = isPublic,
                )
            }
        }
        if (mode == 2) {
            Spacer(Modifier.height(16.dp))
            when {
                publicLoading -> Row(verticalAlignment = Alignment.CenterVertically) {
                    CircularProgressIndicator(modifier = Modifier.size(20.dp), strokeWidth = 2.dp)
                    Spacer(Modifier.width(10.dp))
                    Text("正在加载公开房间…")
                }
                publicError != null -> Text(
                    text = publicError.orEmpty(),
                    color = MaterialTheme.colorScheme.error,
                    style = MaterialTheme.typography.bodyMedium,
                )
                publicRooms.isEmpty() -> Text(
                    text = "现在没有公开房间",
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    style = MaterialTheme.typography.bodyMedium,
                )
                else -> publicRooms.forEach { room ->
                    Card(
                        colors = CardDefaults.cardColors(
                            containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f), // [59v34]
                        ),
                        shape = RoundedCornerShape(16.dp), // [59v34]
                        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(bottom = 12.dp) // [59v34]
                            .clickable {
                                if (room.hasPassword) {
                                    roomCode = room.roomCode
                                    mode = 1
                                } else if (WatchRoomManager.configureServer(
                                        context,
                                        WatchRoomManager.DEFAULT_SERVER_URL,
                                    )
                                ) {
                                    WatchRoomManager.joinRoom(context, room.roomCode, nickname, "")
                                }
                            },
                    ) {
                        Column(Modifier.padding(horizontal = 16.dp, vertical = 12.dp)) { // [59v34]
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text(
                                    text = if (room.showTitle && room.title.isNotEmpty()) {
                                        room.title + if (room.episodeName.isEmpty()) "" else " · " + room.episodeName
                                    } else {
                                        "房主未公开剧名"
                                    },
                                    style = MaterialTheme.typography.titleMedium,
                                    fontWeight = FontWeight.SemiBold,
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis,
                                    modifier = Modifier.weight(1f),
                                )
                                if (room.hasPassword) {
                                    Spacer(Modifier.width(8.dp))
                                    Surface(
                                        color = MaterialTheme.colorScheme.secondaryContainer,
                                        contentColor = MaterialTheme.colorScheme.onSecondaryContainer,
                                        shape = CircleShape,
                                    ) {
                                        Text(
                                            text = "有密码",
                                            style = MaterialTheme.typography.labelSmall,
                                            modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp),
                                        )
                                    }
                                }
                            }
                            if (room.description.isNotEmpty()) {
                                Spacer(Modifier.height(5.dp))
                                Text(
                                    text = room.description,
                                    style = MaterialTheme.typography.bodyMedium,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    maxLines = 2,
                                    overflow = TextOverflow.Ellipsis,
                                )
                            }
                            Spacer(Modifier.height(7.dp))
                            Text(
                                text = room.ownerNickname + " · " + room.onlineCount + "/" + room.capacity +
                                    " 人 · 房间码 " + room.roomCode,
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                            )
                        }
                    }
                }
            }
        }
        state.error?.takeIf { it.isNotEmpty() }?.let { error ->
            Spacer(Modifier.height(12.dp))
            Text(
                text = error,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.error,
            )
        }
        if (mode != 2) {
            Spacer(Modifier.height(20.dp))
            Button(
                onClick = {
                    if (WatchRoomManager.configureServer(context, WatchRoomManager.DEFAULT_SERVER_URL)) {
                        if (mode == 0) {
                            WatchRoomManager.createRoom(
                                context,
                                nickname,
                                password,
                                initialPlayback,
                                isPublic,
                                showTitle,
                                description,
                            )
                        } else {
                            WatchRoomManager.joinRoom(context, roomCode, nickname, password)
                        }
                    }
                },
                enabled = !state.connecting,
                modifier = Modifier.fillMaxWidth().height(48.dp), // [59v34]
            ) {
                if (state.connecting) {
                    CircularProgressIndicator(
                        modifier = Modifier.size(18.dp),
                        color = MaterialTheme.colorScheme.onPrimary,
                        strokeWidth = 2.dp,
                    )
                    Spacer(Modifier.width(8.dp))
                }
                Text(if (mode == 0) "创建并进入大厅" else "加入房间")
            }
        }
    }
    }
    }
}
@Composable
private fun WatchRoomLobby(
    state: WatchRoomState,
    onBrowse: () -> Unit,
    onBack: () -> Unit,
) {
    val context = LocalContext.current
    LaunchedEffect(state.roomCode, state.isOwner) {
        if (state.isOwner) {
            WatchRoomManager.setVisibility(context, isPublic = state.isPublic)
        }
    }
    var confirmLeave by remember { mutableStateOf(false) }
    var confirmDissolve by remember { mutableStateOf(false) }
    var editingDescription by rememberSaveable(state.roomCode) { mutableStateOf(false) }
    var descriptionDraft by rememberSaveable(state.roomCode, state.description) {
        mutableStateOf(state.description)
    }

    // [59v32][59v33] 大厅光晕底调淡 + 统一顶栏/卡片规范，一页看完（聊天卡 weight 填满，不滚动）。
    val lobbyDark = AppThemeState.isDark(isSystemInDarkTheme())
    val imeVisible = WindowInsets.isImeVisible // [59v38] 键盘弹起隐藏底部按钮区，保输入框可见
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .clip(RectangleShape),
    ) {
        WatchLobbyBackdrop(dark = lobbyDark)
    // [59v33] 与其他列表页同一套顶栏：AppTopBarScaffold + headlineSmall + 返回钮。
    AppTopBarScaffold(
        containerColor = Color.Transparent,
        collapseEnabled = false,
        titleContent = {
            Column {
                Text(
                    text = "观影室大厅",
                    style = MaterialTheme.typography.headlineSmall,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                Text(
                    text = if (state.connected) {
                        "已连接 · ${state.onlineCount}/${state.capacity} 人在线"
                    } else {
                        "正在重连 · ${state.onlineCount}/${state.capacity} 人在线"
                    },
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
        },
        navigationIcon = {
            TopBarActionBox(R.drawable.ic_arrow_left, stringResource(R.string.common_back), onClick = onBack)
        },
        actions = {
            if (state.connecting) {
                CircularProgressIndicator(modifier = Modifier.size(22.dp), strokeWidth = 2.dp)
            }
        },
    ) { topPad, _ ->
    Column(
        modifier = Modifier
            .fillMaxSize()
            .imePadding()
            .padding(start = 16.dp, end = 16.dp, top = topPad + 4.dp, bottom = 10.dp), // [59v35] 上下收紧给聊天让高
    ) {
        Card(
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f), // [59v33] 贴近其他列表卡底色
            ),
            shape = RoundedCornerShape(16.dp), // [59v33] 与列表卡圆角一致
            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),
            modifier = Modifier.fillMaxWidth(),
        ) {
            Column(Modifier.padding(horizontal = 16.dp, vertical = 10.dp)) { // [59v35]
              Row(verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                Text(
                    text = "房间码",
                    style = MaterialTheme.typography.labelLarge,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
                Text(
                    text = state.roomCode,
                    style = MaterialTheme.typography.headlineSmall, // [59v35] 房间码收字号给聊天让高
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                if (editingDescription && state.isOwner) {
                    Spacer(Modifier.height(10.dp))
                    OutlinedTextField(
                        value = descriptionDraft,
                        onValueChange = { descriptionDraft = it.take(80) },
                        label = { Text("房间简介") },
                        placeholder = { Text("例如：周末一起看悬疑片") },
                        supportingText = { Text("${descriptionDraft.length}/80") },
                        minLines = 1,
                        maxLines = 2,
                        modifier = Modifier.fillMaxWidth(),
                    )
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.End,
                    ) {
                        TextButton(
                            onClick = {
                                descriptionDraft = state.description
                                editingDescription = false
                            },
                        ) { Text("取消") }
                        Spacer(Modifier.width(8.dp))
                        Button(
                            onClick = {
                                WatchRoomManager.setVisibility(
                                    context,
                                    description = descriptionDraft,
                                )
                                editingDescription = false
                            },
                        ) { Text("保存简介") }
                    }
                } else {
                    // [59v35] 简介与编辑按钮并排一行，给聊天消息区让高；成员只看简介无按钮。
                    Spacer(Modifier.height(6.dp))
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        if (state.description.isNotEmpty()) {
                            Text(
                                text = state.description,
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                                modifier = Modifier.weight(1f),
                            )
                            Spacer(Modifier.width(8.dp))
                        }
                        if (state.isOwner) {
                            // [59v32] 添加简介改大胶囊按钮，好点；成员只看简介无此按钮。
                            Button(
                                onClick = {
                                    descriptionDraft = state.description
                                    editingDescription = true
                                },
                                shape = RoundedCornerShape(18.dp),
                                contentPadding = androidx.compose.foundation.layout.PaddingValues(
                                    horizontal = 14.dp,
                                    vertical = 0.dp,
                                ),
                                modifier = Modifier.height(36.dp),
                            ) {
                                Text(if (state.description.isEmpty()) "＋ 添加简介" else "编辑简介")
                            }
                        }
                    }
                }
                }
                Spacer(Modifier.width(12.dp))
                if (state.isOwner) {
                    Column {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text("公开房间", style = MaterialTheme.typography.titleMedium)
                            Spacer(Modifier.width(8.dp))
                            Switch(
                                checked = state.isPublic,
                                onCheckedChange = {
                                    WatchRoomManager.setVisibility(context, isPublic = it)
                                },
                            )
                        }
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text("显示剧名", style = MaterialTheme.typography.titleMedium)
                            Spacer(Modifier.width(8.dp))
                            Switch(
                                checked = state.showTitle,
                                onCheckedChange = {
                                    WatchRoomManager.setVisibility(context, showTitle = it)
                                },
                                enabled = state.isPublic,
                            )
                        }
                    }
                } else {
                    Text(
                        text = if (state.isPublic) "公开房间" else "私密房间",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
              }
            }
        }
        Spacer(Modifier.height(10.dp)) // [59v35]
        Card(
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f), // [59v33] 贴近其他列表卡底色
            ),
            shape = RoundedCornerShape(16.dp), // [59v33] 与列表卡圆角一致
            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),
            modifier = Modifier.fillMaxWidth(),
        ) {
            Column(Modifier.padding(horizontal = 16.dp, vertical = 10.dp)) { // [59v35]
                Text(
                    text = "当前剧目",
                    style = MaterialTheme.typography.labelLarge,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
                Spacer(Modifier.height(4.dp)) // [59v35]
                val playback = state.playback
                if (playback == null) {
                    Text(
                        text = if (state.isOwner) {
                            "等待房主选剧：点“去选剧”，选好线路和集数后播放"
                        } else {
                            "等待房主选剧"
                        },
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurface,
                        maxLines = 1, // [59v35] 等待文案单行省略给聊天让高
                        overflow = TextOverflow.Ellipsis,
                    )
                } else {
                    Text(
                        text = playback.title.ifEmpty { "当前剧" },
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.SemiBold,
                        color = MaterialTheme.colorScheme.onSurface,
                        maxLines = 1, // [59v35]
                        overflow = TextOverflow.Ellipsis,
                    )
                    Text(
                        text = listOf(playback.lineFlag, playback.episodeName)
                            .filter { it.isNotEmpty() }
                            .joinToString(" · ")
                            .ifEmpty { "第 ${playback.episodeIndex + 1} 集" } +
                            if (playback.playing) " · 播放中" else " · 已暂停",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
                state.syncError?.takeIf { it.isNotEmpty() }?.let { error ->
                    Spacer(Modifier.height(10.dp))
                    Text(
                        text = error,
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.error,
                    )
                    TextButton(onClick = { WatchRoomManager.retrySync() }) {
                        Text("重试同步")
                    }
                }
                state.error?.takeIf { it.isNotEmpty() }?.let { error ->
                    Spacer(Modifier.height(8.dp))
                    Text(
                        text = error,
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.error,
                    )
                }
            }
        }
        Spacer(Modifier.height(10.dp)) // [59v35]
        WatchRoomPanel(
            state = state,
            modifier = Modifier
                .fillMaxWidth()
                .weight(1f),
            onClose = null,
            lobbyStyle = true, // [59v32] 大厅毛玻璃卡 + 胶囊输入框
        )
        if (!imeVisible) { // [59v38] 键盘弹起收起底部按钮区，胶囊输入贴键盘上方可见可发送
        Spacer(Modifier.height(10.dp)) // [59v35]
        // [59v32] 开播后进入播放与去选剧/去浏览并排一行；没开播只有去选剧/去浏览大按钮。
        if (state.playback != null) { // [59v26] 已开播：大厅直接进播放，不用去浏览找入口
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Button(
                    onClick = { WatchRoomManager.enterPlayback() },
                    modifier = Modifier
                        .weight(1f)
                        .height(48.dp),
                ) {
                    Text("进入播放")
                }
                OutlinedButton(
                    onClick = onBrowse,
                    modifier = Modifier
                        .weight(1f)
                        .height(48.dp),
                ) {
                    Text(if (state.isOwner) "去选剧" else "去浏览")
                }
            }
        } else {
            Button(
                onClick = onBrowse,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(48.dp),
            ) {
                Text(if (state.isOwner) "去选剧（房间保持连接）" else "去浏览（房主播放后自动跟随）")
            }
        }
        Spacer(Modifier.height(10.dp)) // [59v35]
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            OutlinedButton(
                onClick = { confirmLeave = true },
                modifier = Modifier
                    .weight(1f)
                    .height(48.dp),
            ) { Text("退出房间") }
            if (state.isOwner) {
                Button(
                    onClick = { confirmDissolve = true },
                    modifier = Modifier
                        .weight(1f)
                        .height(48.dp),
                ) { Text("解散房间") }
            }
        }
        if (state.isOwner) {
            Spacer(Modifier.height(6.dp)) // [59v35]
            Text(
                text = "房主退出转给在线成员；只有“解散房间”才关闭整间房。", // [59v35] 单行给聊天让高
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }
        } // [59v38]
    }
    }
    }

    if (confirmLeave) {
        AlertDialog(
            onDismissRequest = { confirmLeave = false },
            title = { Text("退出房间？") },
            text = {
                Text(
                    if (state.isOwner) {
                        "退出后房主会转给在线成员，房间不会解散。"
                    } else {
                        "退出后将不再跟随房主播放。"
                    },
                )
            },
            confirmButton = {
                TextButton(
                    onClick = {
                        confirmLeave = false
                        WatchRoomManager.leaveRoom()
                    },
                ) { Text("退出") }
            },
            dismissButton = {
                TextButton(onClick = { confirmLeave = false }) { Text("取消") }
            },
        )
    }
    if (confirmDissolve) {
        AlertDialog(
            onDismissRequest = { confirmDissolve = false },
            title = { Text("解散房间？") },
            text = { Text("所有成员都会被断开，聊天和播放状态不再保留。") },
            confirmButton = {
                TextButton(
                    onClick = {
                        confirmDissolve = false
                        WatchRoomManager.dissolveRoom()
                    },
                ) { Text("解散") }
            },
            dismissButton = {
                TextButton(onClick = { confirmDissolve = false }) { Text("取消") }
            },
        )
    }
}

// [59v32] 大厅抽象光晕底：深色如效果图，浅色淡彩光晕，颜色全走 colorScheme。
@Composable
private fun WatchLobbyBackdrop(dark: Boolean) {
    val scheme = MaterialTheme.colorScheme
    val a1 = if (dark) 0.22f else 0.14f // [59v33] 光晕调淡，不脱离其他页面
    val a2 = if (dark) 0.18f else 0.12f
    Box(Modifier.fillMaxSize()) {
        Box(
            Modifier
                .align(Alignment.TopStart)
                .offset(x = (-80).dp, y = (-100).dp)
                .size(260.dp)
                .clip(CircleShape)
                .background(scheme.primary.copy(alpha = a1)),
        )
        Box(
            Modifier
                .align(Alignment.TopEnd)
                .offset(x = 100.dp, y = (-70).dp)
                .size(300.dp)
                .clip(CircleShape)
                .background(scheme.tertiary.copy(alpha = a2)),
        )
        Box(
            Modifier
                .align(Alignment.BottomStart)
                .offset(x = (-110).dp, y = 140.dp)
                .size(320.dp)
                .clip(CircleShape)
                .background(scheme.secondary.copy(alpha = a2)),
        )
        Box(
            Modifier
                .align(Alignment.BottomEnd)
                .offset(x = 90.dp, y = 110.dp)
                .size(240.dp)
                .clip(CircleShape)
                .background(scheme.error.copy(alpha = if (dark) 0.12f else 0.08f)),
        )
    }
}

@Composable
fun WatchRoomPanel(
    state: WatchRoomState,
    modifier: Modifier = Modifier,
    onClose: (() -> Unit)? = null,
    lobbyStyle: Boolean = false, // [59v32] 仅大厅毛玻璃+胶囊输入，抽屉/半屏不变
) {
    var showMembers by rememberSaveable(state.roomCode) { mutableStateOf(false) }
    DisposableEffect(state.roomCode) {
        WatchRoomManager.setChatVisible(true)
        onDispose { WatchRoomManager.setChatVisible(false) }
    }
    Card(
        colors = CardDefaults.cardColors(
            containerColor = if (lobbyStyle) {
                MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f)
            } else {
                MaterialTheme.colorScheme.surfaceContainer
            },
        ),
        shape = if (lobbyStyle) RoundedCornerShape(16.dp) else MaterialTheme.shapes.large, // [59v33]
        border = if (lobbyStyle) {
            BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f))
        } else {
            null
        },
        modifier = if (lobbyStyle) modifier else modifier.imePadding(), // [59v38] 大厅外层已 imePadding，面板再加会双倍顶没聊天
    ) {
        BoxWithConstraints(Modifier.fillMaxSize()) {
            // [59v6] 横屏弹窗高度有限：压缩头栏/页签/输入区，聊天记录优先。
            val compact = lobbyStyle || maxHeight < 560.dp // [59v35] 大厅面板紧凑头栏/页签，给消息区让高
            Column(Modifier.fillMaxSize()) {
                Row(
                    modifier = Modifier.padding(
                        start = 14.dp,
                        end = 6.dp,
                        top = if (compact) 8.dp else 12.dp,
                    ),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(
                        painter = painterResource(R.drawable.ic_watch_room),
                        contentDescription = null,
                        tint = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.size(if (compact) 20.dp else 22.dp),
                    )
                    Spacer(Modifier.width(8.dp))
                    Column(Modifier.weight(1f)) {
                        Text(
                            text = "一起看 ${state.roomCode}",
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.SemiBold,
                            color = MaterialTheme.colorScheme.onSurface,
                            maxLines = 1,
                        )
                        Text(
                            text = "${state.onlineCount}/${state.capacity} 人在线" +
                                if (state.isOwner) " · 你是房主" else " · 成员跟随房主",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 1,
                        )
                    }
                    if (onClose != null) {
                        TextButton(onClick = onClose) { Text("关闭") }
                    }
                }
                Row(
                    modifier = Modifier.padding(
                        horizontal = 14.dp,
                        vertical = if (compact) 5.dp else 8.dp,
                    ),
                    horizontalArrangement = Arrangement.spacedBy(10.dp),
                ) {
                    val tabModifier = Modifier
                        .weight(1f)
                        .height(if (compact) 38.dp else 44.dp)
                    val tabPadding = androidx.compose.foundation.layout.PaddingValues(
                        horizontal = 8.dp,
                        vertical = 0.dp,
                    )
                    if (showMembers) {
                        OutlinedButton(
                            onClick = { showMembers = false },
                            modifier = tabModifier,
                            contentPadding = tabPadding,
                        ) { Text("聊天", maxLines = 1, softWrap = false) }
                        Button(
                            onClick = { showMembers = true },
                            modifier = tabModifier,
                            contentPadding = tabPadding,
                        ) { Text("成员 ${state.members.size}", maxLines = 1, softWrap = false) }
                    } else {
                        Button(
                            onClick = { showMembers = false },
                            modifier = tabModifier,
                            contentPadding = tabPadding,
                        ) { Text("聊天", maxLines = 1, softWrap = false) }
                        OutlinedButton(
                            onClick = { showMembers = true },
                            modifier = tabModifier,
                            contentPadding = tabPadding,
                        ) { Text("成员 ${state.members.size}", maxLines = 1, softWrap = false) }
                    }
                }
                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                if (showMembers) {
                    WatchMemberList(
                        state = state,
                        modifier = Modifier
                            .weight(1f)
                            .fillMaxWidth(),
                    )
                } else {
                    WatchChatList(
                        state = state,
                        compact = compact,
                        lobbyStyle = lobbyStyle, // [59v37] 仅大厅消息收小
                        modifier = Modifier
                            .weight(1f)
                            .fillMaxWidth(),
                    )
                    WatchChatInput(compact = compact, capsule = lobbyStyle) // [59v32]
                }
            }
        }
    }
}

// [59v27][59v28] 半屏播放中视频下方观影室：房间信息卡、成员头像排、聊天卡、退出，层次分明。
@Composable
fun WatchRoomHalfPanel(
    state: WatchRoomState,
    modifier: Modifier = Modifier,
) {
    var confirmLeave by remember { mutableStateOf(false) }
    var confirmDissolve by remember { mutableStateOf(false) }
    DisposableEffect(state.roomCode) {
        WatchRoomManager.setChatVisible(true)
        onDispose { WatchRoomManager.setChatVisible(false) }
    }
    val imeVisible = WindowInsets.isImeVisible // [59v39] 键盘弹起隐藏房间卡与退出行，保胶囊输入贴键盘上方
    Column(
        modifier = modifier
            .background(MaterialTheme.colorScheme.surface)
            .imePadding() // [59v39][59v40] edge-to-edge 下 adjustResize 不缩高度，须 imePadding 保胶囊贴键盘上方
            .padding(start = 14.dp, end = 14.dp, top = 12.dp, bottom = 14.dp),
    ) {
        if (!imeVisible) { // [59v39]
        Card(
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surfaceContainerHigh,
            ),
            shape = RoundedCornerShape(20.dp),
            elevation = CardDefaults.cardElevation(defaultElevation = 1.dp),
            modifier = Modifier.fillMaxWidth(),
        ) {
            Column(Modifier.padding(horizontal = 16.dp, vertical = 14.dp)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier
                            .size(38.dp)
                            .clip(CircleShape)
                            .background(MaterialTheme.colorScheme.primaryContainer),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            painter = painterResource(R.drawable.ic_watch_room),
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.onPrimaryContainer,
                            modifier = Modifier.size(21.dp),
                        )
                    }
                    Spacer(Modifier.width(10.dp))
                    Column(Modifier.weight(1f)) {
                        Text(
                            text = "一起看 ${state.roomCode}",
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.SemiBold,
                            color = MaterialTheme.colorScheme.onSurface,
                            maxLines = 1,
                        )
                        Text(
                            text = "${state.onlineCount}/${state.capacity} 人在线" +
                                if (state.isOwner) " · 你是房主" else " · 成员跟随房主",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 1,
                        )
                    }
                    Surface(
                        color = MaterialTheme.colorScheme.primaryContainer,
                        contentColor = MaterialTheme.colorScheme.onPrimaryContainer,
                        shape = RoundedCornerShape(percent = 50),
                    ) {
                        Text(
                            text = if (state.playback?.playing == true) "播放中" else "已暂停",
                            style = MaterialTheme.typography.labelMedium,
                            fontWeight = FontWeight.SemiBold,
                            maxLines = 1,
                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),
                        )
                    }
                }
                state.playback?.let { playback ->
                    Spacer(Modifier.height(8.dp))
                    Text(
                        text = listOf(playback.title, playback.episodeName)
                            .filter { it.isNotEmpty() }
                            .joinToString(" · ")
                            .ifEmpty { "当前剧" },
                        style = MaterialTheme.typography.bodyMedium,
                        fontWeight = FontWeight.Medium,
                        color = MaterialTheme.colorScheme.onSurface,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
                Spacer(Modifier.height(12.dp))
                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                Spacer(Modifier.height(12.dp))
                if (state.members.isEmpty()) {
                    Text(
                        text = "暂无成员信息，稍等连接",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                } else {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .horizontalScroll(rememberScrollState()),
                        horizontalArrangement = Arrangement.spacedBy(12.dp),
                    ) {
                        state.members.forEach { member ->
                            Column(
                                modifier = Modifier.width(56.dp),
                                horizontalAlignment = Alignment.CenterHorizontally,
                            ) {
                                WatchAvatar(member = member, size = 42.dp, showHostLabel = true)
                                Spacer(Modifier.height(5.dp))
                                Text(
                                    text = member.nickname +
                                        if (member.memberId == state.selfId) "（我）" else "",
                                    style = MaterialTheme.typography.labelMedium,
                                    color = MaterialTheme.colorScheme.onSurface,
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis,
                                )
                                Text(
                                    text = when {
                                        member.isOwner -> "房主"
                                        member.online -> "在线"
                                        else -> "离线"
                                    },
                                    style = MaterialTheme.typography.labelSmall,
                                    color = if (member.online) {
                                        MaterialTheme.colorScheme.primary
                                    } else {
                                        MaterialTheme.colorScheme.onSurfaceVariant
                                    },
                                    maxLines = 1,
                                )
                            }
                        }
                    }
                }
            }
        }
        Spacer(Modifier.height(12.dp))
        } // [59v39]
        Card(
            colors = CardDefaults.cardColors(
                containerColor = MaterialTheme.colorScheme.surfaceContainer,
            ),
            shape = RoundedCornerShape(20.dp),
            elevation = CardDefaults.cardElevation(defaultElevation = 1.dp),
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth(),
        ) {
            Column(Modifier.fillMaxSize()) {
                Row(
                    modifier = Modifier.padding(start = 16.dp, end = 16.dp, top = 12.dp, bottom = 8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = "聊天",
                        style = MaterialTheme.typography.titleSmall,
                        fontWeight = FontWeight.SemiBold,
                        color = MaterialTheme.colorScheme.onSurface,
                    )
                    Spacer(Modifier.width(8.dp))
                    Text(
                        text = "${state.onlineCount} 人一起看",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                WatchChatList(
                    state = state,
                    compact = true,
                    lobbyStyle = true, // [59v39] 半屏消息字号同大厅协调
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxWidth(),
                )
                WatchChatInput(compact = true, capsule = true) // [59v39] 半屏一条胶囊输入框，表情/麦克风框内
            }
        }
        if (!imeVisible) { // [59v39] 键盘弹起收起退出/解散行
        Spacer(Modifier.height(12.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            OutlinedButton(
                onClick = { confirmLeave = true },
                shape = RoundedCornerShape(14.dp),
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant),
                colors = ButtonDefaults.outlinedButtonColors(
                    contentColor = MaterialTheme.colorScheme.onSurfaceVariant,
                ),
                modifier = Modifier
                    .weight(1f)
                    .height(46.dp),
            ) { Text("退出房间") }
            if (state.isOwner) {
                Button(
                    onClick = { confirmDissolve = true },
                    shape = RoundedCornerShape(14.dp),
                    colors = ButtonDefaults.buttonColors(
                        containerColor = MaterialTheme.colorScheme.errorContainer,
                        contentColor = MaterialTheme.colorScheme.onErrorContainer,
                    ),
                    modifier = Modifier
                        .weight(1f)
                        .height(46.dp),
                ) { Text("解散房间") }
            }
        }
        } // [59v39]
    }
    if (confirmLeave) {
        AlertDialog(
            onDismissRequest = { confirmLeave = false },
            title = { Text("退出房间？") },
            text = {
                Text(
                    if (state.isOwner) {
                        "退出后房主会转给在线成员，房间不会解散。"
                    } else {
                        "退出后将不再跟随房主播放。"
                    },
                )
            },
            confirmButton = {
                TextButton(
                    onClick = {
                        confirmLeave = false
                        WatchRoomManager.leaveRoom()
                    },
                ) { Text("退出") }
            },
            dismissButton = {
                TextButton(onClick = { confirmLeave = false }) { Text("取消") }
            },
        )
    }
    if (confirmDissolve) {
        AlertDialog(
            onDismissRequest = { confirmDissolve = false },
            title = { Text("解散房间？") },
            text = { Text("所有成员都会被断开，聊天和播放状态不再保留。") },
            confirmButton = {
                TextButton(
                    onClick = {
                        confirmDissolve = false
                        WatchRoomManager.dissolveRoom()
                    },
                ) { Text("解散") }
            },
            dismissButton = {
                TextButton(onClick = { confirmDissolve = false }) { Text("取消") }
            },
        )
    }
}

@Composable
private fun WatchAvatar(
    member: WatchMember,
    size: androidx.compose.ui.unit.Dp,
    showHostLabel: Boolean = false,
) {
    val palette = listOf(
        MaterialTheme.colorScheme.primary,
        MaterialTheme.colorScheme.secondary,
        MaterialTheme.colorScheme.tertiary,
        MaterialTheme.colorScheme.error,
        MaterialTheme.colorScheme.primaryContainer,
        MaterialTheme.colorScheme.secondaryContainer,
        MaterialTheme.colorScheme.tertiaryContainer,
        MaterialTheme.colorScheme.errorContainer,
    )
    val seed = kotlin.math.abs((member.memberId + member.nickname).hashCode())
    val background = if (member.isOwner) {
        MaterialTheme.colorScheme.primary
    } else {
        palette[seed % palette.size]
    }.copy(alpha = if (member.online) 0.92f else 0.45f)
    Box(
        modifier = Modifier
            .size(size)
            .clip(CircleShape)
            .background(background)
            .border(1.dp, Color.White.copy(alpha = 0.72f), CircleShape),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = member.nickname.trim().firstOrNull()?.toString() ?: "客",
            color = Color.White,
            style = if (size >= 40.dp) {
                MaterialTheme.typography.titleMedium
            } else {
                MaterialTheme.typography.labelLarge
            },
            fontWeight = FontWeight.SemiBold,
            maxLines = 1,
        )
        if (showHostLabel && member.isOwner) {
            Box(
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .clip(MaterialTheme.shapes.small)
                    .background(Color.Black.copy(alpha = 0.66f))
                    .padding(horizontal = 4.dp),
            ) {
                Text(
                    text = "房主",
                    color = Color.White,
                    style = MaterialTheme.typography.labelSmall,
                    maxLines = 1,
                    softWrap = false,
                )
            }
        }
    }
}

@Composable
fun WatchRoomOverlay(
    state: WatchRoomState,
    controlsVisible: Boolean,
    modifier: Modifier = Modifier,
) {
    var showMembers by rememberSaveable(state.roomCode) { mutableStateOf(false) }
    var membersCollapsed by rememberSaveable(state.roomCode) { mutableStateOf(false) }
    var chatCollapsed by rememberSaveable(state.roomCode) { mutableStateOf(false) }
    var sidesVisible by rememberSaveable(state.roomCode) { mutableStateOf(true) }
    val sidesAlpha by animateFloatAsState(
        targetValue = if (controlsVisible) 0.15f else 1f,
        animationSpec = tween(300),
        label = "watchSidesAlpha",
    )
    DisposableEffect(state.roomCode, controlsVisible, sidesVisible, chatCollapsed) {
        WatchRoomManager.setChatVisible(!controlsVisible && sidesVisible && !chatCollapsed)
        onDispose { WatchRoomManager.setChatVisible(false) }
    }
    BoxWithConstraints(modifier = modifier.imePadding()) {
        // [59v8] 参考腾讯一起看：左下透明聊天，右下成员，成员面板从右侧展开。
        if (sidesVisible && chatCollapsed) {
            Surface(
                color = Color.Black.copy(alpha = 0.48f),
                contentColor = Color.White,
                shape = MaterialTheme.shapes.large,
                modifier = Modifier
                    .alpha(sidesAlpha)
                    .align(Alignment.BottomStart)
                    .padding(start = 14.dp, bottom = 48.dp)
                    .clickable(enabled = !controlsVisible) { chatCollapsed = false },
            ) {
                Row(
                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = "聊天",
                        style = MaterialTheme.typography.labelLarge,
                        fontWeight = FontWeight.SemiBold,
                    )
                    if (state.unread > 0) {
                        Spacer(Modifier.width(6.dp))
                        Box(
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(MaterialTheme.colorScheme.error)
                                .padding(horizontal = 6.dp, vertical = 1.dp),
                        ) {
                            Text(
                                text = state.unread.coerceAtMost(99).toString(),
                                color = MaterialTheme.colorScheme.onError,
                                style = MaterialTheme.typography.labelSmall,
                                fontWeight = FontWeight.SemiBold,
                            )
                        }
                    }
                }
            }
        } else if (sidesVisible) {
            Column(
                modifier = Modifier
                    .alpha(sidesAlpha)
                    .align(Alignment.BottomStart)
                    .padding(start = 14.dp, bottom = 42.dp)
                    .fillMaxWidth(0.58f)
                    .widthIn(max = 620.dp)
                    .fillMaxHeight(0.60f),
            ) {
                WatchChatList(
                    state = state,
                    compact = true,
                    overlay = true,
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxWidth(),
                )
                Spacer(Modifier.height(8.dp))
                WatchChatInput(
                    compact = true,
                    overlay = true,
                    enabled = !controlsVisible,
                    onCollapse = { chatCollapsed = true },
                )
            }
        }

        if (controlsVisible) {
            Surface(
                color = Color.Black.copy(alpha = 0.62f),
                contentColor = Color.White,
                shape = MaterialTheme.shapes.large,
                modifier = Modifier
                    .align(Alignment.TopEnd)
                    .padding(top = 68.dp, end = 14.dp)
                    .clickable { sidesVisible = !sidesVisible },
            ) {
                Text(
                    text = "一起看 ${state.roomCode} · " + if (sidesVisible) "关闭" else "展开",
                    style = MaterialTheme.typography.labelMedium,
                    fontWeight = FontWeight.SemiBold,
                    maxLines = 1,
                    softWrap = false,
                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 5.dp),
                )
            }
        }

        if (sidesVisible && showMembers) {
            Card(
                colors = CardDefaults.cardColors(
                    containerColor = Color.Black.copy(alpha = 0.88f),
                    contentColor = Color.White,
                ),
                shape = MaterialTheme.shapes.large,
                modifier = Modifier
                    .alpha(sidesAlpha)
                    .align(Alignment.CenterEnd)
                    .padding(end = 14.dp, top = 54.dp, bottom = 48.dp)
                    .width(300.dp)
                    .fillMaxHeight(0.82f),
            ) {
                Column(Modifier.fillMaxSize()) {
                    Row(
                        modifier = Modifier.padding(start = 16.dp, end = 6.dp, top = 10.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Text(
                            text = "一起看模式",
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.SemiBold,
                            color = Color.White,
                            modifier = Modifier.weight(1f),
                        )
                        TextButton(onClick = { showMembers = false }, enabled = !controlsVisible) {
                            Text("收起", color = Color.White)
                        }
                    }
                    Text(
                        text = "房间人数 ${state.onlineCount}/${state.capacity} · 房间码 ${state.roomCode}",
                        style = MaterialTheme.typography.bodySmall,
                        color = Color.White.copy(alpha = 0.72f),
                        modifier = Modifier.padding(horizontal = 16.dp),
                    )
                    Spacer(Modifier.height(8.dp))
                    WatchMemberList(
                        state = state,
                        modifier = Modifier
                            .weight(1f)
                            .fillMaxWidth(),
                    )
                }
            }
        } else if (sidesVisible && membersCollapsed) {
            // [59v13] 收起后只留房主在外面，点房主头像重新展开全部成员。
            val host = state.members.firstOrNull { it.isOwner } ?: state.members.firstOrNull()
            if (host != null) {
                Box(
                    modifier = Modifier
                        .alpha(sidesAlpha)
                        .align(Alignment.BottomEnd)
                        .padding(end = 14.dp, bottom = 48.dp)
                        .clickable(enabled = !controlsVisible) { membersCollapsed = false },
                ) {
                    WatchAvatar(member = host, size = 44.dp)
                }
            }
        } else if (sidesVisible) {
            Column(
                modifier = Modifier
                    .alpha(sidesAlpha)
                    .align(Alignment.BottomEnd)
                    .padding(end = 14.dp, bottom = 48.dp)
                    .pointerInput(Unit) {
                        // [59v17] 整个成员区右划 28dp 就收起，避免贴右边缘划不出 56dp。
                        var totalX = 0f
                        detectHorizontalDragGestures(
                            onDragStart = { totalX = 0f },
                            onHorizontalDrag = { change, dragAmount ->
                                change.consume()
                                totalX += dragAmount
                                if (totalX > 28.dp.toPx()) membersCollapsed = true
                            },
                        )
                    },
                horizontalAlignment = Alignment.End,
                verticalArrangement = Arrangement.spacedBy(7.dp),
            ) {
                Box(
                    modifier = Modifier
                        .size(38.dp)
                        .clip(CircleShape)
                        .background(Color.Black.copy(alpha = 0.48f))
                        .clickable(enabled = !controlsVisible) { showMembers = true },
                    contentAlignment = Alignment.Center,
                ) {
                    Text(
                        text = "+",
                        color = Color.White,
                        style = MaterialTheme.typography.titleLarge,
                        fontWeight = FontWeight.SemiBold,
                    )
                }
                state.members
                    .sortedWith(
                        compareByDescending<WatchMember> { it.isOwner }
                            .thenByDescending { it.online },
                    )
                    .take(8)
                    .forEach { member ->
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier
                                .clickable(enabled = !controlsVisible) { showMembers = true },
                        ) {
                            Text(
                                text = member.nickname +
                                    if (member.memberId == state.selfId) " · 我" else "",
                                color = Color.White,
                                style = MaterialTheme.typography.labelLarge,
                                fontWeight = FontWeight.SemiBold,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                                modifier = Modifier.widthIn(max = 110.dp),
                            )
                            Spacer(Modifier.width(8.dp))
                            WatchAvatar(member = member, size = 44.dp, showHostLabel = true)
                        }
                    }
            }
        }
    }
}

@Composable
private fun WatchMemberList(state: WatchRoomState, modifier: Modifier = Modifier) {
    LazyColumn(
        modifier = modifier,
        contentPadding = androidx.compose.foundation.layout.PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        items(state.members, key = { it.memberId }) { member ->
            WatchMemberRow(state = state, member = member)
        }
        if (state.members.isEmpty()) {
            item {
                Text(
                    text = "暂无成员信息，点刷新或稍等连接",
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    style = MaterialTheme.typography.bodyMedium,
                )
            }
        }
    }
}

@Composable
private fun WatchMemberRow(state: WatchRoomState, member: WatchMember) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        WatchAvatar(member = member, size = 38.dp)
        Spacer(Modifier.width(10.dp))
        Column(Modifier.weight(1f)) {
            Text(
                text = member.nickname +
                    if (member.memberId == state.selfId) "（我）" else "" +
                    if (member.isOwner) " · 房主" else "",
                style = MaterialTheme.typography.bodyLarge,
                color = MaterialTheme.colorScheme.onSurface,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            Text(
                text = memberStatusText(member),
                style = MaterialTheme.typography.bodySmall,
                color = if (member.error.isNullOrEmpty()) {
                    MaterialTheme.colorScheme.onSurfaceVariant
                } else {
                    MaterialTheme.colorScheme.error
                },
                maxLines = 2,
                overflow = TextOverflow.Ellipsis,
            )
        }
        if (state.isOwner && member.online && member.memberId != state.selfId) {
            TextButton(onClick = { WatchRoomManager.transferOwner(member.memberId) }) {
                Text("转房主")
            }
        }
    }
}

private fun memberStatusText(member: WatchMember): String {
    if (member.isOwner) return "房主 · 播放中" // [59v25]
    if (!member.online) return "offline · 已离线"
    if (!member.error.isNullOrEmpty()) return member.error
    return when {
        member.buffering -> "buffering · 缓冲中"
        member.ready -> "ready · 已同步"
        else -> "online · 等待同步"
    }
}

@Composable
private fun WatchChatList(
    state: WatchRoomState,
    compact: Boolean = false,
    overlay: Boolean = false,
    lobbyStyle: Boolean = false, // [59v37] 仅大厅消息字号收小，半屏/抽屉/全屏不变
    modifier: Modifier = Modifier,
) {
    val context = LocalContext.current
    val listState = rememberLazyListState()
    var playingVoiceId by remember { mutableStateOf("") }
    var voicePlayer by remember { mutableStateOf<MediaPlayer?>(null) }
    val duckFocus = remember(context) { WatchDuckFocus(context) }
    fun abandonDuck() = duckFocus.abandon()
    fun requestDuck() = duckFocus.request()
    DisposableEffect(Unit) {
        onDispose {
            runCatching { voicePlayer?.release() }
            voicePlayer = null
            abandonDuck()
        }
    }
    fun stopVoice() {
        runCatching { voicePlayer?.stop() }
        runCatching { voicePlayer?.release() }
        voicePlayer = null
        playingVoiceId = ""
        abandonDuck()
    }
    fun toggleVoice(chat: WatchChat) {
        if (chat.audioBase64.isEmpty()) return
        if (playingVoiceId == chat.id) {
            stopVoice()
            return
        }
        stopVoice()
        runCatching {
            val file = File(context.cacheDir, "watch_voice_play.amr")
            file.writeBytes(Base64.decode(chat.audioBase64, Base64.DEFAULT))
            val player = MediaPlayer()
            player.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build(),
            )
            player.setDataSource(file.absolutePath)
            player.setOnCompletionListener {
                runCatching { it.release() }
                if (voicePlayer === it) voicePlayer = null
                if (playingVoiceId == chat.id) playingVoiceId = ""
                abandonDuck()
            }
            player.setOnErrorListener { mp, _, _ ->
                runCatching { mp.release() }
                if (voicePlayer === mp) voicePlayer = null
                if (playingVoiceId == chat.id) playingVoiceId = ""
                abandonDuck()
                true
            }
            player.prepare()
            voicePlayer = player
            playingVoiceId = chat.id
            requestDuck()
            player.start()
        }.onFailure {
            stopVoice()
        }
    }
    LaunchedEffect(state.chats.size) {
        if (state.chats.isNotEmpty()) {
            listState.animateScrollToItem(state.chats.lastIndex)
        }
    }
    LazyColumn(
        state = listState,
        modifier = modifier,
        contentPadding = androidx.compose.foundation.layout.PaddingValues(
            horizontal = if (overlay) 0.dp else 14.dp,
            vertical = if (overlay) 4.dp else if (lobbyStyle) 6.dp else if (compact) 8.dp else 14.dp, // [59v37]
        ),
        verticalArrangement = Arrangement.spacedBy(if (overlay) 6.dp else if (lobbyStyle) 6.dp else if (compact) 7.dp else 10.dp), // [59v37]
    ) {
        items(state.chats, key = { it.id.ifEmpty { it.seq.toString() } }) { chat ->
            val mine = chat.memberId != null && chat.memberId == state.selfId
            val bubbleColor = when {
                overlay -> Color.Black.copy(alpha = 0.18f)
                chat.kind == "system" -> MaterialTheme.colorScheme.surfaceContainerHigh
                mine -> MaterialTheme.colorScheme.primaryContainer
                else -> MaterialTheme.colorScheme.surfaceContainerHigh
            }
            val bubbleContentColor = when {
                overlay -> Color.White
                chat.kind == "system" -> MaterialTheme.colorScheme.onSurfaceVariant
                mine -> MaterialTheme.colorScheme.onPrimaryContainer
                else -> MaterialTheme.colorScheme.onSurface
            }
            Column(
                modifier = Modifier.fillMaxWidth(),
                horizontalAlignment = when {
                    overlay -> Alignment.Start
                    chat.kind == "system" -> Alignment.CenterHorizontally
                    mine -> Alignment.End
                    else -> Alignment.Start
                },
            ) {
                if (!overlay && chat.kind != "system") {
                    Text(
                        text = chat.nickname,
                        style = MaterialTheme.typography.labelSmall,
                        color = if (overlay) {
                            Color.White.copy(alpha = 0.78f)
                        } else {
                            MaterialTheme.colorScheme.onSurfaceVariant
                        },
                    )
                    Spacer(Modifier.height(2.dp))
                }
                Surface(
                    color = bubbleColor,
                    contentColor = bubbleContentColor,
                    shape = if (overlay) RoundedCornerShape(16.dp) else MaterialTheme.shapes.medium,
                    border = if (overlay) BorderStroke(1.dp, Color.White.copy(alpha = 0.55f)) else null,
                    modifier = if (chat.kind == "voice" && chat.audioBase64.isNotEmpty()) {
                        Modifier.clickable { toggleVoice(chat) }
                    } else {
                        Modifier
                    },
                ) {
                    if (chat.kind == "voice") {
                        val seconds = ((chat.durationMs + 999L) / 1000L).coerceAtLeast(1L)
                        val playing = playingVoiceId == chat.id
                        Column(
                            modifier = Modifier
                                .widthIn(
                                    min = if (overlay) 170.dp else 168.dp,
                                    max = if (overlay) 250.dp else 248.dp,
                                )
                                .padding(
                                    horizontal = if (lobbyStyle) 9.dp else 10.dp, // [59v37]
                                    vertical = if (lobbyStyle) 5.dp else 6.dp,
                                ),
                        ) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text(
                                    text = if (playing) "暂停" else "播放",
                                    style = if (overlay) {
                                        TextStyle(fontSize = 13.sp, lineHeight = 18.sp)
                                    } else {
                                        MaterialTheme.typography.labelLarge
                                    },
                                    fontWeight = FontWeight.SemiBold,
                                )
                                Spacer(Modifier.width(10.dp))
                                Row(
                                    modifier = Modifier.weight(1f),
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(3.dp),
                                ) {
                                    repeat(12) { index ->
                                        val seed = kotlin.math.abs(chat.id.hashCode() + index * 17)
                                        Box(
                                            modifier = Modifier
                                                .width(3.dp)
                                                .height((6 + seed % 13).dp)
                                                .clip(CircleShape)
                                                .background(bubbleContentColor),
                                        )
                                    }
                                }
                                Spacer(Modifier.width(10.dp))
                                Text(
                                    text = "${seconds}秒",
                                    style = if (overlay) {
                                        TextStyle(fontSize = 13.sp, lineHeight = 18.sp)
                                    } else {
                                        MaterialTheme.typography.labelLarge
                                    },
                                    fontWeight = FontWeight.SemiBold,
                                )
                            }
                            Spacer(Modifier.height(3.dp))
                            Text(
                                text = if (chat.audioBase64.isEmpty()) {
                                    "语音已过期"
                                } else if (playing) {
                                    "正在播放，点按暂停"
                                } else {
                                    "点按播放语音"
                                },
                                style = if (overlay) {
                                    TextStyle(fontSize = 12.sp, lineHeight = 16.sp)
                                } else {
                                    MaterialTheme.typography.bodySmall
                                },
                            )
                        }
                    } else if (overlay) {
                        Row(
                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 5.dp),
                            verticalAlignment = Alignment.Top,
                        ) {
                            if (chat.kind == "system") {
                                Icon(
                                    painter = painterResource(R.drawable.ic_watch_speaker),
                                    contentDescription = null,
                                    tint = Color.White,
                                    modifier = Modifier
                                        .padding(top = 2.dp)
                                        .size(18.dp),
                                )
                                Spacer(Modifier.width(8.dp))
                            }
                            Text(
                                text = buildAnnotatedString {
                                    if (chat.kind != "system") {
                                        withStyle(
                                            SpanStyle(
                                                color = Color.White.copy(alpha = 0.82f),
                                                fontWeight = FontWeight.SemiBold,
                                            ),
                                        ) {
                                            append(chat.nickname)
                                            append(" : ")
                                        }
                                    }
                                    append(chat.content)
                                },
                                style = if (chat.kind == "emoji") {
                                    TextStyle(fontSize = 18.sp, lineHeight = 23.sp)
                                } else {
                                    TextStyle(fontSize = 13.sp, lineHeight = 18.sp)
                                },
                            )
                        }
                    } else {
                        Text(
                            text = chat.content,
                            style = when { // [59v37] 大厅消息收小一档与输入框协调
                                chat.kind == "emoji" && lobbyStyle ->
                                    TextStyle(fontSize = 20.sp, lineHeight = 26.sp)
                                chat.kind == "emoji" ->
                                    MaterialTheme.typography.headlineSmall
                                lobbyStyle ->
                                    TextStyle(fontSize = 13.sp, lineHeight = 18.sp)
                                else -> MaterialTheme.typography.bodyMedium
                            },
                            modifier = Modifier.padding(
                                horizontal = if (lobbyStyle) 10.dp else 12.dp,
                                vertical = if (lobbyStyle) 6.dp else 8.dp,
                            ),
                        )
                    }
                }
            }
        }
        if (state.chats.isEmpty()) {
            item {
                Text(
                    text = "还没有聊天消息",
                    color = if (overlay) {
                        Color.White.copy(alpha = 0.78f)
                    } else {
                        MaterialTheme.colorScheme.onSurfaceVariant
                    },
                    style = if (overlay) {
                        TextStyle(fontSize = 13.sp, lineHeight = 18.sp)
                    } else {
                        MaterialTheme.typography.bodyMedium
                    },
                )
            }
        }
    }
}

@Composable
private fun WatchChatInput(
    compact: Boolean = false,
    overlay: Boolean = false,
    enabled: Boolean = true,
    onCollapse: (() -> Unit)? = null,
    capsule: Boolean = false, // [59v32] 大厅一条胶囊输入框
) {
    val context = LocalContext.current
    var text by rememberSaveable { mutableStateOf("") }
    var recording by remember { mutableStateOf(false) }
    var recordSeconds by remember { mutableStateOf(0) }
    var voiceStatus by remember { mutableStateOf("") }
    var showEmoji by remember { mutableStateOf(false) }
    var voiceMode by rememberSaveable { mutableStateOf(false) } // [59v11] 点麦克风切换语音输入
    var recorder by remember { mutableStateOf<MediaRecorder?>(null) }
    var voiceFile by remember { mutableStateOf<File?>(null) }
    var recordStartedAt by remember { mutableStateOf(0L) }
    val duckFocus = remember(context) { WatchDuckFocus(context) } // [59v7]
    val permissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted ->
        voiceStatus = if (granted) "麦克风已授权，再按住说话" else "没有麦克风权限，不能发语音"
    }
    fun releaseRecorder() {
        runCatching { recorder?.release() }
        recorder = null
    }
    fun stopRecording() {
        if (!recording && recorder == null) return
        val durationMs = (System.currentTimeMillis() - recordStartedAt).coerceAtLeast(0L)
        val file = voiceFile
        val currentRecorder = recorder
        recording = false
        recorder = null
        duckFocus.abandon() // [59v7] 松开恢复电影声
        val stopped = runCatching { currentRecorder?.stop() }.isSuccess
        runCatching { currentRecorder?.release() }
        if (!stopped || file == null || !file.exists() || durationMs < 700L) {
            voiceStatus = "说话太短，没有发送"
            runCatching { file?.delete() }
            return
        }
        val sent = runCatching {
            val bytes = file.readBytes()
            val audioBase64 = Base64.encodeToString(bytes, Base64.NO_WRAP)
            WatchRoomManager.sendVoice(durationMs.coerceAtMost(30_000L), audioBase64)
        }.getOrDefault(false)
        voiceStatus = if (sent) "" else "语音发送失败，请重试"
        runCatching { file.delete() }
    }
    fun startRecording() {
        if (recording) return
        if (context.checkSelfPermission(Manifest.permission.RECORD_AUDIO) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            voiceStatus = "需要麦克风权限"
            permissionLauncher.launch(Manifest.permission.RECORD_AUDIO)
            return
        }
        runCatching {
            val file = File(context.cacheDir, "watch_voice_record.amr")
            if (file.exists()) file.delete()
            @Suppress("DEPRECATION")
            val nextRecorder = MediaRecorder()
            nextRecorder.setAudioSource(MediaRecorder.AudioSource.MIC)
            nextRecorder.setOutputFormat(MediaRecorder.OutputFormat.AMR_NB)
            nextRecorder.setAudioEncoder(MediaRecorder.AudioEncoder.AMR_NB)
            nextRecorder.setAudioSamplingRate(8_000)
            nextRecorder.setAudioEncodingBitRate(12_200)
            nextRecorder.setMaxDuration(30_000)
            nextRecorder.setOutputFile(file.absolutePath)
            nextRecorder.prepare()
            nextRecorder.start()
            voiceFile = file
            recorder = nextRecorder
            recordStartedAt = System.currentTimeMillis()
            recordSeconds = 0
            recording = true
            duckFocus.request() // [59v7] 说话时压低电影声
            voiceStatus = ""
        }.onFailure {
            releaseRecorder()
            recording = false
            duckFocus.abandon()
            voiceStatus = "录音启动失败，请检查麦克风"
        }
    }
    LaunchedEffect(recording) {
        while (recording) {
            delay(200L)
            recordSeconds = ((System.currentTimeMillis() - recordStartedAt) / 1000L)
                .toInt()
                .coerceIn(0, 30)
            if (recordSeconds >= 30) stopRecording()
        }
    }
    DisposableEffect(Unit) {
        onDispose {
            runCatching { recorder?.stop() }
            releaseRecorder()
            duckFocus.abandon()
            runCatching { voiceFile?.delete() }
        }
    }
    if (overlay) {
        // [59v11] 参考图胶囊输入框：聊天图标、输入、表情、麦克风都在框内且真实可用。
        Column {
            if (showEmoji) {
                Surface(
                    color = Color.Black.copy(alpha = 0.50f),
                    contentColor = Color.White,
                    shape = RoundedCornerShape(22.dp),
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        listOf("😀", "😂", "👍", "❤️", "🍿", "🎉", "😮", "👏").forEach { emoji ->
                            Box(
                                modifier = Modifier
                                    .size(44.dp)
                                    .clip(CircleShape)
                                    .clickable {
                                        WatchRoomManager.sendChat("emoji", emoji)
                                        showEmoji = false
                                    },
                                contentAlignment = Alignment.Center,
                            ) {
                                Text(
                                    text = emoji,
                                    style = TextStyle(fontSize = 24.sp, lineHeight = 30.sp),
                                )
                            }
                        }
                    }
                }
                Spacer(Modifier.height(8.dp))
            }
            if (voiceStatus.isNotEmpty() && !recording) {
                Surface(
                    color = Color.Black.copy(alpha = 0.50f),
                    contentColor = Color.White,
                    shape = RoundedCornerShape(16.dp),
                ) {
                    Text(
                        text = voiceStatus,
                        style = TextStyle(fontSize = 14.sp, lineHeight = 20.sp),
                        modifier = Modifier.padding(horizontal = 12.dp, vertical = 7.dp),
                    )
                }
                Spacer(Modifier.height(8.dp))
            }
            Row(verticalAlignment = Alignment.CenterVertically) {
                Surface(
                    color = Color.Black.copy(alpha = if (recording) 0.38f else 0.20f),
                    contentColor = Color.White,
                    shape = RoundedCornerShape(19.dp),
                    modifier = Modifier
                        .widthIn(max = 300.dp)
                        .weight(1f, fill = false)
                        .height(38.dp),
                ) {
                    Row(
                        modifier = Modifier
                            .fillMaxSize()
                            .padding(start = 12.dp, end = 4.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Icon(
                            painter = painterResource(R.drawable.ic_watch_chat),
                            contentDescription = null,
                            tint = Color.White.copy(alpha = 0.92f),
                            modifier = Modifier.size(22.dp),
                        )
                        Spacer(Modifier.width(8.dp))
                        if (voiceMode) {
                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .height(32.dp)
                                    .clip(RoundedCornerShape(16.dp))
                                    .background(
                                        if (recording) {
                                            MaterialTheme.colorScheme.error.copy(alpha = 0.72f)
                                        } else {
                                            Color.White.copy(alpha = 0.10f)
                                        },
                                    )
                                    .pointerInput(Unit) {
                                        awaitPointerEventScope {
                                            while (true) {
                                                val down = awaitPointerEvent().changes
                                                    .firstOrNull { it.changedToDown() } ?: continue
                                                down.consume()
                                                startRecording()
                                                while (true) {
                                                    val event = awaitPointerEvent()
                                                    val change = event.changes
                                                        .firstOrNull { it.id == down.id } ?: break
                                                    change.consume()
                                                    if (!change.pressed) break
                                                }
                                                stopRecording()
                                            }
                                        }
                                    },
                                contentAlignment = Alignment.Center,
                            ) {
                                Text(
                                    text = if (recording) {
                                        "正在录音 ${recordSeconds}秒，松开发送"
                                    } else {
                                        "按住说话"
                                    },
                                    style = TextStyle(fontSize = 15.sp, lineHeight = 20.sp),
                                    fontWeight = FontWeight.SemiBold,
                                    maxLines = 1,
                                )
                            }
                        } else {
                            Box(
                                modifier = Modifier.weight(1f),
                                contentAlignment = Alignment.CenterStart,
                            ) {
                                if (text.isEmpty()) {
                                    Text(
                                        text = "和朋友们边看边聊吧",
                                        color = Color.White.copy(alpha = 0.72f),
                                        style = TextStyle(fontSize = 15.sp, lineHeight = 20.sp),
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                    )
                                }
                                BasicTextField(
                                    value = text,
                                    enabled = enabled,
                                    onValueChange = { text = it.take(500) },
                                    singleLine = true,
                                    textStyle = TextStyle(
                                        color = Color.White,
                                        fontSize = 15.sp,
                                        lineHeight = 20.sp,
                                    ),
                                    cursorBrush = SolidColor(Color.White),
                                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Send),
                                    keyboardActions = KeyboardActions(
                                        onSend = {
                                            if (text.isNotBlank()) {
                                                WatchRoomManager.sendChat("text", text)
                                                text = ""
                                            }
                                        },
                                    ),
                                    modifier = Modifier.fillMaxWidth(),
                                )
                            }
                        }
                        Spacer(Modifier.width(4.dp))
                        Box(
                            modifier = Modifier
                                .size(34.dp)
                                .clip(CircleShape)
                                .background(
                                    if (showEmoji) {
                                        Color.White.copy(alpha = 0.16f)
                                    } else {
                                        Color.Transparent
                                    },
                                )
                                .clickable(enabled = enabled) { showEmoji = !showEmoji },
                            contentAlignment = Alignment.Center,
                        ) {
                            Icon(
                                painter = painterResource(R.drawable.ic_watch_emoji),
                                contentDescription = "表情",
                                tint = Color.White,
                                modifier = Modifier.size(23.dp),
                            )
                        }
                        if (voiceMode) {
                            Box(
                                modifier = Modifier
                                    .size(34.dp)
                                    .clip(CircleShape)
                                    .clickable(enabled = enabled && !recording) {
                                        voiceMode = false
                                        showEmoji = false
                                    },
                                contentAlignment = Alignment.Center,
                            ) {
                                Icon(
                                    painter = painterResource(R.drawable.ic_watch_keyboard),
                                    contentDescription = "切换文字输入",
                                    tint = Color.White,
                                    modifier = Modifier.size(23.dp),
                                )
                            }
                        } else if (text.isBlank()) {
                            Box(
                                modifier = Modifier
                                    .size(34.dp)
                                    .clip(CircleShape)
                                    .clickable(enabled = enabled) {
                                        voiceMode = true
                                        showEmoji = false
                                    },
                                contentAlignment = Alignment.Center,
                            ) {
                                Icon(
                                    painter = painterResource(R.drawable.ic_watch_mic),
                                    contentDescription = "切换语音输入",
                                    tint = Color.White,
                                    modifier = Modifier.size(23.dp),
                                )
                            }
                        } else {
                            Box(
                                modifier = Modifier
                                    .height(30.dp)
                                    .clip(RoundedCornerShape(15.dp))
                                    .background(MaterialTheme.colorScheme.primary)
                                    .clickable(enabled = enabled) {
                                        WatchRoomManager.sendChat("text", text)
                                        text = ""
                                    }
                                    .padding(horizontal = 14.dp),
                                contentAlignment = Alignment.Center,
                            ) {
                                Text(
                                    text = "发送",
                                    color = MaterialTheme.colorScheme.onPrimary,
                                    style = TextStyle(fontSize = 15.sp, lineHeight = 20.sp),
                                    fontWeight = FontWeight.SemiBold,
                                    maxLines = 1,
                                    softWrap = false,
                                )
                            }
                        }
                    }
                }
                if (onCollapse != null) {
                    Spacer(Modifier.width(8.dp))
                    Box(
                        modifier = Modifier
                            .size(52.dp)
                            .clip(CircleShape)
                            .background(Color.Black.copy(alpha = 0.42f))
                            .clickable(enabled = enabled, onClick = onCollapse),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            painter = painterResource(R.drawable.ic_watch_collapse),
                            contentDescription = "收起聊天区域",
                            tint = Color.White,
                            modifier = Modifier.size(28.dp),
                        )
                    }
                }
            }
        }
        return
    }
    if (capsule) {
        // [59v32] 大厅胶囊输入框：表情/麦克风在框内、发送在右侧，按住说话切换保留。
        Column(
            Modifier.padding(horizontal = 10.dp, vertical = 6.dp), // [59v35][59v36] 输入区收小给消息区让高
        ) {
            if (showEmoji) {
                Surface(
                    color = MaterialTheme.colorScheme.surfaceContainerHigh.copy(alpha = 0.92f),
                    shape = RoundedCornerShape(22.dp),
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        listOf("😀", "😂", "👍", "❤️", "🍿", "🎉", "😮", "👏").forEach { emoji ->
                            Box(
                                modifier = Modifier
                                    .size(40.dp)
                                    .clip(CircleShape)
                                    .clickable {
                                        WatchRoomManager.sendChat("emoji", emoji)
                                        showEmoji = false
                                    },
                                contentAlignment = Alignment.Center,
                            ) {
                                Text(
                                    text = emoji,
                                    style = TextStyle(fontSize = 22.sp, lineHeight = 28.sp),
                                )
                            }
                        }
                    }
                }
                Spacer(Modifier.height(8.dp))
            }
            Surface(
                color = MaterialTheme.colorScheme.surfaceContainerHigh.copy(alpha = 0.65f),
                shape = RoundedCornerShape(20.dp), // [59v36]
                border = BorderStroke(
                    1.dp,
                    MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.65f),
                ),
                modifier = Modifier
                    .fillMaxWidth()
                    .height(40.dp), // [59v35][59v36] 胶囊输入收小给消息区让高
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(start = 4.dp, end = 4.dp), // [59v36]
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Box(
                        modifier = Modifier
                            .size(32.dp) // [59v36]
                            .clip(CircleShape)
                            .background(
                                if (showEmoji) {
                                    MaterialTheme.colorScheme.primary.copy(alpha = 0.18f)
                                } else {
                                    Color.Transparent
                                },
                            )
                            .clickable(enabled = enabled) { showEmoji = !showEmoji },
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            painter = painterResource(R.drawable.ic_watch_emoji),
                            contentDescription = "表情",
                            tint = MaterialTheme.colorScheme.onSurface,
                            modifier = Modifier.size(21.dp), // [59v36]
                        )
                    }
                    if (voiceMode) {
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .height(32.dp) // [59v36]
                                .clip(RoundedCornerShape(16.dp))
                                .background(
                                    if (recording) {
                                        MaterialTheme.colorScheme.error.copy(alpha = 0.72f)
                                    } else {
                                        MaterialTheme.colorScheme.surface.copy(alpha = 0.45f)
                                    },
                                )
                                .pointerInput(Unit) {
                                    awaitPointerEventScope {
                                        while (true) {
                                            val down = awaitPointerEvent().changes
                                                .firstOrNull { it.changedToDown() } ?: continue
                                            down.consume()
                                            startRecording()
                                            while (true) {
                                                val event = awaitPointerEvent()
                                                val change = event.changes
                                                    .firstOrNull { it.id == down.id } ?: break
                                                change.consume()
                                                if (!change.pressed) break
                                            }
                                            stopRecording()
                                        }
                                    }
                                },
                            contentAlignment = Alignment.Center,
                        ) {
                            Text(
                                text = if (recording) {
                                    "正在录音 ${recordSeconds}秒，松开发送"
                                } else {
                                    "按住说话"
                                },
                                color = MaterialTheme.colorScheme.onSurface,
                                style = TextStyle(fontSize = 14.sp, lineHeight = 19.sp), // [59v36]
                                fontWeight = FontWeight.SemiBold,
                                maxLines = 1,
                            )
                        }
                    } else {
                        Box(
                            modifier = Modifier.weight(1f),
                            contentAlignment = Alignment.CenterStart,
                        ) {
                            if (text.isEmpty()) {
                                Text(
                                    text = "说点什么",
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    style = TextStyle(fontSize = 14.sp, lineHeight = 19.sp), // [59v36]
                                    maxLines = 1,
                                )
                            }
                            BasicTextField(
                                value = text,
                                enabled = enabled,
                                onValueChange = { text = it.take(500) },
                                singleLine = true,
                                textStyle = TextStyle(
                                    color = MaterialTheme.colorScheme.onSurface,
                                    fontSize = 14.sp, // [59v36]
                                    lineHeight = 19.sp,
                                ),
                                cursorBrush = SolidColor(MaterialTheme.colorScheme.primary),
                                keyboardOptions = KeyboardOptions(imeAction = ImeAction.Send),
                                keyboardActions = KeyboardActions(
                                    onSend = {
                                        if (text.isNotBlank()) {
                                            WatchRoomManager.sendChat("text", text)
                                            text = ""
                                        }
                                    },
                                ),
                                modifier = Modifier.fillMaxWidth(),
                            )
                        }
                    }
                    Box(
                        modifier = Modifier
                            .size(32.dp) // [59v36]
                            .clip(CircleShape)
                            .clickable(enabled = enabled && !recording) {
                                voiceMode = !voiceMode
                                showEmoji = false
                            },
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            painter = painterResource(
                                if (voiceMode) {
                                    R.drawable.ic_watch_keyboard
                                } else {
                                    R.drawable.ic_watch_mic
                                },
                            ),
                            contentDescription = if (voiceMode) "切换文字输入" else "切换语音输入",
                            tint = MaterialTheme.colorScheme.onSurface,
                            modifier = Modifier.size(21.dp), // [59v36]
                        )
                    }
                    Spacer(Modifier.width(2.dp))
                    Box(
                        modifier = Modifier
                            .height(30.dp) // [59v36]
                            .clip(RoundedCornerShape(15.dp))
                            .background(
                                MaterialTheme.colorScheme.primary.copy(
                                    alpha = if (text.isBlank()) 0.45f else 1f,
                                ),
                            )
                            .clickable(enabled = enabled && text.isNotBlank()) {
                                WatchRoomManager.sendChat("text", text)
                                text = ""
                            }
                            .padding(horizontal = 13.dp), // [59v36]
                        contentAlignment = Alignment.Center,
                    ) {
                        Text(
                            text = "发送",
                            color = MaterialTheme.colorScheme.onPrimary,
                            style = TextStyle(fontSize = 13.sp, lineHeight = 19.sp), // [59v36]
                            fontWeight = FontWeight.SemiBold,
                            maxLines = 1,
                            softWrap = false,
                        )
                    }
                }
            }
            if (voiceStatus.isNotEmpty()) {
                Spacer(Modifier.height(5.dp))
                Text(
                    text = voiceStatus,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.error,
                    modifier = Modifier.fillMaxWidth(),
                )
            }
        }
        return
    }
    Column(
        Modifier.padding(
            horizontal = if (overlay) 0.dp else 12.dp,
            vertical = if (overlay) 0.dp else if (compact) 6.dp else 10.dp,
        ),
    ) {
        if (!compact) {
            Row(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                listOf("😀", "😂", "👍", "❤️", "🍿").forEach { emoji ->
                    TextButton(
                        onClick = { WatchRoomManager.sendChat("emoji", emoji) },
                        contentPadding = androidx.compose.foundation.layout.PaddingValues(
                            horizontal = 8.dp,
                            vertical = 4.dp,
                        ),
                    ) {
                        Text(emoji, style = MaterialTheme.typography.titleMedium)
                    }
                }
            }
        }
        Row(verticalAlignment = Alignment.CenterVertically) {
            OutlinedTextField(
                value = text,
                onValueChange = { text = it.take(500) },
                placeholder = { Text("说点什么") },
                singleLine = true,
                modifier = Modifier
                    .weight(1f)
                    .height(if (compact) 50.dp else 56.dp),
                colors = if (overlay) {
                    OutlinedTextFieldDefaults.colors(
                        focusedTextColor = Color.White,
                        unfocusedTextColor = Color.White,
                        focusedContainerColor = Color.Black.copy(alpha = 0.42f),
                        unfocusedContainerColor = Color.Black.copy(alpha = 0.42f),
                        focusedBorderColor = Color.White.copy(alpha = 0.55f),
                        unfocusedBorderColor = Color.White.copy(alpha = 0.35f),
                        focusedPlaceholderColor = Color.White.copy(alpha = 0.72f),
                        unfocusedPlaceholderColor = Color.White.copy(alpha = 0.72f),
                        cursorColor = Color.White,
                    )
                } else {
                    OutlinedTextFieldDefaults.colors()
                },
            )
            Spacer(Modifier.width(8.dp))
            Button(
                onClick = {
                    WatchRoomManager.sendChat("text", text)
                    text = ""
                },
                enabled = text.isNotBlank(),
                modifier = Modifier.height(if (compact) 42.dp else 48.dp),
            ) { Text("发送", maxLines = 1, softWrap = false) }
        }
        Spacer(Modifier.height(if (compact) 6.dp else 8.dp))
        if (compact) {
            // [59v6] 横屏把表情和按住说话并一行，省出的高度全给聊天记录。
            Row(verticalAlignment = Alignment.CenterVertically) {
                listOf("😀", "😂", "👍", "❤️", "🍿").forEach { emoji ->
                    TextButton(
                        onClick = { WatchRoomManager.sendChat("emoji", emoji) },
                        modifier = Modifier.size(38.dp),
                        contentPadding = androidx.compose.foundation.layout.PaddingValues(0.dp),
                    ) {
                        Text(emoji, style = MaterialTheme.typography.titleMedium)
                    }
                }
                Spacer(Modifier.width(6.dp))
                WatchVoiceHoldButton(
                    recording = recording,
                    recordSeconds = recordSeconds,
                    modifier = Modifier
                        .weight(1f)
                        .height(40.dp),
                    overlay = overlay,
                    onStart = { startRecording() },
                    onStop = { stopRecording() },
                )
            }
        } else {
            WatchVoiceHoldButton(
                recording = recording,
                recordSeconds = recordSeconds,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(46.dp),
                overlay = overlay,
                onStart = { startRecording() },
                onStop = { stopRecording() },
            )
        }
        if (voiceStatus.isNotEmpty()) {
            Spacer(Modifier.height(5.dp))
            Text(
                text = voiceStatus,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.error,
                modifier = Modifier.fillMaxWidth(),
            )
        }
    }
}

@Composable
private fun WatchVoiceHoldButton(
    recording: Boolean,
    recordSeconds: Int,
    modifier: Modifier = Modifier,
    overlay: Boolean = false,
    onStart: () -> Unit,
    onStop: () -> Unit,
) {
    Surface(
        color = when {
            recording -> MaterialTheme.colorScheme.errorContainer
            overlay -> Color.Black.copy(alpha = 0.42f)
            else -> MaterialTheme.colorScheme.surfaceContainerHigh
        },
        contentColor = when {
            recording -> MaterialTheme.colorScheme.onErrorContainer
            overlay -> Color.White
            else -> MaterialTheme.colorScheme.onSurface
        },
        shape = MaterialTheme.shapes.large,
        modifier = modifier.pointerInput(Unit) {
            awaitPointerEventScope {
                while (true) {
                    val down = awaitPointerEvent().changes
                        .firstOrNull { it.changedToDown() } ?: continue
                    down.consume()
                    onStart()
                    while (true) {
                        val event = awaitPointerEvent()
                        val change = event.changes
                            .firstOrNull { it.id == down.id } ?: break
                        change.consume()
                        if (!change.pressed) break
                    }
                    onStop()
                }
            }
        },
    ) {
        Box(contentAlignment = Alignment.Center) {
            Text(
                text = if (recording) {
                    "松开发送 · ${recordSeconds}秒"
                } else {
                    "按住说话"
                },
                style = MaterialTheme.typography.labelLarge,
                fontWeight = FontWeight.SemiBold,
                maxLines = 1,
                softWrap = false,
            )
        }
    }
}

@Composable
fun WatchRoomBar(
    modifier: Modifier = Modifier,
    showRoomCode: Boolean = true,
    enterPlaybackOnClick: Boolean = false, // [59v26] 首页小条播放中点进播放
    onClick: () -> Unit,
) {
    val context = LocalContext.current
    val state by WatchRoomManager.state.collectAsState()
    LaunchedEffect(Unit) { WatchRoomManager.ensureInit(context) }
    if (!state.inRoom) return
    val canEnterPlayback = enterPlaybackOnClick && !state.isOwner && state.playback?.playing == true // [59v26]
    Surface(
        color = Color.Black.copy(alpha = 0.38f),
        contentColor = Color.White,
        shape = RoundedCornerShape(13.dp),
        shadowElevation = 0.dp,
        modifier = modifier.clickable { if (canEnterPlayback) WatchRoomManager.enterPlayback() else onClick() }, // [59v26]
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 9.dp, vertical = 3.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                painter = painterResource(R.drawable.ic_watch_room),
                contentDescription = null,
                tint = Color.White,
                modifier = Modifier.size(14.dp),
            )
            Spacer(Modifier.width(6.dp))
            Text(
                text = (if (showRoomCode) "一起看 ${state.roomCode} · ${state.onlineCount}/${state.capacity}人" else "一起看 · ${state.onlineCount}/${state.capacity}人") + if (canEnterPlayback) " · 进入播放" else "", // [59v22][59v26] 半屏剧名行不显示房间号；播放中首页小条点进播放
                style = MaterialTheme.typography.labelMedium,
                maxLines = 1,
            )
            if (state.unread > 0) {
                Spacer(Modifier.width(8.dp))
                Surface(
                    color = MaterialTheme.colorScheme.primary,
                    contentColor = MaterialTheme.colorScheme.onPrimary,
                    shape = CircleShape,
                ) {
                    Text(
                        text = state.unread.coerceAtMost(99).toString(),
                        style = MaterialTheme.typography.labelSmall,
                        modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp),
                    )
                }
            }
        }
    }
}

EOF59

cat > avbox/app/src/main/res/drawable/ic_watch_room.xml <<'EOF59'
<?xml version="1.0" encoding="utf-8"?>
<!-- [59v1] 一起看：双人 + 播放三角，tint 由调用方主题色决定 -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FF000000"
        android:pathData="M8,5a3,3 0,1 1,0 6a3,3 0,1 1,0 -6zM16,5a3,3 0,1 1,0 6a3,3 0,1 1,0 -6zM2.5,20v-1.2c0,-2.4 2.5,-4.3 5.5,-4.3c1.1,0 2.1,0.3 3,0.8c-0.6,0.8 -1,1.8 -1,2.9V20zM13.5,14.5c0.9,-0.5 1.9,-0.8 3,-0.8c3,0 5.5,1.9 5.5,4.3V20h-7.5v-1.8c0,-1.1 -0.4,-2.1 -1,-2.9zM10.8,15.2v4.6l4,-2.3z" />
</vector>
EOF59

cat > avbox/app/src/main/res/drawable/ic_watch_chat.xml <<'EOF59'
<?xml version="1.0" encoding="utf-8"?>
<!-- [59v1][59v11] 一起看聊天输入图标 -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#FFFFFFFF"
        android:strokeWidth="1.8"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M4,5.5C4,4.12 5.12,3 6.5,3h11C18.88,3 20,4.12 20,5.5v8c0,1.38 -1.12,2.5 -2.5,2.5H9l-5,4z" />
    <path
        android:fillColor="#FFFFFFFF"
        android:pathData="M7.6,9.2a1.15,1.15 0,1 1,0 2.3a1.15,1.15 0,1 1,0 -2.3zM12,9.2a1.15,1.15 0,1 1,0 2.3a1.15,1.15 0,1 1,0 -2.3zM16.4,9.2a1.15,1.15 0,1 1,0 2.3a1.15,1.15 0,1 1,0 -2.3z" />
</vector>
EOF59

cat > avbox/app/src/main/res/drawable/ic_watch_emoji.xml <<'EOF59'
<?xml version="1.0" encoding="utf-8"?>
<!-- [59v1][59v11] 一起看表情按钮图标 -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#FFFFFFFF"
        android:strokeWidth="1.8"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M12,3a9,9 0,1 0,0 18a9,9 0,1 0,0 -18zM8,14c1,1.4 2.4,2.1 4,2.1s3,-0.7 4,-2.1" />
    <path
        android:fillColor="#FFFFFFFF"
        android:pathData="M8.5,8.8a1.15,1.15 0,1 1,0 2.3a1.15,1.15 0,1 1,0 -2.3zM15.5,8.8a1.15,1.15 0,1 1,0 2.3a1.15,1.15 0,1 1,0 -2.3z" />
</vector>
EOF59

cat > avbox/app/src/main/res/drawable/ic_watch_mic.xml <<'EOF59'
<?xml version="1.0" encoding="utf-8"?>
<!-- [59v1][59v11] 一起看按住说话麦克风图标 -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#FFFFFFFF"
        android:strokeWidth="1.8"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M12,3a3,3 0,0 1,3 3v5a3,3 0,0 1,-6 0V6a3,3 0,0 1,3 -3zM5.5,11a6.5,6.5 0,0 0,13 0M12,17.5V21M8.5,21h7" />
</vector>
EOF59

cat > avbox/app/src/main/res/drawable/ic_watch_collapse.xml <<'EOF59'
<?xml version="1.0" encoding="utf-8"?>
<!-- [59v1][59v11] 一起看收起聊天区域图标 -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#FFFFFFFF"
        android:strokeWidth="1.9"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M10,7l-4,5l4,5M13,8h6M13,12h6M13,16h6" />
</vector>
EOF59

cat > avbox/app/src/main/res/drawable/ic_watch_speaker.xml <<'EOF59'
<?xml version="1.0" encoding="utf-8"?>
<!-- [59v1][59v11] 一起看系统消息喇叭图标 -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFFFF"
        android:pathData="M4,10v4h3l5,4V6L7,10z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#FFFFFFFF"
        android:strokeWidth="1.8"
        android:strokeLineCap="round"
        android:pathData="M15,9a4,4 0,0 1,0 6M17.5,6.5a8,8 0,0 1,0 11" />
</vector>
EOF59

cat > avbox/app/src/main/res/drawable/ic_watch_keyboard.xml <<'EOF59'
<?xml version="1.0" encoding="utf-8"?>
<!-- [59v1][59v11] 一起看切换文字输入键盘图标 -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#FFFFFFFF"
        android:strokeWidth="1.8"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M3,6.5C3,5.12 4.12,4 5.5,4h13C19.88,4 21,5.12 21,6.5v11c0,1.38 -1.12,2.5 -2.5,2.5h-13C4.12,20 3,18.88 3,17.5zM7,17h10" />
    <path
        android:fillColor="#FFFFFFFF"
        android:pathData="M6.2,7.2a1,1 0,1 1,0 2a1,1 0,1 1,0 -2zM10.2,7.2a1,1 0,1 1,0 2a1,1 0,1 1,0 -2zM14.2,7.2a1,1 0,1 1,0 2a1,1 0,1 1,0 -2zM18.2,7.2a1,1 0,1 1,0 2a1,1 0,1 1,0 -2zM6.2,11.2a1,1 0,1 1,0 2a1,1 0,1 1,0 -2zM10.2,11.2a1,1 0,1 1,0 2a1,1 0,1 1,0 -2zM14.2,11.2a1,1 0,1 1,0 2a1,1 0,1 1,0 -2zM18.2,11.2a1,1 0,1 1,0 2a1,1 0,1 1,0 -2z" />
</vector>
EOF59

for f in   avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt   avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt   avbox/app/src/main/res/drawable/ic_watch_room.xml   avbox/app/src/main/res/drawable/ic_watch_chat.xml   avbox/app/src/main/res/drawable/ic_watch_emoji.xml   avbox/app/src/main/res/drawable/ic_watch_mic.xml   avbox/app/src/main/res/drawable/ic_watch_collapse.xml   avbox/app/src/main/res/drawable/ic_watch_speaker.xml   avbox/app/src/main/res/drawable/ic_watch_keyboard.xml
do
  if [ ! -s "$f" ] || ! grep -q '\[59v1\]' "$f"; then
    echo "[59v1] ERROR 新文件写入后校验失败 $f" >&2
    exit 1
  fi
done

echo "[59v1] 观影室补丁完成"

# [59v23] 成员同名回落补丁（在 v1 目标校验之上）
python3 - <<'PYEOF23'
import pathlib, sys
def die23(m): print("[59v23] ERROR " + m); sys.exit(1)
P23 = "avbox/app/src/main/java/com/github/avbox/osc/ui/DetailViewModel.kt"
f23 = pathlib.Path(P23)
if not f23.exists(): die23("缺失文件 " + P23)
s23 = f23.read_text(encoding="utf-8")
if "[59v23]" not in s23:
    pairs23 = [('        val sourceKey: String,\n        val vodId: String,\n        val lineFlag: String,', '        val sourceKey: String,\n        val vodId: String,\n        val title: String,\n        val lineFlag: String,'), ('    private var pendingWatchRoom: PendingWatchRoom? = null // [59v1]', '    private var pendingWatchRoom: PendingWatchRoom? = null // [59v1]\n    private var watchFallbackTried = false // [59v23] 同名回落只试一轮，候选逐个试\n    private var watchFallbackActive = false // [59v23]'), ('            PendingWatchRoom(\n                sourceKey = bundle.getString("sourceKey", "").orEmpty(),\n                vodId = bundle.getString("id", "").orEmpty(),', '            PendingWatchRoom(\n                sourceKey = bundle.getString("sourceKey", "").orEmpty(),\n                vodId = bundle.getString("id", "").orEmpty(),\n                title = bundle.getString("title", "").orEmpty(),'), ('        pendingWatchRoom = PendingWatchRoom(\n            sourceKey = bundle.getString("sourceKey", "").orEmpty(),\n            vodId = bundle.getString("id", "").orEmpty(),', '        pendingWatchRoom = PendingWatchRoom(\n            sourceKey = bundle.getString("sourceKey", "").orEmpty(),\n            vodId = bundle.getString("id", "").orEmpty(),\n            title = bundle.getString("title", "").orEmpty(),'), ('    private fun enterEmpty(msg: String? = null) {\n        if (pendingWatchRoom != null) { // [59v1]\n            pendingWatchRoom = null\n            WatchRoomManager.reportSyncError("找不到房主同一源或同一剧，已停在大厅可重试")\n        }', '    private fun enterEmpty(msg: String? = null) {\n        val pending = pendingWatchRoom\n        if (pending != null) { // [59v1][59v23] 先同名回落，候选全用不了才报错停大厅\n            if (tryNextWatchCandidate()) return\n            if (startWatchFallback(pending)) return\n            pendingWatchRoom = null\n            WatchRoomManager.reportSyncError("成员源里找不到能播的同名剧集，已停在大厅可重试")\n        }'), ('    private fun startSourceSearch() {\n        if (pendingWatchRoom != null) return // [59v1] 成员必须同源，不自动换源\n', '    private fun startSourceSearch() {\n'), ('    private fun startFallbackIfNeeded(auto: Boolean, fromLinesExhausted: Boolean = false): Boolean {\n        if (pendingWatchRoom != null) return false // [59v1]\n        val currentSource = ApiConfig.get().getSource(sourceKey)\n        if (currentSource != null && !currentSource.isChangeable()) return false', '    private fun startFallbackIfNeeded(auto: Boolean, fromLinesExhausted: Boolean = false): Boolean {\n        val currentSource = ApiConfig.get().getSource(sourceKey)\n        if (pendingWatchRoom == null && currentSource != null && !currentSource.isChangeable()) return false // [59v23] 观影室回落不受换源限制'), ('        fallbackKeepCurrentDetail = fromLinesExhausted && vodInfo != null && !vodInfo?.seriesMap.isNullOrEmpty()\n        captureFallbackEpisode()', '        fallbackKeepCurrentDetail = fromLinesExhausted && vodInfo != null && !vodInfo?.seriesMap.isNullOrEmpty()\n        captureFallbackEpisode()\n        pendingWatchRoom?.let { pending -> // [59v23] 候选详情按房主集名/集号定位\n            if (fallbackEpisode == null) {\n                fallbackEpisode = VodInfo.VodSeries(name = pending.episodeName.ifEmpty { null })\n                fallbackEpisodeIndex = pending.episodeIndex\n            }\n        }')]
    for old23, new23 in pairs23:
        n23 = s23.count(old23)
        if n23 != 1: die23("锚点异常（期望 1，实际 " + str(n23) + "）: " + old23[:80])
        s23 = s23.replace(old23, new23, 1)
    a23 = s23.index("    private fun applyPendingWatchRoomSelection()")
    b23 = s23.index("    private fun applyTarget(", a23)
    s23 = s23[:a23] + '    private fun applyPendingWatchRoomSelection() { // [59v1]\n        val pending = pendingWatchRoom ?: return\n        val info = vodInfo ?: return\n        val actualSource = sourceKey.ifEmpty { info.sourceKey.orEmpty() }\n        val sameSource = actualSource == pending.sourceKey && vodId == pending.vodId\n        // [59v23] 同名回落候选：剧名一致就接受，在候选线路里找同一集。\n        val sameTitle = pending.title.isNotEmpty() && info.name?.trim() == pending.title.trim()\n        if (!sameSource && !sameTitle) {\n            if (tryNextWatchCandidate()) return\n            if (startWatchFallback(pending)) return\n            pendingWatchRoom = null\n            WatchRoomManager.reportSyncError("找不到房主同一源或同一剧，已停在大厅可重试")\n            return\n        }\n        val flags = buildList {\n            if (pending.lineFlag.isNotEmpty()) add(pending.lineFlag)\n            addAll(info.seriesMap?.keys.orEmpty())\n        }.distinct()\n        var chosenFlag: String? = null\n        var chosenIndex = -1\n        for (flag in flags) {\n            val list = info.seriesMap?.get(flag) ?: continue\n            if (list.isEmpty()) continue\n            val byName = if (pending.episodeName.isNotEmpty()) {\n                list.indexOfFirst { it.name == pending.episodeName }\n            } else {\n                -1\n            }\n            if (byName >= 0) {\n                chosenFlag = flag\n                chosenIndex = byName\n                break\n            }\n            if (chosenFlag == null && pending.episodeIndex in list.indices) {\n                chosenFlag = flag\n                chosenIndex = pending.episodeIndex\n            }\n        }\n        if (chosenFlag == null || chosenIndex < 0) {\n            if (!sameSource && tryNextWatchCandidate()) return\n            if (!sameSource && startWatchFallback(pending)) return\n            pendingWatchRoom = null\n            WatchRoomManager.reportSyncError("找不到房主同一集：" + pending.episodeName + "，已停在大厅可重试")\n            return\n        }\n        pendingWatchRoom = null\n        WatchRoomManager.clearSyncError()\n        commitVodInfo(info.copy(playFlag = chosenFlag, playIndex = chosenIndex))\n        applyPlaybackEntry(DetailPlaybackEntry.Episode)\n        WatchRoomManager.applyRemoteSoon()\n    }\n\n    // [59v23] 源对不上时在成员自己的源里搜同名，候选逐个试，用不了自动换下一条。\n    private fun startWatchFallback(pending: PendingWatchRoom): Boolean {\n        if (watchFallbackTried) return false\n        if (pending.title.isBlank()) return false\n        watchFallbackTried = true\n        watchFallbackActive = true\n        searchTitle = pending.title.trim()\n        startSourceSearch()\n        return startFallbackIfNeeded(auto = true)\n    }\n\n    // [59v23] 当前候选详情用不了（无同一集/空详情）时换下一条候选，搜索中先等结果。\n    private fun tryNextWatchCandidate(): Boolean {\n        if (!watchFallbackActive) return false\n        val hasCandidate = synchronized(fallbackCandidates) { fallbackCandidates.isNotEmpty() }\n        if (!hasCandidate && !_sourcesSearching.value) return false\n        fallbackActive = true\n        fallbackAutoSwitch = true\n        loadNextFallbackCandidate()\n        return true\n    }\n\n' + s23[b23:]
    f23.write_text(s23, encoding="utf-8")
for k23 in ["[59v23]", "startWatchFallback", "tryNextWatchCandidate"]:
    if k23 not in s23: die23("写入后缺 " + k23)
print("[59v23] OK")
PYEOF23

# [59v26] 首页小条播放中点进播放（MainScreen 已有 [59v1] 时 v1 块会跳过，故单独补丁）
python3 - <<'PYEOF26'
import pathlib, sys
def die26(m): print("[59v26] ERROR " + m); sys.exit(1)
P26 = "avbox/app/src/main/java/com/github/avbox/osc/ui/page/MainScreen.kt"
f26 = pathlib.Path(P26)
if not f26.exists(): die26("缺失文件 " + P26)
s26 = f26.read_text(encoding="utf-8")
if "[59v26]" not in s26:
    old26 = "                onClick = { WatchRoomActivity.start(context) },\n            )\n            SheetHost(sheetHost)"
    new26 = "                enterPlaybackOnClick = true, // [59v26] 播放中小条点进播放\n                onClick = { WatchRoomActivity.start(context) },\n            )\n            SheetHost(sheetHost)"
    n26 = s26.count(old26)
    if n26 != 1: die26("MainScreen 小条锚点异常（期望 1，实际 " + str(n26) + "）")
    s26 = s26.replace(old26, new26, 1)
    f26.write_text(s26, encoding="utf-8")
for rel26, token26 in [
    ("avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt", "fun enterPlayback()"),
    ("avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt", "FLAG_ACTIVITY_CLEAR_TOP"),
    ("avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt", "进入播放"),
    (P26, "enterPlaybackOnClick = true"),
]:
    t26 = pathlib.Path(rel26).read_text(encoding="utf-8")
    if token26 not in t26 or "[59v26]" not in t26: die26("写入后缺 " + token26 + " in " + rel26)
print("[59v26] OK")
PYEOF26

# [59v27] 一起看播放中半屏下方换观影室面板（DetailContent/DetailScreen 已有 [59v1] 时 v1 块会跳过，故单独补丁）
python3 - <<'PYEOF27'
import pathlib, sys
def die27(m): print("[59v27] ERROR " + m); sys.exit(1)
def patch27(rel, pairs):
    f = pathlib.Path(rel)
    if not f.exists(): die27("缺失文件 " + rel)
    t = f.read_text(encoding="utf-8")
    if "[59v27]" not in t:
        for old, new in pairs:
            n = t.count(old)
            if n != 1: die27(rel + " 锚点异常（期望 1，实际 " + str(n) + "）: " + old[:80])
            t = t.replace(old, new, 1)
        f.write_text(t, encoding="utf-8")
    return t
content27 = patch27(
    "avbox/app/src/main/java/com/github/avbox/osc/ui/DetailContent.kt",
    [
        (
            "    val heroRollPaused by vm.fullScreen.collectAsState()\n",
            "    val heroRollPaused by vm.fullScreen.collectAsState()\n"
            "    val watchRoomState by WatchRoomManager.state.collectAsState() // [59v27]\n",
        ),
        (
            "    LazyColumn(\n        state = listState,\n",
            "    if (halfScreen && watchRoomState.inRoom && watchRoomState.playback != null) { // [59v27] 一起看播放中半屏：下方换观影室面板，不显示选集/线路/换源/演员\n"
            "        Column(\n"
            "            modifier = Modifier\n"
            "                .fillMaxSize()\n"
            "                .padding(top = halfPlayerHeight + 12.dp, start = 12.dp, end = 12.dp, bottom = 12.dp),\n"
            "        ) {\n"
            "            WatchRoomHalfPanel(\n"
            "                state = watchRoomState,\n"
            "                modifier = Modifier.fillMaxSize(),\n"
            "            )\n"
            "        }\n"
            "        return\n"
            "    }\n"
            "\n"
            "    LazyColumn(\n"
            "        state = listState,\n",
        ),
    ],
)
screen27 = patch27(
    "avbox/app/src/main/java/com/github/avbox/osc/ui/DetailScreen.kt",
    [
        (
            "            if (watchRoomState.inRoom && roomPanelOpen) { // [59v1]\n",
            "            if (watchRoomState.inRoom && roomPanelOpen && !(halfActive && watchRoomState.playback != null)) { // [59v1][59v27] 半屏播放中下方已是观影室面板，不再叠抽屉\n",
        ),
    ],
)
ui27 = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt").read_text(encoding="utf-8")
for name27, text27, token27 in [
    ("DetailContent", content27, "WatchRoomHalfPanel("),
    ("DetailScreen", screen27, "[59v27]"),
    ("WatchRoomUi", ui27, "fun WatchRoomHalfPanel("),
]:
    if token27 not in text27 or "[59v27]" not in text27: die27("写入后缺 " + token27 + " in " + name27)
print("[59v27] OK")
PYEOF27

# [59v28] 半屏观影室整体排版：房间信息卡/成员头像排/聊天卡/退出，贴满视频下方无详情残留。
# [59v29] 同步收敛：seek 阈值 1800ms、平滑追赶按偏差比例放大、缓冲中不 seek、本地纠偏 1 秒一次。
python3 - <<'PYEOF28'
import pathlib, sys
def die28(m): print("[59v28] ERROR " + m); sys.exit(1)
P28 = "avbox/app/src/main/java/com/github/avbox/osc/ui/DetailContent.kt"
f28 = pathlib.Path(P28)
if not f28.exists(): die28("缺失文件 " + P28)
s28 = f28.read_text(encoding="utf-8")
if "[59v28]" not in s28:
    old28 = "                .padding(top = halfPlayerHeight + 12.dp, start = 12.dp, end = 12.dp, bottom = 12.dp),\n"
    new28 = "                .padding(top = halfPlayerHeight), // [59v28] 观影室贴满视频下方，内边距在面板里\n"
    n28 = s28.count(old28)
    if n28 != 1: die28("DetailContent 半屏边距锚点异常（期望 1，实际 " + str(n28) + "）")
    s28 = s28.replace(old28, new28, 1)
    f28.write_text(s28, encoding="utf-8")
ui28 = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt").read_text(encoding="utf-8")
for token28 in ["fun WatchRoomHalfPanel(", "horizontalScroll", "[59v28]"]:
    if token28 not in ui28: die28("WatchRoomUi 写入后缺 " + token28)
if "[59v28]" not in s28: die28("DetailContent 写入后缺 [59v28]")
print("[59v28] OK")
PYEOF28

# [59v30] 分钟级偏差修复断言：生成文件必须含三处修复，缺一处大声失败。
python3 - <<'PYEOF30'
import pathlib, sys
def die30(m): print("[59v30] ERROR " + m); sys.exit(1)
P30 = "avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
f30 = pathlib.Path(P30)
if not f30.exists(): die30("缺失文件 " + P30)
s30 = f30.read_text(encoding="utf-8")
for token30 in ["[59v30]", "buffering && abs(diff) <= 6000L", "authoritative.positionMs > 5000L"]:
    if token30 not in s30: die30("WatchRoomManager 写入后缺 " + token30)
if "return local.lineFlag == playback.lineFlag" in s30:
    die30("sameIdentity 仍要求 lineFlag 全等，成员换线路永不纠偏")
print("[59v30] OK")
PYEOF30

# [59v31] 全场景同步审计修复：导航失败有限重试、同名回落每集重置、
# 房主换线/换源发布新身份、快照防旧覆盖、成员准备中限频 seek、暂停片头也拉成员。
python3 - <<'PYEOF31'
import pathlib, sys
def die31(m): print("[59v31] ERROR " + m); sys.exit(1)
def patch31(rel, pairs):
    f = pathlib.Path(rel)
    if not f.exists(): die31("缺失文件 " + rel)
    t = f.read_text(encoding="utf-8")
    if "[59v31]" not in t:
        for old, new in pairs:
            n = t.count(old)
            if n != 1: die31(rel + " 锚点异常（期望 1，实际 " + str(n) + "）: " + old[:80])
            t = t.replace(old, new, 1)
        f.write_text(t, encoding="utf-8")
    if "[59v31]" not in t: die31("写入后缺 [59v31] in " + rel)
    return t

manager31 = patch31(
    "avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt",
    [
        (
            "    @Volatile private var lastNavigationIdentity: String = \"\"\n",
            "    @Volatile private var lastNavigationIdentity: String = \"\"\n"
            "    @Volatile private var navigationMatchedIdentity: String = \"\" // [59v31] 导航后本地真跟上过才算成功\n"
            "    @Volatile private var navigationAttempts: Int = 0 // [59v31] 导航失败有限重试，防详情加载失败后永不拉回\n"
            "    @Volatile private var lastNavigationAtMs: Long = 0L // [59v31]\n",
        ),
        (
            "    fun retrySync() {\n"
            "        val playback = _state.value.playback ?: return\n"
            "        _state.update { it.copy(syncError = null) }\n"
            "        lastNavigationIdentity = \"\"\n",
            "    fun retrySync() {\n"
            "        val playback = _state.value.playback ?: return\n"
            "        _state.update { it.copy(syncError = null) }\n"
            "        lastNavigationIdentity = \"\"\n"
            "        navigationMatchedIdentity = \"\" // [59v31]\n"
            "        navigationAttempts = 0 // [59v31]\n",
        ),
        (
            "    fun enterPlayback() {\n"
            "        val playback = _state.value.playback ?: return\n"
            "        _state.update { it.copy(syncError = null) }\n"
            "        lastNavigationIdentity = \"\"\n",
            "    fun enterPlayback() {\n"
            "        val playback = _state.value.playback ?: return\n"
            "        _state.update { it.copy(syncError = null) }\n"
            "        lastNavigationIdentity = \"\"\n"
            "        navigationMatchedIdentity = \"\" // [59v31]\n"
            "        navigationAttempts = 0 // [59v31]\n",
        ),
        (
            "            \"playback.updated\" -> {\n"
            "                val playback = parsePlayback(json.optJSONObject(\"playback\"), serverTime) ?: return\n"
            "                acceptPlayback(playback)\n"
            "            }\n",
            "            \"playback.updated\" -> {\n"
            "                val playback = parsePlayback(json.optJSONObject(\"playback\"), serverTime)\n"
            "                if (playback == null) { // [59v31] 房主清空播放，成员不能继续跟旧剧\n"
            "                    val clearSeq = json.optLong(\"seq\", 0L)\n"
            "                    if (clearSeq >= lastSeq) {\n"
            "                        lastSeq = clearSeq\n"
            "                        lastNavigationIdentity = \"\"\n"
            "                        _state.update { it.copy(playback = null) }\n"
            "                    }\n"
            "                } else {\n"
            "                    acceptPlayback(playback)\n"
            "                }\n"
            "            }\n",
        ),
        (
            "        if (playback != null && playback.seq >= lastSeq) lastSeq = playback.seq\n",
            "        // [59v31] 快照可能与更新的 playback.updated 乱序到达，旧快照不能覆盖新进度。\n"
            "        val acceptSnapshotPlayback = json.optLong(\"seq\", 0L) >= lastSeq\n"
            "        if (acceptSnapshotPlayback && playback != null && playback.seq >= lastSeq) {\n"
            "            lastSeq = playback.seq\n"
            "        }\n",
        ),
        (
            "                playback = playback ?: current.playback,\n",
            "                playback = if (acceptSnapshotPlayback) playback else current.playback, // [59v31]\n",
        ),
        (
            "        if (playback != null && !_state.value.isOwner) {\n"
            "            navigateOrCorrect(playback, force = false)\n"
            "        }\n"
            "    }\n"
            "\n"
            "    private fun applyRoomAndMembers(json: JSONObject) {\n",
            "        if (acceptSnapshotPlayback && playback != null && !_state.value.isOwner) { // [59v31]\n"
            "            navigateOrCorrect(playback, force = false)\n"
            "        }\n"
            "    }\n"
            "\n"
            "    private fun applyRoomAndMembers(json: JSONObject) {\n",
        ),
        (
            "        if (!force && local != null && sameIdentity(local, playback)) {\n"
            "            clearSyncError()\n"
            "            correctMemberPlayback(playback)\n"
            "            return\n"
            "        }\n"
            "        if (!force && !playback.playing && playback.positionMs <= 1000L) return\n"
            "        if (!force && lastNavigationIdentity == playback.identityKey) {\n"
            "            // [59v30] 已导航过同一集不再重复跳页，但纠偏不能停，否则差几分钟没人拉回。\n"
            "            correctMemberPlayback(playback)\n"
            "            return\n"
            "        }\n"
            "        val context = AppContextHolder.context() ?: return\n"
            "        lastNavigationIdentity = playback.identityKey\n",
            "        if (!force && local != null && sameIdentity(local, playback)) {\n"
            "            navigationMatchedIdentity = playback.identityKey // [59v31]\n"
            "            clearSyncError()\n"
            "            correctMemberPlayback(playback)\n"
            "            return\n"
            "        }\n"
            "        // [59v31] 房主暂停在片头也要把成员拉到同一集，不能成员自己播别的。\n"
            "        if (!force && lastNavigationIdentity == playback.identityKey) {\n"
            "            // [59v30] 已导航过同一集不再重复跳页，但纠偏不能停，否则差几分钟没人拉回。\n"
            "            // [59v31] 导航后本地从没跟上（详情加载/回落失败）则隔 15 秒重试，最多 3 次；\n"
            "            // 已跟上后成员退回大厅浏览不强拉，靠进入播放入口回来。\n"
            "            val canRetry = navigationMatchedIdentity != playback.identityKey &&\n"
            "                navigationAttempts < 3 &&\n"
            "                System.currentTimeMillis() - lastNavigationAtMs > 15_000L\n"
            "            if (!canRetry) {\n"
            "                correctMemberPlayback(playback)\n"
            "                return\n"
            "            }\n"
            "        }\n"
            "        val context = AppContextHolder.context() ?: return\n"
            "        if (lastNavigationIdentity != playback.identityKey) navigationAttempts = 0 // [59v31]\n"
            "        navigationAttempts += 1 // [59v31]\n"
            "        lastNavigationAtMs = System.currentTimeMillis() // [59v31]\n"
            "        navigationMatchedIdentity = \"\" // [59v31]\n"
            "        lastNavigationIdentity = playback.identityKey\n",
        ),
        (
            "        val buffering = player.playState == PlayState.BUFFERING\n"
            "        if (!playback.playing) {\n",
            "        val buffering = player.playState == PlayState.BUFFERING\n"
            "        // [59v31] 成员准备中位置读到 0 时限频 seek，免得每秒跳一次把缓冲打断。\n"
            "        if (player.currentPosition <= 0L && player.duration <= 0L && abs(diff) > 6000L) {\n"
            "            if (System.currentTimeMillis() - lastSeekAtMs > 4000L) {\n"
            "                lastSeekAtMs = System.currentTimeMillis()\n"
            "                player.seekTo(target)\n"
            "            }\n"
            "            player.setSpeed(playback.speed.toFloat())\n"
            "            return\n"
            "        }\n"
            "        if (!playback.playing) {\n",
        ),
        (
            "                    current.playback?.let { correctMemberPlayback(it) }\n",
            "                    // [59v31] 周期走 navigateOrCorrect：漏收更新/导航失败也能补拉，已跟上不强拉。\n"
            "                    current.playback?.let { navigateOrCorrect(it, force = false) }\n",
        ),
        (
            "        // [59v30] 房主切集/重连准备中 currentPosition/duration 读到 0 时不上报，\n",
            "        // [59v31] 房主换线路/换源后身份变了要发布新身份，只 sync 位置成员还停在旧线路。\n"
            "        val exactIdentity = local.sourceKey == authoritative.sourceKey &&\n"
            "            local.vodId == authoritative.vodId &&\n"
            "            local.lineFlag == authoritative.lineFlag &&\n"
            "            local.episodeIndex == authoritative.episodeIndex &&\n"
            "            local.episodeName == authoritative.episodeName\n"
            "        if (!exactIdentity && (forceIdentity || ownerPublishArmed)) {\n"
            "            publishOwnerPlayback(local, forceSet = true)\n"
            "            return\n"
            "        }\n"
            "        // [59v30] 房主切集/重连准备中 currentPosition/duration 读到 0 时不上报，\n",
        ),
    ],
)

detail31 = patch31(
    "avbox/app/src/main/java/com/github/avbox/osc/ui/DetailViewModel.kt",
    [
        (
            "        } else {\n"
            "            null\n"
            "        }\n"
            "        return DetailNavStack.Target(\n",
            "        } else {\n"
            "            null\n"
            "        }\n"
            "        if (pendingWatchRoom != null) { // [59v31] 新一集重新给同名回落机会\n"
            "            watchFallbackTried = false\n"
            "            watchFallbackActive = false\n"
            "        }\n"
            "        return DetailNavStack.Target(\n",
        ),
        (
            "            episodeName = bundle.getString(WatchRoomManager.EXTRA_WATCH_EPISODE_NAME, \"\").orEmpty(),\n"
            "        )\n"
            "        if (vodInfo != null) applyPendingWatchRoomSelection()\n",
            "            episodeName = bundle.getString(WatchRoomManager.EXTRA_WATCH_EPISODE_NAME, \"\").orEmpty(),\n"
            "        )\n"
            "        watchFallbackTried = false // [59v31] 切集/换剧后回落标志不能残留\n"
            "        watchFallbackActive = false // [59v31]\n"
            "        if (vodInfo != null) applyPendingWatchRoomSelection()\n",
        ),
        (
            "        if (chosenFlag == null || chosenIndex < 0) {\n"
            "            if (!sameSource && tryNextWatchCandidate()) return\n"
            "            if (!sameSource && startWatchFallback(pending)) return\n",
            "        if (chosenFlag == null || chosenIndex < 0) {\n"
            "            // [59v31] 同源详情缺这一集时也走同名回落，不能直接停大厅。\n"
            "            if (tryNextWatchCandidate()) return\n"
            "            if (startWatchFallback(pending)) return\n",
        ),
    ],
)

for token31 in ["navigationAttempts < 3", "acceptSnapshotPlayback", "exactIdentity"]:
    if token31 not in manager31: die31("WatchRoomManager 写入后缺 " + token31)
if "playback.positionMs <= 1000L) return" in manager31:
    die31("暂停片头不拉成员的旧逻辑仍在")
for token31 in ["watchFallbackTried = false", "同源详情缺这一集"]:
    if token31 not in detail31: die31("DetailViewModel 写入后缺 " + token31)
print("[59v31] OK")
PYEOF31

# [59v32] 大厅改版断言：光晕底/毛玻璃/胶囊输入/按钮并排必须在位，半屏输入不变。
python3 - <<'PYEOF32'
import pathlib, sys
def die32(m): print("[59v32] ERROR " + m); sys.exit(1)
P32 = "avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
f32 = pathlib.Path(P32)
if not f32.exists(): die32("缺失文件 " + P32)
s32 = f32.read_text(encoding="utf-8")
for token32 in ["[59v32]", "WatchLobbyBackdrop", "lobbyStyle = true", "capsule = lobbyStyle", "＋ 添加简介"]:
    if token32 not in s32: die32("写入后缺 " + token32)
if "WatchChatInput(compact = true, capsule = true)" not in s32: die32("半屏胶囊输入调用缺失")
print("[59v32] OK")
PYEOF32

# [59v33] 大厅对齐其他列表页断言：统一顶栏/圆角/按钮高在位，光晕调淡。
python3 - <<'PYEOF33'
import pathlib, sys
def die33(m): print("[59v33] ERROR " + m); sys.exit(1)
P33 = "avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
f33 = pathlib.Path(P33)
if not f33.exists(): die33("缺失文件 " + P33)
s33 = f33.read_text(encoding="utf-8")
for token33 in ["[59v33]", "AppTopBarScaffold(", "TopBarActionBox(R.drawable.ic_arrow_left", "headlineSmall", "RoundedCornerShape(16.dp)", "height(48.dp)"]:
    if token33 not in s33: die33("写入后缺 " + token33)
if "WatchChatInput(compact = true, capsule = true)" not in s33: die33("半屏输入调用被改动")
print("[59v33] OK")
PYEOF33

# [59v34] 入口页对齐其他列表页断言：统一顶栏/光晕/圆角/按钮高在位，功能文案保留。
python3 - <<'PYEOF34'
import pathlib, sys
def die34(m): print("[59v34] ERROR " + m); sys.exit(1)
P34 = "avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
f34 = pathlib.Path(P34)
if not f34.exists(): die34("缺失文件 " + P34)
s34 = f34.read_text(encoding="utf-8")
for token34 in ["[59v34]", "entryDark", "WatchLobbyBackdrop(dark = entryDark)", "创建并进入大厅", "6 位数字房间码", "现在没有公开房间"]:
    if token34 not in s34: die34("写入后缺 " + token34)
if s34.count("AppTopBarScaffold(") < 2: die34("入口页统一顶栏缺失")
if "headlineMedium" in s34: die34("入口页旧大标题仍在")
print("[59v34] OK")
PYEOF34

# [59v35] 大厅聊天让高断言：简介并排/单行/紧凑面板在位，半屏输入不变。
python3 - <<'PYEOF35'
import pathlib, sys
def die35(m): print("[59v35] ERROR " + m); sys.exit(1)
P35 = "avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
f35 = pathlib.Path(P35)
if not f35.exists(): die35("缺失文件 " + P35)
s35 = f35.read_text(encoding="utf-8")
for token35 in ["[59v35]", "简介与编辑按钮并排", "compact = lobbyStyle", "房主退出转给在线成员", "等待文案单行省略"]:
    if token35 not in s35: die35("写入后缺 " + token35)
if "displaySmall" in s35: die35("房间码旧大字号仍在")
if "WatchChatInput(compact = true, capsule = true)" not in s35: die35("半屏输入调用被改动")
print("[59v35] OK")
PYEOF35

# [59v36] 大厅胶囊输入收小断言：40dp 高在位，半屏输入不变。
python3 - <<'PYEOF36'
import pathlib, sys
def die36(m): print("[59v36] ERROR " + m); sys.exit(1)
P36 = "avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
f36 = pathlib.Path(P36)
if not f36.exists(): die36("缺失文件 " + P36)
s36 = f36.read_text(encoding="utf-8")
for token36 in ["[59v36]", "胶囊输入收小给消息区让高", ".height(40.dp)"]:
    if token36 not in s36: die36("写入后缺 " + token36)
if "WatchChatInput(compact = true, capsule = true)" not in s36: die36("半屏输入调用被改动")
print("[59v36] OK")
PYEOF36

# [59v37] 大厅消息收小断言：lobbyStyle 隔离在位，半屏输入不变。
python3 - <<'PYEOF37'
import pathlib, sys
def die37(m): print("[59v37] ERROR " + m); sys.exit(1)
P37 = "avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
f37 = pathlib.Path(P37)
if not f37.exists(): die37("缺失文件 " + P37)
s37 = f37.read_text(encoding="utf-8")
for token37 in ["[59v37]", "lobbyStyle = lobbyStyle", "大厅消息收小一档与输入框协调"]:
    if token37 not in s37: die37("写入后缺 " + token37)
if "WatchChatInput(compact = true, capsule = true)" not in s37: die37("半屏输入调用被改动")
print("[59v37] OK")
PYEOF37

# [59v38] 大厅键盘输入可见：manifest adjustResize 升级补丁 + 断言。
python3 - <<'PYEOF38'
import pathlib, sys
def die38(m): print("[59v38] ERROR " + m); sys.exit(1)
M38 = "avbox/app/src/main/AndroidManifest.xml"
fm38 = pathlib.Path(M38)
if not fm38.exists(): die38("缺失文件 " + M38)
m38 = fm38.read_text(encoding="utf-8")
old38 = '<activity android:name=".ui.WatchRoomActivity" android:exported="false" /> <!-- [59v1] -->'
new38 = '<activity android:name=".ui.WatchRoomActivity" android:exported="false" android:windowSoftInputMode="adjustResize" /> <!-- [59v1][59v38] -->'
if new38 not in m38:
    if m38.count(old38) != 1: die38("WatchRoomActivity manifest 锚点异常")
    m38 = m38.replace(old38, new38, 1)
    fm38.write_text(m38, encoding="utf-8")
if 'android:windowSoftInputMode="adjustResize"' not in fm38.read_text(encoding="utf-8"):
    die38("adjustResize 未写入 manifest")
P38 = "avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
f38 = pathlib.Path(P38)
if not f38.exists(): die38("缺失文件 " + P38)
s38 = f38.read_text(encoding="utf-8")
for token38 in ["[59v38]", "WindowInsets.isImeVisible", "if (!imeVisible)", "if (lobbyStyle) modifier else modifier.imePadding()"]:
    if token38 not in s38: die38("写入后缺 " + token38)
if "WatchChatInput(compact = true, capsule = true)" not in s38: die38("半屏输入调用被改动")
print("[59v38] OK")
PYEOF38

# [59v39] 半屏胶囊输入+键盘缩放断言：胶囊调用/ime 隐藏/去双重 imePadding 在位。
python3 - <<'PYEOF39'
import pathlib, sys
def die39(m): print("[59v39] ERROR " + m); sys.exit(1)
P39 = "avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
f39 = pathlib.Path(P39)
if not f39.exists(): die39("缺失文件 " + P39)
s39 = f39.read_text(encoding="utf-8")
for token39 in ["[59v39]", "WatchChatInput(compact = true, capsule = true)", "半屏消息字号同大厅协调", "键盘弹起隐藏房间卡与退出行"]:
    if token39 not in s39: die39("写入后缺 " + token39)
if "WatchChatInput(compact = true)" in s39: die39("半屏旧两行输入仍在")
print("[59v39] OK")
PYEOF39

# [59v40] 半屏键盘态断言：面板 imePadding 在位（edge-to-edge 须手动避键盘）、胶囊输入与 ime 隐藏保留。
python3 - <<'PYEOF40'
import pathlib, sys
def die40(m): print("[59v40] ERROR " + m); sys.exit(1)
P40 = "avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
f40 = pathlib.Path(P40)
if not f40.exists(): die40("缺失文件 " + P40)
s40 = f40.read_text(encoding="utf-8")
for token40 in ["[59v40]", ".imePadding() // [59v39][59v40]", "WatchChatInput(compact = true, capsule = true)", "键盘弹起隐藏房间卡与退出行"]:
    if token40 not in s40: die40("写入后缺 " + token40)
print("[59v40] OK")
PYEOF40

# [59v41] 一起看审计客户端整改：转房主清旧 token、私密房快照确认前不 POST 且持久化、
# 重连终端态停重连解锁、简介/可见性代次、成员集尾不抢跑且能拉回、暂停 seek 冷却、
# 房主清空停成员、准备中不发位置 0、同名回落验年份、创建/加入/公开列表代次、
# 聊天失败保留输入且半屏/横屏可见、未读多表面、抽屉单表面与唯一语音缓存名、
# 横屏变淡真禁用、录音/播放失败释放、聊天满 100 滚底、抽屉键盘外层 imePadding、
# Socket 只持 applicationContext、恢复失败不假重连。排版数值不动。
python3 - <<'PYEOF41'
import pathlib, re, sys

def die41(message):
    print("[59v41] ERROR " + message, file=sys.stderr)
    sys.exit(1)

# 每项: (标签, 旧锚点, 新文本, 期望出现次数)。锚点未命中或次数异常 exit 1。
PATCHES41 = {}

PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"] = [
    ("标记",
     "// resume/owner token 只存本机私有 SharedPreferences，绝不进日志/UI/邀请链接。",
     "// resume/owner token 只存本机私有 SharedPreferences，绝不进日志/UI/邀请链接。\n// [59v41] 审计客户端整改，排版不动。",
     1),
    ("状态字段",
     "    val panelRequested: Boolean = false,\n)",
     "    val panelRequested: Boolean = false,\n"
     "    val visibilityConfirmed: Boolean = false, // [59v41] 快照确认前不 POST 可见性\n"
     "    val chatError: String? = null, // [59v41] 聊天失败在各表面可见\n"
     "    val chatDraftRestore: String = \"\", // [59v41] 限流被拒的文字恢复到输入框\n"
     "    val chatDraftRestoreSeq: Long = 0L, // [59v41]\n)",
     1),
    ("年份 extra",
     "    const val EXTRA_WATCH_EPISODE_NAME = \"watchEpisodeName\"",
     "    const val EXTRA_WATCH_EPISODE_NAME = \"watchEpisodeName\"\n    const val EXTRA_WATCH_YEAR = \"watchYear\" // [59v41]",
     1),
    ("可见性持久化键",
     "    private const val KEY_IS_OWNER = \"is_owner\"",
     "    private const val KEY_IS_OWNER = \"is_owner\"\n"
     "    private const val KEY_IS_PUBLIC = \"is_public\" // [59v41]\n"
     "    private const val KEY_SHOW_TITLE = \"show_title\" // [59v41]\n"
     "    private const val KEY_DESCRIPTION = \"description\" // [59v41]",
     1),
    ("多表面与代次变量",
     "    @Volatile private var chatVisible = false",
     "    private val chatVisibleSurfaces = mutableSetOf<String>() // [59v41] 未读按表面集合，不用单布尔\n"
     "    @Volatile private var createJoinGeneration = 0 // [59v41]\n"
     "    @Volatile private var publicRoomsGeneration = 0 // [59v41]\n"
     "    @Volatile private var visibilityGeneration = 0 // [59v41]\n"
     "    @Volatile private var forbiddenJoinRetried = false // [59v41]\n"
     "    @Volatile private var lastChatSentAtMs = 0L // [59v41]\n"
     "    @Volatile private var lastSentChatText = \"\" // [59v41]\n"
     "    @Volatile private var preparingIdentity = \"\" // [59v41]\n"
     "    @Volatile private var preparingSinceMs = 0L // [59v41]",
     1),
    ("恢复读可见性",
     "                    isOwner = prefs.getBoolean(KEY_IS_OWNER, false),",
     "                    isOwner = prefs.getBoolean(KEY_IS_OWNER, false),\n"
     "                    isPublic = prefs.getBoolean(KEY_IS_PUBLIC, true), // [59v41] 私密房恢复不被默认公开覆盖\n"
     "                    showTitle = prefs.getBoolean(KEY_SHOW_TITLE, false), // [59v41]\n"
     "                    description = prefs.getString(KEY_DESCRIPTION, \"\").orEmpty(), // [59v41]\n"
     "                    visibilityConfirmed = false, // [59v41] 等快照确认",
     1),
    ("恢复不假重连",
     "        val current = _state.value\n"
     "        if (current.roomCode.isNotEmpty() && resumeToken.isNotEmpty() &&\n"
     "            socket == null && !current.connecting && !current.connected\n"
     "        ) {\n"
     "            connect(ctx, current.roomCode, joinPayload(resume = true))\n"
     "        }",
     "        val current = _state.value\n"
     "        // [59v41] connecting 残留但无 socket/无重连任务时是假重连，必须真连。\n"
     "        if (current.roomCode.isNotEmpty() && resumeToken.isNotEmpty() &&\n"
     "            socket == null && !current.connected && reconnectJob?.isActive != true\n"
     "        ) {\n"
     "            connect(ctx, current.roomCode, joinPayload(resume = true))\n"
     "        }",
     1),
    ("创建代次与 appContext",
     "    ) {\n"
     "        ensureInit(context)\n"
     "        val cleanNickname = nickname.trim().take(24)",
     "    ) {\n"
     "        val appContext = context.applicationContext // [59v41] 异步只持 applicationContext\n"
     "        ensureInit(appContext)\n"
     "        if (_state.value.connecting) return // [59v41] 防重复创建竞态\n"
     "        val generation = ++createJoinGeneration // [59v41]\n"
     "        forbiddenJoinRetried = false // [59v41]\n"
     "        val cleanNickname = nickname.trim().take(24)",
     1),
    ("创建昵称保存 appContext",
     "        saveNickname(context, cleanNickname)\n"
     "        _state.update { it.copy(connecting = true, error = null, syncError = null) }",
     "        saveNickname(appContext, cleanNickname) // [59v41]\n"
     "        _state.update { it.copy(connecting = true, error = null, syncError = null, chatError = null) }",
     1),
    ("创建结果代次",
     "            result.onSuccess { json ->\n"
     "                val code = json.optStringClean(\"roomCode\").uppercase()",
     "            result.onSuccess { json ->\n"
     "                if (generation != createJoinGeneration) return@onSuccess // [59v41] 旧创建结果不覆盖新操作\n"
     "                val code = json.optStringClean(\"roomCode\").uppercase()",
     1),
    ("创建状态未确认",
     "                        description = json.optStringClean(\"description\"),\n"
     "                        connected = false,",
     "                        description = json.optStringClean(\"description\"),\n"
     "                        visibilityConfirmed = false, // [59v41] 等快照确认再允许改可见性\n"
     "                        connected = false,",
     1),
    ("创建保存与连接 appContext",
     "                saveSession(context)\n"
     "                json.optJSONObject(\"snapshot\")?.let { applySnapshot(it) }\n"
     "                connect(context, code, joinPayload(resume = true))",
     "                saveSession(appContext) // [59v41]\n"
     "                json.optJSONObject(\"snapshot\")?.let { applySnapshot(it) }\n"
     "                connect(appContext, code, joinPayload(resume = true)) // [59v41]",
     1),
    ("创建失败代次",
     "            }.onFailure { error ->\n"
     "                _state.update {\n"
     "                    it.copy(connecting = false, error = error.message ?: \"创建房间失败\")\n"
     "                }\n"
     "            }",
     "            }.onFailure { error ->\n"
     "                if (generation != createJoinGeneration) return@onFailure // [59v41]\n"
     "                _state.update {\n"
     "                    it.copy(connecting = false, error = error.message ?: \"创建房间失败\")\n"
     "                }\n"
     "            }",
     1),
    ("加入代次与 appContext",
     "    fun joinRoom(context: Context, roomCode: String, nickname: String, password: String) {\n"
     "        ensureInit(context)",
     "    fun joinRoom(context: Context, roomCode: String, nickname: String, password: String) {\n"
     "        val appContext = context.applicationContext // [59v41]\n"
     "        ensureInit(appContext)\n"
     "        if (_state.value.connecting) return // [59v41] 防重复加入竞态\n"
     "        ++createJoinGeneration // [59v41] 加入使未完成的创建结果失效\n"
     "        forbiddenJoinRetried = false // [59v41]",
     1),
    ("加入昵称保存 appContext",
     "        usableServer() ?: return\n"
     "        saveNickname(context, cleanNickname)",
     "        usableServer() ?: return\n"
     "        saveNickname(appContext, cleanNickname) // [59v41]",
     1),
    ("加入状态未确认",
     "                roomCode = code,\n"
     "                selfId = \"\",\n"
     "                isOwner = false,\n"
     "                description = \"\",\n"
     "                connected = false,",
     "                roomCode = code,\n"
     "                selfId = \"\",\n"
     "                isOwner = false,\n"
     "                description = \"\",\n"
     "                visibilityConfirmed = false, // [59v41]\n"
     "                chatError = null, // [59v41]\n"
     "                connected = false,",
     1),
    ("加入连接 appContext",
     "        connect(context, code, payload)",
     "        connect(appContext, code, payload) // [59v41]",
     1),
    ("公开列表代次",
     "    fun fetchPublicRooms(onResult: (List<WatchPublicRoom>, String?) -> Unit) {",
     "    fun cancelPublicRooms() { // [59v41] 离开公开页取消轮询结果\n"
     "        ++publicRoomsGeneration\n"
     "    }\n"
     "\n"
     "    fun fetchPublicRooms(onResult: (List<WatchPublicRoom>, String?) -> Unit) {\n"
     "        val generation = ++publicRoomsGeneration // [59v41] 只认最新一次",
     1),
    ("公开列表结果代次",
     "            result.onSuccess { onResult(it, null) }\n"
     "                .onFailure { onResult(emptyList(), it.message ?: \"公开房间加载失败\") }",
     "            result.onSuccess {\n"
     "                if (generation == publicRoomsGeneration) onResult(it, null) // [59v41]\n"
     "            }.onFailure {\n"
     "                if (generation == publicRoomsGeneration) { // [59v41]\n"
     "                    onResult(emptyList(), it.message ?: \"公开房间加载失败\")\n"
     "                }\n"
     "            }",
     1),
]
PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"] += [
    ("可见性快照确认与代次",
     "    fun setVisibility(context: Context, isPublic: Boolean? = null, showTitle: Boolean? = null, description: String? = null) { // [59v5]\n"
     "        ensureInit(context)\n"
     "        val current = _state.value\n"
     "        if (!current.isOwner || current.roomCode.isEmpty() || ownerToken.isEmpty()) return",
     "    fun setVisibility(context: Context, isPublic: Boolean? = null, showTitle: Boolean? = null, description: String? = null) { // [59v5]\n"
     "        val appContext = context.applicationContext // [59v41]\n"
     "        ensureInit(appContext)\n"
     "        val current = _state.value\n"
     "        // [59v41] 快照确认前绝不 POST，免得私密房恢复被默认值改公开。\n"
     "        if (!current.isOwner || current.roomCode.isEmpty() || ownerToken.isEmpty()) return\n"
     "        if (!current.visibilityConfirmed) return // [59v41]\n"
     "        val generation = ++visibilityGeneration // [59v41]\n"
     "        val capturedRoomCode = current.roomCode // [59v41]\n"
     "        val capturedOwnerToken = ownerToken // [59v41]",
     1),
    ("可见性请求捕获",
     "                    val body = JSONObject().put(\"ownerToken\", ownerToken)",
     "                    val body = JSONObject().put(\"ownerToken\", capturedOwnerToken) // [59v41]",
     1),
    ("可见性房间捕获",
     "                        .url(server + \"/api/rooms/\" + current.roomCode + \"/visibility\")",
     "                        .url(server + \"/api/rooms/\" + capturedRoomCode + \"/visibility\") // [59v41]",
     1),
    ("可见性结果代次与简介不误清",
     "            result.onSuccess { room ->\n"
     "                _state.update {\n"
     "                    it.copy(\n"
     "                        isPublic = room?.optBoolean(\"isPublic\", isPublic ?: it.isPublic) ?: (isPublic ?: it.isPublic),\n"
     "                        showTitle = room?.optBoolean(\"showTitle\", showTitle ?: it.showTitle) ?: (showTitle ?: it.showTitle),\n"
     "                        description = room?.optStringClean(\"description\") ?: (description?.trim()?.take(80) ?: it.description),\n"
     "                        error = null,\n"
     "                    )\n"
     "                }\n"
     "            }.onFailure { error ->\n"
     "                _state.update { it.copy(error = error.message ?: \"公开状态修改失败\") }\n"
     "            }",
     "            result.onSuccess { room ->\n"
     "                if (generation != visibilityGeneration) return@onSuccess // [59v41] 旧响应不覆盖新切换\n"
     "                if (_state.value.roomCode != capturedRoomCode) return@onSuccess // [59v41]\n"
     "                _state.update {\n"
     "                    it.copy(\n"
     "                        isPublic = room?.optBoolean(\"isPublic\", isPublic ?: it.isPublic) ?: (isPublic ?: it.isPublic),\n"
     "                        showTitle = room?.optBoolean(\"showTitle\", showTitle ?: it.showTitle) ?: (showTitle ?: it.showTitle),\n"
     "                        // [59v41] 响应没带简介字段时保留原简介，不误清。\n"
     "                        description = if (room != null && room.has(\"description\") && !room.isNull(\"description\")) {\n"
     "                            room.optStringClean(\"description\")\n"
     "                        } else {\n"
     "                            description?.trim()?.take(80) ?: it.description\n"
     "                        },\n"
     "                        visibilityConfirmed = true, // [59v41]\n"
     "                        error = null,\n"
     "                    )\n"
     "                }\n"
     "                saveSession(appContext) // [59v41] 持久化可见性\n"
     "            }.onFailure { error ->\n"
     "                if (generation != visibilityGeneration) return@onFailure // [59v41]\n"
     "                if (_state.value.roomCode != capturedRoomCode) return@onFailure // [59v41]\n"
     "                _state.update { it.copy(error = error.message ?: \"公开状态修改失败\") }\n"
     "            }",
     1),
    ("聊天发送返回与限流",
     "    fun sendChat(kind: String, content: String) {\n"
     "        val clean = content.trim()\n"
     "        if (clean.isEmpty() || !_state.value.connected) return\n"
     "        val safeKind = if (kind == \"emoji\") \"emoji\" else \"text\"\n"
     "        send(\n"
     "            JSONObject()\n"
     "                .put(\"type\", \"chat.send\")\n"
     "                .put(\"kind\", safeKind)\n"
     "                .put(\"content\", clean.take(if (safeKind == \"emoji\") 32 else 500)),\n"
     "        )\n"
     "    }",
     "    fun sendChat(kind: String, content: String): Boolean { // [59v41] 失败返回 false，输入框保留\n"
     "        val clean = content.trim()\n"
     "        if (clean.isEmpty()) return false\n"
     "        if (!_state.value.connected) {\n"
     "            _state.update { it.copy(chatError = \"未连接，消息未发送\") } // [59v41]\n"
     "            return false\n"
     "        }\n"
     "        val nowMs = System.currentTimeMillis()\n"
     "        if (nowMs - lastChatSentAtMs < 700L) { // [59v41] 本地限流先拦，免得服务端拒了输入已清\n"
     "            _state.update { it.copy(chatError = \"发送太频繁，请稍后再试\") }\n"
     "            return false\n"
     "        }\n"
     "        val safeKind = if (kind == \"emoji\") \"emoji\" else \"text\"\n"
     "        lastChatSentAtMs = nowMs // [59v41]\n"
     "        lastSentChatText = if (safeKind == \"text\") clean.take(500) else \"\" // [59v41]\n"
     "        _state.update { it.copy(chatError = null) } // [59v41]\n"
     "        send(\n"
     "            JSONObject()\n"
     "                .put(\"type\", \"chat.send\")\n"
     "                .put(\"kind\", safeKind)\n"
     "                .put(\"content\", clean.take(if (safeKind == \"emoji\") 32 else 500)),\n"
     "        )\n"
     "        return true // [59v41]\n"
     "    }",
     1),
    ("语音发送失败可见",
     "    fun sendVoice(durationMs: Long, audioBase64: String): Boolean { // [59v5] 按住说话\n"
     "        if (!_state.value.connected) return false\n"
     "        if (durationMs !in 500L..30_000L) return false\n"
     "        if (audioBase64.length !in 100..90_000) return false",
     "    fun sendVoice(durationMs: Long, audioBase64: String): Boolean { // [59v5] 按住说话\n"
     "        if (!_state.value.connected) {\n"
     "            _state.update { it.copy(chatError = \"未连接，语音未发送\") } // [59v41]\n"
     "            return false\n"
     "        }\n"
     "        if (durationMs !in 500L..30_000L) return false\n"
     "        if (audioBase64.length !in 100..90_000) {\n"
     "            _state.update { it.copy(chatError = \"语音发送失败，请重试\") } // [59v41]\n"
     "            return false\n"
     "        }",
     1),
    ("语音发送清错误",
     "                .put(\"audioBase64\", audioBase64),\n"
     "        )\n"
     "        return true\n"
     "    }",
     "                .put(\"audioBase64\", audioBase64),\n"
     "        )\n"
     "        lastChatSentAtMs = System.currentTimeMillis() // [59v41]\n"
     "        _state.update { it.copy(chatError = null) } // [59v41]\n"
     "        return true\n"
     "    }",
     1),
    ("清错误含聊天",
     "    fun clearError() { // [59v6] 切页签时清残留错误\n"
     "        if (_state.value.error != null) _state.update { it.copy(error = null) }\n"
     "    }",
     "    fun clearError() { // [59v6] 切页签时清残留错误\n"
     "        if (_state.value.error != null || _state.value.chatError != null) { // [59v41]\n"
     "            _state.update { it.copy(error = null, chatError = null) }\n"
     "        }\n"
     "    }",
     1),
    ("未读多表面",
     "    fun setChatVisible(visible: Boolean) {\n"
     "        chatVisible = visible\n"
     "        if (visible) _state.update { it.copy(unread = 0) }\n"
     "    }",
     "    fun setChatVisible(visible: Boolean, surface: String = \"default\") { // [59v41]\n"
     "        synchronized(chatVisibleSurfaces) {\n"
     "            if (visible) chatVisibleSurfaces.add(surface) else chatVisibleSurfaces.remove(surface)\n"
     "        }\n"
     "        if (visible) _state.update { it.copy(unread = 0) }\n"
     "    }\n"
     "\n"
     "    private fun isChatVisible(): Boolean = // [59v41]\n"
     "        synchronized(chatVisibleSurfaces) { chatVisibleSurfaces.isNotEmpty() }",
     1),
    ("房主准备中不发零",
     "        if (authoritative == null || !sameIdentity(local, authoritative)) {\n"
     "            if (action == \"episode\" || action == \"line\" || action == \"change\") {\n"
     "                scheduleOwnerPublish(700L)\n"
     "            } else {\n"
     "                publishOwnerPlayback(local, forceSet = true)\n"
     "            }\n"
     "            return\n"
     "        }",
     "        if (authoritative == null || !sameIdentity(local, authoritative)) {\n"
     "            // [59v41] 新集准备中位置/时长为 0 时延迟发布，不把成员拉到片头。\n"
     "            if (shouldDelayPreparingPublish(local) ||\n"
     "                action == \"episode\" || action == \"line\" || action == \"change\"\n"
     "            ) {\n"
     "                scheduleOwnerPublish(700L)\n"
     "            } else {\n"
     "                publishOwnerPlayback(local, forceSet = true)\n"
     "            }\n"
     "            return\n"
     "        }",
     1),
    ("Socket 只持 appContext",
     "    private fun connect(context: Context, roomCode: String, joinPayload: JSONObject) {\n"
     "        val server = usableServer() ?: return",
     "    private fun connect(context: Context, roomCode: String, joinPayload: JSONObject) {\n"
     "        val appContext = context.applicationContext // [59v41] 监听器不持有 Activity\n"
     "        val server = usableServer() ?: return",
     1),
    ("Socket 消息 appContext",
     "                scope.launch { handleMessage(context, text) }",
     "                scope.launch { handleMessage(appContext, text) } // [59v41]",
     1),
    ("Socket 失败 appContext",
     "                scope.launch { handleSocketClosed(context, t.message ?: \"连接失败\") }",
     "                scope.launch { handleSocketClosed(appContext, t.message ?: \"连接失败\") } // [59v41]",
     1),
    ("Socket 关闭 appContext",
     "                scope.launch { handleSocketClosed(context, reason.ifEmpty { \"连接已关闭\" }) }",
     "                scope.launch { handleSocketClosed(appContext, reason.ifEmpty { \"连接已关闭\" }) } // [59v41]",
     1),
]
PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"] += [
    ("断连终端态",
     "    private fun handleSocketClosed(context: Context, reason: String) {\n"
     "        socket = null\n"
     "        if (intentionalClose || !_state.value.inRoom) return\n"
     "        _state.update { it.copy(connected = false, connecting = false) }\n"
     "        if (resumeToken.isNotEmpty() && (joinedOnce || _state.value.selfId.isNotEmpty())) {\n"
     "            reconnectAttempt += 1\n"
     "            val wait = minOf(15_000L, 2_000L shl minOf(reconnectAttempt - 1, 3))\n"
     "            _state.update {\n"
     "                it.copy(connecting = true, error = \"连接已断开，正在重连\")\n"
     "            }\n"
     "            reconnectJob?.cancel()\n"
     "            reconnectJob = scope.launch {\n"
     "                delay(wait)\n"
     "                if (_state.value.inRoom && resumeToken.isNotEmpty() && socket == null) {\n"
     "                    connect(context, _state.value.roomCode, joinPayload(resume = true))\n"
     "                }\n"
     "            }\n"
     "        } else {\n"
     "            _state.update {\n"
     "                it.copy(error = if (it.error.isNullOrEmpty()) reason else it.error)\n"
     "            }\n"
     "        }\n"
     "    }",
     "    private fun handleSocketClosed(context: Context, reason: String) {\n"
     "        val appContext = context.applicationContext // [59v41]\n"
     "        socket = null\n"
     "        if (intentionalClose || !_state.value.inRoom) return\n"
     "        _state.update { it.copy(connected = false, connecting = false) }\n"
     "        if (resumeToken.isNotEmpty() && (joinedOnce || _state.value.selfId.isNotEmpty())) {\n"
     "            reconnectAttempt += 1\n"
     "            val wait = minOf(15_000L, 2_000L shl minOf(reconnectAttempt - 1, 3))\n"
     "            _state.update {\n"
     "                it.copy(connecting = true, error = \"连接已断开，正在重连\")\n"
     "            }\n"
     "            reconnectJob?.cancel()\n"
     "            reconnectJob = scope.launch {\n"
     "                delay(wait)\n"
     "                if (_state.value.inRoom && resumeToken.isNotEmpty() && socket == null) {\n"
     "                    connect(appContext, _state.value.roomCode, joinPayload(resume = true)) // [59v41]\n"
     "                }\n"
     "            }\n"
     "        } else {\n"
     "            // [59v41] 首次加入断网是终端态：停在大厅会永久锁成员控制，必须退出房间解锁并可见报错。\n"
     "            clearLocalRoom(\"连接失败，请检查网络后重新加入\")\n"
     "        }\n"
     "    }",
     1),
    ("转房主清旧 token",
     "                applyRoomAndMembers(json)\n"
     "                if (type == \"room.owner_transferred\") {\n"
     "                    val ownerId = json.optStringClean(\"ownerId\")\n"
     "                    val selfId = _state.value.selfId\n"
     "                    _state.update { it.copy(isOwner = ownerId.isNotEmpty() && ownerId == selfId) }\n"
     "                    saveSession(context)\n"
     "                }",
     "                applyRoomAndMembers(json)\n"
     "                if (type == \"room.owner_transferred\") {\n"
     "                    val ownerId = json.optStringClean(\"ownerId\")\n"
     "                    val selfId = _state.value.selfId\n"
     "                    val nowOwner = ownerId.isNotEmpty() && ownerId == selfId\n"
     "                    if (!nowOwner) { // [59v41] 转出房主后旧 token 必须清除，免得重连 FORBIDDEN 死循环\n"
     "                        ownerToken = \"\"\n"
     "                        ownerPublishArmed = false\n"
     "                    }\n"
     "                    _state.update { it.copy(isOwner = nowOwner) }\n"
     "                    saveSession(context.applicationContext) // [59v41]\n"
     "                }",
     1),
    ("房主 token 空不冒充",
     "            \"room.owner_token\" -> {\n"
     "                val token = json.optStringClean(\"ownerToken\")\n"
     "                if (token.isNotEmpty()) ownerToken = token\n"
     "                _state.update { it.copy(isOwner = true) }\n"
     "                saveSession(context)\n"
     "            }",
     "            \"room.owner_token\" -> {\n"
     "                val token = json.optStringClean(\"ownerToken\")\n"
     "                if (token.isNotEmpty()) { // [59v41] 空 token 不冒充房主\n"
     "                    ownerToken = token\n"
     "                    _state.update { it.copy(isOwner = true) }\n"
     "                    saveSession(context.applicationContext) // [59v41]\n"
     "                }\n"
     "            }",
     1),
    ("房主清空停成员",
     "                    if (clearSeq >= lastSeq) {\n"
     "                        lastSeq = clearSeq\n"
     "                        lastNavigationIdentity = \"\"\n"
     "                        _state.update { it.copy(playback = null) }\n"
     "                    }",
     "                    if (clearSeq >= lastSeq) {\n"
     "                        lastSeq = clearSeq\n"
     "                        lastNavigationIdentity = \"\"\n"
     "                        navigationMatchedIdentity = \"\" // [59v41]\n"
     "                        _state.update { it.copy(playback = null) }\n"
     "                        if (!_state.value.isOwner) pauseLocalForClearedPlayback() // [59v41] 房主清空，成员本地也停\n"
     "                    }",
     1),
    ("未读按表面集合",
     "                            unread = if (!chatVisible && chat.memberId != current.selfId) {",
     "                            unread = if (!isChatVisible() && chat.memberId != current.selfId) { // [59v41]",
     1),
]
PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"] += [
    ("错误终端与限流恢复",
     "            else -> json.optStringClean(\"message\").ifEmpty { \"观影室请求失败\" }\n"
     "        }\n"
     "        if (code == \"SESSION_INVALID\") {",
     "            else -> json.optStringClean(\"message\").ifEmpty { \"观影室请求失败\" }\n"
     "        }\n"
     "        val appContext = context.applicationContext // [59v41]\n"
     "        val joiningNow = !joinedOnce && _state.value.connecting // [59v41]\n"
     "        if (code == \"RATE_LIMITED\") { // [59v41] 限流可见，被拒文字恢复输入框\n"
     "            _state.update {\n"
     "                it.copy(\n"
     "                    error = message,\n"
     "                    chatError = message,\n"
     "                    chatDraftRestore = lastSentChatText,\n"
     "                    chatDraftRestoreSeq = it.chatDraftRestoreSeq + 1L,\n"
     "                )\n"
     "            }\n"
     "            lastSentChatText = \"\" // [59v41]\n"
     "            return\n"
     "        }\n"
     "        if (code == \"FORBIDDEN\" && joiningNow && ownerToken.isNotEmpty() &&\n"
     "            !forbiddenJoinRetried && resumeToken.isNotEmpty()\n"
     "        ) { // [59v41] 旧 ownerToken 被拒：清掉不带它重连一次，不死循环\n"
     "            ownerToken = \"\"\n"
     "            forbiddenJoinRetried = true\n"
     "            saveSession(appContext)\n"
     "            connect(appContext, _state.value.roomCode, joinPayload(resume = true))\n"
     "            return\n"
     "        }\n"
     "        if (code == \"ROOM_NOT_FOUND\" || code == \"ROOM_FULL\" || code == \"PASSWORD_WRONG\" ||\n"
     "            code == \"SESSION_INVALID\" || code.contains(\"DISSOLVED\") || code.contains(\"EXPIRED\")\n"
     "        ) { // [59v41] 终端错误停重连、退出房间解锁成员控制、错误可见\n"
     "            clearLocalRoom(message)\n"
     "            return\n"
     "        }\n"
     "        if (code == \"SESSION_INVALID\") {",
     1),
    ("加入失败终端",
     "        val joining = !joinedOnce && _state.value.connecting\n"
     "        _state.update {\n"
     "            it.copy(\n"
     "                connecting = if (joining) false else it.connecting,\n"
     "                error = message,\n"
     "            )\n"
     "        }\n"
     "        if (joining && resumeToken.isEmpty()) {\n"
     "            intentionalClose = true\n"
     "            socket?.close(1000, \"join failed\")\n"
     "            socket = null\n"
     "            _state.update { it.copy(roomCode = \"\", connected = false) }\n"
     "        }",
     "        val joining = !joinedOnce && _state.value.connecting\n"
     "        if (joining && (resumeToken.isEmpty() || code == \"FORBIDDEN\")) { // [59v41] 首次加入失败终端态\n"
     "            clearLocalRoom(message)\n"
     "            return\n"
     "        }\n"
     "        _state.update {\n"
     "            it.copy(\n"
     "                connecting = if (joining) false else it.connecting,\n"
     "                error = message,\n"
     "            )\n"
     "        }",
     1),
    ("快照清旧 token",
     "        if (sessionResume.isNotEmpty()) resumeToken = sessionResume\n"
     "        if (sessionOwner.isNotEmpty()) ownerToken = sessionOwner",
     "        if (sessionResume.isNotEmpty()) resumeToken = sessionResume\n"
     "        if (sessionOwner.isNotEmpty()) ownerToken = sessionOwner\n"
     "        if (self != null && !self.optBoolean(\"isOwner\", false)) { // [59v41] 快照说不是房主就清旧 token\n"
     "            ownerToken = \"\"\n"
     "            ownerPublishArmed = false\n"
     "        }",
     1),
    ("快照聊天合并防旧覆盖",
     "        val chats = trimVoiceAudio(parseChats(json.optJSONArray(\"chats\")).map { chat ->\n"
     "            if (chat.audioBase64.isEmpty() && oldAudio.containsKey(chat.id)) {\n"
     "                chat.copy(audioBase64 = oldAudio.getValue(chat.id))\n"
     "            } else {\n"
     "                chat\n"
     "            }\n"
     "        })",
     "        val snapshotChats = parseChats(json.optJSONArray(\"chats\")).map { chat ->\n"
     "            if (chat.audioBase64.isEmpty() && oldAudio.containsKey(chat.id)) {\n"
     "                chat.copy(audioBase64 = oldAudio.getValue(chat.id))\n"
     "            } else {\n"
     "                chat\n"
     "            }\n"
     "        }\n"
     "        // [59v41] 快照聊天与本地按 id 合并按 seq 排序，旧快照不吞新消息。\n"
     "        val chats = trimVoiceAudio(\n"
     "            (_state.value.chats + snapshotChats)\n"
     "                .distinctBy { it.id.ifEmpty { it.seq.toString() } }\n"
     "                .sortedBy { it.seq }\n"
     "                .takeLast(100),\n"
     "        )",
     1),
    ("快照可见性确认与简介守卫",
     "                isPublic = room?.optBoolean(\"isPublic\", current.isPublic) ?: current.isPublic,\n"
     "                showTitle = room?.optBoolean(\"showTitle\", current.showTitle) ?: current.showTitle,\n"
     "                description = room?.optStringClean(\"description\") ?: current.description,\n"
     "                connected = true,",
     "                isPublic = room?.optBoolean(\"isPublic\", current.isPublic) ?: current.isPublic,\n"
     "                showTitle = room?.optBoolean(\"showTitle\", current.showTitle) ?: current.showTitle,\n"
     "                description = if (room != null && room.has(\"description\") && !room.isNull(\"description\")) {\n"
     "                    room.optStringClean(\"description\") // [59v41] 没带简介字段不误清\n"
     "                } else {\n"
     "                    current.description\n"
     "                },\n"
     "                visibilityConfirmed = room != null || current.visibilityConfirmed, // [59v41] 以快照为准\n"
     "                connected = true,",
     1),
    ("快照清空停成员",
     "        if (acceptSnapshotPlayback && playback != null && !_state.value.isOwner) { // [59v31]\n"
     "            navigateOrCorrect(playback, force = false)\n"
     "        }",
     "        if (acceptSnapshotPlayback && playback != null && !_state.value.isOwner) { // [59v31]\n"
     "            navigateOrCorrect(playback, force = false)\n"
     "        }\n"
     "        if (acceptSnapshotPlayback && playback == null && !_state.value.isOwner) { // [59v41]\n"
     "            pauseLocalForClearedPlayback()\n"
     "        }",
     1),
    ("房间更新简介守卫",
     "                isPublic = room?.optBoolean(\"isPublic\", current.isPublic) ?: current.isPublic,\n"
     "                showTitle = room?.optBoolean(\"showTitle\", current.showTitle) ?: current.showTitle,\n"
     "                description = room?.optStringClean(\"description\") ?: current.description,\n"
     "                members = if (members.isEmpty()) current.members else members,",
     "                isPublic = room?.optBoolean(\"isPublic\", current.isPublic) ?: current.isPublic,\n"
     "                showTitle = room?.optBoolean(\"showTitle\", current.showTitle) ?: current.showTitle,\n"
     "                description = if (room != null && room.has(\"description\") && !room.isNull(\"description\")) {\n"
     "                    room.optStringClean(\"description\") // [59v41]\n"
     "                } else {\n"
     "                    current.description\n"
     "                },\n"
     "                visibilityConfirmed = room != null || current.visibilityConfirmed, // [59v41]\n"
     "                members = if (members.isEmpty()) current.members else members,",
     1),
    ("成员抢跑拉回",
     "        if (!force && lastNavigationIdentity == playback.identityKey) {",
     "        // [59v41] 曾跟上同一集、本地却已变到别的集（集尾自动下一集抢跑）时重置导航拉回。\n"
     "        if (!force && local != null && !sameIdentity(local, playback) &&\n"
     "            navigationMatchedIdentity == playback.identityKey\n"
     "        ) {\n"
     "            navigationMatchedIdentity = \"\"\n"
     "            lastNavigationIdentity = \"\"\n"
     "            navigationAttempts = 0\n"
     "        }\n"
     "        if (!force && lastNavigationIdentity == playback.identityKey) {",
     1),
    ("导航带年份",
     "            .putExtra(EXTRA_WATCH_EPISODE_NAME, playback.episodeName)",
     "            .putExtra(EXTRA_WATCH_EPISODE_NAME, playback.episodeName)\n"
     "            .putExtra(EXTRA_WATCH_YEAR, playback.year) // [59v41] 同名回落验年份",
     1),
]
PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"] += [
    ("暂停 seek 冷却",
     "        if (!playback.playing) {\n"
     "            player.setSpeed(playback.speed.toFloat())\n"
     "            if (abs(diff) > 800L) player.seekTo(target)\n"
     "            if (player.isPlaying) player.pause()\n"
     "            return\n"
     "        }",
     "        if (!playback.playing) {\n"
     "            player.setSpeed(safeSpeed(playback.speed).toFloat()) // [59v41] speed 钳制\n"
     "            // [59v41] 房主暂停时 seek 加冷却，免得成员 1 秒一跳。\n"
     "            if (abs(diff) > 800L &&\n"
     "                (System.currentTimeMillis() - lastSeekAtMs > 4000L || abs(diff) > 6000L)\n"
     "            ) {\n"
     "                lastSeekAtMs = System.currentTimeMillis()\n"
     "                player.seekTo(target)\n"
     "            }\n"
     "            if (player.isPlaying) player.pause()\n"
     "            return\n"
     "        }",
     1),
    ("speed 钳制其余",
     "player.setSpeed(playback.speed.toFloat())",
     "player.setSpeed(safeSpeed(playback.speed).toFloat()) // [59v41]",
     4),
    ("追赶 speed 钳制",
     "                player.setSpeed((playback.speed * factor).toFloat())",
     "                player.setSpeed((safeSpeed(playback.speed) * factor).coerceIn(0.25, 4.0).toFloat()) // [59v41]",
     1),
    ("发布辅助函数",
     "    private fun publishOwnerIfNeeded(forceIdentity: Boolean) {",
     "    private fun pauseLocalForClearedPlayback() { // [59v41] 房主清空播放，成员本地停住\n"
     "        val player = PlaybackService.peek()?.player() ?: return\n"
     "        if (player.isPlaying) player.pause()\n"
     "    }\n"
     "\n"
     "    private fun shouldDelayPreparingPublish(local: WatchPlaybackInput): Boolean { // [59v41]\n"
     "        if (local.positionMs > 0L || local.durationMs > 0L) {\n"
     "            preparingIdentity = \"\"\n"
     "            return false\n"
     "        }\n"
     "        val identity = listOf(\n"
     "            local.sourceKey, local.vodId, local.lineFlag,\n"
     "            local.episodeIndex.toString(), local.episodeName,\n"
     "        ).joinToString(\"|\")\n"
     "        val nowMs = System.currentTimeMillis()\n"
     "        if (identity != preparingIdentity) {\n"
     "            preparingIdentity = identity\n"
     "            preparingSinceMs = nowMs\n"
     "            return true\n"
     "        }\n"
     "        return nowMs - preparingSinceMs < 8_000L // [59v41] 最多等准备 8 秒，超时按片头发布\n"
     "    }\n"
     "\n"
     "    private fun publishOwnerIfNeeded(forceIdentity: Boolean) {",
     1),
    ("换集换源即时发布与准备守卫",
     "        if (authoritative == null || !sameIdentity(local, authoritative)) {\n"
     "            val shouldPublish = forceIdentity || ownerPublishArmed ||\n"
     "                (local.playing && (authoritative == null || authoritative.playing))\n"
     "            if (shouldPublish) publishOwnerPlayback(local, forceSet = true)\n"
     "            return\n"
     "        }",
     "        if (authoritative == null || !sameIdentity(local, authoritative)) {\n"
     "            // [59v41] 房主已在播新集/新源即时发布，不等 armed；准备中先延迟。\n"
     "            val shouldPublish = forceIdentity || ownerPublishArmed || local.playing\n"
     "            if (shouldPublish && shouldDelayPreparingPublish(local)) {\n"
     "                scheduleOwnerPublish(700L)\n"
     "            } else if (shouldPublish) {\n"
     "                publishOwnerPlayback(local, forceSet = true)\n"
     "            }\n"
     "            return\n"
     "        }",
     1),
    ("换线即时发布",
     "        if (!exactIdentity && (forceIdentity || ownerPublishArmed)) {\n"
     "            publishOwnerPlayback(local, forceSet = true)\n"
     "            return\n"
     "        }",
     "        if (!exactIdentity && (forceIdentity || ownerPublishArmed || local.playing)) { // [59v41] 换线即时发布\n"
     "            if (shouldDelayPreparingPublish(local)) { // [59v41]\n"
     "                scheduleOwnerPublish(700L)\n"
     "            } else {\n"
     "                publishOwnerPlayback(local, forceSet = true)\n"
     "            }\n"
     "            return\n"
     "        }",
     1),
    ("同集准备中不上报零",
     "        if (local.positionMs <= 0L && local.durationMs <= 0L &&\n"
     "            authoritative.positionMs > 5000L\n"
     "        ) {\n"
     "            return\n"
     "        }",
     "        if (local.positionMs <= 0L && local.durationMs <= 0L) { // [59v41] 准备中不上报 0\n"
     "            return\n"
     "        }",
     1),
    ("发布后清理 armed",
     "    private fun publishOwnerPlayback(local: WatchPlaybackInput, forceSet: Boolean) {\n"
     "        if (forceSet) {",
     "    private fun publishOwnerPlayback(local: WatchPlaybackInput, forceSet: Boolean) {\n"
     "        ownerPublishArmed = false // [59v41] 发布后清理，避免旧 armed 误发浏览中的剧\n"
     "        preparingIdentity = \"\" // [59v41]\n"
     "        if (forceSet) {",
     1),
    ("加入不带无效 token",
     "        if (resume && resumeToken.isNotEmpty()) {\n"
     "            payload.put(\"resumeToken\", resumeToken)\n"
     "            if (ownerToken.isNotEmpty()) payload.put(\"ownerToken\", ownerToken)\n"
     "        }",
     "        if (resume && resumeToken.isNotEmpty()) {\n"
     "            payload.put(\"resumeToken\", resumeToken)\n"
     "            // [59v41] 不是房主时绝不带旧 ownerToken。\n"
     "            if (_state.value.isOwner && ownerToken.isNotEmpty()) {\n"
     "                payload.put(\"ownerToken\", ownerToken)\n"
     "            }\n"
     "        }",
     1),
    ("退房清理代次",
     "        socketGeneration += 1\n"
     "        resumeToken = \"\"\n"
     "        ownerToken = \"\"\n"
     "        joinedOnce = false\n"
     "        lastSeq = Long.MIN_VALUE\n"
     "        lastNavigationIdentity = \"\"\n"
     "        ownerPublishArmed = false",
     "        socketGeneration += 1\n"
     "        resumeToken = \"\"\n"
     "        ownerToken = \"\"\n"
     "        joinedOnce = false\n"
     "        lastSeq = Long.MIN_VALUE\n"
     "        lastNavigationIdentity = \"\"\n"
     "        navigationMatchedIdentity = \"\" // [59v41]\n"
     "        ownerPublishArmed = false\n"
     "        ++createJoinGeneration // [59v41] 旧异步结果失效\n"
     "        ++visibilityGeneration // [59v41]\n"
     "        ++publicRoomsGeneration // [59v41]\n"
     "        forbiddenJoinRetried = false // [59v41]\n"
     "        preparingIdentity = \"\" // [59v41]\n"
     "        lastSentChatText = \"\" // [59v41]",
     1),
    ("退房清持久化可见性",
     "                .remove(KEY_OWNER)\n"
     "                .remove(KEY_IS_OWNER)\n"
     "                .apply()\n"
     "        }\n"
     "        _state.update {\n"
     "            it.copy(\n"
     "                roomCode = \"\",",
     "                .remove(KEY_OWNER)\n"
     "                .remove(KEY_IS_OWNER)\n"
     "                .remove(KEY_IS_PUBLIC) // [59v41]\n"
     "                .remove(KEY_SHOW_TITLE) // [59v41]\n"
     "                .remove(KEY_DESCRIPTION) // [59v41]\n"
     "                .apply()\n"
     "        }\n"
     "        _state.update {\n"
     "            it.copy(\n"
     "                roomCode = \"\",",
     1),
    ("退房状态清理",
     "                roomCode = \"\",\n"
     "                selfId = \"\",\n"
     "                isOwner = false,\n"
     "                description = \"\",\n"
     "                connected = false,",
     "                roomCode = \"\",\n"
     "                selfId = \"\",\n"
     "                isOwner = false,\n"
     "                description = \"\",\n"
     "                visibilityConfirmed = false, // [59v41]\n"
     "                chatError = null, // [59v41]\n"
     "                chatDraftRestore = \"\", // [59v41]\n"
     "                connected = false,",
     1),
    ("保存可见性",
     "            .putBoolean(KEY_IS_OWNER, current.isOwner)\n"
     "            .apply()",
     "            .putBoolean(KEY_IS_OWNER, current.isOwner)\n"
     "            .putBoolean(KEY_IS_PUBLIC, current.isPublic) // [59v41]\n"
     "            .putBoolean(KEY_SHOW_TITLE, current.showTitle) // [59v41]\n"
     "            .putString(KEY_DESCRIPTION, current.description) // [59v41]\n"
     "            .apply()",
     1),
    ("解析 speed 钳制",
     "            speed = json.optDouble(\"speed\", 1.0),",
     "            speed = safeSpeed(json.optDouble(\"speed\", 1.0)), // [59v41]",
     1),
]

PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"] = [
    ("标记",
     "// 颜色全部走 MaterialTheme.colorScheme，不写死颜色。",
     "// 颜色全部走 MaterialTheme.colorScheme，不写死颜色。\n// [59v41] 审计客户端整改，排版数值不动。",
     1),
    ("公开轮询取消",
     "            delay(10_000L)\n"
     "        }\n"
     "    }",
     "            delay(10_000L)\n"
     "        }\n"
     "    }\n"
     "    DisposableEffect(mode) { // [59v41] 离开公开页取消轮询结果\n"
     "        val capturedMode = mode // [59v41]\n"
     "        onDispose { if (capturedMode == 2) WatchRoomManager.cancelPublicRooms() }\n"
     "    }",
     1),
    ("大厅不自动改公开",
     "    val context = LocalContext.current\n"
     "    LaunchedEffect(state.roomCode, state.isOwner) {\n"
     "        if (state.isOwner) {\n"
     "            WatchRoomManager.setVisibility(context, isPublic = state.isPublic)\n"
     "        }\n"
     "    }\n"
     "    var confirmLeave by remember { mutableStateOf(false) }",
     "    val context = LocalContext.current\n"
     "    // [59v41] 大厅组合绝不自动 POST 可见性，私密房恢复以快照为准。\n"
     "    var confirmLeave by remember { mutableStateOf(false) }",
     1),
    ("简介草稿不被快照重置",
     "    var descriptionDraft by rememberSaveable(state.roomCode, state.description) {",
     "    var descriptionDraft by rememberSaveable(state.roomCode) { // [59v41] 编辑中不被可见性响应重置",
     1),
    ("大厅连接文案真实",
     "                    text = if (state.connected) {\n"
     "                        \"已连接 · ${state.onlineCount}/${state.capacity} 人在线\"\n"
     "                    } else {\n"
     "                        \"正在重连 · ${state.onlineCount}/${state.capacity} 人在线\"\n"
     "                    },",
     "                    text = when { // [59v41] 状态文案真实，不假重连\n"
     "                        state.connected -> \"已连接 · ${state.onlineCount}/${state.capacity} 人在线\"\n"
     "                        state.connecting -> \"正在重连 · ${state.onlineCount}/${state.capacity} 人在线\"\n"
     "                        else -> \"未连接 · ${state.onlineCount}/${state.capacity} 人在线\"\n"
     "                    },",
     1),
    ("公开开关快照前禁用",
     "                            Switch(\n"
     "                                checked = state.isPublic,\n"
     "                                onCheckedChange = {\n"
     "                                    WatchRoomManager.setVisibility(context, isPublic = it)\n"
     "                                },\n"
     "                            )",
     "                            Switch(\n"
     "                                checked = state.isPublic,\n"
     "                                onCheckedChange = {\n"
     "                                    WatchRoomManager.setVisibility(context, isPublic = it)\n"
     "                                },\n"
     "                                enabled = state.visibilityConfirmed, // [59v41]\n"
     "                            )",
     1),
    ("显示剧名开关快照前禁用",
     "                                enabled = state.isPublic,\n"
     "                            )",
     "                                enabled = state.isPublic && state.visibilityConfirmed, // [59v41]\n"
     "                            )",
     1),
    ("面板未读表面",
     "    var showMembers by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n"
     "    DisposableEffect(state.roomCode) {\n"
     "        WatchRoomManager.setChatVisible(true)\n"
     "        onDispose { WatchRoomManager.setChatVisible(false) }\n"
     "    }\n"
     "    Card(",
     "    var showMembers by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n"
     "    val chatSurfaceId = remember { \"panel-\" + System.nanoTime() } // [59v41]\n"
     "    DisposableEffect(chatSurfaceId) {\n"
     "        WatchRoomManager.setChatVisible(true, chatSurfaceId)\n"
     "        onDispose { WatchRoomManager.setChatVisible(false, chatSurfaceId) }\n"
     "    }\n"
     "    Card(",
     1),
    ("抽屉键盘外层处理",
     "        modifier = if (lobbyStyle) modifier else modifier.imePadding(), // [59v38] 大厅外层已 imePadding，面板再加会双倍顶没聊天",
     "        modifier = modifier, // [59v41] imePadding 上移到抽屉外层，面板内不再压扁聊天区",
     1),
    ("半屏未读表面",
     "    var confirmDissolve by remember { mutableStateOf(false) }\n"
     "    DisposableEffect(state.roomCode) {\n"
     "        WatchRoomManager.setChatVisible(true)\n"
     "        onDispose { WatchRoomManager.setChatVisible(false) }\n"
     "    }",
     "    var confirmDissolve by remember { mutableStateOf(false) }\n"
     "    val chatSurfaceId = remember { \"half-\" + System.nanoTime() } // [59v41]\n"
     "    DisposableEffect(chatSurfaceId) {\n"
     "        WatchRoomManager.setChatVisible(true, chatSurfaceId)\n"
     "        onDispose { WatchRoomManager.setChatVisible(false, chatSurfaceId) }\n"
     "    }",
     1),
    ("横屏未读表面",
     "    DisposableEffect(state.roomCode, controlsVisible, sidesVisible, chatCollapsed) {\n"
     "        WatchRoomManager.setChatVisible(!controlsVisible && sidesVisible && !chatCollapsed)\n"
     "        onDispose { WatchRoomManager.setChatVisible(false) }\n"
     "    }",
     "    val chatSurfaceId = remember { \"overlay-\" + System.nanoTime() } // [59v41]\n"
     "    LaunchedEffect(chatSurfaceId, controlsVisible, sidesVisible, chatCollapsed) {\n"
     "        WatchRoomManager.setChatVisible(\n"
     "            !controlsVisible && sidesVisible && !chatCollapsed,\n"
     "            chatSurfaceId,\n"
     "        )\n"
     "    }\n"
     "    DisposableEffect(chatSurfaceId) {\n"
     "        onDispose { WatchRoomManager.setChatVisible(false, chatSurfaceId) } // [59v41]\n"
     "    }",
     1),
    ("横屏聊天变淡禁用",
     "                WatchChatList(\n"
     "                    state = state,\n"
     "                    compact = true,\n"
     "                    overlay = true,\n"
     "                    modifier = Modifier\n"
     "                        .weight(1f)\n"
     "                        .fillMaxWidth(),\n"
     "                )",
     "                WatchChatList(\n"
     "                    state = state,\n"
     "                    compact = true,\n"
     "                    overlay = true,\n"
     "                    enabled = !controlsVisible, // [59v41] 变淡时真禁用语音点按与滚动\n"
     "                    modifier = Modifier\n"
     "                        .weight(1f)\n"
     "                        .fillMaxWidth(),\n"
     "                )",
     1),
    ("横屏成员变淡禁用",
     "                    Spacer(Modifier.height(8.dp))\n"
     "                    WatchMemberList(\n"
     "                        state = state,\n"
     "                        modifier = Modifier\n"
     "                            .weight(1f)\n"
     "                            .fillMaxWidth(),\n"
     "                    )",
     "                    Spacer(Modifier.height(8.dp))\n"
     "                    WatchMemberList(\n"
     "                        state = state,\n"
     "                        enabled = !controlsVisible, // [59v41] 变淡时转房主真禁用\n"
     "                        modifier = Modifier\n"
     "                            .weight(1f)\n"
     "                            .fillMaxWidth(),\n"
     "                    )",
     1),
    ("横屏成员拖动变淡禁用",
     "                    .pointerInput(Unit) {\n"
     "                        // [59v17] 整个成员区右划 28dp 就收起，避免贴右边缘划不出 56dp。\n"
     "                        var totalX = 0f\n"
     "                        detectHorizontalDragGestures(\n"
     "                            onDragStart = { totalX = 0f },\n"
     "                            onHorizontalDrag = { change, dragAmount ->\n"
     "                                change.consume()\n"
     "                                totalX += dragAmount\n"
     "                                if (totalX > 28.dp.toPx()) membersCollapsed = true\n"
     "                            },\n"
     "                        )\n"
     "                    },",
     "                    .pointerInput(controlsVisible) { // [59v41] 变淡时拖动真禁用\n"
     "                        // [59v17] 整个成员区右划 28dp 就收起，避免贴右边缘划不出 56dp。\n"
     "                        var totalX = 0f\n"
     "                        detectHorizontalDragGestures(\n"
     "                            onDragStart = { totalX = 0f },\n"
     "                            onHorizontalDrag = { change, dragAmount ->\n"
     "                                if (!controlsVisible) { // [59v41]\n"
     "                                    change.consume()\n"
     "                                    totalX += dragAmount\n"
     "                                    if (totalX > 28.dp.toPx()) membersCollapsed = true\n"
     "                                }\n"
     "                            },\n"
     "                        )\n"
     "                    },",
     1),
]
PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"] += [
    ("成员列表禁用参数",
     "private fun WatchMemberList(state: WatchRoomState, modifier: Modifier = Modifier) {\n"
     "    LazyColumn(\n"
     "        modifier = modifier,",
     "private fun WatchMemberList(\n"
     "    state: WatchRoomState,\n"
     "    modifier: Modifier = Modifier,\n"
     "    enabled: Boolean = true, // [59v41]\n"
     ") {\n"
     "    LazyColumn(\n"
     "        modifier = modifier,\n"
     "        userScrollEnabled = enabled, // [59v41]",
     1),
    ("成员行传禁用",
     "            WatchMemberRow(state = state, member = member)",
     "            WatchMemberRow(state = state, member = member, enabled = enabled) // [59v41]",
     1),
    ("成员行签名",
     "private fun WatchMemberRow(state: WatchRoomState, member: WatchMember) {",
     "private fun WatchMemberRow(\n"
     "    state: WatchRoomState,\n"
     "    member: WatchMember,\n"
     "    enabled: Boolean = true, // [59v41]\n"
     ") {",
     1),
    ("成员状态真实",
     "                text = memberStatusText(member),",
     "                text = memberStatusText(state, member), // [59v41]",
     1),
    ("转房主禁用",
     "            TextButton(onClick = { WatchRoomManager.transferOwner(member.memberId) }) {",
     "            TextButton(\n"
     "                onClick = { WatchRoomManager.transferOwner(member.memberId) },\n"
     "                enabled = enabled, // [59v41]\n"
     "            ) {",
     1),
    ("房主状态文案真实",
     "private fun memberStatusText(member: WatchMember): String {\n"
     "    if (member.isOwner) return \"房主 · 播放中\" // [59v25]",
     "private fun memberStatusText(state: WatchRoomState, member: WatchMember): String { // [59v41]\n"
     "    if (member.isOwner) { // [59v41] 按真实连接/播放状态显示\n"
     "        return when {\n"
     "            !member.online -> \"房主 · 已离线\"\n"
     "            state.playback == null -> \"房主 · 等待选剧\"\n"
     "            state.playback.playing -> \"房主 · 播放中\"\n"
     "            else -> \"房主 · 已暂停\"\n"
     "        }\n"
     "    }",
     1),
    ("聊天列表禁用与暂停状态",
     "    lobbyStyle: Boolean = false, // [59v37] 仅大厅消息字号收小，半屏/抽屉/全屏不变\n"
     "    modifier: Modifier = Modifier,\n"
     ") {\n"
     "    val context = LocalContext.current\n"
     "    val listState = rememberLazyListState()\n"
     "    var playingVoiceId by remember { mutableStateOf(\"\") }\n"
     "    var voicePlayer by remember { mutableStateOf<MediaPlayer?>(null) }",
     "    lobbyStyle: Boolean = false, // [59v37] 仅大厅消息字号收小，半屏/抽屉/全屏不变\n"
     "    modifier: Modifier = Modifier,\n"
     "    enabled: Boolean = true, // [59v41] 横屏变淡时真禁用\n"
     ") {\n"
     "    val context = LocalContext.current\n"
     "    val listState = rememberLazyListState()\n"
     "    var playingVoiceId by remember { mutableStateOf(\"\") }\n"
     "    var pausedVoiceId by remember { mutableStateOf(\"\") } // [59v41] 语音真暂停可续播\n"
     "    var voicePlayer by remember { mutableStateOf<MediaPlayer?>(null) }\n"
     "    var voicePlayFile by remember { mutableStateOf<File?>(null) } // [59v41] 唯一缓存名且播完清理\n"
     "    val voiceCacheSuffix = remember { System.nanoTime().toString() } // [59v41]",
     1),
    ("语音播放释放清理",
     "    DisposableEffect(Unit) {\n"
     "        onDispose {\n"
     "            runCatching { voicePlayer?.release() }\n"
     "            voicePlayer = null\n"
     "            abandonDuck()\n"
     "        }\n"
     "    }\n"
     "    fun stopVoice() {\n"
     "        runCatching { voicePlayer?.stop() }\n"
     "        runCatching { voicePlayer?.release() }\n"
     "        voicePlayer = null\n"
     "        playingVoiceId = \"\"\n"
     "        abandonDuck()\n"
     "    }",
     "    DisposableEffect(Unit) {\n"
     "        onDispose {\n"
     "            runCatching { voicePlayer?.release() }\n"
     "            voicePlayer = null\n"
     "            runCatching { voicePlayFile?.delete() } // [59v41]\n"
     "            voicePlayFile = null\n"
     "            abandonDuck()\n"
     "        }\n"
     "    }\n"
     "    fun stopVoice() {\n"
     "        runCatching { voicePlayer?.stop() }\n"
     "        runCatching { voicePlayer?.release() }\n"
     "        voicePlayer = null\n"
     "        playingVoiceId = \"\"\n"
     "        pausedVoiceId = \"\" // [59v41]\n"
     "        runCatching { voicePlayFile?.delete() } // [59v41]\n"
     "        voicePlayFile = null\n"
     "        abandonDuck()\n"
     "    }",
     1),
    ("语音真暂停与启动失败释放",
     "    fun toggleVoice(chat: WatchChat) {\n"
     "        if (chat.audioBase64.isEmpty()) return\n"
     "        if (playingVoiceId == chat.id) {\n"
     "            stopVoice()\n"
     "            return\n"
     "        }\n"
     "        stopVoice()\n"
     "        runCatching {\n"
     "            val file = File(context.cacheDir, \"watch_voice_play.amr\")",
     "    fun toggleVoice(chat: WatchChat) {\n"
     "        if (!enabled || chat.audioBase64.isEmpty()) return // [59v41]\n"
     "        if (playingVoiceId == chat.id && voicePlayer != null) { // [59v41] 真暂停/续播，不从头\n"
     "            if (pausedVoiceId == chat.id) {\n"
     "                requestDuck()\n"
     "                runCatching { voicePlayer?.start() }.onFailure { stopVoice() }\n"
     "                if (voicePlayer != null) pausedVoiceId = \"\"\n"
     "            } else {\n"
     "                runCatching { voicePlayer?.pause() }\n"
     "                pausedVoiceId = chat.id\n"
     "                abandonDuck()\n"
     "            }\n"
     "            return\n"
     "        }\n"
     "        stopVoice()\n"
     "        var createdPlayer: MediaPlayer? = null // [59v41] 启动失败也要释放未赋值实例\n"
     "        runCatching {\n"
     "            val file = File(context.cacheDir, \"watch_voice_play_\" + voiceCacheSuffix + \".amr\") // [59v41]",
     1),
    ("语音文件记录",
     "            file.writeBytes(Base64.decode(chat.audioBase64, Base64.DEFAULT))\n"
     "            val player = MediaPlayer()",
     "            file.writeBytes(Base64.decode(chat.audioBase64, Base64.DEFAULT))\n"
     "            voicePlayFile = file // [59v41]\n"
     "            val player = MediaPlayer()\n"
     "            createdPlayer = player // [59v41]",
     1),
    ("语音完成清理",
     "            player.setOnCompletionListener {\n"
     "                runCatching { it.release() }\n"
     "                if (voicePlayer === it) voicePlayer = null\n"
     "                if (playingVoiceId == chat.id) playingVoiceId = \"\"\n"
     "                abandonDuck()\n"
     "            }\n"
     "            player.setOnErrorListener { mp, _, _ ->\n"
     "                runCatching { mp.release() }\n"
     "                if (voicePlayer === mp) voicePlayer = null\n"
     "                if (playingVoiceId == chat.id) playingVoiceId = \"\"\n"
     "                abandonDuck()\n"
     "                true\n"
     "            }",
     "            player.setOnCompletionListener {\n"
     "                runCatching { it.release() }\n"
     "                if (voicePlayer === it) voicePlayer = null\n"
     "                if (playingVoiceId == chat.id) playingVoiceId = \"\"\n"
     "                if (pausedVoiceId == chat.id) pausedVoiceId = \"\" // [59v41]\n"
     "                runCatching { voicePlayFile?.delete() } // [59v41]\n"
     "                voicePlayFile = null\n"
     "                abandonDuck()\n"
     "            }\n"
     "            player.setOnErrorListener { mp, _, _ ->\n"
     "                runCatching { mp.release() }\n"
     "                if (voicePlayer === mp) voicePlayer = null\n"
     "                if (playingVoiceId == chat.id) playingVoiceId = \"\"\n"
     "                if (pausedVoiceId == chat.id) pausedVoiceId = \"\" // [59v41]\n"
     "                runCatching { voicePlayFile?.delete() } // [59v41]\n"
     "                voicePlayFile = null\n"
     "                abandonDuck()\n"
     "                true\n"
     "            }",
     1),
    ("语音启动失败释放实例",
     "            player.prepare()\n"
     "            voicePlayer = player\n"
     "            playingVoiceId = chat.id\n"
     "            requestDuck()\n"
     "            player.start()\n"
     "        }.onFailure {\n"
     "            stopVoice()\n"
     "        }",
     "            player.prepare()\n"
     "            voicePlayer = player\n"
     "            playingVoiceId = chat.id\n"
     "            pausedVoiceId = \"\" // [59v41]\n"
     "            requestDuck()\n"
     "            player.start()\n"
     "        }.onFailure {\n"
     "            runCatching { createdPlayer?.release() } // [59v41] 未赋值实例不泄漏\n"
     "            if (voicePlayer === createdPlayer) voicePlayer = null\n"
     "            playingVoiceId = \"\"\n"
     "            pausedVoiceId = \"\"\n"
     "            runCatching { voicePlayFile?.delete() }\n"
     "            voicePlayFile = null\n"
     "            abandonDuck()\n"
     "        }",
     1),
    ("聊天满百滚底",
     "    LaunchedEffect(state.chats.size) {\n"
     "        if (state.chats.isNotEmpty()) {\n"
     "            listState.animateScrollToItem(state.chats.lastIndex)\n"
     "        }\n"
     "    }",
     "    // [59v41] 满 100 条时 size 不变，按最后一条 id/seq 触发滚底。\n"
     "    LaunchedEffect(state.chats.lastOrNull()?.id, state.chats.lastOrNull()?.seq) {\n"
     "        if (state.chats.isNotEmpty()) {\n"
     "            listState.animateScrollToItem(state.chats.lastIndex)\n"
     "        }\n"
     "    }",
     1),
    ("聊天列表滚动禁用",
     "    LazyColumn(\n"
     "        state = listState,\n"
     "        modifier = modifier,",
     "    LazyColumn(\n"
     "        state = listState,\n"
     "        modifier = modifier,\n"
     "        userScrollEnabled = enabled, // [59v41]",
     1),
    ("语音气泡禁用",
     "                    modifier = if (chat.kind == \"voice\" && chat.audioBase64.isNotEmpty()) {\n"
     "                        Modifier.clickable { toggleVoice(chat) }\n"
     "                    } else {",
     "                    modifier = if (chat.kind == \"voice\" && chat.audioBase64.isNotEmpty()) {\n"
     "                        Modifier.clickable(enabled = enabled) { toggleVoice(chat) } // [59v41]\n"
     "                    } else {",
     1),
    ("语音暂停文案",
     "                        val playing = playingVoiceId == chat.id",
     "                        val playing = playingVoiceId == chat.id && pausedVoiceId != chat.id // [59v41]",
     1),
    ("语音暂停状态文案",
     "                                } else if (playing) {\n"
     "                                    \"正在播放，点按暂停\"\n"
     "                                } else {",
     "                                } else if (playing) {\n"
     "                                    \"正在播放，点按暂停\"\n"
     "                                } else if (pausedVoiceId == chat.id) { // [59v41]\n"
     "                                    \"已暂停，点按继续\"\n"
     "                                } else {",
     1),
]
PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"] += [
    ("草稿跨房与聊天错误",
     "    val context = LocalContext.current\n"
     "    var text by rememberSaveable { mutableStateOf(\"\") }",
     "    val context = LocalContext.current\n"
     "    val roomState by WatchRoomManager.state.collectAsState() // [59v41]\n"
     "    var text by rememberSaveable(roomState.roomCode) { mutableStateOf(\"\") } // [59v41] 草稿不跨房",
     1),
]
PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"] += [
    ("聊天错误显示状态",
     "    var voiceStatus by remember { mutableStateOf(\"\") }",
     "    var voiceStatus by remember { mutableStateOf(\"\") }\n"
     "    val displayStatus = voiceStatus.ifEmpty { roomState.chatError.orEmpty() } // [59v41] 半屏/横屏可见\n"
     "    LaunchedEffect(roomState.chatDraftRestoreSeq) { // [59v41] 限流被拒文字恢复\n"
     "        if (roomState.chatDraftRestoreSeq > 0L && text.isEmpty() &&\n"
     "            roomState.chatDraftRestore.isNotEmpty()\n"
     "        ) {\n"
     "            text = roomState.chatDraftRestore\n"
     "        }\n"
     "    }",
     1),
    ("录音唯一缓存与上限标记",
     "    var recorder by remember { mutableStateOf<MediaRecorder?>(null) }\n"
     "    var voiceFile by remember { mutableStateOf<File?>(null) }",
     "    var recorder by remember { mutableStateOf<MediaRecorder?>(null) }\n"
     "    var maxDurationReached by remember { mutableStateOf(false) } // [59v41] 30 秒竞态\n"
     "    val voiceCacheSuffix = remember { System.nanoTime().toString() } // [59v41]\n"
     "    var voiceFile by remember { mutableStateOf<File?>(null) }",
     1),
    ("录音停止上限竞态",
     "        val stopped = runCatching { currentRecorder?.stop() }.isSuccess",
     "        // [59v41] 到达上限时录音器已自停，stop 会抛错但音频有效。\n"
     "        val stopped = maxDurationReached || runCatching { currentRecorder?.stop() }.isSuccess\n"
     "        maxDurationReached = false // [59v41]",
     1),
    ("录音启动禁用与失败释放",
     "    fun startRecording() {\n"
     "        if (recording) return",
     "    fun startRecording() {\n"
     "        if (!enabled || recording) return // [59v41] 横屏变淡时录音真禁用",
     1),
    ("录音实例不泄漏",
     "        runCatching {\n"
     "            val file = File(context.cacheDir, \"watch_voice_record.amr\")\n"
     "            if (file.exists()) file.delete()\n"
     "            @Suppress(\"DEPRECATION\")\n"
     "            val nextRecorder = MediaRecorder()",
     "        var createdRecorder: MediaRecorder? = null // [59v41] 启动失败释放未赋值实例\n"
     "        var createdFile: File? = null // [59v41]\n"
     "        runCatching {\n"
     "            val file = File(context.cacheDir, \"watch_voice_record_\" + voiceCacheSuffix + \".amr\") // [59v41]\n"
     "            createdFile = file // [59v41]\n"
     "            if (file.exists()) file.delete()\n"
     "            @Suppress(\"DEPRECATION\")\n"
     "            val nextRecorder = MediaRecorder()\n"
     "            createdRecorder = nextRecorder // [59v41]",
     1),
    ("录音上限监听",
     "            nextRecorder.setMaxDuration(30_000)",
     "            nextRecorder.setMaxDuration(30_000)\n"
     "            nextRecorder.setOnInfoListener { _, what, _ -> // [59v41]\n"
     "                if (what == MediaRecorder.MEDIA_RECORDER_INFO_MAX_DURATION_REACHED) {\n"
     "                    maxDurationReached = true\n"
     "                    stopRecording()\n"
     "                }\n"
     "            }",
     1),
    ("录音启动成功清上限标记",
     "            recordStartedAt = System.currentTimeMillis()\n"
     "            recordSeconds = 0\n"
     "            recording = true",
     "            recordStartedAt = System.currentTimeMillis()\n"
     "            recordSeconds = 0\n"
     "            maxDurationReached = false // [59v41]\n"
     "            recording = true",
     1),
    ("录音启动失败清理",
     "        }.onFailure {\n"
     "            releaseRecorder()\n"
     "            recording = false\n"
     "            duckFocus.abandon()\n"
     "            voiceStatus = \"录音启动失败，请检查麦克风\"\n"
     "        }",
     "        }.onFailure {\n"
     "            runCatching { createdRecorder?.release() } // [59v41] 麦克风不被占\n"
     "            if (recorder === createdRecorder) recorder = null\n"
     "            runCatching { createdFile?.delete() } // [59v41]\n"
     "            recording = false\n"
     "            maxDurationReached = false // [59v41]\n"
     "            duckFocus.abandon()\n"
     "            voiceStatus = \"录音启动失败，请检查麦克风\"\n"
     "        }",
     1),
    ("横屏表情禁用",
     "                                    .size(44.dp)\n"
     "                                    .clip(CircleShape)\n"
     "                                    .clickable {\n"
     "                                        WatchRoomManager.sendChat(\"emoji\", emoji)\n"
     "                                        showEmoji = false\n"
     "                                    },",
     "                                    .size(44.dp)\n"
     "                                    .clip(CircleShape)\n"
     "                                    .clickable(enabled = enabled) { // [59v41]\n"
     "                                        if (WatchRoomManager.sendChat(\"emoji\", emoji)) {\n"
     "                                            showEmoji = false // [59v41] 失败保留表情面板\n"
     "                                        }\n"
     "                                    },",
     1),
    ("胶囊表情禁用",
     "                                    .size(40.dp)\n"
     "                                    .clip(CircleShape)\n"
     "                                    .clickable {\n"
     "                                        WatchRoomManager.sendChat(\"emoji\", emoji)\n"
     "                                        showEmoji = false\n"
     "                                    },",
     "                                    .size(40.dp)\n"
     "                                    .clip(CircleShape)\n"
     "                                    .clickable(enabled = enabled) { // [59v41]\n"
     "                                        if (WatchRoomManager.sendChat(\"emoji\", emoji)) {\n"
     "                                            showEmoji = false // [59v41]\n"
     "                                        }\n"
     "                                    },",
     1),
    ("非紧凑表情禁用",
     "                    TextButton(\n"
     "                        onClick = { WatchRoomManager.sendChat(\"emoji\", emoji) },\n"
     "                        contentPadding = androidx.compose.foundation.layout.PaddingValues(",
     "                    TextButton(\n"
     "                        onClick = { WatchRoomManager.sendChat(\"emoji\", emoji) },\n"
     "                        enabled = enabled, // [59v41]\n"
     "                        contentPadding = androidx.compose.foundation.layout.PaddingValues(",
     1),
    ("紧凑表情禁用",
     "                    TextButton(\n"
     "                        onClick = { WatchRoomManager.sendChat(\"emoji\", emoji) },\n"
     "                        modifier = Modifier.size(38.dp),",
     "                    TextButton(\n"
     "                        onClick = { WatchRoomManager.sendChat(\"emoji\", emoji) },\n"
     "                        enabled = enabled, // [59v41]\n"
     "                        modifier = Modifier.size(38.dp),",
     1),
    ("非胶囊发送禁用",
     "                enabled = text.isNotBlank(),\n"
     "                modifier = Modifier.height(if (compact) 42.dp else 48.dp),",
     "                enabled = enabled && text.isNotBlank(), // [59v41]\n"
     "                modifier = Modifier.height(if (compact) 42.dp else 48.dp),",
     1),
    ("横屏错误显示",
     "            if (voiceStatus.isNotEmpty() && !recording) {",
     "            if (displayStatus.isNotEmpty() && !recording) { // [59v41]",
     1),
    ("错误文本显示",
     "                        text = voiceStatus,",
     "                        text = displayStatus, // [59v41]",
     1),
    ("胶囊与抽屉错误显示",
     "            if (voiceStatus.isNotEmpty()) {",
     "            if (displayStatus.isNotEmpty()) { // [59v41]",
     1),
    ("抽屉错误显示",
     "        if (voiceStatus.isNotEmpty()) {",
     "        if (displayStatus.isNotEmpty()) { // [59v41]",
     1),
    ("胶囊与抽屉错误文本",
     "                    text = voiceStatus,",
     "                    text = displayStatus, // [59v41]",
     1),
    ("抽屉错误文本",
     "                text = voiceStatus,",
     "                text = displayStatus, // [59v41]",
     1),
]

PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/player/PlaybackController.kt"] = [
    ("集尾完成不抢跑",
     "    fun onPlaybackCompleted() {\n"
     "        if (!st.skipEndPending) return",
     "    fun onPlaybackCompleted() { // [59v41]\n"
     "        if (WatchRoomManager.isMemberLocked()) return // [59v41] 成员集尾不自动下一集，等房主\n"
     "        if (!st.skipEndPending) return",
     1),
    ("手动相邻集成员不抢",
     "    fun playAdjacentEpisode(forward: Boolean) {\n"
     "        st = st.consumeSkipEnd()",
     "    fun playAdjacentEpisode(forward: Boolean) {\n"
     "        if (WatchRoomManager.isMemberLocked()) return // [59v41]\n"
     "        st = st.consumeSkipEnd()",
     1),
    ("近集尾不抢跑",
     "    fun onNearEndProgress(positionMs: Long, durationMs: Long) {\n"
     "        if (!st.skipEndPending) return",
     "    fun onNearEndProgress(positionMs: Long, durationMs: Long) {\n"
     "        if (WatchRoomManager.isMemberLocked()) return // [59v41] 成员近集尾不提前跳集\n"
     "        if (!st.skipEndPending) return",
     1),
]

PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/ui/DetailViewModel.kt"] = [
    ("待跟随带年份",
     "        val episodeIndex: Int,\n"
     "        val episodeName: String,\n"
     "    )",
     "        val episodeIndex: Int,\n"
     "        val episodeName: String,\n"
     "        val year: Int = 0, // [59v41] 同名回落验年份，年份不可得不误杀\n"
     "    )",
     1),
    ("解析年份一",
     "                episodeName = bundle.getString(WatchRoomManager.EXTRA_WATCH_EPISODE_NAME, \"\").orEmpty(),\n"
     "            )\n"
     "        } else {",
     "                episodeName = bundle.getString(WatchRoomManager.EXTRA_WATCH_EPISODE_NAME, \"\").orEmpty(),\n"
     "                year = bundle.getInt(WatchRoomManager.EXTRA_WATCH_YEAR, 0), // [59v41]\n"
     "            )\n"
     "        } else {",
     1),
    ("解析年份二",
     "            episodeName = bundle.getString(WatchRoomManager.EXTRA_WATCH_EPISODE_NAME, \"\").orEmpty(),\n"
     "        )\n"
     "        watchFallbackTried = false // [59v31] 切集/换剧后回落标志不能残留",
     "            episodeName = bundle.getString(WatchRoomManager.EXTRA_WATCH_EPISODE_NAME, \"\").orEmpty(),\n"
     "            year = bundle.getInt(WatchRoomManager.EXTRA_WATCH_YEAR, 0), // [59v41]\n"
     "        )\n"
     "        watchFallbackTried = false // [59v31] 切集/换剧后回落标志不能残留",
     1),
    ("同名验年份",
     "        // [59v23] 同名回落候选：剧名一致就接受，在候选线路里找同一集。\n"
     "        val sameTitle = pending.title.isNotEmpty() && info.name?.trim() == pending.title.trim()",
     "        // [59v23] 同名回落候选：剧名一致就接受，在候选线路里找同一集。\n"
     "        // [59v41] 年份两边都可得时必须一致；任一不可得不误杀。\n"
     "        val yearMatches = pending.year <= 0 || info.year <= 0 || pending.year == info.year\n"
     "        val sameTitle = pending.title.isNotEmpty() && info.name?.trim() == pending.title.trim() && yearMatches",
     1),
    ("候选验年份",
     "        val fresh = videos.filter {\n"
     "            !it.id.isNullOrEmpty() && it.name?.trim() == searchTitle\n"
     "                    && !usedSourceKeys.contains(it.sourceKey)\n"
     "                    && it.sourceKey != sourceKey\n"
     "        }.filter { candidateKeys.add(candidateKey(it)) }",
     "        val fresh = videos.filter {\n"
     "            !it.id.isNullOrEmpty() && it.name?.trim() == searchTitle\n"
     "                    && !usedSourceKeys.contains(it.sourceKey)\n"
     "                    && it.sourceKey != sourceKey\n"
     "                    // [59v41] 一起看回落候选年份可得时校验，不可得不误杀。\n"
     "                    && ((pendingWatchRoom?.year ?: 0) <= 0 || it.year <= 0 ||\n"
     "                        it.year == pendingWatchRoom?.year)\n"
     "        }.filter { candidateKeys.add(candidateKey(it)) }",
     1),
]

PATCHES41["avbox/app/src/main/java/com/github/avbox/osc/ui/DetailScreen.kt"] = [
    ("返回与键盘 import",
     "import com.github.avbox.osc.player.WatchRoomManager // [59v1]",
     "import androidx.activity.compose.BackHandler // [59v41]\n"
     "import androidx.compose.foundation.layout.imePadding // [59v41]\n"
     "import com.github.avbox.osc.player.WatchRoomManager // [59v1]",
     1),
    ("抽屉退房不自弹",
     "    LaunchedEffect(watchRoomState.panelRequested) { // [59v1]\n"
     "        if (watchRoomState.panelRequested) {\n"
     "            roomPanelOpen = true\n"
     "            WatchRoomManager.clearPanelRequest()\n"
     "        }\n"
     "    }",
     "    LaunchedEffect(watchRoomState.panelRequested) { // [59v1]\n"
     "        if (watchRoomState.panelRequested && watchRoomState.inRoom) { // [59v41]\n"
     "            roomPanelOpen = true\n"
     "            WatchRoomManager.clearPanelRequest()\n"
     "        }\n"
     "    }\n"
     "    // [59v41] 退房或半屏面板接管时关抽屉，免得退房后自弹、过渡双表面。\n"
     "    LaunchedEffect(watchRoomState.inRoom, halfActive, watchRoomState.playback != null) {\n"
     "        if (!watchRoomState.inRoom || (halfActive && watchRoomState.playback != null)) {\n"
     "            roomPanelOpen = false\n"
     "        }\n"
     "    }\n"
     "    BackHandler(enabled = roomPanelOpen && !full) { roomPanelOpen = false } // [59v41] 返回先关抽屉",
     1),
    ("抽屉单表面",
     "            if (watchRoomState.inRoom && roomPanelOpen && !(halfActive && watchRoomState.playback != null)) { // [59v1][59v27] 半屏播放中下方已是观影室面板，不再叠抽屉",
     "            if (watchRoomState.inRoom && roomPanelOpen && !(halfScreen && watchRoomState.playback != null)) { // [59v1][59v27][59v41] 半屏及过渡期只留半屏面板，不叠抽屉双录音/双播放",
     1),
    ("抽屉键盘外层",
     "                    Box(\n"
     "                        modifier = Modifier\n"
     "                            .align(Alignment.BottomCenter)\n"
     "                            .fillMaxWidth()\n"
     "                            .fillMaxHeight(0.62f)\n"
     "                            .padding(horizontal = 12.dp, vertical = 12.dp),\n"
     "                    ) {",
     "                    Box(\n"
     "                        modifier = Modifier\n"
     "                            .align(Alignment.BottomCenter)\n"
     "                            .fillMaxWidth()\n"
     "                            .imePadding() // [59v41] 键盘在抽屉外层避让，面板不被压扁\n"
     "                            .fillMaxHeight(0.62f)\n"
     "                            .padding(horizontal = 12.dp, vertical = 12.dp),\n"
     "                    ) {",
     1),
]

REQUIRED41 = {
    "avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt": [
        "[59v41]", "visibilityConfirmed", "clearLocalRoom(message)",
        "chatVisibleSurfaces", "shouldDelayPreparingPublish",
    ],
    "avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt": [
        "[59v41]", "cancelPublicRooms", "displayStatus", "pausedVoiceId",
        "userScrollEnabled = enabled",
    ],
    "avbox/app/src/main/java/com/github/avbox/osc/player/PlaybackController.kt": [
        "[59v41]", "isMemberLocked",
    ],
    "avbox/app/src/main/java/com/github/avbox/osc/ui/DetailViewModel.kt": [
        "[59v41]", "EXTRA_WATCH_YEAR", "yearMatches",
    ],
    "avbox/app/src/main/java/com/github/avbox/osc/ui/DetailScreen.kt": [
        "[59v41]", "BackHandler", "imePadding",
    ],
}

for rel41, patches41 in PATCHES41.items():
    path41 = pathlib.Path(rel41)
    if not path41.is_file():
        die41("缺失文件 " + rel41)
    text41 = path41.read_text(encoding="utf-8")
    if "[59v41]" in text41:
        for token41 in REQUIRED41[rel41]:
            if token41 not in text41:
                die41(rel41 + " 已有 [59v41] 但缺 " + token41)
        print("[59v41] 已应用，跳过 " + rel41)
        continue
    for label41, old41, new41, expected41 in patches41:
        count41 = text41.count(old41)
        if count41 != expected41:
            die41(rel41 + " " + label41 + " 锚点异常（期望 " + str(expected41) +
                  "，实际 " + str(count41) + "）")
        text41 = text41.replace(old41, new41)
    if rel41.endswith("WatchRoomUi.kt"):
        # [59v41] 五处文字发送：成功才清输入框，失败保留。
        text41, replaced41 = re.subn(
            r'([ ]*)WatchRoomManager\.sendChat\("text", text\)\n[ ]*text = ""',
            r'\1if (WatchRoomManager.sendChat("text", text)) text = "" // [59v41] 失败保留输入',
            text41,
        )
        if replaced41 != 5:
            die41(rel41 + " 文字发送锚点异常（期望 5，实际 " + str(replaced41) + "）")
    for token41 in REQUIRED41[rel41]:
        if token41 not in text41:
            die41(rel41 + " 写入后缺 " + token41)
    path41.write_text(text41, encoding="utf-8")
    print("[59v41] patched " + rel41)
print("[59v41] OK")
PYEOF41

# [59v42] 修一起看全屏浮层被 v41 修没：守卫 halfScreen 进全屏不清零，半屏起播进全屏浮层永不组合；恢复 halfActive（进全屏为 false），半屏/过渡期仍只留半屏面板不叠双表面。
python3 - <<'PYEOF42'
import pathlib, sys
def die42(m):
    print("[59v42] ERROR " + m, file=sys.stderr); sys.exit(1)
P42 = "avbox/app/src/main/java/com/github/avbox/osc/ui/DetailScreen.kt"
f42 = pathlib.Path(P42)
if not f42.is_file():
    die42("缺失文件 " + P42)
s42 = f42.read_text(encoding="utf-8")
OLD42 = "            if (watchRoomState.inRoom && roomPanelOpen && !(halfScreen && watchRoomState.playback != null)) { // [59v1][59v27][59v41] 半屏及过渡期只留半屏面板，不叠抽屉双录音/双播放"
NEW42 = "            if (watchRoomState.inRoom && roomPanelOpen && !(halfActive && watchRoomState.playback != null)) { // [59v1][59v27][59v41][59v42] 半屏只留半屏面板，进全屏 halfActive 为 false 浮层正常"
if "[59v42]" in s42:
    if s42.count(NEW42) != 1 or OLD42 in s42:
        die42("已有 [59v42] 但守卫形态异常")
    print("[59v42] 已应用，跳过 " + P42)
else:
    n42 = s42.count(OLD42)
    if n42 != 1:
        die42("全屏浮层守卫锚点异常（期望 1，实际 " + str(n42) + "）")
    s42 = s42.replace(OLD42, NEW42, 1)
    if s42.count(NEW42) != 1 or OLD42 in s42:
        die42("写入后守卫校验失败")
    f42.write_text(s42, encoding="utf-8")
    print("[59v42] patched " + P42)
print("[59v42] OK")
PYEOF42


# [59v43] 拍一拍 + 约看：全屏右下 + 弹成员面板（拍一拍/静音/勿扰，本人不带拍一拍）；
# 邀请链接带邀请人/时间/房码/密码，凭证本机存、点通知/邀请先进大厅；约胶囊只约的人可见；
# 勿扰按房间会话不持久，单人静音 + 全局月亮两层；拍一拍后端定向 5 秒 1 次、接收端短震 +
# 应用内胶囊 2 秒、待领随快照下发、开成员列表即清；约从最后停播位置起播；本地 WorkManager
# 提醒 + 一起看提醒渠道，进 App 扫一次、24 小时内过期补发站内卡、超 24 小时标过期。
# 不做：厂商 Push 保活、精确闹钟、离线拍一拍补发到锁屏、跨房间续约、硬性 2 人上限。
python3 - <<'PYEOF43'
import pathlib, sys
def die43(m):
    print("[59v43] ERROR " + m, file=sys.stderr); sys.exit(1)
def load43(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die43("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep43(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die43(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save43(path, text, required):
    for token in required:
        if token not in text:
            die43("写入后缺 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
p43, m43 = load43(MGR)
if "[59v43]" in m43:
    for tok43 in ["WatchNudge", "WatchSchedule", "sendNudge", "room.nudge", "setDnd", "createSchedule", "WatchRoomReminderWorker", "VIBRATE"]:
        if tok43 not in m43:
            die43(MGR + " 已有 [59v43] 但缺 " + tok43)
    print("[59v43] 已应用，跳过 " + MGR)
else:
    m43 = rep43(m43, "Manager imports",
        "import android.widget.Toast\n",
        "import android.app.NotificationChannel\n"
        "import android.app.NotificationManager\n"
        "import android.app.PendingIntent\n"
        "import android.os.Build\n"
        "import android.os.VibrationEffect\n"
        "import android.os.Vibrator\n"
        "import android.os.VibratorManager\n"
        "import android.widget.Toast\n"
        "import androidx.core.app.NotificationCompat\n"
        "import androidx.work.CoroutineWorker\n"
        "import androidx.work.ExistingWorkPolicy\n"
        "import androidx.work.OneTimeWorkRequestBuilder\n"
        "import androidx.work.WorkManager\n"
        "import androidx.work.WorkerParameters\n"
        "import androidx.work.workDataOf\n"
        "import java.text.SimpleDateFormat\n"
        "import java.util.Calendar\n"
        "import java.util.Date\n"
        "import java.util.Locale\n")
    m43 = rep43(m43, "WatchMember dnd",
        "    val positionMs: Long,\n"
        "    val durationMs: Long,\n"
        "    val error: String?,\n"
        ")\n",
        "    val positionMs: Long,\n"
        "    val durationMs: Long,\n"
        "    val error: String?,\n"
        "    val dnd: Boolean = false, // [59v43] 勿扰，经 member.status 广播\n"
        ")\n"
        "\n"
        "data class WatchNudge( // [59v43] 拍一拍\n"
        "    val id: String,\n"
        "    val fromMemberId: String,\n"
        "    val fromNickname: String,\n"
        "    val serverTimeMs: Long,\n"
        ")\n"
        "\n"
        "data class WatchSchedule( // [59v43] 约看\n"
        "    val id: String,\n"
        "    val proposerId: String,\n"
        "    val proposerNickname: String,\n"
        "    val targetId: String,\n"
        "    val targetNickname: String,\n"
        "    val scheduledAtMs: Long,\n"
        "    val episodeIndex: Int,\n"
        "    val title: String,\n"
        "    val vodId: String,\n"
        "    val status: String,\n"
        "    val createdAt: Long,\n"
        ") {\n"
        "    val isActive: Boolean get() = status == \"pending\" || status == \"confirmed\"\n"
        "}\n")
    m43 = rep43(m43, "WatchRoomState v43 fields",
        "    val chatDraftRestoreSeq: Long = 0L, // [59v41]\n",
        "    val chatDraftRestoreSeq: Long = 0L, // [59v41]\n"
        "    val pendingNudges: List<WatchNudge> = emptyList(), // [59v43] 待领拍一拍\n"
        "    val schedules: List<WatchSchedule> = emptyList(), // [59v43] 约看，只含与本人有关的\n"
        "    val nudgeBanner: WatchNudge? = null, // [59v43] 顶部应用内胶囊，2 秒\n"
        "    val dndEnabled: Boolean = false, // [59v43] 本房勿扰，不持久\n"
        "    val mutedMemberIds: Set<String> = emptySet(), // [59v43] 本房单人静音，不持久\n"
        "    val scheduleNotice: String? = null, // [59v43] 24 小时内过期未提醒的站内卡\n"
        "    val inviteCode: String = \"\", // [59v43] 邀请链接带入的房码\n"
        "    val inviteAutoJoin: Boolean = false, // [59v43] 本机已有凭证才自动进房\n"
        "    val inviterNickname: String = \"\", // [59v43] 邀请人\n")
    m43 = rep43(m43, "Manager consts",
        "    private const val KEY_DESCRIPTION = \"description\" // [59v41]\n",
        "    private const val KEY_DESCRIPTION = \"description\" // [59v41]\n"
        "    private const val KEY_LAST_POS = \"last_pos_\" // [59v43] 约看从最后停播位置起播\n"
        "    private const val KEY_REMINDED = \"reminded_\" // [59v43] 已提醒过的约定\n"
        "    private const val KEY_INVITE_CRED = \"invite_cred_\" // [59v43] 本机存的邀请凭证（房码 -> 密码）\n")
    m43 = rep43(m43, "Manager volatile v43",
        "    @Volatile private var lastBlockToastAt = 0L\n",
        "    @Volatile private var lastBlockToastAt = 0L\n"
        "    @Volatile private var selfDnd = false // [59v43] 本房勿扰，退出清零\n"
        "    @Volatile private var roomPassword = \"\" // [59v43] 本房密码，只放内存，拼邀请链接用\n"
        "    @Volatile private var invitePassword = \"\" // [59v43] 邀请链接带入的密码，只进加入框\n"
        "    @Volatile private var scheduledResumePositionMs: Long? = null // [59v43] 约看起播位置\n"
        "    private val nudgeSentAt = mutableMapOf<String, Long>() // [59v43] 本地拍一拍 5 秒节流\n"
        "    private var nudgeBannerJob: Job? = null // [59v43]\n")
    m43 = rep43(m43, "ensureInit scan",
        "            startPeriodic()\n",
        "            startPeriodic()\n"
        "            scanSchedulesOnEntry(ctx) // [59v43] 进 App 扫一次约定提醒\n")
    m43 = rep43(m43, "createRoom remember password",
        "                    if (password.isNotEmpty()) body.put(\"password\", password.take(64))\n",
        "                    if (password.isNotEmpty()) body.put(\"password\", password.take(64))\n"
        "                    roomPassword = password.take(64) // [59v43] 邀请链接用，本机内存\n")
    m43 = rep43(m43, "createRoom save invite credential",
        "                saveSession(appContext) // [59v41]\n"
        "                json.optJSONObject(\"snapshot\")?.let { applySnapshot(it) }\n",
        "                saveSession(appContext) // [59v41]\n"
        "                saveInviteCredential(appContext, code, password.take(64)) // [59v43] 凭证只发约定两人，本机存\n"
        "                json.optJSONObject(\"snapshot\")?.let { applySnapshot(it) }\n")
    m43 = rep43(m43, "joinRoom remember password",
        "        if (password.isNotEmpty()) payload.put(\"password\", password.take(64))\n"
        "        connect(appContext, code, payload) // [59v41]\n",
        "        if (password.isNotEmpty()) payload.put(\"password\", password.take(64))\n"
        "        roomPassword = password.take(64) // [59v43]\n"
        "        saveInviteCredential(appContext, code, password.take(64)) // [59v43]\n"
        "        connect(appContext, code, payload) // [59v41]\n")
    m43 = rep43(m43, "leaveRoom record last position",
        "    fun leaveRoom() {\n"
        "        val wasInRoom = _state.value.inRoom\n"
        "        if (!wasInRoom) return\n",
        "    fun leaveRoom() {\n"
        "        val wasInRoom = _state.value.inRoom\n"
        "        if (!wasInRoom) return\n"
        "        recordLastPosition() // [59v43] 约看从最后停播位置起播\n")
    m43 = rep43(m43, "dissolveRoom record last position",
        "    fun dissolveRoom() {\n"
        "        if (!_state.value.isOwner) return\n",
        "    fun dissolveRoom() {\n"
        "        if (!_state.value.isOwner) return\n"
        "        recordLastPosition() // [59v43]\n")
    save43(p43, m43, ["[59v43]", "WatchNudge", "WatchSchedule"])
    print("[59v43] patched manager part 1 " + MGR)
print("[59v43] manager part 1 OK")
PYEOF43
python3 - <<'PYEOF43B'
import pathlib, sys
def die43(m):
    print("[59v43] ERROR " + m, file=sys.stderr); sys.exit(1)
def load43(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die43("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep43(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die43(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save43(path, text, required):
    for token in required:
        if token not in text:
            die43("写入后缺 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
p43, m43 = load43(MGR)
if "fun sendNudge(" in m43:
    print("[59v43] 已应用，跳过 manager part 2 " + MGR)
else:
    m43 = rep43(m43, "v43 public api",
        "    fun requestSnapshot() {\n"
        "        send(JSONObject().put(\"type\", \"room.snapshot\"))\n"
        "    }\n",
        "    fun requestSnapshot() {\n"
        "        send(JSONObject().put(\"type\", \"room.snapshot\"))\n"
        "    }\n"
        "\n"
        "    // [59v43] 拍一拍：本人头像不带拍一拍由 UI 拦；这里只拦自己与 5 秒节流。\n"
        "    fun sendNudge(targetMemberId: String): Boolean {\n"
        "        if (targetMemberId.isEmpty() || targetMemberId == _state.value.selfId) return false\n"
        "        if (!_state.value.connected) return false\n"
        "        val nowMs = System.currentTimeMillis()\n"
        "        val last = nudgeSentAt[targetMemberId] ?: 0L\n"
        "        if (nowMs - last < 5000L) {\n"
        "            _state.update { it.copy(chatError = \"拍一拍太快了，5 秒后再试\") }\n"
        "            return false\n"
        "        }\n"
        "        nudgeSentAt[targetMemberId] = nowMs\n"
        "        send(JSONObject().put(\"type\", \"room.nudge\").put(\"targetMemberId\", targetMemberId))\n"
        "        return true\n"
        "    }\n"
        "\n"
        "    fun clearPendingNudges() { // [59v43] 打开成员列表即清待领拍一拍\n"
        "        if (_state.value.pendingNudges.isEmpty()) return\n"
        "        _state.update { it.copy(pendingNudges = emptyList()) }\n"
        "        send(JSONObject().put(\"type\", \"room.nudges_read\"))\n"
        "    }\n"
        "\n"
        "    fun setDnd(context: Context, enabled: Boolean) { // [59v43] 勿扰按房间会话，不持久\n"
        "        ensureInit(context)\n"
        "        selfDnd = enabled\n"
        "        _state.update { it.copy(dndEnabled = enabled) }\n"
        "        sendMemberStatus(error = _state.value.syncError)\n"
        "    }\n"
        "\n"
        "    fun toggleMuteMember(memberId: String) { // [59v43] 单人静音，本房会话内有效\n"
        "        if (memberId.isEmpty() || memberId == _state.value.selfId) return\n"
        "        _state.update { current ->\n"
        "            val muted = current.mutedMemberIds.toMutableSet()\n"
        "            if (!muted.add(memberId)) muted.remove(memberId)\n"
        "            current.copy(mutedMemberIds = muted)\n"
        "        }\n"
        "    }\n"
        "\n"
        "    fun isMemberMuted(memberId: String): Boolean = _state.value.mutedMemberIds.contains(memberId)\n"
        "\n"
        "    fun isNudgeSuppressed(fromMemberId: String): Boolean { // [59v43] 勿扰/静音只记红点\n"
        "        return _state.value.dndEnabled || _state.value.mutedMemberIds.contains(fromMemberId)\n"
        "    }\n"
        "\n"
        "    fun createSchedule(context: Context, targetMemberId: String, scheduledAtMs: Long): Boolean { // [59v43] 约看\n"
        "        ensureInit(context)\n"
        "        val nowMs = System.currentTimeMillis()\n"
        "        if (targetMemberId.isEmpty() || targetMemberId == _state.value.selfId) return false\n"
        "        if (scheduledAtMs <= nowMs + 60_000L || scheduledAtMs > nowMs + 7L * 24L * 60L * 60L * 1000L) {\n"
        "            _state.update { it.copy(chatError = \"只能约未来 7 天内的时间\") }\n"
        "            return false\n"
        "        }\n"
        "        if (!_state.value.connected) return false\n"
        "        send(\n"
        "            JSONObject()\n"
        "                .put(\"type\", \"room.schedule_create\")\n"
        "                .put(\"targetMemberId\", targetMemberId)\n"
        "                .put(\"scheduledAtMs\", scheduledAtMs),\n"
        "        )\n"
        "        return true\n"
        "    }\n"
        "\n"
        "    fun confirmSchedule(scheduleId: String) {\n"
        "        if (scheduleId.isEmpty()) return\n"
        "        send(JSONObject().put(\"type\", \"room.schedule_confirm\").put(\"scheduleId\", scheduleId))\n"
        "    }\n"
        "\n"
        "    fun declineSchedule(scheduleId: String) {\n"
        "        if (scheduleId.isEmpty()) return\n"
        "        send(JSONObject().put(\"type\", \"room.schedule_decline\").put(\"scheduleId\", scheduleId))\n"
        "    }\n"
        "\n"
        "    fun cancelSchedule(scheduleId: String) {\n"
        "        if (scheduleId.isEmpty()) return\n"
        "        send(JSONObject().put(\"type\", \"room.schedule_cancel\").put(\"scheduleId\", scheduleId))\n"
        "    }\n"
        "\n"
        "    fun activeScheduleForSelf(): WatchSchedule? { // [59v43] 与本人有关的最新一条未完成约定\n"
        "        val selfId = _state.value.selfId\n"
        "        if (selfId.isEmpty()) return null\n"
        "        return _state.value.schedules\n"
        "            .filter { it.isActive && (it.proposerId == selfId || it.targetId == selfId) }\n"
        "            .maxByOrNull { it.scheduledAtMs }\n"
        "    }\n"
        "\n"
        "    fun scheduleOtherName(schedule: WatchSchedule): String { // [59v43] 约定对方昵称\n"
        "        return if (schedule.proposerId == _state.value.selfId) schedule.targetNickname else schedule.proposerNickname\n"
        "    }\n"
        "\n"
        "    fun scheduleCapsuleText(schedule: WatchSchedule): Pair<String, Boolean> { // [59v43] 胶囊文案 + 是否待确认红点\n"
        "        val selfId = _state.value.selfId\n"
        "        val other = scheduleOtherName(schedule)\n"
        "        val time = formatScheduleTime(schedule.scheduledAtMs)\n"
        "        val episode = \"第\" + (schedule.episodeIndex + 1) + \"集\"\n"
        "        if (schedule.status == \"confirmed\") return Pair(\"已约 \" + other + \"·\" + time + \"·\" + episode, false)\n"
        "        if (schedule.proposerId == selfId) return Pair(\"已约 \" + other + \"·\" + time + \"·等确认\", false)\n"
        "        return Pair(\"约你 \" + other + \"·\" + time + \"·待确认\", true)\n"
        "    }\n"
        "\n"
        "    fun formatScheduleTime(atMs: Long): String { // [59v43] 今晚/明晚/日期 + 时分\n"
        "        val nowCal = Calendar.getInstance()\n"
        "        val atCal = Calendar.getInstance()\n"
        "        atCal.timeInMillis = atMs\n"
        "        val dayDiff = atCal.get(Calendar.DAY_OF_YEAR) - nowCal.get(Calendar.DAY_OF_YEAR)\n"
        "        val hour = atCal.get(Calendar.HOUR_OF_DAY)\n"
        "        val minute = atCal.get(Calendar.MINUTE)\n"
        "        val minuteText = if (minute < 10) \"0\" + minute else minute.toString()\n"
        "        val hm = hour.toString() + \":\" + minuteText\n"
        "        val dayText = when {\n"
        "            dayDiff == 0 && hour < 12 -> \"今天上午\" + hm\n"
        "            dayDiff == 0 && hour < 18 -> \"今天下午\" + hm\n"
        "            dayDiff == 0 -> \"今晚\" + hm\n"
        "            dayDiff == 1 && hour < 12 -> \"明天上午\" + hm\n"
        "            dayDiff == 1 && hour < 18 -> \"明天下午\" + hm\n"
        "            dayDiff == 1 -> \"明晚\" + hm\n"
        "            else -> SimpleDateFormat(\"M月d日\", Locale.CHINA).format(Date(atMs)) + hm\n"
        "        }\n"
        "        return dayText\n"
        "    }\n"
        "\n"
        "    fun formatDateTime(atMs: Long): String { // [59v43] 邀请链接里的发出时间\n"
        "        return SimpleDateFormat(\"M月d日 HH:mm\", Locale.CHINA).format(Date(atMs))\n"
        "    }\n"
        "\n"
        "    fun buildInviteText(): String { // [59v43] 邀请链接含谁/什么时候/房码/密码（用户明示）\n"
        "        val current = _state.value\n"
        "        val who = if (current.nickname.isEmpty()) \"我\" else current.nickname\n"
        "        val title = current.playback?.title.orEmpty()\n"
        "        val what = if (title.isEmpty()) \"一起看\" else \"一起看《\" + title + \"》\"\n"
        "        val passwordText = if (roomPassword.isEmpty()) \"无密码\" else \"密码 \" + roomPassword\n"
        "        return who + \"在 \" + formatDateTime(System.currentTimeMillis()) + \" 邀请你\" + what +\n"
        "            \"，房间码 \" + current.roomCode + \"，\" + passwordText +\n"
        "            \"。打开 HarBox 一起看，输入房间码进房。\"\n"
        "    }\n"
        "\n"
        "    fun shareInvite(context: Context) { // [59v43] 邀请链接走系统分享\n"
        "        val text = buildInviteText()\n"
        "        val intent = Intent(Intent.ACTION_SEND)\n"
        "            .setType(\"text/plain\")\n"
        "            .putExtra(Intent.EXTRA_TEXT, text)\n"
        "        runCatching {\n"
        "            context.startActivity(Intent.createChooser(intent, \"邀请朋友一起看\"))\n"
        "        }\n"
        "    }\n"
        "\n"
        "    fun applyInvite(intent: Intent?) { // [59v43] 通知/邀请先进大厅，不直接起播\n"
        "        if (intent == null) return\n"
        "        val data = intent.data\n"
        "        val code = intent.getStringExtra(\"watchInviteCode\").orEmpty()\n"
        "            .ifEmpty { data?.getQueryParameter(\"code\").orEmpty() }\n"
        "            .trim().uppercase()\n"
        "        if (!code.matches(Regex(\"[0-9]{6}\"))) return\n"
        "        val password = intent.getStringExtra(\"watchInvitePassword\").orEmpty()\n"
        "            .ifEmpty { data?.getQueryParameter(\"pwd\").orEmpty() }\n"
        "        val inviter = intent.getStringExtra(\"watchInviter\").orEmpty()\n"
        "            .ifEmpty { data?.getQueryParameter(\"from\").orEmpty() }\n"
        "        val appContext = AppContextHolder.context() ?: return\n"
        "        ensureInit(appContext)\n"
        "        invitePassword = password.take(64)\n"
        "        val autoJoin = hasStoredInviteCredential(code)\n"
        "        _state.update {\n"
        "            it.copy(inviteCode = code, inviteAutoJoin = autoJoin, inviterNickname = inviter.take(24))\n"
        "        }\n"
        "    }\n"
        "\n"
        "    fun takeInvitePassword(): String { // [59v43] 链接密码只进加入框，取一次清一次\n"
        "        val password = invitePassword\n"
        "        invitePassword = \"\"\n"
        "        return password\n"
        "    }\n"
        "\n"
        "    fun hasStoredInviteCredential(roomCode: String): Boolean { // [59v43] 本机已有凭证才自动进房\n"
        "        val ctx = AppContextHolder.context() ?: return false\n"
        "        return prefs(ctx).getString(KEY_INVITE_CRED + roomCode, \"\").orEmpty().isNotEmpty()\n"
        "    }\n"
        "\n"
        "    fun storedInvitePassword(roomCode: String): String {\n"
        "        val ctx = AppContextHolder.context() ?: return \"\"\n"
        "        return prefs(ctx).getString(KEY_INVITE_CRED + roomCode, \"\").orEmpty()\n"
        "    }\n"
        "\n"
        "    private fun saveInviteCredential(context: Context, roomCode: String, password: String) {\n"
        "        if (roomCode.isEmpty() || password.isEmpty()) return\n"
        "        prefs(context).edit().putString(KEY_INVITE_CRED + roomCode, password).apply()\n"
        "    }\n"
        "\n"
        "    fun clearScheduleNotice() { // [59v43] 站内卡手动关闭\n"
        "        if (_state.value.scheduleNotice != null) _state.update { it.copy(scheduleNotice = null) }\n"
        "    }\n"
        "\n"
        "    fun scanSchedulesOnEntry(context: Context) { // [59v43] 进 App 扫一次：24 小时内过期补发站内卡\n"
        "        ensureInit(context)\n"
        "        val appContext = context.applicationContext\n"
        "        val nowMs = System.currentTimeMillis()\n"
        "        val selfId = _state.value.selfId\n"
        "        if (selfId.isEmpty()) return\n"
        "        for (schedule in _state.value.schedules) {\n"
        "            if (schedule.status != \"confirmed\") continue\n"
        "            if (schedule.scheduledAtMs >= nowMs) continue\n"
        "            if (nowMs - schedule.scheduledAtMs > 24L * 60L * 60L * 1000L) continue\n"
        "            if (prefs(appContext).getBoolean(KEY_REMINDED + schedule.id, false)) continue\n"
        "            prefs(appContext).edit().putBoolean(KEY_REMINDED + schedule.id, true).apply()\n"
        "            val other = scheduleOtherName(schedule)\n"
        "            val episode = \"第\" + (schedule.episodeIndex + 1) + \"集\"\n"
        "            _state.update {\n"
        "                it.copy(scheduleNotice = \"提醒：与\" + other + \"约的《\" + schedule.title + \"》\" + episode + \"已到约定时间，点进入播放从上次位置继续看\")\n"
        "            }\n"
        "        }\n"
        "    }\n"
        "\n"
        "    fun enterPlaybackForSchedule(context: Context, schedule: WatchSchedule) { // [59v43] 约定房进播放才起播，从最后停播位置开始\n"
        "        val appContext = context.applicationContext\n"
        "        val lastPos = prefs(appContext).getLong(KEY_LAST_POS + schedule.vodId.hashCode(), 0L)\n"
        "        if (lastPos > 0L) scheduledResumePositionMs = lastPos\n"
        "        if (_state.value.isOwner) {\n"
        "            val player = PlaybackService.peek()?.player()\n"
        "            if (player != null && lastPos > 0L) runCatching { player.seekTo(lastPos) }\n"
        "        }\n"
        "        enterPlayback()\n"
        "    }\n"
        "\n"
        "    private fun recordLastPosition() { // [59v43] 每 10 秒/退出时记最后停播位置\n"
        "        val local = localPlaybackInput() ?: return\n"
        "        if (local.positionMs <= 0L || local.vodId.isEmpty()) return\n"
        "        val ctx = AppContextHolder.context() ?: return\n"
        "        prefs(ctx).edit().putLong(KEY_LAST_POS + local.vodId.hashCode(), local.positionMs).apply()\n"
        "    }\n")
    m43 = rep43(m43, "handleMessage nudge+schedule",
        "            \"room.member_updated\" -> {\n",
        "            \"room.nudge\" -> {\n"
        "                json.optJSONObject(\"nudge\")?.let { nudgeJson ->\n"
        "                    val nudge = parseNudge(nudgeJson) ?: return@let\n"
        "                    _state.update { current ->\n"
        "                        current.copy(pendingNudges = (current.pendingNudges + nudge).takeLast(3))\n"
        "                    }\n"
        "                    if (!isNudgeSuppressed(nudge.fromMemberId)) { // [59v43] 勿扰/静音只记红点\n"
        "                        vibrateForNudge(context)\n"
        "                        _state.update { it.copy(nudgeBanner = nudge) }\n"
        "                        nudgeBannerJob?.cancel()\n"
        "                        nudgeBannerJob = scope.launch {\n"
        "                            delay(2000L)\n"
        "                            _state.update { current ->\n"
        "                                if (current.nudgeBanner?.id == nudge.id) current.copy(nudgeBanner = null) else current\n"
        "                            }\n"
        "                        }\n"
        "                    }\n"
        "                }\n"
        "            }\n"
        "            \"room.schedule_updated\" -> {\n"
        "                json.optJSONObject(\"schedule\")?.let { scheduleJson ->\n"
        "                    val schedule = parseSchedule(scheduleJson) ?: return@let\n"
        "                    _state.update { current ->\n"
        "                        val schedules = current.schedules.filter { it.id != schedule.id } + schedule\n"
        "                        current.copy(schedules = schedules)\n"
        "                    }\n"
        "                    refreshScheduleReminders(context) // [59v43] 确认后排本地提醒，取消/拒绝清提醒\n"
        "                }\n"
        "            }\n"
        "            \"room.member_updated\" -> {\n")
    m43 = rep43(m43, "applySnapshot nudges+schedules",
        "                visibilityConfirmed = room != null || current.visibilityConfirmed, // [59v41] 以快照为准\n"
        "                connected = true,\n",
        "                visibilityConfirmed = room != null || current.visibilityConfirmed, // [59v41] 以快照为准\n"
        "                pendingNudges = parseNudges(json.optJSONArray(\"pendingNudges\")), // [59v43]\n"
        "                schedules = parseSchedules(json.optJSONArray(\"schedules\")), // [59v43]\n"
        "                connected = true,\n")
    m43 = rep43(m43, "applySnapshot refresh reminders",
        "        if (acceptSnapshotPlayback && playback == null && !_state.value.isOwner) { // [59v41]\n"
        "            pauseLocalForClearedPlayback()\n"
        "        }\n",
        "        if (acceptSnapshotPlayback && playback == null && !_state.value.isOwner) { // [59v41]\n"
        "            pauseLocalForClearedPlayback()\n"
        "        }\n"
        "        refreshScheduleReminders(context) // [59v43] 快照带回约定时补排本地提醒\n"
        "        scanSchedulesOnEntry(context) // [59v43] 进房也扫一次过期约定\n")
    m43 = rep43(m43, "parseMember dnd",
        "            error = status?.optStringClean(\"error\")?.ifEmpty { null },\n",
        "            error = status?.optStringClean(\"error\")?.ifEmpty { null },\n"
        "            dnd = status?.optBoolean(\"dnd\", false) ?: false, // [59v43]\n")
    m43 = rep43(m43, "sendMemberStatus dnd",
        "            .put(\"durationMs\", player?.duration ?: 0L)\n",
        "            .put(\"durationMs\", player?.duration ?: 0L)\n"
        "            .put(\"dnd\", selfDnd) // [59v43] 勿扰经 member.status 广播\n")
    m43 = rep43(m43, "correctMemberPlayback resume override",
        "        var target = playback.positionMs\n",
        "        var target = playback.positionMs\n"
        "        val resumeOverride = scheduledResumePositionMs // [59v43] 约看从最后停播位置起播，不是约时记录位置\n"
        "        if (resumeOverride != null) {\n"
        "            scheduledResumePositionMs = null\n"
        "            if (resumeOverride > 0L && (playback.durationMs <= 0L || resumeOverride < playback.durationMs)) {\n"
        "                target = resumeOverride\n"
        "            }\n"
        "        }\n")
    m43 = rep43(m43, "periodic record last position",
        "                if (current.isOwner) {\n"
        "                    if (tick % 2 == 0) publishOwnerIfNeeded(forceIdentity = false)\n",
        "                if (tick % 10 == 0) recordLastPosition() // [59v43] 每 10 秒记最后停播位置\n"
        "                if (current.isOwner) {\n"
        "                    if (tick % 2 == 0) publishOwnerIfNeeded(forceIdentity = false)\n")
    m43 = rep43(m43, "clearLocalRoom v43 resets",
        "        preparingIdentity = \"\" // [59v41]\n"
        "        lastSentChatText = \"\" // [59v41]\n",
        "        preparingIdentity = \"\" // [59v41]\n"
        "        lastSentChatText = \"\" // [59v41]\n"
        "        selfDnd = false // [59v43] 勿扰按房间会话清零\n"
        "        roomPassword = \"\" // [59v43]\n"
        "        invitePassword = \"\" // [59v43]\n"
        "        scheduledResumePositionMs = null // [59v43]\n"
        "        nudgeBannerJob?.cancel() // [59v43]\n"
        "        nudgeSentAt.clear() // [59v43]\n")
    m43 = rep43(m43, "clearLocalRoom v43 state reset",
        "                connected = false,\n"
        "                connecting = false,\n"
        "                members = emptyList(),\n"
        "                playback = null,\n"
        "                chats = emptyList(),\n"
        "                unread = 0,\n"
        "                error = message,\n"
        "                syncError = null,\n"
        "                panelRequested = false,\n",
        "                connected = false,\n"
        "                connecting = false,\n"
        "                members = emptyList(),\n"
        "                playback = null,\n"
        "                chats = emptyList(),\n"
        "                unread = 0,\n"
        "                error = message,\n"
        "                syncError = null,\n"
        "                panelRequested = false,\n"
        "                pendingNudges = emptyList(), // [59v43]\n"
        "                schedules = emptyList(), // [59v43]\n"
        "                nudgeBanner = null, // [59v43]\n"
        "                dndEnabled = false, // [59v43]\n"
        "                mutedMemberIds = emptySet(), // [59v43]\n"
        "                scheduleNotice = null, // [59v43]\n"
        "                inviteCode = \"\", // [59v43]\n"
        "                inviteAutoJoin = false, // [59v43]\n"
        "                inviterNickname = \"\", // [59v43]\n")
    m43 = rep43(m43, "clearLocalRoom cancel reminders",
        "                .remove(KEY_DESCRIPTION) // [59v41]\n"
        "                .apply()\n"
        "        }\n",
        "                .remove(KEY_DESCRIPTION) // [59v41]\n"
        "                .apply()\n"
        "            cancelAllScheduleReminders(ctx) // [59v43] 退出/解散/过期清提醒任务\n"
        "        }\n")
    save43(p43, m43, ["fun sendNudge(", "fun createSchedule(", "room.nudge"])
    print("[59v43] patched manager part 2 " + MGR)
print("[59v43] manager part 2 OK")
PYEOF43B
python3 - <<'PYEOF43C'
import pathlib, sys
def die43(m):
    print("[59v43] ERROR " + m, file=sys.stderr); sys.exit(1)
def load43(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die43("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep43(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die43(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save43(path, text, required):
    for token in required:
        if token not in text:
            die43("写入后缺 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
p43, m43 = load43(MGR)
if "fun parseNudge(" in m43:
    print("[59v43] 已应用，跳过 manager part 3 " + MGR)
else:
    m43 = rep43(m43, "parse nudge/schedule helpers",
        "            audioBase64 = json.optStringClean(\"audioBase64\"),\n"
        "        )\n"
        "    }\n",
        "            audioBase64 = json.optStringClean(\"audioBase64\"),\n"
        "        )\n"
        "    }\n"
        "\n"
        "    private fun parseNudge(json: JSONObject?): WatchNudge? { // [59v43]\n"
        "        if (json == null) return null\n"
        "        return WatchNudge(\n"
        "            id = json.optStringClean(\"id\"),\n"
        "            fromMemberId = json.optStringClean(\"fromMemberId\"),\n"
        "            fromNickname = json.optStringClean(\"fromNickname\").ifEmpty { \"观众\" },\n"
        "            serverTimeMs = json.optLong(\"serverTimeMs\", 0L),\n"
        "        )\n"
        "    }\n"
        "\n"
        "    private fun parseNudges(array: JSONArray?): List<WatchNudge> { // [59v43]\n"
        "        if (array == null) return emptyList()\n"
        "        val result = ArrayList<WatchNudge>()\n"
        "        for (i in 0 until array.length()) {\n"
        "            array.optJSONObject(i)?.let { parseNudge(it)?.let { nudge -> result.add(nudge) } }\n"
        "        }\n"
        "        return result\n"
        "    }\n"
        "\n"
        "    private fun parseSchedule(json: JSONObject?): WatchSchedule? { // [59v43]\n"
        "        if (json == null) return null\n"
        "        return WatchSchedule(\n"
        "            id = json.optStringClean(\"id\"),\n"
        "            proposerId = json.optStringClean(\"proposerId\"),\n"
        "            proposerNickname = json.optStringClean(\"proposerNickname\").ifEmpty { \"观众\" },\n"
        "            targetId = json.optStringClean(\"targetId\"),\n"
        "            targetNickname = json.optStringClean(\"targetNickname\").ifEmpty { \"观众\" },\n"
        "            scheduledAtMs = json.optLong(\"scheduledAtMs\", 0L),\n"
        "            episodeIndex = json.optInt(\"episodeIndex\", 0),\n"
        "            title = json.optStringClean(\"title\"),\n"
        "            vodId = json.optStringClean(\"vodId\"),\n"
        "            status = json.optStringClean(\"status\").ifEmpty { \"pending\" },\n"
        "            createdAt = json.optLong(\"createdAt\", 0L),\n"
        "        )\n"
        "    }\n"
        "\n"
        "    private fun parseSchedules(array: JSONArray?): List<WatchSchedule> { // [59v43]\n"
        "        if (array == null) return emptyList()\n"
        "        val result = ArrayList<WatchSchedule>()\n"
        "        for (i in 0 until array.length()) {\n"
        "            array.optJSONObject(i)?.let { parseSchedule(it)?.let { schedule -> result.add(schedule) } }\n"
        "        }\n"
        "        return result\n"
        "    }\n"
        "\n"
        "    private fun vibrateForNudge(context: Context) { // [59v43] 短震：API29+ EFFECT_TICK，以下 35ms 兜底\n"
        "        if (_state.value.dndEnabled) return\n"
        "        runCatching {\n"
        "            val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {\n"
        "                val manager = context.applicationContext.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager\n"
        "                manager?.defaultVibrator\n"
        "            } else {\n"
        "                @Suppress(\"DEPRECATION\")\n"
        "                context.applicationContext.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator\n"
        "            } ?: return\n"
        "            if (!vibrator.hasVibrator()) return\n"
        "            if (Build.VERSION.SDK_INT >= 29) {\n"
        "                vibrator.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK))\n"
        "            } else {\n"
        "                @Suppress(\"DEPRECATION\")\n"
        "                vibrator.vibrate(35L)\n"
        "            }\n"
        "        }\n"
        "    }\n"
        "\n"
        "    private fun refreshScheduleReminders(context: Context) { // [59v43] 确认后排本地提醒，取消/拒绝清提醒\n"
        "        val appContext = context.applicationContext\n"
        "        for (schedule in _state.value.schedules) {\n"
        "            if (schedule.status == \"confirmed\" && schedule.scheduledAtMs > System.currentTimeMillis()) {\n"
        "                scheduleReminder(appContext, schedule)\n"
        "            } else {\n"
        "                cancelReminder(appContext, schedule.id)\n"
        "            }\n"
        "        }\n"
        "    }\n"
        "\n"
        "    private fun scheduleReminder(context: Context, schedule: WatchSchedule) { // [59v43] 本地 WorkManager 提醒\n"
        "        val delayMs = schedule.scheduledAtMs - System.currentTimeMillis()\n"
        "        if (delayMs <= 0L) return\n"
        "        val request = OneTimeWorkRequestBuilder<WatchRoomReminderWorker>()\n"
        "            .setInitialDelay(delayMs, TimeUnit.MILLISECONDS)\n"
        "            .setInputData(\n"
        "                workDataOf(\n"
        "                    \"scheduleId\" to schedule.id,\n"
        "                    \"nickname\" to scheduleOtherName(schedule),\n"
        "                    \"title\" to schedule.title,\n"
        "                    \"episodeName\" to (\"第\" + (schedule.episodeIndex + 1) + \"集\"),\n"
        "                ),\n"
        "            )\n"
        "            .build()\n"
        "        runCatching {\n"
        "            WorkManager.getInstance(context)\n"
        "                .enqueueUniqueWork(\"watch-remind-\" + schedule.id, ExistingWorkPolicy.REPLACE, request)\n"
        "        }\n"
        "    }\n"
        "\n"
        "    private fun cancelReminder(context: Context, scheduleId: String) {\n"
        "        runCatching { WorkManager.getInstance(context).cancelUniqueWork(\"watch-remind-\" + scheduleId) }\n"
        "    }\n"
        "\n"
        "    private fun cancelAllScheduleReminders(context: Context) { // [59v43] 退出/解散/过期清提醒任务\n"
        "        for (schedule in _state.value.schedules) cancelReminder(context, schedule.id)\n"
        "    }\n")
    m43 = rep43(m43, "reminder worker class",
        "private fun JSONObject.optStringClean(name: String): String {\n"
        "    if (!has(name) || isNull(name)) return \"\"\n"
        "    val value = optString(name, \"\")\n"
        "    return if (value == \"null\") \"\" else value\n"
        "}\n",
        "private fun JSONObject.optStringClean(name: String): String {\n"
        "    if (!has(name) || isNull(name)) return \"\"\n"
        "    val value = optString(name, \"\")\n"
        "    return if (value == \"null\") \"\" else value\n"
        "}\n"
        "\n"
        "// [59v43] 约看本地提醒 Worker：只发本地通知，不做厂商 Push 保活、不做精确闹钟。\n"
        "// 点通知进 WatchRoomActivity 大厅，不直接起播。提醒渠道名“一起看提醒”。\n"
        "class WatchRoomReminderWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {\n"
        "    override suspend fun doWork(): Result {\n"
        "        val scheduleId = inputData.getString(\"scheduleId\").orEmpty()\n"
        "        val nickname = inputData.getString(\"nickname\").orEmpty()\n"
        "        val title = inputData.getString(\"title\").orEmpty()\n"
        "        val episodeName = inputData.getString(\"episodeName\").orEmpty()\n"
        "        if (scheduleId.isEmpty()) return Result.success()\n"
        "        val appContext = applicationContext\n"
        "        val manager = appContext.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager\n"
        "        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {\n"
        "            val channel = NotificationChannel(\n"
        "                \"watch_room_reminder\",\n"
        "                \"一起看提醒\",\n"
        "                NotificationManager.IMPORTANCE_DEFAULT,\n"
        "            )\n"
        "            manager?.createNotificationChannel(channel)\n"
        "        }\n"
        "        val intent = Intent()\n"
        "            .setClassName(appContext.packageName, \"com.github.avbox.osc.ui.WatchRoomActivity\")\n"
        "            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)\n"
        "        val pending = PendingIntent.getActivity(\n"
        "            appContext,\n"
        "            scheduleId.hashCode(),\n"
        "            intent,\n"
        "            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,\n"
        "        )\n"
        "        val text = \"与\" + nickname + \"约的《\" + title + \"》\" + episodeName + \"到时间了，点进大厅再进入播放\"\n"
        "        val notification = NotificationCompat.Builder(appContext, \"watch_room_reminder\")\n"
        "            .setSmallIcon(com.github.avbox.osc.R.drawable.ic_watch_room)\n"
        "            .setContentTitle(\"一起看提醒\")\n"
        "            .setContentText(text)\n"
        "            .setContentIntent(pending)\n"
        "            .setAutoCancel(true)\n"
        "            .build()\n"
        "        manager?.notify(scheduleId.hashCode(), notification)\n"
        "        appContext.getSharedPreferences(\"watch_room_private\", Context.MODE_PRIVATE)\n"
        "            .edit().putBoolean(\"reminded_\" + scheduleId, true).apply()\n"
        "        return Result.success()\n"
        "    }\n"
        "}\n")
    save43(p43, m43, ["fun parseNudge(", "WatchRoomReminderWorker", "fun vibrateForNudge("])
    print("[59v43] patched manager part 3 " + MGR)
print("[59v43] manager part 3 OK")
PYEOF43C
python3 - <<'PYEOF43D'
import pathlib, sys
def die43(m):
    print("[59v43] ERROR " + m, file=sys.stderr); sys.exit(1)
def load43(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die43("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep43(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die43(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save43(path, text, required):
    for token in required:
        if token not in text:
            die43("写入后缺 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p43, u43 = load43(UI)
if "WatchScheduleSheet" in u43:
    print("[59v43] 已应用，跳过 ui part 1 " + UI)
else:
    u43 = rep43(u43, "Ui imports",
        "import com.github.avbox.osc.player.WatchRoomState\n",
        "import com.github.avbox.osc.player.WatchNudge\n"
        "import com.github.avbox.osc.player.WatchRoomState\n"
        "import com.github.avbox.osc.player.WatchSchedule\n"
        "import java.text.SimpleDateFormat\n"
        "import java.util.Calendar\n"
        "import java.util.Locale\n")
    u43 = rep43(u43, "Activity invite consts",
        "        private const val EXTRA_EPISODE_NAME = \"watchEpisodeName\"\n",
        "        private const val EXTRA_EPISODE_NAME = \"watchEpisodeName\"\n"
        "        private const val EXTRA_INVITE_CODE = \"watchInviteCode\" // [59v43]\n"
        "        private const val EXTRA_INVITE_PASSWORD = \"watchInvitePassword\" // [59v43]\n"
        "        private const val EXTRA_INVITER = \"watchInviter\" // [59v43]\n")
    u43 = rep43(u43, "Activity startForInvite",
        "        fun start(context: Context) {\n"
        "            context.startActivity(Intent(context, WatchRoomActivity::class.java))\n"
        "        }\n",
        "        fun start(context: Context) {\n"
        "            context.startActivity(Intent(context, WatchRoomActivity::class.java))\n"
        "        }\n"
        "\n"
        "        fun startForInvite(context: Context, code: String, password: String, inviter: String) { // [59v43] 邀请链接/通知先进大厅\n"
        "            context.startActivity(\n"
        "                Intent(context, WatchRoomActivity::class.java)\n"
        "                    .putExtra(EXTRA_INVITE_CODE, code)\n"
        "                    .putExtra(EXTRA_INVITE_PASSWORD, password)\n"
        "                    .putExtra(EXTRA_INVITER, inviter),\n"
        "            )\n"
        "        }\n")
    u43 = rep43(u43, "Activity applyInvite",
        "        WatchRoomManager.ensureInit(this)\n",
        "        WatchRoomManager.ensureInit(this)\n"
        "        WatchRoomManager.applyInvite(intent) // [59v43] 通知/邀请先进大厅，不直接起播\n")
    u43 = rep43(u43, "Screen scan on entry",
        "private fun WatchRoomScreen(\n"
        "    initialPlayback: WatchPlaybackInput?,\n"
        "    onBrowse: () -> Unit,\n"
        "    onBack: () -> Unit,\n"
        ") {\n"
        "    val context = LocalContext.current\n"
        "    val state by WatchRoomManager.state.collectAsState()\n"
        "    LaunchedEffect(Unit) { WatchRoomManager.ensureInit(context) }\n",
        "private fun WatchRoomScreen(\n"
        "    initialPlayback: WatchPlaybackInput?,\n"
        "    onBrowse: () -> Unit,\n"
        "    onBack: () -> Unit,\n"
        ") {\n"
        "    val context = LocalContext.current\n"
        "    val state by WatchRoomManager.state.collectAsState()\n"
        "    LaunchedEffect(Unit) { WatchRoomManager.ensureInit(context); WatchRoomManager.scanSchedulesOnEntry(context) } // [59v43] 进 App 扫一次约定提醒\n")
    u43 = rep43(u43, "Entry invite auto-join",
        "    var publicError by remember { mutableStateOf<String?>(null) }\n",
        "    var publicError by remember { mutableStateOf<String?>(null) }\n"
        "    var inviteAutoJoined by remember { mutableStateOf(false) } // [59v43]\n"
        "    LaunchedEffect(state.inviteCode) { // [59v43] 邀请链接：本机已有凭证自动进房，不用输密码；否则只预填密码，等用户点加入\n"
        "        if (state.inviteCode.isEmpty() || inviteAutoJoined) return@LaunchedEffect\n"
        "        mode = 1\n"
        "        roomCode = state.inviteCode\n"
        "        password = WatchRoomManager.takeInvitePassword()\n"
        "        if (password.isEmpty()) password = WatchRoomManager.storedInvitePassword(state.inviteCode)\n"
        "        val name = nickname.ifEmpty { state.nickname }\n"
        "        if (state.inviteAutoJoin && name.isNotEmpty()) {\n"
        "            inviteAutoJoined = true\n"
        "            WatchRoomManager.joinRoom(context, state.inviteCode, name, password)\n"
        "        }\n"
        "    }\n")
    u43 = rep43(u43, "Entry inviter banner",
        "        Text(\n"
        "            text = \"最多 8 人，房主控制播放，成员自动跟随。\",\n",
        "        if (state.inviteCode.isNotEmpty()) { // [59v43] 邀请链接带谁、房码\n"
        "            Text(\n"
        "                text = (if (state.inviterNickname.isEmpty()) \"有人\" else state.inviterNickname) + \"邀请你一起看，房间码 \" + state.inviteCode,\n"
        "                style = MaterialTheme.typography.bodyMedium,\n"
        "                fontWeight = FontWeight.SemiBold,\n"
        "                color = MaterialTheme.colorScheme.primary,\n"
        "            )\n"
        "            Spacer(Modifier.height(4.dp))\n"
        "        }\n"
        "        Text(\n"
        "            text = \"最多 8 人，房主控制播放，成员自动跟随。\",\n")
    u43 = rep43(u43, "Lobby header moon",
        "        actions = {\n"
        "            if (state.connecting) {\n"
        "                CircularProgressIndicator(modifier = Modifier.size(22.dp), strokeWidth = 2.dp)\n"
        "            }\n"
        "        },\n"
        "    ) { topPad, _ ->\n"
        "    Column(\n"
        "        modifier = Modifier\n"
        "            .fillMaxSize()\n"
        "            .imePadding()\n"
        "            .padding(start = 16.dp, end = 16.dp, top = topPad + 4.dp, bottom = 10.dp), // [59v35] 上下收紧给聊天让高\n",
        "        actions = {\n"
        "            TextButton(onClick = { WatchRoomManager.setDnd(context, !state.dndEnabled) }) { // [59v43] 大厅面板头部月亮\n"
        "                Text(if (state.dndEnabled) \"勿扰开\" else \"勿扰\")\n"
        "            }\n"
        "            if (state.connecting) {\n"
        "                CircularProgressIndicator(modifier = Modifier.size(22.dp), strokeWidth = 2.dp)\n"
        "            }\n"
        "        },\n"
        "    ) { topPad, _ ->\n"
        "    Column(\n"
        "        modifier = Modifier\n"
        "            .fillMaxSize()\n"
        "            .imePadding()\n"
        "            .padding(start = 16.dp, end = 16.dp, top = topPad + 4.dp, bottom = 10.dp), // [59v35] 上下收紧给聊天让高\n")
    u43 = rep43(u43, "Lobby pinned schedule card",
        "        Spacer(Modifier.height(10.dp)) // [59v35]\n"
        "        WatchRoomPanel(\n",
        "        WatchRoomManager.activeScheduleForSelf()?.let { schedule -> // [59v43] 约定卡置顶，点进入播放才起播\n"
        "            Spacer(Modifier.height(10.dp))\n"
        "            WatchScheduleCard(state = state, schedule = schedule)\n"
        "        }\n"
        "        state.scheduleNotice?.let { notice -> // [59v43] 24 小时内过期未提醒补发站内卡\n"
        "            Spacer(Modifier.height(10.dp))\n"
        "            Card(\n"
        "                colors = CardDefaults.cardColors(\n"
        "                    containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f),\n"
        "                ),\n"
        "                shape = RoundedCornerShape(16.dp),\n"
        "                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),\n"
        "                modifier = Modifier.fillMaxWidth(),\n"
        "            ) {\n"
        "                Row(\n"
        "                    modifier = Modifier.padding(horizontal = 16.dp, vertical = 10.dp),\n"
        "                    verticalAlignment = Alignment.CenterVertically,\n"
        "                ) {\n"
        "                    Text(\n"
        "                        text = notice,\n"
        "                        style = MaterialTheme.typography.bodyMedium,\n"
        "                        color = MaterialTheme.colorScheme.onSurface,\n"
        "                        modifier = Modifier.weight(1f),\n"
        "                    )\n"
        "                    TextButton(onClick = { WatchRoomManager.clearScheduleNotice() }) { Text(\"知道了\") }\n"
        "                }\n"
        "            }\n"
        "        }\n"
        "        Spacer(Modifier.height(10.dp)) // [59v35]\n"
        "        WatchRoomPanel(\n")
    save43(p43, u43, ["WatchScheduleCard", "startForInvite", "inviteAutoJoin"])
    print("[59v43] patched ui part 1 " + UI)
print("[59v43] ui part 1 OK")
PYEOF43D
python3 - <<'PYEOF43E'
import pathlib, sys
def die43(m):
    print("[59v43] ERROR " + m, file=sys.stderr); sys.exit(1)
def load43(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die43("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep43(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die43(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save43(path, text, required):
    for token in required:
        if token not in text:
            die43("写入后缺 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p43, u43 = load43(UI)
if "fun WatchNudgeBanner(" in u43:
    print("[59v43] 已应用，跳过 ui part 2 " + UI)
else:
    # ---- WatchRoomPanel ----
    u43 = rep43(u43, "Panel context+scheduleTarget",
        "    var showMembers by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n"
        "    val chatSurfaceId = remember { \"panel-\" + System.nanoTime() } // [59v41]\n",
        "    var showMembers by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n"
        "    val context = LocalContext.current // [59v43]\n"
        "    var scheduleTarget by remember { mutableStateOf<WatchMember?>(null) } // [59v43]\n"
        "    var showScheduleDetail by remember { mutableStateOf(false) } // [59v43]\n"
        "    val chatSurfaceId = remember { \"panel-\" + System.nanoTime() } // [59v41]\n")
    u43 = rep43(u43, "Panel header moon",
        "                    if (onClose != null) {\n"
        "                        TextButton(onClick = onClose) { Text(\"关闭\") }\n"
        "                    }\n",
        "                    TextButton(onClick = { WatchRoomManager.setDnd(context, !state.dndEnabled) }) { // [59v43] 面板头部月亮\n"
        "                        Text(if (state.dndEnabled) \"勿扰开\" else \"勿扰\")\n"
        "                    }\n"
        "                    if (onClose != null) {\n"
        "                        TextButton(onClick = onClose) { Text(\"关闭\") }\n"
        "                    }\n")
    u43 = rep43(u43, "Panel nudge banner + schedule capsule",
        "                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)\n"
        "                if (showMembers) {\n",
        "                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)\n"
        "                if (state.nudgeBanner != null) { // [59v43] 收到拍一拍胶囊 2 秒\n"
        "                    WatchNudgeBanner(nudge = state.nudgeBanner)\n"
        "                }\n"
        "                WatchRoomManager.activeScheduleForSelf()?.let { schedule -> // [59v43] 约胶囊在聊天头行右侧，只有约的人可见\n"
        "                    Row(\n"
        "                        modifier = Modifier.fillMaxWidth().padding(horizontal = 14.dp, vertical = 6.dp),\n"
        "                        horizontalArrangement = Arrangement.End,\n"
        "                    ) {\n"
        "                        WatchScheduleCapsule(state = state, schedule = schedule, onClick = { showScheduleDetail = true })\n"
        "                    }\n"
        "                    if (showScheduleDetail) {\n"
        "                        AlertDialog(\n"
        "                            onDismissRequest = { showScheduleDetail = false },\n"
        "                            title = { Text(\"约看\") },\n"
        "                            text = { WatchScheduleCard(state = state, schedule = schedule) },\n"
        "                            confirmButton = {\n"
        "                                TextButton(onClick = { showScheduleDetail = false }) { Text(\"关闭\") }\n"
        "                            },\n"
        "                        )\n"
        "                    }\n"
        "                }\n"
        "                scheduleTarget?.let { WatchScheduleSheet(member = it, onDismiss = { scheduleTarget = null }) } // [59v43]\n"
        "                if (showMembers) {\n")
    u43 = rep43(u43, "Panel member list onSchedule",
        "                if (showMembers) {\n"
        "                    WatchMemberList(\n"
        "                        state = state,\n"
        "                        modifier = Modifier\n"
        "                            .weight(1f)\n"
        "                            .fillMaxWidth(),\n"
        "                    )\n",
        "                if (showMembers) {\n"
        "                    WatchMemberList(\n"
        "                        state = state,\n"
        "                        modifier = Modifier\n"
        "                            .weight(1f)\n"
        "                            .fillMaxWidth(),\n"
        "                        onSchedule = { scheduleTarget = it }, // [59v43]\n"
        "                    )\n")
    # ---- WatchMemberList / Row ----
    u43 = rep43(u43, "MemberList signature",
        "private fun WatchMemberList(\n"
        "    state: WatchRoomState,\n"
        "    modifier: Modifier = Modifier,\n"
        "    enabled: Boolean = true, // [59v41]\n"
        ") {\n",
        "private fun WatchMemberList(\n"
        "    state: WatchRoomState,\n"
        "    modifier: Modifier = Modifier,\n"
        "    enabled: Boolean = true, // [59v41]\n"
        "    onSchedule: ((WatchMember) -> Unit)? = null, // [59v43]\n"
        ") {\n"
        "    LaunchedEffect(Unit) { WatchRoomManager.clearPendingNudges() } // [59v43] 打开成员列表即清待领拍一拍\n")
    u43 = rep43(u43, "MemberList pass onSchedule",
        "            WatchMemberRow(state = state, member = member, enabled = enabled) // [59v41]\n",
        "            WatchMemberRow(state = state, member = member, enabled = enabled, onSchedule = onSchedule) // [59v41][59v43]\n")
    u43 = rep43(u43, "MemberRow signature",
        "private fun WatchMemberRow(\n"
        "    state: WatchRoomState,\n"
        "    member: WatchMember,\n"
        "    enabled: Boolean = true, // [59v41]\n"
        ") {\n",
        "private fun WatchMemberRow(\n"
        "    state: WatchRoomState,\n"
        "    member: WatchMember,\n"
        "    enabled: Boolean = true, // [59v41]\n"
        "    onSchedule: ((WatchMember) -> Unit)? = null, // [59v43]\n"
        ") {\n")
    u43 = rep43(u43, "MemberRow pending nudge dot",
        "            Text(\n"
        "                text = memberStatusText(state, member), // [59v41]\n",
        "            if (state.pendingNudges.any { it.fromMemberId == member.memberId }) { // [59v43] 待领拍一拍只记红点\n"
        "                Text(\n"
        "                    text = \"拍一拍待查看\",\n"
        "                    style = MaterialTheme.typography.bodySmall,\n"
        "                    color = MaterialTheme.colorScheme.error,\n"
        "                )\n"
        "            }\n"
        "            Text(\n"
        "                text = memberStatusText(state, member), // [59v41]\n")
    u43 = rep43(u43, "MemberRow action buttons",
        "        if (state.isOwner && member.online && member.memberId != state.selfId) {\n"
        "            TextButton(\n"
        "                onClick = { WatchRoomManager.transferOwner(member.memberId) },\n"
        "                enabled = enabled, // [59v41]\n"
        "            ) {\n"
        "                Text(\"转房主\")\n"
        "            }\n"
        "        }\n",
        "        Column(horizontalAlignment = Alignment.End) { // [59v43] 拍一拍/静音/约看/转房主\n"
        "            if (member.memberId != state.selfId) {\n"
        "                TextButton(\n"
        "                    onClick = { WatchRoomManager.sendNudge(member.memberId) },\n"
        "                    enabled = enabled,\n"
        "                ) { Text(\"拍一拍\") }\n"
        "                TextButton(\n"
        "                    onClick = { WatchRoomManager.toggleMuteMember(member.memberId) },\n"
        "                    enabled = enabled,\n"
        "                ) { Text(if (WatchRoomManager.isMemberMuted(member.memberId)) \"已静音\" else \"静音\") }\n"
        "                if (onSchedule != null) {\n"
        "                    TextButton(\n"
        "                        onClick = { onSchedule(member) },\n"
        "                        enabled = enabled,\n"
        "                    ) { Text(\"约看\") }\n"
        "                }\n"
        "            }\n"
        "            if (state.isOwner && member.online && member.memberId != state.selfId) {\n"
        "                TextButton(\n"
        "                    onClick = { WatchRoomManager.transferOwner(member.memberId) },\n"
        "                    enabled = enabled, // [59v41]\n"
        "                ) {\n"
        "                    Text(\"转房主\")\n"
        "                }\n"
        "            }\n"
        "        }\n")
    u43 = rep43(u43, "memberStatusText dnd",
        "private fun memberStatusText(state: WatchRoomState, member: WatchMember): String { // [59v41]\n"
        "    if (member.isOwner) { // [59v41] 按真实连接/播放状态显示\n"
        "        return when {\n"
        "            !member.online -> \"房主 · 已离线\"\n"
        "            state.playback == null -> \"房主 · 等待选剧\"\n"
        "            state.playback.playing -> \"房主 · 播放中\"\n"
        "            else -> \"房主 · 已暂停\"\n"
        "        }\n"
        "    }\n"
        "    if (!member.online) return \"offline · 已离线\"\n",
        "private fun memberStatusText(state: WatchRoomState, member: WatchMember): String { // [59v41]\n"
        "    val dndSuffix = if (member.dnd) \" · 勿扰\" else \"\" // [59v43] 勿扰状态经 member.status 广播\n"
        "    if (member.isOwner) { // [59v41] 按真实连接/播放状态显示\n"
        "        return (when {\n"
        "            !member.online -> \"房主 · 已离线\"\n"
        "            state.playback == null -> \"房主 · 等待选剧\"\n"
        "            state.playback.playing -> \"房主 · 播放中\"\n"
        "            else -> \"房主 · 已暂停\"\n"
        "        }) + dndSuffix\n"
        "    }\n"
        "    if (!member.online) return \"offline · 已离线\" + dndSuffix\n")
    u43 = rep43(u43, "memberStatusText dnd tail",
        "    return when {\n"
        "        member.buffering -> \"buffering · 缓冲中\"\n"
        "        member.ready -> \"ready · 已同步\"\n"
        "        else -> \"online · 等待同步\"\n"
        "    }\n",
        "    return (when {\n"
        "        member.buffering -> \"buffering · 缓冲中\"\n"
        "        member.ready -> \"ready · 已同步\"\n"
        "        else -> \"online · 等待同步\"\n"
        "    }) + dndSuffix\n")
    save43(p43, u43, ["onSchedule", "dndSuffix", "拍一拍"])
    print("[59v43] patched ui part 2a " + UI)
print("[59v43] ui part 2a OK")
PYEOF43E
python3 - <<'PYEOF43F'
import pathlib, sys
def die43(m):
    print("[59v43] ERROR " + m, file=sys.stderr); sys.exit(1)
def load43(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die43("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep43(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die43(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save43(path, text, required):
    for token in required:
        if token not in text:
            die43("写入后缺 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p43, u43 = load43(UI)
if "fun WatchNudgeBanner(" in u43:
    print("[59v43] 已应用，跳过 ui part 2b " + UI)
else:
    # ---- HalfPanel ----
    u43 = rep43(u43, "HalfPanel context+selected",
        "    var confirmLeave by remember { mutableStateOf(false) }\n"
        "    var confirmDissolve by remember { mutableStateOf(false) }\n"
        "    val chatSurfaceId = remember { \"half-\" + System.nanoTime() } // [59v41]\n",
        "    var confirmLeave by remember { mutableStateOf(false) }\n"
        "    var confirmDissolve by remember { mutableStateOf(false) }\n"
        "    val context = LocalContext.current // [59v43]\n"
        "    var selectedMember by remember { mutableStateOf<WatchMember?>(null) } // [59v43] 半屏点头像开底部小卡片\n"
        "    var scheduleTarget by remember { mutableStateOf<WatchMember?>(null) } // [59v43]\n"
        "    val chatSurfaceId = remember { \"half-\" + System.nanoTime() } // [59v41]\n")
    u43 = rep43(u43, "HalfPanel header moon",
        "                    Surface(\n"
        "                        color = MaterialTheme.colorScheme.primaryContainer,\n"
        "                        contentColor = MaterialTheme.colorScheme.onPrimaryContainer,\n"
        "                        shape = RoundedCornerShape(percent = 50),\n"
        "                    ) {\n",
        "                    TextButton(onClick = { WatchRoomManager.setDnd(context, !state.dndEnabled) }) { // [59v43] 半屏月亮放面板头部\n"
        "                        Text(if (state.dndEnabled) \"勿扰开\" else \"勿扰\")\n"
        "                    }\n"
        "                    Surface(\n"
        "                        color = MaterialTheme.colorScheme.primaryContainer,\n"
        "                        contentColor = MaterialTheme.colorScheme.onPrimaryContainer,\n"
        "                        shape = RoundedCornerShape(percent = 50),\n"
        "                    ) {\n")
    u43 = rep43(u43, "HalfPanel avatar tap",
        "                            Column(\n"
        "                                modifier = Modifier.width(56.dp),\n"
        "                                horizontalAlignment = Alignment.CenterHorizontally,\n"
        "                            ) {\n"
        "                                WatchAvatar(member = member, size = 42.dp, showHostLabel = true)\n",
        "                            Column(\n"
        "                                modifier = Modifier.width(56.dp)\n"
        "                                    .clickable { selectedMember = member }, // [59v43] 点头像开底部小卡片\n"
        "                                horizontalAlignment = Alignment.CenterHorizontally,\n"
        "                            ) {\n"
        "                                WatchAvatar(member = member, size = 42.dp, showHostLabel = true)\n")
    u43 = rep43(u43, "HalfPanel nudge banner + selected card",
        "        } // [59v39]\n"
        "        Card(\n"
        "            colors = CardDefaults.cardColors(\n"
        "                containerColor = MaterialTheme.colorScheme.surfaceContainer,\n"
        "            ),\n"
        "            shape = RoundedCornerShape(20.dp),\n",
        "        } // [59v39]\n"
        "        if (state.nudgeBanner != null) { // [59v43] 半屏拍一拍胶囊放面板顶部播放器下方\n"
        "            WatchNudgeBanner(nudge = state.nudgeBanner)\n"
        "            Spacer(Modifier.height(8.dp))\n"
        "        }\n"
        "        selectedMember?.let { member -> // [59v43] 底部小卡片只盖面板区\n"
        "            Card(\n"
        "                colors = CardDefaults.cardColors(\n"
        "                    containerColor = MaterialTheme.colorScheme.surfaceContainerHigh,\n"
        "                ),\n"
        "                shape = RoundedCornerShape(20.dp),\n"
        "                modifier = Modifier.fillMaxWidth(),\n"
        "            ) {\n"
        "                Row(\n"
        "                    modifier = Modifier.padding(horizontal = 16.dp, vertical = 12.dp),\n"
        "                    verticalAlignment = Alignment.CenterVertically,\n"
        "                ) {\n"
        "                    WatchAvatar(member = member, size = 42.dp)\n"
        "                    Spacer(Modifier.width(10.dp))\n"
        "                    Column(Modifier.weight(1f)) {\n"
        "                        Text(\n"
        "                            text = member.nickname + if (member.memberId == state.selfId) \"（我）\" else \"\",\n"
        "                            style = MaterialTheme.typography.bodyLarge,\n"
        "                            color = MaterialTheme.colorScheme.onSurface,\n"
        "                            maxLines = 1,\n"
        "                        )\n"
        "                        Text(\n"
        "                            text = memberStatusText(state, member),\n"
        "                            style = MaterialTheme.typography.bodySmall,\n"
        "                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
        "                        )\n"
        "                    }\n"
        "                    Column(horizontalAlignment = Alignment.End) {\n"
        "                        if (member.memberId != state.selfId) {\n"
        "                            TextButton(onClick = { WatchRoomManager.sendNudge(member.memberId) }) { Text(\"拍一拍\") }\n"
        "                            TextButton(onClick = { WatchRoomManager.toggleMuteMember(member.memberId) }) {\n"
        "                                Text(if (WatchRoomManager.isMemberMuted(member.memberId)) \"已静音\" else \"静音\")\n"
        "                            }\n"
        "                            TextButton(onClick = { scheduleTarget = member }) { Text(\"约看\") }\n"
        "                        }\n"
        "                        TextButton(onClick = { selectedMember = null }) { Text(\"关闭\") }\n"
        "                    }\n"
        "                }\n"
        "            }\n"
        "            Spacer(Modifier.height(12.dp))\n"
        "        }\n"
        "        Card(\n"
        "            colors = CardDefaults.cardColors(\n"
        "                containerColor = MaterialTheme.colorScheme.surfaceContainer,\n"
        "            ),\n"
        "            shape = RoundedCornerShape(20.dp),\n")
    u43 = rep43(u43, "HalfPanel schedule sheet",
        "    }\n"
        "}\n"
        "\n"
        "@Composable\n"
        "private fun WatchAvatar(\n",
        "    }\n"
        "    scheduleTarget?.let { WatchScheduleSheet(member = it, onDismiss = { scheduleTarget = null }) } // [59v43]\n"
        "}\n"
        "\n"
        "@Composable\n"
        "private fun WatchAvatar(\n")
    # ---- Overlay ----
    u43 = rep43(u43, "Overlay scheduleTarget+context",
        "    var showMembers by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n"
        "    var membersCollapsed by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n",
        "    var showMembers by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n"
        "    var membersCollapsed by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n"
        "    var scheduleTarget by remember { mutableStateOf<WatchMember?>(null) } // [59v43]\n"
        "    val context = LocalContext.current // [59v43]\n")
    u43 = rep43(u43, "Overlay nudge banner + sheet",
        "    BoxWithConstraints(modifier = modifier.imePadding()) {\n",
        "    BoxWithConstraints(modifier = modifier.imePadding()) {\n"
        "        if (state.nudgeBanner != null) { // [59v43] 全屏拍一拍胶囊放顶部居中，不受控制栏淡化影响\n"
        "            Surface(\n"
        "                color = Color.Black.copy(alpha = 0.62f),\n"
        "                contentColor = Color.White,\n"
        "                shape = MaterialTheme.shapes.large,\n"
        "                modifier = Modifier.align(Alignment.TopCenter).padding(top = 12.dp),\n"
        "            ) {\n"
        "                Text(\n"
        "                    text = state.nudgeBanner.fromNickname + \" 拍了拍你\",\n"
        "                    style = MaterialTheme.typography.labelLarge,\n"
        "                    fontWeight = FontWeight.SemiBold,\n"
        "                    modifier = Modifier.padding(horizontal = 14.dp, vertical = 8.dp),\n"
        "                )\n"
        "            }\n"
        "        }\n"
        "        scheduleTarget?.let { WatchScheduleSheet(member = it, onDismiss = { scheduleTarget = null }) } // [59v43]\n")
    u43 = rep43(u43, "Overlay member card moon",
        "                        TextButton(onClick = { showMembers = false }, enabled = !controlsVisible) {\n"
        "                            Text(\"收起\", color = Color.White)\n"
        "                        }\n",
        "                        TextButton(onClick = { WatchRoomManager.setDnd(context, !state.dndEnabled) }, enabled = !controlsVisible) { // [59v43] 全屏成员面板月亮\n"
        "                            Text(if (state.dndEnabled) \"勿扰开\" else \"勿扰\", color = Color.White)\n"
        "                        }\n"
        "                        TextButton(onClick = { showMembers = false }, enabled = !controlsVisible) {\n"
        "                            Text(\"收起\", color = Color.White)\n"
        "                        }\n")
    u43 = rep43(u43, "Overlay member list onSchedule",
        "                    WatchMemberList(\n"
        "                        state = state,\n"
        "                        enabled = !controlsVisible, // [59v41] 变淡时转房主真禁用\n"
        "                        modifier = Modifier\n"
        "                            .weight(1f)\n"
        "                            .fillMaxWidth(),\n"
        "                    )\n",
        "                    WatchMemberList(\n"
        "                        state = state,\n"
        "                        enabled = !controlsVisible, // [59v41] 变淡时转房主真禁用\n"
        "                        modifier = Modifier\n"
        "                            .weight(1f)\n"
        "                            .fillMaxWidth(),\n"
        "                        onSchedule = { scheduleTarget = it }, // [59v43] 全屏复用右侧 300dp 黑卡区域\n"
        "                    )\n")
    # ---- New composables, before WatchMemberList ----
    u43 = rep43(u43, "New v43 composables",
        "@Composable\n"
        "private fun WatchMemberList(\n",
        "@Composable\n"
        "private fun WatchNudgeBanner(nudge: WatchNudge) { // [59v43] 应用内胶囊 2 秒，不用系统 Toast\n"
        "    Surface(\n"
        "        color = MaterialTheme.colorScheme.inverseSurface,\n"
        "        contentColor = MaterialTheme.colorScheme.inverseOnSurface,\n"
        "        shape = RoundedCornerShape(percent = 50),\n"
        "        modifier = Modifier.fillMaxWidth().padding(horizontal = 14.dp, vertical = 6.dp),\n"
        "    ) {\n"
        "        Text(\n"
        "            text = nudge.fromNickname + \" 拍了拍你\",\n"
        "            style = MaterialTheme.typography.bodyMedium,\n"
        "            fontWeight = FontWeight.SemiBold,\n"
        "            maxLines = 1,\n"
        "            modifier = Modifier.padding(horizontal = 14.dp, vertical = 8.dp),\n"
        "        )\n"
        "    }\n"
        "}\n"
        "\n"
        "@Composable\n"
        "private fun WatchScheduleCapsule(state: WatchRoomState, schedule: WatchSchedule, onClick: () -> Unit) { // [59v43] 约胶囊\n"
        "    val capsule = WatchRoomManager.scheduleCapsuleText(schedule)\n"
        "    Surface(\n"
        "        color = if (capsule.second) MaterialTheme.colorScheme.primaryContainer else MaterialTheme.colorScheme.surfaceContainerHigh,\n"
        "        contentColor = if (capsule.second) MaterialTheme.colorScheme.onPrimaryContainer else MaterialTheme.colorScheme.onSurface,\n"
        "        shape = RoundedCornerShape(percent = 50),\n"
        "        modifier = Modifier.clickable { onClick() },\n"
        "    ) {\n"
        "        Row(\n"
        "            modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp),\n"
        "            verticalAlignment = Alignment.CenterVertically,\n"
        "        ) {\n"
        "            if (capsule.second) {\n"
        "                Box(\n"
        "                    modifier = Modifier.size(8.dp).clip(CircleShape).background(MaterialTheme.colorScheme.error),\n"
        "                )\n"
        "                Spacer(Modifier.width(6.dp))\n"
        "            }\n"
        "            Text(\n"
        "                text = capsule.first,\n"
        "                style = MaterialTheme.typography.labelLarge,\n"
        "                fontWeight = FontWeight.SemiBold,\n"
        "                maxLines = 1,\n"
        "            )\n"
        "        }\n"
        "    }\n"
        "}\n"
        "\n"
        "@Composable\n"
        "private fun WatchScheduleCard(state: WatchRoomState, schedule: WatchSchedule) { // [59v43] 大厅约定卡置顶\n"
        "    val context = LocalContext.current\n"
        "    val capsule = WatchRoomManager.scheduleCapsuleText(schedule)\n"
        "    val expired = System.currentTimeMillis() - schedule.scheduledAtMs > 24L * 60L * 60L * 1000L // [59v43] 超 24 小时标过期\n"
        "    val isTarget = schedule.targetId == state.selfId\n"
        "    Card(\n"
        "        colors = CardDefaults.cardColors(\n"
        "            containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f),\n"
        "        ),\n"
        "        shape = RoundedCornerShape(16.dp),\n"
        "        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),\n"
        "        modifier = Modifier.fillMaxWidth(),\n"
        "    ) {\n"
        "        Column(Modifier.padding(horizontal = 16.dp, vertical = 10.dp)) {\n"
        "            Text(\n"
        "                text = \"约看\",\n"
        "                style = MaterialTheme.typography.labelLarge,\n"
        "                color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
        "            )\n"
        "            Text(\n"
        "                text = if (expired) \"已过期\" else capsule.first,\n"
        "                style = MaterialTheme.typography.titleMedium,\n"
        "                fontWeight = FontWeight.SemiBold,\n"
        "                color = MaterialTheme.colorScheme.onSurface,\n"
        "                maxLines = 1,\n"
        "            )\n"
        "            Text(\n"
        "                text = schedule.title.ifEmpty { \"当前剧\" } + \" · \" + WatchRoomManager.formatScheduleTime(schedule.scheduledAtMs),\n"
        "                style = MaterialTheme.typography.bodyMedium,\n"
        "                color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
        "                maxLines = 1,\n"
        "            )\n"
        "            if (!expired) {\n"
        "                Spacer(Modifier.height(8.dp))\n"
        "                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {\n"
        "                    if (schedule.status == \"pending\" && isTarget) {\n"
        "                        Button(\n"
        "                            onClick = { WatchRoomManager.confirmSchedule(schedule.id) },\n"
        "                            modifier = Modifier.weight(1f).height(44.dp),\n"
        "                        ) { Text(\"确认\") }\n"
        "                        OutlinedButton(\n"
        "                            onClick = { WatchRoomManager.declineSchedule(schedule.id) },\n"
        "                            modifier = Modifier.weight(1f).height(44.dp),\n"
        "                        ) { Text(\"拒绝\") }\n"
        "                    } else if (schedule.status == \"confirmed\") {\n"
        "                        Button(\n"
        "                            onClick = { WatchRoomManager.enterPlaybackForSchedule(context, schedule) },\n"
        "                            modifier = Modifier.weight(1f).height(44.dp),\n"
        "                        ) { Text(\"进入播放\") }\n"
        "                        OutlinedButton(\n"
        "                            onClick = { WatchRoomManager.cancelSchedule(schedule.id) },\n"
        "                            modifier = Modifier.weight(1f).height(44.dp),\n"
        "                        ) { Text(\"取消约定\") }\n"
        "                    } else if (schedule.status == \"pending\") {\n"
        "                        OutlinedButton(\n"
        "                            onClick = { WatchRoomManager.cancelSchedule(schedule.id) },\n"
        "                            modifier = Modifier.weight(1f).height(44.dp),\n"
        "                        ) { Text(\"取消约定\") }\n"
        "                    }\n"
        "                }\n"
        "            }\n"
        "        }\n"
        "    }\n"
        "}\n"
        "\n"
        "@Composable\n"
        "private fun WatchScheduleSheet(member: WatchMember, onDismiss: () -> Unit) { // [59v43] 约看快捷项 + 自定义（7 天内）\n"
        "    val context = LocalContext.current\n"
        "    val state by WatchRoomManager.state.collectAsState()\n"
        "    var custom by remember { mutableStateOf(false) }\n"
        "    var customDay by remember { mutableStateOf(1) }\n"
        "    var customHour by remember { mutableStateOf(20) }\n"
        "    var selectedSlot by remember { mutableStateOf<Long?>(null) }\n"
        "    fun atHour(dayOffset: Int, hour: Int): Long { // [59v43] 当天/次日/周末的具体时间\n"
        "        val cal = Calendar.getInstance()\n"
        "        cal.add(Calendar.DAY_OF_YEAR, dayOffset)\n"
        "        cal.set(Calendar.HOUR_OF_DAY, hour)\n"
        "        cal.set(Calendar.MINUTE, 0)\n"
        "        cal.set(Calendar.SECOND, 0)\n"
        "        cal.set(Calendar.MILLISECOND, 0)\n"
        "        return cal.timeInMillis\n"
        "    }\n"
        "    fun nextSaturday(): Long { // [59v43] 周末下午 3 点写清具体日期\n"
        "        val cal = Calendar.getInstance()\n"
        "        val dow = cal.get(Calendar.DAY_OF_WEEK)\n"
        "        var add = (Calendar.SATURDAY - dow + 7) % 7\n"
        "        if (add == 0 && cal.get(Calendar.HOUR_OF_DAY) >= 15) add = 7\n"
        "        return atHour(add, 15)\n"
        "    }\n"
        "    val tonight = atHour(0, 20)\n"
        "    val tomorrowNight = atHour(1, 21)\n"
        "    val weekend = nextSaturday()\n"
        "    val nowMs = System.currentTimeMillis()\n"
        "    val episodeText = state.playback?.let { \"第\" + (it.episodeIndex + 1) + \"集\" } ?: \"当前集\"\n"
        "    AlertDialog(\n"
        "        onDismissRequest = onDismiss,\n"
        "        title = { Text(\"约 \" + member.nickname + \" 一起看\") },\n"
        "        text = {\n"
        "            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {\n"
        "                Text(\n"
        "                    text = (state.playback?.title?.ifEmpty { \"当前剧\" } ?: \"当前剧\") + \" · \" + episodeText,\n"
        "                    style = MaterialTheme.typography.bodyMedium,\n"
        "                    color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
        "                )\n"
        "                val slotModifier = Modifier.fillMaxWidth().height(44.dp)\n"
        "                OutlinedButton(\n"
        "                    onClick = { custom = false; selectedSlot = tonight },\n"
        "                    enabled = tonight > nowMs,\n"
        "                    modifier = slotModifier,\n"
        "                ) { Text(if (tonight > nowMs) \"今晚8点\" else \"今晚8点（已过）\") }\n"
        "                OutlinedButton(\n"
        "                    onClick = { custom = false; selectedSlot = tomorrowNight },\n"
        "                    modifier = slotModifier,\n"
        "                ) { Text(\"明晚9点\") }\n"
        "                OutlinedButton(\n"
        "                    onClick = { custom = false; selectedSlot = weekend },\n"
        "                    modifier = slotModifier,\n"
        "                ) { Text(\"周末下午3点（\" + SimpleDateFormat(\"M月d日\", Locale.CHINA).format(java.util.Date(weekend)) + \"周六）\") }\n"
        "                OutlinedButton(\n"
        "                    onClick = { custom = !custom },\n"
        "                    modifier = slotModifier,\n"
        "                ) { Text(\"自定义\") }\n"
        "                if (custom) {\n"
        "                    Row(\n"
        "                        modifier = Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),\n"
        "                        horizontalArrangement = Arrangement.spacedBy(8.dp),\n"
        "                    ) {\n"
        "                        for (day in 0..6) {\n"
        "                            val dayMs = atHour(day, customHour)\n"
        "                            OutlinedButton(\n"
        "                                onClick = { customDay = day; selectedSlot = dayMs },\n"
        "                                enabled = dayMs > nowMs,\n"
        "                            ) {\n"
        "                                Text(\n"
        "                                    if (day == 0) \"今天\" else if (day == 1) \"明天\" else SimpleDateFormat(\"M月d日\", Locale.CHINA).format(java.util.Date(dayMs)),\n"
        "                                )\n"
        "                            }\n"
        "                        }\n"
        "                    }\n"
        "                    Row(\n"
        "                        modifier = Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),\n"
        "                        horizontalArrangement = Arrangement.spacedBy(8.dp),\n"
        "                    ) {\n"
        "                        for (hour in listOf(8, 12, 15, 18, 20, 21)) {\n"
        "                            OutlinedButton(onClick = { customHour = hour; selectedSlot = atHour(customDay, hour) }) {\n"
        "                                Text(hour.toString() + \"点\")\n"
        "                            }\n"
        "                        }\n"
        "                    }\n"
        "                }\n"
        "                val slotText = selectedSlot\n"
        "                if (slotText != null) {\n"
        "                    Text(\n"
        "                        text = \"约在 \" + WatchRoomManager.formatScheduleTime(slotText),\n"
        "                        style = MaterialTheme.typography.bodyMedium,\n"
        "                        color = MaterialTheme.colorScheme.primary,\n"
        "                    )\n"
        "                }\n"
        "                Text(\n"
        "                    text = \"将在约定时间前后提醒（受手机省电设置影响可能略有延迟）\",\n"
        "                    style = MaterialTheme.typography.bodySmall,\n"
        "                    color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
        "                )\n"
        "            }\n"
        "        },\n"
        "        confirmButton = {\n"
        "            Button(\n"
        "                onClick = {\n"
        "                    val slot = selectedSlot ?: return@Button\n"
        "                    if (WatchRoomManager.createSchedule(context, member.memberId, slot)) onDismiss()\n"
        "                },\n"
        "                enabled = selectedSlot != null,\n"
        "            ) { Text(\"发送约定\") }\n"
        "        },\n"
        "        dismissButton = {\n"
        "            TextButton(onClick = onDismiss) { Text(\"取消\") }\n"
        "        },\n"
        "    )\n"
        "}\n"
        "\n"
        "@Composable\n"
        "private fun WatchMemberList(\n")
    save43(p43, u43, ["fun WatchNudgeBanner(", "fun WatchScheduleCard(", "fun WatchScheduleSheet(", "fun WatchScheduleCapsule("])
    print("[59v43] patched ui part 2b " + UI)
print("[59v43] ui part 2b OK")
PYEOF43F
python3 - <<'PYEOF43G'
import pathlib, sys
def die43(m):
    print("[59v43] ERROR " + m, file=sys.stderr); sys.exit(1)
def load43(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die43("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep43(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die43(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save43(path, text, required):
    for token in required:
        if token not in text:
            die43("写入后缺 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p43, u43 = load43(UI)
if "shareInvite" in u43:
    print("[59v43] 已应用，跳过 ui part 3 " + UI)
else:
    u43 = rep43(u43, "Lobby invite share button",
        "        }\n"
        "        Spacer(Modifier.height(10.dp)) // [59v35]\n"
        "        Card(\n"
        "            colors = CardDefaults.cardColors(\n"
        "                containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f), // [59v33] 贴近其他列表卡底色\n"
        "            ),\n"
        "            shape = RoundedCornerShape(16.dp), // [59v33] 与列表卡圆角一致\n"
        "            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),\n"
        "            modifier = Modifier.fillMaxWidth(),\n"
        "        ) {\n"
        "            Column(Modifier.padding(horizontal = 16.dp, vertical = 10.dp)) { // [59v35]\n"
        "                Text(\n"
        "                    text = \"当前剧目\",\n",
        "        }\n"
        "        OutlinedButton( // [59v43] 邀请链接：谁/什么时候/房码/密码，走系统分享\n"
        "            onClick = { WatchRoomManager.shareInvite(context) },\n"
        "            modifier = Modifier.fillMaxWidth().height(44.dp),\n"
        "        ) { Text(\"邀请朋友一起看\") }\n"
        "        Spacer(Modifier.height(10.dp)) // [59v35]\n"
        "        Card(\n"
        "            colors = CardDefaults.cardColors(\n"
        "                containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f), // [59v33] 贴近其他列表卡底色\n"
        "            ),\n"
        "            shape = RoundedCornerShape(16.dp), // [59v33] 与列表卡圆角一致\n"
        "            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),\n"
        "            modifier = Modifier.fillMaxWidth(),\n"
        "        ) {\n"
        "            Column(Modifier.padding(horizontal = 16.dp, vertical = 10.dp)) { // [59v35]\n"
        "                Text(\n"
        "                    text = \"当前剧目\",\n")
    save43(p43, u43, ["shareInvite"])
    print("[59v43] patched ui part 3 " + UI)

MAN = "app/src/main/AndroidManifest.xml"
p43, m43 = load43(MAN)
if "[59v43]" in m43:
    for tok43 in ["VIBRATE", "harbox"]:
        if tok43 not in m43:
            die43(MAN + " 已有 [59v43] 但缺 " + tok43)
    print("[59v43] 已应用，跳过 " + MAN)
else:
    m43 = rep43(m43, "Manifest VIBRATE",
        "    <uses-permission android:name=\"android.permission.RECORD_AUDIO\" /> <!-- [48v1] -->\n",
        "    <uses-permission android:name=\"android.permission.RECORD_AUDIO\" /> <!-- [48v1] -->\n"
        "    <uses-permission android:name=\"android.permission.VIBRATE\" /> <!-- [59v43] 拍一拍短震 -->\n")
    m43 = rep43(m43, "Manifest watch-room deep link alias",
        "        <activity android:name=\".ui.WatchRoomActivity\" android:exported=\"false\" android:windowSoftInputMode=\"adjustResize\" /> <!-- [59v1][59v38] -->\n",
        "        <activity android:name=\".ui.WatchRoomActivity\" android:exported=\"false\" android:windowSoftInputMode=\"adjustResize\" /> <!-- [59v1][59v38] -->\n"
        "        <activity-alias android:name=\".ui.WatchRoomActivityAlias\" android:targetActivity=\".ui.WatchRoomActivity\" android:exported=\"true\"> <!-- [59v43] 邀请链接 harbox://watch-room 可打开；别动上行，v38 锚点认它 -->\n"
        "            <intent-filter>\n"
        "                <action android:name=\"android.intent.action.VIEW\" />\n"
        "                <category android:name=\"android.intent.category.DEFAULT\" />\n"
        "                <category android:name=\"android.intent.category.BROWSABLE\" />\n"
        "                <data android:scheme=\"harbox\" android:host=\"watch-room\" />\n"
        "            </intent-filter>\n"
        "        </activity-alias>\n")
    save43(p43, m43, ["[59v43]", "VIBRATE", "harbox"])
    print("[59v43] patched " + MAN)
print("[59v43] OK")
PYEOF43G
# [59v44] 拍一拍双向留着 + 全屏成员卡收小调淡：删顶部胶囊 nudgeBanner 及 2 秒定时，删 WatchNudgeBanner
# 三处调用与定义；room.nudge 接收方聊天列表追加“<昵称> 拍了拍你”，sendNudge 成功后发送方本地追加
# “你拍了拍 <昵称>”回显（不等服务端回包）；5 秒节流与本人拦截不变；勿扰/静音只记红点不震动，
# 发送方回显不受影响；离线待领拍一拍进房后也按接收方文案进聊天列表；全屏成员卡 300dp 改 220dp
# 宽、高 200dp，右贴边留 12dp、上下各留约 16dp，黑卡底色 alpha 0.88 -> 0.55（字仍可读、不挡画面，
# 加淡描边），拍一拍/静音/约看/转房主四项不砍（成员列表可滚动）；后端只透传 nudge 对象、无文案，
# 待领逻辑已有，本版后端不动、不重部署。
python3 - <<'PYEOF44'
import pathlib, sys
def die44(m):
    print("[59v44] ERROR " + m, file=sys.stderr); sys.exit(1)
def load44(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die44("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep44(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die44(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save44(path, text, required, absent):
    for token in required:
        if token not in text:
            die44("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die44("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
p44, m44 = load44(MGR)
if "[59v44]" in m44:
    for tok44 in ["appendNudgeChat", "appendNudgeEcho", "你拍了拍"]:
        if tok44 not in m44:
            die44(MGR + " 已有 [59v44] 但缺 " + tok44)
    for gone44 in ["nudgeBanner", "nudgeBannerJob"]:
        if gone44 in m44:
            die44(MGR + " 已有 [59v44] 但仍有 " + gone44)
    print("[59v44] 已应用，跳过 " + MGR)
else:
    m44 = rep44(m44, "State nudgeBanner 字段",
        "    val nudgeBanner: WatchNudge? = null, // [59v43] 顶部应用内胶囊，2 秒\n",
        "")
    m44 = rep44(m44, "nudgeBannerJob 字段",
        "    private var nudgeBannerJob: Job? = null // [59v43]\n",
        "")
    m44 = rep44(m44, "clearLocalRoom 停 2 秒定时",
        "        nudgeBannerJob?.cancel() // [59v43]\n",
        "")
    m44 = rep44(m44, "clearLocalRoom 清胶囊状态",
        "                nudgeBanner = null, // [59v43]\n",
        "")
    m44 = rep44(m44, "拍一拍入聊天 helper",
        "    // [59v43] 拍一拍：本人头像不带拍一拍由 UI 拦；这里只拦自己与 5 秒节流。\n"
        "    fun sendNudge(targetMemberId: String): Boolean {\n",
        "    // [59v44] 拍一拍双向留着：收/发都追加一条系统消息进聊天列表（上限 100 条，与普通消息同口径；全屏走黑底 0.18 白描边 0.55 喇叭 13sp 系统消息样式）。\n"
        "    private fun appendNudgeChat(nudge: WatchNudge, content: String, countUnread: Boolean) {\n"
        "        _state.update { current ->\n"
        "            val id = \"nudge-\" + nudge.id\n"
        "            if (current.chats.any { it.id == id }) {\n"
        "                current\n"
        "            } else {\n"
        "                val chat = WatchChat(\n"
        "                    id = id,\n"
        "                    seq = (current.chats.maxOfOrNull { it.seq } ?: 0L) + 1L,\n"
        "                    kind = \"system\",\n"
        "                    memberId = nudge.fromMemberId,\n"
        "                    nickname = nudge.fromNickname,\n"
        "                    content = content,\n"
        "                    serverTimeMs = nudge.serverTimeMs,\n"
        "                )\n"
        "                current.copy(\n"
        "                    chats = trimVoiceAudio((current.chats + chat).takeLast(100)),\n"
        "                    unread = if (countUnread && !isChatVisible() && nudge.fromMemberId != current.selfId) current.unread + 1 else current.unread,\n"
        "                )\n"
        "            }\n"
        "        }\n"
        "    }\n"
        "\n"
        "    private fun appendNudgeEcho(targetMemberId: String, nowMs: Long) { // [59v44] 发送方回显：你拍了拍 <昵称>\n"
        "        val target = _state.value.members.firstOrNull { it.memberId == targetMemberId }\n"
        "        val echo = WatchNudge(\n"
        "            id = \"self-\" + nowMs,\n"
        "            fromMemberId = _state.value.selfId,\n"
        "            fromNickname = _state.value.nickname,\n"
        "            serverTimeMs = nowMs,\n"
        "        )\n"
        "        appendNudgeChat(echo, \"你拍了拍 \" + (target?.nickname ?: \"对方\"), countUnread = false)\n"
        "    }\n"
        "\n"
        "    // [59v43] 拍一拍：本人头像不带拍一拍由 UI 拦；这里只拦自己与 5 秒节流。\n"
        "    fun sendNudge(targetMemberId: String): Boolean {\n")
    m44 = rep44(m44, "sendNudge 成功后本地回显",
        "        nudgeSentAt[targetMemberId] = nowMs\n"
        "        send(JSONObject().put(\"type\", \"room.nudge\").put(\"targetMemberId\", targetMemberId))\n"
        "        return true\n",
        "        nudgeSentAt[targetMemberId] = nowMs\n"
        "        send(JSONObject().put(\"type\", \"room.nudge\").put(\"targetMemberId\", targetMemberId))\n"
        "        appendNudgeEcho(targetMemberId, nowMs) // [59v44] 发送方本地回显，不等服务端回包；5 秒节流与本人拦截不变\n"
        "        return true\n")
    m44 = rep44(m44, "room.nudge 接收方进聊天列表",
        "            \"room.nudge\" -> {\n"
        "                json.optJSONObject(\"nudge\")?.let { nudgeJson ->\n"
        "                    val nudge = parseNudge(nudgeJson) ?: return@let\n"
        "                    _state.update { current ->\n"
        "                        current.copy(pendingNudges = (current.pendingNudges + nudge).takeLast(3))\n"
        "                    }\n"
        "                    if (!isNudgeSuppressed(nudge.fromMemberId)) { // [59v43] 勿扰/静音只记红点\n"
        "                        vibrateForNudge(context)\n"
        "                        _state.update { it.copy(nudgeBanner = nudge) }\n"
        "                        nudgeBannerJob?.cancel()\n"
        "                        nudgeBannerJob = scope.launch {\n"
        "                            delay(2000L)\n"
        "                            _state.update { current ->\n"
        "                                if (current.nudgeBanner?.id == nudge.id) current.copy(nudgeBanner = null) else current\n"
        "                            }\n"
        "                        }\n"
        "                    }\n"
        "                }\n"
        "            }\n",
        "            \"room.nudge\" -> { // [59v44] 拍一拍双向留着：接收方进聊天列表，不再有顶部胶囊与 2 秒定时\n"
        "                json.optJSONObject(\"nudge\")?.let { nudgeJson ->\n"
        "                    val nudge = parseNudge(nudgeJson) ?: return@let\n"
        "                    _state.update { current ->\n"
        "                        current.copy(pendingNudges = (current.pendingNudges + nudge).takeLast(3))\n"
        "                    }\n"
        "                    if (isNudgeSuppressed(nudge.fromMemberId)) { // [59v44] 勿扰/静音只记红点，不震动、不进聊天\n"
        "                        return@let\n"
        "                    }\n"
        "                    vibrateForNudge(context)\n"
        "                    appendNudgeChat(nudge, nudge.fromNickname + \" 拍了拍你\", countUnread = true) // [59v44]\n"
        "                }\n"
        "            }\n")
    m44 = rep44(m44, "快照待领拍一拍进聊天列表",
        "        if (acceptSnapshotPlayback && playback != null && !_state.value.isOwner) { // [59v31]\n",
        "        for (pending in parseNudges(json.optJSONArray(\"pendingNudges\"))) { // [59v44] 离线待领拍一拍进房后也按接收方文案进聊天列表，不只留红点\n"
        "            appendNudgeChat(pending, pending.fromNickname + \" 拍了拍你\", countUnread = false)\n"
        "        }\n"
        "        if (acceptSnapshotPlayback && playback != null && !_state.value.isOwner) { // [59v31]\n")
    save44(p44, m44, ["[59v44]", "appendNudgeChat", "appendNudgeEcho", "你拍了拍", "拍了拍你"], ["nudgeBanner", "nudgeBannerJob"])
    print("[59v44] patched manager " + MGR)
print("[59v44] manager OK")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p44, u44 = load44(UI)
if "[59v44]" in u44:
    for tok44 in ["220.dp", "height(200.dp)", "0.55f"]:
        if tok44 not in u44:
            die44(UI + " 已有 [59v44] 但缺 " + tok44)
    for gone44 in ["nudgeBanner", "WatchNudgeBanner"]:
        if gone44 in u44:
            die44(UI + " 已有 [59v44] 但仍有 " + gone44)
    print("[59v44] 已应用，跳过 " + UI)
else:
    u44 = rep44(u44, "大厅面板顶部胶囊",
        "                if (state.nudgeBanner != null) { // [59v43] 收到拍一拍胶囊 2 秒\n"
        "                    WatchNudgeBanner(nudge = state.nudgeBanner)\n"
        "                }\n",
        "")
    u44 = rep44(u44, "半屏面板顶部胶囊",
        "        if (state.nudgeBanner != null) { // [59v43] 半屏拍一拍胶囊放面板顶部播放器下方\n"
        "            WatchNudgeBanner(nudge = state.nudgeBanner)\n"
        "            Spacer(Modifier.height(8.dp))\n"
        "        }\n",
        "")
    u44 = rep44(u44, "全屏顶部居中胶囊",
        "        if (state.nudgeBanner != null) { // [59v43] 全屏拍一拍胶囊放顶部居中，不受控制栏淡化影响\n"
        "            Surface(\n"
        "                color = Color.Black.copy(alpha = 0.62f),\n"
        "                contentColor = Color.White,\n"
        "                shape = MaterialTheme.shapes.large,\n"
        "                modifier = Modifier.align(Alignment.TopCenter).padding(top = 12.dp),\n"
        "            ) {\n"
        "                Text(\n"
        "                    text = state.nudgeBanner.fromNickname + \" 拍了拍你\",\n"
        "                    style = MaterialTheme.typography.labelLarge,\n"
        "                    fontWeight = FontWeight.SemiBold,\n"
        "                    modifier = Modifier.padding(horizontal = 14.dp, vertical = 8.dp),\n"
        "                )\n"
        "            }\n"
        "        }\n",
        "")
    u44 = rep44(u44, "删 WatchNudgeBanner 定义",
        "@Composable\n"
        "private fun WatchNudgeBanner(nudge: WatchNudge) { // [59v43] 应用内胶囊 2 秒，不用系统 Toast\n"
        "    Surface(\n"
        "        color = MaterialTheme.colorScheme.inverseSurface,\n"
        "        contentColor = MaterialTheme.colorScheme.inverseOnSurface,\n"
        "        shape = RoundedCornerShape(percent = 50),\n"
        "        modifier = Modifier.fillMaxWidth().padding(horizontal = 14.dp, vertical = 6.dp),\n"
        "    ) {\n"
        "        Text(\n"
        "            text = nudge.fromNickname + \" 拍了拍你\",\n"
        "            style = MaterialTheme.typography.bodyMedium,\n"
        "            fontWeight = FontWeight.SemiBold,\n"
        "            maxLines = 1,\n"
        "            modifier = Modifier.padding(horizontal = 14.dp, vertical = 8.dp),\n"
        "        )\n"
        "    }\n"
        "}\n",
        "")
    u44 = rep44(u44, "全屏成员卡收小调淡",
        "        if (sidesVisible && showMembers) {\n"
        "            Card(\n"
        "                colors = CardDefaults.cardColors(\n"
        "                    containerColor = Color.Black.copy(alpha = 0.88f),\n"
        "                    contentColor = Color.White,\n"
        "                ),\n"
        "                shape = MaterialTheme.shapes.large,\n"
        "                modifier = Modifier\n"
        "                    .alpha(sidesAlpha)\n"
        "                    .align(Alignment.CenterEnd)\n"
        "                    .padding(end = 14.dp, top = 54.dp, bottom = 48.dp)\n"
        "                    .width(300.dp)\n"
        "                    .fillMaxHeight(0.82f),\n"
        "            ) {\n",
        "        if (sidesVisible && showMembers) { // [59v44] 全屏成员卡收小：220x200dp，右贴边 12dp、上下各留约 16dp\n"
        "            Card(\n"
        "                colors = CardDefaults.cardColors(\n"
        "                    containerColor = Color.Black.copy(alpha = 0.55f), // [59v44] 黑卡底色 0.88 -> 0.55，字仍可读、不挡画面\n"
        "                    contentColor = Color.White,\n"
        "                ),\n"
        "                shape = MaterialTheme.shapes.large,\n"
        "                border = BorderStroke(1.dp, Color.White.copy(alpha = 0.35f)), // [59v44] 底色调淡后描边相应调淡\n"
        "                modifier = Modifier\n"
        "                    .alpha(sidesAlpha)\n"
        "                    .align(Alignment.CenterEnd)\n"
        "                    .padding(end = 12.dp, top = 16.dp, bottom = 16.dp)\n"
        "                    .width(220.dp)\n"
        "                    .height(200.dp),\n"
        "            ) {\n")
    u44 = rep44(u44, "全屏成员卡旧尺寸注释",
        "                        onSchedule = { scheduleTarget = it }, // [59v43] 全屏复用右侧 300dp 黑卡区域\n",
        "                        onSchedule = { scheduleTarget = it }, // [59v43][59v44] 全屏复用右侧 220dp 黑卡区域\n")
    save44(p44, u44, ["[59v44]", "220.dp", "height(200.dp)", "0.55f"], ["nudgeBanner", "WatchNudgeBanner"])
    print("[59v44] patched ui " + UI)
print("[59v44] ui OK")
print("[59v44] OK")
PYEOF44
# [59v45] 约定房审计 12 项整改：约定房强制私密只容 2 人（服务端 appointmentRoom）、深链去 pwd 与自动进房、
# 邀请凭证只放内存、拍一拍回显只认服务端 ack、快照待领拍一拍遵勿扰/静音、过期约定不挡新约定与不置顶、
# 过期卡保留删除钮、胶囊文案方向修、全屏成员卡白字分支+280dp、半屏聊天头加约胶囊、全屏系统气泡加深到 0.45；
# 后端 room.password 房主改密/撤销、旧 SHA-256 密码成功加入后静默升 PBKDF2（后端已改、需重部署）。
python3 - <<'PYEOF45'
import pathlib, sys
def die45(m):
    print("[59v45] ERROR " + m, file=sys.stderr); sys.exit(1)
def load45(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die45("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep45(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die45(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save45(path, text, required, absent):
    for token in required:
        if token not in text:
            die45("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die45("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
p45, m45 = load45(MGR)
if "[59v45]" in m45:
    for tok45 in ["appointmentRoom", "inviteCredentials", "pendingNudgeRequests", "setRoomPassword", "harbox://watch-room?server="]:
        if tok45 not in m45:
            die45(MGR + " 已有 [59v45] 但缺 " + tok45)
    for gone45 in ["getQueryParameter(\"pwd\")", "watchInvitePassword", "KEY_INVITE_CRED", "appendNudgeEcho(targetMemberId, nowMs)"]:
        if gone45 in m45:
            die45(MGR + " 已有 [59v45] 但仍有 " + gone45)
    print("[59v45] 已应用，跳过 " + MGR)
else:
    m45 = rep45(m45, "Uri import",
        "import android.content.Intent\n",
        "import android.content.Intent\nimport android.net.Uri // [59v45] 邀请链接编解码\n")
    m45 = rep45(m45, "邀请凭证常量改内存说明",
        "    private const val KEY_INVITE_CRED = \"invite_cred_\" // [59v43] 本机存的邀请凭证（房码 -> 密码）\n",
        "    // [59v45] 邀请凭证只放内存（inviteCredentials），绝不写 SharedPreferences；退出/解散即清。\n")
    m45 = rep45(m45, "内存凭证字段",
        "    @Volatile private var invitePassword = \"\" // [59v43] 邀请链接带入的密码，只进加入框\n",
        "    @Volatile private var invitePassword = \"\" // [59v43] 邀请链接带入的密码，只进加入框\n"
        "    private val inviteCredentials = mutableMapOf<String, String>() // [59v45] 邀请凭证只放内存\n")
    m45 = rep45(m45, "待 ack 拍一拍字段",
        "    private val nudgeSentAt = mutableMapOf<String, Long>() // [59v43] 本地拍一拍 5 秒节流\n",
        "    private val nudgeSentAt = mutableMapOf<String, Long>() // [59v43] 本地拍一拍 5 秒节流\n"
        "    private val pendingNudgeRequests = mutableMapOf<String, Pair<String, Long>>() // [59v45] 待 ack 的拍一拍：requestId 映射目标与发送时间\n")
    m45 = rep45(m45, "createRoom 加 appointment 参数",
        "        initialPlayback: WatchPlaybackInput?,\n"
        "        isPublic: Boolean = true,\n"
        "        showTitle: Boolean = false,\n"
        "        description: String = \"\",\n"
        "    ) {\n",
        "        initialPlayback: WatchPlaybackInput?,\n"
        "        isPublic: Boolean = true,\n"
        "        showTitle: Boolean = false,\n"
        "        description: String = \"\",\n"
        "        appointment: Boolean = false, // [59v45] 约定房：强制私密、只容 2 人\n"
        "    ) {\n")
    m45 = rep45(m45, "建房体强制私密",
        "                    val body = JSONObject()\n"
        "                        .put(\"nickname\", cleanNickname)\n"
        "                        .put(\"isPublic\", isPublic)\n"
        "                        .put(\"showTitle\", showTitle)\n",
        "                    val body = JSONObject()\n"
        "                        .put(\"nickname\", cleanNickname)\n"
        "                        .put(\"isPublic\", if (appointment) false else isPublic) // [59v45] 约定房强制私密\n"
        "                        .put(\"appointmentRoom\", appointment) // [59v45]\n"
        "                        .put(\"showTitle\", showTitle)\n")
    m45 = rep45(m45, "建房回包强制私密",
        "                        isPublic = json.optBoolean(\"isPublic\", isPublic),\n",
        "                        isPublic = if (appointment) false else json.optBoolean(\"isPublic\", isPublic), // [59v45]\n")
    m45 = rep45(m45, "过期约定不置顶",
        "            .filter { it.isActive && (it.proposerId == selfId || it.targetId == selfId) }\n",
        "            .filter { it.isActive && (it.proposerId == selfId || it.targetId == selfId) && System.currentTimeMillis() - it.scheduledAtMs <= 24L * 60L * 60L * 1000L } // [59v45] 超 24 小时过期约定不置顶\n")
    m45 = rep45(m45, "胶囊文案方向",
        "        return Pair(\"约你 \" + other + \"·\" + time + \"·待确认\", true)\n",
        "        return Pair(other + \"约你 · \" + time + \" · 待确认\", true) // [59v45] 被约人读“<发起人>约你”\n")
    m45 = rep45(m45, "邀请文案去密码加真链接",
        "    fun buildInviteText(): String { // [59v43] 邀请链接含谁/什么时候/房码/密码（用户明示）\n"
        "        val current = _state.value\n"
        "        val who = if (current.nickname.isEmpty()) \"我\" else current.nickname\n"
        "        val title = current.playback?.title.orEmpty()\n"
        "        val what = if (title.isEmpty()) \"一起看\" else \"一起看《\" + title + \"》\"\n"
        "        val passwordText = if (roomPassword.isEmpty()) \"无密码\" else \"密码 \" + roomPassword\n"
        "        return who + \"在 \" + formatDateTime(System.currentTimeMillis()) + \" 邀请你\" + what +\n"
        "            \"，房间码 \" + current.roomCode + \"，\" + passwordText +\n"
        "            \"。打开 HarBox 一起看，输入房间码进房。\"\n"
        "    }\n",
        "    fun buildInviteText(): String { // [59v45] 邀请链接只带房码（不带密码）；密码走本机内存凭证或手动输入\n"
        "        val current = _state.value\n"
        "        val who = if (current.nickname.isEmpty()) \"我\" else current.nickname\n"
        "        val title = current.playback?.title.orEmpty()\n"
        "        val what = if (title.isEmpty()) \"一起看\" else \"一起看《\" + title + \"》\"\n"
        "        val link = \"harbox://watch-room?server=\" + Uri.encode(current.serverUrl) +\n"
        "            \"&code=\" + current.roomCode + \"&from=\" + Uri.encode(who)\n"
        "        return who + \"在 \" + formatDateTime(System.currentTimeMillis()) + \" 邀请你\" + what +\n"
        "            \"，房间码 \" + current.roomCode + \"。点链接打开 HarBox 一起看，确认后点加入进房。\\n\" + link\n"
        "    }\n")
    m45 = rep45(m45, "深链只预填房码",
        "    fun applyInvite(intent: Intent?) { // [59v43] 通知/邀请先进大厅，不直接起播\n"
        "        if (intent == null) return\n"
        "        val data = intent.data\n"
        "        val code = intent.getStringExtra(\"watchInviteCode\").orEmpty()\n"
        "            .ifEmpty { data?.getQueryParameter(\"code\").orEmpty() }\n"
        "            .trim().uppercase()\n"
        "        if (!code.matches(Regex(\"[0-9]{6}\"))) return\n"
        "        val password = intent.getStringExtra(\"watchInvitePassword\").orEmpty()\n"
        "            .ifEmpty { data?.getQueryParameter(\"pwd\").orEmpty() }\n"
        "        val inviter = intent.getStringExtra(\"watchInviter\").orEmpty()\n"
        "            .ifEmpty { data?.getQueryParameter(\"from\").orEmpty() }\n"
        "        val appContext = AppContextHolder.context() ?: return\n"
        "        ensureInit(appContext)\n"
        "        invitePassword = password.take(64)\n"
        "        val autoJoin = hasStoredInviteCredential(code)\n"
        "        _state.update {\n"
        "            it.copy(inviteCode = code, inviteAutoJoin = autoJoin, inviterNickname = inviter.take(24))\n"
        "        }\n"
        "    }\n",
        "    fun applyInvite(intent: Intent?) { // [59v45] 邀请链接只预填房码，绝不自动进房、不读 pwd 参数；密码只走本机内存凭证或手动输入\n"
        "        if (intent == null) return\n"
        "        val data = intent.data\n"
        "        val code = intent.getStringExtra(\"watchInviteCode\").orEmpty()\n"
        "            .ifEmpty { data?.getQueryParameter(\"code\").orEmpty() }\n"
        "            .trim().uppercase()\n"
        "        if (!code.matches(Regex(\"[0-9]{6}\"))) return\n"
        "        val inviter = intent.getStringExtra(\"watchInviter\").orEmpty()\n"
        "            .ifEmpty { data?.getQueryParameter(\"from\").orEmpty() }\n"
        "        val appContext = AppContextHolder.context() ?: return\n"
        "        ensureInit(appContext)\n"
        "        _state.update {\n"
        "            it.copy(inviteCode = code, inviteAutoJoin = false, inviterNickname = inviter.take(24))\n"
        "        }\n"
        "    }\n")
    m45 = rep45(m45, "凭证函数改内存",
        "    fun hasStoredInviteCredential(roomCode: String): Boolean { // [59v43] 本机已有凭证才自动进房\n"
        "        val ctx = AppContextHolder.context() ?: return false\n"
        "        return prefs(ctx).getString(KEY_INVITE_CRED + roomCode, \"\").orEmpty().isNotEmpty()\n"
        "    }\n"
        "\n"
        "    fun storedInvitePassword(roomCode: String): String {\n"
        "        val ctx = AppContextHolder.context() ?: return \"\"\n"
        "        return prefs(ctx).getString(KEY_INVITE_CRED + roomCode, \"\").orEmpty()\n"
        "    }\n"
        "\n"
        "    private fun saveInviteCredential(context: Context, roomCode: String, password: String) {\n"
        "        if (roomCode.isEmpty() || password.isEmpty()) return\n"
        "        prefs(context).edit().putString(KEY_INVITE_CRED + roomCode, password).apply()\n"
        "    }\n",
        "    fun hasStoredInviteCredential(roomCode: String): Boolean { // [59v45] 只认本会话内存凭证，重启即失\n"
        "        return inviteCredentials[roomCode].orEmpty().isNotEmpty()\n"
        "    }\n"
        "\n"
        "    fun storedInvitePassword(roomCode: String): String { // [59v45] 只读内存，不读盘\n"
        "        return inviteCredentials[roomCode].orEmpty()\n"
        "    }\n"
        "\n"
        "    private fun saveInviteCredential(context: Context, roomCode: String, password: String) { // [59v45] 凭证只放内存；不写盘，不留痕\n"
        "        if (roomCode.isEmpty() || password.isEmpty()) return\n"
        "        inviteCredentials[roomCode] = password.take(64)\n"
        "    }\n"
        "\n"
        "    fun clearInviteCredential(roomCode: String) { // [59v45] 用后即清\n"
        "        if (roomCode.isEmpty()) inviteCredentials.clear() else inviteCredentials.remove(roomCode)\n"
        "    }\n")
    m45 = rep45(m45, "退出清内存凭证",
        "        roomPassword = \"\" // [59v43]\n"
        "        invitePassword = \"\" // [59v43]\n",
        "        roomPassword = \"\" // [59v43]\n"
        "        invitePassword = \"\" // [59v43]\n"
        "        inviteCredentials.clear() // [59v45] 退出/解散/过期清内存凭证\n")
    m45 = rep45(m45, "拍一拍回显改签名",
        "    private fun appendNudgeEcho(targetMemberId: String, nowMs: Long) { // [59v44] 发送方回显：你拍了拍 <昵称>\n"
        "        val target = _state.value.members.firstOrNull { it.memberId == targetMemberId }\n"
        "        val echo = WatchNudge(\n"
        "            id = \"self-\" + nowMs,\n",
        "    private fun appendNudgeEcho(targetMemberId: String, nowMs: Long, nudgeId: String = \"\") { // [59v45] 只在服务端 ack 后追加回显\n"
        "        val target = _state.value.members.firstOrNull { it.memberId == targetMemberId }\n"
        "        val echo = WatchNudge(\n"
        "            id = if (nudgeId.isEmpty()) \"self-\" + nowMs else nudgeId,\n")
    m45 = rep45(m45, "拍一拍只发不回显",
        "    // [59v43] 拍一拍：本人头像不带拍一拍由 UI 拦；这里只拦自己与 5 秒节流。\n"
        "    fun sendNudge(targetMemberId: String): Boolean {\n"
        "        if (targetMemberId.isEmpty() || targetMemberId == _state.value.selfId) return false\n"
        "        if (!_state.value.connected) return false\n"
        "        val nowMs = System.currentTimeMillis()\n"
        "        val last = nudgeSentAt[targetMemberId] ?: 0L\n"
        "        if (nowMs - last < 5000L) {\n"
        "            _state.update { it.copy(chatError = \"拍一拍太快了，5 秒后再试\") }\n"
        "            return false\n"
        "        }\n"
        "        nudgeSentAt[targetMemberId] = nowMs\n"
        "        send(JSONObject().put(\"type\", \"room.nudge\").put(\"targetMemberId\", targetMemberId))\n"
        "        appendNudgeEcho(targetMemberId, nowMs) // [59v44] 发送方本地回显，不等服务端回包；5 秒节流与本人拦截不变\n"
        "        return true\n"
        "    }\n",
        "    // [59v45] 拍一拍回显只在服务端 ack 后追加（requestId/nudgeId 关联），失败/限流不留假回显。\n"
        "    fun sendNudge(targetMemberId: String): Boolean {\n"
        "        if (targetMemberId.isEmpty() || targetMemberId == _state.value.selfId) return false\n"
        "        if (!_state.value.connected) return false\n"
        "        val nowMs = System.currentTimeMillis()\n"
        "        val last = nudgeSentAt[targetMemberId] ?: 0L\n"
        "        if (nowMs - last < 5000L) {\n"
        "            _state.update { it.copy(chatError = \"拍一拍太快了，5 秒后再试\") }\n"
        "            return false\n"
        "        }\n"
        "        nudgeSentAt[targetMemberId] = nowMs\n"
        "        val requestId = nextRequestId(\"nudge\")\n"
        "        pendingNudgeRequests[requestId] = Pair(targetMemberId, nowMs)\n"
        "        send(JSONObject().put(\"type\", \"room.nudge\").put(\"targetMemberId\", targetMemberId).put(\"requestId\", requestId))\n"
        "        return true\n"
        "    }\n")
    m45 = rep45(m45, "房主改密码入口",
        "    fun clearPendingNudges() { // [59v43] 打开成员列表即清待领拍一拍\n"
        "        if (_state.value.pendingNudges.isEmpty()) return\n"
        "        _state.update { it.copy(pendingNudges = emptyList()) }\n"
        "        send(JSONObject().put(\"type\", \"room.nudges_read\"))\n"
        "    }\n",
        "    fun clearPendingNudges() { // [59v43] 打开成员列表即清待领拍一拍\n"
        "        if (_state.value.pendingNudges.isEmpty()) return\n"
        "        _state.update { it.copy(pendingNudges = emptyList()) }\n"
        "        send(JSONObject().put(\"type\", \"room.nudges_read\"))\n"
        "    }\n"
        "\n"
        "    fun setRoomPassword(password: String) { // [59v45] 房主改密码/撤销：空密码即撤销；走服务端 room.password，UI 入口待接\n"
        "        if (!_state.value.isOwner || !_state.value.connected) return\n"
        "        val message = JSONObject().put(\"type\", \"room.password\")\n"
        "        if (password.isEmpty()) message.put(\"revoke\", true) else message.put(\"password\", password.take(64))\n"
        "        send(message)\n"
        "    }\n")
    m45 = rep45(m45, "ack 关联拍一拍",
        "            \"ack\" -> {\n"
        "                val playback = parsePlayback(json.optJSONObject(\"playback\"), serverTime)\n",
        "            \"ack\" -> {\n"
        "                val ackRequestId = json.optStringClean(\"requestId\") // [59v45] 拍一拍 ack 关联\n"
        "                val pendingNudge = pendingNudgeRequests.remove(ackRequestId)\n"
        "                val ackNudgeId = json.optStringClean(\"nudgeId\")\n"
        "                if (pendingNudge != null && ackNudgeId.isNotEmpty()) {\n"
        "                    appendNudgeEcho(pendingNudge.first, pendingNudge.second, ackNudgeId)\n"
        "                }\n"
        "                val playback = parsePlayback(json.optJSONObject(\"playback\"), serverTime)\n")
    m45 = rep45(m45, "错误清待 ack 拍一拍",
        "    private fun handleError(context: Context, json: JSONObject) {\n"
        "        val code = json.optStringClean(\"code\")\n",
        "    private fun handleError(context: Context, json: JSONObject) {\n"
        "        val code = json.optStringClean(\"code\")\n"
        "        val failedNudgeRequestId = json.optStringClean(\"requestId\") // [59v45] 拍一拍被拒：清待 ack，不留回显\n"
        "        if (failedNudgeRequestId.isNotEmpty()) pendingNudgeRequests.remove(failedNudgeRequestId)\n")
    m45 = rep45(m45, "快照待领拍一拍遵勿扰",
        "        for (pending in parseNudges(json.optJSONArray(\"pendingNudges\"))) { // [59v44] 离线待领拍一拍进房后也按接收方文案进聊天列表，不只留红点\n"
        "            appendNudgeChat(pending, pending.fromNickname + \" 拍了拍你\", countUnread = false)\n"
        "        }\n",
        "        for (pending in parseNudges(json.optJSONArray(\"pendingNudges\"))) { // [59v45] 离线待领拍一拍：勿扰/静音只记红点，不进聊天；否则按接收方文案进聊天列表\n"
        "            if (!isNudgeSuppressed(pending.fromMemberId)) {\n"
        "                appendNudgeChat(pending, pending.fromNickname + \" 拍了拍你\", countUnread = false)\n"
        "            }\n"
        "        }\n")
    save45(p45, m45, ["[59v45]", "appointmentRoom", "inviteCredentials", "pendingNudgeRequests", "setRoomPassword", "harbox://watch-room?server=", "clearInviteCredential"], ["getQueryParameter(\"pwd\")", "watchInvitePassword", "KEY_INVITE_CRED", "appendNudgeEcho(targetMemberId, nowMs)", "\"约你 \" + other"])
    print("[59v45] patched manager " + MGR)
print("[59v45] manager OK")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p45, u45 = load45(UI)
if "[59v45]" in u45:
    for tok45 in ["height(280.dp)", "overlay = true", "Color.Black.copy(alpha = 0.45f)", "删除约定"]:
        if tok45 not in u45:
            die45(UI + " 已有 [59v45] 但缺 " + tok45)
    for gone45 in ["inviteAutoJoined", "height(200.dp)", "Color.Black.copy(alpha = 0.18f)"]:
        if gone45 in u45:
            die45(UI + " 已有 [59v45] 但仍有 " + gone45)
    print("[59v45] 已应用，跳过 " + UI)
else:
    u45 = rep45(u45, "邀请只预填不自动进房",
        "    var inviteAutoJoined by remember { mutableStateOf(false) } // [59v43]\n"
        "    LaunchedEffect(state.inviteCode) { // [59v43] 邀请链接：本机已有凭证自动进房，不用输密码；否则只预填密码，等用户点加入\n"
        "        if (state.inviteCode.isEmpty() || inviteAutoJoined) return@LaunchedEffect\n"
        "        mode = 1\n"
        "        roomCode = state.inviteCode\n"
        "        password = WatchRoomManager.takeInvitePassword()\n"
        "        if (password.isEmpty()) password = WatchRoomManager.storedInvitePassword(state.inviteCode)\n"
        "        val name = nickname.ifEmpty { state.nickname }\n"
        "        if (state.inviteAutoJoin && name.isNotEmpty()) {\n"
        "            inviteAutoJoined = true\n"
        "            WatchRoomManager.joinRoom(context, state.inviteCode, name, password)\n"
        "        }\n"
        "    }\n",
        "    LaunchedEffect(state.inviteCode) { // [59v45] 邀请链接只预填房码与本会话内存凭证密码，绝不自动进房，等用户点加入确认\n"
        "        if (state.inviteCode.isEmpty()) return@LaunchedEffect\n"
        "        mode = 1\n"
        "        roomCode = state.inviteCode\n"
        "        if (password.isEmpty()) password = WatchRoomManager.storedInvitePassword(state.inviteCode)\n"
        "    }\n")
    u45 = rep45(u45, "建房传约定标志",
        "                            WatchRoomManager.createRoom(\n"
        "                                context,\n"
        "                                nickname,\n"
        "                                password,\n"
        "                                initialPlayback,\n"
        "                                isPublic,\n"
        "                                showTitle,\n"
        "                                description,\n"
        "                            )\n",
        "                            WatchRoomManager.createRoom(\n"
        "                                context,\n"
        "                                nickname,\n"
        "                                password,\n"
        "                                initialPlayback,\n"
        "                                isPublic,\n"
        "                                showTitle,\n"
        "                                description,\n"
        "                                appointment = WatchRoomManager.activeScheduleForSelf()?.status == \"confirmed\", // [59v45] 已确认约定建房即约定房：强制私密、只容 2 人\n"
        "                            )\n")
    u45 = rep45(u45, "成员列表加 overlay 参数",
        "private fun WatchMemberList(\n"
        "    state: WatchRoomState,\n"
        "    modifier: Modifier = Modifier,\n"
        "    enabled: Boolean = true, // [59v41]\n"
        "    onSchedule: ((WatchMember) -> Unit)? = null, // [59v43]\n"
        ") {\n",
        "private fun WatchMemberList(\n"
        "    state: WatchRoomState,\n"
        "    modifier: Modifier = Modifier,\n"
        "    enabled: Boolean = true, // [59v41]\n"
        "    onSchedule: ((WatchMember) -> Unit)? = null, // [59v43]\n"
        "    overlay: Boolean = false, // [59v45] 全屏黑卡白字分支\n"
        ") {\n")
    u45 = rep45(u45, "成员列表黑卡收紧边距",
        "        contentPadding = androidx.compose.foundation.layout.PaddingValues(16.dp),\n"
        "        verticalArrangement = Arrangement.spacedBy(10.dp),\n",
        "        contentPadding = androidx.compose.foundation.layout.PaddingValues(if (overlay) 8.dp else 16.dp), // [59v45] 黑卡内边距收小，首位成员按钮不被腰斩\n"
        "        verticalArrangement = Arrangement.spacedBy(if (overlay) 6.dp else 10.dp),\n")
    u45 = rep45(u45, "成员列表传 overlay",
        "            WatchMemberRow(state = state, member = member, enabled = enabled, onSchedule = onSchedule) // [59v41][59v43]\n",
        "            WatchMemberRow(state = state, member = member, enabled = enabled, onSchedule = onSchedule, overlay = overlay) // [59v41][59v43][59v45]\n")
    u45 = rep45(u45, "成员行加 overlay 参数",
        "private fun WatchMemberRow(\n"
        "    state: WatchRoomState,\n"
        "    member: WatchMember,\n"
        "    enabled: Boolean = true, // [59v41]\n"
        "    onSchedule: ((WatchMember) -> Unit)? = null, // [59v43]\n"
        ") {\n",
        "private fun WatchMemberRow(\n"
        "    state: WatchRoomState,\n"
        "    member: WatchMember,\n"
        "    enabled: Boolean = true, // [59v41]\n"
        "    onSchedule: ((WatchMember) -> Unit)? = null, // [59v43]\n"
        "    overlay: Boolean = false, // [59v45] 全屏黑卡白字分支\n"
        ") {\n")
    u45 = rep45(u45, "成员行昵称白字",
        "            Text(\n"
        "                text = member.nickname +\n"
        "                    if (member.memberId == state.selfId) \"（我）\" else \"\" +\n"
        "                    if (member.isOwner) \" · 房主\" else \"\",\n"
        "                style = MaterialTheme.typography.bodyLarge,\n"
        "                color = MaterialTheme.colorScheme.onSurface,\n",
        "            Text(\n"
        "                text = member.nickname +\n"
        "                    if (member.memberId == state.selfId) \"（我）\" else \"\" +\n"
        "                    if (member.isOwner) \" · 房主\" else \"\",\n"
        "                style = MaterialTheme.typography.bodyLarge,\n"
        "                color = if (overlay) Color.White else MaterialTheme.colorScheme.onSurface, // [59v45] 全屏黑卡白字\n")
    u45 = rep45(u45, "成员行待领红字",
        "                Text(\n"
        "                    text = \"拍一拍待查看\",\n"
        "                    style = MaterialTheme.typography.bodySmall,\n"
        "                    color = MaterialTheme.colorScheme.error,\n"
        "                )\n",
        "                Text(\n"
        "                    text = \"拍一拍待查看\",\n"
        "                    style = MaterialTheme.typography.bodySmall,\n"
        "                    color = if (overlay) Color(0xFFFF8A80) else MaterialTheme.colorScheme.error, // [59v45]\n"
        "                )\n")
    u45 = rep45(u45, "成员行状态白字",
        "                color = if (member.error.isNullOrEmpty()) {\n"
        "                    MaterialTheme.colorScheme.onSurfaceVariant\n"
        "                } else {\n"
        "                    MaterialTheme.colorScheme.error\n"
        "                },\n",
        "                color = if (overlay) Color.White.copy(alpha = 0.72f) else if (member.error.isNullOrEmpty()) { // [59v45] 全屏黑卡白字\n"
        "                    MaterialTheme.colorScheme.onSurfaceVariant\n"
        "                } else {\n"
        "                    MaterialTheme.colorScheme.error\n"
        "                },\n")
    u45 = rep45(u45, "成员行拍一拍白字",
        "                TextButton(\n"
        "                    onClick = { WatchRoomManager.sendNudge(member.memberId) },\n"
        "                    enabled = enabled,\n"
        "                ) { Text(\"拍一拍\") }\n",
        "                TextButton(\n"
        "                    onClick = { WatchRoomManager.sendNudge(member.memberId) },\n"
        "                    enabled = enabled,\n"
        "                ) { Text(\"拍一拍\", color = if (overlay) Color.White else Color.Unspecified) } // [59v45]\n")
    u45 = rep45(u45, "成员行静音白字",
        "                TextButton(\n"
        "                    onClick = { WatchRoomManager.toggleMuteMember(member.memberId) },\n"
        "                    enabled = enabled,\n"
        "                ) { Text(if (WatchRoomManager.isMemberMuted(member.memberId)) \"已静音\" else \"静音\") }\n",
        "                TextButton(\n"
        "                    onClick = { WatchRoomManager.toggleMuteMember(member.memberId) },\n"
        "                    enabled = enabled,\n"
        "                ) { Text(if (WatchRoomManager.isMemberMuted(member.memberId)) \"已静音\" else \"静音\", color = if (overlay) Color.White else Color.Unspecified) } // [59v45]\n")
    u45 = rep45(u45, "成员行约看白字",
        "                if (onSchedule != null) {\n"
        "                    TextButton(\n"
        "                        onClick = { onSchedule(member) },\n"
        "                        enabled = enabled,\n"
        "                    ) { Text(\"约看\") }\n"
        "                }\n",
        "                if (onSchedule != null) {\n"
        "                    TextButton(\n"
        "                        onClick = { onSchedule(member) },\n"
        "                        enabled = enabled,\n"
        "                    ) { Text(\"约看\", color = if (overlay) Color.White else Color.Unspecified) } // [59v45]\n"
        "                }\n")
    u45 = rep45(u45, "成员行转房主白字",
        "                TextButton(\n"
        "                    onClick = { WatchRoomManager.transferOwner(member.memberId) },\n"
        "                    enabled = enabled, // [59v41]\n"
        "                ) {\n"
        "                    Text(\"转房主\")\n"
        "                }\n",
        "                TextButton(\n"
        "                    onClick = { WatchRoomManager.transferOwner(member.memberId) },\n"
        "                    enabled = enabled, // [59v41]\n"
        "                ) {\n"
        "                    Text(\"转房主\", color = if (overlay) Color.White else Color.Unspecified) // [59v45]\n"
        "                }\n")
    u45 = rep45(u45, "全屏成员卡加高",
        "                    .width(220.dp)\n"
        "                    .height(200.dp),\n",
        "                    .width(220.dp)\n"
        "                    .height(280.dp), // [59v45] 200dp 太矮、首位成员按钮被腰斩\n")
    u45 = rep45(u45, "全屏成员列表走白字分支",
        "                        onSchedule = { scheduleTarget = it }, // [59v43][59v44] 全屏复用右侧 220dp 黑卡区域\n",
        "                        overlay = true, // [59v45] 黑卡白字\n"
        "                        onSchedule = { scheduleTarget = it }, // [59v43][59v44] 全屏复用右侧 220dp 黑卡区域\n")
    u45 = rep45(u45, "半屏约胶囊状态",
        "    var selectedMember by remember { mutableStateOf<WatchMember?>(null) } // [59v43] 半屏点头像开底部小卡片\n"
        "    var scheduleTarget by remember { mutableStateOf<WatchMember?>(null) } // [59v43]\n",
        "    var selectedMember by remember { mutableStateOf<WatchMember?>(null) } // [59v43] 半屏点头像开底部小卡片\n"
        "    var scheduleTarget by remember { mutableStateOf<WatchMember?>(null) } // [59v43]\n"
        "    var showScheduleDetail by remember { mutableStateOf(false) } // [59v45] 半屏约胶囊详情弹窗\n")
    u45 = rep45(u45, "半屏聊天头行加约胶囊",
        "                    Text(\n"
        "                        text = \"${state.onlineCount} 人一起看\",\n"
        "                        style = MaterialTheme.typography.bodySmall,\n"
        "                        color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
        "                    )\n"
        "                }\n",
        "                    Text(\n"
        "                        text = \"${state.onlineCount} 人一起看\",\n"
        "                        style = MaterialTheme.typography.bodySmall,\n"
        "                        color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
        "                    )\n"
        "                    Spacer(Modifier.weight(1f)) // [59v45] 半屏约胶囊放聊天头行右侧，与大厅同口径\n"
        "                    WatchRoomManager.activeScheduleForSelf()?.let { schedule ->\n"
        "                        WatchScheduleCapsule(state = state, schedule = schedule, onClick = { showScheduleDetail = true })\n"
        "                    }\n"
        "                }\n"
        "                if (showScheduleDetail) { // [59v45]\n"
        "                    WatchRoomManager.activeScheduleForSelf()?.let { schedule ->\n"
        "                        AlertDialog(\n"
        "                            onDismissRequest = { showScheduleDetail = false },\n"
        "                            title = { Text(\"约看\") },\n"
        "                            text = { WatchScheduleCard(state = state, schedule = schedule) },\n"
        "                            confirmButton = {\n"
        "                                TextButton(onClick = { showScheduleDetail = false }) { Text(\"关闭\") }\n"
        "                            },\n"
        "                        )\n"
        "                    }\n"
        "                }\n")
    u45 = rep45(u45, "过期约定卡保留删除钮",
        "                    } else if (schedule.status == \"pending\") {\n"
        "                        OutlinedButton(\n"
        "                            onClick = { WatchRoomManager.cancelSchedule(schedule.id) },\n"
        "                            modifier = Modifier.weight(1f).height(44.dp),\n"
        "                        ) { Text(\"取消约定\") }\n"
        "                    }\n"
        "                }\n"
        "            }\n",
        "                    } else if (schedule.status == \"pending\") {\n"
        "                        OutlinedButton(\n"
        "                            onClick = { WatchRoomManager.cancelSchedule(schedule.id) },\n"
        "                            modifier = Modifier.weight(1f).height(44.dp),\n"
        "                        ) { Text(\"取消约定\") }\n"
        "                    }\n"
        "                }\n"
        "            } else { // [59v45] 已过期约定仍保留取消/删除按钮，不死锁\n"
        "                Spacer(Modifier.height(8.dp))\n"
        "                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {\n"
        "                    OutlinedButton(\n"
        "                        onClick = { WatchRoomManager.cancelSchedule(schedule.id) },\n"
        "                        modifier = Modifier.weight(1f).height(44.dp),\n"
        "                    ) { Text(\"删除约定\") }\n"
        "                }\n"
        "            }\n")
    u45 = rep45(u45, "全屏系统气泡加深",
        "                overlay -> Color.Black.copy(alpha = 0.18f)\n",
        "                overlay -> Color.Black.copy(alpha = 0.45f) // [59v45] 全屏亮视频上系统气泡加深，含拍一拍行\n")
    u45 = rep45(u45, "全屏气泡描边加粗",
        "                    border = if (overlay) BorderStroke(1.dp, Color.White.copy(alpha = 0.55f)) else null,\n",
        "                    border = if (overlay) BorderStroke(1.dp, Color.White.copy(alpha = 0.70f)) else null, // [59v45]\n")
    save45(p45, u45, ["[59v45]", "height(280.dp)", "overlay = true", "Color.Black.copy(alpha = 0.45f)", "删除约定", "appointment = WatchRoomManager.activeScheduleForSelf()"], ["inviteAutoJoined", "height(200.dp)", "Color.Black.copy(alpha = 0.18f)"])
    print("[59v45] patched ui " + UI)
print("[59v45] ui OK")
print("[59v45] OK")
PYEOF45

# [59v46] 59v45 复查 4 项整改：M1 约定持久化到本机（已确认约定落盘，入口页“为这次约定建房”直达，房内 schedules 退出即空不再作触发条件）；
# M2 约定房身份白名单（建房传被约人昵称，服务端只放该昵称首次加入并绑定 memberId，满员/昵称不符回 APPOINTMENT_ONLY；未传昵称的老约定房只按两人上限拦）；
# M3 邀请凭证 24 小时 TTL（内存 Pair<密码,过期>，过期即清）+ 房主改密/撤销 UI 入口（ack 后旧凭证失效）+ 初始化清理旧版 invite_cred_* 落盘键；
# M4 全屏系统气泡黑底 0.45→0.55（实算对比度 4.74 达标）。后端 room.js 同步改（见 backend_patch.py 说明），需重部署 Worker。
python3 - <<'PYEOF46'
import pathlib, sys
def die46(m):
    print("[59v46] ERROR " + m, file=sys.stderr); sys.exit(1)
def load46(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die46("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep46(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die46(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save46(path, text, required, absent):
    for token in required:
        if token not in text:
            die46("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die46("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
p46, m46 = load46(MGR)
if "[59v46]" in m46:
    for tok46 in ["appointmentSchedule", "appointmentInviteeNickname", "pendingPasswordRequests", "KEY_APPOINTMENT", "INVITE_CRED_PREFIX"]:
        if tok46 not in m46:
            die46(MGR + " 已有 [59v46] 但缺 " + tok46)
    print("[59v46] 已应用，跳过 " + MGR)
else:
    m46 = rep46(m46, "state 加持久化约定",
        "    val schedules: List<WatchSchedule> = emptyList(), // [59v43] 约看，只含与本人有关的\n",
        "    val schedules: List<WatchSchedule> = emptyList(), // [59v43] 约看，只含与本人有关的\n"
        "    val appointmentSchedule: WatchSchedule? = null, // [59v46] 本机持久化的已确认约定，退出房间后仍可为它建约定房\n")
    m46 = rep46(m46, "state 加 hasPassword",
        "    val showTitle: Boolean = false,\n",
        "    val showTitle: Boolean = false,\n"
        "    val hasPassword: Boolean = false, // [59v46] 大厅房主改密卡显示用，快照回填\n")
    m46 = rep46(m46, "约定持久化常量",
        "    private const val KEY_REMINDED = \"reminded_\" // [59v43] 已提醒过的约定\n",
        "    private const val KEY_REMINDED = \"reminded_\" // [59v43] 已提醒过的约定\n"
        "    private const val KEY_APPOINTMENT = \"appointment_schedule_json\" // [59v46] 已确认约定本机持久化\n"
        "    private const val INVITE_CRED_PREFIX = \"invite_cred_\" // [59v46] 旧版落盘凭证前缀，初始化时清理\n")
    m46 = rep46(m46, "凭证 TTL 字段",
        "    private val inviteCredentials = mutableMapOf<String, String>() // [59v45] 邀请凭证只放内存\n",
        "    private val inviteCredentials = mutableMapOf<String, Pair<String, Long>>() // [59v46] 邀请凭证只放内存，带 24 小时过期\n"
        "    private val pendingPasswordRequests = mutableSetOf<String>() // [59v46] 待 ack 的房主改密请求\n")
    m46 = rep46(m46, "初始化读约定清旧键",
        "            startPeriodic()\n"
        "            scanSchedulesOnEntry(ctx) // [59v43] 进 App 扫一次约定提醒\n"
        "        }\n"
        "        val current = _state.value\n",
        "            startPeriodic()\n"
        "            loadAppointmentSchedule(ctx) // [59v46] 读回已确认约定，入口页可为它建约定房\n"
        "            scanSchedulesOnEntry(ctx) // [59v43] 进 App 扫一次约定提醒\n"
        "        }\n"
        "        clearLegacyInviteCredentials(ctx) // [59v46] 旧版 invite_cred_* 落盘凭证只清不读\n"
        "        expireAppointmentSchedule(ctx) // [59v46] 过期约定不留建房入口\n"
        "        val current = _state.value\n")
    m46 = rep46(m46, "createRoom 加被约人昵称参数",
        "        description: String = \"\",\n"
        "        appointment: Boolean = false, // [59v45] 约定房：强制私密、只容 2 人\n"
        "    ) {\n",
        "        description: String = \"\",\n"
        "        appointment: Boolean = false, // [59v45] 约定房：强制私密、只容 2 人\n"
        "        appointmentTargetNickname: String = \"\", // [59v46] 约定对方昵称，服务端只放该昵称进房\n"
        "    ) {\n")
    m46 = rep46(m46, "建房体传被约人昵称",
        "                        .put(\"appointmentRoom\", appointment) // [59v45]\n",
        "                        .put(\"appointmentRoom\", appointment) // [59v45]\n"
        "                        .put(\"appointmentInviteeNickname\", appointmentTargetNickname.take(24)) // [59v46]\n")
    m46 = rep46(m46, "凭证函数加 TTL",
        "    fun hasStoredInviteCredential(roomCode: String): Boolean { // [59v45] 只认本会话内存凭证，重启即失\n"
        "        return inviteCredentials[roomCode].orEmpty().isNotEmpty()\n"
        "    }\n"
        "\n"
        "    fun storedInvitePassword(roomCode: String): String { // [59v45] 只读内存，不读盘\n"
        "        return inviteCredentials[roomCode].orEmpty()\n"
        "    }\n"
        "\n"
        "    private fun saveInviteCredential(context: Context, roomCode: String, password: String) { // [59v45] 凭证只放内存；不写盘，不留痕\n"
        "        if (roomCode.isEmpty() || password.isEmpty()) return\n"
        "        inviteCredentials[roomCode] = password.take(64)\n"
        "    }\n",
        "    fun hasStoredInviteCredential(roomCode: String): Boolean { // [59v46] 只认未过期的内存凭证，24 小时后失效\n"
        "        return storedInvitePassword(roomCode).isNotEmpty()\n"
        "    }\n"
        "\n"
        "    fun storedInvitePassword(roomCode: String): String { // [59v46] 只读内存不读盘；过期即清即失\n"
        "        val entry = inviteCredentials[roomCode] ?: return \"\"\n"
        "        if (System.currentTimeMillis() > entry.second) {\n"
        "            inviteCredentials.remove(roomCode)\n"
        "            return \"\"\n"
        "        }\n"
        "        return entry.first\n"
        "    }\n"
        "\n"
        "    private fun saveInviteCredential(context: Context, roomCode: String, password: String) { // [59v46] 凭证只放内存，24 小时过期；不写盘，不留痕\n"
        "        if (roomCode.isEmpty() || password.isEmpty()) return\n"
        "        inviteCredentials[roomCode] = Pair(password.take(64), System.currentTimeMillis() + 24L * 60L * 60L * 1000L)\n"
        "    }\n")
    m46 = rep46(m46, "约定持久化函数",
        "    fun clearScheduleNotice() { // [59v43] 站内卡手动关闭\n",
        "    fun persistedAppointment(): WatchSchedule? { // [59v46] 入口页可建房的已确认约定；过期返回 null\n"
        "        val schedule = _state.value.appointmentSchedule ?: return null\n"
        "        if (schedule.status != \"confirmed\") return null\n"
        "        if (System.currentTimeMillis() - schedule.scheduledAtMs > 24L * 60L * 60L * 1000L) return null\n"
        "        return schedule\n"
        "    }\n"
        "\n"
        "    fun appointmentOtherName(schedule: WatchSchedule): String { // [59v46] 对方昵称按本机昵称比对，旧房间 memberId 跨房失效不用\n"
        "        val me = _state.value.nickname.trim()\n"
        "        return if (me.isNotEmpty() && me == schedule.proposerNickname) schedule.targetNickname else schedule.proposerNickname\n"
        "    }\n"
        "\n"
        "    private fun saveAppointmentSchedule(context: Context, schedule: WatchSchedule) { // [59v46] 已确认约定落本机，退出房间后仍可建约定房\n"
        "        if (schedule.status != \"confirmed\") return\n"
        "        val json = JSONObject()\n"
        "            .put(\"id\", schedule.id)\n"
        "            .put(\"proposerId\", schedule.proposerId)\n"
        "            .put(\"proposerNickname\", schedule.proposerNickname)\n"
        "            .put(\"targetId\", schedule.targetId)\n"
        "            .put(\"targetNickname\", schedule.targetNickname)\n"
        "            .put(\"scheduledAtMs\", schedule.scheduledAtMs)\n"
        "            .put(\"episodeIndex\", schedule.episodeIndex)\n"
        "            .put(\"title\", schedule.title)\n"
        "            .put(\"vodId\", schedule.vodId)\n"
        "            .put(\"status\", schedule.status)\n"
        "            .put(\"createdAt\", schedule.createdAt)\n"
        "        prefs(context).edit().putString(KEY_APPOINTMENT, json.toString()).apply()\n"
        "        _state.update { it.copy(appointmentSchedule = schedule) }\n"
        "    }\n"
        "\n"
        "    private fun loadAppointmentSchedule(context: Context) { // [59v46] 进 App 读回已确认约定\n"
        "        val raw = prefs(context).getString(KEY_APPOINTMENT, \"\").orEmpty()\n"
        "        if (raw.isEmpty()) return\n"
        "        val schedule = runCatching { parseSchedule(JSONObject(raw)) }.getOrNull() ?: return\n"
        "        if (schedule.status != \"confirmed\" || System.currentTimeMillis() - schedule.scheduledAtMs > 24L * 60L * 60L * 1000L) {\n"
        "            clearAppointmentSchedule(context)\n"
        "            return\n"
        "        }\n"
        "        _state.update { it.copy(appointmentSchedule = schedule) }\n"
        "    }\n"
        "\n"
        "    private fun clearAppointmentSchedule(context: Context) { // [59v46] 约定取消/拒绝/过期即清本机持久化\n"
        "        prefs(context).edit().remove(KEY_APPOINTMENT).apply()\n"
        "        _state.update { it.copy(appointmentSchedule = null) }\n"
        "    }\n"
        "\n"
        "    private fun expireAppointmentSchedule(context: Context) { // [59v46] 过期约定不留建房入口\n"
        "        val schedule = _state.value.appointmentSchedule ?: return\n"
        "        if (System.currentTimeMillis() - schedule.scheduledAtMs > 24L * 60L * 60L * 1000L) clearAppointmentSchedule(context)\n"
        "    }\n"
        "\n"
        "    private fun clearLegacyInviteCredentials(context: Context) { // [59v46] 旧版 invite_cred_* 落盘凭证只清不读\n"
        "        val editor = prefs(context).edit()\n"
        "        var removed = false\n"
        "        for (key in prefs(context).all.keys) {\n"
        "            if (key.startsWith(INVITE_CRED_PREFIX)) {\n"
        "                editor.remove(key)\n"
        "                removed = true\n"
        "            }\n"
        "        }\n"
        "        if (removed) editor.apply()\n"
        "    }\n"
        "\n"
        "    fun clearScheduleNotice() { // [59v43] 站内卡手动关闭\n")
    m46 = rep46(m46, "改密走 ack 关联",
        "    fun setRoomPassword(password: String) { // [59v45] 房主改密码/撤销：空密码即撤销；走服务端 room.password，UI 入口待接\n"
        "        if (!_state.value.isOwner || !_state.value.connected) return\n"
        "        val message = JSONObject().put(\"type\", \"room.password\")\n"
        "        if (password.isEmpty()) message.put(\"revoke\", true) else message.put(\"password\", password.take(64))\n"
        "        send(message)\n"
        "    }\n",
        "    fun setRoomPassword(password: String) { // [59v46] 房主改密码/撤销：空密码即撤销；ack 后旧邀请凭证失效\n"
        "        if (!_state.value.isOwner || !_state.value.connected) return\n"
        "        val requestId = nextRequestId(\"roompw\")\n"
        "        pendingPasswordRequests.add(requestId)\n"
        "        val message = JSONObject().put(\"type\", \"room.password\").put(\"requestId\", requestId)\n"
        "        if (password.isEmpty()) message.put(\"revoke\", true) else message.put(\"password\", password.take(64))\n"
        "        send(message)\n"
        "    }\n")
    m46 = rep46(m46, "约定确认即持久化",
        "                    refreshScheduleReminders(context) // [59v43] 确认后排本地提醒，取消/拒绝清提醒\n"
        "                }\n"
        "            }\n",
        "                    refreshScheduleReminders(context) // [59v43] 确认后排本地提醒，取消/拒绝清提醒\n"
        "                    if (schedule.status == \"confirmed\") saveAppointmentSchedule(context, schedule) else if (schedule.id == _state.value.appointmentSchedule?.id) clearAppointmentSchedule(context) // [59v46] 约定确认即持久化，取消/拒绝即清\n"
        "                }\n"
        "            }\n")
    m46 = rep46(m46, "快照带回约定即持久化",
        "        refreshScheduleReminders(context) // [59v43] 快照带回约定时补排本地提醒\n"
        "        scanSchedulesOnEntry(context) // [59v43] 进房也扫一次过期约定\n",
        "        _state.value.schedules.filter { it.status == \"confirmed\" }.maxByOrNull { it.scheduledAtMs }?.let { saveAppointmentSchedule(context, it) } // [59v46] 快照带回已确认约定即持久化\n"
        "        refreshScheduleReminders(context) // [59v43] 快照带回约定时补排本地提醒\n"
        "        scanSchedulesOnEntry(context) // [59v43] 进房也扫一次过期约定\n")
    m46 = rep46(m46, "改密 ack 清旧凭证",
        "                if (pendingNudge != null && ackNudgeId.isNotEmpty()) {\n"
        "                    appendNudgeEcho(pendingNudge.first, pendingNudge.second, ackNudgeId)\n"
        "                }\n",
        "                if (pendingNudge != null && ackNudgeId.isNotEmpty()) {\n"
        "                    appendNudgeEcho(pendingNudge.first, pendingNudge.second, ackNudgeId)\n"
        "                }\n"
        "                if (pendingPasswordRequests.remove(ackRequestId)) { // [59v46] 房主改密 ack：旧邀请凭证失效\n"
        "                    clearInviteCredential(_state.value.roomCode)\n"
        "                    _state.update { it.copy(chatError = \"房间密码已更新，旧邀请凭证已失效\") }\n"
        "                }\n")
    m46 = rep46(m46, "改密被拒清待 ack",
        "        val failedNudgeRequestId = json.optStringClean(\"requestId\") // [59v45] 拍一拍被拒：清待 ack，不留回显\n"
        "        if (failedNudgeRequestId.isNotEmpty()) pendingNudgeRequests.remove(failedNudgeRequestId)\n",
        "        val failedNudgeRequestId = json.optStringClean(\"requestId\") // [59v45] 拍一拍被拒：清待 ack，不留回显\n"
        "        if (failedNudgeRequestId.isNotEmpty()) pendingNudgeRequests.remove(failedNudgeRequestId)\n"
        "        if (failedNudgeRequestId.isNotEmpty()) pendingPasswordRequests.remove(failedNudgeRequestId) // [59v46] 改密被拒清待 ack\n")
    m46 = rep46(m46, "APPOINTMENT_ONLY 文案 handleError",
        "            \"PASSWORD_WRONG\" -> \"房间密码错误\"\n"
        "            \"RATE_LIMITED\" -> \"操作太频繁，请稍后再试\"\n"
        "            \"FORBIDDEN\" -> \"只有房主可以这样操作\"\n",
        "            \"PASSWORD_WRONG\" -> \"房间密码错误\"\n"
        "            \"APPOINTMENT_ONLY\" -> \"约定房只接受被约人加入\" // [59v46]\n"
        "            \"RATE_LIMITED\" -> \"操作太频繁，请稍后再试\"\n"
        "            \"FORBIDDEN\" -> \"只有房主可以这样操作\"\n")
    m46 = rep46(m46, "APPOINTMENT_ONLY 文案 errorMessage",
        "            \"PASSWORD_WRONG\" -> \"房间密码错误\"\n"
        "            \"RATE_LIMITED\" -> \"操作太频繁，请稍后再试\"\n"
        "            else -> json.optStringClean(\"message\").ifEmpty { fallback }\n",
        "            \"PASSWORD_WRONG\" -> \"房间密码错误\"\n"
        "            \"APPOINTMENT_ONLY\" -> \"约定房只接受被约人加入\" // [59v46]\n"
        "            \"RATE_LIMITED\" -> \"操作太频繁，请稍后再试\"\n"
        "            else -> json.optStringClean(\"message\").ifEmpty { fallback }\n")
    m46 = rep46(m46, "快照回填 hasPassword",
        "                isOwner = self?.optBoolean(\"isOwner\", current.isOwner) ?: current.isOwner,\n"
        "                isPublic = room?.optBoolean(\"isPublic\", current.isPublic) ?: current.isPublic,\n",
        "                isOwner = self?.optBoolean(\"isOwner\", current.isOwner) ?: current.isOwner,\n"
        "                isPublic = room?.optBoolean(\"isPublic\", current.isPublic) ?: current.isPublic,\n"
        "                hasPassword = room?.optBoolean(\"hasPassword\", current.hasPassword) ?: current.hasPassword, // [59v46]\n")
    m46 = rep46(m46, "退出清 hasPassword",
        "                roomCode = \"\",\n"
        "                selfId = \"\",\n"
        "                isOwner = false,\n",
        "                roomCode = \"\",\n"
        "                selfId = \"\",\n"
        "                isOwner = false,\n"
        "                hasPassword = false, // [59v46]\n")
    save46(p46, m46, ["[59v46]", "appointmentSchedule", "appointmentInviteeNickname", "pendingPasswordRequests", "KEY_APPOINTMENT", "INVITE_CRED_PREFIX", "APPOINTMENT_ONLY", "persistedAppointment"], ["inviteCredentials[roomCode].orEmpty()", "UI 入口待接"])
    print("[59v46] patched manager " + MGR)
print("[59v46] manager OK")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p46, u46 = load46(UI)
if "[59v46]" in u46:
    for tok46 in ["appointmentBuild", "persistedAppointment", "editingPassword", "Color.Black.copy(alpha = 0.55f)"]:
        if tok46 not in u46:
            die46(UI + " 已有 [59v46] 但缺 " + tok46)
    for gone46 in ["Color.Black.copy(alpha = 0.45f)", "activeScheduleForSelf()?.status == \"confirmed\""]:
        if gone46 in u46:
            die46(UI + " 已有 [59v46] 但仍有 " + gone46)
    print("[59v46] 已应用，跳过 " + UI)
else:
    u46 = rep46(u46, "入口约定建房开关",
        "    var description by rememberSaveable { mutableStateOf(\"\") } // [59v5] 房间简介\n",
        "    var description by rememberSaveable { mutableStateOf(\"\") } // [59v5] 房间简介\n"
        "    var appointmentBuild by rememberSaveable { mutableStateOf(false) } // [59v46] 为已确认约定建约定房\n")
    u46 = rep46(u46, "入口约定建房卡",
        "        if (initialPlayback != null) {\n",
        "        WatchRoomManager.persistedAppointment()?.let { appointment -> // [59v46] 入口页为已确认约定建约定房，房内 schedules 退出即空、不可作触发条件\n"
        "            Spacer(Modifier.height(16.dp))\n"
        "            Card(\n"
        "                colors = CardDefaults.cardColors(\n"
        "                    containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f),\n"
        "                ),\n"
        "                shape = RoundedCornerShape(16.dp),\n"
        "                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),\n"
        "                modifier = Modifier.fillMaxWidth(),\n"
        "            ) {\n"
        "                Column(Modifier.padding(horizontal = 16.dp, vertical = 12.dp)) {\n"
        "                    Text(\n"
        "                        text = \"已约 \" + WatchRoomManager.appointmentOtherName(appointment) + \" · \" + WatchRoomManager.formatScheduleTime(appointment.scheduledAtMs),\n"
        "                        style = MaterialTheme.typography.titleMedium,\n"
        "                        color = MaterialTheme.colorScheme.onSurface,\n"
        "                    )\n"
        "                    Spacer(Modifier.height(4.dp))\n"
        "                    Text(\n"
        "                        text = \"约定房强制私密、只容两人，只放被约人进房（有密码时还需密码）。\",\n"
        "                        style = MaterialTheme.typography.bodySmall,\n"
        "                        color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
        "                    )\n"
        "                    Spacer(Modifier.height(8.dp))\n"
        "                    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {\n"
        "                        Button(\n"
        "                            onClick = { appointmentBuild = true; mode = 0 },\n"
        "                            modifier = Modifier.weight(1f).height(44.dp),\n"
        "                        ) { Text(if (appointmentBuild) \"已选约定建房\" else \"为这次约定建房\") }\n"
        "                        if (appointmentBuild) {\n"
        "                            OutlinedButton(\n"
        "                                onClick = { appointmentBuild = false },\n"
        "                                modifier = Modifier.weight(1f).height(44.dp),\n"
        "                            ) { Text(\"取消\") }\n"
        "                        }\n"
        "                    }\n"
        "                }\n"
        "            }\n"
        "        }\n"
        "        if (initialPlayback != null) {\n")
    u46 = rep46(u46, "约定建房锁公开开关",
        "                Switch(checked = isPublic, onCheckedChange = { isPublic = it })\n",
        "                Switch(checked = if (appointmentBuild) false else isPublic, onCheckedChange = { if (!appointmentBuild) isPublic = it }, enabled = !appointmentBuild) // [59v46] 约定建房强制私密\n")
    u46 = rep46(u46, "建房走持久化约定",
        "                                appointment = WatchRoomManager.activeScheduleForSelf()?.status == \"confirmed\", // [59v45] 已确认约定建房即约定房：强制私密、只容 2 人\n",
        "                                appointment = appointmentBuild && WatchRoomManager.persistedAppointment() != null, // [59v46] 入口约定卡建房才是约定房，房内 schedules 退出即空、不可作触发条件\n"
        "                                appointmentTargetNickname = if (appointmentBuild) WatchRoomManager.persistedAppointment()?.let { WatchRoomManager.appointmentOtherName(it) }.orEmpty() else \"\", // [59v46] 约定对方昵称，服务端只放该昵称进房\n")
    u46 = rep46(u46, "大厅改密状态",
        "    var confirmLeave by remember { mutableStateOf(false) }\n"
        "    var confirmDissolve by remember { mutableStateOf(false) }\n"
        "    var editingDescription by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n",
        "    var confirmLeave by remember { mutableStateOf(false) }\n"
        "    var confirmDissolve by remember { mutableStateOf(false) }\n"
        "    var editingPassword by rememberSaveable(state.roomCode) { mutableStateOf(false) } // [59v46] 房主改密入口\n"
        "    var passwordDraft by rememberSaveable(state.roomCode) { mutableStateOf(\"\") } // [59v46]\n"
        "    var editingDescription by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n")
    u46 = rep46(u46, "大厅房主改密卡",
        "        OutlinedButton( // [59v43] 邀请链接：谁/什么时候/房码/密码，走系统分享\n"
        "            onClick = { WatchRoomManager.shareInvite(context) },\n"
        "            modifier = Modifier.fillMaxWidth().height(44.dp),\n"
        "        ) { Text(\"邀请朋友一起看\") }\n",
        "        OutlinedButton( // [59v43] 邀请链接：谁/什么时候/房码/密码，走系统分享\n"
        "            onClick = { WatchRoomManager.shareInvite(context) },\n"
        "            modifier = Modifier.fillMaxWidth().height(44.dp),\n"
        "        ) { Text(\"邀请朋友一起看\") }\n"
        "        if (state.isOwner) { // [59v46] 房主改密码/撤销入口，ack 后旧邀请凭证失效\n"
        "            Spacer(Modifier.height(10.dp))\n"
        "            Card(\n"
        "                colors = CardDefaults.cardColors(\n"
        "                    containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f),\n"
        "                ),\n"
        "                shape = RoundedCornerShape(16.dp),\n"
        "                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),\n"
        "                modifier = Modifier.fillMaxWidth(),\n"
        "            ) {\n"
        "                Column(Modifier.padding(horizontal = 16.dp, vertical = 10.dp)) {\n"
        "                    Row(verticalAlignment = Alignment.CenterVertically) {\n"
        "                        Column(Modifier.weight(1f)) {\n"
        "                            Text(\"房间密码\", style = MaterialTheme.typography.titleMedium)\n"
        "                            Text(\n"
        "                                if (state.hasPassword) \"已设密码，改密后旧邀请凭证失效\" else \"未设密码\",\n"
        "                                style = MaterialTheme.typography.bodySmall,\n"
        "                                color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
        "                            )\n"
        "                        }\n"
        "                        TextButton(onClick = { editingPassword = !editingPassword }) { Text(if (editingPassword) \"取消\" else \"改密码\") }\n"
        "                    }\n"
        "                    if (editingPassword) {\n"
        "                        Spacer(Modifier.height(8.dp))\n"
        "                        OutlinedTextField(\n"
        "                            value = passwordDraft,\n"
        "                            onValueChange = { passwordDraft = it.take(64) },\n"
        "                            label = { Text(\"新密码（至少 4 位）\") },\n"
        "                            singleLine = true,\n"
        "                            visualTransformation = PasswordVisualTransformation(),\n"
        "                            modifier = Modifier.fillMaxWidth(),\n"
        "                        )\n"
        "                        Spacer(Modifier.height(8.dp))\n"
        "                        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {\n"
        "                            Button(\n"
        "                                onClick = { WatchRoomManager.setRoomPassword(passwordDraft); passwordDraft = \"\"; editingPassword = false },\n"
        "                                enabled = passwordDraft.length >= 4,\n"
        "                                modifier = Modifier.weight(1f).height(44.dp),\n"
        "                            ) { Text(\"保存新密码\") }\n"
        "                            OutlinedButton(\n"
        "                                onClick = { WatchRoomManager.setRoomPassword(\"\"); passwordDraft = \"\"; editingPassword = false },\n"
        "                                modifier = Modifier.weight(1f).height(44.dp),\n"
        "                            ) { Text(\"撤销密码\") }\n"
        "                        }\n"
        "                    }\n"
        "                }\n"
        "            }\n"
        "        }\n")
    u46 = rep46(u46, "全屏系统气泡提到 0.55",
        "                overlay -> Color.Black.copy(alpha = 0.45f) // [59v45] 全屏亮视频上系统气泡加深，含拍一拍行\n",
        "                overlay -> Color.Black.copy(alpha = 0.55f) // [59v46] 全屏亮视频上系统气泡再加深，白字对比度 4.74 达标\n")
    save46(p46, u46, ["[59v46]", "appointmentBuild", "persistedAppointment", "editingPassword", "Color.Black.copy(alpha = 0.55f)", "为这次约定建房"], ["Color.Black.copy(alpha = 0.45f)", "activeScheduleForSelf()?.status == \"confirmed\""])
    print("[59v46] patched ui " + UI)
print("[59v46] ui OK")
print("[59v46] OK")
PYEOF46
# [59v47] 约定房上限保留、房内房主可调 2-8 人：M1 约定房默认上限仍为 2；M2 房内大厅房主调上限（room.capacity，仅房主、仅约定房，2-8 整数、不得小于当前人数，调后服务端广播 room.updated）；M3 昵称白名单只占约定席位，上限调大后知密码者可作普通成员进房（不占约定席位、被约人未到时先进来的路人不占席位）；M4 公开开关与密码进房照旧不封死。需重部署 Worker。
python3 - <<'PYEOF47'
import pathlib, sys
def die47(m):
    print("[59v47] ERROR " + m, file=sys.stderr); sys.exit(1)
def load47(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die47("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep47(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die47(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save47(path, text, required, absent):
    for token in required:
        if token not in text:
            die47("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die47("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
p47, m47 = load47(MGR)
if "[59v47]" in m47:
    for tok47 in ["setRoomCapacity", "room.capacity", "appointmentRoom", "pendingCapacityRequests"]:
        if tok47 not in m47:
            die47(MGR + " 已有 [59v47] 但缺 " + tok47)
    print("[59v47] 已应用，跳过 " + MGR)
else:
    m47 = rep47(m47, "state 加约定房标记",
        "    val hasPassword: Boolean = false, // [59v46] 大厅房主改密卡显示用，快照回填\n",
        "    val hasPassword: Boolean = false, // [59v46] 大厅房主改密卡显示用，快照回填\n"
        "    val appointmentRoom: Boolean = false, // [59v47] 约定房：大厅据此显示可调上限\n")
    m47 = rep47(m47, "待 ack 调上限请求集",
        "    private val pendingPasswordRequests = mutableSetOf<String>() // [59v46] 待 ack 的房主改密请求\n",
        "    private val pendingPasswordRequests = mutableSetOf<String>() // [59v46] 待 ack 的房主改密请求\n"
        "    private val pendingCapacityRequests = mutableSetOf<String>() // [59v47] 待 ack 的房主调上限请求\n")
    m47 = rep47(m47, "调上限函数",
        "    fun setRoomPassword(password: String) { // [59v46] 房主改密码/撤销：空密码即撤销；ack 后旧邀请凭证失效\n"
        "        if (!_state.value.isOwner || !_state.value.connected) return\n"
        "        val requestId = nextRequestId(\"roompw\")\n"
        "        pendingPasswordRequests.add(requestId)\n"
        "        val message = JSONObject().put(\"type\", \"room.password\").put(\"requestId\", requestId)\n"
        "        if (password.isEmpty()) message.put(\"revoke\", true) else message.put(\"password\", password.take(64))\n"
        "        send(message)\n"
        "    }\n",
        "    fun setRoomPassword(password: String) { // [59v46] 房主改密码/撤销：空密码即撤销；ack 后旧邀请凭证失效\n"
        "        if (!_state.value.isOwner || !_state.value.connected) return\n"
        "        val requestId = nextRequestId(\"roompw\")\n"
        "        pendingPasswordRequests.add(requestId)\n"
        "        val message = JSONObject().put(\"type\", \"room.password\").put(\"requestId\", requestId)\n"
        "        if (password.isEmpty()) message.put(\"revoke\", true) else message.put(\"password\", password.take(64))\n"
        "        send(message)\n"
        "    }\n"
        "\n"
        "    fun setRoomCapacity(capacity: Int) { // [59v47] 约定房房主调人数上限 2-8；只发服务端校验过的值，越界/低于现有人数本地直接拦\n"
        "        if (!_state.value.isOwner || !_state.value.connected || !_state.value.appointmentRoom) return\n"
        "        if (capacity !in 2..8) return\n"
        "        if (capacity < _state.value.members.size) return\n"
        "        val requestId = nextRequestId(\"roomcap\")\n"
        "        pendingCapacityRequests.add(requestId)\n"
        "        send(JSONObject().put(\"type\", \"room.capacity\").put(\"capacity\", capacity).put(\"requestId\", requestId))\n"
        "    }\n")
    m47 = rep47(m47, "调上限 ack",
        "                if (pendingPasswordRequests.remove(ackRequestId)) { // [59v46] 房主改密 ack：旧邀请凭证失效\n"
        "                    clearInviteCredential(_state.value.roomCode)\n"
        "                    _state.update { it.copy(chatError = \"房间密码已更新，旧邀请凭证已失效\") }\n"
        "                }\n",
        "                if (pendingPasswordRequests.remove(ackRequestId)) { // [59v46] 房主改密 ack：旧邀请凭证失效\n"
        "                    clearInviteCredential(_state.value.roomCode)\n"
        "                    _state.update { it.copy(chatError = \"房间密码已更新，旧邀请凭证已失效\") }\n"
        "                }\n"
        "                if (pendingCapacityRequests.remove(ackRequestId)) { // [59v47] 调上限 ack：快照/广播随后回填新上限\n"
        "                    val ackCapacity = json.optInt(\"capacity\", 0)\n"
        "                    if (ackCapacity > 0) {\n"
        "                        _state.update { it.copy(chatError = \"人数上限已改为 \" + ackCapacity + \" 人\") }\n"
        "                    }\n"
        "                }\n")
    m47 = rep47(m47, "调上限被拒清待 ack",
        "        if (failedNudgeRequestId.isNotEmpty()) pendingPasswordRequests.remove(failedNudgeRequestId) // [59v46] 改密被拒清待 ack\n",
        "        if (failedNudgeRequestId.isNotEmpty()) pendingPasswordRequests.remove(failedNudgeRequestId) // [59v46] 改密被拒清待 ack\n"
        "        if (failedNudgeRequestId.isNotEmpty()) pendingCapacityRequests.remove(failedNudgeRequestId) // [59v47] 调上限被拒清待 ack\n")
    m47 = rep47(m47, "快照回填约定房标记",
        "                hasPassword = room?.optBoolean(\"hasPassword\", current.hasPassword) ?: current.hasPassword, // [59v46]\n",
        "                hasPassword = room?.optBoolean(\"hasPassword\", current.hasPassword) ?: current.hasPassword, // [59v46]\n"
        "                appointmentRoom = room?.optBoolean(\"appointmentRoom\", current.appointmentRoom) ?: current.appointmentRoom, // [59v47]\n")
    m47 = rep47(m47, "room.updated 回填约定房标记",
        "                capacity = room?.optInt(\"capacity\", current.capacity) ?: current.capacity,\n"
        "                isPublic = room?.optBoolean(\"isPublic\", current.isPublic) ?: current.isPublic,\n",
        "                capacity = room?.optInt(\"capacity\", current.capacity) ?: current.capacity,\n"
        "                appointmentRoom = room?.optBoolean(\"appointmentRoom\", current.appointmentRoom) ?: current.appointmentRoom, // [59v47]\n"
        "                isPublic = room?.optBoolean(\"isPublic\", current.isPublic) ?: current.isPublic,\n")
    save47(p47, m47, ["[59v47]", "setRoomCapacity", "room.capacity", "appointmentRoom", "pendingCapacityRequests"], [])
    print("[59v47] patched manager " + MGR)
print("[59v47] manager OK")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p47, u47 = load47(UI)
if "[59v47]" in u47:
    for tok47 in ["setRoomCapacity", "人数上限", "约定房默认 2 人"]:
        if tok47 not in u47:
            die47(UI + " 已有 [59v47] 但缺 " + tok47)
    print("[59v47] 已应用，跳过 " + UI)
else:
    u47 = rep47(u47, "大厅约定房调上限卡",
        "                            ) { Text(\"撤销密码\") }\n"
        "                        }\n"
        "                    }\n"
        "                }\n"
        "            }\n"
        "        }\n"
        "        Spacer(Modifier.height(10.dp)) // [59v35]\n",
        "                            ) { Text(\"撤销密码\") }\n"
        "                        }\n"
        "                    }\n"
        "                }\n"
        "            }\n"
        "        }\n"
        "        if (state.isOwner && state.appointmentRoom) { // [59v47] 约定房房内调人数上限：默认 2，可调 2-8；公开开关与密码进房照旧不封死\n"
        "            Spacer(Modifier.height(10.dp))\n"
        "            Card(\n"
        "                colors = CardDefaults.cardColors(\n"
        "                    containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f),\n"
        "                ),\n"
        "                shape = RoundedCornerShape(16.dp),\n"
        "                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),\n"
        "                modifier = Modifier.fillMaxWidth(),\n"
        "            ) {\n"
        "                Column(Modifier.padding(horizontal = 16.dp, vertical = 10.dp)) {\n"
        "                    Row(verticalAlignment = Alignment.CenterVertically) {\n"
        "                        Column(Modifier.weight(1f)) {\n"
        "                            Text(\"人数上限\", style = MaterialTheme.typography.titleMedium)\n"
        "                            Text(\n"
        "                                \"约定房默认 2 人，房主可调到 8 人；调大后知道密码的人也能进来一起看\",\n"
        "                                style = MaterialTheme.typography.bodySmall,\n"
        "                                color = MaterialTheme.colorScheme.onSurfaceVariant,\n"
        "                            )\n"
        "                        }\n"
        "                        TextButton(\n"
        "                            onClick = { WatchRoomManager.setRoomCapacity(state.capacity - 1) },\n"
        "                            enabled = state.connected && state.capacity > maxOf(2, state.members.size),\n"
        "                        ) { Text(\"－\") }\n"
        "                        Text(\n"
        "                            text = state.capacity.toString() + \" 人\",\n"
        "                            style = MaterialTheme.typography.titleMedium,\n"
        "                            color = MaterialTheme.colorScheme.onSurface,\n"
        "                        )\n"
        "                        TextButton(\n"
        "                            onClick = { WatchRoomManager.setRoomCapacity(state.capacity + 1) },\n"
        "                            enabled = state.connected && state.capacity < 8,\n"
        "                        ) { Text(\"＋\") }\n"
        "                    }\n"
        "                }\n"
        "            }\n"
        "        }\n"
        "        Spacer(Modifier.height(10.dp)) // [59v35]\n")
    save47(p47, u47, ["[59v47]", "setRoomCapacity", "人数上限", "约定房默认 2 人"], [])
    print("[59v47] patched ui " + UI)
print("[59v47] ui OK")
print("[59v47] OK")
PYEOF47
