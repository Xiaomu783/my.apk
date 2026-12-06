#!/bin/bash
# [56] 网盘登录第一版（用户 2026-12-06 定“开工”）
#
# 功能：设置页新增“网盘账号”一节（夸克/UC/百度），App 内扫码登录
# （夸克/UC 走 CAS token→service_ticket→account/info，百度走 passport
# 二维码链）+ 手动粘贴 Cookie，凭证存 KV，同步给订阅源三条通道：
# 摸鱼写外部存储 TVBox/quark.txt、uc.txt；潇洒写 files/Pizazz/config.json
# 字段（补默认键防 NPE）+ 单文件 JSON 三处镜像（Pizazz/lzxw/TVBox）；
# 王二小写 SharedPreferences NewWexFnw_preferences 的 Wex_* 键 + 镜像
# WebView cookie（UC 键名未查清不写，百度摸鱼文件格式未查清不写）。
# 夸克/UC __puus 约一天轮换：进网盘页时节流轻量请求抓 Set-Cookie
# 回写 KV 并重新分发。登录/退出/回写后清 spider 缓存让源重读。
# 排版参照：用户截图（已登录大卡/重新扫码/手动 Cookie/退出登录/
# 分组标题+说明）+ ch4nhm/tvbox-tv 网盘中心（品牌行图标+名称+状态、
# 扫码页标题+二维码+状态+刷新/取消）；只参照结构，代码自写，
# 颜色走 MaterialTheme.colorScheme。
# [56v2] 反射注入通道（装机实测：扫码成功但摸鱼玩偶夸克原画卡获取播放信息）：
# merge 框架 jar 的网盘引擎不自己读 cookie 文件，宿主须反射注入
# com.github.catvod.spider.merge.b.w 单例（内部类 w$a 静态字段）+
# 静态 a(w, String cookie)，形状据 FlyTV Host.injectPanToken 公开实现。
# jar load 后注入一次，登录/刷新/退出后对全部已加载 loader 再注入；
# 只做夸克，UC/百度 merge 通道无公开证据不猜类名。v1 三条文件通道保留。
# [56v3] 同步状态诚实显示（用户明令“不要做假”）：记录文件通道与反射
# 注入的真实结果存 KV，页面三态按真实结果显示，未真同步不显示已同步。
# [56v4] 诊断版（装机实测第二轮：注入器全 loader 无 merge.b.w，
# 状态显示未识别到注入通道）：Cloud-drive.txt 内部格式与摸鱼 jar 账号类
# 形状均无公开证据，不猜写/不猜注入；状态行加真实诊断（已登记 loader 数、
# merge 类数、玩偶类有无、server 实际端口、文件通道各自结果），并修
# JarLoader.clear 后注入器仍计数旧 loader、getSpider 缓存路径漏登记两缺陷。
# [56v5] 共享文件结构诊断（只读结构，绝不显示/记录 cookie 值）：
# 宿主拦截不了 jar 自己的登录弹窗；先摸清配置中心扫码后写下的共享
# 文件结构（候选位置存在/大小/修改时间/JSON 顶层键名与值长度/纯文本
# 长度与关键词有无），之后宿主扫码才能写同一位置。页面提示用户先在
# 源里扫码一次再回来截图诊断段。
# [56v6] 广域扫描诊断：实测源内扫码成功、玩偶夸克能播，但外部存储
# TVBox/Cloud-drive.txt 与 tvfan/Cloud-drive.txt 都不存在，登录态存
# 别处。诊断段追加 files/cache 递归最近修改（非我方优先、我方标注）、
# shared_prefs 清单与键名（不报值）、外部 TVBox/tvfan 目录清单、
# 疑似文件结构报告；只报文件名/大小/时间/结构，绝不显示 cookie 值。
# [56v7] 摸鱼共享文件实测写入：源内扫码成功 13:04 后
# filesDir/moyu/quark（976B）同刻修改、纯文本无 cookie 关键词
# （疑似编码/加密），外部 Cloud-drive.txt 不存在。distribute 夸克
# 通道新增写 filesDir/moyu/quark 纯文本 cookie，写前备份原文件到
# App 私有目录，退出/手动按钮可还原；诊断段加 moyu 目录清单与
# moyu/quark 字符集结构。文案分级：注入成功才称已同步，共享文件
# 写入成功只称已写入、播放验证为准，不做假。
# [56v8] UC/百度类推 moyu 共享文件：夸克 moyu/quark 实测通（配置中心
# 认账号、玩偶不弹框）；UC/百度文件名 moyu/uc、moyu/baidu 为类推假设
# 待实测，照夸克同款写入+备份/还原，文案只称已写入、播放验证为准。
# [56v9] 实测更正：moyu/quark 纯文本 cookie 源不认（仍弹登录框），
# 还原源内原文件后才正常，原文件疑似编码/加密。distribute 停写
# moyu/quark、moyu/uc、moyu/baidu，保留备份/还原按钮与退出还原；
# 同步文案回落未同步/源共享文件格式未破解，删“已写入”达标档。
# 诊断段加 cloud_backup/moyu_quark.bak 备份文件结构（只报长度/行数/
# 字符集分类，绝不显示内容片段），moyu 目录清单保留。
# [56v10] moyu 编码试解诊断：实测 moyu/quark 长1072、1行、base64形
# 否、hex形否、=号2、;号0、空格0，疑似 urlsafe base64 或分段编码。
# 诊断段对 moyu/quark（及 moyu/uc、moyu/baidu 若存在）报字符类计数、
# 首尾字符类别，并内存试解标准/urlsafe base64、hex、URL 解码，只报
# 可打印占比/cookie 关键词有无/是否 JSON 及键名，绝不显示解码片段；
# 不写任何 moyu 文件，文案不变。
# 调研依据：cloud_login_research/REPORT.md。
#
# 用法：build.yml 在 54 步之后、“设置 JDK”之前加：
#   - name: 56_cloud_login
#     run: bash .github/scripts/56_cloud_login.sh
# 约定：set -e；UTF-8/LF；幂等可重入；锚点未命中 exit 1 大声失败。
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
AVBOX_DIR="${REPO_ROOT}/avbox"
PKG="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc"
SETTINGS_PAGE="${PKG}/ui/page/SettingsPage.kt"
KVKEYS="${PKG}/util/KVKeys.kt"
KVKEYSPEC="${PKG}/util/kv/KVKeySpec.kt"
MANIFEST="${AVBOX_DIR}/app/src/main/AndroidManifest.xml"
STRINGS="${AVBOX_DIR}/app/src/main/res/values/strings.xml"

die() { echo "[56] ERROR: $*" >&2; exit 1; }
info() { echo "[56] $*"; }

for f in "$SETTINGS_PAGE" "$KVKEYS" "$KVKEYSPEC" "$MANIFEST" "$STRINGS"; do
  [ -f "$f" ] || die "缺文件：$f"
done

# --- [56v1] KVKeys：网盘凭证键（避 cache_ 前缀） ---
python3 - "$KVKEYS" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v1]' in s:
    print('[56v1] KVKeys 已应用，跳过')
    sys.exit(0)
anchor = '    const val TMDB_IMAGE_BASE_DEFAULT = "https://images.tmdb.org/t/p"\n'
assert s.count(anchor) == 1, 'KVKeys 锚点计数 != 1'
insert = anchor + """    // [56v1] 网盘账号凭证（避 cache_ 前缀，防 /cache 端点读走）
    const val CLOUD_QUARK_COOKIE = "cloud_quark_cookie"
    const val CLOUD_UC_COOKIE = "cloud_uc_cookie"
    const val CLOUD_BAIDU_COOKIE = "cloud_baidu_cookie"
    const val CLOUD_QUARK_NAME = "cloud_quark_name"
    const val CLOUD_UC_NAME = "cloud_uc_name"
    const val CLOUD_BAIDU_NAME = "cloud_baidu_name"
    const val CLOUD_QUARK_MEMBER = "cloud_quark_member"
    const val CLOUD_UC_MEMBER = "cloud_uc_member"
    const val CLOUD_BAIDU_MEMBER = "cloud_baidu_member"
    const val CLOUD_QUARK_UPDATED_AT = "cloud_quark_updated_at"
    const val CLOUD_UC_UPDATED_AT = "cloud_uc_updated_at"
    const val CLOUD_BAIDU_UPDATED_AT = "cloud_baidu_updated_at"
    const val CLOUD_PUUS_CHECKED_AT = "cloud_puus_checked_at"
"""
s = s.replace(anchor, insert)
assert 'CLOUD_QUARK_COOKIE' in s
open(path, 'w', encoding='utf-8').write(s)
print('[56v1] KVKeys 已写入')
PYEOF

# --- [56v1] KVKeySpec：注册类型 ---
python3 - "$KVKEYSPEC" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v1]' in s:
    print('[56v1] KVKeySpec 已应用，跳过')
    sys.exit(0)
anchor = '            register(KVKeys.TMDB_IMAGE_BASE, "")\n'
assert s.count(anchor) == 1, 'KVKeySpec 锚点计数 != 1'
insert = anchor + """            // [56v1] 网盘账号凭证类型注册
            register(KVKeys.CLOUD_QUARK_COOKIE, "")
            register(KVKeys.CLOUD_UC_COOKIE, "")
            register(KVKeys.CLOUD_BAIDU_COOKIE, "")
            register(KVKeys.CLOUD_QUARK_NAME, "")
            register(KVKeys.CLOUD_UC_NAME, "")
            register(KVKeys.CLOUD_BAIDU_NAME, "")
            register(KVKeys.CLOUD_QUARK_MEMBER, "")
            register(KVKeys.CLOUD_UC_MEMBER, "")
            register(KVKeys.CLOUD_BAIDU_MEMBER, "")
            register(KVKeys.CLOUD_QUARK_UPDATED_AT, 0L)
            register(KVKeys.CLOUD_UC_UPDATED_AT, 0L)
            register(KVKeys.CLOUD_BAIDU_UPDATED_AT, 0L)
            register(KVKeys.CLOUD_PUUS_CHECKED_AT, 0L)
"""
s = s.replace(anchor, insert)
assert 'CLOUD_PUUS_CHECKED_AT' in s
open(path, 'w', encoding='utf-8').write(s)
print('[56v1] KVKeySpec 已写入')
PYEOF

# --- [56v1] SettingsPage：import + 状态字段 + 网盘账号一节 ---
python3 - "$SETTINGS_PAGE" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v1]' in s:
    print('[56v1] SettingsPage 已应用，跳过')
    sys.exit(0)
edits = [
    (
        'import com.github.avbox.osc.ui.ConfigManageActivity\n',
        'import com.github.avbox.osc.ui.CloudAccountActivity // [56v1]\n'
        'import com.github.avbox.osc.ui.ConfigManageActivity\n',
        'CloudAccountActivity import',
    ),
    (
        'import com.github.avbox.osc.util.DefaultConfig\n',
        'import com.github.avbox.osc.util.CloudAccountStore // [56v1]\n'
        'import com.github.avbox.osc.util.DefaultConfig\n',
        'CloudAccountStore import',
    ),
    (
        """data class SettingsState(
    val cacheSizeText: String = "",
)
""",
        """data class SettingsState(
    val cacheSizeText: String = "",
    // [56v1] 网盘登录状态（设置页网盘账号一节）
    val cloudQuarkLoggedIn: Boolean = false,
    val cloudUcLoggedIn: Boolean = false,
    val cloudBaiduLoggedIn: Boolean = false,
)
""",
        'SettingsState 网盘字段',
    ),
    (
        """    private fun loadState(): SettingsState = SettingsState(
        cacheSizeText = cacheSizeText,
    )
""",
        """    private fun loadState(): SettingsState = SettingsState(
        cacheSizeText = cacheSizeText,
        // [56v1] 网盘登录状态随 ON_RESUME 刷新
        cloudQuarkLoggedIn = CloudAccountStore.isLoggedIn(CloudAccountStore.DRIVE_QUARK),
        cloudUcLoggedIn = CloudAccountStore.isLoggedIn(CloudAccountStore.DRIVE_UC),
        cloudBaiduLoggedIn = CloudAccountStore.isLoggedIn(CloudAccountStore.DRIVE_BAIDU),
    )
""",
        'loadState 网盘状态',
    ),
    (
        """                SettingsCard(SettingsCardPosition.LAST) {
                    SettingsRow(
                        title = stringResource(R.string.settings_preference_title),
                        subtitle = stringResource(R.string.settings_preference_subtitle),
                        iconRes = R.drawable.ic_settings_preference,
                        onClick = { PreferenceSettingsActivity.start(context) },
                    )
                }
            }
""",
        """                SettingsCard(SettingsCardPosition.LAST) {
                    SettingsRow(
                        title = stringResource(R.string.settings_preference_title),
                        subtitle = stringResource(R.string.settings_preference_subtitle),
                        iconRes = R.drawable.ic_settings_preference,
                        onClick = { PreferenceSettingsActivity.start(context) },
                    )
                }
            }

            // [56v1] 网盘账号一节（排版参照截图分组 + tvbox-tv 品牌行）
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                SettingsGroup(title = stringResource(R.string.settings_cloud_title)) {
                    SettingsCard(SettingsCardPosition.FIRST) {
                        SettingsRow(
                            title = stringResource(R.string.settings_cloud_quark),
                            iconRes = R.drawable.ic_settings_cloud,
                            valueText = stringResource(
                                if (state.cloudQuarkLoggedIn) {
                                    R.string.settings_cloud_logged_in
                                } else {
                                    R.string.settings_cloud_not_logged_in
                                },
                            ),
                            onClick = {
                                CloudAccountActivity.start(context, CloudAccountStore.DRIVE_QUARK)
                            },
                        )
                    }
                    SettingsCard(SettingsCardPosition.MIDDLE) {
                        SettingsRow(
                            title = stringResource(R.string.settings_cloud_uc),
                            iconRes = R.drawable.ic_settings_cloud,
                            valueText = stringResource(
                                if (state.cloudUcLoggedIn) {
                                    R.string.settings_cloud_logged_in
                                } else {
                                    R.string.settings_cloud_not_logged_in
                                },
                            ),
                            onClick = {
                                CloudAccountActivity.start(context, CloudAccountStore.DRIVE_UC)
                            },
                        )
                    }
                    SettingsCard(SettingsCardPosition.LAST) {
                        SettingsRow(
                            title = stringResource(R.string.settings_cloud_baidu),
                            iconRes = R.drawable.ic_settings_cloud,
                            valueText = stringResource(
                                if (state.cloudBaiduLoggedIn) {
                                    R.string.settings_cloud_logged_in
                                } else {
                                    R.string.settings_cloud_not_logged_in
                                },
                            ),
                            onClick = {
                                CloudAccountActivity.start(context, CloudAccountStore.DRIVE_BAIDU)
                            },
                        )
                    }
                }
                Text(
                    text = stringResource(R.string.settings_cloud_caption),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.padding(horizontal = 16.dp),
                )
            }
""",
        '网盘账号一节',
    ),
]
for old, new, label in edits:
    assert s.count(old) == 1, 'SettingsPage 锚点计数 != 1: ' + label
    s = s.replace(old, new)
assert 'settings_cloud_title' in s
open(path, 'w', encoding='utf-8').write(s)
print('[56v1] SettingsPage 已写入')
PYEOF

# --- [56v1] Manifest：登记 CloudAccountActivity ---
python3 - "$MANIFEST" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v1]' in s:
    print('[56v1] Manifest 已应用，跳过')
    sys.exit(0)
anchor = '        <activity\n            android:name=".ui.PreferenceSettingsActivity" />\n'
assert s.count(anchor) == 1, 'Manifest 锚点计数 != 1'
insert = anchor + """        <!-- [56v1] 网盘账号子页 -->
        <activity
            android:name=".ui.CloudAccountActivity" />
"""
s = s.replace(anchor, insert)
assert 'CloudAccountActivity' in s
open(path, 'w', encoding='utf-8').write(s)
print('[56v1] Manifest 已写入')
PYEOF

# --- [56v1] strings：网盘账号文案 ---
python3 - "$STRINGS" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v1]' in s:
    print('[56v1] strings 已应用，跳过')
    sys.exit(0)
anchor = '</resources>'
assert s.count(anchor) == 1, 'strings 锚点计数 != 1'
insert = """    <!-- [56v1] 网盘账号 -->
    <string name="settings_cloud_title">网盘账号</string>
    <string name="settings_cloud_quark">夸克网盘</string>
    <string name="settings_cloud_uc">UC 网盘</string>
    <string name="settings_cloud_baidu">百度网盘</string>
    <string name="settings_cloud_logged_in">已登录</string>
    <string name="settings_cloud_not_logged_in">未登录</string>
    <string name="settings_cloud_caption">部分 TVBox 站点的线路来自网盘分享，需要登录对应网盘后才能播放。登录凭据只保存在本机。</string>
</resources>"""
s = s.replace(anchor, insert)
assert 'settings_cloud_title' in s
open(path, 'w', encoding='utf-8').write(s)
print('[56v1] strings 已写入')
PYEOF

# --- [56v1] 新文件写入 ---
if [ -f "${PKG}/util/CloudAccountStore.kt" ] && grep -q "\[56v1\]" "${PKG}/util/CloudAccountStore.kt"; then
  info "CloudAccountStore.kt 已应用，跳过"
else
  mkdir -p "$(dirname "${PKG}/util/CloudAccountStore.kt")"
  cat > "${PKG}/util/CloudAccountStore.kt" <<'EOF56'
// [56v1] 网盘账号凭证库与多通道分发（摸鱼 txt / 潇洒 Pizazz / 王二小 prefs）。
// 凭证只存 KV 与各源约定位置，日志只记长度与状态，绝不打印凭证值。
package com.github.avbox.osc.util

import android.content.Context
import android.webkit.CookieManager
import com.github.avbox.osc.io.FileUtils
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

object CloudAccountStore {

    const val DRIVE_QUARK = "quark"
    const val DRIVE_UC = "uc"
    const val DRIVE_BAIDU = "baidu"
    val DRIVES = listOf(DRIVE_QUARK, DRIVE_UC, DRIVE_BAIDU)

    private const val PUUS_CHECK_INTERVAL_MS = 6L * 60L * 60L * 1000L
    private const val UA =
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

    fun titleOf(drive: String): String = when (drive) {
        DRIVE_QUARK -> "夸克网盘"
        DRIVE_UC -> "UC 网盘"
        else -> "百度网盘"
    }

    private fun cookieKey(drive: String): String = when (drive) {
        DRIVE_QUARK -> KVKeys.CLOUD_QUARK_COOKIE
        DRIVE_UC -> KVKeys.CLOUD_UC_COOKIE
        else -> KVKeys.CLOUD_BAIDU_COOKIE
    }

    private fun nameKey(drive: String): String = when (drive) {
        DRIVE_QUARK -> KVKeys.CLOUD_QUARK_NAME
        DRIVE_UC -> KVKeys.CLOUD_UC_NAME
        else -> KVKeys.CLOUD_BAIDU_NAME
    }

    private fun memberKey(drive: String): String = when (drive) {
        DRIVE_QUARK -> KVKeys.CLOUD_QUARK_MEMBER
        DRIVE_UC -> KVKeys.CLOUD_UC_MEMBER
        else -> KVKeys.CLOUD_BAIDU_MEMBER
    }

    private fun updatedKey(drive: String): String = when (drive) {
        DRIVE_QUARK -> KVKeys.CLOUD_QUARK_UPDATED_AT
        DRIVE_UC -> KVKeys.CLOUD_UC_UPDATED_AT
        else -> KVKeys.CLOUD_BAIDU_UPDATED_AT
    }

    fun cookie(drive: String): String = KV.get(cookieKey(drive), "").trim()

    fun nickname(drive: String): String = KV.get(nameKey(drive), "").trim()

    fun memberType(drive: String): String = KV.get(memberKey(drive), "").trim()

    fun isLoggedIn(drive: String): Boolean {
        val c = cookie(drive)
        if (c.isBlank()) return false
        return when (drive) {
            DRIVE_BAIDU -> hasCookieValue(c, "BDUSS")
            else -> hasCookieValue(c, "__pus") || hasCookieValue(c, "__puus")
        }
    }

    /** 登录成功后落 KV 并全通道分发。调用方负责清 spider 缓存。 */
    fun save(drive: String, cookie: String, nickname: String, member: String) {
        val c = cookie.trim()
        require(c.isNotBlank()) { "cookie empty" }
        KV.put(cookieKey(drive), c)
        KV.put(nameKey(drive), nickname.trim())
        KV.put(memberKey(drive), member.trim())
        KV.put(updatedKey(drive), System.currentTimeMillis())
        AppLog.i("echo-cloud saved drive=" + drive + " len=" + c.length)
        distribute()
    }

