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
# [59v48] 约看彩蛋 B 版扣字弹屏落代码：确认约定时弹一次、到约定时间进房弹一次，各只一次（SharedPreferences 记已弹）；抠字 WebP 内嵌、金环双向旋转、双涟漪、轨道星光、回弹弹出、深色舞台底；确认版标题“约定成功”按钮“知道了”，到时间版标题“到时间了”按钮“进入播放”+“稍后再进”；弹屏留白/间距/行高放宽不挤；formatScheduleTime 跨年修（午夜归零算天差）+ 后天分支，自定义日按钮也加“后天”；后端不动。
# [59v49] 彩蛋到时间轮询+先显后写+昵称白名单收紧：App 在前台时每 30 秒扫一次已确认约定（也扫本机持久化约定），到点即弹，大厅/半屏/全屏播放页都挂弹屏、播放页先收控制栏再弹，进 App/进房仍补弹；已弹标记只在用户真正看到并关闭后才写，进程被杀/没看到下次再弹；空昵称老约定房不再把前两名进房者自动记为约定两人，房主房内指定被约人或凭邀请凭证首次绑定才占席，绑定后只认绑定 memberId + resumeToken，换设备须凭邀请凭证重新绑定，昵称+密码 alone 不绑定；后端 room.js 同步改（邀请凭证 token + 指定被约人 + 轮换），需重部署 Worker。
# [59v50] 复查 P0/P1 整改：P0-1 到时间彩蛋 reminded 门拆掉（站内卡只发一次，彩蛋只认 egg_arrived_、关闭才记，杀进程重进可补弹）；P0-2 后端 v49 重新部署验证并实跑冒烟留日志；P1-1 被约人 leave 清绑定（旧绑定离线后昵称重进可重新占席、凭证重绑不超员）、P1-2 指定被约人可解绑（房主清空指定，已绑定席位一并清）、P1-3 彩蛋队列（确认蛋与到时间蛋同约定时排队、关闭一个再弹下一个）、P1-4 轮换凭证 UI 入口（大厅房主“轮换凭证”按钮）、P1-5 轮询只在前台扫（ActivityManager 判前台，后台不弹）、P1-6 彩蛋弹屏拦截触摸（空白点不透传播放页）；后端 room.js 同步改，需重部署 Worker。
# [59v51] 构建红修复（CI 2026-12-10）：WatchRoomUi.kt 补 import androidx.compose.animation.core.animateFloat（InfiniteTransition.animateFloat 是扩展函数，无 import 致 2300-2340 unresolved + Cannot infer T 连锁）与 import com.github.avbox.osc.player.WatchEasterEgg（2284/2288 WatchEasterEgg/scheduleId/kind unresolved）；WatchRoomManager.kt applySnapshot 四行裸用 context 编译失败（CI 1644-1647，applySnapshot 无 context 参数），改包 AppContextHolder.context()?.let { context -> }，无 context 时跳过这四步、快照本身不受影响；后端不动。
# [59v52] 头像昵称单行省略、房主标签跟昵称同行，长按头像弹操作卡，大厅撤邀请与密码卡（2026-12-10 用户定稿）：半屏成员条昵称改单行 Row（昵称 weight  ellipsis + 房主标签同行不换行，删房主/在线/离线第二行，离线仍由头像变淡表示）；WatchMemberActionCard 新卡只放已有动作（拍一拍/静音/勿扰/约看/转房主，本人不带拍一拍），半屏成员条/全屏右下成员行/收起后房主头像/成员列表行四处长按开卡，点按行为不变；WatchRoomLobby 撤“邀请朋友一起看”按钮与“房间密码”卡（改密声明行保留供 v46 守卫），后端 shareInvite/setRoomPassword 与逻辑保留不动；后端不动。
# [59v53] 勿扰只自己可见，不广播给对方（2026-12-10 用户定稿）：Manager sendMemberStatus 不再带 dnd、parseMember 不再解析对方 dnd（恒 false，旧版发来的也忽略），WatchMember.dnd 字段保留恒 false；Ui memberStatusText 不再加“· 勿扰”后缀；自己这边 setDnd/dndEnabled/isNudgeSuppressed 与各处月亮按钮“勿扰开”全保留，拍一拍/消息仍只留红点不震动不亮屏不出声；后端不动（服务端 dnd 中继已无发送方，自然失效）。
# [59v54] 大厅取消勿扰入口（2026-12-10 用户指大厅截图定稿）：WatchRoomLobby 顶栏 actions 删“勿扰/勿扰开”月亮按钮（大厅页右上角），WatchRoomPanel 头部删“勿扰/勿扰开”月亮按钮（房间卡，“一起看 <房码>”行；面板为大厅与全屏抽屉共用，两处同去），面板内因此闲置的 val context = LocalContext.current // [59v43] 一并删；半屏面板月亮、全屏成员面板月亮、长按头像操作卡月亮全保留（操作卡是唯一入口），selfDnd/dndEnabled/setDnd/isNudgeSuppressed 与拍一拍/消息只留红点逻辑全保留；后端不动。
# [59v55] 拍一拍接收方没震动感觉修复（2026-12-10 用户报）：接收方 vibrateForNudge 由 EFFECT_TICK/35ms 轻点改双震（API26+ createWaveform [0,150,80,150]ms 满幅 255、不重复；26 以下同 pattern 兜底），勿扰/静音压住时仍只留红点不震；离线待领拍一拍进房补震一次（快照里有未被压住的待领才震）；发送方 ack 后轻点一下确认已送达（EFFECT_TICK/35ms，自己的勿扰不拦）；取震动器抽成 nudgeVibrator helper；VIBRATE 权限 v43 已有；后端不动。
# [59v56] 入口页已约卡片改弹窗（2026-12-10 用户定稿）：入口页主体撤掉 v46 已约卡片，顶栏右上角加“已约”入口（已选约定建房时显示“已约·已选”），点开 AlertDialog 看已约详情（对方、剧名·集数、时间、约定房强制私密说明）+“为这次约定建房”按钮（点后 appointmentBuild=true、切创建页、关弹窗；已选时按钮只关弹窗，弹窗内“取消选择”可反选）；appointmentBuild 锁公开开关与建房 appointment 传参逻辑不动；后端不动。
# [59v57] 已约弹窗取消建房按钮、到时间看提示进房（2026-12-10 用户定稿）：已约弹窗只剩详情加关闭，appointmentBuild（变量、公开开关锁、入口建房约定房传参）随建房按钮一起撤掉；到时间彩蛋/提醒的“进入播放”才是进房入口——已在房内直接进播放，未进房时发起人当场建约定房（强制私密只容两人、被约人昵称占席，本机正在看同一部才带当前集与位置起播，否则空房进大厅去选剧），被约人没有房码时不建重复房、只提示等房主分享房码；入口页也挂彩蛋弹屏，大厅到时间提醒卡加“进入播放”按钮；大厅主体已约卡也撤掉，改右上角“已约”入口点开弹窗（卡片原文案与进入播放/取消约定按钮都在弹窗里），入口页和大厅两处已约都不占页面主体；后端不动。
# [59v58] 大厅内容多了滑不动修复（2026-12-10 用户报）：大厅外层 Column 一直没 verticalScroll，v32/v33 定稿的“一页看完”假设已被 v47 人数卡、v49/v50 被约人/轮换凭证行、v43/v57 提醒卡撑破，底部进入播放/退出/解散按钮被顶出屏且滑不到；外层加 verticalScroll（已 import），聊天卡 weight(1f) 改固定高 420dp（滚动列里 weight 无界会量错，内层 LazyColumn 自己滑），入口页早已有 verticalScroll 不动；后端不动。
# [59v59] 长按头像操作卡收小（2026-12-10 用户报卡太大、字太小）：旧 AlertDialog 默认宽（屏宽-48dp，360dp 屏上 312dp）、行文字 14sp 居中、关闭缩右下角；改 Dialog + 264dp 窄卡、圆角 16dp 与大厅列表卡一致、行高 48dp、标题 titleMedium 16sp SemiBold、行 bodyLarge 16sp、图标+文字左对齐、关闭放底部通栏 Button（48dp 高，与大厅底部按钮同高）；拍一拍/静音/勿扰/约看/转房主行与本人不带拍一拍的规则不变；后端不动。
# [59v60] 点自己头像不弹临时小卡片（2026-12-10 用户报“圈的地方怎么还在”）：半屏成员条点自己头像会弹 selectedMember 小卡片（只有“关闭”一个按钮，拍一拍/静音/约看全被本人守卫挡掉，昵称/房主/已暂停在头像条与房间卡上已有，纯重复）；半屏头像 onClick 加本人守卫，memberId == state.selfId 时不打开，他人点开照常；长按操作卡、成员列表行、全屏头像行为不变；后端不动。
# [59v61] 构建红修复（2026-12-10 CI 报 WatchRoomUi.kt:739-766）：入口页已约详情弹窗是全文件唯一没有 confirmButton 的 AlertDialog——v57 撤掉“为这次约定建房”确认按钮后只剩 dismissButton，而 M3 AlertDialog 的 confirmButton 无默认值，重载解析失败（None of the following candidates），连带 .let 无法推断 R、title/text/dismissButton 的 @Composable 调用全报；把“关闭”从 dismissButton 改放 confirmButton 槽，弹窗仍只剩详情加关闭、行为不变；其余 8 个 AlertDialog 本来就有 confirmButton，不动；后端不动。
# [59v62] 大厅键盘弹起输入框被顶掉修复（2026-12-10 用户报：大厅聊天页键盘弹着、看不到文字输入框，只剩上面一排图标）：根因是 [59v58] 回归——外层 Column 加 verticalScroll 后滚位恒停顶部、聊天卡改固定高 420dp，键盘弹起 adjustResize 缩窗后内容（房间卡+420dp 聊天卡）远超缩窗后视口，胶囊输入在聊天卡最底部、被顶到键盘下看不见，v38 的藏按钮+imePadding 在不可滚布局下才够用；修法只动大厅：外层滚位提为命名 lobbyScrollState，LaunchedEffect(imeVisible) 键盘一弹就等可滚范围落定（连续两次读数一致，防读到旧 maxValue）再 scrollTo(maxValue)，胶囊输入贴键盘上方；键盘收起不滚，v58 滑到底看按钮不变；半屏/抽屉/全屏与后端不动。
# [59v63] 已约详情弹窗加取消约定（2026-12-10 用户定：已约只能关闭、不能取消；补充：点取消约定先弹二次确认，点“确认取消”才真取消，点“取消”留着不取消）：入口页与大厅两处已约弹窗都加“取消约定”按钮，放 dismissButton 槽、与“关闭”并列在左侧次要样式；二次确认弹窗点“确认取消”才调 Manager 新公开的 cancelAppointment（复用 v43 cancelSchedule 发服务端 + v46 clearAppointmentSchedule 清本机持久化 + v43 cancelReminder 撤本地提醒 + v50 同约定彩蛋收起，未进房时 send 本就是空操作、本地照样清），点“取消”只关确认弹窗、约定留着；确认取消后关两层弹窗、Toast“已取消约定”；大厅弹窗卡片内原有取消约定按钮保留（WatchScheduleCard 与半屏胶囊详情共用）；后端不动。
# [59v64] 自定义约看时间精确到分（2026-12-10 用户定：自定义时间改一下，可以自己设置时间到分）：自定义区 6 档整点按钮（8/12/15/18/20/21 点、分钟恒 0）换成“时间 HH:MM”按钮，点开 M3 TimePicker（24 小时制，转盘/键盘输入都能选到任意分钟 0-59），确定才写回时/分并算出约看时间点，取消不改已选时间；新增 atTime(day, hour, minute)，atHour 不动（快捷项今晚/明晚/周末照旧走整点）；日期切换保留已选分钟；分钟两位数显示；7 天内未来时间校验（Manager.createSchedule）与 formatScheduleTime（已带 HH:mm）都不动；后端不动。
# [59v65] 自定义约看时间改手动输入（2026-12-10 用户定：不要小转盘，自定义约看时间直接改成手动输入，像音乐专区睡眠定时那样）：撤掉 59v64 的 TimePicker 转盘与两行 import、showTimePicker 状态与选择器弹窗，不留死代码；自定义区改两格 HH:MM 手动输入框（时/分各 OutlinedTextField，中间冒号，右侧确定按钮），样式照睡眠定时输入框结构（横向 12dp/纵向 4dp 内边距、单行、数字键盘、12dp 圆角、确定按钮，颜色走 MaterialTheme.colorScheme）；输入只收数字且各最多 2 位，点确定才校验 0-23 时/0-59 分，合法写回 customHour/customMinute 并算出约看时间点，非法不写回并 Toast 加红字提示“时 0-23，分 0-59”；atTime/atHour、日期切换保留分钟、7 天内未来时间校验与 formatScheduleTime、发送约定/取消按钮都不动；后端不动。
# [59v66] 约看弹窗按大厂规范重整（2026-12-10 用户确认 59v66 效果图）：只改 WatchScheduleSheet 排版——分组小标题 12sp Bold（快捷时间/自定义时间，组间距 24dp、组内 8dp）；快捷项改 2x2 网格（间距 8dp、高 44dp，周末日期放按钮内第二行 12sp 小字）；日期 chips 选中填主色、右端留滚动提示；时间输入框收窄 72dp/个，确定改浅色块按钮（primaryContainer/primary，高 56dp）；约在收进浅色汇总卡（primaryContainer、圆角 12dp、内边距 12dp，第一行 16sp SemiBold 主色、第二行剧名 12sp）；提醒文案 12sp 单独成段；底部取消在左、发送约定在右，按钮高 48dp；快捷项整点、atTime/atHour、7 天内校验、发送/取消逻辑、Manager/后端都不动。
# [59v67] 构建红修复（2026-12-10 CI 报 WatchRoomUi.kt:3676-3708）：v65 手动输入框把睡眠定时（LxPlayerActivity.kt:1409，填底 TextField 用 TextFieldDefaults.colors）的 focusedIndicatorColor/unfocusedIndicatorColor 原样抄进 OutlinedTextFieldDefaults.colors()，M3 1.5.0-alpha29 里 Outlined 版没有这两个参数（只有填底 TextField 才有），重载解析失败 None candidates；改成 Outlined 版的 focusedBorderColor/unfocusedBorderColor（同文件聊天输入框与 SearchScreen.kt 早已这样用），其余颜色参数（focused/unfocusedTextColor、cursorColor、focused/unfocusedContainerColor）两边都有、不动；时/分校验、确定按钮、atTime、发送/取消都不动；后端不动。
#
# [59v68] 一起看真头像（方案B）：join 带 96x96 JPEG≤约12KB base64（中心裁切重编码剥 EXIF，绝不传原图，无自定义传 default）；状态广播只带 avatarHash，图片本体走 avatar 消息按 hash 缓存；WatchAvatar 真头像圆裁优先、default 显示默认猫（R.drawable.ic_cat_avatar，同 62）、解码失败/旧后端回落彩色首字，离线变淡与房主标签保留；房内换头像下次进房/重连才更新（本人显示直读本机 harbox_avatar_custom.img、无自定义默认猫，不靠后端回播——后端只发他人头像）。后端需同步支持 join.avatar 与 avatar 广播。
# [59v69] UI 写死色批3（一起看）：成员列表/行 overlay 参数改名 onDark 并补空列表黑卡字色、黑卡错误状态显红；小条 WatchRoomBar 黑底白字改 surfaceContainerHigh/onSurface token 加 outlineVariant 描边（不压视频、跟主题）；头像首字底字配对表（primary/onPrimary…Container/on*Container，浅色不再白字压浅底）；浮层 scrim 单源 WatchScrim69(0.55)/WatchScrimStrong69(0.62)，胶囊0.20/按住说话与输入0.42/收起与+钮0.48/表情状态0.50 抬到 0.55，成员卡/气泡/开关/房主标签换单源；删气泡昵称行永假 overlay 死配色。后端不动。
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
    for tok46 in ["persistedAppointment", "editingPassword", "Color.Black.copy(alpha = 0.55f)"]:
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
    save46(p46, u46, ["[59v46]", "persistedAppointment", "editingPassword", "Color.Black.copy(alpha = 0.55f)"], ["Color.Black.copy(alpha = 0.45f)", "activeScheduleForSelf()?.status == \"confirmed\""])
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

python3 - <<'PYEOF48'
import pathlib, sys
def die48(m):
    print("[59v48] ERROR " + m, file=sys.stderr); sys.exit(1)
def load48(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die48("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep48(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die48(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save48(path, text, required, absent):
    for token in required:
        if token not in text:
            die48("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die48("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
p48, m48 = load48(MGR)
if "[59v48]" in m48:
    for tok48 in ["WatchEasterEgg", "maybeShowEasterEgg", "dismissEasterEgg", "KEY_EGG_CONFIRMED", "KEY_EGG_ARRIVED", "后天上午"]:
        if tok48 not in m48:
            die48(MGR + " 已有 [59v48] 但缺 " + tok48)
    print("[59v48] 已应用，跳过 " + MGR)
else:
    m48 = rep48(m48, "WatchEasterEgg 数据类",
        "    val isActive: Boolean get() = status == \"pending\" || status == \"confirmed\"\n}\n\ndata class WatchChat(\n",
        "    val isActive: Boolean get() = status == \"pending\" || status == \"confirmed\"\n}\n\ndata class WatchEasterEgg( // [59v48] 约看彩蛋弹屏数据：确认/到时间各弹一次\n    val scheduleId: String,\n    val kind: String, // confirmed=对方确认那一刻，arrived=到约定时间进房\n    val capsuleText: String,\n    val titleText: String,\n    val timeText: String,\n)\n\ndata class WatchChat(\n")
    m48 = rep48(m48, "state 加彩蛋字段",
        "    val scheduleNotice: String? = null, // [59v43] 24 小时内过期未提醒的站内卡\n",
        "    val scheduleNotice: String? = null, // [59v43] 24 小时内过期未提醒的站内卡\n    val easterEgg: WatchEasterEgg? = null, // [59v48] 约看彩蛋弹屏：确认/到时间各弹一次\n")
    m48 = rep48(m48, "彩蛋已弹标记键",
        "    private const val KEY_APPOINTMENT = \"appointment_schedule_json\" // [59v46] 已确认约定本机持久化\n",
        "    private const val KEY_APPOINTMENT = \"appointment_schedule_json\" // [59v46] 已确认约定本机持久化\n    private const val KEY_EGG_CONFIRMED = \"egg_confirmed_\" // [59v48] 确认彩蛋已弹过\n    private const val KEY_EGG_ARRIVED = \"egg_arrived_\" // [59v48] 到时间彩蛋已弹过\n")
    m48 = rep48(m48, "formatScheduleTime 跨年修 + 后天",
        "    fun formatScheduleTime(atMs: Long): String { // [59v43] 今晚/明晚/日期 + 时分\n        val nowCal = Calendar.getInstance()\n        val atCal = Calendar.getInstance()\n        atCal.timeInMillis = atMs\n        val dayDiff = atCal.get(Calendar.DAY_OF_YEAR) - nowCal.get(Calendar.DAY_OF_YEAR)\n        val hour = atCal.get(Calendar.HOUR_OF_DAY)\n        val minute = atCal.get(Calendar.MINUTE)\n        val minuteText = if (minute < 10) \"0\" + minute else minute.toString()\n        val hm = hour.toString() + \":\" + minuteText\n        val dayText = when {\n            dayDiff == 0 && hour < 12 -> \"今天上午\" + hm\n            dayDiff == 0 && hour < 18 -> \"今天下午\" + hm\n            dayDiff == 0 -> \"今晚\" + hm\n            dayDiff == 1 && hour < 12 -> \"明天上午\" + hm\n            dayDiff == 1 && hour < 18 -> \"明天下午\" + hm\n            dayDiff == 1 -> \"明晚\" + hm\n            else -> SimpleDateFormat(\"M月d日\", Locale.CHINA).format(Date(atMs)) + hm\n        }\n        return dayText\n    }\n",
        "    fun formatScheduleTime(atMs: Long): String { // [59v48] 今天/明天/后天按实际日期算准：午夜归零再算天差，跨年也不错；加后天分支\n        val nowCal = Calendar.getInstance()\n        val atCal = Calendar.getInstance()\n        atCal.timeInMillis = atMs\n        val nowMidnight = (nowCal.clone() as Calendar).apply {\n            set(Calendar.HOUR_OF_DAY, 0)\n            set(Calendar.MINUTE, 0)\n            set(Calendar.SECOND, 0)\n            set(Calendar.MILLISECOND, 0)\n        }\n        val atMidnight = (atCal.clone() as Calendar).apply {\n            set(Calendar.HOUR_OF_DAY, 0)\n            set(Calendar.MINUTE, 0)\n            set(Calendar.SECOND, 0)\n            set(Calendar.MILLISECOND, 0)\n        }\n        val dayDiff = ((atMidnight.timeInMillis - nowMidnight.timeInMillis) / 86400000L).toInt()\n        val hour = atCal.get(Calendar.HOUR_OF_DAY)\n        val minute = atCal.get(Calendar.MINUTE)\n        val minuteText = if (minute < 10) \"0\" + minute else minute.toString()\n        val hm = hour.toString() + \":\" + minuteText\n        val dayText = when {\n            dayDiff == 0 && hour < 12 -> \"今天上午\" + hm\n            dayDiff == 0 && hour < 18 -> \"今天下午\" + hm\n            dayDiff == 0 -> \"今晚\" + hm\n            dayDiff == 1 && hour < 12 -> \"明天上午\" + hm\n            dayDiff == 1 && hour < 18 -> \"明天下午\" + hm\n            dayDiff == 1 -> \"明晚\" + hm\n            dayDiff == 2 && hour < 12 -> \"后天上午\" + hm\n            dayDiff == 2 && hour < 18 -> \"后天下午\" + hm\n            dayDiff == 2 -> \"后天晚上\" + hm\n            else -> SimpleDateFormat(\"M月d日\", Locale.CHINA).format(Date(atMs)) + hm\n        }\n        return dayText\n    }\n")
    m48 = rep48(m48, "彩蛋弹一次 + 关闭",
        "    fun clearScheduleNotice() { // [59v43] 站内卡手动关闭\n        if (_state.value.scheduleNotice != null) _state.update { it.copy(scheduleNotice = null) }\n    }\n",
        "    fun clearScheduleNotice() { // [59v43] 站内卡手动关闭\n        if (_state.value.scheduleNotice != null) _state.update { it.copy(scheduleNotice = null) }\n    }\n\n    fun dismissEasterEgg() { // [59v48] 彩蛋弹屏手动关闭，不清已弹标记\n        if (_state.value.easterEgg != null) _state.update { it.copy(easterEgg = null) }\n    }\n\n    private fun maybeShowEasterEgg(context: Context, schedule: WatchSchedule, kind: String) { // [59v48] 确认/到时间各弹一次：SharedPreferences 记已弹，换机/清数据可再弹一次\n        val key = (if (kind == \"arrived\") KEY_EGG_ARRIVED else KEY_EGG_CONFIRMED) + schedule.id\n        if (prefs(context).getBoolean(key, false)) return\n        prefs(context).edit().putBoolean(key, true).apply()\n        val capsule = scheduleCapsuleText(schedule)\n        val titleText = schedule.title.ifEmpty { \"当前剧\" }\n        val timeText = formatScheduleTime(schedule.scheduledAtMs)\n        _state.update {\n            it.copy(easterEgg = WatchEasterEgg(scheduleId = schedule.id, kind = kind, capsuleText = capsule.first, titleText = titleText, timeText = timeText))\n        }\n    }\n")
    m48 = rep48(m48, "确认触发彩蛋 + 取消收起",
        "                    if (schedule.status == \"confirmed\") saveAppointmentSchedule(context, schedule) else if (schedule.id == _state.value.appointmentSchedule?.id) clearAppointmentSchedule(context) // [59v46] 约定确认即持久化，取消/拒绝即清\n",
        "                    if (schedule.status == \"confirmed\") saveAppointmentSchedule(context, schedule) else if (schedule.id == _state.value.appointmentSchedule?.id) clearAppointmentSchedule(context) // [59v46] 约定确认即持久化，取消/拒绝即清\n                    if (schedule.status == \"confirmed\") maybeShowEasterEgg(context, schedule, \"confirmed\") // [59v48] 对方确认那一刻弹一次\n                    if (schedule.status != \"confirmed\" && _state.value.easterEgg?.scheduleId == schedule.id) _state.update { it.copy(easterEgg = null) } // [59v48] 约定取消/拒绝后正在弹的彩蛋收起\n")
    m48 = rep48(m48, "快照补弹确认彩蛋",
        "        _state.value.schedules.filter { it.status == \"confirmed\" }.maxByOrNull { it.scheduledAtMs }?.let { saveAppointmentSchedule(context, it) } // [59v46] 快照带回已确认约定即持久化\n",
        "        _state.value.schedules.filter { it.status == \"confirmed\" }.maxByOrNull { it.scheduledAtMs }?.let { saveAppointmentSchedule(context, it) } // [59v46] 快照带回已确认约定即持久化\n        _state.value.schedules.filter { it.status == \"confirmed\" }.maxByOrNull { it.scheduledAtMs }?.let { maybeShowEasterEgg(context, it, \"confirmed\") } // [59v48] 离线时对方已确认，进房补弹一次\n")
    m48 = rep48(m48, "到时间触发彩蛋",
        "                it.copy(scheduleNotice = \"提醒：与\" + other + \"约的《\" + schedule.title + \"》\" + episode + \"已到约定时间，点进入播放从上次位置继续看\")\n            }\n",
        "                it.copy(scheduleNotice = \"提醒：与\" + other + \"约的《\" + schedule.title + \"》\" + episode + \"已到约定时间，点进入播放从上次位置继续看\")\n            }\n            maybeShowEasterEgg(context, schedule, \"arrived\") // [59v48] 到约定时间进 App 弹一次\n")
    m48 = rep48(m48, "退出/解散清彩蛋",
        "                scheduleNotice = null, // [59v43]\n                inviteCode = \"\", // [59v43]\n",
        "                scheduleNotice = null, // [59v43]\n                easterEgg = null, // [59v48] 退出/解散收起彩蛋\n                inviteCode = \"\", // [59v43]\n")
    save48(p48, m48, ["[59v48]", "WatchEasterEgg", "maybeShowEasterEgg", "dismissEasterEgg", "KEY_EGG_CONFIRMED", "KEY_EGG_ARRIVED", "后天上午", "后天晚上"], ["atCal.get(Calendar.DAY_OF_YEAR) - nowCal.get(Calendar.DAY_OF_YEAR)"])
    print("[59v48] patched manager " + MGR)
print("[59v48] manager OK")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p48, u48 = load48(UI)
if "[59v48]" in u48:
    for tok48 in ["WatchEasterEggDialog", "EASTER_EGG_CUTOUT_WEBP_BASE64_PARTS", "rememberInfiniteTransition", "后天"]:
        if tok48 not in u48:
            die48(UI + " 已有 [59v48] 但缺 " + tok48)
    print("[59v48] 已应用，跳过 " + UI)
else:
    u48 = rep48(u48, "彩蛋 import BitmapFactory",
        "import android.util.Base64\n",
        "import android.graphics.BitmapFactory // [59v48] 彩蛋抠字 WebP 解码\nimport android.util.Base64\n")
    u48 = rep48(u48, "彩蛋 import 动画",
        "import androidx.compose.animation.core.animateFloatAsState\nimport androidx.compose.animation.core.tween\n",
        "import androidx.compose.animation.core.FastOutSlowInEasing // [59v48] 彩蛋回弹\nimport androidx.compose.animation.core.LinearEasing // [59v48] 彩蛋金环旋转\nimport androidx.compose.animation.core.RepeatMode // [59v48] 彩蛋涟漪循环\nimport androidx.compose.animation.core.animateFloatAsState\nimport androidx.compose.animation.core.infiniteRepeatable // [59v48] 彩蛋金环/涟漪循环\nimport androidx.compose.animation.core.rememberInfiniteTransition // [59v48] 彩蛋金环/涟漪循环\nimport androidx.compose.animation.core.tween\n")
    u48 = rep48(u48, "彩蛋 import Canvas/Image",
        "import androidx.compose.foundation.background\n",
        "import androidx.compose.foundation.Canvas // [59v48] 彩蛋金环/涟漪/星光\nimport androidx.compose.foundation.Image // [59v48] 彩蛋抠字\nimport androidx.compose.foundation.background\n")
    u48 = rep48(u48, "彩蛋 import 图形",
        "import androidx.compose.ui.graphics.Color\n",
        "import androidx.compose.ui.graphics.Color\nimport androidx.compose.ui.graphics.PathEffect // [59v48] 彩蛋金环虚线\nimport androidx.compose.ui.graphics.asImageBitmap // [59v48] 彩蛋抠字\nimport androidx.compose.ui.graphics.drawscope.Stroke // [59v48] 彩蛋金环描边\nimport androidx.compose.ui.graphics.drawscope.rotate // [59v48] 彩蛋金环旋转\nimport androidx.compose.ui.graphics.graphicsLayer // [59v48] 彩蛋回弹缩放\n")
    u48 = rep48(u48, "彩蛋 import 三角函数",
        "import kotlinx.coroutines.delay\n",
        "import kotlinx.coroutines.delay\nimport kotlin.math.cos // [59v48] 彩蛋星光轨道\nimport kotlin.math.sin // [59v48] 彩蛋星光轨道\n")
    u48 = rep48(u48, "大厅挂彩蛋弹屏",
        "            dismissButton = {\n                TextButton(onClick = { confirmDissolve = false }) { Text(\"取消\") }\n            },\n        )\n    }\n}\n",
        "            dismissButton = {\n                TextButton(onClick = { confirmDissolve = false }) { Text(\"取消\") }\n            },\n        )\n    }\n    state.easterEgg?.let { egg -> WatchEasterEggDialog(egg = egg) } // [59v48] 约看彩蛋弹屏：确认/到时间各弹一次\n}\n")
    u48 = rep48(u48, "自定义日按钮加后天",
        "                                    if (day == 0) \"今天\" else if (day == 1) \"明天\" else SimpleDateFormat(\"M月d日\", Locale.CHINA).format(java.util.Date(dayMs)),\n",
        "                                    if (day == 0) \"今天\" else if (day == 1) \"明天\" else if (day == 2) \"后天\" else SimpleDateFormat(\"M月d日\", Locale.CHINA).format(java.util.Date(dayMs)),\n")
    u48 = rep48(u48, "彩蛋弹屏本体",
        "// [59v32] 大厅抽象光晕底：深色如效果图，浅色淡彩光晕，颜色全走 colorScheme。\n",
        "private val EASTER_EGG_CUTOUT_WEBP_BASE64_PARTS = listOf( // [59v48] 抠字 WebP 内嵌，800px\n    \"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\",\n    \"gFhGmG+3HA+xr1AAAAAAAAAAAAAAAAA=\",\n)\n\n@Composable\nprivate fun WatchEasterEggDialog(egg: WatchEasterEgg) { // [59v48] 约看彩蛋弹屏：抠字 + 金环 + 涟漪 + 星光，留白放宽不挤\n    val context = LocalContext.current\n    val gold = Color(0xFFE9B44C)\n    val goldSoft = Color(0xFFF5D9A8)\n    var popped by remember(egg.scheduleId + egg.kind) { mutableStateOf(false) }\n    val popScale by animateFloatAsState(\n        targetValue = if (popped) 1f else 0.86f,\n        animationSpec = tween(durationMillis = 700, easing = FastOutSlowInEasing),\n        label = \"eggPop\",\n    )\n    val popAlpha by animateFloatAsState(\n        targetValue = if (popped) 1f else 0f,\n        animationSpec = tween(durationMillis = 500),\n        label = \"eggAlpha\",\n    )\n    val infinite = rememberInfiniteTransition(label = \"easterEgg\")\n    val ringAngle by infinite.animateFloat(\n        initialValue = 0f,\n        targetValue = 360f,\n        animationSpec = infiniteRepeatable(\n            animation = tween(durationMillis = 12000, easing = LinearEasing),\n            repeatMode = RepeatMode.Restart,\n        ),\n        label = \"eggRing\",\n    )\n    val ripple by infinite.animateFloat(\n        initialValue = 0f,\n        targetValue = 1f,\n        animationSpec = infiniteRepeatable(\n            animation = tween(durationMillis = 1600, easing = LinearEasing),\n            repeatMode = RepeatMode.Restart,\n        ),\n        label = \"eggRipple\",\n    )\n    val rippleSecond by infinite.animateFloat(\n        initialValue = 0f,\n        targetValue = 1f,\n        animationSpec = infiniteRepeatable(\n            animation = tween(durationMillis = 1600, delayMillis = 800, easing = LinearEasing),\n            repeatMode = RepeatMode.Restart,\n        ),\n        label = \"eggRippleSecond\",\n    )\n    val glowAlpha by infinite.animateFloat(\n        initialValue = 0.38f,\n        targetValue = 0.60f,\n        animationSpec = infiniteRepeatable(\n            animation = tween(durationMillis = 1800, easing = FastOutSlowInEasing),\n            repeatMode = RepeatMode.Reverse,\n        ),\n        label = \"eggGlow\",\n    )\n    val floatOffset by infinite.animateFloat(\n        initialValue = -6f,\n        targetValue = 6f,\n        animationSpec = infiniteRepeatable(\n            animation = tween(durationMillis = 1800, easing = FastOutSlowInEasing),\n            repeatMode = RepeatMode.Reverse,\n        ),\n        label = \"eggFloat\",\n    )\n    val cutoutBitmap = remember {\n        runCatching {\n            val bytes = Base64.decode(EASTER_EGG_CUTOUT_WEBP_BASE64_PARTS.joinToString(\"\"), Base64.DEFAULT)\n            BitmapFactory.decodeByteArray(bytes, 0, bytes.size)?.asImageBitmap()\n        }.getOrNull()\n    }\n    LaunchedEffect(egg.scheduleId + egg.kind) { popped = true }\n    Box(\n        modifier = Modifier\n            .fillMaxSize()\n            .background(Color.Black.copy(alpha = 0.70f)),\n        contentAlignment = Alignment.Center,\n    ) {\n        Column(\n            horizontalAlignment = Alignment.CenterHorizontally,\n            modifier = Modifier\n                .fillMaxWidth()\n                .padding(horizontal = 32.dp)\n                .graphicsLayer(scaleX = popScale, scaleY = popScale, alpha = popAlpha),\n        ) {\n            Box(\n                modifier = Modifier.size(320.dp),\n                contentAlignment = Alignment.Center,\n            ) {\n                Canvas(modifier = Modifier.fillMaxSize()) {\n                    val center = androidx.compose.ui.geometry.Offset(size.width / 2f, size.height / 2f)\n                    val baseRadius = size.minDimension / 2f - 12f\n                    drawCircle(\n                        color = gold.copy(alpha = glowAlpha * 0.35f),\n                        radius = baseRadius,\n                        center = center,\n                    )\n                    drawCircle(\n                        color = gold.copy(alpha = (1f - ripple) * 0.5f),\n                        radius = baseRadius * 0.78f + ripple * baseRadius * 0.28f,\n                        center = center,\n                        style = Stroke(width = 2f),\n                    )\n                    drawCircle(\n                        color = gold.copy(alpha = (1f - rippleSecond) * 0.5f),\n                        radius = baseRadius * 0.78f + rippleSecond * baseRadius * 0.28f,\n                        center = center,\n                        style = Stroke(width = 2f),\n                    )\n                    rotate(degrees = ringAngle, pivot = center) {\n                        drawArc(\n                            color = gold,\n                            startAngle = 0f,\n                            sweepAngle = 300f,\n                            useCenter = false,\n                            topLeft = androidx.compose.ui.geometry.Offset(center.x - baseRadius, center.y - baseRadius),\n                            size = androidx.compose.ui.geometry.Size(baseRadius * 2f, baseRadius * 2f),\n                            style = Stroke(width = 3f, pathEffect = PathEffect.dashPathEffect(floatArrayOf(28f, 18f), 0f)),\n                        )\n                    }\n                    rotate(degrees = -ringAngle * 0.6f, pivot = center) {\n                        drawArc(\n                            color = Color.White.copy(alpha = 0.55f),\n                            startAngle = 0f,\n                            sweepAngle = 240f,\n                            useCenter = false,\n                            topLeft = androidx.compose.ui.geometry.Offset(center.x - baseRadius * 0.88f, center.y - baseRadius * 0.88f),\n                            size = androidx.compose.ui.geometry.Size(baseRadius * 1.76f, baseRadius * 1.76f),\n                            style = Stroke(width = 2f, pathEffect = PathEffect.dashPathEffect(floatArrayOf(18f, 14f), 0f)),\n                        )\n                    }\n                    for (i in 0 until 10) {\n                        val angle = Math.toRadians((i * 36f + ringAngle * 0.5f).toDouble())\n                        val px = center.x + cos(angle).toFloat() * baseRadius\n                        val py = center.y + sin(angle).toFloat() * baseRadius\n                        val twinkle = 0.55f + 0.45f * sin(angle + ripple * 6.28f).toFloat()\n                        drawCircle(\n                            color = goldSoft.copy(alpha = twinkle),\n                            radius = 5f,\n                            center = androidx.compose.ui.geometry.Offset(px, py),\n                        )\n                        drawLine(\n                            color = goldSoft.copy(alpha = twinkle * 0.8f),\n                            start = androidx.compose.ui.geometry.Offset(px - 9f, py),\n                            end = androidx.compose.ui.geometry.Offset(px + 9f, py),\n                            strokeWidth = 1.5f,\n                        )\n                        drawLine(\n                            color = goldSoft.copy(alpha = twinkle * 0.8f),\n                            start = androidx.compose.ui.geometry.Offset(px, py - 9f),\n                            end = androidx.compose.ui.geometry.Offset(px, py + 9f),\n                            strokeWidth = 1.5f,\n                        )\n                    }\n                }\n                if (cutoutBitmap != null) {\n                    Image(\n                        bitmap = cutoutBitmap,\n                        contentDescription = null,\n                        modifier = Modifier\n                            .fillMaxWidth(0.82f)\n                            .offset(y = floatOffset.dp),\n                    )\n                }\n            }\n            Spacer(Modifier.height(28.dp))\n            Text(\n                text = if (egg.kind == \"arrived\") \"到时间了\" else \"约定成功\",\n                style = MaterialTheme.typography.titleLarge,\n                fontWeight = FontWeight.Bold,\n                color = Color.White,\n            )\n            Spacer(Modifier.height(16.dp))\n            Surface(\n                color = Color.White.copy(alpha = 0.14f),\n                contentColor = Color.White,\n                shape = RoundedCornerShape(percent = 50),\n            ) {\n                Text(\n                    text = egg.capsuleText,\n                    style = MaterialTheme.typography.labelLarge,\n                    fontWeight = FontWeight.SemiBold,\n                    maxLines = 1,\n                    modifier = Modifier.padding(horizontal = 16.dp, vertical = 10.dp),\n                )\n            }\n            Spacer(Modifier.height(20.dp))\n            Text(\n                text = egg.titleText + \" · \" + egg.timeText,\n                style = MaterialTheme.typography.bodyLarge.copy(lineHeight = 28.sp),\n                color = Color.White.copy(alpha = 0.75f),\n            )\n            Spacer(Modifier.height(8.dp))\n            Text(\n                text = \"从最后一个停播位置开始\",\n                style = MaterialTheme.typography.bodyMedium.copy(lineHeight = 24.sp),\n                color = Color.White.copy(alpha = 0.60f),\n            )\n            Spacer(Modifier.height(36.dp))\n            if (egg.kind == \"arrived\") {\n                Button(\n                    onClick = {\n                        val schedule = WatchRoomManager.activeScheduleForSelf()\n                        WatchRoomManager.dismissEasterEgg()\n                        if (schedule != null) WatchRoomManager.enterPlaybackForSchedule(context, schedule)\n                    },\n                    modifier = Modifier.width(240.dp).height(52.dp),\n                ) { Text(\"进入播放\") }\n                Spacer(Modifier.height(16.dp))\n                TextButton(\n                    onClick = { WatchRoomManager.dismissEasterEgg() },\n                    modifier = Modifier.width(240.dp).height(48.dp),\n                ) { Text(\"稍后再进\", color = Color.White.copy(alpha = 0.85f)) }\n            } else {\n                Button(\n                    onClick = { WatchRoomManager.dismissEasterEgg() },\n                    modifier = Modifier.width(240.dp).height(52.dp),\n                ) { Text(\"知道了\") }\n            }\n        }\n    }\n}\n\n// [59v32] 大厅抽象光晕底：深色如效果图，浅色淡彩光晕，颜色全走 colorScheme。\n")
    save48(p48, u48, ["[59v48]", "WatchEasterEggDialog", "EASTER_EGG_CUTOUT_WEBP_BASE64_PARTS", "rememberInfiniteTransition", "BitmapFactory", "PathEffect", "graphicsLayer", "后天"], ["\"明天\" else SimpleDateFormat"])
    print("[59v48] patched ui " + UI)
print("[59v48] ui OK")
print("[59v48] OK")
PYEOF48

python3 - <<'PYEOF49'
import pathlib, sys
def die49(m):
    print("[59v49] ERROR " + m, file=sys.stderr); sys.exit(1)
def load49(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die49("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep49(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die49(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save49(path, text, required, absent):
    for token in required:
        if token not in text:
            die49("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die49("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
p49, m49 = load49(MGR)
if "[59v49]" in m49:
    for tok49 in ["checkArrivedSchedules", "dismissEasterEgg(context", "setAppointmentInvitee", "rotateAppointmentInviteToken", "appointmentInviteeNickname", "appointmentInviteTokens"]:
        if tok49 not in m49:
            die49(MGR + " 已有 [59v49] 但缺 " + tok49)
    print("[59v49] 已应用，跳过 " + MGR)
else:
    m49 = rep49(m49, "state 加被约人昵称字段",
        "    val appointmentRoom: Boolean = false, // [59v47] 约定房：大厅据此显示可调上限\n",
        "    val appointmentRoom: Boolean = false, // [59v47] 约定房：大厅据此显示可调上限\n    val appointmentInviteeNickname: String = \"\", // [59v49] 约定房当前指定的被约人昵称，快照回填；空=未指定\n")
    m49 = rep49(m49, "邀请凭证内存 map + 待 ack 集",
        "    private val pendingCapacityRequests = mutableSetOf<String>() // [59v47] 待 ack 的房主调上限请求\n",
        "    private val pendingCapacityRequests = mutableSetOf<String>() // [59v47] 待 ack 的房主调上限请求\n    private val pendingInviteeRequests = mutableSetOf<String>() // [59v49] 待 ack 的指定被约人请求\n    private val pendingInviteTokenRequests = mutableSetOf<String>() // [59v49] 待 ack 的邀请凭证轮换请求\n    private val appointmentInviteTokens = mutableMapOf<String, String>() // [59v49] 约定房邀请凭证原文只放内存，退出/解散即清，绝不写盘\n")
    m49 = rep49(m49, "30 秒轮询到时间彩蛋",
        "                delay(1000L) // [59v29] 本地纠偏 1 秒一次（不发网络），上报仍 2 秒一次\n                tick += 1\n                val current = _state.value\n                if (!current.inRoom || !current.connected) continue\n",
        "                delay(1000L) // [59v29] 本地纠偏 1 秒一次（不发网络），上报仍 2 秒一次\n                tick += 1\n                if (tick % 30 == 0) { // [59v49] 到时间彩蛋定时轮询：App 在前台时每 30 秒扫一次已确认约定，到点即弹；未进房也扫本机持久化约定\n                    AppContextHolder.context()?.let { checkArrivedSchedules(it) }\n                }\n                val current = _state.value\n                if (!current.inRoom || !current.connected) continue\n")
    m49 = rep49(m49, "彩蛋先显后写",
        "    fun dismissEasterEgg() { // [59v48] 彩蛋弹屏手动关闭，不清已弹标记\n        if (_state.value.easterEgg != null) _state.update { it.copy(easterEgg = null) }\n    }\n\n    private fun maybeShowEasterEgg(context: Context, schedule: WatchSchedule, kind: String) { // [59v48] 确认/到时间各弹一次：SharedPreferences 记已弹，换机/清数据可再弹一次\n        val key = (if (kind == \"arrived\") KEY_EGG_ARRIVED else KEY_EGG_CONFIRMED) + schedule.id\n        if (prefs(context).getBoolean(key, false)) return\n        prefs(context).edit().putBoolean(key, true).apply()\n        val capsule = scheduleCapsuleText(schedule)\n",
        "    fun dismissEasterEgg(context: Context) { // [59v49] 彩蛋弹屏手动关闭才记已弹：用户真正看到并点“知道了/进入播放/稍后再进”后写 true；进程被杀/没看到不记，下次仍可再弹\n        val egg = _state.value.easterEgg ?: return\n        val key = (if (egg.kind == \"arrived\") KEY_EGG_ARRIVED else KEY_EGG_CONFIRMED) + egg.scheduleId\n        prefs(context.applicationContext).edit().putBoolean(key, true).apply()\n        _state.update { it.copy(easterEgg = null) }\n    }\n\n    private fun maybeShowEasterEgg(context: Context, schedule: WatchSchedule, kind: String) { // [59v49] 确认/到时间各弹一次：只读已弹标记，先显后写，关闭时才记\n        val key = (if (kind == \"arrived\") KEY_EGG_ARRIVED else KEY_EGG_CONFIRMED) + schedule.id\n        if (prefs(context).getBoolean(key, false)) return\n        if (_state.value.easterEgg?.scheduleId == schedule.id && _state.value.easterEgg?.kind == kind) return\n        val capsule = scheduleCapsuleText(schedule)\n")
    m49 = rep49(m49, "到时间判定抽取共用函数",
        "    fun scanSchedulesOnEntry(context: Context) { // [59v43] 进 App 扫一次：24 小时内过期补发站内卡\n        ensureInit(context)\n        val appContext = context.applicationContext\n        val nowMs = System.currentTimeMillis()\n        val selfId = _state.value.selfId\n        if (selfId.isEmpty()) return\n        for (schedule in _state.value.schedules) {\n            if (schedule.status != \"confirmed\") continue\n            if (schedule.scheduledAtMs >= nowMs) continue\n            if (nowMs - schedule.scheduledAtMs > 24L * 60L * 60L * 1000L) continue\n            if (prefs(appContext).getBoolean(KEY_REMINDED + schedule.id, false)) continue\n            prefs(appContext).edit().putBoolean(KEY_REMINDED + schedule.id, true).apply()\n            val other = scheduleOtherName(schedule)\n            val episode = \"第\" + (schedule.episodeIndex + 1) + \"集\"\n            _state.update {\n                it.copy(scheduleNotice = \"提醒：与\" + other + \"约的《\" + schedule.title + \"》\" + episode + \"已到约定时间，点进入播放从上次位置继续看\")\n            }\n            maybeShowEasterEgg(context, schedule, \"arrived\") // [59v48] 到约定时间进 App 弹一次\n        }\n    }\n",
        "    fun scanSchedulesOnEntry(context: Context) { // [59v43] 进 App 扫一次：24 小时内过期补发站内卡\n        ensureInit(context)\n        checkArrivedSchedules(context) // [59v49] 进 App/进房补弹与 30 秒轮询共用同一判定\n    }\n\n    private fun checkArrivedSchedules(context: Context) { // [59v49] 到时间判定：站内卡与到时间彩蛋同一条件、同一时刻触发；也扫本机持久化的已确认约定（未进房时房内 schedules 为空）\n        val appContext = context.applicationContext\n        val nowMs = System.currentTimeMillis()\n        val selfId = _state.value.selfId\n        if (selfId.isEmpty()) return\n        val seenIds = mutableSetOf<String>()\n        val candidates = _state.value.schedules.filter { it.status == \"confirmed\" && seenIds.add(it.id) } +\n            listOfNotNull(_state.value.appointmentSchedule?.takeIf { it.status == \"confirmed\" && seenIds.add(it.id) })\n        for (schedule in candidates) {\n            if (schedule.scheduledAtMs >= nowMs) continue\n            if (nowMs - schedule.scheduledAtMs > 24L * 60L * 60L * 1000L) continue\n            if (prefs(appContext).getBoolean(KEY_REMINDED + schedule.id, false)) continue\n            prefs(appContext).edit().putBoolean(KEY_REMINDED + schedule.id, true).apply()\n            val other = scheduleOtherName(schedule)\n            val episode = \"第\" + (schedule.episodeIndex + 1) + \"集\"\n            _state.update {\n                it.copy(scheduleNotice = \"提醒：与\" + other + \"约的《\" + schedule.title + \"》\" + episode + \"已到约定时间，点进入播放从上次位置继续看\")\n            }\n            maybeShowEasterEgg(context, schedule, \"arrived\") // [59v49] 到约定时间弹一次（轮询/进 App/进房同一落点）\n        }\n    }\n")
    m49 = rep49(m49, "建房回包存邀请凭证",
        "                saveInviteCredential(appContext, code, password.take(64)) // [59v43] 凭证只发约定两人，本机存\n",
        "                saveInviteCredential(appContext, code, password.take(64)) // [59v43] 凭证只发约定两人，本机存\n                json.optStringClean(\"appointmentInviteToken\").takeIf { it.isNotEmpty() }?.let { saveAppointmentInviteToken(code, it) } // [59v49] 约定房邀请凭证原文只放内存，房主分享给被约人首次绑定用\n")
    m49 = rep49(m49, "joinRoom 加 inviteToken 参数",
        "    fun joinRoom(context: Context, roomCode: String, nickname: String, password: String) {\n",
        "    fun joinRoom(context: Context, roomCode: String, nickname: String, password: String, inviteToken: String = \"\") { // [59v49] 邀请凭证仅首次绑定被约席位用；昵称+密码 alone 不绑定\n")
    m49 = rep49(m49, "joinRoom 发邀请凭证",
        "        if (password.isNotEmpty()) payload.put(\"password\", password.take(64))\n        roomPassword = password.take(64) // [59v43]\n        saveInviteCredential(appContext, code, password.take(64)) // [59v43]\n",
        "        if (password.isNotEmpty()) payload.put(\"password\", password.take(64))\n        if (inviteToken.isNotEmpty()) payload.put(\"inviteToken\", inviteToken.take(128)) // [59v49] 邀请凭证单独字段发服务端验 hash；手填密码不进此字段\n        if (inviteToken.isNotEmpty()) saveAppointmentInviteToken(code, inviteToken) // [59v49] 凭证只放内存，换设备重绑时可再用\n        roomPassword = password.take(64) // [59v43]\n        saveInviteCredential(appContext, code, password.take(64)) // [59v43]\n")
    m49 = rep49(m49, "指定被约人 + 轮换凭证",
        "    fun setDnd(context: Context, enabled: Boolean) { // [59v43] 勿扰按房间会话，不持久\n",
        "    fun setAppointmentInvitee(nickname: String) { // [59v49] 约定房房主在房内手动指定被约人：空昵称老约定房靠它开门；已在房内的同名成员服务端立即占席\n        if (!_state.value.isOwner || !_state.value.connected || !_state.value.appointmentRoom) return\n        val clean = nickname.trim().take(24)\n        if (clean.isEmpty()) return\n        val requestId = nextRequestId(\"apptinv\")\n        pendingInviteeRequests.add(requestId)\n        send(JSONObject().put(\"type\", \"room.appointment_invitee\").put(\"nickname\", clean).put(\"requestId\", requestId))\n    }\n\n    fun rotateAppointmentInviteToken() { // [59v49] 约定房房主重发邀请凭证：App 重启后内存凭证丢了可再领一个，旧凭证随即失效\n        if (!_state.value.isOwner || !_state.value.connected || !_state.value.appointmentRoom) return\n        val requestId = nextRequestId(\"appttok\")\n        pendingInviteTokenRequests.add(requestId)\n        send(JSONObject().put(\"type\", \"room.appointment_invite_token\").put(\"requestId\", requestId))\n    }\n\n    fun setDnd(context: Context, enabled: Boolean) { // [59v43] 勿扰按房间会话，不持久\n")
    m49 = rep49(m49, "ack 回填指定昵称 + 新凭证",
        "                if (pendingCapacityRequests.remove(ackRequestId)) { // [59v47] 调上限 ack：快照/广播随后回填新上限\n                    val ackCapacity = json.optInt(\"capacity\", 0)\n                    if (ackCapacity > 0) {\n                        _state.update { it.copy(chatError = \"人数上限已改为 \" + ackCapacity + \" 人\") }\n                    }\n                }\n",
        "                if (pendingCapacityRequests.remove(ackRequestId)) { // [59v47] 调上限 ack：快照/广播随后回填新上限\n                    val ackCapacity = json.optInt(\"capacity\", 0)\n                    if (ackCapacity > 0) {\n                        _state.update { it.copy(chatError = \"人数上限已改为 \" + ackCapacity + \" 人\") }\n                    }\n                }\n                if (pendingInviteeRequests.remove(ackRequestId)) { // [59v49] 指定被约人 ack：快照/广播随后回填昵称，先给一句确认\n                    val ackInvitee = json.optStringClean(\"appointmentInviteeNickname\")\n                    if (ackInvitee.isNotEmpty()) {\n                        _state.update { it.copy(appointmentInviteeNickname = ackInvitee, chatError = \"已指定被约人：\" + ackInvitee) }\n                    }\n                }\n                if (pendingInviteTokenRequests.remove(ackRequestId)) { // [59v49] 邀请凭证轮换 ack：新凭证只放内存\n                    json.optStringClean(\"appointmentInviteToken\").takeIf { it.isNotEmpty() }?.let { saveAppointmentInviteToken(_state.value.roomCode, it) }\n                }\n")
    m49 = rep49(m49, "error 路径清待 ack",
        "        if (failedNudgeRequestId.isNotEmpty()) pendingPasswordRequests.remove(failedNudgeRequestId) // [59v46] 改密被拒清待 ack\n        if (failedNudgeRequestId.isNotEmpty()) pendingCapacityRequests.remove(failedNudgeRequestId) // [59v47] 调上限被拒清待 ack\n",
        "        if (failedNudgeRequestId.isNotEmpty()) pendingPasswordRequests.remove(failedNudgeRequestId) // [59v46] 改密被拒清待 ack\n        if (failedNudgeRequestId.isNotEmpty()) pendingCapacityRequests.remove(failedNudgeRequestId) // [59v47] 调上限被拒清待 ack\n        if (failedNudgeRequestId.isNotEmpty()) pendingInviteeRequests.remove(failedNudgeRequestId) // [59v49] 指定被约人被拒清待 ack\n        if (failedNudgeRequestId.isNotEmpty()) pendingInviteTokenRequests.remove(failedNudgeRequestId) // [59v49] 轮换凭证被拒清待 ack\n")
    m49 = rep49(m49, "邀请凭证内存 helpers",
        "    private fun saveInviteCredential(context: Context, roomCode: String, password: String) { // [59v46] 凭证只放内存，24 小时过期；不写盘，不留痕\n        if (roomCode.isEmpty() || password.isEmpty()) return\n        inviteCredentials[roomCode] = Pair(password.take(64), System.currentTimeMillis() + 24L * 60L * 60L * 1000L)\n    }\n",
        "    private fun saveInviteCredential(context: Context, roomCode: String, password: String) { // [59v46] 凭证只放内存，24 小时过期；不写盘，不留痕\n        if (roomCode.isEmpty() || password.isEmpty()) return\n        inviteCredentials[roomCode] = Pair(password.take(64), System.currentTimeMillis() + 24L * 60L * 60L * 1000L)\n    }\n\n    fun storedAppointmentInviteToken(roomCode: String): String { // [59v49] 只读内存不读盘；退出/解散即清\n        return appointmentInviteTokens[roomCode].orEmpty()\n    }\n\n    private fun saveAppointmentInviteToken(roomCode: String, token: String) { // [59v49] 邀请凭证原文只放内存，绝不写 SharedPreferences；房主建房/轮换、被约人加入时存\n        if (roomCode.isEmpty() || token.isEmpty()) return\n        appointmentInviteTokens[roomCode] = token.take(128)\n    }\n\n    fun clearAppointmentInviteToken(roomCode: String) { // [59v49] 轮换后旧凭证即失，用后即清\n        if (roomCode.isEmpty()) appointmentInviteTokens.clear() else appointmentInviteTokens.remove(roomCode)\n    }\n")
    m49 = rep49(m49, "退出解散清邀请凭证内存",
        "        inviteCredentials.clear() // [59v45] 退出/解散/过期清内存凭证\n",
        "        inviteCredentials.clear() // [59v45] 退出/解散/过期清内存凭证\n        appointmentInviteTokens.clear() // [59v49] 退出/解散/过期清邀请凭证内存\n")
    m49 = rep49(m49, "快照回填被约人昵称",
        "                hasPassword = room?.optBoolean(\"hasPassword\", current.hasPassword) ?: current.hasPassword, // [59v46]\n                appointmentRoom = room?.optBoolean(\"appointmentRoom\", current.appointmentRoom) ?: current.appointmentRoom, // [59v47]\n",
        "                hasPassword = room?.optBoolean(\"hasPassword\", current.hasPassword) ?: current.hasPassword, // [59v46]\n                appointmentRoom = room?.optBoolean(\"appointmentRoom\", current.appointmentRoom) ?: current.appointmentRoom, // [59v47]\n                appointmentInviteeNickname = if (room != null && room.has(\"appointmentInviteeNickname\")) room.optStringClean(\"appointmentInviteeNickname\") else current.appointmentInviteeNickname, // [59v49] 快照带被约人昵称回大厅\n")
    m49 = rep49(m49, "room.updated 回填被约人昵称",
        "                capacity = room?.optInt(\"capacity\", current.capacity) ?: current.capacity,\n                appointmentRoom = room?.optBoolean(\"appointmentRoom\", current.appointmentRoom) ?: current.appointmentRoom, // [59v47]\n",
        "                capacity = room?.optInt(\"capacity\", current.capacity) ?: current.capacity,\n                appointmentRoom = room?.optBoolean(\"appointmentRoom\", current.appointmentRoom) ?: current.appointmentRoom, // [59v47]\n                appointmentInviteeNickname = if (room != null && room.has(\"appointmentInviteeNickname\")) room.optStringClean(\"appointmentInviteeNickname\") else current.appointmentInviteeNickname, // [59v49] room.updated 带被约人昵称回大厅\n")
    m49 = rep49(m49, "邀请文案附凭证",
        "        val link = \"harbox://watch-room?server=\" + Uri.encode(current.serverUrl) +\n            \"&code=\" + current.roomCode + \"&from=\" + Uri.encode(who)\n        return who + \"在 \" + formatDateTime(System.currentTimeMillis()) + \" 邀请你\" + what +\n            \"，房间码 \" + current.roomCode + \"。点链接打开 HarBox 一起看，确认后点加入进房。\\n\" + link\n",
        "        val link = \"harbox://watch-room?server=\" + Uri.encode(current.serverUrl) +\n            \"&code=\" + current.roomCode + \"&from=\" + Uri.encode(who)\n        val inviteTokenText = if (current.appointmentRoom) storedAppointmentInviteToken(current.roomCode) else \"\" // [59v49] 约定房邀请文案附凭证原文，被约人首次进房时填加入页\n        return who + \"在 \" + formatDateTime(System.currentTimeMillis()) + \" 邀请你\" + what +\n            \"，房间码 \" + current.roomCode + \"。点链接打开 HarBox 一起看，确认后点加入进房。\" +\n            (if (inviteTokenText.isEmpty()) \"\" else \"\\n邀请凭证：\" + inviteTokenText + \"（被约人首次进房时填在加入页，仅首次绑定被约席位用）\") + \"\\n\" + link\n")
    save49(p49, m49, ["[59v49]", "checkArrivedSchedules", "dismissEasterEgg(context", "setAppointmentInvitee", "rotateAppointmentInviteToken", "appointmentInviteeNickname", "appointmentInviteTokens", "tick % 30"], ["prefs(context).edit().putBoolean(key, true).apply()", "fun dismissEasterEgg() {"])
    print("[59v49] patched manager " + MGR)
print("[59v49] manager OK")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p49, u49 = load49(UI)
if "[59v49]" in u49:
    for tok49 in ["setAppointmentInvitee", "dismissEasterEgg(context)", "fun WatchEasterEggDialog", "inviteToken"]:
        if tok49 not in u49:
            die49(UI + " 已有 [59v49] 但缺 " + tok49)
    print("[59v49] 已应用，跳过 " + UI)
else:
    u49 = rep49(u49, "加入页加邀请凭证输入框 state",
        "    var password by rememberSaveable { mutableStateOf(\"\") }\n",
        "    var password by rememberSaveable { mutableStateOf(\"\") }\n    var inviteToken by rememberSaveable { mutableStateOf(\"\") } // [59v49] 加入页邀请凭证输入，被约人首次进房绑定席位用\n")
    u49 = rep49(u49, "邀请凭证输入框仅加入模式",
        "                label = { Text(if (mode == 0) \"房间密码（可选）\" else \"房间密码（无密码可空）\") },\n                singleLine = true,\n                visualTransformation = PasswordVisualTransformation(),\n                modifier = Modifier.fillMaxWidth(),\n            )\n        }\n        if (mode == 0) {\n",
        "                label = { Text(if (mode == 0) \"房间密码（可选）\" else \"房间密码（无密码可空）\") },\n                singleLine = true,\n                visualTransformation = PasswordVisualTransformation(),\n                modifier = Modifier.fillMaxWidth(),\n            )\n        }\n        if (mode == 1) { // [59v49] 邀请凭证输入框：被约人首次进房绑定席位用，手填密码不走这里\n            Spacer(Modifier.height(12.dp))\n            OutlinedTextField(\n                value = inviteToken,\n                onValueChange = { inviteToken = it.filter { ch -> ch.isLetterOrDigit() }.take(128) },\n                label = { Text(\"邀请凭证（可选，被约人首次进房填写）\") },\n                singleLine = true,\n                modifier = Modifier.fillMaxWidth(),\n            )\n        }\n        if (mode == 0) {\n")
    u49 = rep49(u49, "加入调用传凭证",
        "                            WatchRoomManager.joinRoom(context, roomCode, nickname, password)\n",
        "                            WatchRoomManager.joinRoom(context, roomCode, nickname, password, inviteToken) // [59v49] 邀请凭证随加入发服务端验 hash\n")
    u49 = rep49(u49, "大厅指定被约人输入框 state",
        "    var passwordDraft by rememberSaveable(state.roomCode) { mutableStateOf(\"\") } // [59v46]\n",
        "    var passwordDraft by rememberSaveable(state.roomCode) { mutableStateOf(\"\") } // [59v46]\n    var inviteeDraft by rememberSaveable(state.roomCode) { mutableStateOf(\"\") } // [59v49] 房主指定被约人输入框\n")
    u49 = rep49(u49, "大厅指定被约人卡片行",
        "                        TextButton(\n                            onClick = { WatchRoomManager.setRoomCapacity(state.capacity + 1) },\n                            enabled = state.connected && state.capacity < 8,\n                        ) { Text(\"＋\") }\n                    }\n                }\n            }\n        }\n",
        "                        TextButton(\n                            onClick = { WatchRoomManager.setRoomCapacity(state.capacity + 1) },\n                            enabled = state.connected && state.capacity < 8,\n                        ) { Text(\"＋\") }\n                    }\n                    Spacer(Modifier.height(10.dp))\n                    HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)\n                    Spacer(Modifier.height(10.dp))\n                    Text( // [59v49] 约定房被约人指定：空昵称老约定房房主在此填被约人昵称开门；已在房内的同名成员立即占席\n                        text = \"被约人：\" + if (state.appointmentInviteeNickname.isEmpty()) \"未指定（空昵称老房须房主指定或凭邀请凭证首次绑定）\" else state.appointmentInviteeNickname,\n                        style = MaterialTheme.typography.bodyMedium,\n                        color = MaterialTheme.colorScheme.onSurface,\n                    )\n                    Spacer(Modifier.height(8.dp))\n                    Row(verticalAlignment = Alignment.CenterVertically) {\n                        OutlinedTextField(\n                            value = inviteeDraft,\n                            onValueChange = { inviteeDraft = it.take(24) },\n                            label = { Text(\"被约人昵称\") },\n                            singleLine = true,\n                            modifier = Modifier.weight(1f),\n                        )\n                        Spacer(Modifier.width(8.dp))\n                        Button(\n                            onClick = { WatchRoomManager.setAppointmentInvitee(inviteeDraft) },\n                            enabled = state.connected,\n                            modifier = Modifier.height(48.dp),\n                        ) { Text(\"指定\") }\n                    }\n                }\n            }\n        }\n")
    u49 = rep49(u49, "彩蛋弹屏去 private",
        "private fun WatchEasterEggDialog(egg: WatchEasterEgg) { // [59v48] 约看彩蛋弹屏：抠字 + 金环 + 涟漪 + 星光，留白放宽不挤\n",
        "fun WatchEasterEggDialog(egg: WatchEasterEgg) { // [59v49] 去 private：半屏/全屏播放页（DetailScreen）与大厅共用同一弹屏\n")
    u49 = rep49(u49, "进入播放关闭点传 context",
        "                        val schedule = WatchRoomManager.activeScheduleForSelf()\n                        WatchRoomManager.dismissEasterEgg()\n                        if (schedule != null) WatchRoomManager.enterPlaybackForSchedule(context, schedule)\n",
        "                        val schedule = WatchRoomManager.activeScheduleForSelf()\n                        WatchRoomManager.dismissEasterEgg(context) // [59v49] 真正看到并点关闭才记已弹\n                        if (schedule != null) WatchRoomManager.enterPlaybackForSchedule(context, schedule)\n")
    u49 = rep49(u49, "稍后再进关闭点传 context",
        "                    onClick = { WatchRoomManager.dismissEasterEgg() },\n                    modifier = Modifier.width(240.dp).height(48.dp),\n",
        "                    onClick = { WatchRoomManager.dismissEasterEgg(context) }, // [59v49] 真正看到并点关闭才记已弹\n                    modifier = Modifier.width(240.dp).height(48.dp),\n")
    u49 = rep49(u49, "知道了关闭点传 context",
        "                    onClick = { WatchRoomManager.dismissEasterEgg() },\n                    modifier = Modifier.width(240.dp).height(52.dp),\n",
        "                    onClick = { WatchRoomManager.dismissEasterEgg(context) }, // [59v49] 真正看到并点关闭才记已弹\n                    modifier = Modifier.width(240.dp).height(52.dp),\n")
    save49(p49, u49, ["[59v49]", "setAppointmentInvitee", "dismissEasterEgg(context)", "fun WatchEasterEggDialog", "inviteToken", "inviteeDraft"], ["private fun WatchEasterEggDialog", "dismissEasterEgg()"])
    print("[59v49] patched ui " + UI)
print("[59v49] ui OK")

DETAIL = "app/src/main/java/com/github/avbox/osc/ui/DetailScreen.kt"
p49, d49 = load49(DETAIL)
if "[59v49]" in d49:
    for tok49 in ["WatchEasterEggDialog", "toggleControllerControls"]:
        if tok49 not in d49:
            die49(DETAIL + " 已有 [59v49] 但缺 " + tok49)
    print("[59v49] 已应用，跳过 " + DETAIL)
else:
    d49 = rep49(d49, "彩蛋到点先收控制栏",
        "    val container = activity.playContainer\n    val scope = rememberCoroutineScope()\n",
        "    val container = activity.playContainer\n    LaunchedEffect(watchRoomState.easterEgg) { // [59v49] 约看彩蛋到点先收播放控制栏再弹，免得控制栏盖在弹屏上；半屏/全屏播放页共用\n        if (watchRoomState.easterEgg != null && container?.uiState()?.controlsVisible == true) {\n            container?.toggleControllerControls()\n        }\n    }\n    val scope = rememberCoroutineScope()\n")
    d49 = rep49(d49, "播放页挂彩蛋弹屏",
        "            if (inTransition) {\n                Box(\n                    modifier = Modifier\n                        .fillMaxSize()\n                        .pointerInput(Unit) {\n                            awaitPointerEventScope {\n                                while (true) {\n                                    awaitPointerEvent().changes.forEach { it.consume() }\n                                }\n                            }\n                        },\n                )\n            }\n        }\n\n        EpisodeSheet(vm, slideFromEnd = fullBox && isLandscapeNow, showQuality = full)\n",
        "            if (inTransition) {\n                Box(\n                    modifier = Modifier\n                        .fillMaxSize()\n                        .pointerInput(Unit) {\n                            awaitPointerEventScope {\n                                while (true) {\n                                    awaitPointerEvent().changes.forEach { it.consume() }\n                                }\n                            }\n                        },\n                )\n            }\n            if (watchRoomState.inRoom) { // [59v49] 彩蛋挂在当前可见层：半屏/全屏播放页到点也弹，大厅那份不动；未进房不弹\n                watchRoomState.easterEgg?.let { egg -> WatchEasterEggDialog(egg = egg) }\n            }\n        }\n\n        EpisodeSheet(vm, slideFromEnd = fullBox && isLandscapeNow, showQuality = full)\n")
    save49(p49, d49, ["[59v49]", "WatchEasterEggDialog", "toggleControllerControls", "watchRoomState.inRoom"], [])
    print("[59v49] patched detail " + DETAIL)
print("[59v49] detail OK")
print("[59v49] OK")
PYEOF49


python3 - <<'PYEOF50'
import pathlib, sys
def die50(m):
    print("[59v50] ERROR " + m, file=sys.stderr); sys.exit(1)
def load50(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die50("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep50(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die50(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save50(path, text, required, absent):
    for token in required:
        if token not in text:
            die50("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die50("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
p50, m50 = load50(MGR)
if "[59v50]" in m50:
    for tok50 in ["pendingEasterEggs", "isAppForeground", "KEY_REMINDED + schedule.id, false) // [59v50]"]: 
        if tok50 not in m50:
            die50(MGR + " 已有 [59v50] 但缺 " + tok50)
    print("[59v50] 已应用，跳过 " + MGR)
else:
    m50 = rep50(m50, "前台判断 import",
        "import android.app.NotificationChannel\n",
        "import android.app.ActivityManager // [59v50] 前台判断用框架 API，不引 lifecycle-process 新库\nimport android.app.NotificationChannel\n")
    m50 = rep50(m50, "state 加彩蛋队列字段",
        "    val easterEgg: WatchEasterEgg? = null, // [59v48] 约看彩蛋弹屏：确认/到时间各弹一次\n",
        "    val easterEgg: WatchEasterEgg? = null, // [59v48] 约看彩蛋弹屏：确认/到时间各弹一次\n    val pendingEasterEggs: List<WatchEasterEgg> = emptyList(), // [59v50] 彩蛋队列：确认蛋与到时间蛋同约定时排队，关闭一个再弹下一个，不互相吞\n")
    m50 = rep50(m50, "前台判断 helper",
        "    private fun startPeriodic() {\n",
        "    private fun isAppForeground(context: Context): Boolean { // [59v50] 框架 ActivityManager 判前台；取不到进程表时放行轮询，不把彩蛋静默堵死\n        val am = context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager ?: return true\n        return am.runningAppProcesses?.any { it.importance == ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND && it.processName == context.packageName } ?: true\n    }\n\n    private fun startPeriodic() {\n")
    m50 = rep50(m50, "轮询只在前台扫",
        "                if (tick % 30 == 0) { // [59v49] 到时间彩蛋定时轮询：App 在前台时每 30 秒扫一次已确认约定，到点即弹；未进房也扫本机持久化约定\n                    AppContextHolder.context()?.let { checkArrivedSchedules(it) }\n                }\n",
        "                if (tick % 30 == 0) { // [59v50] 前台才轮询：后台不弹、不记；进程活着但切后台时跳过，P1-5 宣称修\n                    AppContextHolder.context()?.let { if (isAppForeground(it)) checkArrivedSchedules(it) }\n                }\n")
    m50 = rep50(m50, "关闭彩蛋弹队列下一个",
        "    fun dismissEasterEgg(context: Context) { // [59v49] 彩蛋弹屏手动关闭才记已弹：用户真正看到并点“知道了/进入播放/稍后再进”后写 true；进程被杀/没看到不记，下次仍可再弹\n        val egg = _state.value.easterEgg ?: return\n        val key = (if (egg.kind == \"arrived\") KEY_EGG_ARRIVED else KEY_EGG_CONFIRMED) + egg.scheduleId\n        prefs(context.applicationContext).edit().putBoolean(key, true).apply()\n        _state.update { it.copy(easterEgg = null) }\n    }\n",
        "    fun dismissEasterEgg(context: Context) { // [59v50] 关闭才记已弹，队列里下一个接着弹；取消/退出/解散清蛋不记（另有清蛋路径）\n        val egg = _state.value.easterEgg ?: return\n        val key = (if (egg.kind == \"arrived\") KEY_EGG_ARRIVED else KEY_EGG_CONFIRMED) + egg.scheduleId\n        prefs(context.applicationContext).edit().putBoolean(key, true).apply()\n        _state.update {\n            val rest = it.pendingEasterEggs\n            it.copy(easterEgg = rest.firstOrNull(), pendingEasterEggs = rest.drop(1))\n        }\n    }\n")
    m50 = rep50(m50, "彩蛋入队不吞",
        "        if (_state.value.easterEgg?.scheduleId == schedule.id && _state.value.easterEgg?.kind == kind) return\n        val capsule = scheduleCapsuleText(schedule)\n",
        "        if (_state.value.easterEgg?.scheduleId == schedule.id && _state.value.easterEgg?.kind == kind) return\n        val capsule = scheduleCapsuleText(schedule)\n")
    m50 = rep50(m50, "彩蛋展示改入队",
        "        _state.update {\n            it.copy(easterEgg = WatchEasterEgg(scheduleId = schedule.id, kind = kind, capsuleText = capsule.first, titleText = titleText, timeText = timeText))\n        }\n",
        "        val newEgg = WatchEasterEgg(scheduleId = schedule.id, kind = kind, capsuleText = capsule.first, titleText = titleText, timeText = timeText) // [59v50] 彩蛋队列：当前已有弹屏时新蛋排队，不吞掉\n        if (_state.value.easterEgg != null) {\n            if (_state.value.pendingEasterEggs.none { it.scheduleId == schedule.id && it.kind == kind }) _state.update { it.copy(pendingEasterEggs = it.pendingEasterEggs + newEgg) }\n            return\n        }\n        _state.update { it.copy(easterEgg = newEgg) }\n")
    m50 = rep50(m50, "P0-1 reminded 不再是彩蛋的门",
        "            if (prefs(appContext).getBoolean(KEY_REMINDED + schedule.id, false)) continue\n            prefs(appContext).edit().putBoolean(KEY_REMINDED + schedule.id, true).apply()\n            val other = scheduleOtherName(schedule)\n            val episode = \"第\" + (schedule.episodeIndex + 1) + \"集\"\n            _state.update {\n                it.copy(scheduleNotice = \"提醒：与\" + other + \"约的《\" + schedule.title + \"》\" + episode + \"已到约定时间，点进入播放从上次位置继续看\")\n            }\n            maybeShowEasterEgg(context, schedule, \"arrived\") // [59v49] 到约定时间弹一次（轮询/进 App/进房同一落点）\n",
        "            val reminded = prefs(appContext).getBoolean(KEY_REMINDED + schedule.id, false) // [59v50] P0-1：站内卡只发一次，但 reminded 不再是彩蛋的门；彩蛋只认 egg_arrived_，关闭才记，杀进程重进可补弹\n            if (!reminded) {\n                prefs(appContext).edit().putBoolean(KEY_REMINDED + schedule.id, true).apply()\n                val other = scheduleOtherName(schedule)\n                val episode = \"第\" + (schedule.episodeIndex + 1) + \"集\"\n                _state.update {\n                    it.copy(scheduleNotice = \"提醒：与\" + other + \"约的《\" + schedule.title + \"》\" + episode + \"已到约定时间，点进入播放从上次位置继续看\")\n                }\n            }\n            maybeShowEasterEgg(context, schedule, \"arrived\") // [59v50] 到约定时间弹一次（轮询/进 App/进房同一落点），reminded 已写也不挡\n")
    m50 = rep50(m50, "取消约定清队列同约定蛋",
        "                    if (schedule.status != \"confirmed\" && _state.value.easterEgg?.scheduleId == schedule.id) _state.update { it.copy(easterEgg = null) } // [59v48] 约定取消/拒绝后正在弹的彩蛋收起\n",
        "                    if (schedule.status != \"confirmed\" && _state.value.easterEgg?.scheduleId == schedule.id) _state.update { it.copy(easterEgg = null, pendingEasterEggs = it.pendingEasterEggs.filter { queued -> queued.scheduleId != schedule.id }) } // [59v50] 约定取消/拒绝后正在弹与排队的同约定彩蛋都收起\n")
    m50 = rep50(m50, "退出解散清彩蛋队列",
        "                easterEgg = null, // [59v48] 退出/解散收起彩蛋\n",
        "                easterEgg = null, // [59v48] 退出/解散收起彩蛋\n                pendingEasterEggs = emptyList(), // [59v50] 退出/解散排队彩蛋一并清掉\n")
    m50 = rep50(m50, "轮换凭证 ack 给确认文案",
        "                if (pendingInviteTokenRequests.remove(ackRequestId)) { // [59v49] 邀请凭证轮换 ack：新凭证只放内存\n                    json.optStringClean(\"appointmentInviteToken\").takeIf { it.isNotEmpty() }?.let { saveAppointmentInviteToken(_state.value.roomCode, it) }\n                }\n",
        "                if (pendingInviteTokenRequests.remove(ackRequestId)) { // [59v50] 轮换凭证 ack：新凭证只放内存，旧凭证失效，给一句确认\n                    json.optStringClean(\"appointmentInviteToken\").takeIf { it.isNotEmpty() }?.let { saveAppointmentInviteToken(_state.value.roomCode, it) }\n                    _state.update { it.copy(chatError = \"邀请凭证已轮换，旧凭证失效\") }\n                }\n")
    save50(p50, m50, ["[59v50]", "pendingEasterEggs", "isAppForeground", "maybeShowEasterEgg"], ["fun dismissEasterEgg() {"])
    print("[59v50] patched manager " + MGR)
print("[59v50] manager OK")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p50, u50 = load50(UI)
if "[59v50]" in u50:
    for tok50 in ["轮换凭证", "弹屏拦截触摸"]:
        if tok50 not in u50:
            die50(UI + " 已有 [59v50] 但缺 " + tok50)
    print("[59v50] 已应用，跳过 " + UI)
else:
    u50 = rep50(u50, "弹屏拦截触摸",
        "    Box(\n        modifier = Modifier\n            .fillMaxSize()\n            .background(Color.Black.copy(alpha = 0.70f)),\n        contentAlignment = Alignment.Center,\n    ) {\n",
        "    Box(\n        modifier = Modifier\n            .fillMaxSize()\n            .background(Color.Black.copy(alpha = 0.70f))\n            .pointerInput(Unit) { // [59v50] 弹屏拦截触摸：点空白不透传到播放页，控制栏不在蛋上复现\n                awaitPointerEventScope {\n                    while (true) {\n                        awaitPointerEvent().changes.forEach { it.consume() }\n                    }\n                }\n            },\n        contentAlignment = Alignment.Center,\n    ) {\n")
    u50 = rep50(u50, "轮换凭证 UI 入口",
        "                        Button(\n                            onClick = { WatchRoomManager.setAppointmentInvitee(inviteeDraft) },\n                            enabled = state.connected,\n                            modifier = Modifier.height(48.dp),\n                        ) { Text(\"指定\") }\n                    }\n",
        "                        Button(\n                            onClick = { WatchRoomManager.setAppointmentInvitee(inviteeDraft) },\n                            enabled = state.connected,\n                            modifier = Modifier.height(48.dp),\n                        ) { Text(\"指定\") }\n                        Spacer(Modifier.width(8.dp))\n                        OutlinedButton( // [59v50] 轮换凭证 UI 入口：房主点一下重发凭证，旧凭证失效；内存凭证丢了可再领\n                            onClick = { WatchRoomManager.rotateAppointmentInviteToken() },\n                            enabled = state.connected,\n                            modifier = Modifier.height(48.dp),\n                        ) { Text(\"轮换凭证\") }\n                    }\n")
    save50(p50, u50, ["[59v50]", "轮换凭证", "弹屏拦截触摸"], [])
    print("[59v50] patched ui " + UI)
print("[59v50] ui OK")
print("[59v50] OK")
PYEOF50


python3 - <<'PYEOF51'
import pathlib, sys
def die51(m):
    print("[59v51] ERROR " + m, file=sys.stderr); sys.exit(1)
def load51(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die51("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep51(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die51(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save51(path, text, required, absent):
    for token in required:
        if token not in text:
            die51("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die51("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
p51, m51 = load51(MGR)
if "[59v51]" in m51:
    for tok51 in ["AppContextHolder.context()?.let { context -> // [59v51]"]: 
        if tok51 not in m51:
            die51(MGR + " 已有 [59v51] 但缺 " + tok51)
    print("[59v51] 已应用，跳过 " + MGR)
else:
    m51 = rep51(m51, "applySnapshot 取 context",
        "        _state.value.schedules.filter { it.status == \"confirmed\" }.maxByOrNull { it.scheduledAtMs }?.let { saveAppointmentSchedule(context, it) } // [59v46] 快照带回已确认约定即持久化\n        _state.value.schedules.filter { it.status == \"confirmed\" }.maxByOrNull { it.scheduledAtMs }?.let { maybeShowEasterEgg(context, it, \"confirmed\") } // [59v48] 离线时对方已确认，进房补弹一次\n        refreshScheduleReminders(context) // [59v43] 快照带回约定时补排本地提醒\n        scanSchedulesOnEntry(context) // [59v43] 进房也扫一次过期约定\n",
        "        AppContextHolder.context()?.let { context -> // [59v51] applySnapshot 本身无 context 参数，裸用 context 编译失败（CI 1644-1647）；无 context 时跳过这四步，快照本身不受影响\n            _state.value.schedules.filter { it.status == \"confirmed\" }.maxByOrNull { it.scheduledAtMs }?.let { saveAppointmentSchedule(context, it) } // [59v46] 快照带回已确认约定即持久化\n            _state.value.schedules.filter { it.status == \"confirmed\" }.maxByOrNull { it.scheduledAtMs }?.let { maybeShowEasterEgg(context, it, \"confirmed\") } // [59v48] 离线时对方已确认，进房补弹一次\n            refreshScheduleReminders(context) // [59v43] 快照带回约定时补排本地提醒\n            scanSchedulesOnEntry(context) // [59v43] 进房也扫一次过期约定\n        }\n")
    save51(p51, m51, ["[59v51]", "AppContextHolder.context()?.let { context ->", "saveAppointmentSchedule(context, it)"], [])
    print("[59v51] patched manager " + MGR)
print("[59v51] manager OK")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p51, u51 = load51(UI)
if "[59v51]" in u51:
    for tok51 in ["import androidx.compose.animation.core.animateFloat // [59v51]", "import com.github.avbox.osc.player.WatchEasterEgg // [59v51]"]:
        if tok51 not in u51:
            die51(UI + " 已有 [59v51] 但缺 " + tok51)
    print("[59v51] 已应用，跳过 " + UI)
else:
    u51 = rep51(u51, "animateFloat import",
        "import androidx.compose.animation.core.animateFloatAsState\n",
        "import androidx.compose.animation.core.animateFloat // [59v51] InfiniteTransition.animateFloat 是扩展函数，无此 import 编译失败（CI 2300-2340）；同 import 已在 Skeleton.kt / FeedCard.kt 用同款调用\nimport androidx.compose.animation.core.animateFloatAsState\n")
    u51 = rep51(u51, "WatchEasterEgg import",
        "import com.github.avbox.osc.player.WatchChat\n",
        "import com.github.avbox.osc.player.WatchChat\nimport com.github.avbox.osc.player.WatchEasterEgg // [59v51] 彩蛋数据类型，缺 import 致 WatchEasterEgg/scheduleId/kind unresolved（CI 2284/2288）\n")
    save51(p51, u51, ["[59v51]", "import androidx.compose.animation.core.animateFloat ", "import com.github.avbox.osc.player.WatchEasterEgg"], [])
    print("[59v51] patched ui " + UI)
print("[59v51] ui OK")
print("[59v51] OK")
PYEOF51


python3 - <<'PYEOF52'
import pathlib, sys
def die52(m):
    print("[59v52] ERROR " + m, file=sys.stderr); sys.exit(1)
def load52(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die52("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep52(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die52(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save52(path, text, required, absent):
    for token in required:
        if token not in text:
            die52("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die52("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p52, u52 = load52(UI)
if "[59v52]" in u52:
    for tok52 in ["import androidx.compose.foundation.combinedClickable // [59v52]", "WatchMemberActionCard", "actionMember", "longPressMember"]:
        if tok52 not in u52:
            die52(UI + " 已有 [59v52] 但缺 " + tok52)
    print("[59v52] 已应用，跳过 " + UI)
else:
    u52 = rep52(u52, "combinedClickable import",
        "import androidx.compose.foundation.clickable\n",
        "import androidx.compose.foundation.clickable\nimport androidx.compose.foundation.combinedClickable // [59v52] 长按头像：combinedClickable 已在 PressableCard/SettingsGroup/UserPlaylistScreen 同款使用\n")
    u52 = rep52(u52, "改密声明保留说明",
        "    var editingPassword by rememberSaveable(state.roomCode) { mutableStateOf(false) } // [59v46] 房主改密入口\n    var passwordDraft by rememberSaveable(state.roomCode) { mutableStateOf(\"\") } // [59v46]\n",
        "    // [59v52] 大厅改密卡已撤（用户不用），两行声明保留：v46 幂等守卫查 editingPassword，删了全链二跑会红；后端 setRoomPassword 不动\n    var editingPassword by rememberSaveable(state.roomCode) { mutableStateOf(false) } // [59v46] 房主改密入口\n    var passwordDraft by rememberSaveable(state.roomCode) { mutableStateOf(\"\") } // [59v46]\n")
    u52 = rep52(u52, "大厅撤邀请与密码卡",
        "        OutlinedButton( // [59v43] 邀请链接：谁/什么时候/房码/密码，走系统分享\n            onClick = { WatchRoomManager.shareInvite(context) },\n            modifier = Modifier.fillMaxWidth().height(44.dp),\n        ) { Text(\"邀请朋友一起看\") }\n        if (state.isOwner) { // [59v46] 房主改密码/撤销入口，ack 后旧邀请凭证失效\n            Spacer(Modifier.height(10.dp))\n            Card(\n                colors = CardDefaults.cardColors(\n                    containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f),\n                ),\n                shape = RoundedCornerShape(16.dp),\n                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),\n                modifier = Modifier.fillMaxWidth(),\n            ) {\n                Column(Modifier.padding(horizontal = 16.dp, vertical = 10.dp)) {\n                    Row(verticalAlignment = Alignment.CenterVertically) {\n                        Column(Modifier.weight(1f)) {\n                            Text(\"房间密码\", style = MaterialTheme.typography.titleMedium)\n                            Text(\n                                if (state.hasPassword) \"已设密码，改密后旧邀请凭证失效\" else \"未设密码\",\n                                style = MaterialTheme.typography.bodySmall,\n                                color = MaterialTheme.colorScheme.onSurfaceVariant,\n                            )\n                        }\n                        TextButton(onClick = { editingPassword = !editingPassword }) { Text(if (editingPassword) \"取消\" else \"改密码\") }\n                    }\n                    if (editingPassword) {\n                        Spacer(Modifier.height(8.dp))\n                        OutlinedTextField(\n                            value = passwordDraft,\n                            onValueChange = { passwordDraft = it.take(64) },\n                            label = { Text(\"新密码（至少 4 位）\") },\n                            singleLine = true,\n                            visualTransformation = PasswordVisualTransformation(),\n                            modifier = Modifier.fillMaxWidth(),\n                        )\n                        Spacer(Modifier.height(8.dp))\n                        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {\n                            Button(\n                                onClick = { WatchRoomManager.setRoomPassword(passwordDraft); passwordDraft = \"\"; editingPassword = false },\n                                enabled = passwordDraft.length >= 4,\n                                modifier = Modifier.weight(1f).height(44.dp),\n                            ) { Text(\"保存新密码\") }\n                            OutlinedButton(\n                                onClick = { WatchRoomManager.setRoomPassword(\"\"); passwordDraft = \"\"; editingPassword = false },\n                                modifier = Modifier.weight(1f).height(44.dp),\n                            ) { Text(\"撤销密码\") }\n                        }\n                    }\n                }\n            }\n        }\n",
        "\n")
    u52 = rep52(u52, "半屏成员条单行昵称+房主标签",
        "                        state.members.forEach { member ->\n                            Column(\n                                modifier = Modifier.width(56.dp)\n                                    .clickable { selectedMember = member }, // [59v43] 点头像开底部小卡片\n                                horizontalAlignment = Alignment.CenterHorizontally,\n                            ) {\n                                WatchAvatar(member = member, size = 42.dp, showHostLabel = true)\n                                Spacer(Modifier.height(5.dp))\n                                Text(\n                                    text = member.nickname +\n                                        if (member.memberId == state.selfId) \"（我）\" else \"\",\n                                    style = MaterialTheme.typography.labelMedium,\n                                    color = MaterialTheme.colorScheme.onSurface,\n                                    maxLines = 1,\n                                    overflow = TextOverflow.Ellipsis,\n                                )\n                                Text(\n                                    text = when {\n                                        member.isOwner -> \"房主\"\n                                        member.online -> \"在线\"\n                                        else -> \"离线\"\n                                    },\n                                    style = MaterialTheme.typography.labelSmall,\n                                    color = if (member.online) {\n                                        MaterialTheme.colorScheme.primary\n                                    } else {\n                                        MaterialTheme.colorScheme.onSurfaceVariant\n                                    },\n                                    maxLines = 1,\n                                )\n",
        "                        state.members.forEach { member ->\n                            Column(\n                                modifier = Modifier.width(56.dp)\n                                    .combinedClickable(\n                                        onClick = { selectedMember = member }, // [59v43] 点头像开底部小卡片\n                                        onLongClick = { actionMember = member }, // [59v52] 长按头像开操作卡\n                                    ),\n                                horizontalAlignment = Alignment.CenterHorizontally,\n                            ) {\n                                WatchAvatar(member = member, size = 42.dp, showHostLabel = true)\n                                Spacer(Modifier.height(5.dp))\n                                Row( // [59v52] 昵称单行省略，房主标签跟在昵称后面不换行；离线仍由头像变淡表示\n                                    modifier = Modifier.fillMaxWidth(),\n                                    horizontalArrangement = Arrangement.Center,\n                                    verticalAlignment = Alignment.CenterVertically,\n                                ) {\n                                    Text(\n                                        text = member.nickname +\n                                            if (member.memberId == state.selfId) \"（我）\" else \"\",\n                                        style = MaterialTheme.typography.labelMedium,\n                                        color = MaterialTheme.colorScheme.onSurface,\n                                        maxLines = 1,\n                                        overflow = TextOverflow.Ellipsis,\n                                        modifier = Modifier.weight(1f, fill = false),\n                                    )\n                                    if (member.isOwner) {\n                                        Text(\n                                            text = \"房主\",\n                                            style = MaterialTheme.typography.labelSmall,\n                                            color = MaterialTheme.colorScheme.primary,\n                                            maxLines = 1,\n                                            softWrap = false,\n                                            modifier = Modifier.padding(start = 2.dp),\n                                        )\n                                    }\n                                }\n")
    u52 = rep52(u52, "半屏操作卡状态",
        "    var selectedMember by remember { mutableStateOf<WatchMember?>(null) } // [59v43] 半屏点头像开底部小卡片\n",
        "    var selectedMember by remember { mutableStateOf<WatchMember?>(null) } // [59v43] 半屏点头像开底部小卡片\n    var actionMember by remember { mutableStateOf<WatchMember?>(null) } // [59v52] 长按头像操作卡目标\n")
    u52 = rep52(u52, "半屏操作卡渲染",
        "                        TextButton(onClick = { selectedMember = null }) { Text(\"关闭\") }\n                    }\n                }\n            }\n            Spacer(Modifier.height(12.dp))\n        }\n        Card(\n",
        "                        TextButton(onClick = { selectedMember = null }) { Text(\"关闭\") }\n                    }\n                }\n            }\n            Spacer(Modifier.height(12.dp))\n        }\n        actionMember?.let { member -> // [59v52] 长按头像操作卡\n            WatchMemberActionCard(\n                state = state,\n                member = member,\n                onDismiss = { actionMember = null },\n                onSchedule = { scheduleTarget = it },\n            )\n        }\n        Card(\n")
    u52 = rep52(u52, "全屏操作卡状态",
        "    var scheduleTarget by remember { mutableStateOf<WatchMember?>(null) } // [59v43]\n    val context = LocalContext.current // [59v43]\n    var chatCollapsed by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n",
        "    var scheduleTarget by remember { mutableStateOf<WatchMember?>(null) } // [59v43]\n    var longPressMember by remember { mutableStateOf<WatchMember?>(null) } // [59v52] 全屏长按头像操作卡目标\n    val context = LocalContext.current // [59v43]\n    var chatCollapsed by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n")
    u52 = rep52(u52, "全屏操作卡渲染",
        "    BoxWithConstraints(modifier = modifier.imePadding()) {\n        scheduleTarget?.let { WatchScheduleSheet(member = it, onDismiss = { scheduleTarget = null }) } // [59v43]\n",
        "    BoxWithConstraints(modifier = modifier.imePadding()) {\n        scheduleTarget?.let { WatchScheduleSheet(member = it, onDismiss = { scheduleTarget = null }) } // [59v43]\n        longPressMember?.let { member -> // [59v52] 全屏长按头像操作卡\n            WatchMemberActionCard(\n                state = state,\n                member = member,\n                onDismiss = { longPressMember = null },\n                onSchedule = { scheduleTarget = it },\n            )\n        }\n")
    u52 = rep52(u52, "全屏成员行点按+长按",
        "                        Row(\n                            verticalAlignment = Alignment.CenterVertically,\n                            modifier = Modifier\n                                .clickable(enabled = !controlsVisible) { showMembers = true },\n                        ) {\n",
        "                        Row(\n                            verticalAlignment = Alignment.CenterVertically,\n                            modifier = Modifier\n                                .combinedClickable(\n                                    enabled = !controlsVisible,\n                                    onClick = { showMembers = true },\n                                    onLongClick = { longPressMember = member }, // [59v52] 长按头像开操作卡，点按开成员列表不变\n                                ),\n                        ) {\n")
    u52 = rep52(u52, "收起后房主头像点按+长按",
        "                Box(\n                    modifier = Modifier\n                        .alpha(sidesAlpha)\n                        .align(Alignment.BottomEnd)\n                        .padding(end = 14.dp, bottom = 48.dp)\n                        .clickable(enabled = !controlsVisible) { membersCollapsed = false },\n                ) {\n",
        "                Box(\n                    modifier = Modifier\n                        .alpha(sidesAlpha)\n                        .align(Alignment.BottomEnd)\n                        .padding(end = 14.dp, bottom = 48.dp)\n                        .combinedClickable(\n                            enabled = !controlsVisible,\n                            onClick = { membersCollapsed = false },\n                            onLongClick = { longPressMember = host }, // [59v52] 长按房主头像开操作卡\n                        ),\n                ) {\n")
    u52 = rep52(u52, "成员行头像长按",
        "    overlay: Boolean = false, // [59v45] 全屏黑卡白字分支\n) {\n    Row(verticalAlignment = Alignment.CenterVertically) {\n        WatchAvatar(member = member, size = 38.dp)\n        Spacer(Modifier.width(10.dp))\n",
        "    overlay: Boolean = false, // [59v45] 全屏黑卡白字分支\n) {\n    var showActionCard by remember { mutableStateOf(false) } // [59v52] 长按头像操作卡\n    Row(verticalAlignment = Alignment.CenterVertically) {\n        Box(\n            modifier = Modifier.combinedClickable(\n                onClick = {},\n                onLongClick = { showActionCard = true }, // [59v52] 长按头像开操作卡\n            ),\n        ) {\n            WatchAvatar(member = member, size = 38.dp)\n        }\n        Spacer(Modifier.width(10.dp))\n")
    u52 = rep52(u52, "成员行操作卡渲染",
        "            if (state.isOwner && member.online && member.memberId != state.selfId) {\n                TextButton(\n                    onClick = { WatchRoomManager.transferOwner(member.memberId) },\n                    enabled = enabled, // [59v41]\n                ) {\n                    Text(\"转房主\", color = if (overlay) Color.White else Color.Unspecified) // [59v45]\n                }\n            }\n        }\n    }\n}\n",
        "            if (state.isOwner && member.online && member.memberId != state.selfId) {\n                TextButton(\n                    onClick = { WatchRoomManager.transferOwner(member.memberId) },\n                    enabled = enabled, // [59v41]\n                ) {\n                    Text(\"转房主\", color = if (overlay) Color.White else Color.Unspecified) // [59v45]\n                }\n            }\n        }\n        if (showActionCard) { // [59v52] 长按头像操作卡，只放已有动作\n            WatchMemberActionCard(state = state, member = member, onDismiss = { showActionCard = false }, onSchedule = onSchedule)\n        }\n    }\n}\n")
    u52 = rep52(u52, "操作卡 composable",
        "@Composable\nprivate fun WatchMemberRow(\n",
        "// [59v52] 长按头像操作卡：只放已有动作（拍一拍/静音/勿扰/约看/转房主），不新发明；本人不带拍一拍（沿用原有定稿，静音/约看/转房主同样只对他人）\n@Composable\nprivate fun WatchMemberActionCard(\n    state: WatchRoomState,\n    member: WatchMember,\n    onDismiss: () -> Unit,\n    onSchedule: ((WatchMember) -> Unit)? = null,\n) {\n    val context = LocalContext.current\n    val isSelf = member.memberId == state.selfId\n    AlertDialog(\n        onDismissRequest = onDismiss,\n        title = {\n            Text(\n                text = member.nickname +\n                    if (isSelf) \"（我）\" else \"\" +\n                    if (member.isOwner) \" · 房主\" else \"\",\n                maxLines = 1,\n                overflow = TextOverflow.Ellipsis,\n            )\n        },\n        text = {\n            Column {\n                if (!isSelf) {\n                    TextButton(\n                        onClick = { WatchRoomManager.sendNudge(member.memberId); onDismiss() },\n                        modifier = Modifier.fillMaxWidth(),\n                    ) { Text(\"拍一拍\") }\n                    TextButton(\n                        onClick = { WatchRoomManager.toggleMuteMember(member.memberId); onDismiss() },\n                        modifier = Modifier.fillMaxWidth(),\n                    ) { Text(if (WatchRoomManager.isMemberMuted(member.memberId)) \"已静音\" else \"静音\") }\n                }\n                TextButton(\n                    onClick = { WatchRoomManager.setDnd(context, !state.dndEnabled); onDismiss() },\n                    modifier = Modifier.fillMaxWidth(),\n                ) { Text(if (state.dndEnabled) \"勿扰开\" else \"勿扰\") }\n                if (!isSelf && onSchedule != null) {\n                    TextButton(\n                        onClick = { onSchedule(member); onDismiss() },\n                        modifier = Modifier.fillMaxWidth(),\n                    ) { Text(\"约看\") }\n                }\n                if (state.isOwner && member.online && !isSelf) {\n                    TextButton(\n                        onClick = { WatchRoomManager.transferOwner(member.memberId); onDismiss() },\n                        modifier = Modifier.fillMaxWidth(),\n                    ) { Text(\"转房主\") }\n                }\n            }\n        },\n        confirmButton = {\n            TextButton(onClick = onDismiss) { Text(\"关闭\") }\n        },\n    )\n}\n\n@Composable\nprivate fun WatchMemberRow(\n")
    save52(p52, u52, ["[59v52]", "import androidx.compose.foundation.combinedClickable", "WatchMemberActionCard", "actionMember", "longPressMember", "editingPassword"], ["邀请朋友一起看", "保存新密码"])
    print("[59v52] patched ui " + UI)
print("[59v52] ui OK")
print("[59v52] OK")
PYEOF52


python3 - <<'PYEOF53'
import pathlib, sys
def die53(m):
    print("[59v53] ERROR " + m, file=sys.stderr); sys.exit(1)
def load53(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die53("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep53(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die53(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save53(path, text, required, absent):
    for token in required:
        if token not in text:
            die53("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die53("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p53, m53 = load53(MGR)
q53, u53 = load53(UI)
if "[59v53]" in m53 or "[59v53]" in u53:
    for tok53 in ["不再带 dnd", "dnd = false, // [59v53]", "不再加“· 勿扰”"]:
        if tok53 not in m53 and tok53 not in u53:
            die53("已有 [59v53] 但缺 " + tok53)
    print("[59v53] 已应用，跳过 " + MGR + " / " + UI)
else:
    m53 = rep53(m53, "dnd字段注释",
        "    val dnd: Boolean = false, // [59v43] 勿扰，经 member.status 广播\n",
        "    val dnd: Boolean = false, // [59v53] 勿扰只自己可见：保留字段恒 false，不再广播/解析对方勿扰\n")
    m53 = rep53(m53, "不再发dnd",
        "            .put(\"dnd\", selfDnd) // [59v43] 勿扰经 member.status 广播\n",
        "            // [59v53] 勿扰只自己可见：member.status 不再带 dnd，不对外广播\n")
    m53 = rep53(m53, "不再解析dnd",
        "            dnd = status?.optBoolean(\"dnd\", false) ?: false, // [59v43]\n",
        "            dnd = false, // [59v53] 勿扰只自己可见：不再解析对方 member.status 里的 dnd，旧版发来的也忽略\n")
    u53 = rep53(u53, "成员状态文案去勿扰后缀",
        "    val dndSuffix = if (member.dnd) \" · 勿扰\" else \"\" // [59v43] 勿扰状态经 member.status 广播\n",
        "    // [59v53] 勿扰只自己可见：成员状态文案不再加“· 勿扰”，对方勿扰只有他自己能看到\n")
    u53 = rep53(u53, "房主行去后缀",
        "            else -> \"房主 · 已暂停\"\n        }) + dndSuffix\n",
        "            else -> \"房主 · 已暂停\"\n        })\n")
    u53 = rep53(u53, "离线行去后缀",
        "    if (!member.online) return \"offline · 已离线\" + dndSuffix\n",
        "    if (!member.online) return \"offline · 已离线\"\n")
    u53 = rep53(u53, "普通行去后缀",
        "        else -> \"online · 等待同步\"\n    }) + dndSuffix\n",
        "        else -> \"online · 等待同步\"\n    })\n")
    save53(p53, m53, ["[59v53]", "不再带 dnd", "dnd = false, // [59v53]"], [".put(\"dnd\", selfDnd)", "optBoolean(\"dnd\""])
    save53(q53, u53, ["[59v53]", "不再加“· 勿扰”"], ["dndSuffix", "member.dnd"])
    print("[59v53] patched manager " + MGR)
    print("[59v53] patched ui " + UI)
print("[59v53] manager OK")
print("[59v53] ui OK")
print("[59v53] OK")
PYEOF53


python3 - <<'PYEOF54'
import pathlib, sys
def die54(m):
    print("[59v54] ERROR " + m, file=sys.stderr); sys.exit(1)
def load54(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die54("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep54(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die54(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save54(path, text, required, absent):
    for token in required:
        if token not in text:
            die54("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die54("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
q54, u54 = load54(UI)
if "[59v54]" in u54:
    for tok54 in ["大厅右上角勿扰已撤", "房间卡头部勿扰已撤"]:
        if tok54 not in u54:
            die54("已有 [59v54] 但缺 " + tok54)
    print("[59v54] 已应用，跳过 " + UI)
else:
    u54 = rep54(u54, "大厅顶栏去勿扰",
        "        actions = {\n            TextButton(onClick = { WatchRoomManager.setDnd(context, !state.dndEnabled) }) { // [59v43] 大厅面板头部月亮\n                Text(if (state.dndEnabled) \"勿扰开\" else \"勿扰\")\n            }\n            if (state.connecting) {\n",
        "        actions = {\n            // [59v54] 大厅右上角勿扰已撤（用户定稿）：入口只留长按头像操作卡，勿扰逻辑不动\n            if (state.connecting) {\n")
    u54 = rep54(u54, "房间卡头部去勿扰",
        "                    TextButton(onClick = { WatchRoomManager.setDnd(context, !state.dndEnabled) }) { // [59v43] 面板头部月亮\n                        Text(if (state.dndEnabled) \"勿扰开\" else \"勿扰\")\n                    }\n                    if (onClose != null) {\n",
        "                    // [59v54] 房间卡头部勿扰已撤（用户定稿）：入口只留长按头像操作卡，勿扰逻辑不动\n                    if (onClose != null) {\n")
    u54 = rep54(u54, "房间卡删闲置context",
        "    var showMembers by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n    val context = LocalContext.current // [59v43]\n    var scheduleTarget by remember { mutableStateOf<WatchMember?>(null) } // [59v43]\n",
        "    var showMembers by rememberSaveable(state.roomCode) { mutableStateOf(false) }\n    var scheduleTarget by remember { mutableStateOf<WatchMember?>(null) } // [59v43]\n")
    save54(q54, u54, ["[59v54]", "大厅右上角勿扰已撤", "房间卡头部勿扰已撤"], ["[59v43] 大厅面板头部月亮", "[59v43] 面板头部月亮"])
    print("[59v54] patched ui " + UI)
print("[59v54] ui OK")
print("[59v54] OK")
PYEOF54


python3 - <<'PYEOF55'
import pathlib, sys
def die55(m):
    print("[59v55] ERROR " + m, file=sys.stderr); sys.exit(1)
def load55(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die55("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep55(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die55(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save55(path, text, required, absent):
    for token in required:
        if token not in text:
            die55("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die55("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
q55, m55 = load55(MGR)
if "[59v55]" in m55:
    for tok55 in ["接收方双震", "createWaveform", "vibrateForNudgeSent", "pendingNudgeVibrate", "nudgeVibrator"]:
        if tok55 not in m55:
            die55("已有 [59v55] 但缺 " + tok55)
    print("[59v55] 已应用，跳过 " + MGR)
else:
    m55 = rep55(m55, "接收方双震+发送方轻点+取震动器",
        "    private fun vibrateForNudge(context: Context) { // [59v43] 短震：API29+ EFFECT_TICK，以下 35ms 兜底\n        if (_state.value.dndEnabled) return\n        runCatching {\n            val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {\n                val manager = context.applicationContext.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager\n                manager?.defaultVibrator\n            } else {\n                @Suppress(\"DEPRECATION\")\n                context.applicationContext.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator\n            } ?: return\n            if (!vibrator.hasVibrator()) return\n            if (Build.VERSION.SDK_INT >= 29) {\n                vibrator.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK))\n            } else {\n                @Suppress(\"DEPRECATION\")\n                vibrator.vibrate(35L)\n            }\n        }\n    }\n",
        "    private fun vibrateForNudge(context: Context) { // [59v43][59v55] 接收方双震：两段 150ms 满幅、中间停 80ms；旧 EFFECT_TICK 太轻用户感觉不到\n        if (_state.value.dndEnabled) return\n        val vibrator = nudgeVibrator(context) ?: return\n        runCatching {\n            if (Build.VERSION.SDK_INT >= 26) {\n                vibrator.vibrate(VibrationEffect.createWaveform(longArrayOf(0L, 150L, 80L, 150L), intArrayOf(0, 255, 0, 255), -1))\n            } else {\n                @Suppress(\"DEPRECATION\")\n                vibrator.vibrate(longArrayOf(0L, 150L, 80L, 150L), -1)\n            }\n        }\n    }\n\n    private fun vibrateForNudgeSent(context: Context) { // [59v55] 发送方 ack 后轻点一下确认已送达；自己的勿扰不拦自己发\n        val vibrator = nudgeVibrator(context) ?: return\n        runCatching {\n            if (Build.VERSION.SDK_INT >= 29) {\n                vibrator.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK))\n            } else {\n                @Suppress(\"DEPRECATION\")\n                vibrator.vibrate(35L)\n            }\n        }\n    }\n\n    private fun nudgeVibrator(context: Context): Vibrator? { // [59v55] 取震动器：S+ 走 VibratorManager，以下走 VIBRATOR_SERVICE；无震动器返回 null\n        return runCatching {\n            val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {\n                val manager = context.applicationContext.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager\n                manager?.defaultVibrator\n            } else {\n                @Suppress(\"DEPRECATION\")\n                context.applicationContext.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator\n            }\n            if (vibrator?.hasVibrator() == true) vibrator else null\n        }.getOrNull()\n    }\n")
    m55 = rep55(m55, "发送方ack后轻点",
        "                if (pendingNudge != null && ackNudgeId.isNotEmpty()) {\n                    appendNudgeEcho(pendingNudge.first, pendingNudge.second, ackNudgeId)\n                }\n",
        "                if (pendingNudge != null && ackNudgeId.isNotEmpty()) {\n                    appendNudgeEcho(pendingNudge.first, pendingNudge.second, ackNudgeId)\n                    vibrateForNudgeSent(context) // [59v55] 发送方 ack 后轻点一下确认已送达\n                }\n")
    m55 = rep55(m55, "快照待领拍一拍记补震标志",
        "        for (pending in parseNudges(json.optJSONArray(\"pendingNudges\"))) { // [59v45] 离线待领拍一拍：勿扰/静音只记红点，不进聊天；否则按接收方文案进聊天列表\n            if (!isNudgeSuppressed(pending.fromMemberId)) {\n                appendNudgeChat(pending, pending.fromNickname + \" 拍了拍你\", countUnread = false)\n            }\n        }\n",
        "        var pendingNudgeVibrate = false // [59v55] 离线待领拍一拍进房补震：本快照里有未被压住的待领才震一次\n        for (pending in parseNudges(json.optJSONArray(\"pendingNudges\"))) { // [59v45] 离线待领拍一拍：勿扰/静音只记红点，不进聊天；否则按接收方文案进聊天列表\n            if (!isNudgeSuppressed(pending.fromMemberId)) {\n                appendNudgeChat(pending, pending.fromNickname + \" 拍了拍你\", countUnread = false)\n                pendingNudgeVibrate = true\n            }\n        }\n")
    m55 = rep55(m55, "快照待领拍一拍进房补震一次",
        "            scanSchedulesOnEntry(context) // [59v43] 进房也扫一次过期约定\n",
        "            scanSchedulesOnEntry(context) // [59v43] 进房也扫一次过期约定\n            if (pendingNudgeVibrate) vibrateForNudge(context) // [59v55] 离线待领拍一拍进房补震一次，勿扰/静音不震\n")
    save55(q55, m55, ["[59v55]", "createWaveform", "vibrateForNudgeSent", "pendingNudgeVibrate", "nudgeVibrator"], ["35ms 兜底"])
    print("[59v55] patched manager " + MGR)
print("[59v55] manager OK")
print("[59v55] OK")
PYEOF55


python3 - <<'PYEOF56'
import pathlib, sys
def die56(m):
    print("[59v56] ERROR " + m, file=sys.stderr); sys.exit(1)
def load56(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die56("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep56(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die56(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save56(path, text, required, absent):
    for token in required:
        if token not in text:
            die56("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die56("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p56, u56 = load56(UI)
if "[59v56]" in u56:
    for tok56 in ["showAppointmentDialog", "已约详情"]:
        if tok56 not in u56:
            die56("已有 [59v56] 但缺 " + tok56)
    for gone56 in ["入口页为已确认约定建约定房，房内 schedules 退出即空、不可作触发条件"]:
        if gone56 in u56:
            die56("已有 [59v56] 但仍有 " + gone56)
    print("[59v56] 已应用，跳过 " + UI)
else:
    u56 = rep56(u56, "已约弹窗状态",
        "    var appointmentBuild by rememberSaveable { mutableStateOf(false) } // [59v46] 为已确认约定建约定房\n",
        "    var appointmentBuild by rememberSaveable { mutableStateOf(false) } // [59v46] 为已确认约定建约定房\n    var showAppointmentDialog by rememberSaveable { mutableStateOf(false) } // [59v56] 已约详情弹窗\n")
    u56 = rep56(u56, "右上角已约入口",
        "        actions = {\n            if (state.connecting) {\n                CircularProgressIndicator(modifier = Modifier.size(22.dp), strokeWidth = 2.dp)\n            }\n        },\n",
        "        actions = {\n            WatchRoomManager.persistedAppointment()?.let { // [59v56] 右上角已约入口：点开弹窗看详情、为这次约定建房，不占页面主体\n                TextButton(onClick = { showAppointmentDialog = true }) {\n                    Text(if (appointmentBuild) \"已约·已选\" else \"已约\")\n                }\n            }\n            if (state.connecting) {\n                CircularProgressIndicator(modifier = Modifier.size(22.dp), strokeWidth = 2.dp)\n            }\n        },\n")
    u56 = rep56(u56, "入口已约卡片撤掉",
        "        WatchRoomManager.persistedAppointment()?.let { appointment -> // [59v46] 入口页为已确认约定建约定房，房内 schedules 退出即空、不可作触发条件\n            Spacer(Modifier.height(16.dp))\n            Card(\n                colors = CardDefaults.cardColors(\n                    containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f),\n                ),\n                shape = RoundedCornerShape(16.dp),\n                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),\n                modifier = Modifier.fillMaxWidth(),\n            ) {\n                Column(Modifier.padding(horizontal = 16.dp, vertical = 12.dp)) {\n                    Text(\n                        text = \"已约 \" + WatchRoomManager.appointmentOtherName(appointment) + \" · \" + WatchRoomManager.formatScheduleTime(appointment.scheduledAtMs),\n                        style = MaterialTheme.typography.titleMedium,\n                        color = MaterialTheme.colorScheme.onSurface,\n                    )\n                    Spacer(Modifier.height(4.dp))\n                    Text(\n                        text = \"约定房强制私密、只容两人，只放被约人进房（有密码时还需密码）。\",\n                        style = MaterialTheme.typography.bodySmall,\n                        color = MaterialTheme.colorScheme.onSurfaceVariant,\n                    )\n                    Spacer(Modifier.height(8.dp))\n                    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {\n                        Button(\n                            onClick = { appointmentBuild = true; mode = 0 },\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text(if (appointmentBuild) \"已选约定建房\" else \"为这次约定建房\") }\n                        if (appointmentBuild) {\n                            OutlinedButton(\n                                onClick = { appointmentBuild = false },\n                                modifier = Modifier.weight(1f).height(44.dp),\n                            ) { Text(\"取消\") }\n                        }\n                    }\n                }\n            }\n        }\n        if (initialPlayback != null) {\n",
        "        if (initialPlayback != null) {\n")
    u56 = rep56(u56, "已约详情弹窗",
        "    }\n    }\n    }\n}\n@Composable\nprivate fun WatchRoomLobby(\n",
        "    }\n    }\n    }\n    if (showAppointmentDialog) { // [59v56] 已约详情弹窗：右上角入口点开，主体不留卡片\n        WatchRoomManager.persistedAppointment()?.let { appointment ->\n            AlertDialog(\n                onDismissRequest = { showAppointmentDialog = false },\n                title = { Text(\"已约详情\") },\n                text = {\n                    Column {\n                        Text(\n                            text = \"已约 \" + WatchRoomManager.appointmentOtherName(appointment) + \" · \" + WatchRoomManager.formatScheduleTime(appointment.scheduledAtMs),\n                            style = MaterialTheme.typography.titleMedium,\n                            fontWeight = FontWeight.SemiBold,\n                            color = MaterialTheme.colorScheme.onSurface,\n                        )\n                        Spacer(Modifier.height(4.dp))\n                        Text(\n                            text = appointment.title.ifEmpty { \"当前剧\" } + \" · 第\" + (appointment.episodeIndex + 1) + \"集\",\n                            style = MaterialTheme.typography.bodyMedium,\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n                        Spacer(Modifier.height(4.dp))\n                        Text(\n                            text = \"约定房强制私密、只容两人，只放被约人进房（有密码时还需密码）。\",\n                            style = MaterialTheme.typography.bodySmall,\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n                    }\n                },\n                confirmButton = {\n                    Button(\n                        onClick = {\n                            if (!appointmentBuild) {\n                                appointmentBuild = true\n                                mode = 0\n                            }\n                            showAppointmentDialog = false\n                        },\n                    ) { Text(if (appointmentBuild) \"已选约定建房\" else \"为这次约定建房\") }\n                },\n                dismissButton = {\n                    Row {\n                        if (appointmentBuild) {\n                            TextButton(\n                                onClick = {\n                                    appointmentBuild = false\n                                    showAppointmentDialog = false\n                                },\n                            ) { Text(\"取消选择\") }\n                        }\n                        TextButton(onClick = { showAppointmentDialog = false }) { Text(\"关闭\") }\n                    }\n                },\n            )\n        }\n    }\n}\n@Composable\nprivate fun WatchRoomLobby(\n")
    save56(p56, u56, ["[59v56]", "showAppointmentDialog", "已约详情"], ["入口页为已确认约定建约定房，房内 schedules 退出即空、不可作触发条件"])
    print("[59v56] patched ui " + UI)
print("[59v56] ui OK")
print("[59v56] OK")
PYEOF56


python3 - <<'PYEOF57'
import pathlib, sys
def die57(m):
    print("[59v57] ERROR " + m, file=sys.stderr); sys.exit(1)
def load57(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die57("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep57(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die57(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save57(path, text, required, absent):
    for token in required:
        if token not in text:
            die57("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die57("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p57, m57 = load57(MGR)
q57, u57 = load57(UI)
if "[59v57]" in m57 or "[59v57]" in u57:
    for tok57 in ["pendingEnterScheduleId", "scheduleById", "房主还没进房", "到约定时间会弹提示", "showScheduleDialog"]:
        if tok57 not in m57 and tok57 not in u57:
            die57("已有 [59v57] 但缺 " + tok57)
    for gone57 in ["为这次约定建房", "appointmentBuild", "已选约定建房", "取消选择", "已约·已选"]:
        if gone57 in u57:
            die57("已有 [59v57] 但仍有 " + gone57)
    print("[59v57] 已应用，跳过 " + MGR + " + " + UI)
else:
    m57 = rep57(m57, "待进房标记",
        "    @Volatile private var ownerPublishArmed = false\n",
        "    @Volatile private var ownerPublishArmed = false\n    @Volatile private var pendingEnterScheduleId: String? = null // [59v57] 到时间进房建房后自动进播放用，建房成功消费一次\n")
    m57 = rep57(m57, "按彩蛋取约定",
        "    fun scheduleOtherName(schedule: WatchSchedule): String { // [59v43] 约定对方昵称\n",
        "    fun scheduleById(scheduleId: String): WatchSchedule? { // [59v57] 按彩蛋取约定：未进房时房内 schedules 为空，activeScheduleForSelf 取不到\n        return _state.value.schedules.firstOrNull { it.id == scheduleId }\n            ?: _state.value.appointmentSchedule?.takeIf { it.id == scheduleId }\n    }\n\n    fun scheduleOtherName(schedule: WatchSchedule): String { // [59v43] 约定对方昵称\n")
    m57 = rep57(m57, "到时间进房入口",
        "    fun enterPlaybackForSchedule(context: Context, schedule: WatchSchedule) { // [59v43] 约定房进播放才起播，从最后停播位置开始\n        val appContext = context.applicationContext\n        val lastPos = prefs(appContext).getLong(KEY_LAST_POS + schedule.vodId.hashCode(), 0L)\n        if (lastPos > 0L) scheduledResumePositionMs = lastPos\n        if (_state.value.isOwner) {\n            val player = PlaybackService.peek()?.player()\n            if (player != null && lastPos > 0L) runCatching { player.seekTo(lastPos) }\n        }\n        enterPlayback()\n    }\n",
        "    fun enterPlaybackForSchedule(context: Context, schedule: WatchSchedule) { // [59v57] 到时间进房入口：已在房内直接进播放；未进房时发起人当场建约定房，被约人等房主分享房码\n        val appContext = context.applicationContext\n        val lastPos = prefs(appContext).getLong(KEY_LAST_POS + schedule.vodId.hashCode(), 0L)\n        if (lastPos > 0L) scheduledResumePositionMs = lastPos\n        if (_state.value.inRoom) {\n            if (_state.value.isOwner) {\n                val player = PlaybackService.peek()?.player()\n                if (player != null && lastPos > 0L) runCatching { player.seekTo(lastPos) }\n            }\n            enterPlayback()\n            return\n        }\n        if (_state.value.connecting) return // [59v57] 建房/加入进行中不重复建房\n        if (schedule.proposerId != _state.value.selfId) { // [59v57] 被约人没有房码，进不了不存在的房，不建重复房\n            setError(\"房主还没进房，等房主进房后把房间码发给你\")\n            return\n        }\n        val nickname = _state.value.nickname.trim()\n        if (nickname.isEmpty()) { // [59v57] 未填昵称建不了房\n            setError(\"请先在入口页填写昵称\")\n            return\n        }\n        val initial = localPlaybackInput()?.takeIf { it.vodId == schedule.vodId }?.copy( // [59v57] 本机正在看同一部才带上当前集与位置起播，否则空房进大厅去选剧\n            episodeIndex = schedule.episodeIndex,\n            episodeName = \"第\" + (schedule.episodeIndex + 1) + \"集\",\n            positionMs = lastPos,\n            playing = true,\n        )\n        pendingEnterScheduleId = schedule.id\n        createRoom(\n            context = context,\n            nickname = nickname,\n            password = \"\",\n            initialPlayback = initial,\n            isPublic = false,\n            showTitle = false,\n            description = \"\",\n            appointment = true,\n            appointmentTargetNickname = appointmentOtherName(schedule),\n        )\n    }\n")
    m57 = rep57(m57, "建房成功自动进播放",
        "                json.optJSONObject(\"snapshot\")?.let { applySnapshot(it) }\n                connect(appContext, code, joinPayload(resume = true)) // [59v41]\n",
        "                json.optJSONObject(\"snapshot\")?.let { applySnapshot(it) }\n                if (pendingEnterScheduleId != null) { // [59v57] 到时间进房建房成功：有播放就直接进播放起播，无播放留大厅去选剧\n                    pendingEnterScheduleId = null\n                    if (_state.value.playback != null) enterPlayback()\n                }\n                connect(appContext, code, joinPayload(resume = true)) // [59v41]\n")
    m57 = rep57(m57, "建房失败清待进房",
        "            }.onFailure { error ->\n                if (generation != createJoinGeneration) return@onFailure // [59v41]\n",
        "            }.onFailure { error ->\n                pendingEnterScheduleId = null // [59v57] 建房失败不留待进房\n                if (generation != createJoinGeneration) return@onFailure // [59v41]\n")
    u57 = rep57(u57, "删约定建房开关变量",
        "    var appointmentBuild by rememberSaveable { mutableStateOf(false) } // [59v46] 为已确认约定建约定房\n    var showAppointmentDialog by rememberSaveable { mutableStateOf(false) } // [59v56] 已约详情弹窗\n",
        "    var showAppointmentDialog by rememberSaveable { mutableStateOf(false) } // [59v56] 已约详情弹窗\n")
    u57 = rep57(u57, "右上角已约入口去已选态",
        "            WatchRoomManager.persistedAppointment()?.let { // [59v56] 右上角已约入口：点开弹窗看详情、为这次约定建房，不占页面主体\n                TextButton(onClick = { showAppointmentDialog = true }) {\n                    Text(if (appointmentBuild) \"已约·已选\" else \"已约\")\n                }\n            }\n",
        "            WatchRoomManager.persistedAppointment()?.let { // [59v57] 右上角已约入口：点开弹窗看详情，到时间看提示进房，不占页面主体\n                TextButton(onClick = { showAppointmentDialog = true }) {\n                    Text(\"已约\")\n                }\n            }\n")
    u57 = rep57(u57, "公开开关恢复普通",
        "                Switch(checked = if (appointmentBuild) false else isPublic, onCheckedChange = { if (!appointmentBuild) isPublic = it }, enabled = !appointmentBuild) // [59v46] 约定建房强制私密\n",
        "                Switch(checked = isPublic, onCheckedChange = { isPublic = it })\n")
    u57 = rep57(u57, "入口建房不再走约定房",
        "                                appointment = appointmentBuild && WatchRoomManager.persistedAppointment() != null, // [59v46] 入口约定卡建房才是约定房，房内 schedules 退出即空、不可作触发条件\n                                appointmentTargetNickname = if (appointmentBuild) WatchRoomManager.persistedAppointment()?.let { WatchRoomManager.appointmentOtherName(it) }.orEmpty() else \"\", // [59v46] 约定对方昵称，服务端只放该昵称进房\n",
        "                                appointment = false, // [59v57] 入口页不再建约定房；到时间发起人点提示的进入播放才建约定房\n")
    u57 = rep57(u57, "已约弹窗取消建房按钮",
        "                        Text(\n                            text = \"约定房强制私密、只容两人，只放被约人进房（有密码时还需密码）。\",\n                            style = MaterialTheme.typography.bodySmall,\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n                    }\n                },\n                confirmButton = {\n                    Button(\n                        onClick = {\n                            if (!appointmentBuild) {\n                                appointmentBuild = true\n                                mode = 0\n                            }\n                            showAppointmentDialog = false\n                        },\n                    ) { Text(if (appointmentBuild) \"已选约定建房\" else \"为这次约定建房\") }\n                },\n                dismissButton = {\n                    Row {\n                        if (appointmentBuild) {\n                            TextButton(\n                                onClick = {\n                                    appointmentBuild = false\n                                    showAppointmentDialog = false\n                                },\n                            ) { Text(\"取消选择\") }\n                        }\n                        TextButton(onClick = { showAppointmentDialog = false }) { Text(\"关闭\") }\n                    }\n                },\n",
        "                        Text(\n                            text = \"到约定时间会弹提示，点“进入播放”进房一起看。\",\n                            style = MaterialTheme.typography.bodySmall,\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n                    }\n                },\n                dismissButton = {\n                    TextButton(onClick = { showAppointmentDialog = false }) { Text(\"关闭\") }\n                },\n")
    u57 = rep57(u57, "入口页也挂彩蛋",
        "            )\n        }\n    }\n}\n@Composable\nprivate fun WatchRoomLobby(\n",
        "            )\n        }\n    }\n    state.easterEgg?.let { egg -> WatchEasterEggDialog(egg = egg) } // [59v57] 入口页也挂彩蛋：未进房时到时间提示在这里弹，点进入播放进房\n}\n@Composable\nprivate fun WatchRoomLobby(\n")
    u57 = rep57(u57, "到时间提醒卡加进入播放",
        "                    TextButton(onClick = { WatchRoomManager.clearScheduleNotice() }) { Text(\"知道了\") }\n",
        "                    WatchRoomManager.activeScheduleForSelf()?.let { schedule -> // [59v57] 到时间提醒本身就是进房入口：点进入播放进房起播\n                        TextButton(onClick = { WatchRoomManager.enterPlaybackForSchedule(context, schedule) }) { Text(\"进入播放\") }\n                    }\n                    TextButton(onClick = { WatchRoomManager.clearScheduleNotice() }) { Text(\"知道了\") }\n")
    u57 = rep57(u57, "彩蛋按编号取约定",
        "                    onClick = {\n                        val schedule = WatchRoomManager.activeScheduleForSelf()\n                        WatchRoomManager.dismissEasterEgg(context) // [59v49] 真正看到并点关闭才记已弹\n                        if (schedule != null) WatchRoomManager.enterPlaybackForSchedule(context, schedule)\n                    },\n",
        "                    onClick = {\n                        val schedule = WatchRoomManager.scheduleById(egg.scheduleId) // [59v57] 按彩蛋取约定：未进房时房内 schedules 为空，activeScheduleForSelf 取不到\n                            ?: WatchRoomManager.activeScheduleForSelf()\n                            ?: WatchRoomManager.persistedAppointment()\n                        WatchRoomManager.dismissEasterEgg(context) // [59v49] 真正看到并点关闭才记已弹\n                        if (schedule != null) WatchRoomManager.enterPlaybackForSchedule(context, schedule)\n                    },\n")
    u57 = rep57(u57, "大厅已约弹窗状态",
        "    var confirmLeave by remember { mutableStateOf(false) }\n    var confirmDissolve by remember { mutableStateOf(false) }\n    // [59v52] 大厅改密卡已撤（用户不用），两行声明保留：v46 幂等守卫查 editingPassword，删了全链二跑会红；后端 setRoomPassword 不动\n",
        "    var confirmLeave by remember { mutableStateOf(false) }\n    var confirmDissolve by remember { mutableStateOf(false) }\n    var showScheduleDialog by remember { mutableStateOf(false) } // [59v57] 大厅已约弹窗：右上角点开，不占页面主体\n    // [59v52] 大厅改密卡已撤（用户不用），两行声明保留：v46 幂等守卫查 editingPassword，删了全链二跑会红；后端 setRoomPassword 不动\n")
    u57 = rep57(u57, "大厅右上角已约入口",
        "        actions = {\n            // [59v54] 大厅右上角勿扰已撤（用户定稿）：入口只留长按头像操作卡，勿扰逻辑不动\n            if (state.connecting) {\n                CircularProgressIndicator(modifier = Modifier.size(22.dp), strokeWidth = 2.dp)\n            }\n        },\n",
        "        actions = {\n            // [59v54] 大厅右上角勿扰已撤（用户定稿）：入口只留长按头像操作卡，勿扰逻辑不动\n            WatchRoomManager.activeScheduleForSelf()?.let { // [59v57] 大厅右上角已约入口：点开弹窗看已约详情，不占页面主体\n                TextButton(onClick = { showScheduleDialog = true }) {\n                    Text(\"已约\")\n                }\n            }\n            if (state.connecting) {\n                CircularProgressIndicator(modifier = Modifier.size(22.dp), strokeWidth = 2.dp)\n            }\n        },\n")
    u57 = rep57(u57, "大厅主体已约卡撤掉",
        "        WatchRoomManager.activeScheduleForSelf()?.let { schedule -> // [59v43] 约定卡置顶，点进入播放才起播\n            Spacer(Modifier.height(10.dp))\n            WatchScheduleCard(state = state, schedule = schedule)\n        }\n",
        "\n")
    u57 = rep57(u57, "大厅已约弹窗",
        "            dismissButton = {\n                TextButton(onClick = { confirmDissolve = false }) { Text(\"取消\") }\n            },\n        )\n    }\n    state.easterEgg?.let { egg -> WatchEasterEggDialog(egg = egg) } // [59v48] 约看彩蛋弹屏：确认/到时间各弹一次\n",
        "            dismissButton = {\n                TextButton(onClick = { confirmDissolve = false }) { Text(\"取消\") }\n            },\n        )\n    }\n    if (showScheduleDialog) { // [59v57] 大厅已约弹窗：右上角点开，主体不留卡片\n        WatchRoomManager.activeScheduleForSelf()?.let { schedule ->\n            AlertDialog(\n                onDismissRequest = { showScheduleDialog = false },\n                title = { Text(\"约看\") },\n                text = { WatchScheduleCard(state = state, schedule = schedule) },\n                confirmButton = {\n                    TextButton(onClick = { showScheduleDialog = false }) { Text(\"关闭\") }\n                },\n            )\n        }\n    }\n    state.easterEgg?.let { egg -> WatchEasterEggDialog(egg = egg) } // [59v48] 约看彩蛋弹屏：确认/到时间各弹一次\n")
    save57(p57, m57, ["[59v57]", "pendingEnterScheduleId", "scheduleById", "房主还没进房"], [])
    save57(q57, u57, ["[59v57]", "到约定时间会弹提示", "showScheduleDialog", "state.easterEgg?.let { egg -> WatchEasterEggDialog(egg = egg) } // [59v57]"], ["为这次约定建房", "appointmentBuild", "已选约定建房", "取消选择", "已约·已选", "约定卡置顶，点进入播放才起播"])
    print("[59v57] patched manager " + MGR)
    print("[59v57] patched ui " + UI)
print("[59v57] manager OK")
print("[59v57] ui OK")
print("[59v57] OK")
PYEOF57


python3 - <<'PYEOF58'
import pathlib, sys
def die58(m):
    print("[59v58] ERROR " + m, file=sys.stderr); sys.exit(1)
def load58(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die58("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep58(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die58(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save58(path, text, required, absent):
    for token in required:
        if token not in text:
            die58("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die58("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
q58, u58 = load58(UI)
if "[59v58]" in u58:
    for tok58 in ["verticalScroll(lobbyScrollState) // [59v58][59v62]", ".height(420.dp), // [59v58]", "内容多了可上下滑"]:
        if tok58 not in u58:
            die58("已有 [59v58] 但缺 " + tok58)
    for gone58 in ["聊天卡 weight 填满，不滚动"]:
        if gone58 in u58:
            die58("已有 [59v58] 但仍有 " + gone58)
    print("[59v58] 已应用，跳过 " + UI)
else:
    u58 = rep58(u58, "大厅外层可滚动",
        "    Column(\n        modifier = Modifier\n            .fillMaxSize()\n            .imePadding()\n            .padding(start = 16.dp, end = 16.dp, top = topPad + 4.dp, bottom = 10.dp), // [59v35] 上下收紧给聊天让高\n    ) {\n",
        "    Column(\n        modifier = Modifier\n            .fillMaxSize()\n            .verticalScroll(rememberScrollState()) // [59v58] 大厅内容多了滑不动：外层可上下滑，底部按钮滑到底可见\n            .imePadding()\n            .padding(start = 16.dp, end = 16.dp, top = topPad + 4.dp, bottom = 10.dp), // [59v35] 上下收紧给聊天让高\n    ) {\n")
    u58 = rep58(u58, "聊天卡固定高",
        "        WatchRoomPanel(\n            state = state,\n            modifier = Modifier\n                .fillMaxWidth()\n                .weight(1f),\n            onClose = null,\n            lobbyStyle = true, // [59v32] 大厅毛玻璃卡 + 胶囊输入框\n        )\n",
        "        WatchRoomPanel(\n            state = state,\n            modifier = Modifier\n                .fillMaxWidth()\n                .height(420.dp), // [59v58] 外层已滚动：聊天卡固定高，内层 LazyColumn 自己滑，weight 在滚动列里无界会量错\n            onClose = null,\n            lobbyStyle = true, // [59v32] 大厅毛玻璃卡 + 胶囊输入框\n        )\n")
    u58 = rep58(u58, "一页看完旧注释",
        "    // [59v32][59v33] 大厅光晕底调淡 + 统一顶栏/卡片规范，一页看完（聊天卡 weight 填满，不滚动）。\n",
        "    // [59v58] 大厅光晕底调淡 + 统一顶栏/卡片规范，内容多了可上下滑：外层 verticalScroll，聊天卡固定高、内层自己滑，底部按钮滑到底可见。\n")
    save58(q58, u58, ["[59v58]", "verticalScroll(rememberScrollState()) // [59v58]", ".height(420.dp), // [59v58]", "内容多了可上下滑"], ["聊天卡 weight 填满，不滚动"])
    print("[59v58] patched ui " + UI)
print("[59v58] ui OK")
print("[59v58] OK")
PYEOF58


python3 - <<'PYEOF59'
import pathlib, sys
def die59(m):
    print("[59v59] ERROR " + m, file=sys.stderr); sys.exit(1)
def load59(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die59("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep59(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die59(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save59(path, text, required, absent):
    for token in required:
        if token not in text:
            die59("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die59("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
q59, u59 = load59(UI)
if "[59v59]" in u59:
    for tok59 in ["WatchMemberActionRow", "Modifier.width(264.dp), // [59v59]", "Icons.Filled.Vibration", "Icons.Filled.VolumeOff", "Icons.Filled.NotificationsOff", "Icons.Filled.Event", "Icons.Filled.SwapHoriz", "import androidx.compose.ui.window.Dialog"]:
        if tok59 not in u59:
            die59("已有 [59v59] 但缺 " + tok59)
    for gone59 in ["confirmButton = {\n            TextButton(onClick = onDismiss) { Text(\"关闭\") }"]:
        if gone59 in u59:
            die59("已有 [59v59] 但仍有 " + gone59)
    print("[59v59] 已应用，跳过 " + UI)
else:
    u59 = rep59(u59, "图标 import",
        "import androidx.compose.material3.AlertDialog\n",
        "import androidx.compose.material.icons.Icons\nimport androidx.compose.material.icons.filled.Event\nimport androidx.compose.material.icons.filled.NotificationsOff\nimport androidx.compose.material.icons.filled.SwapHoriz\nimport androidx.compose.material.icons.filled.Vibration\nimport androidx.compose.material.icons.filled.VolumeOff\nimport androidx.compose.material3.AlertDialog\n")
    u59 = rep59(u59, "ImageVector import",
        "import androidx.compose.ui.graphics.SolidColor\n",
        "import androidx.compose.ui.graphics.SolidColor\nimport androidx.compose.ui.graphics.vector.ImageVector\n")
    u59 = rep59(u59, "Dialog import",
        "import androidx.compose.ui.text.withStyle\n",
        "import androidx.compose.ui.text.withStyle\nimport androidx.compose.ui.window.Dialog\n")
    u59 = rep59(u59, "操作卡收小",
        "// [59v52] 长按头像操作卡：只放已有动作（拍一拍/静音/勿扰/约看/转房主），不新发明；本人不带拍一拍（沿用原有定稿，静音/约看/转房主同样只对他人）\n@Composable\nprivate fun WatchMemberActionCard(\n    state: WatchRoomState,\n    member: WatchMember,\n    onDismiss: () -> Unit,\n    onSchedule: ((WatchMember) -> Unit)? = null,\n) {\n    val context = LocalContext.current\n    val isSelf = member.memberId == state.selfId\n    AlertDialog(\n        onDismissRequest = onDismiss,\n        title = {\n            Text(\n                text = member.nickname +\n                    if (isSelf) \"（我）\" else \"\" +\n                    if (member.isOwner) \" · 房主\" else \"\",\n                maxLines = 1,\n                overflow = TextOverflow.Ellipsis,\n            )\n        },\n        text = {\n            Column {\n                if (!isSelf) {\n                    TextButton(\n                        onClick = { WatchRoomManager.sendNudge(member.memberId); onDismiss() },\n                        modifier = Modifier.fillMaxWidth(),\n                    ) { Text(\"拍一拍\") }\n                    TextButton(\n                        onClick = { WatchRoomManager.toggleMuteMember(member.memberId); onDismiss() },\n                        modifier = Modifier.fillMaxWidth(),\n                    ) { Text(if (WatchRoomManager.isMemberMuted(member.memberId)) \"已静音\" else \"静音\") }\n                }\n                TextButton(\n                    onClick = { WatchRoomManager.setDnd(context, !state.dndEnabled); onDismiss() },\n                    modifier = Modifier.fillMaxWidth(),\n                ) { Text(if (state.dndEnabled) \"勿扰开\" else \"勿扰\") }\n                if (!isSelf && onSchedule != null) {\n                    TextButton(\n                        onClick = { onSchedule(member); onDismiss() },\n                        modifier = Modifier.fillMaxWidth(),\n                    ) { Text(\"约看\") }\n                }\n                if (state.isOwner && member.online && !isSelf) {\n                    TextButton(\n                        onClick = { WatchRoomManager.transferOwner(member.memberId); onDismiss() },\n                        modifier = Modifier.fillMaxWidth(),\n                    ) { Text(\"转房主\") }\n                }\n            }\n        },\n        confirmButton = {\n            TextButton(onClick = onDismiss) { Text(\"关闭\") }\n        },\n    )\n}\n",
        "// [59v52] 长按头像操作卡：只放已有动作（拍一拍/静音/勿扰/约看/转房主），不新发明；本人不带拍一拍（沿用原有定稿，静音/约看/转房主同样只对他人）\n// [59v59] 操作卡收小：旧 AlertDialog 默认宽（屏宽-48dp）、行文字 14sp 居中、关闭缩右下角，白卡占大半屏且字小；改 Dialog + 264dp 窄卡、圆角 16dp 与大厅列表卡一致、行高 48dp、图标+文字左对齐、关闭放底部通栏按钮；行与本人规则不变\n@Composable\nprivate fun WatchMemberActionRow( // [59v59] 操作卡行：图标+文字左对齐，整行可点\n    icon: ImageVector,\n    label: String,\n    onClick: () -> Unit,\n) {\n    Row(\n        modifier = Modifier\n            .fillMaxWidth()\n            .height(48.dp) // [59v59] 行高 48dp 不变\n            .clickable(onClick = onClick),\n        verticalAlignment = Alignment.CenterVertically,\n    ) {\n        Icon(\n            imageVector = icon,\n            contentDescription = null,\n            tint = MaterialTheme.colorScheme.onSurfaceVariant,\n            modifier = Modifier.size(20.dp),\n        )\n        Spacer(Modifier.width(12.dp))\n        Text(\n            text = label,\n            style = MaterialTheme.typography.bodyLarge, // [59v59] 行文字 16sp，与成员昵称同档\n            color = MaterialTheme.colorScheme.onSurface,\n            maxLines = 1,\n            overflow = TextOverflow.Ellipsis,\n        )\n    }\n}\n\n@Composable\nprivate fun WatchMemberActionCard(\n    state: WatchRoomState,\n    member: WatchMember,\n    onDismiss: () -> Unit,\n    onSchedule: ((WatchMember) -> Unit)? = null,\n) {\n    val context = LocalContext.current\n    val isSelf = member.memberId == state.selfId\n    Dialog(onDismissRequest = onDismiss) {\n        Surface(\n            shape = RoundedCornerShape(16.dp), // [59v59] 与大厅列表卡圆角一致，见 59v33 定稿\n            color = MaterialTheme.colorScheme.surfaceContainer,\n            modifier = Modifier.width(264.dp), // [59v59] 窄卡，不占半屏宽\n        ) {\n            Column(Modifier.padding(horizontal = 12.dp, vertical = 8.dp)) {\n                Text(\n                    text = member.nickname +\n                        if (isSelf) \"（我）\" else \"\" +\n                        if (member.isOwner) \" · 房主\" else \"\",\n                    style = MaterialTheme.typography.titleMedium, // [59v59] 标题 16sp SemiBold，不小于行文字\n                    fontWeight = FontWeight.SemiBold,\n                    color = MaterialTheme.colorScheme.onSurface,\n                    maxLines = 1,\n                    overflow = TextOverflow.Ellipsis,\n                    modifier = Modifier.padding(start = 4.dp, end = 4.dp, top = 8.dp, bottom = 4.dp),\n                )\n                if (!isSelf) {\n                    WatchMemberActionRow( // [59v59]\n                        icon = Icons.Filled.Vibration,\n                        label = \"拍一拍\",\n                        onClick = { WatchRoomManager.sendNudge(member.memberId); onDismiss() },\n                    )\n                    WatchMemberActionRow( // [59v59]\n                        icon = Icons.Filled.VolumeOff,\n                        label = if (WatchRoomManager.isMemberMuted(member.memberId)) \"已静音\" else \"静音\",\n                        onClick = { WatchRoomManager.toggleMuteMember(member.memberId); onDismiss() },\n                    )\n                }\n                WatchMemberActionRow( // [59v59]\n                    icon = Icons.Filled.NotificationsOff,\n                    label = if (state.dndEnabled) \"勿扰开\" else \"勿扰\",\n                    onClick = { WatchRoomManager.setDnd(context, !state.dndEnabled); onDismiss() },\n                )\n                if (!isSelf && onSchedule != null) {\n                    WatchMemberActionRow( // [59v59]\n                        icon = Icons.Filled.Event,\n                        label = \"约看\",\n                        onClick = { onSchedule(member); onDismiss() },\n                    )\n                }\n                if (state.isOwner && member.online && !isSelf) {\n                    WatchMemberActionRow( // [59v59]\n                        icon = Icons.Filled.SwapHoriz,\n                        label = \"转房主\",\n                        onClick = { WatchRoomManager.transferOwner(member.memberId); onDismiss() },\n                    )\n                }\n                Spacer(Modifier.height(8.dp))\n                Button(\n                    onClick = onDismiss,\n                    modifier = Modifier\n                        .fillMaxWidth()\n                        .height(48.dp), // [59v59] 关闭放底部通栏按钮，不缩右下角小字\n                ) { Text(\"关闭\") }\n            }\n        }\n    }\n}\n")
    save59(q59, u59, ["[59v59]", "WatchMemberActionRow", "Modifier.width(264.dp), // [59v59]", "Icons.Filled.Vibration", "Icons.Filled.VolumeOff", "Icons.Filled.NotificationsOff", "Icons.Filled.Event", "Icons.Filled.SwapHoriz", "import androidx.compose.ui.window.Dialog"], ["confirmButton = {\n            TextButton(onClick = onDismiss) { Text(\"关闭\") }"])
    print("[59v59] patched ui " + UI)
print("[59v59] ui OK")
print("[59v59] OK")
PYEOF59


python3 - <<'PYEOF60'
import pathlib, sys
def die60(m):
    print("[59v60] ERROR " + m, file=sys.stderr); sys.exit(1)
def load60(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die60("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep60(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die60(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save60(path, text, required, absent):
    for token in required:
        if token not in text:
            die60("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die60("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
q60, u60 = load60(UI)
if "[59v60]" in u60:
    for tok60 in ["if (member.memberId != state.selfId) selectedMember = member }, // [59v43][59v60]"]:
        if tok60 not in u60:
            die60("已有 [59v60] 但缺 " + tok60)
    for gone60 in ["onClick = { selectedMember = member }, // [59v43]"]:
        if gone60 in u60:
            die60("已有 [59v60] 但仍有 " + gone60)
    print("[59v60] 已应用，跳过 " + UI)
else:
    u60 = rep60(u60, "点自己头像不弹小卡片",
        "                                        onClick = { selectedMember = member }, // [59v43] 点头像开底部小卡片\n",
        "                                        onClick = { if (member.memberId != state.selfId) selectedMember = member }, // [59v43][59v60] 点自己头像不弹小卡片，他人点开照常\n")
    save60(q60, u60, ["[59v60]", "if (member.memberId != state.selfId) selectedMember = member }, // [59v43][59v60]"], ["onClick = { selectedMember = member }, // [59v43]"])
    print("[59v60] patched ui " + UI)
print("[59v60] ui OK")
print("[59v60] OK")
PYEOF60


python3 - <<'PYEOF61'
import pathlib, sys
def die61(m):
    print("[59v61] ERROR " + m, file=sys.stderr); sys.exit(1)
def load61(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die61("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep61(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die61(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save61(path, text, required, absent):
    for token in required:
        if token not in text:
            die61("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die61("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
q61, u61 = load61(UI)
if "[59v61]" in u61:
    for tok61 in ["TextButton(onClick = { showAppointmentDialog = false }) { Text(\"关闭\") } // [59v61]"]:
        if tok61 not in u61:
            die61("已有 [59v61] 但缺 " + tok61)
    if "dismissButton = {\n                    TextButton(onClick = { showAppointmentDialog = false })" in u61:
        die61("已有 [59v61] 但仍有旧 dismissButton 关闭")
    print("[59v61] 已应用，跳过 " + UI)
else:
    u61 = rep61(u61, "关闭放 confirmButton 槽",
        "                dismissButton = {\n                    TextButton(onClick = { showAppointmentDialog = false }) { Text(\"关闭\") }\n",
        "                confirmButton = {\n                    TextButton(onClick = { showAppointmentDialog = false }) { Text(\"关闭\") } // [59v61] 关闭放 confirmButton 槽（M3 AlertDialog confirmButton 必填、无默认值）\n")
    save61(q61, u61, ["[59v61]", "confirmButton = {", "TextButton(onClick = { showAppointmentDialog = false }) { Text(\"关闭\") } // [59v61]"], ["dismissButton = {\n                    TextButton(onClick = { showAppointmentDialog = false })"])
    print("[59v61] patched ui " + UI)
print("[59v61] ui OK")
print("[59v61] OK")
PYEOF61


python3 - <<'PYEOF62'
import pathlib, sys
def die62(m):
    print("[59v62] ERROR " + m, file=sys.stderr); sys.exit(1)
def load62(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die62("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep62(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die62(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save62(path, text, required, absent):
    for token in required:
        if token not in text:
            die62("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die62("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
q62, u62 = load62(UI)
if "[59v62]" in u62:
    for tok62 in ["val lobbyScrollState = rememberScrollState() // [59v62]", "LaunchedEffect(imeVisible) { // [59v62]", ".verticalScroll(lobbyScrollState) // [59v58][59v62]", "lobbyScrollState.scrollTo(lobbyScrollState.maxValue)"]:
        if tok62 not in u62:
            die62("已有 [59v62] 但缺 " + tok62)
    if ".verticalScroll(rememberScrollState()) // [59v58]" in u62:
        die62("已有 [59v62] 但外层仍用匿名滚位")
    print("[59v62] 已应用，跳过 " + UI)
else:
    u62 = rep62(u62, "大厅滚位提出去+键盘弹起滚到底",
        "    val imeVisible = WindowInsets.isImeVisible // [59v38] 键盘弹起隐藏底部按钮区，保输入框可见\n",
        "    val imeVisible = WindowInsets.isImeVisible // [59v38] 键盘弹起隐藏底部按钮区，保输入框可见\n    val lobbyScrollState = rememberScrollState() // [59v62] 大厅外层滚位提出去：键盘弹起时滚到底，胶囊输入贴键盘上方\n    LaunchedEffect(imeVisible) { // [59v62] v58 外层可滚后滚位停顶部、输入框被顶到键盘下看不见：键盘一弹就滚到底\n        if (!imeVisible) return@LaunchedEffect\n        // adjustResize 缩窗是异步的：等可滚范围落定（连续两次读数一致）再滚到底，防读到旧 maxValue 滚不到底\n        var lastMax = -1\n        var stable = 0\n        var tries = 0\n        while (tries < 20 && stable < 2) {\n            val curMax = lobbyScrollState.maxValue\n            if (curMax == lastMax) stable++ else stable = 0\n            lastMax = curMax\n            tries++\n            if (stable < 2) delay(50L)\n        }\n        lobbyScrollState.scrollTo(lobbyScrollState.maxValue)\n    }\n")
    u62 = rep62(u62, "外层滚动用命名 state",
        "            .verticalScroll(rememberScrollState()) // [59v58] 大厅内容多了滑不动：外层可上下滑，底部按钮滑到底可见\n",
        "            .verticalScroll(lobbyScrollState) // [59v58][59v62] 滚位提出去：键盘弹起 LaunchedEffect 滚到底，输入框不再被顶出屏\n")
    save62(q62, u62, ["[59v62]", "val lobbyScrollState = rememberScrollState() // [59v62]", "LaunchedEffect(imeVisible) { // [59v62]", ".verticalScroll(lobbyScrollState) // [59v58][59v62]", "lobbyScrollState.scrollTo(lobbyScrollState.maxValue)"], [".verticalScroll(rememberScrollState()) // [59v58]"])
    print("[59v62] patched ui " + UI)
print("[59v62] ui OK")
print("[59v62] OK")
PYEOF62


python3 - <<'PYEOF63'
import pathlib, sys
def die63(m):
    print("[59v63] ERROR " + m, file=sys.stderr); sys.exit(1)
def load63(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die63("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep63(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die63(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save63(path, text, required, absent):
    for token in required:
        if token not in text:
            die63("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die63("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p63, m63 = load63(MGR)
if "[59v63]" in m63:
    for tok63 in ["fun cancelAppointment(context: Context, scheduleId: String) { // [59v63]", "if (scheduleId == _state.value.appointmentSchedule?.id) clearAppointmentSchedule(appContext)"]:
        if tok63 not in m63:
            die63("已有 [59v63] 但缺 " + tok63)
    print("[59v63] 已应用，跳过 " + MGR)
else:
    m63 = rep63(m63, "爽约入口复用取消+清持久化+撤提醒",
        "    fun cancelSchedule(scheduleId: String) {\n        if (scheduleId.isEmpty()) return\n        send(JSONObject().put(\"type\", \"room.schedule_cancel\").put(\"scheduleId\", scheduleId))\n    }\n",
        "    fun cancelSchedule(scheduleId: String) {\n        if (scheduleId.isEmpty()) return\n        send(JSONObject().put(\"type\", \"room.schedule_cancel\").put(\"scheduleId\", scheduleId))\n    }\n\n    fun cancelAppointment(context: Context, scheduleId: String) { // [59v63] 已约弹窗爽约：复用 v43 cancelSchedule 发服务端 + v46 clearAppointmentSchedule 清本机持久化 + v43 cancelReminder 撤本地提醒；未进房时 socket 为空、send 本就是空操作，本地照样清、提醒照样撤\n        if (scheduleId.isEmpty()) return\n        cancelSchedule(scheduleId)\n        val appContext = context.applicationContext\n        if (scheduleId == _state.value.appointmentSchedule?.id) clearAppointmentSchedule(appContext)\n        cancelReminder(appContext, scheduleId)\n        if (_state.value.easterEgg?.scheduleId == scheduleId) _state.update { it.copy(easterEgg = null, pendingEasterEggs = it.pendingEasterEggs.filter { queued -> queued.scheduleId != scheduleId }) } // [59v50] 同约定彩蛋收起，广播到了同逻辑再跑一次、幂等\n    }\n")
    save63(p63, m63, ["[59v63]", "fun cancelAppointment(context: Context, scheduleId: String) { // [59v63]", "clearAppointmentSchedule(appContext)", "cancelReminder(appContext, scheduleId)"], [])
    print("[59v63] patched manager " + MGR)
q63, u63 = load63(UI)
if "[59v63]" in u63:
    for tok63 in ["import android.widget.Toast // [59v63]", "confirmCancelAppointment", "confirmCancelSchedule", "确认取消"]:
        if tok63 not in u63:
            die63("已有 [59v63] 但缺 " + tok63)
    print("[59v63] 已应用，跳过 " + UI)
else:
    u63 = rep63(u63, "Toast import",
        "import android.util.Base64\nimport androidx.activity.compose.rememberLauncherForActivityResult\n",
        "import android.util.Base64\nimport android.widget.Toast // [59v63] 取消约定二次确认后 Toast 提示“已取消约定”\nimport androidx.activity.compose.rememberLauncherForActivityResult\n")
    u63 = rep63(u63, "入口页爽约确认状态",
        "    var showAppointmentDialog by rememberSaveable { mutableStateOf(false) } // [59v56] 已约详情弹窗\n",
        "    var showAppointmentDialog by rememberSaveable { mutableStateOf(false) } // [59v56] 已约详情弹窗\n    var confirmCancelAppointment by rememberSaveable { mutableStateOf(false) } // [59v63] 取消约定二次确认弹窗：点取消约定先弹确认，确认取消才真取消\n")
    u63 = rep63(u63, "入口页已约弹窗加取消约定",
        "                confirmButton = {\n                    TextButton(onClick = { showAppointmentDialog = false }) { Text(\"关闭\") } // [59v61] 关闭放 confirmButton 槽（M3 AlertDialog confirmButton 必填、无默认值）\n                },\n",
        "                confirmButton = {\n                    TextButton(onClick = { showAppointmentDialog = false }) { Text(\"关闭\") } // [59v61] 关闭放 confirmButton 槽（M3 AlertDialog confirmButton 必填、无默认值）\n                },\n                dismissButton = {\n                    TextButton(onClick = { confirmCancelAppointment = true }) { Text(\"取消约定\") } // [59v63] 爽约放 dismissButton 槽、与关闭并列在左侧次要样式；点后先弹二次确认，不直接取消\n                },\n")
    u63 = rep63(u63, "入口页取消约定二次确认弹窗",
        "            )\n        }\n    }\n    state.easterEgg?.let { egg -> WatchEasterEggDialog(egg = egg) } // [59v57] 入口页也挂彩蛋：未进房时到时间提示在这里弹，点进入播放进房\n",
        "            )\n        if (confirmCancelAppointment) { // [59v63] 取消约定二次确认：确认取消才真取消，取消就留着\n            AlertDialog(\n                onDismissRequest = { confirmCancelAppointment = false },\n                title = { Text(\"取消约定\") },\n                text = { Text(\"确定要取消这场约定吗？\") },\n                confirmButton = {\n                    TextButton(onClick = {\n                        WatchRoomManager.cancelAppointment(context, appointment.id)\n                        confirmCancelAppointment = false\n                        showAppointmentDialog = false\n                        Toast.makeText(context, \"已取消约定\", Toast.LENGTH_SHORT).show()\n                    }) { Text(\"确认取消\") } // [59v63] 真取消：复用 v43/v46 同一取消路径，关两层弹窗、给提示\n                },\n                dismissButton = {\n                    TextButton(onClick = { confirmCancelAppointment = false }) { Text(\"取消\") } // [59v63] 留着不取消，只关确认弹窗\n                },\n            )\n        }\n        }\n    }\n    state.easterEgg?.let { egg -> WatchEasterEggDialog(egg = egg) } // [59v57] 入口页也挂彩蛋：未进房时到时间提示在这里弹，点进入播放进房\n")
    u63 = rep63(u63, "大厅爽约确认状态",
        "    var showScheduleDialog by remember { mutableStateOf(false) } // [59v57] 大厅已约弹窗：右上角点开，不占页面主体\n",
        "    var showScheduleDialog by remember { mutableStateOf(false) } // [59v57] 大厅已约弹窗：右上角点开，不占页面主体\n    var confirmCancelSchedule by remember { mutableStateOf(false) } // [59v63] 大厅取消约定二次确认弹窗：点取消约定先弹确认，确认取消才真取消\n")
    u63 = rep63(u63, "大厅已约弹窗加取消约定",
        "                confirmButton = {\n                    TextButton(onClick = { showScheduleDialog = false }) { Text(\"关闭\") }\n                },\n",
        "                confirmButton = {\n                    TextButton(onClick = { showScheduleDialog = false }) { Text(\"关闭\") }\n                },\n                dismissButton = {\n                    TextButton(onClick = { confirmCancelSchedule = true }) { Text(\"取消约定\") } // [59v63] 爽约放 dismissButton 槽、与关闭并列在左侧次要样式；点后先弹二次确认，不直接取消\n                },\n")
    u63 = rep63(u63, "大厅取消约定二次确认弹窗",
        "            )\n        }\n    }\n    state.easterEgg?.let { egg -> WatchEasterEggDialog(egg = egg) } // [59v48] 约看彩蛋弹屏：确认/到时间各弹一次\n",
        "            )\n        if (confirmCancelSchedule) { // [59v63] 取消约定二次确认：确认取消才真取消，取消就留着\n            AlertDialog(\n                onDismissRequest = { confirmCancelSchedule = false },\n                title = { Text(\"取消约定\") },\n                text = { Text(\"确定要取消这场约定吗？\") },\n                confirmButton = {\n                    TextButton(onClick = {\n                        WatchRoomManager.cancelAppointment(context, schedule.id)\n                        confirmCancelSchedule = false\n                        showScheduleDialog = false\n                        Toast.makeText(context, \"已取消约定\", Toast.LENGTH_SHORT).show()\n                    }) { Text(\"确认取消\") } // [59v63] 真取消：复用 v43/v46 同一取消路径，关两层弹窗、给提示\n                },\n                dismissButton = {\n                    TextButton(onClick = { confirmCancelSchedule = false }) { Text(\"取消\") } // [59v63] 留着不取消，只关确认弹窗\n                },\n            )\n        }\n        }\n    }\n    state.easterEgg?.let { egg -> WatchEasterEggDialog(egg = egg) } // [59v48] 约看彩蛋弹屏：确认/到时间各弹一次\n")
    save63(q63, u63, ["[59v63]", "import android.widget.Toast // [59v63]", "confirmCancelAppointment", "confirmCancelSchedule", "确认取消", "已取消约定"], [])
    print("[59v63] patched ui " + UI)
print("[59v63] manager OK")
print("[59v63] ui OK")
print("[59v63] OK")
PYEOF63


python3 - <<'PYEOF64'
import pathlib, sys
def die64(m):
    print("[59v64] ERROR " + m, file=sys.stderr); sys.exit(1)
def load64(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die64("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep64(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die64(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save64(path, text, required, absent):
    for token in required:
        if token not in text:
            die64("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die64("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
q64, u64 = load64(UI)
if "[59v64]" in u64:
    for tok64 in ["var customMinute by remember { mutableStateOf(0) } // [59v64]", "fun atTime(dayOffset: Int, hour: Int, minute: Int): Long { // [59v64]", "selectedSlot = atTime(customDay, customHour, customMinute)"]: # [59v65] v65 撤掉 TimePicker 两行 import 与弹窗，v64 跳过检查不再要求这两个已删 token
        if tok64 not in u64:
            die64("已有 [59v64] 但缺 " + tok64)
    print("[59v64] 已应用，跳过 " + UI)
else:
    u64 = rep64(u64, "TimePicker import",
        "import androidx.compose.material3.Text\nimport androidx.compose.material3.TextButton\n",
        "import androidx.compose.material3.Text\nimport androidx.compose.material3.TextButton\nimport androidx.compose.material3.TimePicker // [59v64] 自定义约看时间精确到分：M3 TimePicker 转盘/键盘选时分\nimport androidx.compose.material3.rememberTimePickerState // [59v64] 同上：TimePicker 状态（时/分、24 小时制）\n")
    u64 = rep64(u64, "自定义分钟与选择器状态",
        "    var customHour by remember { mutableStateOf(20) }\n",
        "    var customHour by remember { mutableStateOf(20) }\n    var customMinute by remember { mutableStateOf(0) } // [59v64] 自定义时间精确到分：分钟默认 0，时/分选择器确定后写回\n    var showTimePicker by remember { mutableStateOf(false) } // [59v64] 时/分选择器弹窗开关\n")
    u64 = rep64(u64, "atTime helper",
        "        return cal.timeInMillis\n    }\n    fun nextSaturday(): Long { // [59v43] 周末下午 3 点写清具体日期\n",
        "        return cal.timeInMillis\n    }\n    fun atTime(dayOffset: Int, hour: Int, minute: Int): Long { // [59v64] 自定义时间精确到分：atHour 只到整点（快捷项今晚/明晚/周末照旧走 atHour），自定义走 atTime\n        val cal = Calendar.getInstance()\n        cal.add(Calendar.DAY_OF_YEAR, dayOffset)\n        cal.set(Calendar.HOUR_OF_DAY, hour)\n        cal.set(Calendar.MINUTE, minute)\n        cal.set(Calendar.SECOND, 0)\n        cal.set(Calendar.MILLISECOND, 0)\n        return cal.timeInMillis\n    }\n    fun nextSaturday(): Long { // [59v43] 周末下午 3 点写清具体日期\n")
    u64 = rep64(u64, "日期切换保留分钟",
        "                            val dayMs = atHour(day, customHour)\n",
        "                            val dayMs = atTime(day, customHour, customMinute) // [59v64] 日期切换保留已选分钟\n")
    u64 = rep64(u64, "整点按钮换时分选择器入口",
        "                    Row(\n                        modifier = Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),\n                        horizontalArrangement = Arrangement.spacedBy(8.dp),\n                    ) {\n                        for (hour in listOf(8, 12, 15, 18, 20, 21)) {\n                            OutlinedButton(onClick = { customHour = hour; selectedSlot = atHour(customDay, hour) }) {\n                                Text(hour.toString() + \"点\")\n                            }\n                        }\n                    }\n",
        "                    val minuteText = if (customMinute < 10) \"0\" + customMinute else customMinute.toString() // [59v64] 分钟两位数显示（20:05 不写成 20:5）\n                    OutlinedButton(\n                        onClick = { showTimePicker = true },\n                        modifier = Modifier.fillMaxWidth().height(44.dp),\n                    ) { Text(\"时间 \" + customHour.toString() + \":\" + minuteText) } // [59v64] 时/分选择器入口：点开转盘/键盘选时分，替代旧的 6 档整点按钮（8/12/15/18/20/21 点）；取消不改已选时间\n")
    u64 = rep64(u64, "时分选择器弹窗",
        "        dismissButton = {\n            TextButton(onClick = onDismiss) { Text(\"取消\") }\n        },\n    )\n}\n\n@Composable\nprivate fun WatchMemberList(\n",
        "        dismissButton = {\n            TextButton(onClick = onDismiss) { Text(\"取消\") }\n        },\n    )\n    if (showTimePicker) { // [59v64] 时/分选择器：M3 TimePicker 转盘 + 键盘输入都能精确到分，24 小时制\n        val timePickerState = rememberTimePickerState(initialHour = customHour, initialMinute = customMinute, is24Hour = true)\n        AlertDialog(\n            onDismissRequest = { showTimePicker = false },\n            title = { Text(\"选择时间\") },\n            text = { TimePicker(state = timePickerState) },\n            confirmButton = {\n                TextButton(onClick = {\n                    customHour = timePickerState.hour\n                    customMinute = timePickerState.minute\n                    selectedSlot = atTime(customDay, customHour, customMinute)\n                    showTimePicker = false\n                }) { Text(\"确定\") } // [59v64] 确定才写回时/分并算出约看时间点\n            },\n            dismissButton = {\n                TextButton(onClick = { showTimePicker = false }) { Text(\"取消\") } // [59v64] 取消不改已选时间\n            },\n        )\n    }\n}\n\n@Composable\nprivate fun WatchMemberList(\n")
    save64(q64, u64, ["[59v64]", "import androidx.compose.material3.TimePicker // [59v64]", "import androidx.compose.material3.rememberTimePickerState // [59v64]", "fun atTime(dayOffset: Int, hour: Int, minute: Int): Long { // [59v64]", "TimePicker(state = timePickerState)", "selectedSlot = atTime(customDay, customHour, customMinute)"], ["for (hour in listOf(8, 12, 15, 18, 20, 21))"])
    print("[59v64] patched ui " + UI)
print("[59v64] ui OK")
print("[59v64] OK")
PYEOF64


python3 - <<'PYEOF65'
import pathlib, sys
def die65(m):
    print("[59v65] ERROR " + m, file=sys.stderr); sys.exit(1)
def load65(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die65("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep65(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die65(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save65(path, text, required, absent):
    for token in required:
        if token not in text:
            die65("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die65("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
q65, u65 = load65(UI)
if "[59v65]" in u65:
    for tok65 in ["var hourText by remember { mutableStateOf(customHour.toString()) } // [59v65]", "var minuteText by remember { mutableStateOf(if (customMinute < 10) \"0\" + customMinute else customMinute.toString()) } // [59v65]", "var timeInputError by remember { mutableStateOf<String?>(null) } // [59v65]", "if (h != null && m != null && h in 0..23 && m in 0..59) {"]:
        if tok65 not in u65:
            die65("已有 [59v65] 但缺 " + tok65)
    print("[59v65] 已应用，跳过 " + UI)
else:
    u65 = rep65(u65, "TimePicker import 撤掉",
        "import androidx.compose.material3.Text\nimport androidx.compose.material3.TextButton\nimport androidx.compose.material3.TimePicker // [59v64] 自定义约看时间精确到分：M3 TimePicker 转盘/键盘选时分\nimport androidx.compose.material3.rememberTimePickerState // [59v64] 同上：TimePicker 状态（时/分、24 小时制）\n",
        "import androidx.compose.material3.Text\nimport androidx.compose.material3.TextButton\n")
    u65 = rep65(u65, "手动输入时分状态",
        "    var customMinute by remember { mutableStateOf(0) } // [59v64] 自定义时间精确到分：分钟默认 0，时/分选择器确定后写回\n    var showTimePicker by remember { mutableStateOf(false) } // [59v64] 时/分选择器弹窗开关\n",
        "    var customMinute by remember { mutableStateOf(0) } // [59v64][59v65] 自定义时间精确到分：分钟默认 0，转盘已撤，手动输入确定后才写回\n    var hourText by remember { mutableStateOf(customHour.toString()) } // [59v65] 手动输入时：初值与 customHour 一致，非法不写回\n    var minuteText by remember { mutableStateOf(if (customMinute < 10) \"0\" + customMinute else customMinute.toString()) } // [59v65] 手动输入分：初值与 customMinute 一致，非法不写回\n    var timeInputError by remember { mutableStateOf<String?>(null) } // [59v65] 非法输入提示：只提示，不写回时分与 selectedSlot\n")
    u65 = rep65(u65, "转盘入口换手动输入行",
        "                    val minuteText = if (customMinute < 10) \"0\" + customMinute else customMinute.toString() // [59v64] 分钟两位数显示（20:05 不写成 20:5）\n                    OutlinedButton(\n                        onClick = { showTimePicker = true },\n                        modifier = Modifier.fillMaxWidth().height(44.dp),\n                    ) { Text(\"时间 \" + customHour.toString() + \":\" + minuteText) } // [59v64] 时/分选择器入口：点开转盘/键盘选时分，替代旧的 6 档整点按钮（8/12/15/18/20/21 点）；取消不改已选时间\n",
        "                    Row( // [59v65] 手动输入时分，照睡眠定时输入框结构，颜色走主题色\n                        modifier = Modifier.fillMaxWidth().padding(horizontal = 12.dp, vertical = 4.dp),\n                        verticalAlignment = Alignment.CenterVertically,\n                    ) {\n                        Text(\n                            text = \"时间\",\n                            style = MaterialTheme.typography.bodyMedium,\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n                        Spacer(modifier = Modifier.width(8.dp))\n                        OutlinedTextField(\n                            value = hourText,\n                            onValueChange = { v ->\n                                if (v.length <= 2 && v.all { it.isDigit() }) hourText = v\n                            },\n                            modifier = Modifier.weight(1f),\n                            placeholder = { Text(\"时\", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                            singleLine = true,\n                            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                            shape = RoundedCornerShape(12.dp),\n                            colors = OutlinedTextFieldDefaults.colors(\n                                focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                cursorColor = MaterialTheme.colorScheme.primary,\n                                focusedIndicatorColor = MaterialTheme.colorScheme.primary,\n                                unfocusedIndicatorColor = MaterialTheme.colorScheme.onSurfaceVariant,\n                                focusedContainerColor = Color.Transparent,\n                                unfocusedContainerColor = Color.Transparent,\n                            ),\n                        )\n                        Spacer(modifier = Modifier.width(8.dp))\n                        Text(\n                            text = \":\",\n                            style = MaterialTheme.typography.titleMedium,\n                            color = MaterialTheme.colorScheme.onSurface,\n                        )\n                        Spacer(modifier = Modifier.width(8.dp))\n                        OutlinedTextField(\n                            value = minuteText,\n                            onValueChange = { v ->\n                                if (v.length <= 2 && v.all { it.isDigit() }) minuteText = v\n                            },\n                            modifier = Modifier.weight(1f),\n                            placeholder = { Text(\"分\", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                            singleLine = true,\n                            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                            shape = RoundedCornerShape(12.dp),\n                            colors = OutlinedTextFieldDefaults.colors(\n                                focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                cursorColor = MaterialTheme.colorScheme.primary,\n                                focusedIndicatorColor = MaterialTheme.colorScheme.primary,\n                                unfocusedIndicatorColor = MaterialTheme.colorScheme.onSurfaceVariant,\n                                focusedContainerColor = Color.Transparent,\n                                unfocusedContainerColor = Color.Transparent,\n                            ),\n                        )\n                        Spacer(modifier = Modifier.width(8.dp))\n                        TextButton(\n                            onClick = {\n                                val h = hourText.toIntOrNull()\n                                val m = minuteText.toIntOrNull()\n                                if (h != null && m != null && h in 0..23 && m in 0..59) {\n                                    customHour = h\n                                    customMinute = m\n                                    selectedSlot = atTime(customDay, customHour, customMinute)\n                                    timeInputError = null\n                                } else {\n                                    timeInputError = \"时 0-23，分 0-59\"\n                                    Toast.makeText(context, \"请输入正确的时间：时 0-23，分 0-59\", Toast.LENGTH_SHORT).show()\n                                }\n                            },\n                        ) {\n                            Text(\"确定\", color = MaterialTheme.colorScheme.primary, fontWeight = FontWeight.Bold)\n                        }\n                    }\n                    val timeErrorText = timeInputError // [59v65] 非法提示行：委托属性不能 smart cast，先取局部值再判空\n                    if (timeErrorText != null) {\n                        Text(\n                            text = timeErrorText,\n                            style = MaterialTheme.typography.bodySmall,\n                            color = MaterialTheme.colorScheme.error,\n                            modifier = Modifier.fillMaxWidth().padding(horizontal = 12.dp),\n                        )\n                    }\n")
    u65 = rep65(u65, "时分选择器弹窗整段撤掉",
        "    if (showTimePicker) { // [59v64] 时/分选择器：M3 TimePicker 转盘 + 键盘输入都能精确到分，24 小时制\n        val timePickerState = rememberTimePickerState(initialHour = customHour, initialMinute = customMinute, is24Hour = true)\n        AlertDialog(\n            onDismissRequest = { showTimePicker = false },\n            title = { Text(\"选择时间\") },\n            text = { TimePicker(state = timePickerState) },\n            confirmButton = {\n                TextButton(onClick = {\n                    customHour = timePickerState.hour\n                    customMinute = timePickerState.minute\n                    selectedSlot = atTime(customDay, customHour, customMinute)\n                    showTimePicker = false\n                }) { Text(\"确定\") } // [59v64] 确定才写回时/分并算出约看时间点\n            },\n            dismissButton = {\n                TextButton(onClick = { showTimePicker = false }) { Text(\"取消\") } // [59v64] 取消不改已选时间\n            },\n        )\n    }\n}\n\n@Composable\nprivate fun WatchMemberList(\n",
        "}\n\n@Composable\nprivate fun WatchMemberList(\n")
    save65(q65, u65, ["[59v65]", "var hourText by remember { mutableStateOf(customHour.toString()) } // [59v65]", "var minuteText by remember { mutableStateOf(if (customMinute < 10) \"0\" + customMinute else customMinute.toString()) } // [59v65]", "var timeInputError by remember { mutableStateOf<String?>(null) } // [59v65]", "if (h != null && m != null && h in 0..23 && m in 0..59) {", "Toast.makeText(context, \"请输入正确的时间：时 0-23，分 0-59\", Toast.LENGTH_SHORT).show()"], ["TimePicker", "showTimePicker", "timePickerState"])
    print("[59v65] patched ui " + UI)
print("[59v65] ui OK")
print("[59v65] OK")
PYEOF65


python3 - <<'PYEOF66'
import pathlib, sys
def die66(m):
    print("[59v66] ERROR " + m, file=sys.stderr); sys.exit(1)
def load66(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die66("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep66(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die66(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save66(path, text, required, absent):
    for token in required:
        if token not in text:
            die66("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die66("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
q66, u66 = load66(UI)
if "[59v66]" in u66:
    for tok66 in ["text = \"快捷时间\"", "text = \"自定义时间\"", "Modifier.width(72.dp)", "约在收进浅色汇总卡", "Modifier.height(48.dp)"]:
        if tok66 not in u66:
            die66("已有 [59v66] 但缺 " + tok66)
    print("[59v66] 已应用，跳过 " + UI)
else:
    u66 = rep66(u66, "分组间距24dp+快捷时间标题",
        "            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {\n                Text(\n                    text = (state.playback?.title?.ifEmpty { \"当前剧\" } ?: \"当前剧\") + \" · \" + episodeText,\n                    style = MaterialTheme.typography.bodyMedium,\n                    color = MaterialTheme.colorScheme.onSurfaceVariant,\n                )\n                val slotModifier = Modifier.fillMaxWidth().height(44.dp)\n",
        "            Column(verticalArrangement = Arrangement.spacedBy(24.dp)) { // [59v66] 组间距 24dp，组内 8dp\n                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) { // [59v66] 标题组：标题到内容 8dp\n                    Text(\n                        text = (state.playback?.title?.ifEmpty { \"当前剧\" } ?: \"当前剧\") + \" · \" + episodeText,\n                        style = MaterialTheme.typography.bodyMedium,\n                        color = MaterialTheme.colorScheme.onSurfaceVariant,\n                    )\n                }\n                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) { // [59v66] 快捷时间组：标题到内容 8dp\n                    Text( // [59v66] 分组小标题 12sp Bold\n                        text = \"快捷时间\",\n                        style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),\n                        color = MaterialTheme.colorScheme.onSurfaceVariant,\n                    )\n")
    u66 = rep66(u66, "快捷项改2x2网格",
        "                OutlinedButton(\n                    onClick = { custom = false; selectedSlot = tonight },\n                    enabled = tonight > nowMs,\n                    modifier = slotModifier,\n                ) { Text(if (tonight > nowMs) \"今晚8点\" else \"今晚8点（已过）\") }\n                OutlinedButton(\n                    onClick = { custom = false; selectedSlot = tomorrowNight },\n                    modifier = slotModifier,\n                ) { Text(\"明晚9点\") }\n                OutlinedButton(\n                    onClick = { custom = false; selectedSlot = weekend },\n                    modifier = slotModifier,\n                ) { Text(\"周末下午3点（\" + SimpleDateFormat(\"M月d日\", Locale.CHINA).format(java.util.Date(weekend)) + \"周六）\") }\n                OutlinedButton(\n                    onClick = { custom = !custom },\n                    modifier = slotModifier,\n                ) { Text(\"自定义\") }\n                if (custom) {\n",
        "                    Row( // [59v66] 快捷项 2x2 网格，间距 8dp\n                        modifier = Modifier.fillMaxWidth(),\n                        horizontalArrangement = Arrangement.spacedBy(8.dp),\n                    ) {\n                        OutlinedButton(\n                            onClick = { custom = false; selectedSlot = tonight },\n                            enabled = tonight > nowMs,\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text(if (tonight > nowMs) \"今晚8点\" else \"今晚8点（已过）\") }\n                        OutlinedButton(\n                            onClick = { custom = false; selectedSlot = tomorrowNight },\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text(\"明晚9点\") }\n                    }\n                    Row( // [59v66] 快捷项第二行\n                        modifier = Modifier.fillMaxWidth(),\n                        horizontalArrangement = Arrangement.spacedBy(8.dp),\n                    ) {\n                        OutlinedButton(\n                            onClick = { custom = false; selectedSlot = weekend },\n                            modifier = Modifier.weight(1f).height(44.dp),\n                            contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 8.dp, vertical = 2.dp), // [59v66] 两行文案放得下 44dp 高\n                        ) {\n                            Column(horizontalAlignment = Alignment.CenterHorizontally) { // [59v66] 周末日期放按钮内第二行小字\n                                Text(\"周末下午3点\")\n                                Text(\n                                    text = SimpleDateFormat(\"M月d日\", Locale.CHINA).format(java.util.Date(weekend)) + \"周六\",\n                                    style = MaterialTheme.typography.bodySmall,\n                                )\n                            }\n                        }\n                        OutlinedButton(\n                            onClick = { custom = !custom },\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text(\"自定义\") }\n                    }\n                }\n                if (custom) {\n")
    u66 = rep66(u66, "自定义标题+日期chips选中填色+滚动提示",
        "                if (custom) {\n                    Row(\n                        modifier = Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),\n                        horizontalArrangement = Arrangement.spacedBy(8.dp),\n                    ) {\n                        for (day in 0..6) {\n                            val dayMs = atTime(day, customHour, customMinute) // [59v64] 日期切换保留已选分钟\n                            OutlinedButton(\n                                onClick = { customDay = day; selectedSlot = dayMs },\n                                enabled = dayMs > nowMs,\n                            ) {\n                                Text(\n                                    if (day == 0) \"今天\" else if (day == 1) \"明天\" else if (day == 2) \"后天\" else SimpleDateFormat(\"M月d日\", Locale.CHINA).format(java.util.Date(dayMs)),\n                                )\n                            }\n                        }\n                    }\n",
        "                if (custom) {\n                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) { // [59v66] 自定义时间组：标题到内容 8dp\n                        Text( // [59v66] 分组小标题 12sp Bold\n                            text = \"自定义时间\",\n                            style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n                        Box( // [59v66] 日期 chips：右端留滚动提示\n                            modifier = Modifier.fillMaxWidth(),\n                            contentAlignment = Alignment.CenterEnd,\n                        ) {\n                            Row(\n                                modifier = Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),\n                                horizontalArrangement = Arrangement.spacedBy(8.dp),\n                            ) {\n                                for (day in 0..6) {\n                                    val dayMs = atTime(day, customHour, customMinute) // [59v64] 日期切换保留已选分钟\n                                    OutlinedButton(\n                                        onClick = { customDay = day; selectedSlot = dayMs },\n                                        enabled = dayMs > nowMs,\n                                        colors = ButtonDefaults.outlinedButtonColors( // [59v66] 选中日期填主色\n                                            containerColor = if (day == customDay) MaterialTheme.colorScheme.primary else Color.Transparent,\n                                            contentColor = if (day == customDay) MaterialTheme.colorScheme.onPrimary else MaterialTheme.colorScheme.primary,\n                                        ),\n                                    ) {\n                                        Text(\n                                            if (day == 0) \"今天\" else if (day == 1) \"明天\" else if (day == 2) \"后天\" else SimpleDateFormat(\"M月d日\", Locale.CHINA).format(java.util.Date(dayMs)),\n                                        )\n                                    }\n                                }\n                            }\n                            Text( // [59v66] 右端滚动提示：还有更多日期可横滑\n                                text = \"›\",\n                                style = MaterialTheme.typography.titleLarge,\n                                color = MaterialTheme.colorScheme.onSurfaceVariant,\n                                modifier = Modifier.background(MaterialTheme.colorScheme.surface).padding(start = 4.dp, end = 2.dp),\n                            )\n                        }\n")
    u66 = rep66(u66, "时间输入框收窄72dp+确定改色块按钮",
        "                    Row( // [59v65] 手动输入时分，照睡眠定时输入框结构，颜色走主题色\n                        modifier = Modifier.fillMaxWidth().padding(horizontal = 12.dp, vertical = 4.dp),\n                        verticalAlignment = Alignment.CenterVertically,\n                    ) {\n                        Text(\n                            text = \"时间\",\n                            style = MaterialTheme.typography.bodyMedium,\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n                        Spacer(modifier = Modifier.width(8.dp))\n                        OutlinedTextField(\n                            value = hourText,\n                            onValueChange = { v ->\n                                if (v.length <= 2 && v.all { it.isDigit() }) hourText = v\n                            },\n                            modifier = Modifier.weight(1f),\n                            placeholder = { Text(\"时\", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                            singleLine = true,\n                            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                            shape = RoundedCornerShape(12.dp),\n                            colors = OutlinedTextFieldDefaults.colors(\n                                focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                cursorColor = MaterialTheme.colorScheme.primary,\n                                focusedIndicatorColor = MaterialTheme.colorScheme.primary,\n                                unfocusedIndicatorColor = MaterialTheme.colorScheme.onSurfaceVariant,\n                                focusedContainerColor = Color.Transparent,\n                                unfocusedContainerColor = Color.Transparent,\n                            ),\n                        )\n                        Spacer(modifier = Modifier.width(8.dp))\n                        Text(\n                            text = \":\",\n                            style = MaterialTheme.typography.titleMedium,\n                            color = MaterialTheme.colorScheme.onSurface,\n                        )\n                        Spacer(modifier = Modifier.width(8.dp))\n                        OutlinedTextField(\n                            value = minuteText,\n                            onValueChange = { v ->\n                                if (v.length <= 2 && v.all { it.isDigit() }) minuteText = v\n                            },\n                            modifier = Modifier.weight(1f),\n                            placeholder = { Text(\"分\", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                            singleLine = true,\n                            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                            shape = RoundedCornerShape(12.dp),\n                            colors = OutlinedTextFieldDefaults.colors(\n                                focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                cursorColor = MaterialTheme.colorScheme.primary,\n                                focusedIndicatorColor = MaterialTheme.colorScheme.primary,\n                                unfocusedIndicatorColor = MaterialTheme.colorScheme.onSurfaceVariant,\n                                focusedContainerColor = Color.Transparent,\n                                unfocusedContainerColor = Color.Transparent,\n                            ),\n                        )\n                        Spacer(modifier = Modifier.width(8.dp))\n                        TextButton(\n                            onClick = {\n                                val h = hourText.toIntOrNull()\n                                val m = minuteText.toIntOrNull()\n                                if (h != null && m != null && h in 0..23 && m in 0..59) {\n                                    customHour = h\n                                    customMinute = m\n                                    selectedSlot = atTime(customDay, customHour, customMinute)\n                                    timeInputError = null\n                                } else {\n                                    timeInputError = \"时 0-23，分 0-59\"\n                                    Toast.makeText(context, \"请输入正确的时间：时 0-23，分 0-59\", Toast.LENGTH_SHORT).show()\n                                }\n                            },\n                        ) {\n                            Text(\"确定\", color = MaterialTheme.colorScheme.primary, fontWeight = FontWeight.Bold)\n                        }\n                    }\n                    val timeErrorText = timeInputError // [59v65] 非法提示行：委托属性不能 smart cast，先取局部值再判空\n                    if (timeErrorText != null) {\n                        Text(\n                            text = timeErrorText,\n                            style = MaterialTheme.typography.bodySmall,\n                            color = MaterialTheme.colorScheme.error,\n                            modifier = Modifier.fillMaxWidth().padding(horizontal = 12.dp),\n                        )\n                    }\n                }\n",
        "                        Row( // [59v66] 时间输入框收窄 72dp，不再 weight 撑满\n                            modifier = Modifier.fillMaxWidth(),\n                            verticalAlignment = Alignment.CenterVertically,\n                        ) {\n                            Text(\n                                text = \"时间\",\n                                style = MaterialTheme.typography.bodyMedium,\n                                color = MaterialTheme.colorScheme.onSurfaceVariant,\n                            )\n                            Spacer(modifier = Modifier.width(8.dp))\n                            OutlinedTextField(\n                                value = hourText,\n                                onValueChange = { v ->\n                                    if (v.length <= 2 && v.all { it.isDigit() }) hourText = v\n                                },\n                                modifier = Modifier.width(72.dp), // [59v66] 输入框 72dp\n                                placeholder = { Text(\"时\", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                                singleLine = true,\n                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                                shape = RoundedCornerShape(12.dp),\n                                colors = OutlinedTextFieldDefaults.colors(\n                                    focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    cursorColor = MaterialTheme.colorScheme.primary,\n                                    focusedIndicatorColor = MaterialTheme.colorScheme.primary,\n                                    unfocusedIndicatorColor = MaterialTheme.colorScheme.onSurfaceVariant,\n                                    focusedContainerColor = Color.Transparent,\n                                    unfocusedContainerColor = Color.Transparent,\n                                ),\n                            )\n                            Spacer(modifier = Modifier.width(8.dp))\n                            Text(\n                                text = \":\",\n                                style = MaterialTheme.typography.titleMedium,\n                                color = MaterialTheme.colorScheme.onSurface,\n                            )\n                            Spacer(modifier = Modifier.width(8.dp))\n                            OutlinedTextField(\n                                value = minuteText,\n                                onValueChange = { v ->\n                                    if (v.length <= 2 && v.all { it.isDigit() }) minuteText = v\n                                },\n                                modifier = Modifier.width(72.dp), // [59v66] 输入框 72dp\n                                placeholder = { Text(\"分\", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                                singleLine = true,\n                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                                shape = RoundedCornerShape(12.dp),\n                                colors = OutlinedTextFieldDefaults.colors(\n                                    focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    cursorColor = MaterialTheme.colorScheme.primary,\n                                    focusedIndicatorColor = MaterialTheme.colorScheme.primary,\n                                    unfocusedIndicatorColor = MaterialTheme.colorScheme.onSurfaceVariant,\n                                    focusedContainerColor = Color.Transparent,\n                                    unfocusedContainerColor = Color.Transparent,\n                                ),\n                            )\n                            Spacer(modifier = Modifier.width(8.dp))\n                            Button( // [59v66] 确定改浅色块按钮\n                                onClick = {\n                                    val h = hourText.toIntOrNull()\n                                    val m = minuteText.toIntOrNull()\n                                    if (h != null && m != null && h in 0..23 && m in 0..59) {\n                                        customHour = h\n                                        customMinute = m\n                                        selectedSlot = atTime(customDay, customHour, customMinute)\n                                        timeInputError = null\n                                    } else {\n                                        timeInputError = \"时 0-23，分 0-59\"\n                                        Toast.makeText(context, \"请输入正确的时间：时 0-23，分 0-59\", Toast.LENGTH_SHORT).show()\n                                    }\n                                },\n                                colors = ButtonDefaults.buttonColors(\n                                    containerColor = MaterialTheme.colorScheme.primaryContainer,\n                                    contentColor = MaterialTheme.colorScheme.primary,\n                                ),\n                                modifier = Modifier.height(56.dp),\n                            ) {\n                                Text(\"确定\", fontWeight = FontWeight.Bold)\n                            }\n                        }\n                        val timeErrorText = timeInputError // [59v65] 非法提示行：委托属性不能 smart cast，先取局部值再判空\n                        if (timeErrorText != null) {\n                            Text(\n                                text = timeErrorText,\n                                style = MaterialTheme.typography.bodySmall,\n                                color = MaterialTheme.colorScheme.error,\n                                modifier = Modifier.fillMaxWidth(),\n                            )\n                        }\n                    }\n                }\n")
    u66 = rep66(u66, "约在收进浅色汇总卡+提醒单独成段",
        "                val slotText = selectedSlot\n                if (slotText != null) {\n                    Text(\n                        text = \"约在 \" + WatchRoomManager.formatScheduleTime(slotText),\n                        style = MaterialTheme.typography.bodyMedium,\n                        color = MaterialTheme.colorScheme.primary,\n                    )\n                }\n                Text(\n                    text = \"将在约定时间前后提醒（受手机省电设置影响可能略有延迟）\",\n                    style = MaterialTheme.typography.bodySmall,\n                    color = MaterialTheme.colorScheme.onSurfaceVariant,\n                )\n",
        "                val slotText = selectedSlot\n                if (slotText != null) {\n                    Surface( // [59v66] 约在收进浅色汇总卡\n                        color = MaterialTheme.colorScheme.primaryContainer,\n                        contentColor = MaterialTheme.colorScheme.onPrimaryContainer,\n                        shape = RoundedCornerShape(12.dp),\n                        modifier = Modifier.fillMaxWidth(),\n                    ) {\n                        Column(modifier = Modifier.padding(12.dp)) {\n                            Text(\n                                text = \"约在 \" + WatchRoomManager.formatScheduleTime(slotText),\n                                style = MaterialTheme.typography.bodyLarge.copy(fontWeight = FontWeight.SemiBold),\n                                color = MaterialTheme.colorScheme.primary,\n                            )\n                            Text(\n                                text = (state.playback?.title?.ifEmpty { \"当前剧\" } ?: \"当前剧\") + \" · \" + episodeText,\n                                style = MaterialTheme.typography.bodySmall,\n                                color = MaterialTheme.colorScheme.onSurfaceVariant,\n                            )\n                        }\n                    }\n                }\n                Text( // [59v66] 提醒文案 12sp 单独成段\n                    text = \"将在约定时间前后提醒（受手机省电设置影响可能略有延迟）\",\n                    style = MaterialTheme.typography.bodySmall,\n                    color = MaterialTheme.colorScheme.onSurfaceVariant,\n                )\n")
    u66 = rep66(u66, "底部按钮高48dp",
        "        confirmButton = {\n            Button(\n                onClick = {\n                    val slot = selectedSlot ?: return@Button\n                    if (WatchRoomManager.createSchedule(context, member.memberId, slot)) onDismiss()\n                },\n                enabled = selectedSlot != null,\n            ) { Text(\"发送约定\") }\n        },\n        dismissButton = {\n            TextButton(onClick = onDismiss) { Text(\"取消\") }\n        },\n",
        "        confirmButton = {\n            Button(\n                onClick = {\n                    val slot = selectedSlot ?: return@Button\n                    if (WatchRoomManager.createSchedule(context, member.memberId, slot)) onDismiss()\n                },\n                enabled = selectedSlot != null,\n                modifier = Modifier.height(48.dp), // [59v66] 底部按钮高 48dp\n            ) { Text(\"发送约定\") }\n        },\n        dismissButton = {\n            TextButton(onClick = onDismiss, modifier = Modifier.height(48.dp)) { Text(\"取消\") } // [59v66] 底部按钮高 48dp\n        },\n")
    save66(q66, u66, ["[59v66]", "text = \"快捷时间\"", "text = \"自定义时间\"", "Modifier.width(72.dp)", "约在收进浅色汇总卡", "Modifier.height(48.dp)", "if (day == customDay) MaterialTheme.colorScheme.primary"], ["val slotModifier", "周末下午3点（"])
    print("[59v66] patched ui " + UI)
print("[59v66] ui OK")
print("[59v66] OK")
PYEOF66


python3 - <<'PYEOF67'
import pathlib, sys
def die67(m):
    print("[59v67] ERROR " + m, file=sys.stderr); sys.exit(1)
def load67(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die67("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep67(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die67(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save67(path, text, required, absent):
    for token in required:
        if token not in text:
            die67("写入后缺 " + token + " in " + str(path))
    for token in absent:
        if token in text:
            die67("写入后仍有 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
q67, u67 = load67(UI)
if "[59v67]" in u67:
    for tok67 in ["focusedBorderColor = MaterialTheme.colorScheme.primary, // [59v67]", "unfocusedBorderColor = MaterialTheme.colorScheme.onSurfaceVariant, // [59v67]"]:
        if tok67 not in u67:
            die67("已有 [59v67] 但缺 " + tok67)
    if "IndicatorColor" in u67:
        die67("已有 [59v67] 但仍有 IndicatorColor")
    print("[59v67] 已应用，跳过 " + UI)
else:
    u67 = rep67(u67, "时输入框边框色",
        "                            OutlinedTextField(\n                                value = hourText,\n                                onValueChange = { v ->\n                                    if (v.length <= 2 && v.all { it.isDigit() }) hourText = v\n                                },\n                                modifier = Modifier.width(72.dp), // [59v66] 输入框 72dp\n                                placeholder = { Text(\"时\", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                                singleLine = true,\n                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                                shape = RoundedCornerShape(12.dp),\n                                colors = OutlinedTextFieldDefaults.colors(\n                                    focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    cursorColor = MaterialTheme.colorScheme.primary,\n                                    focusedIndicatorColor = MaterialTheme.colorScheme.primary,\n                                    unfocusedIndicatorColor = MaterialTheme.colorScheme.onSurfaceVariant,\n                                    focusedContainerColor = Color.Transparent,\n                                    unfocusedContainerColor = Color.Transparent,\n                                ),\n                            )\n",
        "                            OutlinedTextField(\n                                value = hourText,\n                                onValueChange = { v ->\n                                    if (v.length <= 2 && v.all { it.isDigit() }) hourText = v\n                                },\n                                modifier = Modifier.width(72.dp), // [59v66] 输入框 72dp\n                                placeholder = { Text(\"时\", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                                singleLine = true,\n                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                                shape = RoundedCornerShape(12.dp),\n                                colors = OutlinedTextFieldDefaults.colors(\n                                    focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    cursorColor = MaterialTheme.colorScheme.primary,\n                                    focusedBorderColor = MaterialTheme.colorScheme.primary, // [59v67] Outlined 版边框色\n                                    unfocusedBorderColor = MaterialTheme.colorScheme.onSurfaceVariant, // [59v67] Outlined 版边框色\n                                    focusedContainerColor = Color.Transparent,\n                                    unfocusedContainerColor = Color.Transparent,\n                                ),\n                            )\n")
    u67 = rep67(u67, "分输入框边框色",
        "                            OutlinedTextField(\n                                value = minuteText,\n                                onValueChange = { v ->\n                                    if (v.length <= 2 && v.all { it.isDigit() }) minuteText = v\n                                },\n                                modifier = Modifier.width(72.dp), // [59v66] 输入框 72dp\n                                placeholder = { Text(\"分\", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                                singleLine = true,\n                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                                shape = RoundedCornerShape(12.dp),\n                                colors = OutlinedTextFieldDefaults.colors(\n                                    focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    cursorColor = MaterialTheme.colorScheme.primary,\n                                    focusedIndicatorColor = MaterialTheme.colorScheme.primary,\n                                    unfocusedIndicatorColor = MaterialTheme.colorScheme.onSurfaceVariant,\n                                    focusedContainerColor = Color.Transparent,\n                                    unfocusedContainerColor = Color.Transparent,\n                                ),\n                            )\n",
        "                            OutlinedTextField(\n                                value = minuteText,\n                                onValueChange = { v ->\n                                    if (v.length <= 2 && v.all { it.isDigit() }) minuteText = v\n                                },\n                                modifier = Modifier.width(72.dp), // [59v66] 输入框 72dp\n                                placeholder = { Text(\"分\", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                                singleLine = true,\n                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                                shape = RoundedCornerShape(12.dp),\n                                colors = OutlinedTextFieldDefaults.colors(\n                                    focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    cursorColor = MaterialTheme.colorScheme.primary,\n                                    focusedBorderColor = MaterialTheme.colorScheme.primary, // [59v67] Outlined 版边框色\n                                    unfocusedBorderColor = MaterialTheme.colorScheme.onSurfaceVariant, // [59v67] Outlined 版边框色\n                                    focusedContainerColor = Color.Transparent,\n                                    unfocusedContainerColor = Color.Transparent,\n                                ),\n                            )\n")
    save67(q67, u67, ["[59v67]", "focusedBorderColor = MaterialTheme.colorScheme.primary, // [59v67]", "unfocusedBorderColor = MaterialTheme.colorScheme.onSurfaceVariant, // [59v67]", "value = hourText,", "value = minuteText,", "Modifier.width(72.dp)"], ["focusedIndicatorColor", "unfocusedIndicatorColor"])
    print("[59v67] patched ui " + UI)
print("[59v67] ui OK")
print("[59v67] OK")
PYEOF67


python3 - <<'PYEOF68'
import pathlib, sys
def die68(m):
    print("[59v68] ERROR " + m, file=sys.stderr); sys.exit(1)
def load68(rel):
    p = pathlib.Path("avbox") / rel
    if not p.is_file():
        die68("缺文件 " + rel)
    return p, p.read_text(encoding="utf-8")
def rep68(text, label, old, new):
    n = text.count(old)
    if n != 1:
        die68(label + " 锚点异常（期望 1，实际 " + str(n) + "）")
    return text.replace(old, new, 1)
def save68(path, text, required):
    for token in required:
        if token not in text:
            die68("写入后缺 " + token + " in " + str(path))
    path.write_text(text, encoding="utf-8")

def patch_calls68(text):
    # [59v68] 四处 WatchAvatar 调用点传 isSelf：本人头像读本机，不靠后端回播（后端只发他人）
    for label, old, new in [
        ("大厅成员头像 isSelf",
         "WatchAvatar(member = member, size = 42.dp, showHostLabel = true)",
         "WatchAvatar(member = member, size = 42.dp, showHostLabel = true, isSelf = state.selfId.isNotEmpty() && member.memberId == state.selfId)"),
        ("收起房主头像 isSelf",
         "WatchAvatar(member = host, size = 44.dp)",
         "WatchAvatar(member = host, size = 44.dp, isSelf = state.selfId.isNotEmpty() && host.memberId == state.selfId)"),
        ("全屏成员头像 isSelf",
         "WatchAvatar(member = member, size = 44.dp, showHostLabel = true)",
         "WatchAvatar(member = member, size = 44.dp, showHostLabel = true, isSelf = state.selfId.isNotEmpty() && member.memberId == state.selfId)"),
        ("成员列表头像 isSelf",
         "WatchAvatar(member = member, size = 38.dp)",
         "WatchAvatar(member = member, size = 38.dp, isSelf = state.selfId.isNotEmpty() && member.memberId == state.selfId)"),
    ]:
        text = rep68(text, label, old, new)
    return text
def verify_self68(text):
    if text.count("isSelf = state.selfId.isNotEmpty()") != 4:
        die68("WatchAvatar isSelf 调用点应为 4，实际 " + str(text.count("isSelf = state.selfId.isNotEmpty()")))
    if "ownWatchAvatarBitmap68(context)" not in text:
        die68("本人头像本机直读未接线")


OWN_HELPER68 = (
    "private var ownWatchAvatarCacheKey68 = \"\" // [59v68] 本人头像文件指纹（长度+修改时间）\n"
    "private var ownWatchAvatarCache68: Bitmap? = null // [59v68] 本人头像解码缓存，失败也缓存 null\n"
    "\n"
    "private fun ownWatchAvatarBitmap68(context: Context): Bitmap? { // [59v68] 本人直读本机 harbox_avatar_custom.img，后端只发他人头像、不回发本人\n"
    "    return runCatching {\n"
    "        val file = File(context.filesDir, \"harbox_avatar_custom.img\")\n"
    "        if (!file.isFile || file.length() <= 0L) return@runCatching null // [59v68] 无自定义 -> 默认猫\n"
    "        val key = file.length().toString() + \":\" + file.lastModified().toString()\n"
    "        synchronized(watchAvatarBitmapCache68) {\n"
    "            if (key == ownWatchAvatarCacheKey68) return@runCatching ownWatchAvatarCache68\n"
    "        }\n"
    "        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }\n"
    "        BitmapFactory.decodeFile(file.absolutePath, bounds)\n"
    "        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return@runCatching null\n"
    "        var sample = 1\n"
    "        while (bounds.outWidth / sample > 256 || bounds.outHeight / sample > 256) { // [59v68] 采样解码，原图不全量进内存，同 62 口径\n"
    "            sample *= 2\n"
    "        }\n"
    "        val bitmap = BitmapFactory.decodeFile(\n"
    "            file.absolutePath,\n"
    "            BitmapFactory.Options().apply { inSampleSize = sample },\n"
    "        )\n"
    "        synchronized(watchAvatarBitmapCache68) {\n"
    "            ownWatchAvatarCacheKey68 = key\n"
    "            ownWatchAvatarCache68 = bitmap\n"
    "        }\n"
    "        bitmap\n"
    "    }.getOrNull()\n"
    "}\n"
    "\n"
)
OWN_BODY68 = (
    "    val context = LocalContext.current // [59v68] 本人头像读本机文件用\n"
    "    val ownAvatarKey = if (isSelf) { // [59v68] 指纹变（房内换头像）即重读本人图\n"
    "        val ownFile = File(context.filesDir, \"harbox_avatar_custom.img\")\n"
    "        ownFile.length().toString() + \":\" + ownFile.lastModified().toString()\n"
    "    } else {\n"
    "        \"\"\n"
    "    }\n"
    "    val ownBitmap = remember(isSelf, ownAvatarKey) { if (isSelf) ownWatchAvatarBitmap68(context) else null } // [59v68] 本人直读本机，不依赖后端回播\n"
    "    val remoteBitmap = remember(member.avatarHash, member.avatarData) { watchAvatarBitmap68(member) } // [59v68] 他人走 avatar 消息本体\n"
    "    val avatarBitmap = ownBitmap ?: remoteBitmap // [59v68] 本人本机图优先\n"
    "    val showDefaultCat = (isSelf && ownBitmap == null) || member.avatarData == \"default\" || member.avatarHash == \"default\" // [59v68] 本人无自定义/解码失败与他人 default 都显示默认猫，同 62 的 R.drawable.ic_cat_avatar\n"
)

MGR = "app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt"
UI = "app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
p68, m68 = load68(MGR)
q68, u68 = load68(UI)
mgr_tokens68 = ["[59v68]", "ownAvatarPayload68", "avatarCache68", "val avatarHash: String", '"avatar" -> { // [59v68]']
ui_tokens68 = ["[59v68]", "watchAvatarBitmap68", "ownWatchAvatarBitmap68", "isSelf: Boolean = false", "harbox_avatar_custom.img", "R.drawable.ic_cat_avatar", "import androidx.compose.ui.layout.ContentScale // [59v68]"]
if "[59v68]" in m68 or "[59v68]" in u68:
    if "[59v68]" not in m68 or "[59v68]" not in u68:
        die68("已有 [59v68] 但只在一边，属半成品，停手人工看")
    for tok68 in mgr_tokens68:
        if tok68 not in m68:
            die68("已有 [59v68] 但 Manager 缺 " + tok68)
    ui_old68 = ["[59v68]", "watchAvatarBitmap68", "R.drawable.ic_cat_avatar", "import androidx.compose.ui.layout.ContentScale // [59v68]"]
    for tok68 in ui_old68:
        if tok68 not in u68:
            die68("已有 [59v68] 但 Ui 缺 " + tok68)
    if all(tok68 in u68 for tok68 in ui_tokens68):
        verify_self68(u68)
        print("[59v68] 已应用（含本人本机直读），跳过 " + MGR + " / " + UI)
    elif "ownWatchAvatarBitmap68" in u68 or "isSelf" in u68:
        die68("已有 [59v68] 本人直读只做一半，停手人工看")
    else:
        # 旧 v68 终形（本人靠后端回播）：后端不回发本人，只补 Ui 本人直读，Manager 不动
        u68 = rep68(u68, "本人头像本机直读函数",
            "@Composable\n"
            "private fun WatchAvatar(\n"
            "    member: WatchMember,\n"
            "    size: androidx.compose.ui.unit.Dp,\n"
            "    showHostLabel: Boolean = false,\n"
            ") {\n",
            OWN_HELPER68 +
            "@Composable\n"
            "private fun WatchAvatar(\n"
            "    member: WatchMember,\n"
            "    size: androidx.compose.ui.unit.Dp,\n"
            "    showHostLabel: Boolean = false,\n"
            "    isSelf: Boolean = false, // [59v68] 本人头像直读本机，后端不回发本人、不靠 avatar 消息\n"
            ") {\n")
        u68 = rep68(u68, "本人头像优先本机",
            "    val avatarBitmap = remember(member.avatarHash, member.avatarData) { watchAvatarBitmap68(member) } // [59v68]\n"
            "    val showDefaultCat = member.avatarData == \"default\" || member.avatarHash == \"default\" // [59v68] 无自定义显示默认猫，同 62 的 R.drawable.ic_cat_avatar\n",
            OWN_BODY68)
        u68 = patch_calls68(u68)
        verify_self68(u68)
        save68(q68, u68, ui_tokens68 + ["watchAvatarBitmapCache68", "showDefaultCat"])
        print("[59v68] 旧终形补本人本机直读 " + UI)
else:
    # ---- Manager: imports ----
    m68 = rep68(m68, "Manager 头像 imports",
        "import android.widget.Toast\n",
        "import android.graphics.Bitmap // [59v68] 头像中心裁切重编码\n"
        "import android.graphics.BitmapFactory // [59v68] 头像采样解码\n"
        "import android.graphics.Canvas // [59v68] 透明头像压白底再转 JPEG\n"
        "import android.util.Base64 // [59v68] 头像 base64\n"
        "import android.widget.Toast\n"
        "import java.io.ByteArrayOutputStream // [59v68]\n"
        "import java.io.File // [59v68] 读 filesDir/harbox_avatar_custom.img\n")
    # ---- Manager: WatchMember 头像字段 ----
    m68 = rep68(m68, "WatchMember 头像字段",
        "    val dnd: Boolean = false, // [59v53] 勿扰只自己可见：保留字段恒 false，不再广播/解析对方勿扰\n",
        "    val dnd: Boolean = false, // [59v53] 勿扰只自己可见：保留字段恒 false，不再广播/解析对方勿扰\n"
        "    val avatarHash: String = \"\", // [59v68] 状态广播只带 hash，图片本体走 avatar 消息\n"
        "    val avatarData: String = \"\", // [59v68] base64 小图或 default；空=未收到/旧后端，回落首字\n")
    # ---- Manager: 头像缓存 ----
    m68 = rep68(m68, "Manager 头像缓存变量",
        "    @Volatile private var lastBlockToastAt = 0L\n",
        "    @Volatile private var lastBlockToastAt = 0L\n"
        "    private val avatarCache68 = mutableMapOf<String, String>() // [59v68] avatarHash -> base64/default，只在主线程消息处理里读写\n"
        "    @Volatile private var ownAvatarCacheKey68 = \"\" // [59v68] 本机头像文件指纹（长度+修改时间）\n"
        "    @Volatile private var ownAvatarCacheValue68 = \"default\" // [59v68] 本机头像编码缓存，重连不重复编码\n")
    # ---- Manager: join 带 avatar（onOpen 单点注入）----
    m68 = rep68(m68, "join 带 avatar",
        "            override fun onOpen(webSocket: WebSocket, response: Response) {\n"
        "                if (generation != socketGeneration) return\n"
        "                webSocket.send(joinPayload.toString())\n"
        "            }\n",
        "            override fun onOpen(webSocket: WebSocket, response: Response) {\n"
        "                if (generation != socketGeneration) return\n"
        "                // [59v68] 进房/重连统一在发 join 前带头像：onOpen 在 OkHttp 线程，读图重编码不卡主线程；建房/加入/恢复/重连四路共用此点\n"
        "                runCatching { joinPayload.put(\"avatar\", ownAvatarPayload68(appContext)) }\n"
        "                webSocket.send(joinPayload.toString())\n"
        "            }\n")
    # ---- Manager: avatar 本体消息 ----
    m68 = rep68(m68, "avatar 消息分支",
        "            \"room.member_updated\" -> {\n",
        "            \"avatar\" -> { // [59v68] 图片本体单独消息：memberId/avatarHash/avatar(base64 或 default)\n"
        "                val avatarMemberId = json.optStringClean(\"memberId\")\n"
        "                val avatarHash = json.optStringClean(\"avatarHash\")\n"
        "                val avatarData = json.optStringClean(\"avatar\")\n"
        "                // [59v68] 本体上限约 48KB 原图（base64 约 64K 字符），超限/空直接忽略，回落首字不崩\n"
        "                if (avatarMemberId.isNotEmpty() && avatarData.isNotEmpty() && avatarData.length <= 65_536) {\n"
        "                    if (avatarHash.isNotEmpty()) {\n"
        "                        if (avatarCache68.size > 64) avatarCache68.clear()\n"
        "                        avatarCache68[avatarHash] = avatarData\n"
        "                    }\n"
        "                    _state.update { current ->\n"
        "                        current.copy(\n"
        "                            members = current.members.map { member ->\n"
        "                                if (member.memberId == avatarMemberId) {\n"
        "                                    member.copy(avatarHash = avatarHash, avatarData = avatarData)\n"
        "                                } else {\n"
        "                                    member\n"
        "                                }\n"
        "                            },\n"
        "                        )\n"
        "                    }\n"
        "                }\n"
        "            }\n"
        "            \"room.member_updated\" -> {\n")
    # ---- Manager: parseMember 解析 avatarHash + 缓存本体 ----
    m68 = rep68(m68, "parseMember 头像",
        "    private fun parseMember(json: JSONObject): WatchMember {\n"
        "        val status = json.optJSONObject(\"status\")\n"
        "        return WatchMember(\n"
        "            memberId = json.optStringClean(\"memberId\"),\n"
        "            nickname = json.optStringClean(\"nickname\").ifEmpty { \"观众\" },\n"
        "            isOwner = json.optBoolean(\"isOwner\", false),\n"
        "            online = json.optBoolean(\"online\", false),\n"
        "            ready = status?.optBoolean(\"ready\", false) ?: false,\n"
        "            buffering = status?.optBoolean(\"buffering\", false) ?: false,\n"
        "            positionMs = status?.optLong(\"positionMs\", 0L) ?: 0L,\n"
        "            durationMs = status?.optLong(\"durationMs\", 0L) ?: 0L,\n"
        "            error = status?.optStringClean(\"error\")?.ifEmpty { null },\n"
        "            dnd = false, // [59v53] 勿扰只自己可见：不再解析对方 member.status 里的 dnd，旧版发来的也忽略\n"
        "        )\n"
        "    }\n",
        "    private fun parseMember(json: JSONObject): WatchMember {\n"
        "        val status = json.optJSONObject(\"status\")\n"
        "        val avatarHash = json.optStringClean(\"avatarHash\") // [59v68] 状态只带 hash，旧后端无此字段为空、回落首字\n"
        "            .ifEmpty { status?.optStringClean(\"avatarHash\").orEmpty() }\n"
        "        return WatchMember(\n"
        "            memberId = json.optStringClean(\"memberId\"),\n"
        "            nickname = json.optStringClean(\"nickname\").ifEmpty { \"观众\" },\n"
        "            isOwner = json.optBoolean(\"isOwner\", false),\n"
        "            online = json.optBoolean(\"online\", false),\n"
        "            ready = status?.optBoolean(\"ready\", false) ?: false,\n"
        "            buffering = status?.optBoolean(\"buffering\", false) ?: false,\n"
        "            positionMs = status?.optLong(\"positionMs\", 0L) ?: 0L,\n"
        "            durationMs = status?.optLong(\"durationMs\", 0L) ?: 0L,\n"
        "            error = status?.optStringClean(\"error\")?.ifEmpty { null },\n"
        "            dnd = false, // [59v53] 勿扰只自己可见：不再解析对方 member.status 里的 dnd，旧版发来的也忽略\n"
        "            avatarHash = avatarHash, // [59v68]\n"
        "            avatarData = if (avatarHash.isEmpty()) \"\" else avatarCache68[avatarHash].orEmpty(), // [59v68] 本体已到走缓存，未到先首字、avatar 消息到后补上\n"
        "        )\n"
        "    }\n")
    # ---- Manager: 本机头像编码 ----
    m68 = rep68(m68, "本机头像编码函数",
        "    private fun joinPayload(resume: Boolean): JSONObject {\n",
        "    // [59v68] 本机头像 -> 96x96 JPEG base64（≤约12KB）；无自定义/解码失败传 default。\n"
        "    // [59v68] 绝不传原图：bounds+采样解码（原图再大也不全量进内存），中心裁切后重编码，EXIF 随重编码剥掉。\n"
        "    private fun ownAvatarPayload68(context: Context): String {\n"
        "        return runCatching {\n"
        "            val file = File(context.filesDir, \"harbox_avatar_custom.img\")\n"
        "            if (!file.isFile || file.length() <= 0L) return@runCatching \"default\"\n"
        "            val cacheKey = file.length().toString() + \":\" + file.lastModified().toString()\n"
        "            if (cacheKey == ownAvatarCacheKey68) return@runCatching ownAvatarCacheValue68\n"
        "            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }\n"
        "            BitmapFactory.decodeFile(file.absolutePath, bounds)\n"
        "            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return@runCatching \"default\"\n"
        "            var sample = 1\n"
        "            while (bounds.outWidth / (sample * 2) >= 96 && bounds.outHeight / (sample * 2) >= 96) {\n"
        "                sample *= 2\n"
        "            }\n"
        "            val decoded = BitmapFactory.decodeFile(\n"
        "                file.absolutePath,\n"
        "                BitmapFactory.Options().apply { inSampleSize = sample },\n"
        "            ) ?: return@runCatching \"default\"\n"
        "            val side = minOf(decoded.width, decoded.height)\n"
        "            val cropped = Bitmap.createBitmap(\n"
        "                decoded,\n"
        "                (decoded.width - side) / 2,\n"
        "                (decoded.height - side) / 2,\n"
        "                side,\n"
        "                side,\n"
        "            )\n"
        "            val scaled = Bitmap.createScaledBitmap(cropped, 96, 96, true)\n"
        "            val flat = Bitmap.createBitmap(96, 96, Bitmap.Config.ARGB_8888) // [59v68] 透明图压白底，JPEG 无透明通道防变黑\n"
        "            Canvas(flat).apply {\n"
        "                drawColor(android.graphics.Color.WHITE)\n"
        "                drawBitmap(scaled, 0f, 0f, null)\n"
        "            }\n"
        "            var bytes = ByteArray(0)\n"
        "            for (quality in listOf(80, 65, 50, 35, 25)) {\n"
        "                val out = ByteArrayOutputStream()\n"
        "                flat.compress(Bitmap.CompressFormat.JPEG, quality, out)\n"
        "                bytes = out.toByteArray()\n"
        "                if (bytes.size <= 12 * 1024) break\n"
        "            }\n"
        "            flat.recycle()\n"
        "            if (scaled !== cropped) scaled.recycle()\n"
        "            if (cropped !== decoded) cropped.recycle()\n"
        "            decoded.recycle()\n"
        "            val payload = Base64.encodeToString(bytes, Base64.NO_WRAP)\n"
        "            ownAvatarCacheKey68 = cacheKey\n"
        "            ownAvatarCacheValue68 = payload\n"
        "            payload\n"
        "        }.getOrDefault(\"default\")\n"
        "    }\n"
        "\n"
        "    private fun joinPayload(resume: Boolean): JSONObject {\n")
    # ---- Ui: imports ----
    u68 = rep68(u68, "Ui 头像 imports",
        "import androidx.compose.ui.graphics.asImageBitmap // [59v48] 彩蛋抠字\n",
        "import android.graphics.Bitmap // [59v68] 头像解码缓存类型\n"
        "import androidx.compose.ui.graphics.asImageBitmap // [59v48] 彩蛋抠字\n"
        "import androidx.compose.ui.layout.ContentScale // [59v68] 真头像圆裁填充\n")
    # ---- Ui: WatchAvatar 真头像优先 ----
    u68 = rep68(u68, "WatchAvatar 真头像",
        "@Composable\n"
        "private fun WatchAvatar(\n"
        "    member: WatchMember,\n"
        "    size: androidx.compose.ui.unit.Dp,\n"
        "    showHostLabel: Boolean = false,\n"
        ") {\n"
        "    val palette = listOf(\n"
        "        MaterialTheme.colorScheme.primary,\n"
        "        MaterialTheme.colorScheme.secondary,\n"
        "        MaterialTheme.colorScheme.tertiary,\n"
        "        MaterialTheme.colorScheme.error,\n"
        "        MaterialTheme.colorScheme.primaryContainer,\n"
        "        MaterialTheme.colorScheme.secondaryContainer,\n"
        "        MaterialTheme.colorScheme.tertiaryContainer,\n"
        "        MaterialTheme.colorScheme.errorContainer,\n"
        "    )\n"
        "    val seed = kotlin.math.abs((member.memberId + member.nickname).hashCode())\n"
        "    val background = if (member.isOwner) {\n"
        "        MaterialTheme.colorScheme.primary\n"
        "    } else {\n"
        "        palette[seed % palette.size]\n"
        "    }.copy(alpha = if (member.online) 0.92f else 0.45f)\n"
        "    Box(\n"
        "        modifier = Modifier\n"
        "            .size(size)\n"
        "            .clip(CircleShape)\n"
        "            .background(background)\n"
        "            .border(1.dp, Color.White.copy(alpha = 0.72f), CircleShape),\n"
        "        contentAlignment = Alignment.Center,\n"
        "    ) {\n"
        "        Text(\n"
        "            text = member.nickname.trim().firstOrNull()?.toString() ?: \"客\",\n"
        "            color = Color.White,\n"
        "            style = if (size >= 40.dp) {\n"
        "                MaterialTheme.typography.titleMedium\n"
        "            } else {\n"
        "                MaterialTheme.typography.labelLarge\n"
        "            },\n"
        "            fontWeight = FontWeight.SemiBold,\n"
        "            maxLines = 1,\n"
        "        )\n",
        "private val watchAvatarBitmapCache68 = mutableMapOf<String, Bitmap?>() // [59v68] 按 avatarHash 缓存解码结果，失败也缓存 null 防反复解码\n"
        "\n"
        "private fun watchAvatarBitmap68(member: WatchMember): Bitmap? { // [59v68] base64 解码，失败回落首字\n"
        "    val data = member.avatarData\n"
        "    if (data.isEmpty() || data == \"default\") return null\n"
        "    val key = member.avatarHash.ifEmpty { data.hashCode().toString() }\n"
        "    synchronized(watchAvatarBitmapCache68) {\n"
        "        if (watchAvatarBitmapCache68.containsKey(key)) return watchAvatarBitmapCache68[key]\n"
        "    }\n"
        "    val bitmap = runCatching {\n"
        "        val bytes = Base64.decode(data, Base64.DEFAULT)\n"
        "        BitmapFactory.decodeByteArray(bytes, 0, bytes.size)\n"
        "    }.getOrNull()\n"
        "    synchronized(watchAvatarBitmapCache68) {\n"
        "        if (watchAvatarBitmapCache68.size > 32) watchAvatarBitmapCache68.clear()\n"
        "        watchAvatarBitmapCache68[key] = bitmap\n"
        "    }\n"
        "    return bitmap\n"
        "}\n"
        "\n"
        + OWN_HELPER68 +
        "@Composable\n"
        "private fun WatchAvatar(\n"
        "    member: WatchMember,\n"
        "    size: androidx.compose.ui.unit.Dp,\n"
        "    showHostLabel: Boolean = false,\n"
        "    isSelf: Boolean = false, // [59v68] 本人头像直读本机，后端不回发本人、不靠 avatar 消息\n"
        ") {\n"
        "    val palette = listOf(\n"
        "        MaterialTheme.colorScheme.primary,\n"
        "        MaterialTheme.colorScheme.secondary,\n"
        "        MaterialTheme.colorScheme.tertiary,\n"
        "        MaterialTheme.colorScheme.error,\n"
        "        MaterialTheme.colorScheme.primaryContainer,\n"
        "        MaterialTheme.colorScheme.secondaryContainer,\n"
        "        MaterialTheme.colorScheme.tertiaryContainer,\n"
        "        MaterialTheme.colorScheme.errorContainer,\n"
        "    )\n"
        "    val seed = kotlin.math.abs((member.memberId + member.nickname).hashCode())\n"
        "    val background = if (member.isOwner) {\n"
        "        MaterialTheme.colorScheme.primary\n"
        "    } else {\n"
        "        palette[seed % palette.size]\n"
        "    }.copy(alpha = if (member.online) 0.92f else 0.45f)\n"
        + OWN_BODY68 +
        "    Box(\n"
        "        modifier = Modifier\n"
        "            .size(size)\n"
        "            .clip(CircleShape)\n"
        "            .background(background)\n"
        "            .border(1.dp, Color.White.copy(alpha = 0.72f), CircleShape),\n"
        "        contentAlignment = Alignment.Center,\n"
        "    ) {\n"
        "        when {\n"
        "            avatarBitmap != null -> Image( // [59v68] 真头像优先圆裁，离线变淡\n"
        "                bitmap = avatarBitmap.asImageBitmap(),\n"
        "                contentDescription = null,\n"
        "                contentScale = ContentScale.Crop,\n"
        "                modifier = Modifier.fillMaxSize().alpha(if (member.online) 1f else 0.45f),\n"
        "            )\n"
        "            showDefaultCat -> Image( // [59v68] 默认猫，离线变淡\n"
        "                painter = painterResource(R.drawable.ic_cat_avatar),\n"
        "                contentDescription = null,\n"
        "                contentScale = ContentScale.Crop,\n"
        "                modifier = Modifier.fillMaxSize().alpha(if (member.online) 1f else 0.45f),\n"
        "            )\n"
        "            else -> Text( // [59v68] 未收到本体/解码失败/旧后端回落彩色首字\n"
        "                text = member.nickname.trim().firstOrNull()?.toString() ?: \"客\",\n"
        "                color = Color.White,\n"
        "                style = if (size >= 40.dp) {\n"
        "                    MaterialTheme.typography.titleMedium\n"
        "                } else {\n"
        "                    MaterialTheme.typography.labelLarge\n"
        "                },\n"
        "                fontWeight = FontWeight.SemiBold,\n"
        "                maxLines = 1,\n"
        "            )\n"
        "        }\n")
    save68(p68, m68, mgr_tokens68 + ["harbox_avatar_custom.img", "joinPayload.put(\"avatar\""])
    print("[59v68] patched manager " + MGR)
    u68 = patch_calls68(u68)
    verify_self68(u68)
    save68(q68, u68, ui_tokens68 + ["watchAvatarBitmapCache68", "showDefaultCat"])
    print("[59v68] patched ui " + UI)
print("[59v68] manager+ui OK")
print("[59v68] OK")
PYEOF68

# === 59 v69 UI 写死色批3：onDark/小条token/头像配对/scrim单源/删死配色 ===
python3 - <<'PYEOF69'
import os, sys
UI = "avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt"
def die69(m):
    print("[59v69] ERROR " + m, file=sys.stderr); sys.exit(1)
if not os.path.isfile(UI):
    die69("missing " + UI)
u69 = open(UI, encoding="utf-8").read()
TOKENS69 = ["[59v69]", "WatchScrim69", "WatchScrimStrong69", "WatchOnDark69",
            "onDark: Boolean = false", "onDark = true", "pair.second",
            "color = MaterialTheme.colorScheme.surfaceContainerHigh, // [59v69]"]
GONE69 = ["Color.Black.copy(alpha = 0.48f)", "Color.Black.copy(alpha = 0.42f)",
          "Color.Black.copy(alpha = 0.50f)", "Color.Black.copy(alpha = 0.66f)",
          "else 0.20f", "overlay: Boolean = false, // [59v45]",
          "overlay = true, // [59v45]"]
if "[59v69]" in u69:
    for t in TOKENS69:
        if t not in u69:
            die69("已有 [59v69] 但缺 " + t)
    for g in GONE69:
        if g in u69:
            die69("已有 [59v69] 但仍有 " + g)
    print("[59v69] 已应用，跳过 " + UI)
else:
    # (旧, 新, 期望次数) 全部计数核对后才写文件，全有全无
    R69 = [
        # 1) scrim/onDark 单源常量，插在 WatchAvatar 前
        ("@Composable\nprivate fun WatchAvatar(\n",
         "// [59v69] 浮层 scrim 单源：压视频黑底只两档（0.55/0.62，白字亮帧对比约 4.7/5.9），\n"
         "// 成员行 onDark 与浮层白字共用此组，禁再散写 Color.Black.copy(alpha=…)\n"
         "private val WatchScrim69 = Color.Black.copy(alpha = 0.55f)\n"
         "private val WatchScrimStrong69 = Color.Black.copy(alpha = 0.62f)\n"
         "private val WatchOnDark69 = Color.White\n"
         "private val WatchOnDarkMuted69 = Color.White.copy(alpha = 0.72f)\n"
         "private val WatchOnDarkError69 = Color(0xFFFF8A80)\n"
         "\n"
         "@Composable\nprivate fun WatchAvatar(\n", 1),
        # 2) 头像底字配对表：底色与字色成对走 token，浅色 Container 不再白字
        ("    val palette = listOf(\n"
         "        MaterialTheme.colorScheme.primary,\n"
         "        MaterialTheme.colorScheme.secondary,\n"
         "        MaterialTheme.colorScheme.tertiary,\n"
         "        MaterialTheme.colorScheme.error,\n"
         "        MaterialTheme.colorScheme.primaryContainer,\n"
         "        MaterialTheme.colorScheme.secondaryContainer,\n"
         "        MaterialTheme.colorScheme.tertiaryContainer,\n"
         "        MaterialTheme.colorScheme.errorContainer,\n"
         "    )\n"
         "    val seed = kotlin.math.abs((member.memberId + member.nickname).hashCode())\n"
         "    val background = if (member.isOwner) {\n"
         "        MaterialTheme.colorScheme.primary\n"
         "    } else {\n"
         "        palette[seed % palette.size]\n"
         "    }.copy(alpha = if (member.online) 0.92f else 0.45f)\n",
         "    val scheme69 = MaterialTheme.colorScheme // [59v69] 底字配对：Container 底配 on*Container 字\n"
         "    val palette = listOf(\n"
         "        scheme69.primary to scheme69.onPrimary,\n"
         "        scheme69.secondary to scheme69.onSecondary,\n"
         "        scheme69.tertiary to scheme69.onTertiary,\n"
         "        scheme69.error to scheme69.onError,\n"
         "        scheme69.primaryContainer to scheme69.onPrimaryContainer,\n"
         "        scheme69.secondaryContainer to scheme69.onSecondaryContainer,\n"
         "        scheme69.tertiaryContainer to scheme69.onTertiaryContainer,\n"
         "        scheme69.errorContainer to scheme69.onErrorContainer,\n"
         "    )\n"
         "    val seed = kotlin.math.abs((member.memberId + member.nickname).hashCode())\n"
         "    val pair = if (member.isOwner) {\n"
         "        scheme69.primary to scheme69.onPrimary\n"
         "    } else {\n"
         "        palette[seed % palette.size]\n"
         "    }\n"
         "    val background = pair.first.copy(alpha = if (member.online) 0.92f else 0.45f)\n", 1),
        ("                color = Color.White,\n"
         "                style = if (size >= 40.dp) {\n",
         "                color = pair.second, // [59v69] 首字跟底色配对，不再写死白\n"
         "                style = if (size >= 40.dp) {\n", 1),
        # 房主标签走 scrim 单源
        ("                    .background(Color.Black.copy(alpha = 0.66f))\n",
         "                    .background(WatchScrimStrong69) // [59v69]\n", 1),
        # 3) 成员列表/行 overlay -> onDark（语义即黑底白字），空列表字补 onDark
        ("    overlay: Boolean = false, // [59v45] 全屏黑卡白字分支\n",
         "    onDark: Boolean = false, // [59v45][59v69] 全屏黑卡白字分支，参数改名 onDark\n", 2),
        ("                        overlay = true, // [59v45] 黑卡白字\n",
         "                        onDark = true, // [59v45][59v69] 黑卡白字\n", 1),
        ("            WatchMemberRow(state = state, member = member, enabled = enabled, onSchedule = onSchedule, overlay = overlay) // [59v41][59v43][59v45]\n",
         "            WatchMemberRow(state = state, member = member, enabled = enabled, onSchedule = onSchedule, onDark = onDark) // [59v41][59v43][59v45][59v69]\n", 1),
        ("        contentPadding = androidx.compose.foundation.layout.PaddingValues(if (overlay) 8.dp else 16.dp), // [59v45] 黑卡内边距收小，首位成员按钮不被腰斩\n",
         "        contentPadding = androidx.compose.foundation.layout.PaddingValues(if (onDark) 8.dp else 16.dp), // [59v45][59v69] 黑卡内边距收小，首位成员按钮不被腰斩\n", 1),
        ("        verticalArrangement = Arrangement.spacedBy(if (overlay) 6.dp else 10.dp),\n",
         "        verticalArrangement = Arrangement.spacedBy(if (onDark) 6.dp else 10.dp), // [59v69]\n", 1),
        ("                    text = \"暂无成员信息，点刷新或稍等连接\",\n"
         "                    color = MaterialTheme.colorScheme.onSurfaceVariant,\n",
         "                    text = \"暂无成员信息，点刷新或稍等连接\",\n"
         "                    color = if (onDark) WatchOnDarkMuted69 else MaterialTheme.colorScheme.onSurfaceVariant, // [59v69] 黑卡空列表不再灰字压黑底\n", 1),
        ("                color = if (overlay) Color.White else MaterialTheme.colorScheme.onSurface, // [59v45] 全屏黑卡白字\n",
         "                color = if (onDark) WatchOnDark69 else MaterialTheme.colorScheme.onSurface, // [59v45][59v69] 全屏黑卡白字\n", 1),
        ("                    color = if (overlay) Color(0xFFFF8A80) else MaterialTheme.colorScheme.error, // [59v45]\n",
         "                    color = if (onDark) WatchOnDarkError69 else MaterialTheme.colorScheme.error, // [59v45][59v69]\n", 1),
        ("                color = if (overlay) Color.White.copy(alpha = 0.72f) else if (member.error.isNullOrEmpty()) { // [59v45] 全屏黑卡白字\n",
         "                color = if (onDark) {\n"
         "                    if (member.error.isNullOrEmpty()) WatchOnDarkMuted69 else WatchOnDarkError69 // [59v69] 黑卡上错误状态仍显红\n"
         "                } else if (member.error.isNullOrEmpty()) { // [59v45][59v69] 全屏黑卡白字\n", 1),
        ("color = if (overlay) Color.White else Color.Unspecified",
         "color = if (onDark) WatchOnDark69 else Color.Unspecified", 4),
        # 4) 小条改 token：不压视频，跟主题深浅
        ("    Surface(\n"
         "        color = Color.Black.copy(alpha = 0.38f),\n"
         "        contentColor = Color.White,\n"
         "        shape = RoundedCornerShape(13.dp),\n",
         "    Surface(\n"
         "        color = MaterialTheme.colorScheme.surfaceContainerHigh, // [59v69] 小条不压视频，走 token 跟主题\n"
         "        contentColor = MaterialTheme.colorScheme.onSurface,\n"
         "        shape = RoundedCornerShape(13.dp),\n"
         "        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.65f)), // [59v69] 浅色下与页底分得开\n", 1),
        ("                tint = Color.White,\n"
         "                modifier = Modifier.size(14.dp),\n",
         "                tint = MaterialTheme.colorScheme.onSurface, // [59v69]\n"
         "                modifier = Modifier.size(14.dp),\n", 1),
        # 5) 浮层 scrim 单源化 + 偏淡档抬到 0.55（气泡已 0.55 只换单源，胶囊 0.20 抬档）
        ("                color = Color.Black.copy(alpha = 0.48f),\n",
         "                color = WatchScrim69, // [59v69] 0.48 抬到单源 0.55\n", 1),
        ("                        .background(Color.Black.copy(alpha = 0.48f))\n",
         "                        .background(WatchScrim69) // [59v69] 0.48 抬到单源 0.55\n", 1),
        ("                color = Color.Black.copy(alpha = 0.62f),\n",
         "                color = WatchScrimStrong69, // [59v69]\n", 1),
        ("                    containerColor = Color.Black.copy(alpha = 0.55f), // [59v44] 黑卡底色 0.88 -> 0.55，字仍可读、不挡画面\n",
         "                    containerColor = WatchScrim69, // [59v44][59v69] 黑卡底色单源 0.55，字仍可读、不挡画面\n", 1),
        ("                overlay -> Color.Black.copy(alpha = 0.55f) // [59v46] 全屏亮视频上系统气泡再加深，白字对比度 4.74 达标\n",
         "                overlay -> WatchScrim69 // [59v46][59v69] 全屏亮视频气泡单源 0.55，白字对比度 4.74 达标\n", 1),
        ("                    color = Color.Black.copy(alpha = 0.50f),\n",
         "                    color = WatchScrim69, // [59v69] 0.50 抬到单源 0.55\n", 2),
        ("                    color = Color.Black.copy(alpha = if (recording) 0.38f else 0.20f),\n",
         "                    color = if (recording) WatchScrimStrong69 else WatchScrim69, // [59v69] 胶囊 0.20 亮帧白字约 1.7:1，抬单源 0.55\n", 1),
        ("                            .background(Color.Black.copy(alpha = 0.42f))\n",
         "                            .background(WatchScrim69) // [59v69] 0.42 抬到单源 0.55\n", 1),
        ("                        focusedContainerColor = Color.Black.copy(alpha = 0.42f),\n"
         "                        unfocusedContainerColor = Color.Black.copy(alpha = 0.42f),\n",
         "                        focusedContainerColor = WatchScrim69, // [59v69] 0.42 抬到单源 0.55\n"
         "                        unfocusedContainerColor = WatchScrim69, // [59v69]\n", 1),
        ("            overlay -> Color.Black.copy(alpha = 0.42f)\n",
         "            overlay -> WatchScrim69 // [59v69] 按住说话 0.42 抬到单源 0.55\n", 1),
        # 6) 死配色：昵称行只在 !overlay 渲染，overlay 白字分支永假，删
        ("                        color = if (overlay) {\n"
         "                            Color.White.copy(alpha = 0.78f)\n"
         "                        } else {\n"
         "                            MaterialTheme.colorScheme.onSurfaceVariant\n"
         "                        },\n",
         "                        color = MaterialTheme.colorScheme.onSurfaceVariant, // [59v69] 删死配色：此行只在 !overlay 渲染\n", 1),
    ]
    out69 = u69
    for old69, new69, cnt69 in R69:
        found69 = out69.count(old69)
        if found69 != cnt69:
            die69("锚点计数不符 期望 %d 实际 %d: %r" % (cnt69, found69, old69[:80]))
        out69 = out69.replace(old69, new69)
    for t in TOKENS69:
        if t not in out69:
            die69("补丁后缺 " + t)
    for g in GONE69:
        if g in out69:
            die69("补丁后仍有 " + g)
    with open(UI, "w", encoding="utf-8", newline="\n") as f69:
        f69.write(out69)
    print("[59v69] patched ui " + UI)
print("[59v69] ui OK")
print("[59v69] OK")
PYEOF69

# === 59 v70 第2批B客户端：退房不撤已确认提醒/房内pendingCancel等ack广播/断线不清理/房外诚实文案/快照同房终态纠正缺失不清/nudge限流持久/公开房失败不清表/按钮防重离线禁用/通知权限申请一次/待领24h过滤/mediaSession甲(59侧) ===
python3 - <<'PYEOF70'
import os, sys
PAIRS70 = {'avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt': [('    val appointmentSchedule: WatchSchedule? = null, // [59v46] 本机持久化的已确认约定，退出房间后仍可为它建约定房\n', '    val appointmentSchedule: WatchSchedule? = null, // [59v46] 本机持久化的已确认约定，退出房间后仍可为它建约定房\n    val pendingScheduleActions70: Set<String> = emptySet(), // [59v70] "confirm:<id>"/"decline:<id>"/"cancel:<id>"，ack/广播/超时/错误释放，按钮防重\n    val pendingNudgeTargets70: Set<String> = emptySet(), // [59v70] 待 ack 的拍一拍目标，按钮防重\n'), ('    private const val KEY_EGG_ARRIVED = "egg_arrived_" // [59v48] 到时间彩蛋已弹过\n', '    private const val KEY_EGG_ARRIVED = "egg_arrived_" // [59v48] 到时间彩蛋已弹过\n    private const val KEY_NUDGE_SENT70 = "nudge_sent_at_" // [59v70] 拍一拍限流落盘：memberId -> 发送时间，退房/重启不清\n'), ('    private val pendingNudgeRequests = mutableMapOf<String, Pair<String, Long>>() // [59v45] 待 ack 的拍一拍：requestId 映射目标与发送时间\n', '    private val pendingNudgeRequests = mutableMapOf<String, Pair<String, Long>>() // [59v45] 待 ack 的拍一拍：requestId 映射目标与发送时间\n    private val pendingScheduleRequests70 = mutableMapOf<String, String>() // [59v70] 约定动作待 ack：requestId -> "cancel:<id>" 等\n'), ('            loadAppointmentSchedule(ctx) // [59v46] 读回已确认约定，入口页可为它建约定房\n', '            loadAppointmentSchedule(ctx) // [59v46] 读回已确认约定，入口页可为它建约定房\n            loadNudgeSent70(ctx) // [59v70] 读回拍一拍限流时间，重启 5 秒内仍拦\n'), ('    fun sendNudge(targetMemberId: String): Boolean {\n        if (targetMemberId.isEmpty() || targetMemberId == _state.value.selfId) return false\n        if (!_state.value.connected) return false\n        val nowMs = System.currentTimeMillis()\n        val last = nudgeSentAt[targetMemberId] ?: 0L\n        if (nowMs - last < 5000L) {\n            _state.update { it.copy(chatError = "拍一拍太快了，5 秒后再试") }\n            return false\n        }\n        nudgeSentAt[targetMemberId] = nowMs\n        val requestId = nextRequestId("nudge")\n        pendingNudgeRequests[requestId] = Pair(targetMemberId, nowMs)\n        send(JSONObject().put("type", "room.nudge").put("targetMemberId", targetMemberId).put("requestId", requestId))\n        return true\n    }\n', '    fun sendNudge(targetMemberId: String): Boolean {\n        if (targetMemberId.isEmpty() || targetMemberId == _state.value.selfId) return false\n        if (!_state.value.connected) return false // [59v70] 离线不发，按钮侧同步禁用\n        if (targetMemberId in _state.value.pendingNudgeTargets70) return false // [59v70] 连点只发一次，ack/错误/超时释放\n        AppContextHolder.context()?.let { loadNudgeSent70(it) } // [59v70] 限流以落盘为准，退房/重启不清\n        val nowMs = System.currentTimeMillis()\n        val last = nudgeSentAt[targetMemberId] ?: 0L\n        if (nowMs - last < 5000L) {\n            _state.update { it.copy(chatError = "拍一拍太快了，5 秒后再试") }\n            return false\n        }\n        nudgeSentAt[targetMemberId] = nowMs\n        persistNudgeSent70(targetMemberId, nowMs) // [59v70]\n        val requestId = nextRequestId("nudge")\n        pendingNudgeRequests[requestId] = Pair(targetMemberId, nowMs)\n        _state.update { it.copy(pendingNudgeTargets70 = it.pendingNudgeTargets70 + targetMemberId) } // [59v70]\n        send(JSONObject().put("type", "room.nudge").put("targetMemberId", targetMemberId).put("requestId", requestId))\n        scope.launch { // [59v70] ack/错误都没回来时超时释放，不永久禁用\n            delay(10_000L)\n            if (pendingNudgeRequests.remove(requestId) != null) {\n                _state.update { it.copy(pendingNudgeTargets70 = it.pendingNudgeTargets70 - targetMemberId) }\n            }\n        }\n        return true\n    }\n\n    private fun loadNudgeSent70(context: Context) { // [59v70] 读回落盘限流，过期条目顺手清\n        val nowMs = System.currentTimeMillis()\n        val editor = prefs(context).edit()\n        var dirty = false\n        for ((key, value) in prefs(context).all) {\n            if (!key.startsWith(KEY_NUDGE_SENT70)) continue\n            val atMs = (value as? Long) ?: continue\n            if (nowMs - atMs > 60_000L) {\n                editor.remove(key)\n                dirty = true\n            } else {\n                nudgeSentAt[key.removePrefix(KEY_NUDGE_SENT70)] = atMs\n            }\n        }\n        if (dirty) editor.apply()\n    }\n\n    private fun persistNudgeSent70(targetMemberId: String, nowMs: Long) { // [59v70] 发送即落盘\n        val ctx = AppContextHolder.context() ?: return\n        prefs(ctx).edit().putLong(KEY_NUDGE_SENT70 + targetMemberId, nowMs).apply()\n    }\n'), ('    fun confirmSchedule(scheduleId: String) {\n        if (scheduleId.isEmpty()) return\n        send(JSONObject().put("type", "room.schedule_confirm").put("scheduleId", scheduleId))\n    }\n\n    fun declineSchedule(scheduleId: String) {\n        if (scheduleId.isEmpty()) return\n        send(JSONObject().put("type", "room.schedule_decline").put("scheduleId", scheduleId))\n    }\n\n    fun cancelSchedule(scheduleId: String) {\n        if (scheduleId.isEmpty()) return\n        send(JSONObject().put("type", "room.schedule_cancel").put("scheduleId", scheduleId))\n    }\n\n    fun cancelAppointment(context: Context, scheduleId: String) { // [59v63] 已约弹窗爽约：复用 v43 cancelSchedule 发服务端 + v46 clearAppointmentSchedule 清本机持久化 + v43 cancelReminder 撤本地提醒；未进房时 socket 为空、send 本就是空操作，本地照样清、提醒照样撤\n        if (scheduleId.isEmpty()) return\n        cancelSchedule(scheduleId)\n        val appContext = context.applicationContext\n        if (scheduleId == _state.value.appointmentSchedule?.id) clearAppointmentSchedule(appContext)\n        cancelReminder(appContext, scheduleId)\n        if (_state.value.easterEgg?.scheduleId == scheduleId) _state.update { it.copy(easterEgg = null, pendingEasterEggs = it.pendingEasterEggs.filter { queued -> queued.scheduleId != scheduleId }) } // [59v50] 同约定彩蛋收起，广播到了同逻辑再跑一次、幂等\n    }\n', '    // [59v70] 约定动作统一 pending：离线不发不清理、连点只发一次、ack/广播/错误/10 秒超时释放。\n    // 取消的本机清理（持久化/提醒/彩蛋）只在 ack 或 cancelled 广播确认后做，不假成功。\n    private fun sendScheduleAction70(action: String, type: String, scheduleId: String): Boolean {\n        if (scheduleId.isEmpty()) return false\n        if (!_state.value.connected) {\n            _state.update { it.copy(chatError = "未连接，操作未发送，连上再试") } // [59v70] 断线不清理、明说未发送\n            return false\n        }\n        val key = action + ":" + scheduleId\n        if (key in _state.value.pendingScheduleActions70) return false // [59v70] 防重\n        val requestId = nextRequestId("sched")\n        pendingScheduleRequests70[requestId] = key\n        _state.update { it.copy(pendingScheduleActions70 = it.pendingScheduleActions70 + key) }\n        send(JSONObject().put("type", type).put("scheduleId", scheduleId).put("requestId", requestId))\n        scope.launch {\n            delay(10_000L)\n            if (pendingScheduleRequests70.remove(requestId) != null) {\n                releaseScheduleAction70(key)\n                _state.update { it.copy(chatError = if (action == "cancel") "取消未确认，请检查连接后重试" else "操作未确认，请重试") } // [59v70] 超时不清本机\n            }\n        }\n        return true\n    }\n\n    private fun releaseScheduleAction70(key: String) { // [59v70]\n        _state.update { it.copy(pendingScheduleActions70 = it.pendingScheduleActions70 - key) }\n    }\n\n    private fun releaseScheduleActionsFor70(scheduleId: String) { // [59v70] 广播/快照终态释放该约定的全部 pending\n        val keys = setOf("confirm:" + scheduleId, "decline:" + scheduleId, "cancel:" + scheduleId)\n        pendingScheduleRequests70.entries.removeAll { it.value in keys }\n        _state.update { current -> current.copy(pendingScheduleActions70 = current.pendingScheduleActions70 - keys) }\n    }\n\n    private fun finishCancel70(context: Context, scheduleId: String) { // [59v70] 取消已确认（ack/广播/快照终态/房外删本机）才清本机+撤提醒+收彩蛋，幂等\n        val appContext = context.applicationContext\n        if (scheduleId == _state.value.appointmentSchedule?.id) clearAppointmentSchedule(appContext)\n        cancelReminder(appContext, scheduleId)\n        if (_state.value.easterEgg?.scheduleId == scheduleId) _state.update { it.copy(easterEgg = null, pendingEasterEggs = it.pendingEasterEggs.filter { queued -> queued.scheduleId != scheduleId }) } // [59v50] 同约定彩蛋收起\n        releaseScheduleActionsFor70(scheduleId)\n    }\n\n    fun confirmSchedule(scheduleId: String): Boolean = // [59v70]\n        sendScheduleAction70("confirm", "room.schedule_confirm", scheduleId)\n\n    fun declineSchedule(scheduleId: String): Boolean = // [59v70]\n        sendScheduleAction70("decline", "room.schedule_decline", scheduleId)\n\n    fun cancelSchedule(scheduleId: String): Boolean = // [59v70] 房内取消等 ack/广播，不先清本机\n        sendScheduleAction70("cancel", "room.schedule_cancel", scheduleId)\n\n    fun cancelAppointment(context: Context, scheduleId: String): Boolean { // [59v63][59v70] 房内等 ack/广播确认才清；断线不清理；房外只删本机提醒（对方仍显示已约，文案在 UI 明说）\n        if (scheduleId.isEmpty()) return false\n        if (_state.value.inRoom) return cancelSchedule(scheduleId)\n        finishCancel70(context, scheduleId)\n        return true\n    }\n'), ('                    refreshScheduleReminders(context) // [59v43] 确认后排本地提醒，取消/拒绝清提醒\n                    if (schedule.status == "confirmed") saveAppointmentSchedule(context, schedule) else if (schedule.id == _state.value.appointmentSchedule?.id) clearAppointmentSchedule(context) // [59v46] 约定确认即持久化，取消/拒绝即清\n', '                    refreshScheduleReminders(context) // [59v43] 确认后排本地提醒，取消/拒绝清提醒\n                    when (schedule.status) { // [59v70] 广播确认/终态释放 pending；取消清理与 ack 任一先到、幂等\n                        "confirmed" -> {\n                            releaseScheduleActionsFor70(schedule.id)\n                            saveAppointmentSchedule(context, schedule) // [59v46] 约定确认即持久化\n                        }\n                        "cancelled", "declined" -> finishCancel70(context, schedule.id)\n                    }\n'), ('                val pendingNudge = pendingNudgeRequests.remove(ackRequestId)\n', '                val pendingNudge = pendingNudgeRequests.remove(ackRequestId)\n                pendingNudge?.let { sent -> _state.update { it.copy(pendingNudgeTargets70 = it.pendingNudgeTargets70 - sent.first) } } // [59v70]\n                pendingScheduleRequests70.remove(ackRequestId)?.let { actionKey -> // [59v70] ack 确认才落地：取消清本机+撤提醒+收彩蛋\n                    releaseScheduleAction70(actionKey)\n                    if (actionKey.startsWith("cancel:")) finishCancel70(context, actionKey.removePrefix("cancel:"))\n                }\n'), ('        if (failedNudgeRequestId.isNotEmpty()) pendingNudgeRequests.remove(failedNudgeRequestId)\n', '        pendingNudgeRequests.remove(failedNudgeRequestId)?.let { sent -> _state.update { it.copy(pendingNudgeTargets70 = it.pendingNudgeTargets70 - sent.first) } } // [59v70]\n        pendingScheduleRequests70.remove(failedNudgeRequestId)?.let { actionKey -> // [59v70] 被拒不清本机，只释放 pending 并明说未确认\n            releaseScheduleAction70(actionKey)\n            if (actionKey.startsWith("cancel:")) _state.update { it.copy(chatError = "取消未确认，请检查连接后重试") }\n        }\n'), ('            _state.value.schedules.filter { it.status == "confirmed" }.maxByOrNull { it.scheduledAtMs }?.let { saveAppointmentSchedule(context, it) } // [59v46] 快照带回已确认约定即持久化\n', '            // [59v70] 快照同房终态纠正：本机已确认约定在快照里且已取消/拒绝才清本机+撤提醒+收彩蛋；\n            // 快照缺失该 id 不清（可能进了别的房/原房已死，appointmentSchedule 是跨房持久设计，缺失即清会误杀跨天约定）\n            _state.value.appointmentSchedule?.let { local70 ->\n                val inSnapshot70 = _state.value.schedules.firstOrNull { it.id == local70.id }\n                if (inSnapshot70 != null && (inSnapshot70.status == "cancelled" || inSnapshot70.status == "declined")) {\n                    finishCancel70(context, local70.id)\n                }\n            }\n            _state.value.schedules.filter { it.status == "confirmed" }.maxByOrNull { it.scheduledAtMs }?.let { saveAppointmentSchedule(context, it) } // [59v46] 快照带回已确认约定即持久化\n'), ('        nudgeSentAt.clear() // [59v43]\n', '        // [59v70] nudgeSentAt 不清：限流已落盘，退房重进 5 秒内仍拦\n        pendingScheduleRequests70.clear() // [59v70] 房内 pending 随房清；取消未确认不落地清理本机约定\n        pendingNudgeRequests.clear() // [59v70]\n'), ('                pendingNudges = emptyList(), // [59v43]\n                schedules = emptyList(), // [59v43]\n', '                pendingNudges = emptyList(), // [59v43]\n                pendingScheduleActions70 = emptySet(), // [59v70]\n                pendingNudgeTargets70 = emptySet(), // [59v70]\n                schedules = emptyList(), // [59v43]\n'), ('    private fun cancelAllScheduleReminders(context: Context) { // [59v43] 退出/解散/过期清提醒任务\n        for (schedule in _state.value.schedules) cancelReminder(context, schedule.id)\n    }\n', '    private fun cancelAllScheduleReminders(context: Context) { // [59v43][59v70] 退房/解散只撤未确认/已过期提醒；已确认未到时间保留 WorkManager，到点仍提醒\n        val nowMs70 = System.currentTimeMillis()\n        for (schedule in _state.value.schedules) {\n            if (schedule.status == "confirmed" && schedule.scheduledAtMs > nowMs70) continue\n            cancelReminder(context, schedule.id)\n        }\n    }\n'), ('    private fun parseNudges(array: JSONArray?): List<WatchNudge> { // [59v43]\n        if (array == null) return emptyList()\n        val result = ArrayList<WatchNudge>()\n        for (i in 0 until array.length()) {\n            array.optJSONObject(i)?.let { parseNudge(it)?.let { nudge -> result.add(nudge) } }\n        }\n        return result\n    }\n', '    private fun parseNudges(array: JSONArray?): List<WatchNudge> { // [59v43][59v70] 待领拍超 24 小时不进状态：不补震、不进聊天、不记红点（服务端清理在后端批）\n        if (array == null) return emptyList()\n        val nowMs70 = System.currentTimeMillis()\n        val result = ArrayList<WatchNudge>()\n        for (i in 0 until array.length()) {\n            array.optJSONObject(i)?.let {\n                parseNudge(it)?.let { nudge ->\n                    if (nudge.serverTimeMs > 0L && nowMs70 - nudge.serverTimeMs <= 24L * 60L * 60L * 1000L) result.add(nudge)\n                }\n            }\n        }\n        return result\n    }\n')], 'avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt': [('            WatchRoomManager.fetchPublicRooms { rooms, error ->\n                publicRooms = rooms\n                publicError = error\n                publicLoading = false\n            }\n', '            WatchRoomManager.fetchPublicRooms { rooms, error ->\n                if (error == null) publicRooms = rooms // [59v70] 刷新失败保留旧表，只显错误；首次失败仍空表+错误\n                publicError = error\n                publicLoading = false\n            }\n'), ('                    TextButton(onClick = { confirmCancelAppointment = true }) { Text("取消约定") } // [59v63] 爽约放 dismissButton 槽、与关闭并列在左侧次要样式；点后先弹二次确认，不直接取消\n', '                    TextButton(onClick = { confirmCancelAppointment = true }) { Text("删除本机提醒") } // [59v63][59v70] 房外诚实版：只删本机，对方仍显示已约，不写取消\n'), ('                title = { Text("取消约定") },\n                text = { Text("确定要取消这场约定吗？") },\n                confirmButton = {\n                    TextButton(onClick = {\n                        WatchRoomManager.cancelAppointment(context, appointment.id)\n                        confirmCancelAppointment = false\n                        showAppointmentDialog = false\n                        Toast.makeText(context, "已取消约定", Toast.LENGTH_SHORT).show()\n                    }) { Text("确认取消") } // [59v63] 真取消：复用 v43/v46 同一取消路径，关两层弹窗、给提示\n', '                title = { Text("删除本机提醒") }, // [59v70] 房外诚实文案，全程不写已取消\n                text = { Text("只删除本机提醒，对方那边仍显示已约。确定删除吗？") },\n                confirmButton = {\n                    TextButton(onClick = {\n                        if (state.inRoom && !state.connected) { // [59v70] 房内断线不清理、明说未发送，弹窗留着可重试\n                            Toast.makeText(context, "未连接，取消未发送，连上再试", Toast.LENGTH_SHORT).show()\n                        } else {\n                            val sent70 = WatchRoomManager.cancelAppointment(context, appointment.id)\n                            confirmCancelAppointment = false\n                            showAppointmentDialog = false\n                            Toast.makeText(context, if (!state.inRoom) "已删除本机提醒" else if (sent70) "已发送取消，等待确认" else "取消中", Toast.LENGTH_SHORT).show() // [59v70]\n                        }\n                    }) { Text("删除本机提醒") } // [59v63][59v70]\n'), ('                title = { Text("取消约定") },\n                text = { Text("确定要取消这场约定吗？") },\n                confirmButton = {\n                    TextButton(onClick = {\n                        WatchRoomManager.cancelAppointment(context, schedule.id)\n                        confirmCancelSchedule = false\n                        showScheduleDialog = false\n                        Toast.makeText(context, "已取消约定", Toast.LENGTH_SHORT).show()\n                    }) { Text("确认取消") } // [59v63] 真取消：复用 v43/v46 同一取消路径，关两层弹窗、给提示\n', '                title = { Text("取消约定") },\n                text = { Text("确定要取消这场约定吗？") },\n                confirmButton = {\n                    TextButton(onClick = {\n                        if (!state.connected) { // [59v70] 断线不清理、明说未发送，弹窗留着可重试\n                            Toast.makeText(context, "未连接，取消未发送，连上再试", Toast.LENGTH_SHORT).show()\n                        } else {\n                            val sent70 = WatchRoomManager.cancelAppointment(context, schedule.id) // [59v70] 等 ack/广播才清本机\n                            confirmCancelSchedule = false\n                            showScheduleDialog = false\n                            Toast.makeText(context, if (sent70) "已发送取消，等待确认" else "取消中", Toast.LENGTH_SHORT).show()\n                        }\n                    }) { Text("确认取消") } // [59v63][59v70]\n'), ('@Composable\nprivate fun WatchScheduleCard(state: WatchRoomState, schedule: WatchSchedule) { // [59v43] 大厅约定卡置顶\n', '@Composable\nprivate fun rememberWatchNotifPerm70(): () -> Unit { // [59v70] 通知权限只申请一次：Android 13+ 未授权且没问过才弹，拒绝不反复弹、站内卡仍在\n    val context = LocalContext.current\n    val launcher = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { }\n    return {\n        if (Build.VERSION.SDK_INT >= 33 &&\n            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED\n        ) {\n            val prefs70 = context.getSharedPreferences("watch_room_private", Context.MODE_PRIVATE)\n            if (!prefs70.getBoolean("notif_perm_asked_70", false)) {\n                prefs70.edit().putBoolean("notif_perm_asked_70", true).apply()\n                launcher.launch(Manifest.permission.POST_NOTIFICATIONS)\n            }\n        }\n    }\n}\n\n@Composable\nprivate fun WatchScheduleCard(state: WatchRoomState, schedule: WatchSchedule) { // [59v43] 大厅约定卡置顶\n'), ('    val isTarget = schedule.targetId == state.selfId\n', '    val isTarget = schedule.targetId == state.selfId\n    val askNotif70 = rememberWatchNotifPerm70() // [59v70] 确认约定排提醒时申请通知权限一次\n    val pending70 = state.pendingScheduleActions70 // [59v70] 按钮防重/取消中\n'), ('                        Button(\n                            onClick = { WatchRoomManager.confirmSchedule(schedule.id) },\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text("确认") }\n                        OutlinedButton(\n                            onClick = { WatchRoomManager.declineSchedule(schedule.id) },\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text("拒绝") }\n', '                        Button(\n                            onClick = { askNotif70(); WatchRoomManager.confirmSchedule(schedule.id) }, // [59v70]\n                            enabled = state.connected && ("confirm:" + schedule.id) !in pending70, // [59v70] 离线禁用+防重\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text(if (("confirm:" + schedule.id) in pending70) "确认中" else "确认") }\n                        OutlinedButton(\n                            onClick = { WatchRoomManager.declineSchedule(schedule.id) },\n                            enabled = state.connected && ("decline:" + schedule.id) !in pending70, // [59v70]\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text(if (("decline:" + schedule.id) in pending70) "拒绝中" else "拒绝") }\n'), ('                        OutlinedButton(\n                            onClick = { WatchRoomManager.cancelSchedule(schedule.id) },\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text("取消约定") }\n                    } else if (schedule.status == "pending") {\n                        OutlinedButton(\n                            onClick = { WatchRoomManager.cancelSchedule(schedule.id) },\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text("取消约定") }\n', '                        OutlinedButton(\n                            onClick = { WatchRoomManager.cancelSchedule(schedule.id) },\n                            enabled = state.connected && ("cancel:" + schedule.id) !in pending70, // [59v70] 离线禁用+防重，等 ack/广播才清\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text(if (("cancel:" + schedule.id) in pending70) "取消中" else "取消约定") }\n                    } else if (schedule.status == "pending") {\n                        OutlinedButton(\n                            onClick = { WatchRoomManager.cancelSchedule(schedule.id) },\n                            enabled = state.connected && ("cancel:" + schedule.id) !in pending70, // [59v70]\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text(if (("cancel:" + schedule.id) in pending70) "取消中" else "取消约定") }\n'), ('                    OutlinedButton(\n                        onClick = { WatchRoomManager.cancelSchedule(schedule.id) },\n                        modifier = Modifier.weight(1f).height(44.dp),\n                    ) { Text("删除约定") }\n', '                    OutlinedButton(\n                        onClick = { WatchRoomManager.cancelSchedule(schedule.id) },\n                        enabled = state.connected && ("cancel:" + schedule.id) !in pending70, // [59v70]\n                        modifier = Modifier.weight(1f).height(44.dp),\n                    ) { Text(if (("cancel:" + schedule.id) in pending70) "处理中" else "删除约定") }\n'), ('                    }\n                }\n            } else { // [59v45] 已过期约定仍保留取消/删除按钮，不死锁\n', '                    }\n                }\n                if (!state.connected) { // [59v70] 离线禁用显未连接\n                    Spacer(Modifier.height(4.dp))\n                    Text(\n                        text = "未连接，操作未发送，连上再试",\n                        style = MaterialTheme.typography.bodySmall,\n                        color = MaterialTheme.colorScheme.error,\n                    )\n                }\n            } else { // [59v45] 已过期约定仍保留取消/删除按钮，不死锁\n'), ('    val state by WatchRoomManager.state.collectAsState()\n    var custom by remember { mutableStateOf(false) }\n', '    val state by WatchRoomManager.state.collectAsState()\n    val askNotif70 = rememberWatchNotifPerm70() // [59v70] 发送约定排提醒前申请通知权限一次\n    var custom by remember { mutableStateOf(false) }\n'), ('                    val slot = selectedSlot ?: return@Button\n                    if (WatchRoomManager.createSchedule(context, member.memberId, slot)) onDismiss()\n', '                    val slot = selectedSlot ?: return@Button\n                    askNotif70() // [59v70]\n                    if (WatchRoomManager.createSchedule(context, member.memberId, slot)) onDismiss()\n'), ('                            TextButton(onClick = { WatchRoomManager.sendNudge(member.memberId) }) { Text("拍一拍") }\n', '                            TextButton(\n                                onClick = { WatchRoomManager.sendNudge(member.memberId) },\n                                enabled = state.connected && member.memberId !in state.pendingNudgeTargets70, // [59v70] 离线禁用+防重\n                            ) { Text("拍一拍") }\n'), ('private fun WatchMemberActionRow( // [59v59] 操作卡行：图标+文字左对齐，整行可点\n    icon: ImageVector,\n    label: String,\n    onClick: () -> Unit,\n) {\n    Row(\n        modifier = Modifier\n            .fillMaxWidth()\n            .height(48.dp) // [59v59] 行高 48dp 不变\n            .clickable(onClick = onClick),\n', 'private fun WatchMemberActionRow( // [59v59] 操作卡行：图标+文字左对齐，整行可点\n    icon: ImageVector,\n    label: String,\n    onClick: () -> Unit,\n    enabled: Boolean = true, // [59v70] 离线/pending 时真禁用\n) {\n    Row(\n        modifier = Modifier\n            .fillMaxWidth()\n            .height(48.dp) // [59v59] 行高 48dp 不变\n            .clickable(enabled = enabled, onClick = onClick), // [59v70]\n'), ('            WatchMemberActionRow( // [59v59]\n                        icon = Icons.Filled.Vibration,\n                        label = "拍一拍",\n                        onClick = { WatchRoomManager.sendNudge(member.memberId); onDismiss() },\n                    )\n', '            WatchMemberActionRow( // [59v59]\n                        icon = Icons.Filled.Vibration,\n                        label = "拍一拍",\n                        onClick = { WatchRoomManager.sendNudge(member.memberId); onDismiss() },\n                        enabled = state.connected && member.memberId !in state.pendingNudgeTargets70, // [59v70] 离线禁用+防重\n                    )\n'), ('                TextButton(\n                    onClick = { WatchRoomManager.sendNudge(member.memberId) },\n                    enabled = enabled,\n                ) { Text("拍一拍", color = if (onDark) WatchOnDark69 else Color.Unspecified) } // [59v45]\n', '                TextButton(\n                    onClick = { WatchRoomManager.sendNudge(member.memberId) },\n                    enabled = enabled && state.connected && member.memberId !in state.pendingNudgeTargets70, // [59v70] 离线禁用+防重\n                ) { Text("拍一拍", color = if (onDark) WatchOnDark69 else Color.Unspecified) } // [59v45]\n')], 'avbox/app/src/main/java/com/github/avbox/osc/player/PlaybackEngine.kt': [('    override fun resumeFromMediaSession() {\n        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n        videoView.start()\n', '    override fun resumeFromMediaSession() {\n        if (WatchRoomManager.blockMemberControl()) return // [59v1][59v70] 被拦不置/不清手动暂停位\n        videoView.setUserManualPause(false) // [59v70] 通知/车机主动播放清手动暂停位（49v99 setter）\n        videoView.start()\n'), ('    override fun pauseFromMediaSession() {\n        if (WatchRoomManager.blockMemberControl()) return // [59v1]\n        videoView.pause()\n', '    override fun pauseFromMediaSession() {\n        if (WatchRoomManager.blockMemberControl()) return // [59v1][59v70] 被拦不置位\n        videoView.setUserManualPause(true) // [59v70] 通知/车机暂停同记手动暂停，切后台/来电/焦点恢复不冲掉（49v99 setter）\n        videoView.pause()\n')]}
TOKENS70 = {'avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt': ['pendingScheduleActions70', 'pendingNudgeTargets70', 'KEY_NUDGE_SENT70', 'sendScheduleAction70', 'finishCancel70', 'loadNudgeSent70', '取消未确认，请检查连接后重试', '快照缺失该 id 不清'], 'avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt': ['rememberWatchNotifPerm70', 'notif_perm_asked_70', '只删除本机提醒，对方那边仍显示已约', '已删除本机提醒', '已发送取消，等待确认', '未连接，操作未发送，连上再试', '取消中'], 'avbox/app/src/main/java/com/github/avbox/osc/player/PlaybackEngine.kt': ['setUserManualPause(true)', 'setUserManualPause(false)']}
def die70(m):
    print("[59v70] ERROR " + m, file=sys.stderr); sys.exit(1)
for path70, pairs70 in PAIRS70.items():
    if not os.path.isfile(path70):
        die70("missing " + path70)
    t70 = open(path70, encoding="utf-8").read()
    if "[59v70]" in t70:
        for tok70 in TOKENS70[path70]:
            if tok70 not in t70:
                die70("已有 [59v70] 但缺 " + tok70 + " in " + path70)
        print("[59v70] 已应用，跳过 " + path70)
        continue
    for old70, new70 in pairs70:
        if t70.count(old70) != 1:
            die70("锚点计数不符 期望 1 实际 %d in %s: %r" % (t70.count(old70), path70, old70[:80]))
        t70 = t70.replace(old70, new70, 1)
    for tok70 in TOKENS70[path70]:
        if tok70 not in t70:
            die70("补丁后缺 " + tok70 + " in " + path70)
    if t70.count("{") != t70.count("}"):
        die70("括号不平衡 " + path70)
    with open(path70, "w", encoding="utf-8", newline="\n") as f70:
        f70.write(t70)
    print("[59v70] patched " + path70)
print("[59v70] OK")
PYEOF70

# === 59 v71 三图最小补丁：同房resume防duplicate/generation复检/join fail-closed/离线退出pendingLeave补发/FORBIDDEN清owner不限joinedOnce/旧连接折叠/已约进入播放+isProposer落盘/snooze/房外notice/精确闹钟高重要+WorkManager兜底/createSchedule带剧名空名统一当前剧/半屏可读性中性胶囊+对比度兜底/pendingLeave强制本地退出逃生口/被约人到点自建约定房 ===
python3 - <<'PYEOF71'
import os, sys
PAIRS71 = {'avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt': [('import android.app.NotificationChannel\n', 'import android.app.NotificationChannel\nimport android.app.AlarmManager // [59v71] 约定精确闹钟\nimport android.content.BroadcastReceiver // [59v71] 约定提醒接收器\n'), ('    val pendingNudgeTargets70: Set<String> = emptySet(), // [59v70] 待 ack 的拍一拍目标，按钮防重\n', '    val pendingNudgeTargets70: Set<String> = emptySet(), // [59v70] 待 ack 的拍一拍目标，按钮防重\n    val appointmentIsProposer71: Boolean = false, // [59v71] 本机是否为已确认约定发起人，落盘恢复，退房清 selfId 后仍可建约定房\n    val exactAlarmDegraded71: Boolean = false, // [59v71] 精确闹钟未授权时降级提醒，UI 明说可能延迟\n'), ('    private const val KEY_NUDGE_SENT70 = "nudge_sent_at_" // [59v70] 拍一拍限流落盘：memberId -> 发送时间，退房/重启不清\n', '    private const val KEY_NUDGE_SENT70 = "nudge_sent_at_" // [59v70] 拍一拍限流落盘：memberId -> 发送时间，退房/重启不清\n    private const val KEY_PENDING_LEAVE71 = "pending_leave_71" // [59v71] 未连接退出待补发：roomCode|leave/dissolve，凭证不清、重连快照后补发再清\n    private const val KEY_EGG_SNOOZE71 = "egg_snooze_until_" // [59v71] 稍后再进只 snooze 本次，不写永不再弹\n'), ('    private val pendingScheduleRequests70 = mutableMapOf<String, String>() // [59v70] 约定动作待 ack：requestId -> "cancel:<id>" 等\n', '    private val pendingScheduleRequests70 = mutableMapOf<String, String>() // [59v70] 约定动作待 ack：requestId -> "cancel:<id>" 等\n    @Volatile private var pendingLeaveRoom71: String = "" // [59v71] 待补发退出的房码，空=无\n    @Volatile private var pendingLeaveKind71: String = "leave" // [59v71] leave/dissolve\n    @Volatile private var appointmentIsProposer71: Boolean = false // [59v71] 与 state 同步的本机角色\n'), ('            loadNudgeSent70(ctx) // [59v70] 读回拍一拍限流时间，重启 5 秒内仍拦\n', '            loadNudgeSent70(ctx) // [59v70] 读回拍一拍限流时间，重启 5 秒内仍拦\n            loadPendingLeave71(ctx) // [59v71] 读回未完成退出，下面自动重连快照后补发\n'), ('        if (current.roomCode.isNotEmpty() && resumeToken.isNotEmpty() &&\n            socket == null && !current.connected && reconnectJob?.isActive != true\n        ) {\n            connect(ctx, current.roomCode, joinPayload(resume = true))\n        }\n', '        if (current.roomCode.isNotEmpty() && resumeToken.isNotEmpty() &&\n            socket == null && !current.connected && reconnectJob?.isActive != true\n        ) {\n            val payload71 = joinPayload(resume = true) // [59v71] resume 无 token fail-closed，不静默变新人\n            if (payload71 != null) connect(ctx, current.roomCode, payload71)\n            else setError("重连凭证已失效，请重新加入")\n        }\n'), ('        if (_state.value.connecting) return // [59v41] 防重复创建竞态\n', '        if (_state.value.connecting) return // [59v41] 防重复创建竞态\n        if (pendingLeaveRoom71.isNotEmpty()) { // [59v71] 上次退出未补发前不建新房，免得覆盖凭证留 ghost\n            setError("上次退出未完成，正在重连补发，请稍后再试")\n            resumePendingLeave71(appContext)\n            return\n        }\n'), ('                connect(appContext, code, joinPayload(resume = true)) // [59v41]\n', '                val payload71 = joinPayload(resume = true) // [59v71] fail-closed\n                if (payload71 != null) connect(appContext, code, payload71)\n                else _state.update { it.copy(connecting = false, error = "重连凭证已失效，请重新加入") }\n'), ('        usableServer() ?: return\n        saveNickname(appContext, cleanNickname) // [59v41]\n        resumeToken = ""\n', '        usableServer() ?: return\n        saveNickname(appContext, cleanNickname) // [59v41]\n        if (pendingLeaveRoom71.isNotEmpty() && code != pendingLeaveRoom71) { // [59v71] 待补发退出未完成不进别的房\n            setError("上次退出未完成，正在重连补发，请稍后再加入")\n            resumePendingLeave71(appContext)\n            return\n        }\n        if (code == _state.value.roomCode && resumeToken.isNotEmpty() && pendingLeaveRoom71.isEmpty()) { // [59v71] 同房手动重进优先 resume，不清 token、不新建 memberId（防同名 duplicate）\n            if (_state.value.connected) {\n                setError("已在房间里")\n                return\n            }\n            val resumePayload71 = joinPayload(resume = true)\n            if (resumePayload71 == null) {\n                setError("重连凭证已失效，请重新加入")\n                return\n            }\n            _state.update { it.copy(connecting = true, error = null, chatError = null) }\n            connect(appContext, code, resumePayload71)\n            return\n        }\n        resumeToken = ""\n'), ('    fun leaveRoom() {\n        val wasInRoom = _state.value.inRoom\n        if (!wasInRoom) return\n        recordLastPosition() // [59v43] 约看从最后停播位置起播\n        send(JSONObject().put("type", "room.leave"))\n        clearLocalRoom("已离开房间")\n    }\n\n    fun dissolveRoom() {\n        if (!_state.value.isOwner) return\n        recordLastPosition() // [59v43]\n        send(JSONObject().put("type", "room.dissolve"))\n        clearLocalRoom("房间已解散")\n    }\n', '    fun leaveRoom() {\n        val wasInRoom = _state.value.inRoom\n        if (!wasInRoom) return\n        recordLastPosition() // [59v43] 约看从最后停播位置起播\n        if (_state.value.connected && send(JSONObject().put("type", "room.leave"))) { // [59v71] send 返回检查：真发出才清本地\n            clearLocalRoom("已离开房间")\n            return\n        }\n        // [59v71] 未连接退出：保留 token+pendingLeave 落盘，重连快照后补发 leave 再清，不留 ghost、不清凭证\n        pendingLeaveRoom71 = _state.value.roomCode\n        pendingLeaveKind71 = "leave"\n        persistPendingLeave71()\n        _state.update { it.copy(connecting = true, error = "未连接，退出将在重连后完成，不会留重复成员") }\n        AppContextHolder.context()?.let { resumePendingLeave71(it) }\n    }\n\n    fun dissolveRoom() {\n        if (!_state.value.isOwner) return\n        recordLastPosition() // [59v43]\n        if (_state.value.connected && send(JSONObject().put("type", "room.dissolve"))) { // [59v71]\n            clearLocalRoom("房间已解散")\n            return\n        }\n        pendingLeaveRoom71 = _state.value.roomCode // [59v71] 未连接解散同样待补发，房主 ghost 不靠超时\n        pendingLeaveKind71 = "dissolve"\n        persistPendingLeave71()\n        _state.update { it.copy(connecting = true, error = "未连接，解散将在重连后完成") }\n        AppContextHolder.context()?.let { resumePendingLeave71(it) }\n    }\n\n    private fun persistPendingLeave71() { // [59v71]\n        val ctx = AppContextHolder.context() ?: return\n        prefs(ctx).edit().putString(KEY_PENDING_LEAVE71, pendingLeaveRoom71 + "|" + pendingLeaveKind71).apply()\n    }\n\n    private fun loadPendingLeave71(context: Context) { // [59v71]\n        val raw = prefs(context).getString(KEY_PENDING_LEAVE71, "").orEmpty()\n        if (raw.isEmpty()) return\n        val parts = raw.split("|")\n        pendingLeaveRoom71 = parts.getOrElse(0) { "" }\n        pendingLeaveKind71 = if (parts.getOrElse(1) { "leave" } == "dissolve") "dissolve" else "leave"\n        if (pendingLeaveRoom71.isEmpty()) clearPendingLeave71(context)\n    }\n\n    private fun clearPendingLeave71(context: Context? = AppContextHolder.context()) { // [59v71]\n        pendingLeaveRoom71 = ""\n        pendingLeaveKind71 = "leave"\n        context?.let { prefs(it).edit().remove(KEY_PENDING_LEAVE71).apply() }\n    }\n\n    private fun resumePendingLeave71(context: Context) { // [59v71] 带 token 重连原房，快照到达后补发退出\n        if (pendingLeaveRoom71.isEmpty() || socket != null || _state.value.connected) return\n        val payload71 = joinPayload(resume = true)\n        if (payload71 == null) {\n            setError("重连凭证已失效，退出未完成，请重新加入后退出")\n            return\n        }\n        _state.update { it.copy(connecting = true) }\n        connect(context.applicationContext, pendingLeaveRoom71, payload71)\n    }\n'), ('        if (!_state.value.connected) return false\n        send(\n            JSONObject()\n                .put("type", "room.schedule_create")\n                .put("targetMemberId", targetMemberId)\n                .put("scheduledAtMs", scheduledAtMs),\n        )\n        return true\n', '        if (!_state.value.connected) return false\n        val payload71 = JSONObject() // [59v71] 带当前剧名/集/剧 id，源头不再空名\n            .put("type", "room.schedule_create")\n            .put("targetMemberId", targetMemberId)\n            .put("scheduledAtMs", scheduledAtMs)\n        val title71 = _state.value.playback?.title?.takeIf { it.isNotEmpty() }\n            ?: localPlaybackInput()?.title?.takeIf { it.isNotEmpty() }\n        if (title71 != null) payload71.put("title", title71.take(200))\n        val episode71 = _state.value.playback?.episodeIndex ?: localPlaybackInput()?.episodeIndex\n        if (episode71 != null) payload71.put("episodeIndex", episode71.coerceIn(0, 100000))\n        val vodId71 = _state.value.playback?.vodId?.takeIf { it.isNotEmpty() }\n            ?: localPlaybackInput()?.vodId?.takeIf { it.isNotEmpty() }\n        if (vodId71 != null) payload71.put("vodId", vodId71.take(256))\n        send(payload71)\n        return true\n'), ('    fun activeScheduleForSelf(): WatchSchedule? { // [59v43] 与本人有关的最新一条未完成约定\n', '    fun isStaleDuplicate71(member: WatchMember): Boolean { // [59v71] 同昵称已有在线成员时，离线条是旧连接，列表折叠标注、不删服务端记录\n        if (member.online) return false\n        return _state.value.members.any { it.online && it.nickname == member.nickname && it.memberId != member.memberId }\n    }\n\n    fun canExactAlarm71(context: Context): Boolean { // [59v71] Android 12+ 精确闹钟授权状态，UI 引导用\n        if (Build.VERSION.SDK_INT < 31) return true\n        val am = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return false\n        return am.canScheduleExactAlarms()\n    }\n\n    fun activeScheduleForSelf(): WatchSchedule? { // [59v43] 与本人有关的最新一条未完成约定\n'), ('    private fun saveAppointmentSchedule(context: Context, schedule: WatchSchedule) { // [59v46] 已确认约定落本机，退出房间后仍可建约定房\n        if (schedule.status != "confirmed") return\n        val json = JSONObject()\n            .put("id", schedule.id)\n            .put("proposerId", schedule.proposerId)\n            .put("proposerNickname", schedule.proposerNickname)\n            .put("targetId", schedule.targetId)\n            .put("targetNickname", schedule.targetNickname)\n            .put("scheduledAtMs", schedule.scheduledAtMs)\n            .put("episodeIndex", schedule.episodeIndex)\n            .put("title", schedule.title)\n            .put("vodId", schedule.vodId)\n            .put("status", schedule.status)\n            .put("createdAt", schedule.createdAt)\n        prefs(context).edit().putString(KEY_APPOINTMENT, json.toString()).apply()\n        _state.update { it.copy(appointmentSchedule = schedule) }\n    }\n', '    private fun saveAppointmentSchedule(context: Context, schedule: WatchSchedule) { // [59v46][59v71] 已确认约定落本机+本机角色+空名补写当前剧名\n        if (schedule.status != "confirmed") return\n        val filledTitle71 = schedule.title.ifEmpty { _state.value.playback?.title.orEmpty() }\n            .ifEmpty { localPlaybackInput()?.title.orEmpty() } // [59v71] 已确认空名在快照/选剧刷新时补写\n        val effective71 = if (filledTitle71 == schedule.title) schedule else schedule.copy(title = filledTitle71)\n        val isProposer71 = (_state.value.selfId.isNotEmpty() && effective71.proposerId == _state.value.selfId) ||\n            (_state.value.appointmentSchedule?.id == effective71.id && appointmentIsProposer71) ||\n            (_state.value.selfId.isEmpty() && effective71.proposerNickname.isNotEmpty() &&\n                effective71.proposerNickname == _state.value.nickname.trim()) // [59v71] 旧数据昵称兜底\n        appointmentIsProposer71 = isProposer71\n        val json = JSONObject()\n            .put("id", effective71.id)\n            .put("proposerId", effective71.proposerId)\n            .put("proposerNickname", effective71.proposerNickname)\n            .put("targetId", effective71.targetId)\n            .put("targetNickname", effective71.targetNickname)\n            .put("scheduledAtMs", effective71.scheduledAtMs)\n            .put("episodeIndex", effective71.episodeIndex)\n            .put("title", effective71.title)\n            .put("vodId", effective71.vodId)\n            .put("status", effective71.status)\n            .put("createdAt", effective71.createdAt)\n            .put("isProposer71", isProposer71) // [59v71] 落盘本机角色，退房清 selfId 不误判被约人\n        prefs(context).edit().putString(KEY_APPOINTMENT, json.toString()).apply()\n        _state.update { it.copy(appointmentSchedule = effective71, appointmentIsProposer71 = isProposer71) }\n    }\n'), ('    private fun loadAppointmentSchedule(context: Context) { // [59v46] 进 App 读回已确认约定\n        val raw = prefs(context).getString(KEY_APPOINTMENT, "").orEmpty()\n        if (raw.isEmpty()) return\n        val schedule = runCatching { parseSchedule(JSONObject(raw)) }.getOrNull() ?: return\n        if (schedule.status != "confirmed" || System.currentTimeMillis() - schedule.scheduledAtMs > 24L * 60L * 60L * 1000L) {\n            clearAppointmentSchedule(context)\n            return\n        }\n        _state.update { it.copy(appointmentSchedule = schedule) }\n    }\n\n    private fun clearAppointmentSchedule(context: Context) { // [59v46] 约定取消/拒绝/过期即清本机持久化\n        prefs(context).edit().remove(KEY_APPOINTMENT).apply()\n        _state.update { it.copy(appointmentSchedule = null) }\n    }\n', '    private fun loadAppointmentSchedule(context: Context) { // [59v46][59v71] 进 App 读回已确认约定+本机角色\n        val raw = prefs(context).getString(KEY_APPOINTMENT, "").orEmpty()\n        if (raw.isEmpty()) return\n        val json71 = runCatching { JSONObject(raw) }.getOrNull() ?: return\n        val schedule = parseSchedule(json71) ?: return\n        if (schedule.status != "confirmed" || System.currentTimeMillis() - schedule.scheduledAtMs > 24L * 60L * 60L * 1000L) {\n            clearAppointmentSchedule(context)\n            return\n        }\n        val isProposer71 = if (json71.has("isProposer71")) {\n            json71.optBoolean("isProposer71", false)\n        } else { // [59v71] 旧数据无角色字段：selfId/昵称兜底\n            (_state.value.selfId.isNotEmpty() && schedule.proposerId == _state.value.selfId) ||\n                (schedule.proposerNickname.isNotEmpty() && schedule.proposerNickname == _state.value.nickname.trim())\n        }\n        appointmentIsProposer71 = isProposer71\n        _state.update { it.copy(appointmentSchedule = schedule, appointmentIsProposer71 = isProposer71) }\n    }\n\n    private fun clearAppointmentSchedule(context: Context) { // [59v46][59v71] 约定取消/拒绝/过期即清本机持久化与角色\n        appointmentIsProposer71 = false\n        prefs(context).edit().remove(KEY_APPOINTMENT).apply()\n        _state.update { it.copy(appointmentSchedule = null, appointmentIsProposer71 = false) }\n    }\n'), ('    fun appointmentOtherName(schedule: WatchSchedule): String { // [59v46] 对方昵称按本机昵称比对，旧房间 memberId 跨房失效不用\n        val me = _state.value.nickname.trim()\n        return if (me.isNotEmpty() && me == schedule.proposerNickname) schedule.targetNickname else schedule.proposerNickname\n    }\n', '    fun appointmentOtherName(schedule: WatchSchedule): String { // [59v46][59v71] 对方昵称：落盘角色优先，旧数据昵称比对兜底\n        if (schedule.id == _state.value.appointmentSchedule?.id && appointmentIsProposer71) return schedule.targetNickname\n        val me = _state.value.nickname.trim()\n        return if (me.isNotEmpty() && me == schedule.proposerNickname) schedule.targetNickname else schedule.proposerNickname\n    }\n'), ('    fun scheduleCapsuleText(schedule: WatchSchedule): Pair<String, Boolean> { // [59v43] 胶囊文案 + 是否待确认红点\n        val selfId = _state.value.selfId\n        val other = scheduleOtherName(schedule)\n', '    fun scheduleCapsuleText(schedule: WatchSchedule): Pair<String, Boolean> { // [59v43][59v71] 胶囊文案 + 是否待确认红点，房外按落盘角色判对方\n        val selfId = _state.value.selfId\n        val other = if (schedule.id == _state.value.appointmentSchedule?.id) appointmentOtherName(schedule) else scheduleOtherName(schedule)\n'), ('    private fun maybeShowEasterEgg(context: Context, schedule: WatchSchedule, kind: String) { // [59v49] 确认/到时间各弹一次：只读已弹标记，先显后写，关闭时才记\n        val key = (if (kind == "arrived") KEY_EGG_ARRIVED else KEY_EGG_CONFIRMED) + schedule.id\n        if (prefs(context).getBoolean(key, false)) return\n', '    fun snoozeEasterEgg71(context: Context) { // [59v71] 稍后再进只关本次：snooze 30 分钟，不写 egg_arrived 永不再弹；已约入口常驻到约定+24h\n        val egg = _state.value.easterEgg ?: return\n        if (egg.kind == "arrived") {\n            prefs(context.applicationContext).edit()\n                .putLong(KEY_EGG_SNOOZE71 + egg.scheduleId, System.currentTimeMillis() + 30L * 60L * 1000L)\n                .apply()\n        }\n        _state.update {\n            val rest = it.pendingEasterEggs\n            it.copy(easterEgg = rest.firstOrNull(), pendingEasterEggs = rest.drop(1))\n        }\n    }\n\n    private fun maybeShowEasterEgg(context: Context, schedule: WatchSchedule, kind: String) { // [59v49] 确认/到时间各弹一次：只读已弹标记，先显后写，关闭时才记\n        val key = (if (kind == "arrived") KEY_EGG_ARRIVED else KEY_EGG_CONFIRMED) + schedule.id\n        if (prefs(context).getBoolean(key, false)) return\n        if (kind == "arrived" && prefs(context).getLong(KEY_EGG_SNOOZE71 + schedule.id, 0L) > System.currentTimeMillis()) return // [59v71] snooze 期内不重弹，过期后轮询补弹\n'), ('        val nowMs = System.currentTimeMillis()\n        val selfId = _state.value.selfId\n        if (selfId.isEmpty()) return\n        val seenIds = mutableSetOf<String>()\n', '        val nowMs = System.currentTimeMillis()\n        // [59v71] 房外 selfId 已清也扫本机已确认约定：scheduleNotice/到点蛋不依赖在房\n        val seenIds = mutableSetOf<String>()\n'), ('            if (!reminded) {\n                prefs(appContext).edit().putBoolean(KEY_REMINDED + schedule.id, true).apply()\n                val other = scheduleOtherName(schedule)\n                val episode = "第" + (schedule.episodeIndex + 1) + "集"\n                _state.update {\n                    it.copy(scheduleNotice = "提醒：与" + other + "约的《" + schedule.title + "》" + episode + "已到约定时间，点进入播放从上次位置继续看")\n                }\n            }\n', '            if (!reminded) {\n                prefs(appContext).edit().putBoolean(KEY_REMINDED + schedule.id, true).apply()\n                val other = if (_state.value.selfId.isEmpty()) appointmentOtherName(schedule) else scheduleOtherName(schedule) // [59v71] 房外按昵称判对方\n                val episode = "第" + (schedule.episodeIndex + 1) + "集"\n                _state.update {\n                    it.copy(scheduleNotice = "提醒：与" + other + "约的《" + schedule.title.ifEmpty { "当前剧" } + "》" + episode + "已到约定时间，点进入播放从上次位置继续看") // [59v71] 空名统一当前剧\n                }\n            }\n'), ('        if (schedule.proposerId != _state.value.selfId) { // [59v57] 被约人没有房码，进不了不存在的房，不建重复房\n', '        val isProposer71 = (schedule.proposerId.isNotEmpty() && schedule.proposerId == _state.value.selfId) ||\n            (schedule.id == _state.value.appointmentSchedule?.id && appointmentIsProposer71) ||\n            (_state.value.selfId.isEmpty() && schedule.proposerNickname.isNotEmpty() &&\n                schedule.proposerNickname == _state.value.nickname.trim()) // [59v71] 落盘角色优先，旧数据昵称兜底；新建约定房不依赖旧房\n        if (!isProposer71) { // [59v57] 被约人没有房码，进不了不存在的房，不建重复房\n'), ('            override fun onMessage(webSocket: WebSocket, text: String) {\n                if (generation != socketGeneration) return\n                scope.launch { handleMessage(appContext, text) } // [59v41]\n            }\n\n            override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) {\n                if (generation != socketGeneration) return\n                scope.launch { handleSocketClosed(appContext, t.message ?: "连接失败") } // [59v41]\n            }\n\n            override fun onClosed(webSocket: WebSocket, code: Int, reason: String) {\n                if (generation != socketGeneration) return\n                scope.launch { handleSocketClosed(appContext, reason.ifEmpty { "连接已关闭" }) } // [59v41]\n            }\n', '            override fun onMessage(webSocket: WebSocket, text: String) {\n                if (generation != socketGeneration) return\n                scope.launch { // [59v71] 执行时复检 generation，迟到快照不覆盖新连接 token\n                    if (generation == socketGeneration) handleMessage(appContext, text, generation)\n                }\n            }\n\n            override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) {\n                if (generation != socketGeneration) return\n                scope.launch { // [59v71] 执行时复检，旧 socket 关闭不误杀新连接\n                    if (generation == socketGeneration) handleSocketClosed(appContext, t.message ?: "连接失败", generation, webSocket)\n                }\n            }\n\n            override fun onClosed(webSocket: WebSocket, code: Int, reason: String) {\n                if (generation != socketGeneration) return\n                scope.launch { // [59v71]\n                    if (generation == socketGeneration) handleSocketClosed(appContext, reason.ifEmpty { "连接已关闭" }, generation, webSocket)\n                }\n            }\n'), ('    private fun handleSocketClosed(context: Context, reason: String) {\n        val appContext = context.applicationContext // [59v41]\n        socket = null\n', '    private fun handleSocketClosed(context: Context, reason: String, generation71: Int, closedSocket71: WebSocket) {\n        if (generation71 != socketGeneration) return // [59v71] 迟到关闭不置 null 新 socket、不并行重连\n        if (socket != null && socket !== closedSocket71) return // [59v71] socket 已换新，旧关闭忽略\n        val appContext = context.applicationContext // [59v41]\n        if (socket === closedSocket71) socket = null // [59v71] 只清自己那条\n'), ('                if (_state.value.inRoom && resumeToken.isNotEmpty() && socket == null) {\n                    connect(appContext, _state.value.roomCode, joinPayload(resume = true)) // [59v41]\n                }\n', '                if (_state.value.inRoom && resumeToken.isNotEmpty() && socket == null) {\n                    val payload71 = joinPayload(resume = true) // [59v71] fail-closed\n                    if (payload71 != null) connect(appContext, _state.value.roomCode, payload71)\n                }\n'), ('    private fun handleMessage(context: Context, text: String) {\n        val json = runCatching { JSONObject(text) }.getOrNull() ?: return\n', '    private fun handleMessage(context: Context, text: String, generation71: Int) {\n        if (generation71 != socketGeneration) return // [59v71] 执行时复检，迟到消息整条丢弃\n        val json = runCatching { JSONObject(text) }.getOrNull() ?: return\n'), ('            "room.snapshot" -> {\n                joinedOnce = true\n                reconnectAttempt = 0\n                applySnapshot(json)\n                saveSession(context)\n            }\n', '            "room.snapshot" -> {\n                joinedOnce = true\n                reconnectAttempt = 0\n                forbiddenJoinRetried = false // [59v71] 成功进房后 FORBIDDEN 清 owner 重试额度恢复\n                applySnapshot(json)\n                saveSession(context)\n                if (pendingLeaveRoom71.isNotEmpty() && pendingLeaveRoom71 == _state.value.roomCode) { // [59v71] 重连成功补发退出再清凭证\n                    val leaveType71 = if (pendingLeaveKind71 == "dissolve") "room.dissolve" else "room.leave"\n                    if (send(JSONObject().put("type", leaveType71))) {\n                        val doneMsg71 = if (pendingLeaveKind71 == "dissolve") "房间已解散" else "已离开房间"\n                        clearPendingLeave71(context)\n                        clearLocalRoom(doneMsg71)\n                    }\n                }\n            }\n'), ('                    refreshScheduleReminders(context) // [59v43] 确认后排本地提醒，取消/拒绝清提醒\n                    when (schedule.status) { // [59v70] 广播确认/终态释放 pending；取消清理与 ack 任一先到、幂等\n                        "confirmed" -> {\n                            releaseScheduleActionsFor70(schedule.id)\n                            saveAppointmentSchedule(context, schedule) // [59v46] 约定确认即持久化\n                        }\n                        "cancelled", "declined" -> finishCancel70(context, schedule.id)\n                    }\n', '                    when (schedule.status) { // [59v70] 广播确认/终态释放 pending；取消清理与 ack 任一先到、幂等\n                        "confirmed" -> {\n                            releaseScheduleActionsFor70(schedule.id)\n                            saveAppointmentSchedule(context, schedule) // [59v46][59v71] 先落盘补名再排提醒\n                        }\n                        "cancelled", "declined" -> finishCancel70(context, schedule.id)\n                    }\n                    refreshScheduleReminders(context) // [59v43][59v71] 确认后排本地提醒（用补写后剧名），取消/拒绝清提醒\n'), ('        if (code == "FORBIDDEN" && joiningNow && ownerToken.isNotEmpty() &&\n            !forbiddenJoinRetried && resumeToken.isNotEmpty()\n        ) { // [59v41] 旧 ownerToken 被拒：清掉不带它重连一次，不死循环\n            ownerToken = ""\n            forbiddenJoinRetried = true\n            saveSession(appContext)\n            connect(appContext, _state.value.roomCode, joinPayload(resume = true))\n            return\n        }\n', '        if (code == "FORBIDDEN" && ownerToken.isNotEmpty() &&\n            !forbiddenJoinRetried && resumeToken.isNotEmpty()\n        ) { // [59v41][59v71] 带 ownerToken 被拒清掉重试一次，不限 joinedOnce（重连后被拒同样处理），成功快照恢复额度\n            ownerToken = ""\n            forbiddenJoinRetried = true\n            saveSession(appContext)\n            val payload71 = joinPayload(resume = true)\n            if (payload71 != null) connect(appContext, _state.value.roomCode, payload71)\n            return\n        }\n'), ('    private fun joinPayload(resume: Boolean): JSONObject {\n        val payload = JSONObject()\n            .put("type", "room.join")\n            .put("nickname", _state.value.nickname.ifEmpty { "观众" })\n            .put("requestId", nextRequestId("join"))\n        if (resume && resumeToken.isNotEmpty()) {\n            payload.put("resumeToken", resumeToken)\n            // [59v41] 不是房主时绝不带旧 ownerToken。\n            if (_state.value.isOwner && ownerToken.isNotEmpty()) {\n                payload.put("ownerToken", ownerToken)\n            }\n        }\n        return payload\n    }\n\n    private fun send(message: JSONObject) {\n        val currentSocket = socket ?: return\n        if (!message.has("requestId")) {\n            message.put("requestId", nextRequestId("req"))\n        }\n        runCatching { currentSocket.send(message.toString()) }\n    }\n', '    private fun joinPayload(resume: Boolean): JSONObject? { // [59v71] resume 且 token 空返回 null，调用方 fail-closed 不静默变新人新建\n        if (resume && resumeToken.isEmpty()) return null\n        val payload = JSONObject()\n            .put("type", "room.join")\n            .put("nickname", _state.value.nickname.ifEmpty { "观众" })\n            .put("requestId", nextRequestId("join"))\n        if (resume) {\n            payload.put("resumeToken", resumeToken)\n            // [59v41] 不是房主时绝不带旧 ownerToken。\n            if (_state.value.isOwner && ownerToken.isNotEmpty()) {\n                payload.put("ownerToken", ownerToken)\n            }\n        }\n        return payload\n    }\n\n    private fun send(message: JSONObject): Boolean { // [59v71] 返回是否真入队，leave 靠它判可靠\n        val currentSocket = socket ?: return false\n        if (!message.has("requestId")) {\n            message.put("requestId", nextRequestId("req"))\n        }\n        return runCatching { currentSocket.send(message.toString()) }.getOrDefault(false)\n    }\n'), ('        forbiddenJoinRetried = false // [59v41]\n        preparingIdentity = "" // [59v41]\n', '        forbiddenJoinRetried = false // [59v41]\n        clearPendingLeave71() // [59v71] 本地房已清，待补发退出一并清\n        preparingIdentity = "" // [59v41]\n'), ('    private fun scheduleReminder(context: Context, schedule: WatchSchedule) { // [59v43] 本地 WorkManager 提醒\n        val delayMs = schedule.scheduledAtMs - System.currentTimeMillis()\n        if (delayMs <= 0L) return\n        val request = OneTimeWorkRequestBuilder<WatchRoomReminderWorker>()\n            .setInitialDelay(delayMs, TimeUnit.MILLISECONDS)\n            .setInputData(\n                workDataOf(\n                    "scheduleId" to schedule.id,\n                    "nickname" to scheduleOtherName(schedule),\n                    "title" to schedule.title,\n                    "episodeName" to ("第" + (schedule.episodeIndex + 1) + "集"),\n                ),\n            )\n            .build()\n        runCatching {\n            WorkManager.getInstance(context)\n                .enqueueUniqueWork("watch-remind-" + schedule.id, ExistingWorkPolicy.REPLACE, request)\n        }\n    }\n\n    private fun cancelReminder(context: Context, scheduleId: String) {\n        runCatching { WorkManager.getInstance(context).cancelUniqueWork("watch-remind-" + scheduleId) }\n    }\n', '    private fun reminderPendingIntent71(\n        context: Context,\n        scheduleId: String,\n        nickname: String,\n        title: String,\n        episodeName: String,\n    ): PendingIntent { // [59v71] 精确闹钟广播 PendingIntent，按 scheduleId 区分\n        val intent = Intent(context, WatchRoomReminderReceiver71::class.java)\n            .setAction("com.github.avbox.osc.WATCH_REMIND_71")\n            .setData(Uri.parse("harbox://watch-remind/" + scheduleId))\n            .putExtra("scheduleId", scheduleId)\n            .putExtra("nickname", nickname)\n            .putExtra("title", title)\n            .putExtra("episodeName", episodeName)\n        return PendingIntent.getBroadcast(\n            context,\n            scheduleId.hashCode(),\n            intent,\n            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,\n        )\n    }\n\n    private fun scheduleReminder(context: Context, schedule: WatchSchedule) { // [59v43][59v71] 精确闹钟主提醒 + WorkManager 兜底补发\n        val delayMs = schedule.scheduledAtMs - System.currentTimeMillis()\n        if (delayMs <= 0L) return\n        val title71 = schedule.title.ifEmpty {\n            _state.value.appointmentSchedule?.takeIf { it.id == schedule.id }?.title.orEmpty()\n        }.ifEmpty { "当前剧" } // [59v71] 空名统一当前剧\n        val other71 = if (_state.value.selfId.isEmpty()) appointmentOtherName(schedule) else scheduleOtherName(schedule)\n        val episode71 = "第" + (schedule.episodeIndex + 1) + "集"\n        prefs(context).edit().remove("remind_fired_71_" + schedule.id).apply() // [59v71] 重排清已发标记\n        val request = OneTimeWorkRequestBuilder<WatchRoomReminderWorker>()\n            .setInitialDelay(delayMs + 120_000L, TimeUnit.MILLISECONDS) // [59v71] 兜底晚 2 分钟，闹钟已发则 Worker 跳过不重复横幅\n            .setInputData(\n                workDataOf(\n                    "scheduleId" to schedule.id,\n                    "nickname" to other71,\n                    "title" to title71,\n                    "episodeName" to episode71,\n                ),\n            )\n            .build()\n        runCatching {\n            WorkManager.getInstance(context)\n                .enqueueUniqueWork("watch-remind-" + schedule.id, ExistingWorkPolicy.REPLACE, request)\n        }\n        val am71 = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager\n        if (am71 != null) {\n            val pending71 = reminderPendingIntent71(context, schedule.id, other71, title71, episode71)\n            val canExact71 = Build.VERSION.SDK_INT < 31 || am71.canScheduleExactAlarms()\n            runCatching {\n                if (canExact71) {\n                    am71.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, schedule.scheduledAtMs, pending71) // [59v71] 杀进程/Doze 到点横幅\n                } else {\n                    am71.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, schedule.scheduledAtMs, pending71) // [59v71] 未授权降级，UI 明说可能延迟\n                }\n            }\n            if (_state.value.exactAlarmDegraded71 == canExact71) { // [59v71] 只在变化时写状态\n                _state.update { it.copy(exactAlarmDegraded71 = !canExact71) }\n            }\n        }\n    }\n\n    private fun cancelReminder(context: Context, scheduleId: String) {\n        runCatching { WorkManager.getInstance(context).cancelUniqueWork("watch-remind-" + scheduleId) }\n        runCatching { // [59v71] 精确闹钟同撤\n            val am71 = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager\n            am71?.cancel(reminderPendingIntent71(context, scheduleId, "", "", ""))\n        }\n    }\n'), ('// [59v43] 约看本地提醒 Worker：只发本地通知，不做厂商 Push 保活、不做精确闹钟。\n// 点通知进 WatchRoomActivity 大厅，不直接起播。提醒渠道名“一起看提醒”。\nclass WatchRoomReminderWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {\n    override suspend fun doWork(): Result {\n        val scheduleId = inputData.getString("scheduleId").orEmpty()\n        val nickname = inputData.getString("nickname").orEmpty()\n        val title = inputData.getString("title").orEmpty()\n        val episodeName = inputData.getString("episodeName").orEmpty()\n        if (scheduleId.isEmpty()) return Result.success()\n        val appContext = applicationContext\n        val manager = appContext.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager\n        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {\n            val channel = NotificationChannel(\n                "watch_room_reminder",\n                "一起看提醒",\n                NotificationManager.IMPORTANCE_DEFAULT,\n            )\n            manager?.createNotificationChannel(channel)\n        }\n        val intent = Intent()\n            .setClassName(appContext.packageName, "com.github.avbox.osc.ui.WatchRoomActivity")\n            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)\n        val pending = PendingIntent.getActivity(\n            appContext,\n            scheduleId.hashCode(),\n            intent,\n            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,\n        )\n        val text = "与" + nickname + "约的《" + title + "》" + episodeName + "到时间了，点进大厅再进入播放"\n        val notification = NotificationCompat.Builder(appContext, "watch_room_reminder")\n            .setSmallIcon(com.github.avbox.osc.R.drawable.ic_watch_room)\n            .setContentTitle("一起看提醒")\n            .setContentText(text)\n            .setContentIntent(pending)\n            .setAutoCancel(true)\n            .build()\n        manager?.notify(scheduleId.hashCode(), notification)\n        appContext.getSharedPreferences("watch_room_private", Context.MODE_PRIVATE)\n            .edit().putBoolean("reminded_" + scheduleId, true).apply()\n        return Result.success()\n    }\n}\n', '// [59v71] 约看提醒单源：精确闹钟广播与 WorkManager 兜底共用，高重要新渠道（旧低重要渠道不复用），已发去重。\n// 点通知进 WatchRoomActivity，房外已约入口常驻可进入播放，不直接起播。\ninternal fun showWatchReminder71(\n    context: Context,\n    scheduleId: String,\n    nickname: String,\n    title: String,\n    episodeName: String,\n) {\n    if (scheduleId.isEmpty()) return\n    val appContext = context.applicationContext\n    val prefs71 = appContext.getSharedPreferences("watch_room_private", Context.MODE_PRIVATE)\n    if (prefs71.getBoolean("remind_fired_71_" + scheduleId, false)) return // [59v71] 闹钟/兜底只发一次\n    prefs71.edit()\n        .putBoolean("remind_fired_71_" + scheduleId, true)\n        .putBoolean("reminded_" + scheduleId, true)\n        .apply()\n    val manager = appContext.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager\n    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {\n        val channel = NotificationChannel(\n            "watch_room_reminder_high71", // [59v71] 新 ID 高重要，兼容已建低重要旧渠道\n            "一起看提醒",\n            NotificationManager.IMPORTANCE_HIGH,\n        )\n        manager?.createNotificationChannel(channel)\n    }\n    val intent = Intent()\n        .setClassName(appContext.packageName, "com.github.avbox.osc.ui.WatchRoomActivity")\n        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)\n    val pending = PendingIntent.getActivity(\n        appContext,\n        scheduleId.hashCode(),\n        intent,\n        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,\n    )\n    val text = "与" + nickname.ifEmpty { "对方" } + "约的《" + title.ifEmpty { "当前剧" } + "》" +\n        episodeName + "到时间了，点进一起看再进入播放" // [59v71] 空名统一当前剧\n    val notification = NotificationCompat.Builder(appContext, "watch_room_reminder_high71")\n        .setSmallIcon(com.github.avbox.osc.R.drawable.ic_watch_room)\n        .setContentTitle("一起看提醒")\n        .setContentText(text)\n        .setContentIntent(pending)\n        .setPriority(NotificationCompat.PRIORITY_HIGH) // [59v71] 横幅\n        .setCategory(NotificationCompat.CATEGORY_REMINDER)\n        .setAutoCancel(true)\n        .build()\n    manager?.notify(scheduleId.hashCode(), notification)\n}\n\nclass WatchRoomReminderReceiver71 : BroadcastReceiver() { // [59v71] 精确闹钟到点发高重要通知，不开 App 也弹\n    override fun onReceive(context: Context, intent: Intent) {\n        showWatchReminder71(\n            context,\n            intent.getStringExtra("scheduleId").orEmpty(),\n            intent.getStringExtra("nickname").orEmpty(),\n            intent.getStringExtra("title").orEmpty(),\n            intent.getStringExtra("episodeName").orEmpty(),\n        )\n    }\n}\n\nclass WatchRoomReminderWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) { // [59v43][59v71] 兜底补发\n    override suspend fun doWork(): Result {\n        showWatchReminder71(\n            applicationContext,\n            inputData.getString("scheduleId").orEmpty(),\n            inputData.getString("nickname").orEmpty(),\n            inputData.getString("title").orEmpty(),\n            inputData.getString("episodeName").orEmpty(),\n        )\n        return Result.success()\n    }\n}\n'), ('    val exactAlarmDegraded71: Boolean = false, // [59v71] 精确闹钟未授权时降级提醒，UI 明说可能延迟\n', '    val exactAlarmDegraded71: Boolean = false, // [59v71] 精确闹钟未授权时降级提醒，UI 明说可能延迟\n    val pendingLeave71: Boolean = false, // [59v71] 未连接退出待补发中，大厅据此显强制本地退出逃生口\n'), ('        _state.update { it.copy(connecting = true, error = "未连接，退出将在重连后完成，不会留重复成员") }\n', '        _state.update { it.copy(connecting = true, pendingLeave71 = true, error = "未连接，退出将在重连后完成，不会留重复成员") } // [59v71]\n'), ('        _state.update { it.copy(connecting = true, error = "未连接，解散将在重连后完成") }\n', '        _state.update { it.copy(connecting = true, pendingLeave71 = true, error = "未连接，解散将在重连后完成") } // [59v71]\n'), ('        pendingLeaveKind71 = if (parts.getOrElse(1) { "leave" } == "dissolve") "dissolve" else "leave"\n        if (pendingLeaveRoom71.isEmpty()) clearPendingLeave71(context)\n', '        pendingLeaveKind71 = if (parts.getOrElse(1) { "leave" } == "dissolve") "dissolve" else "leave"\n        if (pendingLeaveRoom71.isEmpty()) {\n            clearPendingLeave71(context)\n        } else { // [59v71] 杀进程重启读回待补发退出，大厅逃生口同步显\n            _state.update { it.copy(pendingLeave71 = true, connecting = true) }\n        }\n'), ('    private fun clearPendingLeave71(context: Context? = AppContextHolder.context()) { // [59v71]\n        pendingLeaveRoom71 = ""\n        pendingLeaveKind71 = "leave"\n        context?.let { prefs(it).edit().remove(KEY_PENDING_LEAVE71).apply() }\n    }\n', '    private fun clearPendingLeave71(context: Context? = AppContextHolder.context()) { // [59v71]\n        pendingLeaveRoom71 = ""\n        pendingLeaveKind71 = "leave"\n        context?.let { prefs(it).edit().remove(KEY_PENDING_LEAVE71).apply() }\n        _state.update { it.copy(pendingLeave71 = false) } // [59v71] 逃生口随待补发清掉同步收起\n    }\n'), ('        _state.update { it.copy(connecting = true) }\n        connect(context.applicationContext, pendingLeaveRoom71, payload71)\n    }\n\n    fun transferOwner(memberId: String) {\n', '        _state.update { it.copy(connecting = true) }\n        connect(context.applicationContext, pendingLeaveRoom71, payload71)\n    }\n\n    fun forceLocalLeave71() { // [59v71] 逃生口：仅 pendingLeave 未连接退出等待时由大厅二次确认调用，正常 leave 不走这里\n        if (pendingLeaveRoom71.isEmpty()) return // [59v71] 无待补发退出不误清正常房间\n        // clearLocalRoom 一并清 pendingLeave/resumeToken/ownerToken/selfId/roomCode 与落盘凭证，\n        // cancel reconnectJob、关 socket、socketGeneration+1 停重连，回入口后可建/进新房。\n        // 服务端没收到 leave，旧连接/旧成员可能残留，靠服务端离线清理稍后自动清（UI 文案明说）。\n        clearLocalRoom("已强制本地退出，可创建或加入新房间；服务端旧连接可能稍后自动清理")\n    }\n\n    fun transferOwner(memberId: String) {\n'), ('        val isProposer71 = (schedule.proposerId.isNotEmpty() && schedule.proposerId == _state.value.selfId) ||\n            (schedule.id == _state.value.appointmentSchedule?.id && appointmentIsProposer71) ||\n            (_state.value.selfId.isEmpty() && schedule.proposerNickname.isNotEmpty() &&\n                schedule.proposerNickname == _state.value.nickname.trim()) // [59v71] 落盘角色优先，旧数据昵称兜底；新建约定房不依赖旧房\n', '        val isProposer71 = isAppointmentProposer71(schedule) // [59v71] 落盘角色优先，旧数据昵称兜底；新建约定房不依赖旧房\n'), ('            appointment = true,\n            appointmentTargetNickname = appointmentOtherName(schedule),\n        )\n    }\n\n    private fun recordLastPosition() { // [59v43] 每 10 秒/退出时记最后停播位置\n', '            appointment = true,\n            appointmentTargetNickname = appointmentOtherName(schedule),\n        )\n    }\n\n    fun isAppointmentProposer71(schedule: WatchSchedule): Boolean { // [59v71] 本机是否发起人单源判定，Manager/UI 同口径\n        return (schedule.proposerId.isNotEmpty() && schedule.proposerId == _state.value.selfId) ||\n            (schedule.id == _state.value.appointmentSchedule?.id && appointmentIsProposer71) ||\n            (_state.value.selfId.isEmpty() && schedule.proposerNickname.isNotEmpty() &&\n                schedule.proposerNickname == _state.value.nickname.trim()) // [59v71] 旧数据昵称兜底\n    }\n\n    fun createAppointmentRoomAsInvitee71(context: Context, schedule: WatchSchedule) { // [59v71] 被约人到点房主没来：自己建约定房进大厅分享房码，不干等\n        if (_state.value.inRoom || _state.value.connecting) return // [59v71] 已在房/建房中不重复建\n        if (System.currentTimeMillis() < schedule.scheduledAtMs) { // [59v71] 到点后才给自建，防提前重复房\n            setError("还没到约定时间，到点后房主没来再建房")\n            return\n        }\n        if (isAppointmentProposer71(schedule)) { // [59v71] 发起人原路不变\n            enterPlaybackForSchedule(context, schedule)\n            return\n        }\n        val nickname = _state.value.nickname.trim()\n        if (nickname.isEmpty()) {\n            setError("请先在入口页填写昵称")\n            return\n        }\n        val appContext = context.applicationContext\n        val lastPos = prefs(appContext).getLong(KEY_LAST_POS + schedule.vodId.hashCode(), 0L)\n        if (lastPos > 0L) scheduledResumePositionMs = lastPos\n        val initial = localPlaybackInput()?.takeIf { it.vodId == schedule.vodId }?.copy(\n            episodeIndex = schedule.episodeIndex,\n            episodeName = "第" + (schedule.episodeIndex + 1) + "集",\n            positionMs = lastPos,\n            playing = true,\n        )\n        pendingEnterScheduleId = null // [59v71] 先进大厅分享房间码给发起人，不直进播放\n        createRoom(\n            context = context,\n            nickname = nickname,\n            password = "",\n            initialPlayback = initial,\n            isPublic = false,\n            showTitle = false,\n            description = "",\n            appointment = true, // [59v71] 约定房，只放发起人昵称进房\n            appointmentTargetNickname = schedule.proposerNickname.ifEmpty { appointmentOtherName(schedule) },\n        )\n    }\n\n    private fun recordLastPosition() { // [59v43] 每 10 秒/退出时记最后停播位置\n')], 'avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt': [('import android.Manifest\n', 'import android.Manifest\n\nimport android.net.Uri // [59v71]\nimport android.provider.Settings // [59v71]\n'), ('        Text(\n            text = "备注：成员同订阅源最稳；不同源会自动搜同名剧集跟随。",\n            style = MaterialTheme.typography.labelSmall,\n            color = MaterialTheme.colorScheme.onSurfaceVariant,\n        )\n', '        Text(\n            text = "备注：成员同订阅源最稳；不同源会自动搜同名剧集跟随。",\n            style = MaterialTheme.typography.labelSmall,\n            color = MaterialTheme.colorScheme.onSurfaceVariant,\n        )\n        WatchScheduleNoticeCard71(state) // [59v71] 房外入口页也挂到点提醒卡，进入播放常驻到约定+24h\n'), ('                Text(if (mode == 0) "创建并进入大厅" else "加入房间")\n', '                Text(if (mode == 0) "创建并进入大厅" else if (roomCode.trim() == state.roomCode && state.roomCode.isNotEmpty()) "重新连接" else "加入房间") // [59v71] 同房码走 resume 显重新连接\n'), ('                        Spacer(Modifier.height(4.dp))\n                        Text(\n                            text = "到约定时间会弹提示，点“进入播放”进房一起看。",\n                            style = MaterialTheme.typography.bodySmall,\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n                    }\n                },\n                confirmButton = {\n                    TextButton(onClick = { showAppointmentDialog = false }) { Text("关闭") } // [59v61] 关闭放 confirmButton 槽（M3 AlertDialog confirmButton 必填、无默认值）\n                },\n                dismissButton = {\n                    TextButton(onClick = { confirmCancelAppointment = true }) { Text("删除本机提醒") } // [59v63][59v70] 房外诚实版：只删本机，对方仍显示已约，不写取消\n                },\n', '                        Spacer(Modifier.height(4.dp))\n                        val arrived71 = System.currentTimeMillis() >= appointment.scheduledAtMs // [59v71]\n                        Text(\n                            text = if (arrived71) {\n                                "已到约定时间，点“进入播放”进房一起看。"\n                            } else {\n                                "到约定时间（" + WatchRoomManager.formatScheduleTime(appointment.scheduledAtMs) + "）点“进入播放”进房一起看，到点前按钮置灰。"\n                            },\n                            style = MaterialTheme.typography.bodySmall,\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n                        if (Build.VERSION.SDK_INT >= 31 && !WatchRoomManager.canExactAlarm71(context)) { // [59v71] 精确闹钟未授权引导+降级明说\n                            Spacer(Modifier.height(4.dp))\n                            Text(\n                                text = "精确提醒未开启，到点通知可能延迟。",\n                                style = MaterialTheme.typography.bodySmall,\n                                color = MaterialTheme.colorScheme.error,\n                            )\n                            TextButton(onClick = {\n                                runCatching {\n                                    context.startActivity(\n                                        Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM)\n                                            .setData(Uri.parse("package:" + context.packageName)),\n                                    )\n                                }\n                            }) { Text("去开启精确提醒") }\n                        }\n                        Row {\n                            TextButton(onClick = { confirmCancelAppointment = true }) { Text("删除本机提醒") } // [59v63][59v70] 房外诚实版：只删本机，对方仍显示已约，不写取消\n                            TextButton(onClick = { showAppointmentDialog = false }) { Text("关闭") }\n                        }\n                    }\n                },\n                confirmButton = {\n                    val arrived71 = System.currentTimeMillis() >= appointment.scheduledAtMs // [59v71] 到点前置灰显时间\n                    TextButton(\n                        onClick = {\n                            showAppointmentDialog = false\n                            WatchRoomManager.enterPlaybackForSchedule(context, appointment) // [59v71] 发起人新建约定房，不依赖旧房\n                        },\n                        enabled = arrived71,\n                    ) { Text(if (arrived71) "进入播放" else "进入播放（" + WatchRoomManager.formatScheduleTime(appointment.scheduledAtMs) + "）") }\n                },\n                dismissButton = {},\n'), ('        state.scheduleNotice?.let { notice -> // [59v43] 24 小时内过期未提醒补发站内卡\n            Spacer(Modifier.height(10.dp))\n            Card(\n                colors = CardDefaults.cardColors(\n                    containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f),\n                ),\n                shape = RoundedCornerShape(16.dp),\n                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),\n                modifier = Modifier.fillMaxWidth(),\n            ) {\n                Row(\n                    modifier = Modifier.padding(horizontal = 16.dp, vertical = 10.dp),\n                    verticalAlignment = Alignment.CenterVertically,\n                ) {\n                    Text(\n                        text = notice,\n                        style = MaterialTheme.typography.bodyMedium,\n                        color = MaterialTheme.colorScheme.onSurface,\n                        modifier = Modifier.weight(1f),\n                    )\n                    WatchRoomManager.activeScheduleForSelf()?.let { schedule -> // [59v57] 到时间提醒本身就是进房入口：点进入播放进房起播\n                        TextButton(onClick = { WatchRoomManager.enterPlaybackForSchedule(context, schedule) }) { Text("进入播放") }\n                    }\n                    TextButton(onClick = { WatchRoomManager.clearScheduleNotice() }) { Text("知道了") }\n                }\n            }\n        }\n', '        WatchScheduleNoticeCard71(state) // [59v71] 大厅/入口共用单源提醒卡\n'), ('@Composable\nprivate fun WatchRoomEntry(\n', '@Composable\nprivate fun WatchScheduleNoticeCard71(state: WatchRoomState) { // [59v71] 到点提醒卡单源：大厅与房外入口共用，卡计数不增（62 下游计数锁）\n    val context = LocalContext.current\n    state.scheduleNotice?.let { notice ->\n        Spacer(Modifier.height(10.dp))\n        Card(\n            colors = CardDefaults.cardColors(\n                containerColor = MaterialTheme.colorScheme.surfaceContainer.copy(alpha = 0.72f),\n            ),\n            shape = RoundedCornerShape(16.dp),\n            border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.45f)),\n            modifier = Modifier.fillMaxWidth(),\n        ) {\n            Row(\n                modifier = Modifier.padding(horizontal = 16.dp, vertical = 10.dp),\n                verticalAlignment = Alignment.CenterVertically,\n            ) {\n                Text(\n                    text = notice,\n                    style = MaterialTheme.typography.bodyMedium,\n                    color = MaterialTheme.colorScheme.onSurface,\n                    modifier = Modifier.weight(1f),\n                )\n                (WatchRoomManager.activeScheduleForSelf() ?: WatchRoomManager.persistedAppointment())?.let { schedule ->\n                    TextButton(onClick = { WatchRoomManager.enterPlaybackForSchedule(context, schedule) }) { Text("进入播放") }\n                }\n                TextButton(onClick = { WatchRoomManager.clearScheduleNotice() }) { Text("知道了") }\n            }\n        }\n    }\n}\n\n@Composable\nprivate fun WatchRoomEntry(\n'), ('                TextButton(\n                    onClick = { WatchRoomManager.dismissEasterEgg(context) }, // [59v49] 真正看到并点关闭才记已弹\n                    modifier = Modifier.width(240.dp).height(48.dp),\n                ) { Text("稍后再进", color = Color.White.copy(alpha = 0.85f)) }\n', '                TextButton(\n                    onClick = { WatchRoomManager.snoozeEasterEgg71(context) }, // [59v71] 稍后再进只关本次 snooze，不写永不再弹，已约入口常驻\n                    modifier = Modifier.width(240.dp).height(48.dp),\n                ) { Text("稍后再进", color = Color.White.copy(alpha = 0.85f)) }\n'), ('        items(state.members, key = { it.memberId }) { member ->\n            WatchMemberRow(state = state, member = member, enabled = enabled, onSchedule = onSchedule, onDark = onDark) // [59v41][59v43][59v45][59v69]\n        }\n', '        items(state.members.filterNot { WatchRoomManager.isStaleDuplicate71(it) }, key = { it.memberId }) { member -> // [59v71] 同昵称旧连接折叠\n            WatchMemberRow(state = state, member = member, enabled = enabled, onSchedule = onSchedule, onDark = onDark) // [59v41][59v43][59v45][59v69]\n        }\n        val staleCount71 = state.members.count { WatchRoomManager.isStaleDuplicate71(it) } // [59v71]\n        if (staleCount71 > 0) {\n            item {\n                Text(\n                    text = "另有 " + staleCount71 + " 个旧连接（已离线）",\n                    color = if (onDark) WatchOnDarkMuted69 else MaterialTheme.colorScheme.onSurfaceVariant,\n                    style = MaterialTheme.typography.bodySmall,\n                )\n            }\n        }\n'), ('                        state.members.forEach { member ->\n', '                        state.members.filterNot { WatchRoomManager.isStaleDuplicate71(it) }.forEach { member -> // [59v71] 半屏同折叠旧连接\n'), ('                state.members\n                    .sortedWith(\n', '                state.members\n                    .filterNot { WatchRoomManager.isStaleDuplicate71(it) } // [59v71] 全屏同折叠旧连接\n                    .sortedWith(\n'), ('private fun memberStatusText(state: WatchRoomState, member: WatchMember): String { // [59v41]\n', 'private fun memberStatusText(state: WatchRoomState, member: WatchMember): String { // [59v41]\n    if (WatchRoomManager.isStaleDuplicate71(member)) return "旧连接 · 已离线" // [59v71] 兜底标注，不冒充在线成员\n'), ('    return {\n        if (Build.VERSION.SDK_INT >= 33 &&\n            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED\n        ) {\n            val prefs70 = context.getSharedPreferences("watch_room_private", Context.MODE_PRIVATE)\n            if (!prefs70.getBoolean("notif_perm_asked_70", false)) {\n                prefs70.edit().putBoolean("notif_perm_asked_70", true).apply()\n                launcher.launch(Manifest.permission.POST_NOTIFICATIONS)\n            }\n        }\n    }\n', '    return {\n        if (Build.VERSION.SDK_INT >= 33 &&\n            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED\n        ) {\n            val prefs70 = context.getSharedPreferences("watch_room_private", Context.MODE_PRIVATE)\n            if (!prefs70.getBoolean("notif_perm_asked_70", false)) {\n                prefs70.edit().putBoolean("notif_perm_asked_70", true).apply()\n                launcher.launch(Manifest.permission.POST_NOTIFICATIONS)\n            }\n        }\n        if (Build.VERSION.SDK_INT >= 31 && !WatchRoomManager.canExactAlarm71(context)) { // [59v71] 精确闹钟未授权降级提示一次，引导在已约弹窗\n            val prefs71 = context.getSharedPreferences("watch_room_private", Context.MODE_PRIVATE)\n            if (!prefs71.getBoolean("exact_alarm_asked_71", false)) {\n                prefs71.edit().putBoolean("exact_alarm_asked_71", true).apply()\n                Toast.makeText(context, "精确提醒未开启，到点通知可能延迟，可在已约详情里开启", Toast.LENGTH_LONG).show()\n            }\n        }\n    }\n'), ('                    } else if (schedule.status == "confirmed") {\n                        Button(\n                            onClick = { WatchRoomManager.enterPlaybackForSchedule(context, schedule) },\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text("进入播放") }\n', '                    } else if (schedule.status == "confirmed") {\n                        val arrived71 = System.currentTimeMillis() >= schedule.scheduledAtMs // [59v71] 到点前置灰\n                        Button(\n                            onClick = { WatchRoomManager.enterPlaybackForSchedule(context, schedule) },\n                            enabled = arrived71,\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        ) { Text(if (arrived71) "进入播放" else "未到约定时间") }\n'), ('import androidx.compose.ui.graphics.Color\n', 'import androidx.compose.ui.graphics.Color\nimport androidx.compose.ui.graphics.luminance // [59v71] 半屏可读性对比度兜底\n'), ('private val WatchOnDarkError69 = Color(0xFFFF8A80)\n', 'private val WatchOnDarkError69 = Color(0xFFFF8A80)\n\n// [59v71] 半屏可读性单源：动态种子(黄/棕/莫奈/单色)下前景与底对比不足4.5时回退中性token，不新增写死hex\nprivate fun watchContrast71(a: Color, b: Color): Float {\n    val la = a.luminance()\n    val lb = b.luminance()\n    val hi = maxOf(la, lb)\n    val lo = minOf(la, lb)\n    return (hi + 0.05f) / (lo + 0.05f)\n}\n\n@Composable\nprivate fun watchReadable71(background: Color, preferred: Color): Color {\n    if (watchContrast71(background, preferred) >= 4.5f) return preferred\n    val scheme71 = MaterialTheme.colorScheme\n    return listOf(scheme71.onSurface, scheme71.surface, scheme71.inverseOnSurface, scheme71.inverseSurface)\n        .maxByOrNull { watchContrast71(background, it) } ?: preferred\n}\n\n@Composable\nprivate fun watchPair71(container: Color, content: Color): Pair<Color, Color> {\n    if (watchContrast71(container, content) >= 4.5f) return container to content\n    val scheme71 = MaterialTheme.colorScheme // [59v71] 配对不足整对回退中性反色面，浅/深/纯黑都高对比\n    return scheme71.inverseSurface to scheme71.inverseOnSurface\n}\n'), ('                    TextButton(onClick = { WatchRoomManager.setDnd(context, !state.dndEnabled) }) { // [59v43] 半屏月亮放面板头部\n                        Text(if (state.dndEnabled) "勿扰开" else "勿扰")\n                    }\n                    Surface(\n                        color = MaterialTheme.colorScheme.primaryContainer,\n                        contentColor = MaterialTheme.colorScheme.onPrimaryContainer,\n                        shape = RoundedCornerShape(percent = 50),\n                    ) {\n', '                    Spacer(Modifier.width(6.dp)) // [59v71] 勿扰次级胶囊与播放中同套中性高对比，不用种子棕底深字\n                    Surface(\n                        color = if (state.dndEnabled) MaterialTheme.colorScheme.inverseSurface else MaterialTheme.colorScheme.surfaceContainerHighest,\n                        contentColor = if (state.dndEnabled) MaterialTheme.colorScheme.inverseOnSurface else MaterialTheme.colorScheme.onSurface,\n                        shape = RoundedCornerShape(percent = 50),\n                        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),\n                        modifier = Modifier.clickable { WatchRoomManager.setDnd(context, !state.dndEnabled) },\n                    ) {\n                        Text(\n                            text = if (state.dndEnabled) "勿扰开" else "勿扰",\n                            style = MaterialTheme.typography.labelMedium,\n                            fontWeight = FontWeight.SemiBold,\n                            maxLines = 1,\n                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),\n                        )\n                    }\n                    Spacer(Modifier.width(6.dp))\n                    Surface(\n                        color = MaterialTheme.colorScheme.inverseSurface, // [59v71] 播放中状态胶囊中性反色实底，种子色不参与\n                        contentColor = MaterialTheme.colorScheme.inverseOnSurface,\n                        shape = RoundedCornerShape(percent = 50),\n                    ) {\n'), ('                        Text(\n                            text = memberStatusText(state, member),\n                            style = MaterialTheme.typography.bodySmall,\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n                    }\n                    Column(horizontalAlignment = Alignment.End) {\n                        if (member.memberId != state.selfId) {\n                            TextButton(\n                                onClick = { WatchRoomManager.sendNudge(member.memberId) },\n                                enabled = state.connected && member.memberId !in state.pendingNudgeTargets70, // [59v70] 离线禁用+防重\n                            ) { Text("拍一拍") }\n                            TextButton(onClick = { WatchRoomManager.toggleMuteMember(member.memberId) }) {\n                                Text(if (WatchRoomManager.isMemberMuted(member.memberId)) "已静音" else "静音")\n                            }\n                            TextButton(onClick = { scheduleTarget = member }) { Text("约看") }\n                        }\n                        TextButton(onClick = { selectedMember = null }) { Text("关闭") }\n                    }\n', '                        Text(\n                            text = memberStatusText(state, member),\n                            style = MaterialTheme.typography.bodySmall,\n                            color = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.onSurfaceVariant), // [59v71] 副标题对比兜底\n                        )\n                    }\n                    Column(horizontalAlignment = Alignment.End) {\n                        val memberBtn71 = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary)) // [59v71] 成员卡按钮前景重绑\n                        if (member.memberId != state.selfId) {\n                            TextButton(\n                                onClick = { WatchRoomManager.sendNudge(member.memberId) },\n                                enabled = state.connected && member.memberId !in state.pendingNudgeTargets70, // [59v70] 离线禁用+防重\n                                colors = memberBtn71,\n                            ) { Text("拍一拍") }\n                            TextButton(onClick = { WatchRoomManager.toggleMuteMember(member.memberId) }, colors = memberBtn71) {\n                                Text(if (WatchRoomManager.isMemberMuted(member.memberId)) "已静音" else "静音")\n                            }\n                            TextButton(onClick = { scheduleTarget = member }, colors = memberBtn71) { Text("约看") }\n                        }\n                        TextButton(onClick = { selectedMember = null }, colors = memberBtn71) { Text("关闭") }\n                    }\n'), ('                    if (showScheduleDetail) {\n                        AlertDialog(\n                            onDismissRequest = { showScheduleDetail = false },\n                            title = { Text("约看") },\n                            text = { WatchScheduleCard(state = state, schedule = schedule) },\n                            confirmButton = {\n                                TextButton(onClick = { showScheduleDetail = false }) { Text("关闭") }\n                            },\n                        )\n', '                    if (showScheduleDetail) {\n                        AlertDialog(\n                            onDismissRequest = { showScheduleDetail = false },\n                            titleContentColor = MaterialTheme.colorScheme.onSurface, // [59v71] 弹窗标题前景重绑，不吃种子深字\n                            textContentColor = MaterialTheme.colorScheme.onSurface, // [59v71] 正文不用variant压半透明底\n                            title = { Text("约看") },\n                            text = { WatchScheduleCard(state = state, schedule = schedule) },\n                            confirmButton = {\n                                TextButton(\n                                    onClick = { showScheduleDetail = false },\n                                    colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary)),\n                                ) { Text("关闭") }\n                            },\n                        )\n'), ('                if (showScheduleDetail) { // [59v45]\n                    WatchRoomManager.activeScheduleForSelf()?.let { schedule ->\n                        AlertDialog(\n                            onDismissRequest = { showScheduleDetail = false },\n                            title = { Text("约看") },\n                            text = { WatchScheduleCard(state = state, schedule = schedule) },\n                            confirmButton = {\n                                TextButton(onClick = { showScheduleDetail = false }) { Text("关闭") }\n                            },\n                        )\n', '                if (showScheduleDetail) { // [59v45]\n                    WatchRoomManager.activeScheduleForSelf()?.let { schedule ->\n                        AlertDialog(\n                            onDismissRequest = { showScheduleDetail = false },\n                            titleContentColor = MaterialTheme.colorScheme.onSurface, // [59v71] 弹窗标题前景重绑，不吃种子深字\n                            textContentColor = MaterialTheme.colorScheme.onSurface, // [59v71] 正文不用variant压半透明底\n                            title = { Text("约看") },\n                            text = { WatchScheduleCard(state = state, schedule = schedule) },\n                            confirmButton = {\n                                TextButton(\n                                    onClick = { showScheduleDetail = false },\n                                    colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary)),\n                                ) { Text("关闭") }\n                            },\n                        )\n'), ('            OutlinedButton(\n                onClick = { confirmLeave = true },\n                shape = RoundedCornerShape(14.dp),\n                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant),\n                colors = ButtonDefaults.outlinedButtonColors(\n                    contentColor = MaterialTheme.colorScheme.onSurfaceVariant,\n                ),\n                modifier = Modifier\n                    .weight(1f)\n                    .height(46.dp),\n            ) { Text("退出房间") }\n            if (state.isOwner) {\n                Button(\n                    onClick = { confirmDissolve = true },\n                    shape = RoundedCornerShape(14.dp),\n                    colors = ButtonDefaults.buttonColors(\n                        containerColor = MaterialTheme.colorScheme.errorContainer,\n                        contentColor = MaterialTheme.colorScheme.onErrorContainer,\n                    ),\n', '            OutlinedButton(\n                onClick = { confirmLeave = true },\n                shape = RoundedCornerShape(14.dp),\n                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline), // [59v71] 退出描边抬一档\n                colors = ButtonDefaults.outlinedButtonColors(\n                    containerColor = MaterialTheme.colorScheme.surfaceContainerHigh, // [59v71] 实底不透视频/面板\n                    contentColor = MaterialTheme.colorScheme.onSurface, // [59v71] 不用variant灰字\n                ),\n                modifier = Modifier\n                    .weight(1f)\n                    .height(46.dp),\n            ) { Text("退出房间") }\n            if (state.isOwner) {\n                val dissolvePair71 = watchPair71(MaterialTheme.colorScheme.errorContainer, MaterialTheme.colorScheme.onErrorContainer) // [59v71] 解散配对对比兜底\n                Button(\n                    onClick = { confirmDissolve = true },\n                    shape = RoundedCornerShape(14.dp),\n                    colors = ButtonDefaults.buttonColors(\n                        containerColor = dissolvePair71.first,\n                        contentColor = dissolvePair71.second,\n                    ),\n'), ('    if (confirmLeave) {\n        AlertDialog(\n            onDismissRequest = { confirmLeave = false },\n            title = { Text("退出房间？") },\n            text = {\n                Text(\n                    if (state.isOwner) {\n                        "退出后房主会转给在线成员，房间不会解散。"\n                    } else {\n                        "退出后将不再跟随房主播放。"\n                    },\n                )\n            },\n            confirmButton = {\n                TextButton(\n                    onClick = {\n                        confirmLeave = false\n                        WatchRoomManager.leaveRoom()\n                    },\n                ) { Text("退出") }\n            },\n            dismissButton = {\n                TextButton(onClick = { confirmLeave = false }) { Text("取消") }\n            },\n        )\n    }\n    if (confirmDissolve) {\n        AlertDialog(\n            onDismissRequest = { confirmDissolve = false },\n            title = { Text("解散房间？") },\n            text = { Text("所有成员都会被断开，聊天和播放状态不再保留。") },\n            confirmButton = {\n                TextButton(\n                    onClick = {\n                        confirmDissolve = false\n                        WatchRoomManager.dissolveRoom()\n                    },\n                ) { Text("解散") }\n            },\n            dismissButton = {\n                TextButton(onClick = { confirmDissolve = false }) { Text("取消") }\n            },\n        )\n    }\n    if (showScheduleDialog) { // [59v57] 大厅已约弹窗：右上角点开，主体不留卡片\n', '    if (confirmLeave) {\n        AlertDialog(\n            onDismissRequest = { confirmLeave = false },\n            titleContentColor = MaterialTheme.colorScheme.onSurface, // [59v71] 弹窗前景重绑\n            textContentColor = MaterialTheme.colorScheme.onSurface, // [59v71]\n            title = { Text("退出房间？") },\n            text = {\n                Text(\n                    if (state.isOwner) {\n                        "退出后房主会转给在线成员，房间不会解散。"\n                    } else {\n                        "退出后将不再跟随房主播放。"\n                    },\n                )\n            },\n            confirmButton = {\n                TextButton(\n                    onClick = {\n                        confirmLeave = false\n                        WatchRoomManager.leaveRoom()\n                    },\n                    colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary)),\n                ) { Text("退出") }\n            },\n            dismissButton = {\n                TextButton(onClick = { confirmLeave = false }, colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary))) { Text("取消") }\n            },\n        )\n    }\n    if (confirmDissolve) {\n        AlertDialog(\n            onDismissRequest = { confirmDissolve = false },\n            titleContentColor = MaterialTheme.colorScheme.onSurface, // [59v71]\n            textContentColor = MaterialTheme.colorScheme.onSurface, // [59v71]\n            title = { Text("解散房间？") },\n            text = { Text("所有成员都会被断开，聊天和播放状态不再保留。") },\n            confirmButton = {\n                TextButton(\n                    onClick = {\n                        confirmDissolve = false\n                        WatchRoomManager.dissolveRoom()\n                    },\n                    colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.error)),\n                ) { Text("解散") }\n            },\n            dismissButton = {\n                TextButton(onClick = { confirmDissolve = false }, colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary))) { Text("取消") }\n            },\n        )\n    }\n    if (showScheduleDialog) { // [59v57] 大厅已约弹窗：右上角点开，主体不留卡片\n'), ('    if (confirmLeave) {\n        AlertDialog(\n            onDismissRequest = { confirmLeave = false },\n            title = { Text("退出房间？") },\n            text = {\n                Text(\n                    if (state.isOwner) {\n                        "退出后房主会转给在线成员，房间不会解散。"\n                    } else {\n                        "退出后将不再跟随房主播放。"\n                    },\n                )\n            },\n            confirmButton = {\n                TextButton(\n                    onClick = {\n                        confirmLeave = false\n                        WatchRoomManager.leaveRoom()\n                    },\n                ) { Text("退出") }\n            },\n            dismissButton = {\n                TextButton(onClick = { confirmLeave = false }) { Text("取消") }\n            },\n        )\n    }\n    if (confirmDissolve) {\n        AlertDialog(\n            onDismissRequest = { confirmDissolve = false },\n            title = { Text("解散房间？") },\n            text = { Text("所有成员都会被断开，聊天和播放状态不再保留。") },\n            confirmButton = {\n                TextButton(\n                    onClick = {\n                        confirmDissolve = false\n                        WatchRoomManager.dissolveRoom()\n                    },\n                ) { Text("解散") }\n            },\n            dismissButton = {\n                TextButton(onClick = { confirmDissolve = false }) { Text("取消") }\n            },\n        )\n    }\n    scheduleTarget?.let { WatchScheduleSheet(member = it, onDismiss = { scheduleTarget = null }) } // [59v43]\n', '    if (confirmLeave) {\n        AlertDialog(\n            onDismissRequest = { confirmLeave = false },\n            titleContentColor = MaterialTheme.colorScheme.onSurface, // [59v71] 弹窗前景重绑\n            textContentColor = MaterialTheme.colorScheme.onSurface, // [59v71]\n            title = { Text("退出房间？") },\n            text = {\n                Text(\n                    if (state.isOwner) {\n                        "退出后房主会转给在线成员，房间不会解散。"\n                    } else {\n                        "退出后将不再跟随房主播放。"\n                    },\n                )\n            },\n            confirmButton = {\n                TextButton(\n                    onClick = {\n                        confirmLeave = false\n                        WatchRoomManager.leaveRoom()\n                    },\n                    colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary)),\n                ) { Text("退出") }\n            },\n            dismissButton = {\n                TextButton(onClick = { confirmLeave = false }, colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary))) { Text("取消") }\n            },\n        )\n    }\n    if (confirmDissolve) {\n        AlertDialog(\n            onDismissRequest = { confirmDissolve = false },\n            titleContentColor = MaterialTheme.colorScheme.onSurface, // [59v71]\n            textContentColor = MaterialTheme.colorScheme.onSurface, // [59v71]\n            title = { Text("解散房间？") },\n            text = { Text("所有成员都会被断开，聊天和播放状态不再保留。") },\n            confirmButton = {\n                TextButton(\n                    onClick = {\n                        confirmDissolve = false\n                        WatchRoomManager.dissolveRoom()\n                    },\n                    colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.error)),\n                ) { Text("解散") }\n            },\n            dismissButton = {\n                TextButton(onClick = { confirmDissolve = false }, colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary))) { Text("取消") }\n            },\n        )\n    }\n    scheduleTarget?.let { WatchScheduleSheet(member = it, onDismiss = { scheduleTarget = null }) } // [59v43]\n'), ('    val capsule = WatchRoomManager.scheduleCapsuleText(schedule)\n    Surface(\n        color = if (capsule.second) MaterialTheme.colorScheme.primaryContainer else MaterialTheme.colorScheme.surfaceContainerHigh,\n        contentColor = if (capsule.second) MaterialTheme.colorScheme.onPrimaryContainer else MaterialTheme.colorScheme.onSurface,\n', '    val capsule = WatchRoomManager.scheduleCapsuleText(schedule)\n    val capsulePair71 = if (capsule.second) { // [59v71] 约胶囊种子配对不足回退中性反色\n        watchPair71(MaterialTheme.colorScheme.primaryContainer, MaterialTheme.colorScheme.onPrimaryContainer)\n    } else {\n        MaterialTheme.colorScheme.surfaceContainerHighest to MaterialTheme.colorScheme.onSurface\n    }\n    Surface(\n        color = capsulePair71.first,\n        contentColor = capsulePair71.second,\n        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),\n'), ('        Icon(\n            imageVector = icon,\n            contentDescription = null,\n            tint = MaterialTheme.colorScheme.onSurfaceVariant,\n            modifier = Modifier.size(20.dp),\n        )\n', '        Icon(\n            imageVector = icon,\n            contentDescription = null,\n            tint = MaterialTheme.colorScheme.onSurface, // [59v71] 操作卡图标不用variant压半透明底\n            modifier = Modifier.size(20.dp),\n        )\n'), ('                Spacer(Modifier.height(8.dp))\n                Button(\n                    onClick = onDismiss,\n                    modifier = Modifier\n                        .fillMaxWidth()\n                        .height(48.dp), // [59v59] 关闭放底部通栏按钮，不缩右下角小字\n                ) { Text("关闭") }\n', '                Spacer(Modifier.height(8.dp))\n                val closePair71 = watchPair71(MaterialTheme.colorScheme.primary, MaterialTheme.colorScheme.onPrimary) // [59v71] 关闭按钮配对兜底\n                Button(\n                    onClick = onDismiss,\n                    colors = ButtonDefaults.buttonColors(containerColor = closePair71.first, contentColor = closePair71.second),\n                    modifier = Modifier\n                        .fillMaxWidth()\n                        .height(48.dp), // [59v59] 关闭放底部通栏按钮，不缩右下角小字\n                ) { Text("关闭") }\n'), ('            Surface(\n                color = MaterialTheme.colorScheme.surfaceContainerHigh.copy(alpha = 0.65f),\n                shape = RoundedCornerShape(20.dp), // [59v36]\n                border = BorderStroke(\n                    1.dp,\n                    MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.65f),\n                ),\n', '            Surface(\n                color = MaterialTheme.colorScheme.surfaceContainerHigh, // [59v71] 输入实底，去双层半透明\n                shape = RoundedCornerShape(20.dp), // [59v36]\n                border = BorderStroke(\n                    1.dp,\n                    MaterialTheme.colorScheme.outline,\n                ),\n'), ('                            if (text.isEmpty()) {\n                                Text(\n                                    text = "说点什么",\n                                    color = MaterialTheme.colorScheme.onSurfaceVariant,\n                                    style = TextStyle(fontSize = 14.sp, lineHeight = 19.sp), // [59v36]\n                                    maxLines = 1,\n                                )\n                            }\n', '                            if (text.isEmpty()) {\n                                Text(\n                                    text = "说点什么",\n                                    color = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.onSurfaceVariant), // [59v71] 占位对比兜底\n                                    style = TextStyle(fontSize = 14.sp, lineHeight = 19.sp), // [59v36]\n                                    maxLines = 1,\n                                )\n                            }\n'), ('                    Box(\n                        modifier = Modifier\n                            .height(30.dp) // [59v36]\n                            .clip(RoundedCornerShape(15.dp))\n                            .background(\n                                MaterialTheme.colorScheme.primary.copy(\n                                    alpha = if (text.isBlank()) 0.45f else 1f,\n                                ),\n                            )\n                            .clickable(enabled = enabled && text.isNotBlank()) {\n                                if (WatchRoomManager.sendChat("text", text)) text = "" // [59v41] 失败保留输入\n                            }\n                            .padding(horizontal = 13.dp), // [59v36]\n                        contentAlignment = Alignment.Center,\n                    ) {\n                        Text(\n                            text = "发送",\n                            color = MaterialTheme.colorScheme.onPrimary,\n                            style = TextStyle(fontSize = 13.sp, lineHeight = 19.sp), // [59v36]\n                            fontWeight = FontWeight.SemiBold,\n                            maxLines = 1,\n                            softWrap = false,\n                        )\n                    }\n', '                    val sendPair71 = if (text.isBlank()) { // [59v71] 空输入发送中性实底，不用主色45%透底白字\n                        MaterialTheme.colorScheme.surfaceContainerHighest to MaterialTheme.colorScheme.onSurfaceVariant\n                    } else {\n                        watchPair71(MaterialTheme.colorScheme.primary, MaterialTheme.colorScheme.onPrimary)\n                    }\n                    Box(\n                        modifier = Modifier\n                            .height(30.dp) // [59v36]\n                            .clip(RoundedCornerShape(15.dp))\n                            .background(sendPair71.first)\n                            .clickable(enabled = enabled && text.isNotBlank()) {\n                                if (WatchRoomManager.sendChat("text", text)) text = "" // [59v41] 失败保留输入\n                            }\n                            .padding(horizontal = 13.dp), // [59v36]\n                        contentAlignment = Alignment.Center,\n                    ) {\n                        Text(\n                            text = "发送",\n                            color = sendPair71.second,\n                            style = TextStyle(fontSize = 13.sp, lineHeight = 19.sp), // [59v36]\n                            fontWeight = FontWeight.SemiBold,\n                            maxLines = 1,\n                            softWrap = false,\n                        )\n                    }\n'), ('                (WatchRoomManager.activeScheduleForSelf() ?: WatchRoomManager.persistedAppointment())?.let { schedule ->\n                    TextButton(onClick = { WatchRoomManager.enterPlaybackForSchedule(context, schedule) }) { Text("进入播放") }\n                }\n', '                (WatchRoomManager.activeScheduleForSelf() ?: WatchRoomManager.persistedAppointment())?.let { schedule ->\n                    TextButton(onClick = { WatchRoomManager.enterPlaybackForSchedule(context, schedule) }) { Text("进入播放") }\n                    if (!state.inRoom && System.currentTimeMillis() >= schedule.scheduledAtMs &&\n                        !WatchRoomManager.isAppointmentProposer71(schedule)\n                    ) { // [59v71] 被约人到点房主没来不用干等：自建约定房进大厅分享房码\n                        TextButton(onClick = { WatchRoomManager.createAppointmentRoomAsInvitee71(context, schedule) }) { Text("房主没来，我来建房") }\n                    }\n                }\n'), ('                        val arrived71 = System.currentTimeMillis() >= appointment.scheduledAtMs // [59v71]\n                        Text(\n                            text = if (arrived71) {\n                                "已到约定时间，点“进入播放”进房一起看。"\n                            } else {\n                                "到约定时间（" + WatchRoomManager.formatScheduleTime(appointment.scheduledAtMs) + "）点“进入播放”进房一起看，到点前按钮置灰。"\n                            },\n                            style = MaterialTheme.typography.bodySmall,\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n', '                        val arrived71 = System.currentTimeMillis() >= appointment.scheduledAtMs // [59v71]\n                        val invitee71 = !WatchRoomManager.isAppointmentProposer71(appointment) // [59v71]\n                        Text(\n                            text = when {\n                                arrived71 && invitee71 -> "已到约定时间。房主还没来不用干等：点“房主没来，我来建房”自己建约定房，进大厅把房间码发给发起人；若发起人也建了房，以先分享房码的那个为准，别重复建房。" // [59v71]\n                                arrived71 -> "已到约定时间，点“进入播放”进房一起看。"\n                                else -> "到约定时间（" + WatchRoomManager.formatScheduleTime(appointment.scheduledAtMs) + "）点“进入播放”进房一起看，到点前按钮置灰。"\n                            },\n                            style = MaterialTheme.typography.bodySmall,\n                            color = MaterialTheme.colorScheme.onSurfaceVariant,\n                        )\n                        if (arrived71 && invitee71) { // [59v71] 被约人到点自建入口，发起人原路进入播放不变\n                            TextButton(onClick = {\n                                showAppointmentDialog = false\n                                WatchRoomManager.createAppointmentRoomAsInvitee71(context, appointment)\n                            }) { Text("房主没来，我来建房") }\n                        }\n'), ('                                text = "精确提醒未开启，到点通知可能延迟。",\n', '                                text = "精确提醒未开启（Android 12+ 需单独授权，Android 14+ 默认不授予），到点通知可能延迟几分钟，另有兜底提醒补发。", // [59v71]\n'), ('        WatchScheduleNoticeCard71(state) // [59v71] 大厅/入口共用单源提醒卡\n        Spacer(Modifier.height(10.dp)) // [59v35]\n        WatchRoomPanel(\n', '        WatchScheduleNoticeCard71(state) // [59v71] 大厅/入口共用单源提醒卡\n        if (state.pendingLeave71 && !state.connected) { // [59v71] 离线退出等待逃生口，仅此状态显，正常大厅不显\n            Spacer(Modifier.height(10.dp))\n            Text(\n                text = "退出还没完成：正在等重连补发。一直连不上可强制本地退出，之后能建新房；服务端可能残留旧连接，稍后会自动清理。",\n                style = MaterialTheme.typography.bodySmall,\n                color = MaterialTheme.colorScheme.onSurface,\n            )\n            Spacer(Modifier.height(6.dp))\n            OutlinedButton(\n                onClick = { confirmLeave = true }, // [59v71] 复用退出确认弹窗做二次确认，不新增 AlertDialog 撞 62 计数锁\n                modifier = Modifier\n                    .fillMaxWidth()\n                    .height(48.dp),\n            ) { Text("强制本地退出") }\n        }\n        Spacer(Modifier.height(10.dp)) // [59v35]\n        WatchRoomPanel(\n'), ('        } // [59v38]\n    }\n    }\n    }\n\n    if (confirmLeave) {\n        AlertDialog(\n            onDismissRequest = { confirmLeave = false },\n            titleContentColor = MaterialTheme.colorScheme.onSurface, // [59v71] 弹窗前景重绑\n            textContentColor = MaterialTheme.colorScheme.onSurface, // [59v71]\n            title = { Text("退出房间？") },\n            text = {\n                Text(\n                    if (state.isOwner) {\n                        "退出后房主会转给在线成员，房间不会解散。"\n                    } else {\n                        "退出后将不再跟随房主播放。"\n                    },\n                )\n            },\n            confirmButton = {\n                TextButton(\n                    onClick = {\n                        confirmLeave = false\n                        WatchRoomManager.leaveRoom()\n                    },\n                    colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary)),\n                ) { Text("退出") }\n            },\n', '        } // [59v38]\n    }\n    }\n    }\n\n    if (confirmLeave) {\n        AlertDialog(\n            onDismissRequest = { confirmLeave = false },\n            titleContentColor = MaterialTheme.colorScheme.onSurface, // [59v71] 弹窗前景重绑\n            textContentColor = MaterialTheme.colorScheme.onSurface, // [59v71]\n            title = { Text(if (state.pendingLeave71 && !state.connected) "强制本地退出？" else "退出房间？") }, // [59v71]\n            text = {\n                Text(\n                    when { // [59v71] 二次确认明说只清本机、服务端可能残留\n                        state.pendingLeave71 && !state.connected -> "只清本机：退出等待、重连凭证和成员身份都会清掉，停掉重连并回入口，之后可建新房。服务端可能残留旧连接/旧成员，稍后会自动清理；这不等于服务端已收到退出。"\n                        state.isOwner -> "退出后房主会转给在线成员，房间不会解散。"\n                        else -> "退出后将不再跟随房主播放。"\n                    },\n                )\n            },\n            confirmButton = {\n                TextButton(\n                    onClick = {\n                        confirmLeave = false\n                        if (state.pendingLeave71 && !state.connected) { // [59v71] 逃生口与正常 leave 分流\n                            WatchRoomManager.forceLocalLeave71()\n                        } else {\n                            WatchRoomManager.leaveRoom()\n                        }\n                    },\n                    colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary)),\n                ) { Text(if (state.pendingLeave71 && !state.connected) "强制本地退出" else "退出") }\n            },\n'), ('            Row(\n                modifier = Modifier.padding(horizontal = 16.dp, vertical = 10.dp),\n                verticalAlignment = Alignment.CenterVertically,\n            ) {\n                Text(\n                    text = notice,\n                    style = MaterialTheme.typography.bodyMedium,\n                    color = MaterialTheme.colorScheme.onSurface,\n                    modifier = Modifier.weight(1f),\n                )\n                (WatchRoomManager.activeScheduleForSelf() ?: WatchRoomManager.persistedAppointment())?.let { schedule ->\n                    TextButton(onClick = { WatchRoomManager.enterPlaybackForSchedule(context, schedule) }) { Text("进入播放") }\n                    if (!state.inRoom && System.currentTimeMillis() >= schedule.scheduledAtMs &&\n                        !WatchRoomManager.isAppointmentProposer71(schedule)\n                    ) { // [59v71] 被约人到点房主没来不用干等：自建约定房进大厅分享房码\n                        TextButton(onClick = { WatchRoomManager.createAppointmentRoomAsInvitee71(context, schedule) }) { Text("房主没来，我来建房") }\n                    }\n                }\n                TextButton(onClick = { WatchRoomManager.clearScheduleNotice() }) { Text("知道了") }\n            }\n', '            Column(\n                modifier = Modifier.padding(horizontal = 16.dp, vertical = 10.dp),\n            ) { // [59v71] 文案整行+按钮行，被约人建房按钮不挤压提醒文案\n                Text(\n                    text = notice,\n                    style = MaterialTheme.typography.bodyMedium,\n                    color = MaterialTheme.colorScheme.onSurface,\n                )\n                Row(\n                    modifier = Modifier.fillMaxWidth(),\n                    horizontalArrangement = Arrangement.End,\n                    verticalAlignment = Alignment.CenterVertically,\n                ) {\n                    (WatchRoomManager.activeScheduleForSelf() ?: WatchRoomManager.persistedAppointment())?.let { schedule ->\n                        TextButton(onClick = { WatchRoomManager.enterPlaybackForSchedule(context, schedule) }) { Text("进入播放") }\n                        if (!state.inRoom && System.currentTimeMillis() >= schedule.scheduledAtMs &&\n                            !WatchRoomManager.isAppointmentProposer71(schedule)\n                        ) { // [59v71] 被约人到点房主没来不用干等：自建约定房进大厅分享房码\n                            TextButton(onClick = { WatchRoomManager.createAppointmentRoomAsInvitee71(context, schedule) }) { Text("房主没来，我来建房") }\n                        }\n                    }\n                    TextButton(onClick = { WatchRoomManager.clearScheduleNotice() }) { Text("知道了") }\n                }\n            }\n')], 'avbox/app/src/main/AndroidManifest.xml': [('    <uses-permission android:name="android.permission.VIBRATE" /> <!-- [59v43] 拍一拍短震 -->\n', '    <uses-permission android:name="android.permission.VIBRATE" /> <!-- [59v43] 拍一拍短震 -->\n    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" /> <!-- [59v71] 约定精确闹钟，未授权降级 setAndAllowWhileIdle -->\n'), ('        <activity android:name=".ui.WatchRoomActivity" android:exported="false" android:windowSoftInputMode="adjustResize" /> <!-- [59v1][59v38] -->\n', '        <activity android:name=".ui.WatchRoomActivity" android:exported="false" android:windowSoftInputMode="adjustResize" /> <!-- [59v1][59v38] -->\n        <receiver android:name=".player.WatchRoomReminderReceiver71" android:exported="false" /> <!-- [59v71] 约定精确闹钟接收器 -->\n')]}
TOKENS71 = {'avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt': ['pendingLeaveRoom71', 'snoozeEasterEgg71', 'appointmentIsProposer71', 'isStaleDuplicate71', 'setExactAndAllowWhileIdle', 'watch_room_reminder_high71', 'WatchRoomReminderReceiver71', 'generation71 != socketGeneration', 'resume 且 token 空返回 null', '未连接，退出将在重连后完成', 'forceLocalLeave71', 'createAppointmentRoomAsInvitee71', 'pendingLeave71', 'isAppointmentProposer71'], 'avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt': ['snoozeEasterEgg71', '重新连接', '旧连接（已离线）', '去开启精确提醒', '房外入口页也挂到点提醒卡', 'watchReadable71', 'watchPair71', '播放中状态胶囊中性反色实底', '输入实底，去双层半透明', '强制本地退出', '房主没来，我来建房', '先分享房码'], 'avbox/app/src/main/AndroidManifest.xml': ['SCHEDULE_EXACT_ALARM', 'WatchRoomReminderReceiver71']}
def die71(m):
    print("[59v71] ERROR " + m, file=sys.stderr); sys.exit(1)
for path71, pairs71 in PAIRS71.items():
    if not os.path.isfile(path71):
        die71("missing " + path71)
    t71 = open(path71, encoding="utf-8").read()
    if "[59v71]" in t71:
        for tok71 in TOKENS71[path71]:
            if tok71 not in t71:
                die71("已有 [59v71] 但缺 " + tok71 + " in " + path71)
        print("[59v71] 已应用，跳过 " + path71)
        continue
    for old71, new71 in pairs71:
        if t71.count(old71) != 1:
            die71("锚点计数不符 期望 1 实际 %d in %s: %r" % (t71.count(old71), path71, old71[:80]))
        t71 = t71.replace(old71, new71, 1)
    for tok71 in TOKENS71[path71]:
        if tok71 not in t71:
            die71("补丁后缺 " + tok71 + " in " + path71)
    if t71.count("{") != t71.count("}"):
        die71("括号不平衡 " + path71)
    with open(path71, "w", encoding="utf-8", newline="\n") as f71:
        f71.write(t71)
    print("[59v71] patched " + path71)
print("[59v71] OK")
PYEOF71

# === 59 v72 热修：闹钟冷启动重排/异常降级日志/fired后移 + 约看sheet配对兜底 + 删成员行常驻三项点行开操作卡 ===
python3 - <<'PYEOF72'
import os, sys
PAIRS72 = {'avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt': [('import android.widget.Toast\n', 'import android.widget.Toast\nimport android.util.Log // [59v72] 约定提醒排程/广播/notify 日志\n'), ('            loadAppointmentSchedule(ctx) // [59v46] 读回已确认约定，入口页可为它建约定房\n', '            loadAppointmentSchedule(ctx) // [59v46] 读回已确认约定，入口页可为它建约定房\n            rearmAppointmentReminder72(ctx) // [59v72] 冷启动/覆盖安装重排已确认约定，过点未发补发一次\n'), ('    private fun refreshScheduleReminders(context: Context) { // [59v43] 确认后排本地提醒，取消/拒绝清提醒\n        val appContext = context.applicationContext\n        for (schedule in _state.value.schedules) {\n            if (schedule.status == "confirmed" && schedule.scheduledAtMs > System.currentTimeMillis()) {\n                scheduleReminder(appContext, schedule)\n            } else {\n                cancelReminder(appContext, schedule.id)\n            }\n        }\n    }\n', '    private fun rearmAppointmentReminder72(context: Context) { // [59v72] 冷启动重排：ensureInit 只读约定不排闹钟的漏修\n        val appt72 = _state.value.appointmentSchedule ?: return\n        if (appt72.status != "confirmed") return\n        val now72 = System.currentTimeMillis()\n        if (appt72.scheduledAtMs > now72) {\n            Log.i("HarBox59v72", "rearm id=" + appt72.id + " triggerAt=" + appt72.scheduledAtMs)\n            scheduleReminder(context, appt72)\n        } else if (now72 - appt72.scheduledAtMs <= 24L * 60 * 60 * 1000) {\n            Log.i("HarBox59v72", "rearm overdue show id=" + appt72.id)\n            showWatchReminder71(context, appt72.id, appointmentOtherName(appt72), appt72.title, "第" + (appt72.episodeIndex + 1) + "集")\n        }\n    }\n\n    private fun refreshScheduleReminders(context: Context) { // [59v43] 确认后排本地提醒，取消/拒绝清提醒\n        val appContext = context.applicationContext\n        for (schedule in _state.value.schedules) {\n            val now72 = System.currentTimeMillis()\n            if (schedule.status == "confirmed" && schedule.scheduledAtMs > now72) {\n                scheduleReminder(appContext, schedule)\n            } else if (schedule.status == "confirmed" && now72 - schedule.scheduledAtMs <= 24L * 60 * 60 * 1000) { // [59v72] 确认晚到已过点补发一次，fired 去重\n                showWatchReminder71(appContext, schedule.id, appointmentOtherName(schedule), schedule.title, "第" + (schedule.episodeIndex + 1) + "集")\n            } else {\n                Log.i("HarBox59v72", "refresh cancel id=" + schedule.id + " status=" + schedule.status)\n                cancelReminder(appContext, schedule.id)\n            }\n        }\n    }\n'), ('        val delayMs = schedule.scheduledAtMs - System.currentTimeMillis()\n        if (delayMs <= 0L) return\n', '        val delayMs = schedule.scheduledAtMs - System.currentTimeMillis()\n        if (delayMs <= 0L) { // [59v72] 过点不排，补发走 refresh/rearm\n            Log.i("HarBox59v72", "schedule skip overdue id=" + schedule.id + " triggerAt=" + schedule.scheduledAtMs)\n            return\n        }\n'), ('        val other71 = if (_state.value.selfId.isEmpty()) appointmentOtherName(schedule) else scheduleOtherName(schedule)\n', '        val other71 = if (schedule.id == _state.value.appointmentSchedule?.id || _state.value.selfId.isEmpty()) appointmentOtherName(schedule) else scheduleOtherName(schedule) // [59v72] 冷启动旧 selfId 不判反对方\n'), ('        prefs(context).edit().remove("remind_fired_71_" + schedule.id).apply() // [59v71] 重排清已发标记\n', '        if (prefs(context).getLong("remind_trigger_72_" + schedule.id, 0L) != schedule.scheduledAtMs) { // [59v72] 仅改期清 fired，同 trigger 快照刷新不重置去重\n            prefs(context).edit().remove("remind_fired_71_" + schedule.id).putLong("remind_trigger_72_" + schedule.id, schedule.scheduledAtMs).apply()\n        }\n'), ('        runCatching {\n            WorkManager.getInstance(context)\n                .enqueueUniqueWork("watch-remind-" + schedule.id, ExistingWorkPolicy.REPLACE, request)\n        }\n', '        runCatching {\n            WorkManager.getInstance(context)\n                .enqueueUniqueWork("watch-remind-" + schedule.id, ExistingWorkPolicy.REPLACE, request)\n        }.onFailure { Log.w("HarBox59v72", "work enqueue fail id=" + schedule.id, it) } // [59v72] 兜底排程失败不静默\n'), ('        val am71 = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager\n        if (am71 != null) {\n            val pending71 = reminderPendingIntent71(context, schedule.id, other71, title71, episode71)\n            val canExact71 = Build.VERSION.SDK_INT < 31 || am71.canScheduleExactAlarms()\n            runCatching {\n                if (canExact71) {\n                    am71.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, schedule.scheduledAtMs, pending71) // [59v71] 杀进程/Doze 到点横幅\n                } else {\n                    am71.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, schedule.scheduledAtMs, pending71) // [59v71] 未授权降级，UI 明说可能延迟\n                }\n            }\n            if (_state.value.exactAlarmDegraded71 == canExact71) { // [59v71] 只在变化时写状态\n                _state.update { it.copy(exactAlarmDegraded71 = !canExact71) }\n            }\n        }\n', '        val am71 = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager\n        if (am71 == null) { // [59v72] 无 AlarmManager 不静默\n            Log.w("HarBox59v72", "no AlarmManager id=" + schedule.id)\n            _state.update { it.copy(exactAlarmDegraded71 = true) }\n        } else {\n            val pending71 = reminderPendingIntent71(context, schedule.id, other71, title71, episode71)\n            val canExact71 = Build.VERSION.SDK_INT < 31 || am71.canScheduleExactAlarms()\n            var exactOk72 = canExact71\n            try {\n                if (canExact71) {\n                    am71.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, schedule.scheduledAtMs, pending71) // [59v71] 杀进程/Doze 到点横幅\n                } else {\n                    am71.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, schedule.scheduledAtMs, pending71) // [59v71] 未授权降级，UI 明说可能延迟\n                }\n            } catch (e: SecurityException) { // [59v72] 精确闹钟被拒降级不吞\n                exactOk72 = false\n                Log.w("HarBox59v72", "setExact denied id=" + schedule.id, e)\n                runCatching { am71.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, schedule.scheduledAtMs, pending71) }\n                    .onFailure { Log.w("HarBox59v72", "fallback alarm fail id=" + schedule.id, it) }\n            } catch (e: Exception) {\n                exactOk72 = false\n                Log.w("HarBox59v72", "alarm fail id=" + schedule.id, e)\n            }\n            val wasDegraded72 = _state.value.exactAlarmDegraded71\n            if (wasDegraded72 == exactOk72) {\n                _state.update { it.copy(exactAlarmDegraded71 = !exactOk72) }\n            }\n            if (!exactOk72 && !wasDegraded72) { // [59v72] 降级只提示一次，走 Main scope 防 WS 线程 Toast 崩\n                scope.launch { Toast.makeText(context, "精确提醒未开启，约定提醒可能延迟", Toast.LENGTH_LONG).show() }\n            }\n            Log.i("HarBox59v72", "schedule id=" + schedule.id + " canExact=" + canExact71 + " triggerAt=" + schedule.scheduledAtMs + " exactOk=" + exactOk72)\n        }\n'), ('    private fun cancelReminder(context: Context, scheduleId: String) {\n', '    private fun cancelReminder(context: Context, scheduleId: String) {\n        Log.i("HarBox59v72", "cancelReminder id=" + scheduleId) // [59v72] 撤除留痕\n'), ('    private fun cancelAllScheduleReminders(context: Context) { // [59v43][59v70] 退房/解散只撤未确认/已过期提醒；已确认未到时间保留 WorkManager，到点仍提醒\n', '    private fun cancelAllScheduleReminders(context: Context) { // [59v43][59v70] 退房/解散只撤未确认/已过期提醒；已确认未到时间保留 WorkManager，到点仍提醒\n        Log.i("HarBox59v72", "cancelAll schedules=" + _state.value.schedules.size) // [59v72] 已确认未来保留、absent 不撤\n'), ('    if (prefs71.getBoolean("remind_fired_71_" + scheduleId, false)) return // [59v71] 闹钟/兜底只发一次\n    prefs71.edit()\n        .putBoolean("remind_fired_71_" + scheduleId, true)\n        .putBoolean("reminded_" + scheduleId, true)\n        .apply()\n    val manager = appContext.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager\n', '    if (prefs71.getBoolean("remind_fired_71_" + scheduleId, false)) return // [59v71] 闹钟/兜底只发一次\n    val manager = appContext.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager\n    if (manager == null || !manager.areNotificationsEnabled()) { // [59v72] 通知关不消费 fired，兜底可补\n        Log.w("HarBox59v72", "notify blocked disabled id=" + scheduleId)\n        return\n    }\n'), ('    manager?.notify(scheduleId.hashCode(), notification)\n', '    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&\n        manager.getNotificationChannel("watch_room_reminder_high71")?.importance == NotificationManager.IMPORTANCE_NONE\n    ) { // [59v72] 渠道被关不消费 fired\n        Log.w("HarBox59v72", "notify blocked channel none id=" + scheduleId)\n        return\n    }\n    runCatching { manager.notify(scheduleId.hashCode(), notification) }\n        .onSuccess { // [59v72] notify 成功才写 fired/reminded\n            prefs71.edit().putBoolean("remind_fired_71_" + scheduleId, true).putBoolean("reminded_" + scheduleId, true).commit()\n            Log.i("HarBox59v72", "notify ok id=" + scheduleId)\n        }\n        .onFailure { Log.w("HarBox59v72", "notify fail id=" + scheduleId, it) }\n'), ('    override fun onReceive(context: Context, intent: Intent) {\n        showWatchReminder71(\n', '    override fun onReceive(context: Context, intent: Intent) {\n        Log.i("HarBox59v72", "receiver id=" + intent.getStringExtra("scheduleId").orEmpty()) // [59v72] 广播到达证据\n        showWatchReminder71(\n'), ('    override suspend fun doWork(): Result {\n        showWatchReminder71(\n', '    override suspend fun doWork(): Result {\n        Log.i("HarBox59v72", "worker id=" + inputData.getString("scheduleId").orEmpty()) // [59v72] 兜底到达证据\n        showWatchReminder71(\n')], 'avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt': [('    val askNotif70 = rememberWatchNotifPerm70() // [59v70] 发送约定排提醒前申请通知权限一次\n', '    val askNotif70 = rememberWatchNotifPerm70() // [59v70] 发送约定排提醒前申请通知权限一次\n    val confirmPair72 = watchPair71(MaterialTheme.colorScheme.primaryContainer, MaterialTheme.colorScheme.onPrimaryContainer) // [59v72] 确定/汇总配对兜底\n    val selectedPair72 = watchPair71(MaterialTheme.colorScheme.primary, MaterialTheme.colorScheme.onPrimary) // [59v72] 选中日期配对兜底\n'), ('                                            containerColor = if (day == customDay) MaterialTheme.colorScheme.primary else Color.Transparent,\n                                            contentColor = if (day == customDay) MaterialTheme.colorScheme.onPrimary else MaterialTheme.colorScheme.primary,\n', '                                            containerColor = if (day == customDay) selectedPair72.first else Color.Transparent, // [59v72]\n                                            contentColor = if (day == customDay) selectedPair72.second else MaterialTheme.colorScheme.onSurface, // [59v72] 未选中不用 primary 压玻璃\n'), ('                            Text( // [59v66] 右端滚动提示：还有更多日期可横滑\n                                text = "›",\n                                style = MaterialTheme.typography.titleLarge,\n                                color = MaterialTheme.colorScheme.onSurfaceVariant,\n                                modifier = Modifier.background(MaterialTheme.colorScheme.surface).padding(start = 4.dp, end = 2.dp),\n                            )\n', '                            Text( // [59v66] 右端滚动提示：还有更多日期可横滑\n                                text = "›",\n                                style = MaterialTheme.typography.titleLarge,\n                                color = MaterialTheme.colorScheme.onSurface, // [59v72] 去白底深浅错位\n                                modifier = Modifier.padding(start = 4.dp, end = 2.dp),\n                            )\n'), ('                                colors = ButtonDefaults.buttonColors(\n                                    containerColor = MaterialTheme.colorScheme.primaryContainer,\n                                    contentColor = MaterialTheme.colorScheme.primary,\n                                ),\n', '                                colors = ButtonDefaults.buttonColors(\n                                    containerColor = confirmPair72.first, // [59v72] 确定不再 primary 字压 primaryContainer\n                                    contentColor = confirmPair72.second,\n                                ),\n'), ('                    Surface( // [59v66] 约在收进浅色汇总卡\n                        color = MaterialTheme.colorScheme.primaryContainer,\n                        contentColor = MaterialTheme.colorScheme.onPrimaryContainer,\n', '                    Surface( // [59v66] 约在收进浅色汇总卡\n                        color = confirmPair72.first, // [59v72]\n                        contentColor = confirmPair72.second,\n'), ('                                text = "约在 " + WatchRoomManager.formatScheduleTime(slotText),\n                                style = MaterialTheme.typography.bodyLarge.copy(fontWeight = FontWeight.SemiBold),\n                                color = MaterialTheme.colorScheme.primary,\n', '                                text = "约在 " + WatchRoomManager.formatScheduleTime(slotText),\n                                style = MaterialTheme.typography.bodyLarge.copy(fontWeight = FontWeight.SemiBold),\n                                color = confirmPair72.second, // [59v72] 汇总主文不覆写 primary\n'), ('                            Text(\n                                text = (state.playback?.title?.ifEmpty { "当前剧" } ?: "当前剧") + " · " + episodeText,\n                                style = MaterialTheme.typography.bodySmall,\n                                color = MaterialTheme.colorScheme.onSurfaceVariant,\n                            )\n                        }\n                    }\n                }\n                Text( // [59v66] 提醒文案 12sp 单独成段\n', '                            Text(\n                                text = (state.playback?.title?.ifEmpty { "当前剧" } ?: "当前剧") + " · " + episodeText,\n                                style = MaterialTheme.typography.bodySmall,\n                                color = confirmPair72.second, // [59v72] 汇总副文全不透明保对比\n                            )\n                        }\n                    }\n                }\n                Text( // [59v66] 提醒文案 12sp 单独成段\n'), ('        items(state.members.filterNot { WatchRoomManager.isStaleDuplicate71(it) }, key = { it.memberId }) { member -> // [59v71] 同昵称旧连接折叠\n', '        if (state.members.any { it.memberId != state.selfId }) { // [59v72] 常驻三项已删，轻提示入口\n            item {\n                Text(\n                    text = "点成员或长按头像可拍一拍/静音/约看",\n                    color = if (onDark) WatchOnDarkMuted69 else MaterialTheme.colorScheme.onSurfaceVariant,\n                    style = MaterialTheme.typography.bodySmall,\n                    modifier = Modifier.padding(start = 48.dp), // [59v72] 与昵称列左缘对齐\n                )\n            }\n        }\n        items(state.members.filterNot { WatchRoomManager.isStaleDuplicate71(it) }, key = { it.memberId }) { member -> // [59v71] 同昵称旧连接折叠\n'), ('    var showActionCard by remember { mutableStateOf(false) } // [59v52] 长按头像操作卡\n    Row(verticalAlignment = Alignment.CenterVertically) {\n        Box(\n            modifier = Modifier.combinedClickable(\n                onClick = {},\n                onLongClick = { showActionCard = true }, // [59v52] 长按头像开操作卡\n            ),\n        ) {\n', '    var showActionCard by remember { mutableStateOf(false) } // [59v52] 长按头像操作卡\n    val isSelf72 = member.memberId == state.selfId // [59v72] 自己行不响应三项菜单\n    Row(\n        verticalAlignment = Alignment.CenterVertically,\n        modifier = Modifier\n            .fillMaxWidth() // [59v72] 删常驻列后整行对齐不留空列\n            .heightIn(min = 48.dp) // [59v72] 行高下限保触控\n            .combinedClickable(\n                enabled = enabled, // [59v72] 全屏变淡真禁用\n                onClick = { if (!isSelf72) showActionCard = true }, // [59v72] 点他人行开卡，自己单击不响应\n                onLongClick = { showActionCard = true }, // [59v72] 长按自己保留勿扰入口\n            )\n            .padding(vertical = 4.dp),\n    ) {\n        Box {\n'), ('        Column(horizontalAlignment = Alignment.End) { // [59v43] 拍一拍/静音/约看/转房主\n            if (member.memberId != state.selfId) {\n                TextButton(\n                    onClick = { WatchRoomManager.sendNudge(member.memberId) },\n                    enabled = enabled && state.connected && member.memberId !in state.pendingNudgeTargets70, // [59v70] 离线禁用+防重\n                ) { Text("拍一拍", color = if (onDark) WatchOnDark69 else Color.Unspecified) } // [59v45]\n                TextButton(\n                    onClick = { WatchRoomManager.toggleMuteMember(member.memberId) },\n                    enabled = enabled,\n                ) { Text(if (WatchRoomManager.isMemberMuted(member.memberId)) "已静音" else "静音", color = if (onDark) WatchOnDark69 else Color.Unspecified) } // [59v45]\n                if (onSchedule != null) {\n                    TextButton(\n                        onClick = { onSchedule(member) },\n                        enabled = enabled,\n                    ) { Text("约看", color = if (onDark) WatchOnDark69 else Color.Unspecified) } // [59v45]\n                }\n            }\n            if (state.isOwner && member.online && member.memberId != state.selfId) {\n                TextButton(\n                    onClick = { WatchRoomManager.transferOwner(member.memberId) },\n                    enabled = enabled, // [59v41]\n                ) {\n                    Text("转房主", color = if (onDark) WatchOnDark69 else Color.Unspecified) // [59v45]\n                }\n            }\n        }\n', '        if (!isSelf72) { // [59v72] 他人行右端提示可点，自己留等宽空位对齐\n            Text(text = "›", style = MaterialTheme.typography.titleLarge, color = if (onDark) WatchOnDarkMuted69 else MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.width(20.dp))\n        } else {\n            Spacer(Modifier.width(20.dp))\n        }\n')]}
TOKENS72 = {'avbox/app/src/main/java/com/github/avbox/osc/player/WatchRoomManager.kt': ['rearmAppointmentReminder72', 'HarBox59v72', 'remind_trigger_72_'], 'avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt': ['confirmPair72', 'selectedPair72', '点成员或长按头像可拍一拍/静音/约看', '他人行右端提示可点']}
def die72(m):
    print("[59v72] ERROR " + m, file=sys.stderr); sys.exit(1)
for path72, pairs72 in PAIRS72.items():
    if not os.path.isfile(path72):
        die72("missing " + path72)
    t72 = open(path72, encoding="utf-8").read()
    if "[59v72]" in t72:
        for tok72 in TOKENS72[path72]:
            if tok72 not in t72:
                die72("已有 [59v72] 但缺 " + tok72 + " in " + path72)
        print("[59v72] 已应用，跳过 " + path72)
        continue
    for old72, new72 in pairs72:
        if t72.count(old72) != 1:
            die72("锚点计数不符 期望 1 实际 %d in %s: %r" % (t72.count(old72), path72, old72[:80]))
        t72 = t72.replace(old72, new72, 1)
    for tok72 in TOKENS72[path72]:
        if tok72 not in t72:
            die72("补丁后缺 " + tok72 + " in " + path72)
    if t72.count("{") != t72.count("}"):
        die72("括号不平衡 " + path72)
    with open(path72, "w", encoding="utf-8", newline="\n") as f72:
        f72.write(t72)
    print("[59v72] patched " + path72)
print("[59v72] OK")
PYEOF72

# === 59v72b 合并批追加:离线折叠A/大厅只留退出房主三选项/约看残余/图标primary扫 ===
python3 - <<'PYEOF72B'
import os, sys
PAIRS72B = {'avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt': [('                fontWeight = FontWeight.SemiBold,\n                color = MaterialTheme.colorScheme.primary,\n            )\n            Spacer(Modifier.height(4.dp))\n        }\n        Text(\n            text = "最多 8 人，房主控制播放，成员自动跟随。",', '                fontWeight = FontWeight.SemiBold,\n                color = watchReadable71(MaterialTheme.colorScheme.background, MaterialTheme.colorScheme.primary), // [59v72b] 入口邀请文对比兜底\n            )\n            Spacer(Modifier.height(4.dp))\n        }\n        Text(\n            text = "最多 8 人，房主控制播放，成员自动跟随。",'), ('                        text = "将用当前剧创建房间",\n                        style = MaterialTheme.typography.labelLarge,\n                        color = MaterialTheme.colorScheme.primary,', '                        text = "将用当前剧创建房间",\n                        style = MaterialTheme.typography.labelLarge,\n                        color = watchReadable71(MaterialTheme.colorScheme.surfaceContainer, MaterialTheme.colorScheme.primary), // [59v72b]'), ('                        tint = MaterialTheme.colorScheme.primary,\n                        modifier = Modifier.size(if (compact) 20.dp else 22.dp),', '                        tint = watchReadable71(MaterialTheme.colorScheme.surfaceContainer, MaterialTheme.colorScheme.primary), // [59v72b] 大厅头图标对比兜底\n                        modifier = Modifier.size(if (compact) 20.dp else 22.dp),'), ('                                            text = "房主",\n                                            style = MaterialTheme.typography.labelSmall,\n                                            color = MaterialTheme.colorScheme.primary,', '                                            text = "房主",\n                                            style = MaterialTheme.typography.labelSmall,\n                                            color = watchReadable71(MaterialTheme.colorScheme.surfaceContainer, MaterialTheme.colorScheme.primary), // [59v72b] 半屏房主标签对比兜底'), ('                        Button(\n                            onClick = { showMembers = true },\n                            modifier = tabModifier,\n                            contentPadding = tabPadding,\n                        ) { Text("成员 ${state.members.size}", maxLines = 1, softWrap = false) }', '                        Button(\n                            onClick = { showMembers = true },\n                            modifier = tabModifier,\n                            contentPadding = tabPadding,\n                        ) { Text("成员 ${state.onlineCount}", maxLines = 1, softWrap = false) } // [59v72b] 计数只算在线,离线折叠另显'), ('                        OutlinedButton(\n                            onClick = { showMembers = true },\n                            modifier = tabModifier,\n                            contentPadding = tabPadding,\n                        ) { Text("成员 ${state.members.size}", maxLines = 1, softWrap = false) }', '                        OutlinedButton(\n                            onClick = { showMembers = true },\n                            modifier = tabModifier,\n                            contentPadding = tabPadding,\n                        ) { Text("成员 ${state.onlineCount}", maxLines = 1, softWrap = false) } // [59v72b] 计数只算在线'), ('        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {\n            OutlinedButton(\n                onClick = { confirmLeave = true },\n                modifier = Modifier\n                    .weight(1f)\n                    .height(48.dp),\n            ) { Text("退出房间") }\n            if (state.isOwner) {\n                Button(\n                    onClick = { confirmDissolve = true },\n                    modifier = Modifier\n                        .weight(1f)\n                        .height(48.dp),\n                ) { Text("解散房间") }\n            }\n        }\n        if (state.isOwner) {\n            Spacer(Modifier.height(6.dp)) // [59v35]\n            Text(\n                text = "房主退出转给在线成员；只有“解散房间”才关闭整间房。", // [59v35] 单行给聊天让高\n                style = MaterialTheme.typography.bodySmall,\n                color = MaterialTheme.colorScheme.onSurfaceVariant,\n                maxLines = 1,\n                overflow = TextOverflow.Ellipsis,\n            )\n        }', '        OutlinedButton( // [59v72b] 大厅只留退出按钮,解散收进房主退出弹窗三选项\n            onClick = { confirmLeave = true },\n            modifier = Modifier\n                .fillMaxWidth()\n                .height(48.dp),\n        ) { Text("退出房间") }'), ('            text = {\n                Text(\n                    when { // [59v71] 二次确认明说只清本机、服务端可能残留\n                        state.pendingLeave71 && !state.connected -> "只清本机：退出等待、重连凭证和成员身份都会清掉，停掉重连并回入口，之后可建新房。服务端可能残留旧连接/旧成员，稍后会自动清理；这不等于服务端已收到退出。"\n                        state.isOwner -> "退出后房主会转给在线成员，房间不会解散。"\n                        else -> "退出后将不再跟随房主播放。"\n                    },\n                )\n            },', '            text = {\n                Column { // [59v72b] 房主三选项:退出并转房主/解散房间/取消\n                    Text(\n                        when { // [59v71] 二次确认明说只清本机、服务端可能残留\n                            state.pendingLeave71 && !state.connected -> "只清本机：退出等待、重连凭证和成员身份都会清掉，停掉重连并回入口，之后可建新房。服务端可能残留旧连接/旧成员，稍后会自动清理；这不等于服务端已收到退出。"\n                            state.isOwner -> "退出后房主会转给在线成员，房间不会解散；解散则所有成员都会被断开。"\n                            else -> "退出后将不再跟随房主播放。"\n                        },\n                    )\n                    if (state.isOwner && !(state.pendingLeave71 && !state.connected)) {\n                        TextButton(\n                            onClick = { confirmLeave = false; confirmDissolve = true }, // [59v72b] 解散走原二次确认,不新增AlertDialog撞62计数锁\n                            colors = ButtonDefaults.textButtonColors(contentColor = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.error)),\n                        ) { Text("解散房间") }\n                    }\n                }\n            },'), ('                ) { Text(if (state.pendingLeave71 && !state.connected) "强制本地退出" else "退出") }', '                ) { Text(if (state.pendingLeave71 && !state.connected) "强制本地退出" else if (state.isOwner) "退出并转房主" else "退出") } // [59v72b]'), ('    val selectedPair72 = watchPair71(MaterialTheme.colorScheme.primary, MaterialTheme.colorScheme.onPrimary) // [59v72] 选中日期配对兜底', '    val selectedPair72 = watchPair71(MaterialTheme.colorScheme.primary, MaterialTheme.colorScheme.onPrimary) // [59v72] 选中日期配对兜底\n    val fieldAccent72b = watchReadable71(MaterialTheme.colorScheme.surfaceContainerHigh, MaterialTheme.colorScheme.primary) // [59v72b] 时间框边框/光标对比兜底\n    val sendPair72b = watchPair71(MaterialTheme.colorScheme.primary, MaterialTheme.colorScheme.onPrimary) // [59v72b] 发送约定配对兜底\n    val disabledContent72b = watchReadable71(MaterialTheme.colorScheme.surfaceVariant, MaterialTheme.colorScheme.onSurfaceVariant) // [59v72b] 禁用态前景兜底\n    val shortcutColors72b = ButtonDefaults.outlinedButtonColors(contentColor = MaterialTheme.colorScheme.onSurface, disabledContentColor = disabledContent72b) // [59v72b] 快捷/自定义按钮前景兜底'), ('                        OutlinedButton(\n                            onClick = { custom = false; selectedSlot = tonight },\n                            enabled = tonight > nowMs,\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        )', '                        OutlinedButton(\n                            onClick = { custom = false; selectedSlot = tonight },\n                            enabled = tonight > nowMs,\n                            colors = shortcutColors72b, // [59v72b]\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        )'), ('                        OutlinedButton(\n                            onClick = { custom = false; selectedSlot = tomorrowNight },\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        )', '                        OutlinedButton(\n                            onClick = { custom = false; selectedSlot = tomorrowNight },\n                            colors = shortcutColors72b, // [59v72b]\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        )'), ('                        OutlinedButton(\n                            onClick = { custom = false; selectedSlot = weekend },\n                            modifier = Modifier.weight(1f).height(44.dp),', '                        OutlinedButton(\n                            onClick = { custom = false; selectedSlot = weekend },\n                            colors = shortcutColors72b, // [59v72b]\n                            modifier = Modifier.weight(1f).height(44.dp),'), ('                        OutlinedButton(\n                            onClick = { custom = !custom },\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        )', '                        OutlinedButton(\n                            onClick = { custom = !custom },\n                            colors = shortcutColors72b, // [59v72b]\n                            modifier = Modifier.weight(1f).height(44.dp),\n                        )'), ('                                            containerColor = if (day == customDay) selectedPair72.first else Color.Transparent, // [59v72]\n                                            contentColor = if (day == customDay) selectedPair72.second else MaterialTheme.colorScheme.onSurface, // [59v72] 未选中不用 primary 压玻璃\n                                        ),', '                                            containerColor = if (day == customDay) selectedPair72.first else Color.Transparent, // [59v72]\n                                            contentColor = if (day == customDay) selectedPair72.second else MaterialTheme.colorScheme.onSurface, // [59v72] 未选中不用 primary 压玻璃\n                                            disabledContainerColor = Color.Transparent, // [59v72b] 过期日期禁用态不发虚\n                                            disabledContentColor = disabledContent72b, // [59v72b]\n                                        ),'), ('                                placeholder = { Text("时", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                                singleLine = true,\n                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                                shape = RoundedCornerShape(12.dp),\n                                colors = OutlinedTextFieldDefaults.colors(\n                                    focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    cursorColor = MaterialTheme.colorScheme.primary,\n                                    focusedBorderColor = MaterialTheme.colorScheme.primary, // [59v67] Outlined 版边框色\n                                    unfocusedBorderColor = MaterialTheme.colorScheme.onSurfaceVariant, // [59v67] Outlined 版边框色', '                                placeholder = { Text("时", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                                singleLine = true,\n                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                                shape = RoundedCornerShape(12.dp),\n                                colors = OutlinedTextFieldDefaults.colors(\n                                    focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    cursorColor = fieldAccent72b, // [59v72b] 光标对比兜底\n                                    focusedBorderColor = fieldAccent72b, // [59v67][59v72b] 边框对比兜底\n                                    unfocusedBorderColor = MaterialTheme.colorScheme.onSurfaceVariant, // [59v67] Outlined 版边框色'), ('                                placeholder = { Text("分", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                                singleLine = true,\n                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                                shape = RoundedCornerShape(12.dp),\n                                colors = OutlinedTextFieldDefaults.colors(\n                                    focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    cursorColor = MaterialTheme.colorScheme.primary,\n                                    focusedBorderColor = MaterialTheme.colorScheme.primary, // [59v67] Outlined 版边框色\n                                    unfocusedBorderColor = MaterialTheme.colorScheme.onSurfaceVariant, // [59v67] Outlined 版边框色', '                                placeholder = { Text("分", color = MaterialTheme.colorScheme.onSurfaceVariant) },\n                                singleLine = true,\n                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),\n                                shape = RoundedCornerShape(12.dp),\n                                colors = OutlinedTextFieldDefaults.colors(\n                                    focusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,\n                                    cursorColor = fieldAccent72b, // [59v72b] 光标对比兜底\n                                    focusedBorderColor = fieldAccent72b, // [59v67][59v72b] 边框对比兜底\n                                    unfocusedBorderColor = MaterialTheme.colorScheme.onSurfaceVariant, // [59v67] Outlined 版边框色'), ('                enabled = selectedSlot != null,\n                modifier = Modifier.height(48.dp), // [59v66] 底部按钮高 48dp\n            ) { Text("发送约定") }', '                enabled = selectedSlot != null,\n                colors = ButtonDefaults.buttonColors(containerColor = sendPair72b.first, contentColor = sendPair72b.second, disabledContainerColor = MaterialTheme.colorScheme.surfaceVariant, disabledContentColor = disabledContent72b), // [59v72b] 发送/禁用态配对兜底\n                modifier = Modifier.height(48.dp), // [59v66] 底部按钮高 48dp\n            ) { Text("发送约定") }'), ('            TextButton(onClick = onDismiss, modifier = Modifier.height(48.dp)) { Text("取消") } // [59v66] 底部按钮高 48dp', '            TextButton(onClick = onDismiss, colors = ButtonDefaults.textButtonColors(contentColor = MaterialTheme.colorScheme.onSurface, disabledContentColor = disabledContent72b), modifier = Modifier.height(48.dp)) { Text("取消") } // [59v66][59v72b] 取消前景兜底'), ('    LaunchedEffect(Unit) { WatchRoomManager.clearPendingNudges() } // [59v43] 打开成员列表即清待领拍一拍', '    LaunchedEffect(Unit) { WatchRoomManager.clearPendingNudges() } // [59v43] 打开成员列表即清待领拍一拍\n    var offlineExpanded72b by rememberSaveable(state.roomCode) { mutableStateOf(false) } // [59v72b] 离线默认折叠\n    val deduped72b = state.members.filterNot { WatchRoomManager.isStaleDuplicate71(it) } // [59v72b] 同名online的旧连接已隐藏\n    val onlineMembers72b = deduped72b.filter { it.online || it.memberId == state.selfId } // [59v72b] 在线+自己常显\n    val offlineMembers72b = deduped72b.filter { !it.online && it.memberId != state.selfId } // [59v72b] 对方离线折叠'), ('        if (state.members.any { it.memberId != state.selfId }) { // [59v72] 常驻三项已删，轻提示入口', '        if (onlineMembers72b.any { it.memberId != state.selfId }) { // [59v72][59v72b] 常驻三项已删，轻提示入口'), ('        items(state.members.filterNot { WatchRoomManager.isStaleDuplicate71(it) }, key = { it.memberId }) { member -> // [59v71] 同昵称旧连接折叠\n            WatchMemberRow(state = state, member = member, enabled = enabled, onSchedule = onSchedule, onDark = onDark) // [59v41][59v43][59v45][59v69]\n        }', '        items(onlineMembers72b, key = { it.memberId }) { member -> // [59v72b] 只常显在线\n            WatchMemberRow(state = state, member = member, enabled = enabled, onSchedule = onSchedule, onDark = onDark) // [59v41][59v43][59v45][59v69]\n        }\n        if (offlineMembers72b.isNotEmpty()) { // [59v72b] 对方离线默认折叠一行,可展开;服务端30分钟保留不变\n            item {\n                Text(\n                    text = "已离线 " + offlineMembers72b.size + " 人 " + if (offlineExpanded72b) "⌄" else "›",\n                    color = if (onDark) WatchOnDarkMuted69 else MaterialTheme.colorScheme.onSurfaceVariant,\n                    style = MaterialTheme.typography.bodySmall,\n                    modifier = Modifier.fillMaxWidth().clickable(enabled = enabled) { offlineExpanded72b = !offlineExpanded72b }.padding(start = 48.dp, top = 4.dp, bottom = 4.dp),\n                )\n            }\n            if (offlineExpanded72b) {\n                items(offlineMembers72b, key = { it.memberId }) { member ->\n                    WatchMemberRow(state = state, member = member, enabled = enabled, onSchedule = onSchedule, onDark = onDark)\n                }\n            }\n        }')]}
TOKENS72B = {'avbox/app/src/main/java/com/github/avbox/osc/ui/WatchRoomUi.kt': ['[59v72b]', '已离线 ', '退出并转房主', '大厅只留退出按钮', 'fieldAccent72b', 'offlineExpanded72b']}
def die72b(m):
    print("[59v72b] ERROR " + m, file=sys.stderr); sys.exit(1)
for path72b, pairs72b in PAIRS72B.items():
    if not os.path.isfile(path72b):
        die72b("missing " + path72b)
    t72b = open(path72b, encoding="utf-8").read()
    if "[59v72b]" in t72b:
        for tok72b in TOKENS72B[path72b]:
            if tok72b not in t72b:
                die72b("已有标记但缺 " + tok72b + " in " + path72b)
        print("[59v72b] 已应用，跳过 " + path72b)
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
    print("[59v72b] patched " + path72b)
print("[59v72b] OK")
PYEOF72B