    /** 退出登录：清 KV 与三条通道的落点。调用方负责清 spider 缓存。 */
    fun logout(drive: String) {
        KV.delete(cookieKey(drive))
        KV.delete(nameKey(drive))
        KV.delete(memberKey(drive))
        KV.delete(updatedKey(drive))
        runCatching { clearChannels(drive) }
            .onFailure { AppLog.e("echo-cloud clear failed drive=" + drive + " " + it.message) }
        AppLog.i("echo-cloud logout drive=" + drive)
    }

    /** 把三家现有凭证全打一遍三条通道；单通道失败只记日志不抛。 */
    fun distribute() {
        for (drive in DRIVES) {
            val c = cookie(drive)
            if (c.isBlank()) continue
            runCatching { writeMoyu(drive, c) }
                .onFailure { AppLog.e("echo-cloud moyu failed drive=" + drive + " " + it.message) }
            runCatching { writePizazz(drive, c) }
                .onFailure { AppLog.e("echo-cloud pizazz failed drive=" + drive + " " + it.message) }
            runCatching { writeWex(drive, c) }
                .onFailure { AppLog.e("echo-cloud wex failed drive=" + drive + " " + it.message) }
        }
    }

    // ---- 通道一：摸鱼 ext 指本地文件（百度文件格式未查清，不写） ----

    private fun writeMoyu(drive: String, cookie: String) {
        val name = when (drive) {
            DRIVE_QUARK -> "quark.txt"
            DRIVE_UC -> "uc.txt"
            else -> return
        }
        val dir = File(FileUtils.rootPath(), "TVBox")
        if (!dir.exists()) dir.mkdirs()
        File(dir, name).writeText(cookie, Charsets.UTF_8)
    }

    // ---- 通道二：潇洒 Pizazz（config.json 字段 + 单文件 JSON，三处镜像） ----

    private fun pizazzDirs(context: Context): List<File> = listOf(
        File(context.filesDir, "files/Pizazz"),
        File(context.filesDir, "files/lzxw"),
        File(FileUtils.rootPath(), "TVBox"),
    )

    private fun singleFileNames(drive: String): List<String> = when (drive) {
        DRIVE_QUARK -> listOf("quark_cookie.txt", "quark_cookie")
        DRIVE_UC -> listOf("uc_cookie.txt", "uc_cookie")
        else -> listOf("baidu_cookie.txt", "baidu_cookie", "baidu.txt", "baidu")
    }

    private fun configField(drive: String): String = when (drive) {
        DRIVE_QUARK -> "quark_cookie"
        DRIVE_UC -> "uc_cookie"
        else -> "baidu_cookie"
    }

    /** merge framework 读 config.json 缺键会 NPE，写入前补齐默认键（字段集参照 FlyTV）。 */
    private fun ensurePizazzDefaults(cfg: JSONObject) {
        val defaults = linkedMapOf(
            "panBlock" to "",
            "quarkQuality" to "",
            "quarkThread" to "5",
            "quarktip" to "",
            "quark_cookie" to "",
            "ucQuality" to "",
            "ucThread" to "5",
            "uctip" to "",
            "uc_cookie" to "",
            "aliQuality" to "",
            "aliThread" to "5",
            "alitip" to "",
            "baiduQuality" to "",
            "baiduThread" to "5",
            "baidu_cookie" to "",
            "123Quality" to "",
            "123Thread" to "5",
            "xunleiThread" to "5",
            "guangyaThread" to "5",
            "update" to "",
        )
        for ((k, v) in defaults) {
            if (!cfg.has(k)) cfg.put(k, v)
        }
    }

    private fun writePizazz(drive: String, cookie: String) {
        val context = AppContextHolder.context() ?: return
        val single = JSONObject()
        single.put("cookie", cookie)
        single.put("nickname", nickname(drive).ifBlank { "已登录" })
        single.put(
            "member_type",
            memberType(drive).ifBlank { if (drive == DRIVE_QUARK) "SUPER_VIP" else "" },
        )
        single.put("time", System.currentTimeMillis())
        val text = single.toString()
        for (dir in pizazzDirs(context)) {
            runCatching {
                if (!dir.exists()) dir.mkdirs()
                for (name in singleFileNames(drive)) {
                    File(dir, name).writeText(text, Charsets.UTF_8)
                }
            }.onFailure {
                AppLog.e("echo-cloud pizazz mirror failed drive=" + drive + " " + it.message)
            }
        }
        val cfgFile = File(File(context.filesDir, "files/Pizazz"), "config.json")
        val cfg = runCatching {
            if (cfgFile.isFile) JSONObject(cfgFile.readText(Charsets.UTF_8)) else JSONObject()
        }.getOrElse { JSONObject() }
        ensurePizazzDefaults(cfg)
        cfg.put(configField(drive), cookie)
        cfgFile.parentFile?.mkdirs()
        cfgFile.writeText(cfg.toString(), Charsets.UTF_8)
    }

    // ---- 通道三：王二小 SharedPreferences + WebView cookie（UC 键名未查清，不写） ----

    private fun wexDomains(drive: String): List<String> = when (drive) {
        DRIVE_QUARK -> listOf(
            "https://pan.quark.cn/",
            "https://drive.quark.cn/",
            "https://drive-pc.quark.cn/",
            "https://fast.quark.cn/",
        )
        DRIVE_BAIDU -> listOf(
            "https://pan.baidu.com/",
            "https://passport.baidu.com/",
            "https://pcs.baidu.com/",
            "https://d.pcs.baidu.com/",
            "https://www.baidu.com/",
        )
        else -> emptyList()
    }

    private fun writeWex(drive: String, cookie: String) {
        if (drive == DRIVE_UC) return
        val context = AppContextHolder.context() ?: return
        val prefs = context.getSharedPreferences("NewWexFnw_preferences", Context.MODE_PRIVATE)
        val editor = prefs.edit()
        when (drive) {
            DRIVE_QUARK -> {
                editor.putString("Wex_quark_cookie", cookie)
                editor.putString("pan.credential.quark", "{\"b\":\"quark\"}")
                editor.putString(
                    "qktime",
                    SimpleDateFormat("yyyyMMdd", Locale.US).format(Date()),
                )
            }
            DRIVE_BAIDU -> {
                editor.putString("Wex_baidu_cookie", cookie)
                editor.putString("pan.credential.baidu", "{\"b\":\"baidu\"}")
                editor.putString("pan.credential.baidu.savedAt", System.currentTimeMillis().toString())
            }
            else -> return
        }
        editor.commit()
        mirrorWebView(drive, cookie)
    }

    private fun mirrorWebView(drive: String, cookie: String) {
        if (cookie.isBlank()) return
        runCatching {
            val manager = CookieManager.getInstance()
            for (url in wexDomains(drive)) {
                for (part in cookie.split(";")) {
                    val pair = part.trim()
                    if (pair.contains("=")) manager.setCookie(url, pair)
                }
            }
            manager.flush()
        }.onFailure { AppLog.e("echo-cloud webview mirror failed drive=" + drive + " " + it.message) }
    }

    private fun clearChannels(drive: String) {
        val context = AppContextHolder.context()
        when (drive) {
            DRIVE_QUARK -> File(FileUtils.rootPath(), "TVBox/quark.txt").delete()
            DRIVE_UC -> File(FileUtils.rootPath(), "TVBox/uc.txt").delete()
        }
        if (context != null) {
            for (dir in pizazzDirs(context)) {
                for (name in singleFileNames(drive)) {
                    runCatching { File(dir, name).delete() }
                }
            }
            val cfgFile = File(File(context.filesDir, "files/Pizazz"), "config.json")
            if (cfgFile.isFile) {
                runCatching {
                    val cfg = JSONObject(cfgFile.readText(Charsets.UTF_8))
                    ensurePizazzDefaults(cfg)
                    cfg.put(configField(drive), "")
                    cfgFile.writeText(cfg.toString(), Charsets.UTF_8)
                }
            }
            if (drive != DRIVE_UC) {
                val prefs =
                    context.getSharedPreferences("NewWexFnw_preferences", Context.MODE_PRIVATE)
                val editor = prefs.edit()
                when (drive) {
                    DRIVE_QUARK -> {
                        editor.remove("Wex_quark_cookie")
                        editor.remove("pan.credential.quark")
                        editor.remove("qktime")
                    }
                    DRIVE_BAIDU -> {
                        editor.remove("Wex_baidu_cookie")
                        editor.remove("pan.credential.baidu")
                        editor.remove("pan.credential.baidu.savedAt")
                    }
                }
                editor.commit()
            }
        }
        runCatching {
            val manager = CookieManager.getInstance()
            for (url in wexDomains(drive)) {
                val existing = manager.getCookie(url) ?: continue
                for (part in existing.split(";")) {
                    val name = part.substringBefore("=").trim()
                    if (name.isNotEmpty()) {
                        manager.setCookie(url, name + "=; Max-Age=0; Path=/")
                    }
                }
            }
            manager.flush()
        }
    }

    // ---- __puus 轮换回写：轻量请求抓 Set-Cookie，变了就更新 KV 并重新分发 ----

    /** 节流检查（6 小时一次）；有变化返回 true。须在 IO 线程调用。 */
    fun maybeRefreshPuus(): Boolean {
        val now = System.currentTimeMillis()
        val last = KV.get(KVKeys.CLOUD_PUUS_CHECKED_AT, 0L)
        if (now - last < PUUS_CHECK_INTERVAL_MS) return false
        KV.put(KVKeys.CLOUD_PUUS_CHECKED_AT, now)
        var changed = false
        for (drive in listOf(DRIVE_QUARK, DRIVE_UC)) {
            val c = cookie(drive)
            if (c.isBlank()) continue
            val fresh = runCatching { fetchPuus(drive, c) }
                .onFailure { AppLog.e("echo-cloud puus fetch failed drive=" + drive + " " + it.message) }
                .getOrNull()
            if (!fresh.isNullOrBlank() && !c.contains("__puus=" + fresh)) {
                KV.put(cookieKey(drive), replacePuus(c, fresh))
                KV.put(updatedKey(drive), now)
                changed = true
                AppLog.i("echo-cloud puus rotated drive=" + drive + " len=" + fresh.length)
            }
        }
        if (changed) distribute()
        return changed
    }

    private fun fetchPuus(drive: String, cookie: String): String? {
        var url = if (drive == DRIVE_QUARK) {
            "https://drive-pc.quark.cn/1/clouddrive/config?pr=ucpro&fr=pc&uc_param_str="
        } else {
            "https://drive.uc.cn/1/clouddrive/config?pr=ucpro&fr=pc&uc_param_str="
        }
        var puus: String? = null
        for (hop in 0..3) {
            val conn = URL(url).openConnection() as HttpURLConnection
            try {
                conn.instanceFollowRedirects = false
                conn.connectTimeout = 10000
                conn.readTimeout = 10000
                conn.setRequestProperty("User-Agent", UA)
                conn.setRequestProperty("Cookie", cookie)
                val code = conn.responseCode
                for ((name, values) in conn.headerFields) {
                    if (name == null || !name.equals("Set-Cookie", ignoreCase = true)) continue
                    for (v in values) {
                        val pair = v.substringBefore(";").trim()
                        if (pair.startsWith("__puus=")) puus = pair.substringAfter("=")
                    }
                }
                if (code in 300..399) {
                    val loc = conn.getHeaderField("Location") ?: break
                    url = URL(URL(url), loc).toString()
                    continue
                }
                break
            } finally {
                conn.disconnect()
            }
        }
        return puus
    }

    private fun replacePuus(cookie: String, puus: String): String {
        val parts = cookie.split(";").map { it.trim() }.filter { it.isNotEmpty() }
        val kept = parts.filter { !it.startsWith("__puus=") }
        return (kept + ("__puus=" + puus)).joinToString("; ")
    }

    private fun hasCookieValue(cookie: String, name: String): Boolean {
        for (part in cookie.split(";")) {
            val pair = part.trim()
            val eq = pair.indexOf('=')
            if (eq <= 0) continue
            if (pair.substring(0, eq).trim() == name) {
                return pair.substring(eq + 1).trim().isNotEmpty()
            }
        }
        return false
    }
}
EOF56
  grep -q "\[56v1\]" "${PKG}/util/CloudAccountStore.kt" || die "CloudAccountStore.kt 写入后标记缺失"
  info "CloudAccountStore.kt 已写入"
fi
if [ -f "${PKG}/util/CloudQrLogin.kt" ] && grep -q "\[56v1\]" "${PKG}/util/CloudQrLogin.kt"; then
  info "CloudQrLogin.kt 已应用，跳过"
else
  mkdir -p "$(dirname "${PKG}/util/CloudQrLogin.kt")"
  cat > "${PKG}/util/CloudQrLogin.kt" <<'EOF56'
// [56v1] 网盘扫码登录链：夸克/UC 走 CAS token→service_ticket→account/info 换 cookie，
// 百度走 passport 二维码→unicast→qrbdusslogin。链路参照 FlyTV PanLogin 的公开协议步骤自写。
// 全部为阻塞网络调用，须在 IO 线程执行；日志不打印凭证值。
package com.github.avbox.osc.util

import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.net.HttpURLConnection
import java.net.SocketTimeoutException
import java.net.URL
import java.net.URLEncoder
import java.util.UUID

object CloudQrLogin {

    private const val UA =
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

    class Session(
        val drive: String,
        val qrUrl: String,
        internal val token: String,
        internal val gid: String,
        internal val jar: LinkedHashMap<String, String>,
    )

    class PollResult(
        val status: String, // wait / ok / expired
        val message: String,
        val cookie: String = "",
        val nickname: String = "",
        val member: String = "",
    )

    fun start(drive: String): Session = when (drive) {
        CloudAccountStore.DRIVE_UC -> startUc()
        CloudAccountStore.DRIVE_BAIDU -> startBaidu()
        else -> startQuark()
    }

    fun poll(session: Session): PollResult = when (session.drive) {
        CloudAccountStore.DRIVE_UC -> pollUc(session)
        CloudAccountStore.DRIVE_BAIDU -> pollBaidu(session)
        else -> pollQuark(session)
    }

    // ---- 夸克 ----

    private fun startQuark(): Session {
        val jar = LinkedHashMap<String, String>()
        val body = httpGet(
            "https://uop.quark.cn/cas/ajax/getTokenForQrcodeLogin?client_id=532&v=1.2&request_id=" +
                UUID.randomUUID(),
            jar,
        )
        val token = JSONObject(body).optJSONObject("data")
            ?.optJSONObject("members")?.optString("token").orEmpty()
        require(token.isNotBlank()) { "获取二维码失败，稍后再试" }
        val qrUrl = "https://su.quark.cn/4_eMHBJ?token=" + enc(token) +
            "&client_id=532&ssb=weblogin&uc_param_str=&uc_biz_str=" +
            enc("S:custom|OPT:SAREA@0|OPT:IMMERSIVE@1|OPT:BACK_BTN_STYLE@0")
        return Session(CloudAccountStore.DRIVE_QUARK, qrUrl, token, "", jar)
    }

    private fun pollQuark(session: Session): PollResult {
        val jar = LinkedHashMap<String, String>()
        val body = httpGet(
            "https://uop.quark.cn/cas/ajax/getServiceTicketByQrcodeToken?client_id=532&v=1.2&token=" +
                enc(session.token) + "&request_id=" + UUID.randomUUID(),
            jar,
        )
        val root = JSONObject(body)
        val status = root.optInt("status", 0)
        val ticket = root.optJSONObject("data")
            ?.optJSONObject("members")?.optString("service_ticket").orEmpty()
        if (status == 2000000 && ticket.isNotBlank()) {
            val info = exchangeQuarkTicket(ticket)
            if (info.cookie.isBlank()) {
                return PollResult("expired", "登录成功但换取 Cookie 失败，请重试")
            }
            return PollResult("ok", "登录成功", info.cookie, info.nickname, info.member)
        }
        return casWaitOrExpired(status, root.optString("message"))
    }

    private class ExchangeInfo(val cookie: String, val nickname: String, val member: String)

    private fun exchangeQuarkTicket(ticket: String): ExchangeInfo {
        val jar = LinkedHashMap<String, String>()
        var nickname = ""
        var member = ""
        runCatching {
            val body = httpGet(
                "https://pan.quark.cn/account/info?st=" + enc(ticket) + "&lw=scan",
                jar,
            )
            val root = JSONObject(body)
            nickname = root.optString("nickname")
            if (nickname.isBlank()) {
                nickname = root.optJSONObject("data")?.optString("nickname").orEmpty()
            }
        }
        // drive config 才下发 __puus 会话 cookie，缺它拉流会 412
        runCatching {
            httpGet("https://drive-pc.quark.cn/1/clouddrive/config?pr=ucpro&fr=pc&uc_param_str=", jar)
        }
        runCatching { httpGet("https://pan.quark.cn/", jar) }
        runCatching { httpGet("https://uop.quark.cn/", jar) }
        runCatching {
            val body = httpGet(
                "https://drive-pc.quark.cn/1/clouddrive/member?pr=ucpro&fr=pc&uc_param_str=" +
                    "&fetch_subscribe=true&_ch=home&fetch_identity=true",
                jar,
            )
            val data = JSONObject(body).optJSONObject("data")
            if (data != null) {
                if (nickname.isBlank()) nickname = data.optString("nickname")
                member = data.optString("member_type")
            }
        }
        val cookie = joinCookies(jar)
        AppLog.i(
            "echo-cloud quark exchange len=" + cookie.length +
                " fields=" + cookie.split(";").size +
                " puus=" + cookie.contains("__puus"),
        )
        return ExchangeInfo(cookie, nickname, member)
    }

    // ---- UC（与夸克同源 CAS，client_id 不同） ----

    private fun startUc(): Session {
        val jar = LinkedHashMap<String, String>()
        val body = httpPostForm(
            "https://api.open.uc.cn/cas/ajax/getTokenForQrcodeLogin?__dt=" +
                (1000 + (Math.random() * 99000).toInt()) + "&__t=" + System.currentTimeMillis(),
            "client_id=381&v=1.2&request_id=" + enc(UUID.randomUUID().toString()),
            jar,
        )
        val token = JSONObject(body).optJSONObject("data")
            ?.optJSONObject("members")?.optString("token").orEmpty()
        require(token.isNotBlank()) { "获取 UC 二维码失败，稍后再试" }
        val qrUrl = "https://su.uc.cn/1_n0ZCv" +
            "?uc_param_str=dsdnfrpfbivesscpgimibtbmnijblauputogpintnwktprchmt&token=" + enc(token) +
            "&client_id=381&uc_biz_str=" + enc("S:custom|C:titlebar_fix")
        return Session(CloudAccountStore.DRIVE_UC, qrUrl, token, "", jar)
    }

    private fun pollUc(session: Session): PollResult {
        val body = httpPostForm(
            "https://api.open.uc.cn/cas/ajax/getServiceTicketByQrcodeToken?__dt=" +
                (1000 + (Math.random() * 99000).toInt()) + "&__t=" + System.currentTimeMillis(),
            "client_id=381&v=1.2&request_id=" + enc(UUID.randomUUID().toString()) +
                "&token=" + enc(session.token),
            session.jar,
        )
        val root = JSONObject(body)
        val status = root.optInt("status", 0)
        var ticket = ""
        if (status == 2000000) {
            ticket = root.optJSONObject("data")
                ?.optJSONObject("members")?.optString("service_ticket").orEmpty()
        }
        if (ticket.isNotBlank()) {
            runCatching { httpGet("https://drive.uc.cn/account/info?st=" + enc(ticket), session.jar) }
            if (!joinCookies(session.jar).contains("__puus")) {
                runCatching {
                    httpGet("https://drive.uc.cn/1/clouddrive/config?pr=ucpro&fr=pc&uc_param_str=", session.jar)
                }
            }
            val cookie = joinCookies(session.jar)
            if (cookie.isBlank()) {
                return PollResult("expired", "登录成功但换取 Cookie 失败，请重试")
            }
            AppLog.i("echo-cloud uc exchange len=" + cookie.length)
            return PollResult("ok", "登录成功", cookie)
        }
        return casWaitOrExpired(status, root.optString("message"))
    }

    private fun casWaitOrExpired(status: Int, message: String): PollResult {
        if (status == 50004002 || status == 50004003 || status == 50004004) {
            val text = when (status) {
                50004002 -> "二维码已过期，请刷新"
                50004004 -> "已取消登录"
                else -> "登录失败，请重试"
            }
            return PollResult("expired", text)
        }
        val generic = message.isBlank() ||
            message.equals("ok", ignoreCase = true) ||
            message.equals("Query result is empty", ignoreCase = true)
        return PollResult("wait", if (generic) "等待扫码…" else message)
    }

    // ---- 百度 ----

    private fun startBaidu(): Session {
        val gid = UUID.randomUUID().toString().uppercase()
        val jar = LinkedHashMap<String, String>()
        val body = httpGet(
            "https://passport.baidu.com/v2/api/getqrcode?lp=pc&qrloginfrom=pc&gid=" + enc(gid),
            jar,
        )
        val root = JSONObject(body)
        var sign = root.optString("sign")
        val imgUrl = root.optString("imgurl")
        if (sign.isBlank() && imgUrl.contains("sign=")) {
            sign = imgUrl.substringAfter("sign=").substringBefore("&")
        }
        require(sign.isNotBlank()) { "获取百度二维码失败，稍后再试" }
        val qrUrl = "https://passport.baidu.com/v2/api/qrcode?sign=" + enc(sign) + "&lp=pc"
        return Session(CloudAccountStore.DRIVE_BAIDU, qrUrl, sign, gid, jar)
    }

    private fun pollBaidu(session: Session): PollResult {
        val ts = System.currentTimeMillis()
        val body = try {
            httpGet(
                "https://passport.baidu.com/channel/unicast?channel_id=" + enc(session.token) +
                    "&tpl=netdisk&gid=" + enc(session.gid) + "&apiver=v3&tt=" + ts + "&_=" + ts,
                session.jar,
                readTimeoutMs = 4500,
            )
        } catch (e: SocketTimeoutException) {
            return PollResult("wait", "等待扫码…")
        } catch (e: Exception) {
            return PollResult("wait", "网络波动，继续等待…")
        }
        val root = JSONObject(body)
        val errno = root.optInt("errno", -1)
        val channelV = root.optString("channel_v")
        var status = 0
        var value = ""
        if (channelV.isNotBlank()) {
            runCatching {
                val inner = JSONObject(channelV)
                status = inner.optInt("status", 0)
                value = inner.optString("v")
            }
        }
        if (status == 1 && value.isNotBlank()) {
            runCatching {
                httpGet(
                    "https://passport.baidu.com/v3/login/main/qrbdusslogin?bduss=" + enc(value) +
                        "&tpl=netdisk&apiver=v3&u=" + enc("https://pan.baidu.com/"),
                    session.jar,
                )
            }
            if (!session.jar.containsKey("BDUSS")) session.jar["BDUSS"] = value
            val cookie = joinCookies(session.jar)
            AppLog.i("echo-cloud baidu exchange len=" + cookie.length)
            return PollResult("ok", "登录成功", cookie)
        }
        if (status == 2) return PollResult("wait", "已扫码，请在手机上确认登录")
        if (errno != 0) return PollResult("expired", "二维码已失效，请刷新")
        return PollResult("wait", "等待扫码…")
    }

    // ---- 极简 HTTP：手动跟随重定向 + 收集 Set-Cookie ----

    private fun httpGet(
        url: String,
        jar: LinkedHashMap<String, String>,
        readTimeoutMs: Int = 20000,
    ): String {
        var current = url
        for (hop in 0..6) {
            val conn = URL(current).openConnection() as HttpURLConnection
            try {
                conn.instanceFollowRedirects = false
                conn.connectTimeout = 15000
                conn.readTimeout = readTimeoutMs
                conn.setRequestProperty("User-Agent", UA)
                conn.setRequestProperty("Accept", "*/*")
                if (jar.isNotEmpty()) conn.setRequestProperty("Cookie", joinCookies(jar))
                val code = conn.responseCode
                collectCookies(conn, jar)
                if (code in 300..399) {
                    val loc = conn.getHeaderField("Location") ?: return ""
                    current = URL(URL(current), loc).toString()
                    continue
                }
                val stream = if (code >= 400) conn.errorStream else conn.inputStream
                return stream?.use { input ->
                    val out = ByteArrayOutputStream()
                    val buf = ByteArray(8192)
                    while (true) {
                        val n = input.read(buf)
                        if (n <= 0) break
                        out.write(buf, 0, n)
                    }
                    out.toString(Charsets.UTF_8.name())
                } ?: ""
            } finally {
                conn.disconnect()
            }
        }
        return ""
    }

    private fun httpPostForm(
        url: String,
        formBody: String,
        jar: LinkedHashMap<String, String>,
    ): String {
        val conn = URL(url).openConnection() as HttpURLConnection
        try {
            conn.instanceFollowRedirects = true
            conn.requestMethod = "POST"
            conn.doOutput = true
            conn.connectTimeout = 15000
            conn.readTimeout = 20000
            conn.setRequestProperty("User-Agent", UA)
            conn.setRequestProperty("Accept", "application/json, text/plain, */*")
            conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded")
            if (jar.isNotEmpty()) conn.setRequestProperty("Cookie", joinCookies(jar))
            conn.outputStream.use { it.write(formBody.toByteArray(Charsets.UTF_8)) }
            val code = conn.responseCode
            collectCookies(conn, jar)
            val stream = if (code >= 400) conn.errorStream else conn.inputStream
            return stream?.bufferedReader(Charsets.UTF_8)?.use { it.readText() } ?: ""
        } finally {
            conn.disconnect()
        }
    }

    private fun collectCookies(conn: HttpURLConnection, jar: LinkedHashMap<String, String>) {
        for ((name, values) in conn.headerFields) {
            if (name == null || !name.equals("Set-Cookie", ignoreCase = true)) continue
            for (v in values) {
                val pair = v.substringBefore(";").trim()
                val eq = pair.indexOf('=')
                if (eq <= 0) continue
                val key = pair.substring(0, eq).trim()
                val value = pair.substring(eq + 1).trim()
                if (key.isNotEmpty()) jar[key] = value
            }
        }
    }

    private fun joinCookies(jar: LinkedHashMap<String, String>): String =
        jar.entries.joinToString("; ") { it.key + "=" + it.value }

    private fun enc(s: String): String = URLEncoder.encode(s, "UTF-8")
}
EOF56
  grep -q "\[56v1\]" "${PKG}/util/CloudQrLogin.kt" || die "CloudQrLogin.kt 写入后标记缺失"
  info "CloudQrLogin.kt 已写入"
fi
if [ -f "${PKG}/ui/CloudAccountActivity.kt" ] && grep -q "\[56v1\]" "${PKG}/ui/CloudAccountActivity.kt"; then
  info "CloudAccountActivity.kt 已应用，跳过"
else
  mkdir -p "$(dirname "${PKG}/ui/CloudAccountActivity.kt")"
  cat > "${PKG}/ui/CloudAccountActivity.kt" <<'EOF56'
// [56v1] 网盘账号子页入口，照 PreferenceSettingsActivity 模式。
package com.github.avbox.osc.ui

import android.content.Context
import android.content.Intent
import androidx.compose.ui.platform.ComposeView
import com.github.avbox.osc.R
import com.github.avbox.osc.ui.base.BaseActivity
import com.github.avbox.osc.ui.components.SheetHostScaffold
import com.github.avbox.osc.ui.page.CloudAccountScreen
import com.github.avbox.osc.ui.theme.AVBoxTheme
import com.github.avbox.osc.ui.theme.enableTransparentEdgeToEdge
import com.github.avbox.osc.util.CloudAccountStore

class CloudAccountActivity : BaseActivity() {

    companion object {
        private const val EXTRA_DRIVE = "cloud_drive"

        fun start(context: Context, drive: String) {
            val intent = Intent(context, CloudAccountActivity::class.java)
            intent.putExtra(EXTRA_DRIVE, drive)
            context.startActivity(intent)
        }
    }

    override fun shouldRefreshAutoSize(): Boolean = true

    override fun hideSysBar() {
    }

    override fun init() {
        enableTransparentEdgeToEdge()
        val drive = intent.getStringExtra(EXTRA_DRIVE) ?: CloudAccountStore.DRIVE_QUARK
        findViewById<ComposeView>(R.id.compose_view).setContent {
            AVBoxTheme {
                SheetHostScaffold {
                    CloudAccountScreen(drive = drive, onNavigateBack = { finish() })
                }
            }
        }
    }
}
EOF56
  grep -q "\[56v1\]" "${PKG}/ui/CloudAccountActivity.kt" || die "CloudAccountActivity.kt 写入后标记缺失"
  info "CloudAccountActivity.kt 已写入"
fi
if [ -f "${PKG}/ui/page/CloudAccountPage.kt" ] && grep -q "\[56v1\]" "${PKG}/ui/page/CloudAccountPage.kt"; then
  info "CloudAccountPage.kt 已应用，跳过"
else
  mkdir -p "$(dirname "${PKG}/ui/page/CloudAccountPage.kt")"
  cat > "${PKG}/ui/page/CloudAccountPage.kt" <<'EOF56'
// [56v1] 网盘账号页：排版参照用户截图（已登录大卡/重新扫码/手动 Cookie/退出登录/
// 分组标题+说明）与 tvbox-tv 网盘中心扫码结构（标题+二维码+状态+刷新/取消）。
// 颜色全部走 MaterialTheme.colorScheme，不硬编码。
package com.github.avbox.osc.ui.page

import android.app.Activity
import android.graphics.Bitmap
import android.widget.Toast
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.github.avbox.osc.R
import com.github.avbox.osc.api.ApiConfig
import com.github.avbox.osc.ui.components.AppTopBarScaffold
import com.github.avbox.osc.ui.components.SettingsCard
import com.github.avbox.osc.ui.components.SettingsCardPosition
import com.github.avbox.osc.ui.components.SettingsGroup
import com.github.avbox.osc.ui.components.SettingsRow
import com.github.avbox.osc.ui.components.TopBarActionBox
import com.github.avbox.osc.util.CloudAccountStore
import com.github.avbox.osc.util.CloudQrLogin
import com.github.avbox.osc.util.PermissionHelper
import com.google.zxing.BarcodeFormat
import com.google.zxing.MultiFormatWriter
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

@Composable
fun CloudAccountScreen(drive: String, onNavigateBack: () -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var loggedIn by remember { mutableStateOf(CloudAccountStore.isLoggedIn(drive)) }
    var nickname by remember { mutableStateOf(CloudAccountStore.nickname(drive)) }
    var session by remember { mutableStateOf<CloudQrLogin.Session?>(null) }
    var qrBitmap by remember { mutableStateOf<Bitmap?>(null) }
    var statusText by remember { mutableStateOf("") }
    var busy by remember { mutableStateOf(false) }
    var manualDialog by remember { mutableStateOf(false) }
    var manualText by remember { mutableStateOf("") }

    fun refreshState() {
        loggedIn = CloudAccountStore.isLoggedIn(drive)
        nickname = CloudAccountStore.nickname(drive)
    }

    fun startQr() {
        if (busy) return
        busy = true
        statusText = "正在生成二维码…"
        scope.launch {
            val result = runCatching {
                withContext(Dispatchers.IO) { CloudQrLogin.start(drive) }
            }
            busy = false
            result.onSuccess { s ->
                session = s
                qrBitmap = makeQrBitmap(s.qrUrl)
                statusText = "等待扫码…"
            }.onFailure {
                statusText = it.message ?: "获取二维码失败，稍后再试"
                Toast.makeText(context, statusText, Toast.LENGTH_SHORT).show()
            }
        }
    }

    // 进页：申请外部存储权限（摸鱼通道写 TVBox 目录需要），并做 __puus 节流回写
    LaunchedEffect(drive) {
        val activity = context as? Activity
        if (activity != null && !PermissionHelper.isStorageGranted(context)) {
            PermissionHelper.requestStorage(activity) { _, _ ->
                scope.launch(Dispatchers.IO) { CloudAccountStore.distribute() }
            }
        }
        withContext(Dispatchers.IO) {
            val changed = runCatching { CloudAccountStore.maybeRefreshPuus() }.getOrDefault(false)
            CloudAccountStore.distribute()
            if (changed) runCatching { ApiConfig.get().clearSpiderCache() }
        }
        refreshState()
    }

    // 扫码轮询
    LaunchedEffect(session) {
        val current = session ?: return@LaunchedEffect
        var rounds = 0
        while (rounds < 90) {
            delay(2000)
            if (session !== current) return@LaunchedEffect
            val result = runCatching {
                withContext(Dispatchers.IO) { CloudQrLogin.poll(current) }
            }.getOrElse {
                CloudQrLogin.PollResult("wait", "网络波动，继续等待…")
            }
            if (session !== current) return@LaunchedEffect
            statusText = result.message
            when (result.status) {
                "ok" -> {
                    withContext(Dispatchers.IO) {
                        CloudAccountStore.save(drive, result.cookie, result.nickname, result.member)
                        runCatching { ApiConfig.get().clearSpiderCache() }
                    }
                    session = null
                    qrBitmap = null
                    refreshState()
                    Toast.makeText(context, "登录成功", Toast.LENGTH_SHORT).show()
                    return@LaunchedEffect
                }
                "expired" -> {
                    session = null
                    qrBitmap = null
                    return@LaunchedEffect
                }
            }
            rounds++
        }
        if (session === current) {
            session = null
            qrBitmap = null
            statusText = "等待登录结果超时，请刷新二维码重试"
        }
    }

    AppTopBarScaffold(
        titleContent = {
            Text(
                text = CloudAccountStore.titleOf(drive),
                style = MaterialTheme.typography.headlineSmall,
                color = MaterialTheme.colorScheme.onSurface,
            )
        },
        navigationIcon = {
            TopBarActionBox(
                R.drawable.ic_arrow_left,
                stringResource(R.string.common_back),
                onClick = onNavigateBack,
            )
        },
    ) { topPad, _ ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 16.dp)
                .padding(bottom = 24.dp),
            verticalArrangement = Arrangement.spacedBy(28.dp),
        ) {
            Spacer(Modifier.height(topPad + 8.dp))

            // 已登录/未登录大卡（参照截图：对勾圆标 + 状态 + 说明 + 主按钮）
            Surface(
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(24.dp),
                color = MaterialTheme.colorScheme.surfaceContainer,
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 20.dp, vertical = 28.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    Box(
                        modifier = Modifier
                            .size(72.dp)
                            .clip(CircleShape)
                            .background(
                                if (loggedIn) {
                                    MaterialTheme.colorScheme.primaryContainer
                                } else {
                                    MaterialTheme.colorScheme.surfaceVariant
                                },
                            ),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            imageVector = Icons.Filled.Check,
                            contentDescription = null,
                            tint = if (loggedIn) {
                                MaterialTheme.colorScheme.onPrimaryContainer
                            } else {
                                MaterialTheme.colorScheme.onSurfaceVariant
                            },
                            modifier = Modifier.size(36.dp),
                        )
                    }
                    Text(
                        text = if (loggedIn) "已登录" else "未登录",
                        style = MaterialTheme.typography.titleLarge,
                        color = MaterialTheme.colorScheme.onSurface,
                    )
                    if (loggedIn && nickname.isNotBlank()) {
                        Text(
                            text = nickname,
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                    }
                    Text(
                        text = "网盘线路播放时会使用这个账号。",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        textAlign = TextAlign.Center,
                    )
                    Button(
                        onClick = { startQr() },
                        enabled = !busy,
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Text(if (loggedIn) "重新扫码登录" else "扫码登录")
                    }
                }
            }

            // 扫码卡（参照 tvbox-tv：标题 + 二维码 + 状态 + 刷新/取消）
            val bitmap = qrBitmap
            if (bitmap != null) {
                Surface(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(24.dp),
                    color = MaterialTheme.colorScheme.surfaceContainer,
                ) {
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 20.dp, vertical = 24.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(12.dp),
                    ) {
                        Text(
                            text = CloudAccountStore.titleOf(drive) + "扫码登录",
                            style = MaterialTheme.typography.titleMedium,
                            color = MaterialTheme.colorScheme.onSurface,
                        )
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(12.dp))
                                .background(MaterialTheme.colorScheme.surface)
                                .padding(12.dp),
                        ) {
                            Image(
                                bitmap = bitmap.asImageBitmap(),
                                contentDescription = "登录二维码",
                                modifier = Modifier.size(220.dp),
                            )
                        }
                        Text(
                            text = statusText,
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            textAlign = TextAlign.Center,
                        )
                        OutlinedButton(
                            onClick = { startQr() },
                            enabled = !busy,
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Text("刷新二维码")
                        }
                        TextButton(
                            onClick = {
                                session = null
                                qrBitmap = null
                                statusText = ""
                            },
                        ) {
                            Text("取消")
                        }
                    }
                }
            } else if (statusText.isNotBlank()) {
                Text(
                    text = statusText,
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.padding(horizontal = 16.dp),
                )
            }

            // 同步说明（参照截图“影视源里的登录状态”分组 + 说明文字）
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                SettingsGroup(title = "影视源里的登录状态") {
                    SettingsCard(SettingsCardPosition.SINGLE) {
                        SettingsRow(
                            title = if (loggedIn) "已同步给订阅源" else "未登录",
                            subtitle = "登录后自动同步，播放时源里不再弹扫码",
                            valueText = if (loggedIn) "已登录" else "未登录",
                        )
                    }
                }
                Text(
                    text = "部分 TVBox 站点的线路来自网盘分享，需要登录对应网盘后才能播放。" +
                        "登录凭据只保存在本机；同步给源时会在外部存储 TVBox 目录写一份，" +
                        "有存储权限的应用能读到，介意的话不要登录。",
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.padding(horizontal = 16.dp),
                )
            }

            // 手动 Cookie + 退出登录（参照截图底部组）
            SettingsGroup(title = null) {
                SettingsCard(
                    if (loggedIn) SettingsCardPosition.FIRST else SettingsCardPosition.SINGLE,
                ) {
                    SettingsRow(
                        title = "手动填写 Cookie",
                        subtitle = "扫码不行时粘贴浏览器里的 Cookie",
                        onClick = {
                            manualText = ""
                            manualDialog = true
                        },
                    )
                }
                if (loggedIn) {
                    SettingsCard(SettingsCardPosition.LAST) {
                        SettingsRow(
                            title = "退出登录",
                            onClick = {
                                scope.launch {
                                    withContext(Dispatchers.IO) {
                                        CloudAccountStore.logout(drive)
                                        runCatching { ApiConfig.get().clearSpiderCache() }
                                    }
                                    session = null
                                    qrBitmap = null
                                    refreshState()
                                    Toast.makeText(context, "已退出登录", Toast.LENGTH_SHORT).show()
                                }
                            },
                        )
                    }
                }
            }
        }
    }

    if (manualDialog) {
        AlertDialog(
            onDismissRequest = { manualDialog = false },
            title = { Text("手动填写 Cookie") },
            text = {
                OutlinedTextField(
                    value = manualText,
                    onValueChange = { manualText = it },
                    placeholder = { Text("粘贴 Cookie 全串") },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(140.dp),
                )
            },
            confirmButton = {
                TextButton(
                    onClick = {
                        val text = manualText.trim()
                        manualDialog = false
                        if (text.isBlank()) {
                            Toast.makeText(context, "Cookie 不能为空", Toast.LENGTH_SHORT).show()
                        } else {
                            scope.launch {
                                withContext(Dispatchers.IO) {
                                    CloudAccountStore.save(drive, text, "", "")
                                    runCatching { ApiConfig.get().clearSpiderCache() }
                                }
                                refreshState()
                                Toast.makeText(context, "已保存", Toast.LENGTH_SHORT).show()
                            }
                        }
                    },
                ) {
                    Text("保存")
                }
            },
            dismissButton = {
                TextButton(onClick = { manualDialog = false }) {
                    Text("取消")
                }
            },
        )
    }
}

private fun makeQrBitmap(content: String): Bitmap? {
    return runCatching {
        val size = 640
        val matrix = MultiFormatWriter().encode(content, BarcodeFormat.QR_CODE, size, size)
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.RGB_565)
        for (x in 0 until size) {
            for (y in 0 until size) {
                bitmap.setPixel(
                    x,
                    y,
                    if (matrix.get(x, y)) {
                        android.graphics.Color.BLACK
                    } else {
                        android.graphics.Color.WHITE
                    },
                )
            }
        }
        bitmap
    }.getOrNull()
}
EOF56
  grep -q "\[56v1\]" "${PKG}/ui/page/CloudAccountPage.kt" || die "CloudAccountPage.kt 写入后标记缺失"
  info "CloudAccountPage.kt 已写入"
fi
if [ -f "${AVBOX_DIR}/app/src/main/res/drawable/ic_settings_cloud.xml" ] && grep -q "\[56v1\]" "${AVBOX_DIR}/app/src/main/res/drawable/ic_settings_cloud.xml"; then
  info "ic_settings_cloud.xml 已应用，跳过"
else
  mkdir -p "$(dirname "${AVBOX_DIR}/app/src/main/res/drawable/ic_settings_cloud.xml")"
  cat > "${AVBOX_DIR}/app/src/main/res/drawable/ic_settings_cloud.xml" <<'EOF56'
<?xml version="1.0" encoding="utf-8"?>
<!-- [56v1] 网盘账号行图标 -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FF1F1F1F"
        android:pathData="M19.35,10.04A7.49,7.49 0,0 0,12 4C9.11,4 6.6,5.64 5.35,8.04A5.99,5.99 0,0 0,0 14c0,3.31 2.69,6 6,6h13c2.76,0 5,-2.24 5,-5 0,-2.64 -2.05,-4.78 -4.65,-4.96z" />
</vector>
EOF56
  grep -q "\[56v1\]" "${AVBOX_DIR}/app/src/main/res/drawable/ic_settings_cloud.xml" || die "ic_settings_cloud.xml 写入后标记缺失"
  info "ic_settings_cloud.xml 已写入"
fi

info "[56v1] 网盘登录第一版完成"

# --- [56v2] merge 框架反射注入夸克 cookie（只做夸克，UC/百度无公开证据不猜） ---
JAR_LOADER="${AVBOX_DIR}/app/src/main/java/com/github/catvod/crawler/JarLoader.kt"
[ -f "$JAR_LOADER" ] || die "[56v2] 缺文件：$JAR_LOADER"

# [56v2] 新文件 util/CloudPanInjector.kt：注册已加载 loader + 反射注入。
if [ -f "${PKG}/util/CloudPanInjector.kt" ] && grep -q "\[56v2\]" "${PKG}/util/CloudPanInjector.kt"; then
  info "[56v2] CloudPanInjector.kt 已应用，跳过"
else
  mkdir -p "$(dirname "${PKG}/util/CloudPanInjector.kt")"
  cat > "${PKG}/util/CloudPanInjector.kt" <<'EOF56V2'
// [56v2] merge 框架网盘引擎反射注入（只做夸克）。
// 依据 FlyTV Host.injectPanToken 公开实现：引擎类
// com.github.catvod.spider.merge.b.w，单例在内部类 w$a 的静态字段
// （类型为 w 本身），注入方法为静态 a(w, String cookie)。
// 类不存在/形状不符/单例为空一律跳过打日志，绝不崩；日志只记长度。
// UC/百度 merge 通道无公开证据，不猜类名。
package com.github.avbox.osc.util

import dalvik.system.DexClassLoader
import java.lang.ref.WeakReference
import java.lang.reflect.Modifier

object CloudPanInjector {

    private val loaders = mutableListOf<WeakReference<DexClassLoader>>()

    /** jar load 后调用：登记 loader 并立即注入当前夸克 cookie。 */
    fun onJarLoaded(loader: DexClassLoader) {
        synchronized(loaders) {
            loaders.removeAll { it.get() == null }
            if (loaders.none { it.get() === loader }) {
                loaders.add(WeakReference(loader))
            }
        }
        inject(loader)
    }

    /** 登录/刷新/退出后调用：对全部已加载 loader 再注入。 */
    fun reinjectAll() {
        val snapshot: List<DexClassLoader>
        synchronized(loaders) {
            loaders.removeAll { it.get() == null }
            snapshot = loaders.mapNotNull { it.get() }
        }
        for (loader in snapshot) {
            inject(loader)
        }
    }

    private fun inject(loader: DexClassLoader) {
        try {
            val cookie = CloudAccountStore.cookie(CloudAccountStore.DRIVE_QUARK)
            if (cookie.isBlank()) {
                // 退出后 cookie 已空：无证据空串能清引擎登录态，不猜传；
                // 页面退出后清 spider 缓存会丢弃旧 loader，新 loader 不再注入。
                AppLog.i("echo-cloud pan inject skipped len=0")
                return
            }
            val wc = loader.loadClass("com.github.catvod.spider.merge.b.w")
            val inner = loader.loadClass("com.github.catvod.spider.merge.b.w\$a")
            val fields = inner.declaredFields.filter {
                it.type == wc && Modifier.isStatic(it.modifiers)
            }
            if (fields.size != 1) {
                AppLog.e("echo-cloud pan inject unsupported singletonFields=" + fields.size)
                return
            }
            val field = fields[0]
            field.isAccessible = true
            val inst = field.get(null)
            if (inst == null) {
                AppLog.e("echo-cloud pan inject unsupported singleton=null")
                return
            }
            val methods = wc.declaredMethods.filter {
                it.name == "a" &&
                    Modifier.isStatic(it.modifiers) &&
                    it.parameterCount == 2 &&
                    it.parameterTypes[0] == wc &&
                    it.parameterTypes[1] == String::class.java
            }
            if (methods.size != 1) {
                AppLog.e("echo-cloud pan inject unsupported methods=" + methods.size)
                return
            }
            val method = methods[0]
            method.isAccessible = true
            method.invoke(null, inst, cookie)
            AppLog.i("echo-cloud pan token injected len=" + cookie.length)
        } catch (e: ClassNotFoundException) {
            AppLog.i("echo-cloud pan inject skipped no merge engine")
        } catch (e: Throwable) {
            AppLog.e(
                "echo-cloud pan inject failed " + e.javaClass.simpleName + ":" + e.message
            )
        }
    }
}
EOF56V2
  grep -q "\[56v2\]" "${PKG}/util/CloudPanInjector.kt" || die "[56v2] CloudPanInjector.kt 写入后标记缺失"
  info "[56v2] CloudPanInjector.kt 已写入"
fi

# [56v2] JarLoader：import + load 后注入调用（锚 injectProxyPort 调用点，
# 时机与 FlyTV 一致：jar 已加载、spider.init 之前）。
python3 - "$JAR_LOADER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
if "[56v2]" in s:
    print("[56v2] JarLoader 已应用，跳过")
else:
    anchor = "import com.github.avbox.osc.util.AppLog\n"
    assert s.count(anchor) == 1, "[56v2] JarLoader import 锚点异常（期望 1，实际 %d）" % s.count(anchor)
    s = s.replace(
        anchor,
        anchor + "import com.github.avbox.osc.util.CloudPanInjector // [56v2]\n",
    )
    anchor = "            injectProxyPort(loader)\n            loaders[key] = loader\n"
    assert s.count(anchor) == 1, "[56v2] JarLoader load 锚点异常（期望 1，实际 %d）" % s.count(anchor)
    s = s.replace(
        anchor,
        "            injectProxyPort(loader)\n"
        "            CloudPanInjector.onJarLoaded(loader) // [56v2]\n"
        "            loaders[key] = loader\n",
    )
    open(path, "w", encoding="utf-8").write(s)
    print("[56v2] JarLoader 已写入")
PYEOF
grep -q "CloudPanInjector.onJarLoaded(loader" "$JAR_LOADER" || die "[56v2] JarLoader 注入调用缺失" # [56v4] 签名加参，grep 放宽

# [56v2] CloudAccountStore：distribute 末尾与 logout 后全量重注入。
# save/手动粘贴经 distribute，__puus 刷新变化经 distribute，退出经 logout。
python3 - "${PKG}/util/CloudAccountStore.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
if "[56v2]" in s:
    print("[56v2] CloudAccountStore 已应用，跳过")
else:
    anchor = (
        "            runCatching { writeWex(drive, c) }\n"
        "                .onFailure { AppLog.e(\"echo-cloud wex failed drive=\" + drive + \" \" + it.message) }\n"
        "        }\n"
        "    }\n"
    )
    assert s.count(anchor) == 1, "[56v2] distribute 锚点异常（期望 1，实际 %d）" % s.count(anchor)
    s = s.replace(
        anchor,
        "            runCatching { writeWex(drive, c) }\n"
        "                .onFailure { AppLog.e(\"echo-cloud wex failed drive=\" + drive + \" \" + it.message) }\n"
        "        }\n"
        "        CloudPanInjector.reinjectAll() // [56v2]\n"
        "    }\n",
    )
    anchor = "        AppLog.i(\"echo-cloud logout drive=\" + drive)\n"
    assert s.count(anchor) == 1, "[56v2] logout 锚点异常（期望 1，实际 %d）" % s.count(anchor)
    s = s.replace(
        anchor,
        "        CloudPanInjector.reinjectAll() // [56v2]\n" + anchor,
    )
    open(path, "w", encoding="utf-8").write(s)
    print("[56v2] CloudAccountStore 已写入")
PYEOF
grep -q "CloudPanInjector.reinjectAll()" "${PKG}/util/CloudAccountStore.kt" || die "[56v2] CloudAccountStore 重注入调用缺失"

info "[56v2] merge 反射注入通道完成"

# --- [56v3] 同步状态诚实显示：真实结果存 KV，页面按结果三态显示 ---
# KVKeys/KVKeySpec：同步状态键（JSON：时间+各通道结果，避 cache_ 前缀）
python3 - "$KVKEYS" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v3]' in s:
    print('[56v3] KVKeys 已应用，跳过')
    sys.exit(0)
anchor = '    const val CLOUD_PUUS_CHECKED_AT = "cloud_puus_checked_at"\n'
assert s.count(anchor) == 1, '[56v3] KVKeys 锚点异常（期望 1，实际 %d）' % s.count(anchor)
s = s.replace(anchor, anchor + """    // [56v3] 同步真实结果（JSON，含时间与各通道状态）
    const val CLOUD_SYNC_STATUS_QUARK = "cloud_sync_status_quark"
    const val CLOUD_SYNC_STATUS_UC = "cloud_sync_status_uc"
    const val CLOUD_SYNC_STATUS_BAIDU = "cloud_sync_status_baidu"
""")
open(path, 'w', encoding='utf-8').write(s)
print('[56v3] KVKeys 已写入')
PYEOF
python3 - "$KVKEYSPEC" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v3]' in s:
    print('[56v3] KVKeySpec 已应用，跳过')
    sys.exit(0)
anchor = '            register(KVKeys.CLOUD_PUUS_CHECKED_AT, 0L)\n'
assert s.count(anchor) == 1, '[56v3] KVKeySpec 锚点异常（期望 1，实际 %d）' % s.count(anchor)
s = s.replace(anchor, anchor + """            // [56v3] 同步真实结果类型注册
            register(KVKeys.CLOUD_SYNC_STATUS_QUARK, "")
            register(KVKeys.CLOUD_SYNC_STATUS_UC, "")
            register(KVKeys.CLOUD_SYNC_STATUS_BAIDU, "")
""")
open(path, 'w', encoding='utf-8').write(s)
print('[56v3] KVKeySpec 已写入')
PYEOF
grep -q "CLOUD_SYNC_STATUS_QUARK" "$KVKEYS" || die "[56v3] KVKeys 同步状态键缺失"
grep -q "CLOUD_SYNC_STATUS_QUARK" "$KVKEYSPEC" || die "[56v3] KVKeySpec 同步状态注册缺失"

# [56v3] CloudAccountStore：通道返回真实结果 + 同步状态记录与判定。
python3 - "${PKG}/util/CloudAccountStore.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v3]' in s:
    print('[56v3] CloudAccountStore 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v3] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    """    private fun updatedKey(drive: String): String = when (drive) {
        DRIVE_QUARK -> KVKeys.CLOUD_QUARK_UPDATED_AT
        DRIVE_UC -> KVKeys.CLOUD_UC_UPDATED_AT
        else -> KVKeys.CLOUD_BAIDU_UPDATED_AT
    }
""",
    """    private fun updatedKey(drive: String): String = when (drive) {
        DRIVE_QUARK -> KVKeys.CLOUD_QUARK_UPDATED_AT
        DRIVE_UC -> KVKeys.CLOUD_UC_UPDATED_AT
        else -> KVKeys.CLOUD_BAIDU_UPDATED_AT
    }

    // [56v3] 同步真实结果：文件通道 ok/fail/na（na=该盘无此通道），
    // 反射注入 ok/pending（尚无源加载）/noengine（无 merge 引擎）/
    // unsupported（形状不符或单例为空）/fail。页面只认这里的结果。
    data class SyncSummary(
        val at: Long,
        val moyu: String,
        val pizazz: String,
        val wex: String,
        val inject: String,
        val injectOk: Int,
        val injectTotal: Int,
    )

    private fun syncStatusKey(drive: String): String = when (drive) {
        DRIVE_QUARK -> KVKeys.CLOUD_SYNC_STATUS_QUARK
        DRIVE_UC -> KVKeys.CLOUD_SYNC_STATUS_UC
        else -> KVKeys.CLOUD_SYNC_STATUS_BAIDU
    }

    fun syncSummary(drive: String): SyncSummary? {
        val raw = KV.get(syncStatusKey(drive), "").trim()
        if (raw.isBlank()) return null
        return runCatching {
            val o = JSONObject(raw)
            SyncSummary(
                at = o.optLong("at", 0L),
                moyu = o.optString("moyu", ""),
                pizazz = o.optString("pizazz", ""),
                wex = o.optString("wex", ""),
                inject = o.optString("inject", ""),
                injectOk = o.optInt("injectOk", 0),
                injectTotal = o.optInt("injectTotal", 0),
            )
        }.getOrNull()
    }

    private fun writeSyncStatus(drive: String, summary: SyncSummary) {
        val o = JSONObject()
        o.put("at", summary.at)
        o.put("moyu", summary.moyu)
        o.put("pizazz", summary.pizazz)
        o.put("wex", summary.wex)
        o.put("inject", summary.inject)
        o.put("injectOk", summary.injectOk)
        o.put("injectTotal", summary.injectTotal)
        KV.put(syncStatusKey(drive), o.toString())
    }

    /** distribute 后记录文件通道真实结果，保留已有注入结果待 reinject 覆盖。 */
    internal fun recordFileSync(drive: String, moyu: String, pizazz: String, wex: String) {
        val old = syncSummary(drive)
        writeSyncStatus(
            drive,
            SyncSummary(
                at = System.currentTimeMillis(),
                moyu = moyu,
                pizazz = pizazz,
                wex = wex,
                inject = old?.inject ?: "",
                injectOk = old?.injectOk ?: 0,
                injectTotal = old?.injectTotal ?: 0,
            ),
        )
    }

    /** 注入器记录夸克反射注入聚合结果，保留已有文件通道结果。 */
    internal fun recordInjectSync(inject: String, injectOk: Int, injectTotal: Int) {
        val old = syncSummary(DRIVE_QUARK)
        writeSyncStatus(
            DRIVE_QUARK,
            SyncSummary(
                at = System.currentTimeMillis(),
                moyu = old?.moyu ?: "",
                pizazz = old?.pizazz ?: "",
                wex = old?.wex ?: "",
                inject = inject,
                injectOk = injectOk,
                injectTotal = injectTotal,
            ),
        )
    }

    /**
     * 是否真同步成功（页面显示“已同步”的唯一依据）：
     * 状态须不早于当前凭证更新时间；夸克须反射注入成功至少一个引擎
     * （文件写了引擎不读，装机实测不算同步）；UC 须摸鱼+Pizazz 文件
     * 通道都写入成功；百度须 Pizazz+王二小通道都写入成功。
     */
    fun isSynced(drive: String, summary: SyncSummary?): Boolean {
        if (!isLoggedIn(drive) || summary == null || summary.at <= 0L) return false
        val updatedAt = KV.get(updatedKey(drive), 0L)
        if (updatedAt > 0L && summary.at < updatedAt) return false
        return when (drive) {
            DRIVE_QUARK -> summary.inject == "ok" && summary.injectOk > 0
            DRIVE_UC -> summary.moyu == "ok" && summary.pizazz == "ok"
            else -> summary.pizazz == "ok" && summary.wex == "ok"
        }
    }
""",
    'updatedKey',
)

rep(
    "        KV.delete(updatedKey(drive))\n",
    "        KV.delete(updatedKey(drive))\n        KV.delete(syncStatusKey(drive)) // [56v3]\n",
    'logout 清同步状态',
)

rep(
    """    /** 把三家现有凭证全打一遍三条通道；单通道失败只记日志不抛。 */
    fun distribute() {
        for (drive in DRIVES) {
            val c = cookie(drive)
            if (c.isBlank()) continue
            runCatching { writeMoyu(drive, c) }
                .onFailure { AppLog.e("echo-cloud moyu failed drive=" + drive + " " + it.message) }
            runCatching { writePizazz(drive, c) }
                .onFailure { AppLog.e("echo-cloud pizazz failed drive=" + drive + " " + it.message) }
            runCatching { writeWex(drive, c) }
                .onFailure { AppLog.e("echo-cloud wex failed drive=" + drive + " " + it.message) }
        }
        CloudPanInjector.reinjectAll() // [56v2]
    }
""",
    """    /** 把三家现有凭证全打一遍三条通道；记录各通道真实结果，不抛。 */
    fun distribute() {
        for (drive in DRIVES) {
            val c = cookie(drive)
            if (c.isBlank()) {
                KV.delete(syncStatusKey(drive)) // [56v3]
                continue
            }
            val moyu = runCatching { writeMoyu(drive, c) }
                .onFailure { AppLog.e("echo-cloud moyu failed drive=" + drive + " " + it.message) }
                .getOrDefault("fail")
            val pizazz = runCatching { writePizazz(drive, c) }
                .onFailure { AppLog.e("echo-cloud pizazz failed drive=" + drive + " " + it.message) }
                .getOrDefault("fail")
            val wex = runCatching { writeWex(drive, c) }
                .onFailure { AppLog.e("echo-cloud wex failed drive=" + drive + " " + it.message) }
                .getOrDefault("fail")
            recordFileSync(drive, moyu, pizazz, wex) // [56v3]
        }
        CloudPanInjector.reinjectAll() // [56v2]
    }
""",
    'distribute',
)

rep(
    """    private fun writeMoyu(drive: String, cookie: String) {
        val name = when (drive) {
            DRIVE_QUARK -> "quark.txt"
            DRIVE_UC -> "uc.txt"
            else -> return
        }
        val dir = File(FileUtils.rootPath(), "TVBox")
        if (!dir.exists()) dir.mkdirs()
        File(dir, name).writeText(cookie, Charsets.UTF_8)
    }
""",
    """    private fun writeMoyu(drive: String, cookie: String): String {
        val name = when (drive) {
            DRIVE_QUARK -> "quark.txt"
            DRIVE_UC -> "uc.txt"
            else -> return "na"
        }
        val dir = File(FileUtils.rootPath(), "TVBox")
        if (!dir.exists()) dir.mkdirs()
        File(dir, name).writeText(cookie, Charsets.UTF_8)
        return "ok"
    }
""",
    'writeMoyu',
)

rep(
    """    private fun writePizazz(drive: String, cookie: String) {
        val context = AppContextHolder.context() ?: return
""",
    """    private fun writePizazz(drive: String, cookie: String): String {
        val context = AppContextHolder.context() ?: return "fail"
""",
    'writePizazz 签名',
)

rep(
    """        val text = single.toString()
        for (dir in pizazzDirs(context)) {
            runCatching {
                if (!dir.exists()) dir.mkdirs()
                for (name in singleFileNames(drive)) {
                    File(dir, name).writeText(text, Charsets.UTF_8)
                }
            }.onFailure {
                AppLog.e("echo-cloud pizazz mirror failed drive=" + drive + " " + it.message)
            }
        }
""",
    """        val text = single.toString()
        var mirrorOk = 0
        for (dir in pizazzDirs(context)) {
            runCatching {
                if (!dir.exists()) dir.mkdirs()
                for (name in singleFileNames(drive)) {
                    File(dir, name).writeText(text, Charsets.UTF_8)
                }
                mirrorOk++
            }.onFailure {
                AppLog.e("echo-cloud pizazz mirror failed drive=" + drive + " " + it.message)
            }
        }
""",
    'writePizazz 镜像计数',
)

rep(
    """        ensurePizazzDefaults(cfg)
        cfg.put(configField(drive), cookie)
        cfgFile.parentFile?.mkdirs()
        cfgFile.writeText(cfg.toString(), Charsets.UTF_8)
    }
""",
    """        ensurePizazzDefaults(cfg)
        cfg.put(configField(drive), cookie)
        cfgFile.parentFile?.mkdirs()
        cfgFile.writeText(cfg.toString(), Charsets.UTF_8)
        // [56v3] config 写入且至少一处镜像成功才算 ok
        return if (mirrorOk > 0) "ok" else "fail"
    }
""",
    'writePizazz 返回',
)

rep(
    """    private fun writeWex(drive: String, cookie: String) {
        if (drive == DRIVE_UC) return
        val context = AppContextHolder.context() ?: return
""",
    """    private fun writeWex(drive: String, cookie: String): String {
        if (drive == DRIVE_UC) return "na"
        val context = AppContextHolder.context() ?: return "fail"
""",
    'writeWex 签名',
)

rep(
    """            else -> return
        }
        editor.commit()
        mirrorWebView(drive, cookie)
    }
""",
    """            else -> return "na"
        }
        val committed = editor.commit()
        mirrorWebView(drive, cookie)
        return if (committed) "ok" else "fail"
    }
""",
    'writeWex 返回',
)

open(path, 'w', encoding='utf-8').write(s)
print('[56v3] CloudAccountStore 已写入')
PYEOF
grep -q "recordFileSync" "${PKG}/util/CloudAccountStore.kt" || die "[56v3] CloudAccountStore 同步记录缺失"
grep -q "fun isSynced" "${PKG}/util/CloudAccountStore.kt" || die "[56v3] CloudAccountStore 同步判定缺失"

# [56v3] CloudPanInjector 全量重写：注入返回真实结果并聚合记录。
# 保留 [56v2] 标记使 v2 守卫在重跑时跳过，[56v3] 守卫防重复重写。
if [ -f "${PKG}/util/CloudPanInjector.kt" ] && grep -q "\[56v3\]" "${PKG}/util/CloudPanInjector.kt"; then
  info "[56v3] CloudPanInjector.kt 已应用，跳过"
else
  mkdir -p "$(dirname "${PKG}/util/CloudPanInjector.kt")"
  cat > "${PKG}/util/CloudPanInjector.kt" <<'EOF56V3'
// [56v2] merge 框架网盘引擎反射注入（只做夸克）。
// [56v3] 注入返回真实结果（ok/pending/noengine/unsupported/fail），
// 聚合全部已加载 loader 后记录到 KV，页面按真实结果显示，不做假。
// 依据 FlyTV Host.injectPanToken 公开实现：引擎类
// com.github.catvod.spider.merge.b.w，单例在内部类 w$a 的静态字段
// （类型为 w 本身），注入方法为静态 a(w, String cookie)。
// 类不存在/形状不符/单例为空一律跳过打日志，绝不崩；日志只记长度。
// UC/百度 merge 通道无公开证据，不猜类名。
package com.github.avbox.osc.util

import dalvik.system.DexClassLoader
import java.lang.ref.WeakReference
import java.lang.reflect.Modifier
import java.util.WeakHashMap

object CloudPanInjector {

    private val loaders = mutableListOf<WeakReference<DexClassLoader>>()
    private val results = WeakHashMap<DexClassLoader, String>()

    /** jar load 后调用：登记 loader、注入并记录聚合结果。 */
    fun onJarLoaded(loader: DexClassLoader) {
        synchronized(loaders) {
            loaders.removeAll { it.get() == null }
            if (loaders.none { it.get() === loader }) {
                loaders.add(WeakReference(loader))
            }
        }
        val result = injectOne(loader)
        synchronized(loaders) { results[loader] = result }
        recordAggregate()
    }

    /** 登录/刷新/退出后调用：对全部已加载 loader 再注入并记录。 */
    fun reinjectAll() {
        val snapshot: List<DexClassLoader>
        synchronized(loaders) {
            loaders.removeAll { it.get() == null }
            snapshot = loaders.mapNotNull { it.get() }
        }
        for (loader in snapshot) {
            val result = injectOne(loader)
            synchronized(loaders) { results[loader] = result }
        }
        recordAggregate()
    }

    /** 聚合全部已加载 loader 的注入结果存 KV；未登录不记录。 */
    private fun recordAggregate() {
        if (CloudAccountStore.cookie(CloudAccountStore.DRIVE_QUARK).isBlank()) return
        val alive: List<String>
        synchronized(loaders) {
            loaders.removeAll { it.get() == null }
            alive = loaders.mapNotNull { ref ->
                val loader = ref.get() ?: return@mapNotNull null
                results[loader]
            }
        }
        val ok = alive.count { it == "ok" }
        val inject = when {
            alive.isEmpty() -> "pending"
            ok > 0 -> "ok"
            alive.any { it == "unsupported" } -> "unsupported"
            alive.any { it == "fail" } -> "fail"
            else -> "noengine"
        }
        CloudAccountStore.recordInjectSync(inject, ok, alive.size)
        AppLog.i(
            "echo-cloud pan inject aggregate state=" + inject +
                " ok=" + ok + " total=" + alive.size,
        )
    }

    private fun injectOne(loader: DexClassLoader): String {
        try {
            val cookie = CloudAccountStore.cookie(CloudAccountStore.DRIVE_QUARK)
            if (cookie.isBlank()) {
                // 退出后 cookie 已空：无证据空串能清引擎登录态，不猜传；
                // 页面退出后清 spider 缓存会丢弃旧 loader，新 loader 不再注入。
                AppLog.i("echo-cloud pan inject skipped len=0")
                return "nologin"
            }
            val wc = loader.loadClass("com.github.catvod.spider.merge.b.w")
            val inner = loader.loadClass("com.github.catvod.spider.merge.b.w\$a")
            val fields = inner.declaredFields.filter {
                it.type == wc && Modifier.isStatic(it.modifiers)
            }
            if (fields.size != 1) {
                AppLog.e("echo-cloud pan inject unsupported singletonFields=" + fields.size)
                return "unsupported"
            }
            val field = fields[0]
            field.isAccessible = true
            val inst = field.get(null)
            if (inst == null) {
                AppLog.e("echo-cloud pan inject unsupported singleton=null")
                return "unsupported"
            }
            val methods = wc.declaredMethods.filter {
                it.name == "a" &&
                    Modifier.isStatic(it.modifiers) &&
                    it.parameterCount == 2 &&
                    it.parameterTypes[0] == wc &&
                    it.parameterTypes[1] == String::class.java
            }
            if (methods.size != 1) {
                AppLog.e("echo-cloud pan inject unsupported methods=" + methods.size)
                return "unsupported"
            }
            val method = methods[0]
            method.isAccessible = true
            method.invoke(null, inst, cookie)
            AppLog.i("echo-cloud pan token injected len=" + cookie.length)
            return "ok"
        } catch (e: ClassNotFoundException) {
            AppLog.i("echo-cloud pan inject skipped no merge engine")
            return "noengine"
        } catch (e: Throwable) {
            AppLog.e(
                "echo-cloud pan inject failed " + e.javaClass.simpleName + ":" + e.message,
            )
            return "fail"
        }
    }
}
EOF56V3
  grep -q "\[56v3\]" "${PKG}/util/CloudPanInjector.kt" || die "[56v3] CloudPanInjector.kt 写入后标记缺失"
  grep -q "recordInjectSync" "${PKG}/util/CloudPanInjector.kt" || die "[56v3] CloudPanInjector 聚合记录缺失"
  info "[56v3] CloudPanInjector.kt 已写入"
fi

# [56v3] CloudAccountPage：同步状态行按真实结果三态显示。
python3 - "${PKG}/ui/page/CloudAccountPage.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v3]' in s:
    print('[56v3] CloudAccountPage 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v3] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    "import kotlinx.coroutines.withContext\n",
    "import kotlinx.coroutines.withContext\n"
    "import java.text.SimpleDateFormat // [56v3]\n"
    "import java.util.Date // [56v3]\n"
    "import java.util.Locale // [56v3]\n",
    'page import',
)

rep(
    "    var nickname by remember { mutableStateOf(CloudAccountStore.nickname(drive)) }\n",
    "    var nickname by remember { mutableStateOf(CloudAccountStore.nickname(drive)) }\n"
    "    var syncSummary by remember { // [56v3]\n"
    "        mutableStateOf(CloudAccountStore.syncSummary(drive))\n"
    "    }\n",
    'page syncSummary 状态',
)

rep(
    """    fun refreshState() {
        loggedIn = CloudAccountStore.isLoggedIn(drive)
        nickname = CloudAccountStore.nickname(drive)
    }
""",
    """    fun refreshState() {
        loggedIn = CloudAccountStore.isLoggedIn(drive)
        nickname = CloudAccountStore.nickname(drive)
        syncSummary = CloudAccountStore.syncSummary(drive) // [56v3]
    }
""",
    'page refreshState',
)

rep(
    """            PermissionHelper.requestStorage(activity) { _, _ ->
                scope.launch(Dispatchers.IO) { CloudAccountStore.distribute() }
            }
""",
    """            PermissionHelper.requestStorage(activity) { _, _ ->
                scope.launch {
                    withContext(Dispatchers.IO) { CloudAccountStore.distribute() }
                    refreshState() // [56v3]
                }
            }
""",
    'page 权限后刷新',
)

rep(
    """            // 同步说明（参照截图“影视源里的登录状态”分组 + 说明文字）
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                SettingsGroup(title = "影视源里的登录状态") {
                    SettingsCard(SettingsCardPosition.SINGLE) {
                        SettingsRow(
                            title = if (loggedIn) "已同步给订阅源" else "未登录",
                            subtitle = "登录后自动同步，播放时源里不再弹扫码",
                            valueText = if (loggedIn) "已登录" else "未登录",
                        )
                    }
                }
""",
    """            // 同步说明（参照截图“影视源里的登录状态”分组 + 说明文字）
            // [56v3] 按真实同步结果三态显示，未真同步绝不显示已同步
            val summary = syncSummary
            val synced = CloudAccountStore.isSynced(drive, summary)
            val syncTime = if (summary != null && summary.at > 0L) {
                SimpleDateFormat("HH:mm", Locale.US).format(Date(summary.at))
            } else {
                ""
            }
            val syncTitle = when {
                !loggedIn -> "未登录"
                synced -> "已同步给订阅源"
                else -> "已登录，尚未同步到源里"
            }
            val syncSubtitle = when {
                !loggedIn -> "登录后自动同步，播放时源里不再弹扫码"
                synced && drive == CloudAccountStore.DRIVE_QUARK ->
                    "已注入源引擎 " + (summary?.injectOk ?: 0) + "/" +
                        (summary?.injectTotal ?: 0) + " · " + syncTime
                synced -> "文件通道已写入 · " + syncTime
                summary == null -> "尚未执行同步，播放时源里可能还要扫码"
                summary.inject == "pending" -> "源尚未加载，播放时可能还要扫码"
                summary.inject == "noengine" ->
                    "当前源未识别到注入通道，播放时可能还要扫码"
                summary.inject == "unsupported" || summary.inject == "fail" ->
                    "注入未成功，播放时源里可能还要扫码"
                else -> "同步写入未完成，播放时源里可能还要扫码"
            }
            val syncValue = when {
                !loggedIn -> "未登录"
                synced -> "已同步"
                else -> "未同步"
            }
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                SettingsGroup(title = "影视源里的登录状态") {
                    SettingsCard(SettingsCardPosition.SINGLE) {
                        SettingsRow(
                            title = syncTitle,
                            subtitle = syncSubtitle,
                            valueText = syncValue,
                        )
                    }
                }
""",
    'page 同步状态行',
)

open(path, 'w', encoding='utf-8').write(s)
print('[56v3] CloudAccountPage 已写入')
PYEOF
grep -q "尚未同步到源里" "${PKG}/ui/page/CloudAccountPage.kt" || die "[56v3] CloudAccountPage 诚实状态文案缺失"
if grep -q 'title = if (loggedIn) "已同步给订阅源"' "${PKG}/ui/page/CloudAccountPage.kt"; then
  die "[56v3] CloudAccountPage 仍有无条件已同步文案"
fi

info "[56v3] 同步状态诚实显示完成"

# --- [56v4] 诊断版：状态行加真实诊断 + 修 loader 登记两缺陷 ---
# 依据（2026-12-06 装机实测第二轮 + 代码核查）：
# 玩偶站 ext 只有 Cloud-drive=TVBox/Cloud-drive.txt 一个指针、无 cookie
# 键，v1 写的 quark.txt 对玩偶站无关；Cloud-drive.txt 内部格式公开渠道
# 无写入方证据（只有 ext 指针），不猜写。摸鱼 jar 全 loader 无
# merge.b.w（noengine 实测），其账号类形状无公开证据，且 tvbox-silicon
# 形状匹配须 cookie+ticket 双字段、我们登录层未保存 ticket，不猜注入。
# 本版只加诊断：已登记 loader 数、merge 类数、玩偶类有无、server 实际
# 端口、文件通道各自结果，下一张截图即可定位账号类所在 jar 与包名。
# 顺带修：JarLoader.clear() 后注入器仍计数旧 loader；getSpider 缓存路径
# 不经 load() 可能漏登记（ensureRegistered 兜底）。

# [56v4] CloudPanInjector 全量重写：登记 key/jar 路径/端口 + DexFile 类名
# 扫描诊断（只数类名不加载不调用）。保留 [56v2][56v3] 标记防旧守卫重跑。
if [ -f "${PKG}/util/CloudPanInjector.kt" ] && grep -q "\[56v4\]" "${PKG}/util/CloudPanInjector.kt"; then
  info "[56v4] CloudPanInjector.kt 已应用，跳过"
else
  mkdir -p "$(dirname "${PKG}/util/CloudPanInjector.kt")"
  cat > "${PKG}/util/CloudPanInjector.kt" <<'EOF56V4'
// [56v2] merge 框架网盘引擎反射注入（只做夸克）。
// [56v3] 注入返回真实结果，聚合记录到 KV，页面按真实结果显示。
// [56v4] 诊断：登记 jar key/路径/server 端口，DexFile 扫描类名计数
// （merge 包类数、玩偶类有无），状态行如实展示；clear 后清登记，
// getSpider 缓存路径 ensureRegistered 兜底。扫描只读类名不加载不调用。
// UC/百度 merge 通道无公开证据，不猜类名。
package com.github.avbox.osc.util

import dalvik.system.DexClassLoader
import dalvik.system.DexFile
import java.io.File
import java.lang.ref.WeakReference
import java.lang.reflect.Modifier
import java.util.WeakHashMap

object CloudPanInjector {

    private data class Diag(
        val key: String,
        val classCount: Int,
        val mergeCount: Int,
        val hasWogg: Boolean,
    )

    private val loaders = mutableListOf<WeakReference<DexClassLoader>>()
    private val results = WeakHashMap<DexClassLoader, String>()
    private val diags = WeakHashMap<DexClassLoader, Diag>()

    @Volatile
    private var serverPort: Int = 0

    /** jar load 后调用：登记 loader 与诊断信息、注入并记录聚合结果。 */
    fun onJarLoaded(loader: DexClassLoader, key: String, jarPath: String, port: Int) {
        if (port > 0) serverPort = port
        synchronized(loaders) {
            loaders.removeAll { it.get() == null }
            if (loaders.none { it.get() === loader }) {
                loaders.add(WeakReference(loader))
            }
            diags[loader] = scanDiag(key, jarPath)
        }
        val result = injectOne(loader)
        synchronized(loaders) { results[loader] = result }
        recordAggregate()
    }

    /** getSpider 缓存路径兜底：未登记的 loader 补登记并注入。 */
    fun ensureRegistered(loader: DexClassLoader?, port: Int) {
        if (loader == null) return
        if (port > 0) serverPort = port
        val known = synchronized(loaders) {
            loaders.removeAll { it.get() == null }
            loaders.any { it.get() === loader }
        }
        if (known) return
        synchronized(loaders) {
            loaders.add(WeakReference(loader))
            diags[loader] = Diag("?", -1, -1, false)
        }
        val result = injectOne(loader)
        synchronized(loaders) { results[loader] = result }
        recordAggregate()
    }

    /** JarLoader.clear() 后调用：旧 loader 全部失效，不再计数。 */
    fun onLoadersCleared() {
        synchronized(loaders) {
            loaders.clear()
            results.clear()
            diags.clear()
        }
        recordAggregate()
    }

    /** 登录/刷新/退出后调用：对全部已加载 loader 再注入并记录。 */
    fun reinjectAll() {
        val snapshot: List<DexClassLoader>
        synchronized(loaders) {
            loaders.removeAll { it.get() == null }
            snapshot = loaders.mapNotNull { it.get() }
        }
        for (loader in snapshot) {
            val result = injectOne(loader)
            synchronized(loaders) { results[loader] = result }
        }
        recordAggregate()
    }

    /** DexFile 只读扫描类名：总数、merge 包类数、玩偶类有无。失败记 -1。 */
    private fun scanDiag(key: String, jarPath: String): Diag {
        return try {
            val dex = DexFile(File(jarPath))
            var total = 0
            var merge = 0
            var wogg = false
            val entries = dex.entries()
            while (entries.hasMoreElements()) {
                val name = entries.nextElement().replace('/', '.')
                total++
                if (name.startsWith("com.github.catvod.spider.merge.")) merge++
                val simple = name.substringAfterLast('.')
                if (simple.contains("wogg", ignoreCase = true)) wogg = true
            }
            dex.close()
            Diag(key, total, merge, wogg)
        } catch (e: Throwable) {
            AppLog.e("echo-cloud diag scan failed key=" + key + " " + e.javaClass.simpleName)
            Diag(key, -1, -1, false)
        }
    }

    /** 聚合全部已加载 loader 的注入结果与诊断存 KV；未登录不记录。 */
    private fun recordAggregate() {
        if (CloudAccountStore.cookie(CloudAccountStore.DRIVE_QUARK).isBlank()) return
        val aliveResults: List<String>
        val aliveDiags: List<Diag>
        synchronized(loaders) {
            loaders.removeAll { it.get() == null }
            val alive = loaders.mapNotNull { it.get() }
            aliveResults = alive.mapNotNull { results[it] }
            aliveDiags = alive.mapNotNull { diags[it] }
        }
        val ok = aliveResults.count { it == "ok" }
        val inject = when {
            aliveResults.isEmpty() -> "pending"
            ok > 0 -> "ok"
            aliveResults.any { it == "unsupported" } -> "unsupported"
            aliveResults.any { it == "fail" } -> "fail"
            else -> "noengine"
        }
        val mergeTotal = aliveDiags.sumOf { if (it.mergeCount > 0) it.mergeCount else 0 }
        val diagText = "loader " + aliveResults.size + "个 · merge类 " + mergeTotal +
            " · 玩偶类 " + (if (aliveDiags.any { it.hasWogg }) "有" else "无") +
            " · 端口 " + serverPort
        CloudAccountStore.recordInjectSync(inject, ok, aliveResults.size, diagText)
        AppLog.i(
            "echo-cloud pan inject aggregate state=" + inject +
                " ok=" + ok + " total=" + aliveResults.size + " diag=" + diagText,
        )
    }

    private fun injectOne(loader: DexClassLoader): String {
        try {
            val cookie = CloudAccountStore.cookie(CloudAccountStore.DRIVE_QUARK)
            if (cookie.isBlank()) {
                AppLog.i("echo-cloud pan inject skipped len=0")
                return "nologin"
            }
            val wc = loader.loadClass("com.github.catvod.spider.merge.b.w")
            val inner = loader.loadClass("com.github.catvod.spider.merge.b.w\$a")
            val fields = inner.declaredFields.filter {
                it.type == wc && Modifier.isStatic(it.modifiers)
            }
            if (fields.size != 1) {
                AppLog.e("echo-cloud pan inject unsupported singletonFields=" + fields.size)
                return "unsupported"
            }
            val field = fields[0]
            field.isAccessible = true
            val inst = field.get(null)
            if (inst == null) {
                AppLog.e("echo-cloud pan inject unsupported singleton=null")
                return "unsupported"
            }
            val methods = wc.declaredMethods.filter {
                it.name == "a" &&
                    Modifier.isStatic(it.modifiers) &&
                    it.parameterCount == 2 &&
                    it.parameterTypes[0] == wc &&
                    it.parameterTypes[1] == String::class.java
            }
            if (methods.size != 1) {
                AppLog.e("echo-cloud pan inject unsupported methods=" + methods.size)
                return "unsupported"
            }
            val method = methods[0]
            method.isAccessible = true
            method.invoke(null, inst, cookie)
            AppLog.i("echo-cloud pan token injected len=" + cookie.length)
            return "ok"
        } catch (e: ClassNotFoundException) {
            AppLog.i("echo-cloud pan inject skipped no merge engine")
            return "noengine"
        } catch (e: Throwable) {
            AppLog.e(
                "echo-cloud pan inject failed " + e.javaClass.simpleName + ":" + e.message,
            )
            return "fail"
        }
    }
}
EOF56V4
  grep -q "\[56v4\]" "${PKG}/util/CloudPanInjector.kt" || die "[56v4] CloudPanInjector.kt 写入后标记缺失"
  grep -q "ensureRegistered" "${PKG}/util/CloudPanInjector.kt" || die "[56v4] CloudPanInjector 兜底登记缺失"
  info "[56v4] CloudPanInjector.kt 已写入"
fi

# [56v4] JarLoader：load 调用点传 key/路径/端口；clear 清登记；
# getSpider 缓存路径 ensureRegistered 兜底。
python3 - "$JAR_LOADER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v4]' in s:
    print('[56v4] JarLoader 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v4] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    "            CloudPanInjector.onJarLoaded(loader) // [56v2]\n",
    "            CloudPanInjector.onJarLoaded(loader, key, file.absolutePath, getServerPort()) // [56v2][56v4]\n",
    'load 调用点',
)
rep(
    "        loaders.clear()\n",
    "        loaders.clear()\n        CloudPanInjector.onLoadersCleared() // [56v4]\n",
    'clear 清登记',
)
rep(
    "        injectProxyPort(loaders[jaKey])\n",
    "        injectProxyPort(loaders[jaKey])\n"
    "        CloudPanInjector.ensureRegistered(loaders[jaKey], getServerPort()) // [56v4]\n",
    'getSpider 兜底登记',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v4] JarLoader 已写入')
PYEOF
grep -q "onLoadersCleared" "$JAR_LOADER" || die "[56v4] JarLoader clear 登记清理缺失"
grep -q "ensureRegistered" "$JAR_LOADER" || die "[56v4] JarLoader 兜底登记缺失"

# [56v4] CloudAccountStore：SyncSummary 加 diag 字段，记录/读取/保留。
python3 - "${PKG}/util/CloudAccountStore.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v4]' in s:
    print('[56v4] CloudAccountStore 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v4] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    """        val injectOk: Int,
        val injectTotal: Int,
    )
""",
    """        val injectOk: Int,
        val injectTotal: Int,
        val diag: String = "", // [56v4] loader/merge类/玩偶类/端口诊断
    )
""",
    'SyncSummary diag 字段',
)
rep(
    """                injectOk = o.optInt("injectOk", 0),
                injectTotal = o.optInt("injectTotal", 0),
            )
""",
    """                injectOk = o.optInt("injectOk", 0),
                injectTotal = o.optInt("injectTotal", 0),
                diag = o.optString("diag", ""), // [56v4]
            )
""",
    'syncSummary 读 diag',
)
rep(
    """        o.put("injectOk", summary.injectOk)
        o.put("injectTotal", summary.injectTotal)
""",
    """        o.put("injectOk", summary.injectOk)
        o.put("injectTotal", summary.injectTotal)
        o.put("diag", summary.diag) // [56v4]
""",
    'writeSyncStatus 写 diag',
)
rep(
    """                inject = old?.inject ?: "",
                injectOk = old?.injectOk ?: 0,
                injectTotal = old?.injectTotal ?: 0,
            ),
""",
    """                inject = old?.inject ?: "",
                injectOk = old?.injectOk ?: 0,
                injectTotal = old?.injectTotal ?: 0,
                diag = old?.diag ?: "", // [56v4]
            ),
""",
    'recordFileSync 保留 diag',
)
rep(
    """    internal fun recordInjectSync(inject: String, injectOk: Int, injectTotal: Int) {
""",
    """    internal fun recordInjectSync(
        inject: String,
        injectOk: Int,
        injectTotal: Int,
        diag: String = "", // [56v4]
    ) {
""",
    'recordInjectSync 签名',
)
rep(
    """                inject = inject,
                injectOk = injectOk,
                injectTotal = injectTotal,
            ),
""",
    """                inject = inject,
                injectOk = injectOk,
                injectTotal = injectTotal,
                diag = diag, // [56v4]
            ),
""",
    'recordInjectSync 写 diag',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v4] CloudAccountStore 已写入')
PYEOF
grep -q "val diag" "${PKG}/util/CloudAccountStore.kt" || die "[56v4] CloudAccountStore diag 字段缺失"

# [56v4] CloudAccountPage：未同步副标题追加诊断与文件通道真实结果。
python3 - "${PKG}/ui/page/CloudAccountPage.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v4]' in s:
    print('[56v4] CloudAccountPage 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v4] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    """            val syncValue = when {
""",
    """            // [56v4] 诊断行：loader/merge类/玩偶类/端口 + 文件通道结果
            val diagText = if (summary == null) {
                ""
            } else {
                val fileText = "文件 摸鱼" + summary.moyu + "/潇洒" + summary.pizazz +
                    "/王二小" + summary.wex
                if (summary.diag.isBlank()) fileText else summary.diag + " · " + fileText
            }
            val syncSubtitleFull = if (!loggedIn || synced || diagText.isBlank()) {
                syncSubtitle
            } else {
                syncSubtitle + "\\n" + diagText
            }
            val syncValue = when {
""",
    'page 诊断行',
)
rep(
    "                            subtitle = syncSubtitle,\n",
    "                            subtitle = syncSubtitleFull, // [56v4]\n",
    'page 副标题接诊断',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v4] CloudAccountPage 已写入')
PYEOF
grep -q "syncSubtitleFull" "${PKG}/ui/page/CloudAccountPage.kt" || die "[56v4] CloudAccountPage 诊断行缺失"

info "[56v4] 诊断版完成"
# --- [56v5] 共享文件结构诊断（只读结构，绝不显示/记录 cookie 值） ---
# 候选位置：外部存储 TVBox/Cloud-drive.txt、tvfan/Cloud-drive.txt、
# TVBox/quark.txt、TVBox/uc.txt，及 files/Pizazz、files/lzxw 相关文件。
# 每文件只报存在/大小/修改时间/类型；JSON 只列顶层键名与各值长度；
# 纯文本只报总长度与 __pus/__puus/BDUSS 有无。日志同样只记结构。

# [56v5] CloudAccountStore：sharedFileDiag 结构诊断（不读出任何值片段）。
python3 - "${PKG}/util/CloudAccountStore.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v5]' in s:
    print('[56v5] CloudAccountStore 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v5] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    "    private fun hasCookieValue(cookie: String, name: String): Boolean {\n",
    """    // [56v5] 共享文件结构诊断：只报存在/大小/时间/类型/键名/长度，
    // 绝不返回或记录任何 cookie 值片段。须在 IO 线程调用。
    fun sharedFileDiag(): String {
        val root = FileUtils.rootPath()
        val context = AppContextHolder.context()
        val candidates = mutableListOf<Pair<String, File>>()
        candidates += "TVBox/Cloud-drive.txt" to File(root, "TVBox/Cloud-drive.txt")
        candidates += "tvfan/Cloud-drive.txt" to File(root, "tvfan/Cloud-drive.txt")
        candidates += "TVBox/quark.txt" to File(root, "TVBox/quark.txt")
        candidates += "TVBox/uc.txt" to File(root, "TVBox/uc.txt")
        if (context != null) {
            val names = listOf(
                "config.json", "quark_cookie.txt", "quark_cookie",
                "uc_cookie.txt", "uc_cookie",
                "baidu_cookie.txt", "baidu_cookie", "baidu.txt",
            )
            for (dirName in listOf("Pizazz", "lzxw")) {
                for (name in names) {
                    candidates += ("files/" + dirName + "/" + name) to
                        File(context.filesDir, "files/" + dirName + "/" + name)
                }
            }
        }
        val lines = mutableListOf<String>()
        val existing = mutableListOf<Pair<String, File>>()
        for ((label, file) in candidates) {
            lines += diagOneFile(label, file)
            if (file.isFile) existing += label to file
        }
        val recent = existing.sortedByDescending { it.second.lastModified() }.take(3)
        if (recent.isNotEmpty()) {
            lines += "最近修改：" + recent.joinToString("、") {
                it.first + " " + diagTime(it.second.lastModified())
            }
        }
        val text = lines.joinToString("\\n")
        AppLog.i("echo-cloud shared diag\\n" + text)
        return text
    }

    private fun diagTime(ms: Long): String =
        SimpleDateFormat("MM-dd HH:mm", Locale.US).format(Date(ms))

    private fun diagValueLen(value: Any?): Int = when (value) {
        null -> 0
        is String -> value.length
        else -> value.toString().length
    }

    private fun diagOneFile(label: String, file: File): String {
        if (!file.isFile) return label + "：不存在"
        val size = file.length()
        val head = label + "：" + size + "B · " + diagTime(file.lastModified())
        if (size == 0L) return head + " · 空"
        if (size > 1048576L) return head + " · 过大不读"
        val text = runCatching { file.readText(Charsets.UTF_8) }.getOrNull()
            ?: return head + " · 读取失败"
        val trimmed = text.trim()
        if (trimmed.startsWith("{")) {
            val obj = runCatching { JSONObject(trimmed) }.getOrNull()
            if (obj != null) {
                val keys = mutableListOf<String>()
                val iter = obj.keys()
                while (iter.hasNext()) {
                    val k = iter.next()
                    keys += k + "(" + diagValueLen(obj.opt(k)) + ")"
                }
                return head + " · JSON 键 " + keys.joinToString(",")
            }
        }
        if (trimmed.startsWith("[")) {
            return head + " · JSON数组 长" + trimmed.length
        }
        val flags = listOf("__pus", "__puus", "BDUSS").joinToString(" ") { kw ->
            kw + if (text.contains(kw)) "有" else "无"
        }
        return head + " · 纯文本长" + text.length + " · " + flags
    }

    private fun hasCookieValue(cookie: String, name: String): Boolean {
""",
    'store sharedFileDiag',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v5] CloudAccountStore 已写入')
PYEOF
grep -q "fun sharedFileDiag" "${PKG}/util/CloudAccountStore.kt" || die "[56v5] CloudAccountStore 结构诊断缺失"

# [56v5] CloudAccountPage：状态区下加共享文件诊断段（颜色走 colorScheme）。
python3 - "${PKG}/ui/page/CloudAccountPage.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v5]' in s:
    print('[56v5] CloudAccountPage 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v5] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    "    var syncSummary by remember { // [56v3]\n"
    "        mutableStateOf(CloudAccountStore.syncSummary(drive))\n"
    "    }\n",
    "    var syncSummary by remember { // [56v3]\n"
    "        mutableStateOf(CloudAccountStore.syncSummary(drive))\n"
    "    }\n"
    "    var sharedDiag by remember { mutableStateOf(\"\") } // [56v5]\n",
    'page sharedDiag 状态',
)

rep(
    "        syncSummary = CloudAccountStore.syncSummary(drive) // [56v3]\n",
    "        syncSummary = CloudAccountStore.syncSummary(drive) // [56v3]\n"
    "        scope.launch { // [56v5] 共享文件结构诊断（只读结构）\n"
    "            sharedDiag = withContext(Dispatchers.IO) {\n"
    "                CloudAccountStore.sharedFileDiag()\n"
    "            }\n"
    "        }\n",
    'page refreshState 诊断',
)

rep(
    "            // 手动 Cookie + 退出登录（参照截图底部组）\n",
    """            // [56v5] 共享文件诊断：只显示结构，不显示 Cookie 内容
            SettingsGroup(title = "共享文件诊断") {
                SettingsCard(SettingsCardPosition.SINGLE) {
                    Column(
                        modifier = Modifier.padding(horizontal = 16.dp, vertical = 12.dp),
                    ) {
                        Text(
                            text = "先在源里扫码登录一次，再回来截图这一段。" +
                                "只显示文件结构，不显示 Cookie 内容。",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                        Spacer(Modifier.height(8.dp))
                        Text(
                            text = sharedDiag.ifBlank { "读取中…" },
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurface,
                        )
                    }
                }
            }

            // 手动 Cookie + 退出登录（参照截图底部组）
""",
    'page 诊断段',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v5] CloudAccountPage 已写入')
PYEOF
grep -q "共享文件诊断" "${PKG}/ui/page/CloudAccountPage.kt" || die "[56v5] CloudAccountPage 诊断段缺失"
grep -q "sharedFileDiag" "${PKG}/ui/page/CloudAccountPage.kt" || die "[56v5] CloudAccountPage 诊断调用缺失"

info "[56v5] 共享文件结构诊断完成"
# --- [56v6] 广域扫描诊断（只报文件名/大小/时间/结构，绝不报值） ---
# 实测：源内扫码成功、玩偶夸克能播，但 TVBox/Cloud-drive.txt 与
# tvfan/Cloud-drive.txt 都不存在，登录态存别处。诊断段追加：
# files/cache 递归（限深 3、限 3000 条目）最近修改 15 个（非我方
# 优先，我方 distribute 文件标注 [我方]）、shared_prefs 清单与键名
# （只报键名不报值）、外部 TVBox/tvfan 目录清单、疑似文件结构报告。

# [56v6] CloudAccountStore：wideSharedDiag 广域扫描并接进 sharedFileDiag。
python3 - "${PKG}/util/CloudAccountStore.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v6]' in s:
    print('[56v6] CloudAccountStore 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v6] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    "        val text = lines.joinToString(\"\\n\")\n",
    "        lines += wideSharedDiag() // [56v6] 广域扫描\n"
    "        val text = lines.joinToString(\"\\n\")\n",
    'store sharedFileDiag 接广域扫描',
)

rep(
    "    private fun hasCookieValue(cookie: String, name: String): Boolean {\n",
    """    // [56v6] 广域扫描：源内扫码成功但 Cloud-drive.txt 不存在，登录态
    // 存别处。列 files/cache 最近修改、shared_prefs、外部 TVBox/tvfan
    // 目录与疑似文件结构；只报文件名/大小/时间/键名/长度，绝不报值。
    private fun diagOwnPaths(): Set<String> {
        val paths = mutableSetOf<String>()
        fun add(file: File) {
            runCatching { paths += file.canonicalPath }
        }
        val root = FileUtils.rootPath()
        val singleNames = listOf(
            "quark.txt", "uc.txt",
            "quark_cookie.txt", "quark_cookie",
            "uc_cookie.txt", "uc_cookie",
            "baidu_cookie.txt", "baidu_cookie", "baidu.txt", "baidu",
        )
        for (name in singleNames) add(File(root, "TVBox/" + name))
        val context = AppContextHolder.context()
        if (context != null) {
            for (dirName in listOf("Pizazz", "lzxw")) {
                for (name in singleNames) {
                    add(File(context.filesDir, "files/" + dirName + "/" + name))
                }
            }
            add(File(context.filesDir, "files/Pizazz/config.json"))
            val prefsDir = context.filesDir.parentFile?.let { File(it, "shared_prefs") }
            if (prefsDir != null) add(File(prefsDir, "NewWexFnw_preferences.xml"))
        }
        return paths
    }

    private fun diagIsOwn(file: File, own: Set<String>): Boolean =
        runCatching { file.canonicalPath in own }.getOrDefault(false)

    private fun diagEntry(label: String, file: File, own: Set<String>): String =
        label + "：" + file.length() + "B · " + diagTime(file.lastModified()) +
            if (diagIsOwn(file, own)) " · [我方]" else ""

    private fun diagCollect(
        dir: File,
        labelPrefix: String,
        maxDepth: Int,
        out: MutableList<Pair<String, File>>,
        counter: IntArray,
    ) {
        if (!dir.isDirectory) return
        val children = runCatching { dir.listFiles() }.getOrNull() ?: return
        for (child in children) {
            if (counter[0] >= 3000) return
            counter[0]++
            val label = labelPrefix + "/" + child.name
            if (child.isDirectory) {
                if (maxDepth > 1) diagCollect(child, label, maxDepth - 1, out, counter)
            } else if (child.isFile) {
                out += label to child
            }
        }
    }

    private fun diagSuspect(name: String): Boolean {
        val lower = name.lowercase(Locale.US)
        return listOf(
            "cloud", "drive", "quark", "uc", "baidu", "token", "cookie", "config",
        ).any { lower.contains(it) }
    }

    private fun diagPrefsKeys(file: File): String {
        val size = file.length()
        if (size == 0L || size > 1048576L) return ""
        val text = runCatching { file.readText(Charsets.UTF_8) }.getOrNull() ?: return ""
        val quote = '"'
        val keys = mutableListOf<String>()
        var idx = text.indexOf("name=")
        while (idx >= 0 && keys.size < 40) {
            val start = idx + 5
            if (start < text.length && text[start] == quote) {
                val end = text.indexOf(quote, start + 1)
                if (end > start) {
                    val key = text.substring(start + 1, end)
                    if (key !in keys) keys += key
                }
            }
            idx = text.indexOf("name=", idx + 5)
        }
        if (keys.isEmpty()) return ""
        return " · 键 " + keys.joinToString(",")
    }

    private fun wideSharedDiag(): String {
        val lines = mutableListOf<String>()
        lines += "——广域扫描——"
        val own = diagOwnPaths()
        val context = AppContextHolder.context()
        val scanned = mutableListOf<Pair<String, File>>()
        val counter = intArrayOf(0)
        if (context != null) {
            diagCollect(context.filesDir, "filesDir", 3, scanned, counter)
            diagCollect(context.cacheDir, "cacheDir", 3, scanned, counter)
        }
        val recent = scanned.sortedWith(
            compareBy<Pair<String, File>> { if (diagIsOwn(it.second, own)) 1 else 0 }
                .thenByDescending { it.second.lastModified() },
        ).take(15)
        var head = "[files/cache 最近修改·非我方优先] 扫描" + scanned.size + "个文件"
        if (counter[0] >= 3000) head += "（条目过多已截断）"
        lines += head
        if (recent.isEmpty()) lines += "无"
        for ((label, file) in recent) lines += diagEntry(label, file, own)

        lines += "[shared_prefs]"
        val prefsDir = context?.filesDir?.parentFile?.let { File(it, "shared_prefs") }
        val prefsFiles = if (prefsDir != null && prefsDir.isDirectory) {
            (runCatching { prefsDir.listFiles() }.getOrNull() ?: emptyArray())
                .filter { it.isFile }
                .sortedByDescending { it.lastModified() }
        } else {
            emptyList()
        }
        if (prefsFiles.isEmpty()) lines += "无"
        for (file in prefsFiles.take(30)) {
            lines += diagEntry("shared_prefs/" + file.name, file, own) + diagPrefsKeys(file)
        }
        if (prefsFiles.size > 30) lines += "…共" + prefsFiles.size + "个，仅列最近30个"

        val root = FileUtils.rootPath()
        val external = mutableListOf<Pair<String, File>>()
        for (dirName in listOf("TVBox", "tvfan")) {
            lines += "[外部 " + dirName + "/]"
            val dir = File(root, dirName)
            if (!dir.isDirectory) {
                lines += "不存在"
                continue
            }
            val children = (runCatching { dir.listFiles() }.getOrNull() ?: emptyArray())
                .sortedByDescending { it.lastModified() }
            if (children.isEmpty()) lines += "空"
            for (child in children.take(60)) {
                if (child.isDirectory) {
                    lines += dirName + "/" + child.name + "/ 目录 · " +
                        diagTime(child.lastModified())
                } else if (child.isFile) {
                    val label = dirName + "/" + child.name
                    external += label to child
                    lines += diagEntry(label, child, own)
                }
            }
            if (children.size > 60) lines += "…共" + children.size + "项，仅列最近60项"
        }

        lines += "[疑似文件结构]"
        val suspects = (scanned + external)
            .filter { diagSuspect(it.second.name) && !diagIsOwn(it.second, own) }
            .distinctBy {
                runCatching { it.second.canonicalPath }.getOrDefault(it.first)
            }
            .sortedByDescending { it.second.lastModified() }
            .take(15)
        if (suspects.isEmpty()) lines += "无"
        for ((label, file) in suspects) lines += diagOneFile(label, file)
        return lines.joinToString("\\n")
    }

    private fun hasCookieValue(cookie: String, name: String): Boolean {
""",
    'store wideSharedDiag',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v6] CloudAccountStore 已写入')
PYEOF
grep -q "fun wideSharedDiag" "${PKG}/util/CloudAccountStore.kt" || die "[56v6] CloudAccountStore 广域扫描缺失"
grep -q "广域扫描" "${PKG}/util/CloudAccountStore.kt" || die "[56v6] CloudAccountStore 广域扫描标题缺失"

# [56v6] CloudAccountPage：诊断段提示文案更新（源里已登录后截图）。
python3 - "${PKG}/ui/page/CloudAccountPage.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v6]' in s:
    print('[56v6] CloudAccountPage 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v6] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    "                            text = \"先在源里扫码登录一次，再回来截图这一段。\" +\n"
    "                                \"只显示文件结构，不显示 Cookie 内容。\",\n",
    "                            text = \"源里登录后回来截图这一段。\" + // [56v6]\n"
    "                                \"只显示文件名/大小/时间/结构，不显示 Cookie 内容。\",\n",
    'page 诊断提示文案',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v6] CloudAccountPage 已写入')
PYEOF
grep -q "源里登录后回来截图这一段" "${PKG}/ui/page/CloudAccountPage.kt" || die "[56v6] CloudAccountPage 诊断提示缺失"

info "[56v6] 广域扫描诊断完成"

# --- [56v7] 摸鱼共享文件 filesDir/moyu/quark 写入（备份/还原）+ 诊断 ---
# 实测：源内扫码成功后 moyu/quark 同刻修改，首要嫌疑共享文件。
# 写前备份原文件（仅 App 私有目录，日志只记长度），退出登录还原，
# 页面按钮可手动还原。文案分级不做假：注入成功才称已同步；
# moyu/quark 写入成功只称已写入源共享文件、播放验证为准。

# [56v7] CloudAccountStore：moyuShared 通道 + 状态记录 + moyu 诊断。
python3 - "${PKG}/util/CloudAccountStore.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v7]' in s:
    print('[56v7] CloudAccountStore 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v7] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    "        val diag: String = \"\", // [56v4] loader/merge类/玩偶类/端口诊断\n    )\n",
    "        val diag: String = \"\", // [56v4] loader/merge类/玩偶类/端口诊断\n"
    "        val moyuShared: String = \"\", // [56v7] moyu/quark 写入 ok/fail/na\n    )\n",
    'SyncSummary moyuShared 字段',
)
rep(
    '                diag = o.optString("diag", ""), // [56v4]\n',
    '                diag = o.optString("diag", ""), // [56v4]\n'
    '                moyuShared = o.optString("moyuShared", ""), // [56v7]\n',
    'syncSummary 解析 moyuShared',
)
rep(
    '        o.put("diag", summary.diag) // [56v4]\n',
    '        o.put("diag", summary.diag) // [56v4]\n'
    '        o.put("moyuShared", summary.moyuShared) // [56v7]\n',
    'writeSyncStatus moyuShared',
)
rep(
    """    internal fun recordFileSync(drive: String, moyu: String, pizazz: String, wex: String) {
        val old = syncSummary(drive)
        writeSyncStatus(
            drive,
            SyncSummary(
                at = System.currentTimeMillis(),
                moyu = moyu,
                pizazz = pizazz,
                wex = wex,
                inject = old?.inject ?: "",
                injectOk = old?.injectOk ?: 0,
                injectTotal = old?.injectTotal ?: 0,
                diag = old?.diag ?: "", // [56v4]
            ),
        )
    }
""",
    """    internal fun recordFileSync(
        drive: String,
        moyu: String,
        pizazz: String,
        wex: String,
        moyuShared: String, // [56v7]
    ) {
        val old = syncSummary(drive)
        writeSyncStatus(
            drive,
            SyncSummary(
                at = System.currentTimeMillis(),
                moyu = moyu,
                pizazz = pizazz,
                wex = wex,
                inject = old?.inject ?: "",
                injectOk = old?.injectOk ?: 0,
                injectTotal = old?.injectTotal ?: 0,
                diag = old?.diag ?: "", // [56v4]
                moyuShared = moyuShared,
            ),
        )
    }
""",
    'recordFileSync moyuShared',
)
rep(
    """                inject = inject,
                injectOk = injectOk,
                injectTotal = injectTotal,
                diag = diag, // [56v4]
            ),
""",
    """                inject = inject,
                injectOk = injectOk,
                injectTotal = injectTotal,
                diag = diag, // [56v4]
                moyuShared = old?.moyuShared ?: "", // [56v7]
            ),
""",
    'recordInjectSync 保留 moyuShared',
)
rep(
    """            DRIVE_QUARK -> summary.inject == "ok" && summary.injectOk > 0
            DRIVE_UC -> summary.moyu == "ok" && summary.pizazz == "ok"
            else -> summary.pizazz == "ok" && summary.wex == "ok"
        }
    }
""",
    """            DRIVE_QUARK -> summary.inject == "ok" && summary.injectOk > 0
            DRIVE_UC -> summary.moyu == "ok" && summary.pizazz == "ok"
            else -> summary.pizazz == "ok" && summary.wex == "ok"
        }
    }

    // [56v7] moyu/quark 已写入（不等于源认，页面文案须如实分级）：
    // 夸克同步达标 = 注入成功（isSynced）或共享文件写入成功（本函数）。
    fun moyuSharedWritten(drive: String, summary: SyncSummary?): Boolean {
        if (drive != DRIVE_QUARK || !isLoggedIn(drive) || summary == null) return false
        val updatedAt = KV.get(updatedKey(drive), 0L)
        if (updatedAt > 0L && summary.at < updatedAt) return false
        return summary.moyuShared == "ok"
    }
""",
    'moyuSharedWritten 判定',
)
rep(
    """            recordFileSync(drive, moyu, pizazz, wex) // [56v3]
""",
    """            // [56v7] 摸鱼共享文件 filesDir/moyu/quark（仅夸克、仅已登录）
            val moyuShared = if (drive == DRIVE_QUARK) {
                runCatching { writeMoyuShared(c) }
                    .onFailure {
                        AppLog.e("echo-cloud moyuShared failed " + it.message)
                    }
                    .getOrDefault("fail")
            } else {
                "na"
            }
            recordFileSync(drive, moyu, pizazz, wex, moyuShared) // [56v3][56v7]
""",
    'distribute moyuShared',
)
rep(
    '        AppLog.i("echo-cloud logout drive=" + drive)\n',
    """        // [56v7] 退出夸克还原源内登录文件（有备份还原、无备份删我方写入）
        if (drive == DRIVE_QUARK) {
            runCatching { restoreMoyuShared() }
                .onFailure { AppLog.e("echo-cloud moyuShared restore failed " + it.message) }
        }
        AppLog.i("echo-cloud logout drive=" + drive)
""",
    'logout 还原 moyuShared',
)
rep(
    "    private fun hasCookieValue(cookie: String, name: String): Boolean {\n",
    """    // [56v7] 摸鱼共享文件：filesDir/moyu/quark。实测源内扫码成功后
    // 该文件同刻修改（976B 纯文本、无 cookie 关键词，疑似编码/加密），
    // 为首要嫌疑共享文件。写前备份原文件到 App 私有 cloud_backup/
    // （仅本地，日志只记长度）；只备份第一次，防我方写入覆盖备份。
    private fun moyuSharedFile(context: Context): File =
        File(File(context.filesDir, "moyu"), "quark")

    private fun moyuBackupDir(context: Context): File =
        File(context.filesDir, "cloud_backup")

    private fun writeMoyuShared(cookie: String): String {
        val context = AppContextHolder.context() ?: return "fail"
        val target = moyuSharedFile(context)
        val backupDir = moyuBackupDir(context)
        val stateFile = File(backupDir, "moyu_quark.state")
        if (!stateFile.isFile) {
            if (!backupDir.exists()) backupDir.mkdirs()
            if (target.isFile) {
                val bytes = target.readBytes()
                File(backupDir, "moyu_quark.bak").writeBytes(bytes)
                stateFile.writeText("existed", Charsets.UTF_8)
                AppLog.i("echo-cloud moyuShared backup len=" + bytes.size)
            } else {
                stateFile.writeText("absent", Charsets.UTF_8)
                AppLog.i("echo-cloud moyuShared backup absent")
            }
        }
        target.parentFile?.mkdirs()
        target.writeText(cookie, Charsets.UTF_8)
        AppLog.i("echo-cloud moyuShared written len=" + cookie.length)
        return "ok"
    }

    /** 还原源内登录文件：有备份写回原文件，无备份删我方写入文件。 */
    fun restoreMoyuShared(): Boolean {
        val context = AppContextHolder.context() ?: return false
        val target = moyuSharedFile(context)
        val backupDir = moyuBackupDir(context)
        val stateFile = File(backupDir, "moyu_quark.state")
        val bakFile = File(backupDir, "moyu_quark.bak")
        if (!stateFile.isFile) {
            AppLog.i("echo-cloud moyuShared restore skipped no-backup")
            return false
        }
        val state = runCatching { stateFile.readText(Charsets.UTF_8).trim() }
            .getOrDefault("")
        if (state == "existed" && bakFile.isFile) {
            val bytes = bakFile.readBytes()
            target.parentFile?.mkdirs()
            target.writeBytes(bytes)
            AppLog.i("echo-cloud moyuShared restored len=" + bytes.size)
        } else {
            target.delete()
            AppLog.i("echo-cloud moyuShared restored absent")
        }
        bakFile.delete()
        stateFile.delete()
        return true
    }

    // [56v7] moyu 目录全清单 + moyu/quark 字符集结构（绝不显示内容）。
    private fun moyuDiag(): String {
        val context = AppContextHolder.context() ?: return "[moyu/] 无 context"
        val lines = mutableListOf<String>()
        lines += "[moyu/]"
        val dir = File(context.filesDir, "moyu")
        if (!dir.isDirectory) {
            lines += "不存在"
            return lines.joinToString("\\n")
        }
        val children = (runCatching { dir.listFiles() }.getOrNull() ?: emptyArray())
            .sortedByDescending { it.lastModified() }
        if (children.isEmpty()) lines += "空"
        for (child in children.take(60)) {
            if (child.isDirectory) {
                lines += "moyu/" + child.name + "/ 目录 · " +
                    diagTime(child.lastModified())
            } else if (child.isFile) {
                lines += "moyu/" + child.name + "：" + child.length() + "B · " +
                    diagTime(child.lastModified())
            }
        }
        if (children.size > 60) lines += "…共" + children.size + "项，仅列最近60项"
        lines += moyuQuarkCharsetDiag(File(dir, "quark"))
        return lines.joinToString("\\n")
    }

    private fun moyuQuarkCharsetDiag(file: File): String {
        val label = "moyu/quark 字符集"
        if (!file.isFile) return label + "：不存在"
        val size = file.length()
        if (size == 0L) return label + "：空"
        if (size > 1048576L) return label + "：过大不读 " + size + "B"
        val text = runCatching { file.readText(Charsets.UTF_8) }.getOrNull()
            ?: return label + "：读取失败"
        val trimmed = text.trim()
        val base64Chars = trimmed.all {
            it.isLetterOrDigit() || it == '+' || it == '/' || it == '=' ||
                it == '-' || it == '_'
        }
        val hexChars = trimmed.isNotEmpty() && trimmed.all {
            it in '0'..'9' || it in 'a'..'f' || it in 'A'..'F'
        }
        fun countOf(ch: Char): Int = text.count { it == ch }
        return label + "：长" + text.length +
            " 行" + text.count { it == '\\n' }.plus(1) +
            " base64形" + if (base64Chars) "是" else "否" +
            " hex形" + if (hexChars) "是" else "否" +
            " =号" + countOf('=') +
            " ;号" + countOf(';') +
            " {号" + countOf('{') +
            " }号" + countOf('}') +
            " 空格" + countOf(' ')
    }

    private fun hasCookieValue(cookie: String, name: String): Boolean {
""",
    'store moyuShared 与 moyuDiag',
)
rep(
    '        lines += wideSharedDiag() // [56v6] 广域扫描\n',
    '        lines += wideSharedDiag() // [56v6] 广域扫描\n'
    '        lines += moyuDiag() // [56v7] moyu 目录清单与字符集结构\n',
    'sharedFileDiag 接 moyuDiag',
)
# 我方文件标注：moyu/quark 与备份文件标 [我方]，防广域扫描误认源文件
rep(
    '            add(File(context.filesDir, "files/Pizazz/config.json"))\n',
    '            add(File(context.filesDir, "files/Pizazz/config.json"))\n'
    '            add(File(context.filesDir, "moyu/quark")) // [56v7]\n'
    '            add(File(context.filesDir, "cloud_backup/moyu_quark.bak")) // [56v7]\n'
    '            add(File(context.filesDir, "cloud_backup/moyu_quark.state")) // [56v7]\n',
    'diagOwnPaths moyu',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v7] CloudAccountStore 已写入')
PYEOF
grep -q "fun restoreMoyuShared" "${PKG}/util/CloudAccountStore.kt" || die "[56v7] CloudAccountStore 还原缺失"
grep -q "moyuDiag" "${PKG}/util/CloudAccountStore.kt" || die "[56v7] CloudAccountStore moyu 诊断缺失"

# [56v7] CloudAccountPage：文案分级 + 还原源内登录文件按钮。
python3 - "${PKG}/ui/page/CloudAccountPage.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v7]' in s:
    print('[56v7] CloudAccountPage 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v7] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    """            val syncTitle = when {
                !loggedIn -> "未登录"
                synced -> "已同步给订阅源"
                else -> "已登录，尚未同步到源里"
            }
""",
    """            // [56v7] 文案分级：注入成功才称已同步；共享文件写入成功
            // 只称已写入，源认不认以播放验证为准，不做假。
            val sharedWritten = CloudAccountStore.moyuSharedWritten(drive, summary)
            val syncTitle = when {
                !loggedIn -> "未登录"
                synced -> "已同步给订阅源"
                sharedWritten -> "已写入源共享文件"
                else -> "已登录，尚未同步到源里"
            }
""",
    'page syncTitle 分级',
)
rep(
    """                synced -> "文件通道已写入 · " + syncTime
""",
    """                synced -> "文件通道已写入 · " + syncTime
                sharedWritten ->
                    "moyu/quark 已写入 · " + syncTime + "，播放验证为准" // [56v7]
""",
    'page syncSubtitle 分级',
)
rep(
    """            val syncValue = when {
                !loggedIn -> "未登录"
                synced -> "已同步"
                else -> "未同步"
            }
""",
    """            val syncValue = when {
                !loggedIn -> "未登录"
                synced -> "已同步"
                sharedWritten -> "已写入" // [56v7]
                else -> "未同步"
            }
""",
    'page syncValue 分级',
)
rep(
    """                if (loggedIn) {
                    SettingsCard(SettingsCardPosition.LAST) {
                        SettingsRow(
                            title = "退出登录",
""",
    """                if (loggedIn && drive == CloudAccountStore.DRIVE_QUARK) {
                    // [56v7] 手动还原源内登录文件（备份在 App 私有目录）
                    SettingsCard(SettingsCardPosition.MIDDLE) {
                        SettingsRow(
                            title = "还原源内登录文件",
                            subtitle = "把 moyu/quark 还原成写入前的源内文件",
                            onClick = {
                                scope.launch {
                                    val done = withContext(Dispatchers.IO) {
                                        CloudAccountStore.restoreMoyuShared()
                                    }
                                    runCatching { ApiConfig.get().clearSpiderCache() }
                                    refreshState()
                                    Toast.makeText(
                                        context,
                                        if (done) "已还原" else "没有可还原的备份",
                                        Toast.LENGTH_SHORT,
                                    ).show()
                                }
                            },
                        )
                    }
                }
                if (loggedIn) {
                    SettingsCard(SettingsCardPosition.LAST) {
                        SettingsRow(
                            title = "退出登录",
""",
    'page 还原按钮',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v7] CloudAccountPage 已写入')
PYEOF
grep -q "还原源内登录文件" "${PKG}/ui/page/CloudAccountPage.kt" || die "[56v7] CloudAccountPage 还原按钮缺失"
grep -Eq "播放验证为准|\[56v9\]" "${PKG}/ui/page/CloudAccountPage.kt" || die "[56v7] CloudAccountPage 分级文案缺失" # [56v9] 已写入档删除，grep 放宽

info "[56v7] 摸鱼共享文件写入完成"

# --- [56v8] UC/百度类推 moyu 共享文件 moyu/uc、moyu/baidu ---
# 夸克 moyu/quark 纯文本 cookie 写入已实测通；UC/百度文件名类推待实测。
# 三盘共用每盘独立 SyncSummary.moyuShared 字段（v7 已建，diag/moyuShared
# 形状不动），文案分级同夸克：只称已写入、播放验证为准，不宣称已同步。

# [56v8] CloudAccountStore：moyu 共享文件泛化到三盘。
python3 - "${PKG}/util/CloudAccountStore.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v8]' in s:
    print('[56v8] CloudAccountStore 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v8] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    """    fun moyuSharedWritten(drive: String, summary: SyncSummary?): Boolean {
        if (drive != DRIVE_QUARK || !isLoggedIn(drive) || summary == null) return false
""",
    """    fun moyuSharedWritten(drive: String, summary: SyncSummary?): Boolean {
        // [56v8] 三盘同判：moyu/<drive> 写入成功（UC/百度文件名类推待实测）
        if (!isLoggedIn(drive) || summary == null) return false
""",
    'moyuSharedWritten 三盘',
)
rep(
    """            // [56v7] 摸鱼共享文件 filesDir/moyu/quark（仅夸克、仅已登录）
            val moyuShared = if (drive == DRIVE_QUARK) {
                runCatching { writeMoyuShared(c) }
                    .onFailure {
                        AppLog.e("echo-cloud moyuShared failed " + it.message)
                    }
                    .getOrDefault("fail")
            } else {
                "na"
            }
            recordFileSync(drive, moyu, pizazz, wex, moyuShared) // [56v3][56v7]
""",
    """            // [56v7][56v8] 摸鱼共享文件 filesDir/moyu/<drive>（仅已登录；
            // 夸克实测通，UC/百度文件名类推待实测）
            val moyuShared = runCatching { writeMoyuShared(drive, c) }
                .onFailure {
                    AppLog.e("echo-cloud moyuShared failed drive=" + drive + " " + it.message)
                }
                .getOrDefault("fail")
            recordFileSync(drive, moyu, pizazz, wex, moyuShared) // [56v3][56v7][56v8]
""",
    'distribute moyuShared 三盘',
)
rep(
    """        // [56v7] 退出夸克还原源内登录文件（有备份还原、无备份删我方写入）
        if (drive == DRIVE_QUARK) {
            runCatching { restoreMoyuShared() }
                .onFailure { AppLog.e("echo-cloud moyuShared restore failed " + it.message) }
        }
""",
    """        // [56v7][56v8] 退出还原源内登录文件（有备份还原、无备份删我方写入）
        runCatching { restoreMoyuShared(drive) }
            .onFailure {
                AppLog.e("echo-cloud moyuShared restore failed drive=" + drive + " " + it.message)
            }
""",
    'logout 还原三盘',
)
rep(
    """    private fun moyuSharedFile(context: Context): File =
        File(File(context.filesDir, "moyu"), "quark")
""",
    """    // [56v8] 文件名即 drive 值：quark 实测通，uc/baidu 类推待实测。
    private fun moyuSharedFile(context: Context, drive: String): File =
        File(File(context.filesDir, "moyu"), drive)
""",
    'moyuSharedFile 三盘',
)
rep(
    """    private fun writeMoyuShared(cookie: String): String {
        val context = AppContextHolder.context() ?: return "fail"
        val target = moyuSharedFile(context)
        val backupDir = moyuBackupDir(context)
        val stateFile = File(backupDir, "moyu_quark.state")
        if (!stateFile.isFile) {
            if (!backupDir.exists()) backupDir.mkdirs()
            if (target.isFile) {
                val bytes = target.readBytes()
                File(backupDir, "moyu_quark.bak").writeBytes(bytes)
                stateFile.writeText("existed", Charsets.UTF_8)
                AppLog.i("echo-cloud moyuShared backup len=" + bytes.size)
            } else {
                stateFile.writeText("absent", Charsets.UTF_8)
                AppLog.i("echo-cloud moyuShared backup absent")
            }
        }
        target.parentFile?.mkdirs()
        target.writeText(cookie, Charsets.UTF_8)
        AppLog.i("echo-cloud moyuShared written len=" + cookie.length)
        return "ok"
    }
""",
    """    private fun writeMoyuShared(drive: String, cookie: String): String {
        val context = AppContextHolder.context() ?: return "fail"
        val target = moyuSharedFile(context, drive)
        val backupDir = moyuBackupDir(context)
        // [56v8] 各盘独立备份；夸克名 moyu_quark 与 v7 一致，旧备份可还原。
        val stateFile = File(backupDir, "moyu_" + drive + ".state")
        if (!stateFile.isFile) {
            if (!backupDir.exists()) backupDir.mkdirs()
            if (target.isFile) {
                val bytes = target.readBytes()
                File(backupDir, "moyu_" + drive + ".bak").writeBytes(bytes)
                stateFile.writeText("existed", Charsets.UTF_8)
                AppLog.i("echo-cloud moyuShared backup drive=" + drive + " len=" + bytes.size)
            } else {
                stateFile.writeText("absent", Charsets.UTF_8)
                AppLog.i("echo-cloud moyuShared backup absent drive=" + drive)
            }
        }
        target.parentFile?.mkdirs()
        target.writeText(cookie, Charsets.UTF_8)
        AppLog.i("echo-cloud moyuShared written drive=" + drive + " len=" + cookie.length)
        return "ok"
    }
""",
    'writeMoyuShared 三盘',
)
rep(
    """    fun restoreMoyuShared(): Boolean {
        val context = AppContextHolder.context() ?: return false
        val target = moyuSharedFile(context)
        val backupDir = moyuBackupDir(context)
        val stateFile = File(backupDir, "moyu_quark.state")
        val bakFile = File(backupDir, "moyu_quark.bak")
        if (!stateFile.isFile) {
            AppLog.i("echo-cloud moyuShared restore skipped no-backup")
            return false
        }
""",
    """    fun restoreMoyuShared(drive: String): Boolean {
        val context = AppContextHolder.context() ?: return false
        val target = moyuSharedFile(context, drive)
        val backupDir = moyuBackupDir(context)
        val stateFile = File(backupDir, "moyu_" + drive + ".state")
        val bakFile = File(backupDir, "moyu_" + drive + ".bak")
        if (!stateFile.isFile) {
            AppLog.i("echo-cloud moyuShared restore skipped no-backup drive=" + drive)
            return false
        }
""",
    'restoreMoyuShared 三盘',
)
rep(
    '            AppLog.i("echo-cloud moyuShared restored len=" + bytes.size)\n',
    '            AppLog.i("echo-cloud moyuShared restored drive=" + drive + " len=" + bytes.size)\n',
    'restore 日志 drive',
)
rep(
    '            AppLog.i("echo-cloud moyuShared restored absent")\n',
    '            AppLog.i("echo-cloud moyuShared restored absent drive=" + drive)\n',
    'restore absent 日志 drive',
)
rep(
    """            add(File(context.filesDir, "cloud_backup/moyu_quark.state")) // [56v7]
""",
    """            add(File(context.filesDir, "cloud_backup/moyu_quark.state")) // [56v7]
            add(File(context.filesDir, "moyu/uc")) // [56v8]
            add(File(context.filesDir, "moyu/baidu")) // [56v8]
            add(File(context.filesDir, "cloud_backup/moyu_uc.bak")) // [56v8]
            add(File(context.filesDir, "cloud_backup/moyu_uc.state")) // [56v8]
            add(File(context.filesDir, "cloud_backup/moyu_baidu.bak")) // [56v8]
            add(File(context.filesDir, "cloud_backup/moyu_baidu.state")) // [56v8]
""",
    'diagOwnPaths uc/baidu',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v8] CloudAccountStore 已写入')
PYEOF
grep -Eq "writeMoyuShared\(drive, c\)|\[56v9\]" "${PKG}/util/CloudAccountStore.kt" || die "[56v8] CloudAccountStore 三盘写入缺失" # [56v9] 停写 moyu，grep 放宽
grep -q "fun restoreMoyuShared(drive: String)" "${PKG}/util/CloudAccountStore.kt" || die "[56v8] CloudAccountStore 三盘还原缺失"

# [56v8] CloudAccountPage：还原按钮三盘 + 副标题文件名按盘。
python3 - "${PKG}/ui/page/CloudAccountPage.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v8]' in s:
    print('[56v8] CloudAccountPage 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v8] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    """                sharedWritten ->
                    "moyu/quark 已写入 · " + syncTime + "，播放验证为准" // [56v7]
""",
    """                sharedWritten ->
                    "moyu/" + drive + " 已写入 · " + syncTime + "，播放验证为准" // [56v7][56v8]
""",
    'page 副标题按盘',
)
rep(
    """                if (loggedIn && drive == CloudAccountStore.DRIVE_QUARK) {
                    // [56v7] 手动还原源内登录文件（备份在 App 私有目录）
                    SettingsCard(SettingsCardPosition.MIDDLE) {
                        SettingsRow(
                            title = "还原源内登录文件",
                            subtitle = "把 moyu/quark 还原成写入前的源内文件",
""",
    """                if (loggedIn) {
                    // [56v7][56v8] 手动还原源内登录文件（备份在 App 私有目录）
                    SettingsCard(SettingsCardPosition.MIDDLE) {
                        SettingsRow(
                            title = "还原源内登录文件",
                            subtitle = "把 moyu/" + drive + " 还原成写入前的源内文件",
""",
    'page 还原按钮三盘',
)
rep(
    "                                        CloudAccountStore.restoreMoyuShared()\n",
    "                                        CloudAccountStore.restoreMoyuShared(drive) // [56v8]\n",
    'page 还原调用按盘',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v8] CloudAccountPage 已写入')
PYEOF
grep -q "restoreMoyuShared(drive)" "${PKG}/ui/page/CloudAccountPage.kt" || die "[56v8] CloudAccountPage 还原调用缺失"

info "[56v8] UC/百度 moyu 共享文件类推写入完成"

# --- [56v9] 停写 moyu 纯文本 + 备份文件结构诊断 ---
# 实测更正：moyu/quark 纯文本 cookie 源不认（仍弹登录框），还原源内
# 原文件后才正常；原文件 976B、无 cookie 关键词，疑似编码/加密。
# distribute 不再写 moyu/quark、moyu/uc、moyu/baidu，防覆盖源内登录
# 文件；备份/还原按钮与退出还原保留，已备份的可还原。同步文案回落
# 未同步/源共享文件格式未破解，删“已写入”达标档。诊断段加
# cloud_backup/moyu_quark.bak 结构（只报长度/行数/字符集分类）。

# [56v9] CloudAccountStore：停写 moyu + 备份文件结构诊断。
python3 - "${PKG}/util/CloudAccountStore.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v9]' in s:
    print('[56v9] CloudAccountStore 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v9] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    """            // [56v7][56v8] 摸鱼共享文件 filesDir/moyu/<drive>（仅已登录；
            // 夸克实测通，UC/百度文件名类推待实测）
            val moyuShared = runCatching { writeMoyuShared(drive, c) }
                .onFailure {
                    AppLog.e("echo-cloud moyuShared failed drive=" + drive + " " + it.message)
                }
                .getOrDefault("fail")
            recordFileSync(drive, moyu, pizazz, wex, moyuShared) // [56v3][56v7][56v8]
""",
    """            // [56v7][56v8][56v9] 停写 moyu 共享文件：纯文本 cookie
            // 源不认（实测仍弹登录框、还原原文件才正常），不再覆盖
            // moyu/quark、moyu/uc、moyu/baidu；备份/还原逻辑保留。
            val moyuShared = "na"
            recordFileSync(drive, moyu, pizazz, wex, moyuShared) // [56v3][56v7][56v8][56v9]
""",
    'distribute 停写 moyu',
)
rep(
    """    // [56v7] moyu/quark 已写入（不等于源认，页面文案须如实分级）：
    // 夸克同步达标 = 注入成功（isSynced）或共享文件写入成功（本函数）。
    fun moyuSharedWritten(drive: String, summary: SyncSummary?): Boolean {
        // [56v8] 三盘同判：moyu/<drive> 写入成功（UC/百度文件名类推待实测）
        if (!isLoggedIn(drive) || summary == null) return false
        val updatedAt = KV.get(updatedKey(drive), 0L)
        if (updatedAt > 0L && summary.at < updatedAt) return false
        return summary.moyuShared == "ok"
    }
""",
    """    // [56v7][56v9] moyu 纯文本源不认，写入不再算达标：恒 false，
    // 页面删写入达标档，同步只认 isSynced 的真实通道结果。
    fun moyuSharedWritten(drive: String, summary: SyncSummary?): Boolean {
        return false
    }
""",
    'moyuSharedWritten 不达标',
)
rep(
    """    private fun writeMoyuShared(drive: String, cookie: String): String {
        val context = AppContextHolder.context() ?: return "fail"
        val target = moyuSharedFile(context, drive)
        val backupDir = moyuBackupDir(context)
        // [56v8] 各盘独立备份；夸克名 moyu_quark 与 v7 一致，旧备份可还原。
        val stateFile = File(backupDir, "moyu_" + drive + ".state")
        if (!stateFile.isFile) {
            if (!backupDir.exists()) backupDir.mkdirs()
            if (target.isFile) {
                val bytes = target.readBytes()
                File(backupDir, "moyu_" + drive + ".bak").writeBytes(bytes)
                stateFile.writeText("existed", Charsets.UTF_8)
                AppLog.i("echo-cloud moyuShared backup drive=" + drive + " len=" + bytes.size)
            } else {
                stateFile.writeText("absent", Charsets.UTF_8)
                AppLog.i("echo-cloud moyuShared backup absent drive=" + drive)
            }
        }
        target.parentFile?.mkdirs()
        target.writeText(cookie, Charsets.UTF_8)
        AppLog.i("echo-cloud moyuShared written drive=" + drive + " len=" + cookie.length)
        return "ok"
    }
""",
    """    // [56v9] moyu 写入函数已删除：停写纯文本，防覆盖源内登录文件；
    // restoreMoyuShared 与既有备份保留，已备份的可还原。
""",
    '删除 moyu 写入函数',
)
rep(
    '        lines += moyuDiag() // [56v7] moyu 目录清单与字符集结构\n',
    '        lines += moyuDiag() // [56v7] moyu 目录清单与字符集结构\n'
    '        lines += moyuBackupDiag() // [56v9] 备份文件结构\n',
    'sharedFileDiag 接 moyuBackupDiag',
)
rep(
    "    private fun hasCookieValue(cookie: String, name: String): Boolean {\n",
    """    // [56v9] 备份文件结构诊断：cloud_backup/moyu_quark.bak 是写入前
    // 源内原文件，只报长度/行数/字符集分类，绝不显示内容片段。
    private fun moyuBackupDiag(): String {
        val label = "cloud_backup/moyu_quark.bak 结构"
        val context = AppContextHolder.context() ?: return label + "：无 context"
        val file = File(moyuBackupDir(context), "moyu_quark.bak")
        if (!file.isFile) return label + "：不存在"
        val size = file.length()
        if (size == 0L) return label + "：空"
        if (size > 1048576L) return label + "：过大不读 " + size + "B"
        val bytes = runCatching { file.readBytes() }.getOrNull()
            ?: return label + "：读取失败"
        val lineCount = bytes.count { it == '\\n'.code.toByte() } +
            if (bytes.last() == '\\n'.code.toByte()) 0 else 1
        val printable = bytes.count {
            val v = it.toInt() and 0xFF
            v in 32..126
        }
        val printablePct = printable * 100 / bytes.size
        val trimmed = bytes.dropLastWhile {
            it == '\\n'.code.toByte() || it == '\\r'.code.toByte()
        }
        val base64Shape = trimmed.isNotEmpty() && trimmed.all {
            val v = it.toInt() and 0xFF
            v in 65..90 || v in 97..122 || v in 48..57 ||
                v == 43 || v == 47 || v == 61 || v == 45 || v == 95
        }
        val hexShape = trimmed.isNotEmpty() && trimmed.all {
            val v = it.toInt() and 0xFF
            v in 48..57 || v in 65..70 || v in 97..102
        }
        fun countOf(ch: Char): Int = bytes.count { it == ch.code.toByte() }
        val hasChinese = String(bytes, Charsets.UTF_8).any {
            it in '\\u4E00'..'\\u9FFF'
        }
        return label + "：长" + bytes.size + "B" +
            " 行" + lineCount +
            " 可打印ASCII " + printablePct + "%" +
            " base64形" + if (base64Shape) "是" else "否" +
            " hex形" + if (hexShape) "是" else "否" +
            " =号" + countOf('=') +
            " ;号" + countOf(';') +
            " {号" + countOf('{') +
            " }号" + countOf('}') +
            " :号" + countOf(':') +
            " ,号" + countOf(',') +
            " 空格" + countOf(' ') +
            " 中文" + if (hasChinese) "有" else "无"
    }

    private fun hasCookieValue(cookie: String, name: String): Boolean {
""",
    'moyuBackupDiag 备份结构',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v9] CloudAccountStore 已写入')
PYEOF
grep -q "moyuBackupDiag" "${PKG}/util/CloudAccountStore.kt" || die "[56v9] CloudAccountStore 备份诊断缺失"
grep -q "fun restoreMoyuShared(drive: String)" "${PKG}/util/CloudAccountStore.kt" || die "[56v9] CloudAccountStore 还原缺失"
if grep -q "fun writeMoyuShared" "${PKG}/util/CloudAccountStore.kt"; then
  die "[56v9] CloudAccountStore 仍有 moyu 写入函数"
fi
if grep -q "writeMoyuShared(drive, c)" "${PKG}/util/CloudAccountStore.kt"; then
  die "[56v9] CloudAccountStore distribute 仍写 moyu"
fi

# [56v9] CloudAccountPage：删写入达标档，文案回落如实。
python3 - "${PKG}/ui/page/CloudAccountPage.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v9]' in s:
    print('[56v9] CloudAccountPage 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v9] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    """            // [56v7] 文案分级：注入成功才称已同步；共享文件写入成功
            // 只称已写入，源认不认以播放验证为准，不做假。
            val sharedWritten = CloudAccountStore.moyuSharedWritten(drive, summary)
            val syncTitle = when {
                !loggedIn -> "未登录"
                synced -> "已同步给订阅源"
                sharedWritten -> "已写入源共享文件"
                else -> "已登录，尚未同步到源里"
            }
""",
    """            // [56v7][56v9] 文案回落：moyu 纯文本源不认，删写入达标档；
            // 真达标才称已同步，否则如实未同步，不做假。
            val syncTitle = when {
                !loggedIn -> "未登录"
                synced -> "已同步给订阅源"
                else -> "已登录，尚未同步到源里"
            }
""",
    'page syncTitle 回落',
)
rep(
    """                synced -> "文件通道已写入 · " + syncTime
                sharedWritten ->
                    "moyu/" + drive + " 已写入 · " + syncTime + "，播放验证为准" // [56v7][56v8]
""",
    """                synced -> "文件通道已写入 · " + syncTime
                drive == CloudAccountStore.DRIVE_QUARK ->
                    "源共享文件格式未破解，播放时源里可能还要扫码" // [56v9]
""",
    'page syncSubtitle 回落',
)
rep(
    """                sharedWritten -> "已写入" // [56v7]
""",
    "",
    'page syncValue 删写入档',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v9] CloudAccountPage 已写入')
PYEOF
grep -q "源共享文件格式未破解" "${PKG}/ui/page/CloudAccountPage.kt" || die "[56v9] CloudAccountPage 回落文案缺失"
grep -q "还原源内登录文件" "${PKG}/ui/page/CloudAccountPage.kt" || die "[56v9] CloudAccountPage 还原按钮缺失"
if grep -q "sharedWritten" "${PKG}/ui/page/CloudAccountPage.kt"; then
  die "[56v9] CloudAccountPage 仍有写入达标档"
fi

info "[56v9] 停写 moyu 纯文本 + 备份文件结构诊断完成"

# --- [56v10] moyu 编码试解诊断 ---
# 实测 moyu/quark 长1072、1行、base64形否、hex形否、=号2、;号0、
# 空格0，疑似 urlsafe base64 或分段编码。诊断段对 moyu/quark（及
# moyu/uc、moyu/baidu 若存在）报字符类计数与首尾字符类别，内存试解
# 标准/urlsafe base64、hex、URL 解码，只报可打印占比、cookie 关键词
# 有无、是否 JSON 及键名；绝不显示/记录解码内容片段，不写 moyu 文件。

# [56v10] CloudAccountStore：moyu 编码试解诊断（只报结构结论）。
python3 - "${PKG}/util/CloudAccountStore.kt" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[56v10]' in s:
    print('[56v10] CloudAccountStore 已应用，跳过')
    sys.exit(0)

def rep(old, new, label):
    global s
    assert s.count(old) == 1, '[56v10] %s 锚点异常（期望 1，实际 %d）' % (label, s.count(old))
    s = s.replace(old, new)

rep(
    '        lines += moyuBackupDiag() // [56v9] 备份文件结构\n',
    '        lines += moyuBackupDiag() // [56v9] 备份文件结构\n'
    '        lines += moyuDecodeDiag() // [56v10] moyu 编码试解\n',
    'sharedFileDiag 接 moyuDecodeDiag',
)
rep(
    "    private fun hasCookieValue(cookie: String, name: String): Boolean {\n",
    """    // [56v10] moyu 编码试解诊断：只报字符类计数、首尾类别与试解
    // 结构结论（可打印占比/关键词有无/JSON 键名），绝不显示解码片段，
    // 不写任何 moyu 文件。
    private fun moyuDecodeDiag(): String {
        val context = AppContextHolder.context() ?: return "[moyu 试解] 无 context"
        val lines = mutableListOf<String>()
        lines += "[moyu 试解]"
        val dir = File(context.filesDir, "moyu")
        for (name in listOf("quark", "uc", "baidu")) {
            val file = File(dir, name)
            if (file.isFile) lines += moyuDecodeOne(name, file)
        }
        if (lines.size == 1) lines += "moyu/quark、uc、baidu 均不存在"
        return lines.joinToString("\\n")
    }

    private fun moyuCharClass(ch: Char): String = when {
        ch in 'A'..'Z' -> "大写"
        ch in 'a'..'z' -> "小写"
        ch in '0'..'9' -> "数字"
        ch == '{' || ch == '[' -> "结构符"
        else -> "符号"
    }

    private fun moyuDecodeSummary(bytes: ByteArray?): String {
        if (bytes == null) return "失败"
        if (bytes.isEmpty()) return "空"
        val printable = bytes.count {
            val v = it.toInt() and 0xFF
            v in 32..126 || v == 10 || v == 13 || v == 9
        }
        val pct = printable * 100 / bytes.size
        val text = String(bytes, Charsets.UTF_8)
        val kw = listOf("__pus", "__puus", "BDUSS").filter { text.contains(it) }
        val trimmed = text.trim()
        var json = "非JSON"
        if (trimmed.startsWith("{")) {
            val obj = runCatching { JSONObject(trimmed) }.getOrNull()
            if (obj != null) {
                val keys = mutableListOf<String>()
                val iter = obj.keys()
                while (iter.hasNext() && keys.size < 20) keys += iter.next()
                json = "JSON键" + keys.joinToString(",")
            }
        }
        return "长" + bytes.size + " 可打印" + pct + "% 关键词" +
            (if (kw.isEmpty()) "无" else kw.joinToString(",")) + " " + json
    }

    private fun moyuTryBase64(text: String, urlSafe: Boolean): ByteArray? {
        var t = text.filter { !it.isWhitespace() }
        if (urlSafe) t = t.replace('-', '+').replace('_', '/')
        val valid = t.isNotEmpty() && t.all {
            it in 'A'..'Z' || it in 'a'..'z' || it in '0'..'9' ||
                it == '+' || it == '/' || it == '='
        }
        if (!valid) return null
        val rem = t.length % 4
        if (rem == 1) return null
        if (rem > 0) t += "=".repeat(4 - rem)
        return runCatching {
            android.util.Base64.decode(t, android.util.Base64.DEFAULT)
        }.getOrNull()
    }

    private fun moyuTryHex(text: String): ByteArray? {
        val t = text.filter { !it.isWhitespace() }
        if (t.isEmpty() || t.length % 2 != 0) return null
        if (!t.all { it in '0'..'9' || it in 'a'..'f' || it in 'A'..'F' }) {
            return null
        }
        return runCatching {
            ByteArray(t.length / 2) { i ->
                t.substring(i * 2, i * 2 + 2).toInt(16).toByte()
            }
        }.getOrNull()
    }

    private fun moyuTryUrl(text: String): ByteArray? {
        if (!text.contains('%')) return null
        val decoded = runCatching {
            java.net.URLDecoder.decode(text, "UTF-8")
        }.getOrNull() ?: return null
        if (decoded == text) return null
        return decoded.toByteArray(Charsets.UTF_8)
    }

    private fun moyuDecodeOne(name: String, file: File): String {
        val label = "moyu/" + name + " 试解"
        val size = file.length()
        if (size == 0L) return label + "：空"
        if (size > 1048576L) return label + "：过大不读 " + size + "B"
        val text = runCatching { file.readText(Charsets.UTF_8) }.getOrNull()
            ?: return label + "：读取失败"
        val trimmed = text.trim()
        fun countIf(pred: (Char) -> Boolean): Int = text.count(pred)
        val counts = "大写" + countIf { it in 'A'..'Z' } +
            " 小写" + countIf { it in 'a'..'z' } +
            " 数字" + countIf { it in '0'..'9' } +
            " +号" + countIf { it == '+' } +
            " /号" + countIf { it == '/' } +
            " -号" + countIf { it == '-' } +
            " _号" + countIf { it == '_' } +
            " .号" + countIf { it == '.' } +
            " :号" + countIf { it == ':' } +
            " |号" + countIf { it == '|' } +
            " =号" + countIf { it == '=' } +
            " %号" + countIf { it == '%' } +
            " 其他符号" + countIf {
                !it.isLetterOrDigit() && !it.isWhitespace() &&
                    it !in "+/-_.:|=%;{}"
            }
        val headTail = if (trimmed.isEmpty()) {
            "首尾无"
        } else {
            "首" + moyuCharClass(trimmed.first()) +
                " 尾" + moyuCharClass(trimmed.last())
        }
        return label + "：长" + text.length + " " + counts + " " + headTail +
            "\\n  标准base64 " + moyuDecodeSummary(moyuTryBase64(trimmed, false)) +
            "\\n  urlsafe " + moyuDecodeSummary(moyuTryBase64(trimmed, true)) +
            "\\n  hex " + moyuDecodeSummary(moyuTryHex(trimmed)) +
            "\\n  URL解码 " + moyuDecodeSummary(moyuTryUrl(trimmed))
    }

    private fun hasCookieValue(cookie: String, name: String): Boolean {
""",
    'moyuDecodeDiag 试解诊断',
)
open(path, 'w', encoding='utf-8').write(s)
print('[56v10] CloudAccountStore 已写入')
PYEOF
grep -q "moyuDecodeDiag" "${PKG}/util/CloudAccountStore.kt" || die "[56v10] CloudAccountStore 试解诊断缺失"
if grep -q "fun writeMoyuShared" "${PKG}/util/CloudAccountStore.kt"; then
  die "[56v10] CloudAccountStore 仍有 moyu 写入函数"
fi

info "[56v10] moyu 编码试解诊断完成"
