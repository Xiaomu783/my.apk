#!/usr/bin/env bash
# [57v1] 多设备接收/发送配置（用户 2026-12-06 定）。
#
# 只同步使用中的影视订阅（当前 api_url/live_api_url，未使用列表不带）
# 与全部 myMusic 自定义源（filesDir/lx-sources：sources.json
# 元数据 + <id>-<sha256>.js 脚本 + deleted.json 墓碑）。历史/收藏不同步，
# 数据包不含网盘 cookie/账号凭证。
#
# 接收：设置页“多设备”节进接收页，一次性令牌（5 分钟、单次使用）+
# 本机局域网地址生成二维码；RemoteServer 新增 POST /config-sync 端点
# 校验令牌后暂存，接收页弹窗确认才覆盖，取消丢弃。
# 发送：扫对方二维码（系统 Camera2 + zxing 解码，无 CameraX 新依赖），
# 打包 POST 过去；也可粘贴二维码内容手动发送。
# build.yml 调用行用户手动加（放在 48 之后即可，与 56 无依赖）。
set -e
# [debt-guard-57] 工程债批1终态总守卫三态：全命中跳过/零命中首跑/部分命中 exit 1 不落盘
_debt_root="$(cd "$(dirname "$0")/../.." && pwd)"
_debt_hit=0; _debt_total=2
grep -qF '[57v22]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
grep -qF '[57v22]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
if [ "$_debt_hit" -eq "$_debt_total" ]; then echo "[debt-guard-57] 终态 token 全命中，已应用，跳过整脚本"; exit 0; fi
if [ "$_debt_hit" -ne 0 ]; then echo "[debt-guard-57] ERROR 部分命中 $_debt_hit/$_debt_total，部分应用态，exit 1 不落盘" >&2; exit 1; fi
cd "$(dirname "$0")/../.."

python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v1] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    added = [l for l in new.splitlines() if l.strip() and l not in old.splitlines()]
    if added and all(l in text for l in added):
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v1] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

# RemoteServer 注册接收端点
patch(
    "app/src/main/java/com/github/avbox/osc/server/RemoteServer.kt",
    "        postRequestList.add(CacheRequestProcess())\n",
    "        postRequestList.add(CacheRequestProcess())\n"
    "        postRequestList.add(ConfigSyncRequestProcess()) // [57v1] 多设备配置同步接收端点\n",
    "RemoteServer 端点注册",
)

# SettingsPage import + 多设备节
patch(
    "app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt",
    "import com.github.avbox.osc.ui.ConfigManageActivity\n",
    "import com.github.avbox.osc.ui.ConfigManageActivity\n"
    "import com.github.avbox.osc.ui.ConfigSyncActivity // [57v1]\n",
    "SettingsPage import",
)
group = '''            // [57v1] 多设备接收/发送配置
            SettingsGroup(title = "多设备") {
                SettingsCard(SettingsCardPosition.FIRST) {
                    SettingsRow(
                        title = "接收配置",
                        subtitle = "显示二维码，等待其他设备发送",
                        iconRes = R.drawable.ic_settings_receive,
                        onClick = { ConfigSyncActivity.start(context, receive = true) },
                    )
                }
                SettingsCard(SettingsCardPosition.LAST) {
                    SettingsRow(
                        title = "发送到其他设备",
                        subtitle = "扫描对方的二维码，同步订阅和 myMusic 自定义源",
                        iconRes = R.drawable.ic_settings_send,
                        onClick = { ConfigSyncActivity.start(context, receive = false) },
                    )
                }
            }

'''
patch(
    "app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt",
    "            SettingsGroup(title = null) {\n"
    "                SettingsCard(SettingsCardPosition.FIRST) {\n"
    "                    val uiConfig = UiSettingsState.config\n",
    group
    + "            SettingsGroup(title = null) {\n"
    "                SettingsCard(SettingsCardPosition.FIRST) {\n"
    "                    val uiConfig = UiSettingsState.config\n",
    "SettingsPage 多设备节",
)

# Manifest：相机权限 + Activity
patch(
    "app/src/main/AndroidManifest.xml",
    '    <uses-permission android:name="android.permission.INTERNET" />\n',
    '    <uses-permission android:name="android.permission.INTERNET" />\n'
    '    <uses-permission android:name="android.permission.CAMERA" /> <!-- [57v1] 扫码发送配置 -->\n'
    '    <uses-feature android:name="android.hardware.camera" android:required="false" />\n',
    "Manifest 相机权限",
)
patch(
    "app/src/main/AndroidManifest.xml",
    '            android:name=".ui.PreferenceSettingsActivity" />\n',
    '            android:name=".ui.PreferenceSettingsActivity" />\n'
    '        <activity android:name=".ui.ConfigSyncActivity" android:exported="false" /> <!-- [57v1] -->\n',
    "Manifest Activity",
)
print("[57v1] 补丁完成")
PYEOF

mkdir -p "$(dirname avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt)"
cat > avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt <<'EOF57'
package com.github.avbox.osc.util

import android.content.Context
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.security.SecureRandom
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import org.json.JSONArray
import org.json.JSONObject

// [57v1] 多设备配置同步核心：只同步影视订阅 + myMusic 自定义源。
// 数据包绝不含历史/收藏/网盘 cookie/账号凭证。
object ConfigSync {

    const val PAYLOAD_VERSION = 1
    private const val TOKEN_TTL_MS = 5 * 60 * 1000L
    private const val MAX_ENTRY_CHARS = 4096
    private const val MAX_LX_SCRIPTS = 12
    private const val MAX_SCRIPT_CHARS = 2 * 1024 * 1024
    private val scriptNameRegex = Regex("^[A-Za-z0-9_-]+-[0-9a-f]{64}\\.js$")

    class Pending(val payload: JSONObject, val summary: String)

    private val _pending = MutableStateFlow<Pending?>(null)
    val pending: StateFlow<Pending?> = _pending.asStateFlow()

    @Volatile
    private var tokenValue: String = ""

    @Volatile
    private var tokenExpiry: Long = 0L

    @Synchronized
    fun newToken(): String {
        val bytes = ByteArray(16)
        SecureRandom().nextBytes(bytes)
        val token = bytes.joinToString("") { "%02x".format(it) }
        tokenValue = token
        tokenExpiry = System.currentTimeMillis() + TOKEN_TTL_MS
        return token
    }

    /** 一次性令牌：校验通过即作废，过期/无令牌拒绝。 */
    @Synchronized
    fun consumeToken(token: String?): Boolean {
        if (token.isNullOrEmpty() || tokenValue.isEmpty()) return false
        if (System.currentTimeMillis() > tokenExpiry) {
            tokenValue = ""
            return false
        }
        if (token != tokenValue) return false
        tokenValue = ""
        tokenExpiry = 0L
        return true
    }

    /** 接收端点收到数据后暂存，等用户在接收页确认。 */
    fun offerPayload(body: String): Boolean {
        val payload = try {
            JSONObject(body)
        } catch (e: Throwable) {
            AppLog.e("config-sync parse failed: " + e.message)
            return false
        }
        if (!validate(payload)) return false
        _pending.value = Pending(payload, summaryOf(payload))
        return true
    }

    fun discardPending() {
        _pending.value = null
    }

    private fun summaryOf(payload: JSONObject): String {
        val vod = if (payload.optString("apiUrl", "").isEmpty()) "无" else "有"
        val liveUrl = payload.optString("liveApiUrl", "")
        val live = if (liveUrl.isEmpty()) "跟随点播" else "独立"
        val lx = try {
            JSONArray(payload.optJSONObject("lxSources")?.optString("metadata", "[]") ?: "[]").length()
        } catch (e: Throwable) {
            0
        }
        return "当前点播订阅：$vod · 当前直播订阅：$live · myMusic 自定义源 $lx 个"
    }

    private fun validate(payload: JSONObject): Boolean {
        if (payload.optInt("version", -1) != PAYLOAD_VERSION) return false
        if (payload.optString("apiUrl", "").length > MAX_ENTRY_CHARS) return false
        if (payload.optString("liveApiUrl", "").length > MAX_ENTRY_CHARS) return false
        val lx = payload.optJSONObject("lxSources") ?: return false
        val metadata = lx.optString("metadata", "")
        try {
            if (JSONArray(metadata).length() > MAX_LX_SCRIPTS) return false
        } catch (e: Throwable) {
            return false
        }
        val scripts = lx.optJSONObject("scripts") ?: return false
        if (scripts.length() > MAX_LX_SCRIPTS) return false
        val names = scripts.keys()
        while (names.hasNext()) {
            val name = names.next()
            if (!scriptNameRegex.matches(name)) return false
            if (scripts.optString(name, "").length > MAX_SCRIPT_CHARS) return false
        }
        return true
    }

    /** 发送端打包：只带使用中的点播/直播订阅地址 + lx-sources 目录（元数据/脚本/墓碑），未使用列表不带。 */
    fun buildPayload(context: Context): String {
        val lxDir = File(context.filesDir, "lx-sources")
        val metadata = File(lxDir, "sources.json").takeIf { it.isFile }
            ?.readText(Charsets.UTF_8) ?: "[]"
        val deleted = File(lxDir, "deleted.json").takeIf { it.isFile }
            ?.readText(Charsets.UTF_8) ?: ""
        val scripts = JSONObject()
        lxDir.listFiles()
            ?.filter { it.isFile && scriptNameRegex.matches(it.name) }
            ?.sortedBy { it.name }
            ?.take(MAX_LX_SCRIPTS)
            ?.forEach { scripts.put(it.name, it.readText(Charsets.UTF_8)) }
        val lx = JSONObject()
            .put("metadata", metadata)
            .put("deleted", deleted)
            .put("scripts", scripts)
        return JSONObject()
            .put("version", PAYLOAD_VERSION)
            .put("apiUrl", KV.get(KVKeys.API_URL, ""))
            .put("liveApiUrl", KV.get(KVKeys.LIVE_API_URL, ""))
            .put("lxSources", lx)
            .toString()
    }

    /**
     * 确认后覆盖订阅与自定义源。返回 (apiUrl, liveApiUrl)，
     * 由调用方走 AppBootstrap/ConfigRepository 切换生效。
     */
    fun applyPending(context: Context): Pair<String, String>? {
        val pending = _pending.value ?: return null
        val payload = pending.payload
        if (!validate(payload)) {
            _pending.value = null
            return null
        }
        val apiUrl = payload.optString("apiUrl", "")
        val liveApiUrl = payload.optString("liveApiUrl", "")
        ensureInSubscribeList(KVKeys.SUBSCRIBE_LIST, apiUrl)
        ensureInSubscribeList(KVKeys.LIVE_SUBSCRIBE_LIST, liveApiUrl)
        KV.put(KVKeys.API_URL, apiUrl)
        KV.put(KVKeys.LIVE_API_URL, liveApiUrl)
        applyLxSources(context, payload.optJSONObject("lxSources"))
        _pending.value = null
        return apiUrl to liveApiUrl
    }

    /** 当前订阅不在接收端列表里时补一条（接收端未使用列表原样保留，不被覆盖）。 */
    private fun ensureInSubscribeList(key: String, url: String) {
        if (url.isEmpty()) return
        val list: ArrayList<String> = KV.get(key, ArrayList<String>())
        val exists = list.any { it.substringAfter('\t', it) == url }
        if (!exists) {
            list.add(0, url + "\t" + url)
            KV.put(key, list)
        }
    }

    private fun applyLxSources(context: Context, lx: JSONObject?) {
        if (lx == null) return
        val dir = File(context.filesDir, "lx-sources")
        dir.mkdirs()
        val scripts = lx.optJSONObject("scripts") ?: JSONObject()
        val keep = HashSet<String>()
        val names = scripts.keys()
        while (names.hasNext()) {
            val name = names.next()
            if (!scriptNameRegex.matches(name)) continue
            keep.add(name)
            writeFileAtomic(File(dir, name), scripts.optString(name, ""))
        }
        dir.listFiles()
            ?.filter { it.isFile && scriptNameRegex.matches(it.name) && it.name !in keep }
            ?.forEach { it.delete() }
        writeFileAtomic(File(dir, "sources.json"), lx.optString("metadata", "[]"))
        val deleted = lx.optString("deleted", "")
        val deletedFile = File(dir, "deleted.json")
        if (deleted.isEmpty()) {
            deletedFile.delete()
        } else {
            writeFileAtomic(deletedFile, deleted)
        }
    }

    private fun writeFileAtomic(file: File, text: String) {
        val tmp = File(file.parentFile, file.name + ".tmp57")
        tmp.writeText(text, Charsets.UTF_8)
        if (!tmp.renameTo(file)) {
            file.writeText(text, Charsets.UTF_8)
            tmp.delete()
        }
    }

    /** 发送端 POST 数据包到接收端。返回给用户看的结果文案。 */
    fun sendPayload(host: String, port: Int, token: String, body: String): String {
        var connection: HttpURLConnection? = null
        return try {
            val url = URL("http://$host:$port/config-sync?token=$token")
            connection = (url.openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 10_000
                readTimeout = 15_000
                doOutput = true
                setRequestProperty("Content-Type", "application/json; charset=utf-8")
            }
            connection.outputStream.use { it.write(body.toByteArray(Charsets.UTF_8)) }
            val code = connection.responseCode
            when (code) {
                200 -> "已发送，等对方在接收页确认"
                403 -> "发送失败：二维码已过期或已被使用，请让对方刷新二维码"
                else -> "发送失败：对方返回 $code"
            }
        } catch (e: Throwable) {
            AppLog.e("config-sync send failed: " + e.message)
            "发送失败：连不上对方，确认两台设备在同一局域网"
        } finally {
            connection?.disconnect()
        }
    }
}
EOF57

mkdir -p "$(dirname avbox/app/src/main/java/com/github/avbox/osc/server/ConfigSyncRequestProcess.kt)"
cat > avbox/app/src/main/java/com/github/avbox/osc/server/ConfigSyncRequestProcess.kt <<'EOF57'
package com.github.avbox.osc.server

import com.github.avbox.osc.util.ConfigSync
import fi.iki.elonen.NanoHTTPD

// [57v1] 多设备配置同步接收端点：POST /config-sync?token=一次性令牌
class ConfigSyncRequestProcess : RequestProcess {

    override fun isRequest(session: NanoHTTPD.IHTTPSession, fileName: String?): Boolean {
        return fileName == "/config-sync"
    }

    override fun doResponse(
        session: NanoHTTPD.IHTTPSession,
        fileName: String?,
        params: MutableMap<String, String>?,
        files: MutableMap<String, String>?,
    ): NanoHTTPD.Response {
        val body = files?.get("postData") ?: params?.get("postData") ?: ""
        if (body.isEmpty() || body.length > MAX_BODY_CHARS) {
            return RemoteServer.createPlainTextResponse(
                NanoHTTPD.Response.Status.BAD_REQUEST, "bad body",
            )
        }
        if (!ConfigSync.consumeToken(params?.get("token"))) {
            return RemoteServer.createPlainTextResponse(
                NanoHTTPD.Response.Status.FORBIDDEN, "bad token",
            )
        }
        if (!ConfigSync.offerPayload(body)) {
            return RemoteServer.createPlainTextResponse(
                NanoHTTPD.Response.Status.BAD_REQUEST, "bad payload",
            )
        }
        return RemoteServer.createPlainTextResponse(NanoHTTPD.Response.Status.OK, "OK")
    }

    private companion object {
        const val MAX_BODY_CHARS = 33_000_000
    }
}
EOF57

mkdir -p "$(dirname avbox/app/src/main/java/com/github/avbox/osc/ui/ConfigSyncActivity.kt)"
cat > avbox/app/src/main/java/com/github/avbox/osc/ui/ConfigSyncActivity.kt <<'EOF57'
package com.github.avbox.osc.ui

import android.content.Context
import android.content.Intent
import androidx.compose.ui.platform.ComposeView
import com.github.avbox.osc.R
import com.github.avbox.osc.api.AppBootstrap
import com.github.avbox.osc.api.ConfigRepository
import com.github.avbox.osc.ui.base.BaseActivity
import com.github.avbox.osc.ui.components.SheetHostScaffold
import com.github.avbox.osc.ui.page.ConfigSyncScreen
import com.github.avbox.osc.ui.theme.AVBoxTheme
import com.github.avbox.osc.ui.theme.enableTransparentEdgeToEdge

// [57v1] 多设备接收/发送配置
class ConfigSyncActivity : BaseActivity() {

    companion object {
        private const val EXTRA_RECEIVE = "receive"

        fun start(context: Context, receive: Boolean) {
            context.startActivity(
                Intent(context, ConfigSyncActivity::class.java)
                    .putExtra(EXTRA_RECEIVE, receive),
            )
        }
    }

    override fun shouldRefreshAutoSize(): Boolean = true

    override fun hideSysBar() {
    }

    override fun init() {
        enableTransparentEdgeToEdge()
        val receive = intent?.getBooleanExtra(EXTRA_RECEIVE, true) ?: true
        findViewById<ComposeView>(R.id.compose_view).setContent {
            AVBoxTheme {
                SheetHostScaffold {
                    ConfigSyncScreen(
                        receive = receive,
                        onNavigateBack = { finish() },
                        onApplied = { apiUrl, liveApiUrl ->
                            if (apiUrl.isNotEmpty()) {
                                AppBootstrap.switchVodSubscription(apiUrl)
                            }
                            ConfigRepository.switchLiveSource(liveApiUrl)
                        },
                    )
                }
            }
        }
    }
}
EOF57

mkdir -p "$(dirname avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt)"
cat > avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt <<'EOF57'
package com.github.avbox.osc.ui.page

import android.Manifest
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.widget.Toast
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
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
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import com.github.avbox.osc.R
import com.github.avbox.osc.server.ControlManager
import com.github.avbox.osc.server.RemoteServer
import com.github.avbox.osc.ui.components.AVBoxAlertDialog
import com.github.avbox.osc.ui.components.AppTopBarScaffold
import com.github.avbox.osc.ui.components.SettingsCard
import com.github.avbox.osc.ui.components.SettingsCardPosition
import com.github.avbox.osc.ui.components.TopBarActionBox
import com.github.avbox.osc.util.ConfigSync
import com.google.zxing.BarcodeFormat
import com.google.zxing.MultiFormatWriter
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONObject

// [57v1] 多设备接收/发送配置页：只同步订阅 + myMusic 自定义源。
@Composable
fun ConfigSyncScreen(
    receive: Boolean,
    onNavigateBack: () -> Unit,
    onApplied: (apiUrl: String, liveApiUrl: String) -> Unit,
) {
    AppTopBarScaffold(
        titleContent = {
            Text(
                text = if (receive) "接收配置" else "发送到其他设备",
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
                .padding(bottom = 24.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            Spacer(Modifier.height(topPad - 20.dp))
            if (receive) {
                ReceiveContent(onApplied)
            } else {
                SendContent()
            }
        }
    }
}

@Composable
private fun ReceiveContent(onApplied: (String, String) -> Unit) {
    val context = LocalContext.current
    var round by remember { mutableIntStateOf(0) }
    var status by remember { mutableStateOf("等待连接…") }
    val pending by ConfigSync.pending.collectAsState()

    val qr = remember(round) {
        val address = ControlManager.get().getAddress(false)
        val host = address.removePrefix("http://").substringBefore(":").trimEnd('/')
        val port = RemoteServer.serverPort
        if (host.isEmpty() || host == "0.0.0.0") {
            null
        } else {
            val token = ConfigSync.newToken()
            val content = JSONObject()
                .put("type", "harbox-config-sync")
                .put("version", 1)
                .put("host", host)
                .put("port", port)
                .put("token", token)
                .toString()
            Triple(host, port, makeQrBitmap(content))
        }
    }

    SettingsCard(SettingsCardPosition.SINGLE) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 24.dp, horizontal = 16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            if (qr == null) {
                Text(
                    text = "没拿到本机局域网地址，确认已连 Wi-Fi 后重试",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                    textAlign = TextAlign.Center,
                )
            } else {
                Box(
                    modifier = Modifier
                        .background(Color.White)
                        .padding(12.dp),
                ) {
                    Image(
                        bitmap = qr.third.asImageBitmap(),
                        contentDescription = "接收配置二维码",
                        modifier = Modifier.size(240.dp),
                    )
                }
                Text(
                    text = "用另一台设备扫码同步",
                    style = MaterialTheme.typography.titleMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                Text(
                    text = "在另一台设备上打开本应用，进入 设置 > 多设备 > 发送到其他设备，扫这个二维码。两台设备需要连在同一个局域网。只同步使用中的订阅和 myMusic 自定义源，未使用列表、历史、收藏不同步。",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    textAlign = TextAlign.Center,
                )
                Text(
                    text = "本机地址 ${qr.first}:${qr.second}，$status",
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            Button(onClick = {
                ConfigSync.discardPending()
                status = "等待连接…"
                round++
            }) {
                Text("刷新二维码")
            }
        }
    }

    val current = pending
    if (current != null) {
        AVBoxAlertDialog(
            onDismissRequest = {
                ConfigSync.discardPending()
                status = "已取消，等待连接…"
                round++
            },
            title = { Text("收到配置") },
            text = {
                Text("对方发来：${current.summary}。确认后将覆盖本机当前使用的订阅和全部 myMusic 自定义源，未使用列表、历史、收藏不动。")
            },
            dismissButton = {
                TextButton(onClick = {
                    ConfigSync.discardPending()
                    status = "已取消，等待连接…"
                    round++
                }) {
                    Text("取消")
                }
            },
            confirmButton = {
                TextButton(onClick = {
                    val applied = ConfigSync.applyPending(context)
                    if (applied != null) {
                        onApplied(applied.first, applied.second)
                        status = "已同步完成"
                        Toast.makeText(context, "配置已同步", Toast.LENGTH_LONG).show()
                    } else {
                        status = "同步失败，等待连接…"
                    }
                    round++
                }) {
                    Text("确认覆盖")
                }
            },
        )
    }
}

@Composable
private fun SendContent() {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var status by remember { mutableStateOf("扫对方接收页的二维码") }
    var sending by remember { mutableStateOf(false) }
    var manual by remember { mutableStateOf("") }
    var hasPermission by remember {
        mutableStateOf(
            ContextCompat.checkSelfPermission(
                context, Manifest.permission.CAMERA,
            ) == PackageManager.PERMISSION_GRANTED,
        )
    }
    val permissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted ->
        hasPermission = granted
        if (!granted) status = "没给相机权限，可以在下面粘贴二维码内容发送"
    }
    LaunchedEffect(Unit) {
        if (!hasPermission) permissionLauncher.launch(Manifest.permission.CAMERA)
    }

    fun send(content: String) {
        if (sending) return
        val parsed = parseQrContent(content)
        if (parsed == null) {
            status = "二维码不对，请扫对方接收页的二维码"
            return
        }
        sending = true
        status = "正在发送…"
        scope.launch {
            val message = withContext(Dispatchers.IO) {
                try {
                    val body = ConfigSync.buildPayload(context)
                    ConfigSync.sendPayload(parsed.first, parsed.second, parsed.third, body)
                } catch (e: Throwable) {
                    "发送失败：" + (e.message ?: "打包出错")
                }
            }
            status = message
            sending = false
        }
    }

    SettingsCard(SettingsCardPosition.SINGLE) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 24.dp, horizontal = 16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            if (hasPermission) {
                QrScanView(
                    onResult = { send(it) },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(320.dp),
                )
            } else {
                Text(
                    text = "需要相机权限扫码",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                Button(onClick = { permissionLauncher.launch(Manifest.permission.CAMERA) }) {
                    Text("给相机权限")
                }
            }
            Text(
                text = status,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurface,
                textAlign = TextAlign.Center,
            )
            Text(
                text = "只同步使用中的订阅和 myMusic 自定义源，未使用列表、历史、收藏不同步。两台设备需要连在同一个局域网。",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center,
            )
            OutlinedTextField(
                value = manual,
                onValueChange = { manual = it },
                modifier = Modifier.fillMaxWidth(),
                label = { Text("或粘贴二维码内容") },
                singleLine = false,
            )
            Button(
                onClick = { send(manual.trim()) },
                enabled = !sending && manual.isNotBlank(),
            ) {
                Text("发送")
            }
        }
    }
}

private fun parseQrContent(content: String): Triple<String, Int, String>? {
    return try {
        val json = JSONObject(content)
        if (json.optString("type") != "harbox-config-sync") return null
        val host = json.optString("host", "")
        val port = json.optInt("port", 0)
        val token = json.optString("token", "")
        if (host.isEmpty() || port !in 1..65535 || token.isEmpty()) null
        else Triple(host, port, token)
    } catch (e: Throwable) {
        null
    }
}

private fun makeQrBitmap(content: String): Bitmap {
    val size = 640
    val matrix = MultiFormatWriter().encode(content, BarcodeFormat.QR_CODE, size, size)
    val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.RGB_565)
    for (x in 0 until size) {
        for (y in 0 until size) {
            bitmap.setPixel(x, y, if (matrix[x, y]) android.graphics.Color.BLACK else android.graphics.Color.WHITE)
        }
    }
    return bitmap
}
EOF57

mkdir -p "$(dirname avbox/app/src/main/java/com/github/avbox/osc/ui/page/QrScanView.kt)"
cat > avbox/app/src/main/java/com/github/avbox/osc/ui/page/QrScanView.kt <<'EOF57'
package com.github.avbox.osc.ui.page

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.ImageFormat
import android.graphics.SurfaceTexture
import android.hardware.camera2.CameraCaptureSession
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraDevice
import android.hardware.camera2.CameraManager
import android.hardware.camera2.CaptureRequest
import android.media.ImageReader
import android.os.Handler
import android.os.HandlerThread
import android.view.Surface
import android.view.TextureView
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.viewinterop.AndroidView
import com.github.avbox.osc.util.AppLog
import com.google.zxing.BinaryBitmap
import com.google.zxing.DecodeHintType
import com.google.zxing.MultiFormatReader
import com.google.zxing.PlanarYUVLuminanceSource
import com.google.zxing.common.HybridBinarizer
import java.util.concurrent.atomic.AtomicBoolean

// [57v1] 最小扫码：系统 Camera2 预览 + zxing 解码（无 CameraX 依赖）。
@SuppressLint("MissingPermission")
@Composable
fun QrScanView(
    onResult: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    val context = LocalContext.current
    val scanner = remember { QrScanner(context, onResult) }
    DisposableEffect(scanner) {
        onDispose { scanner.release() }
    }
    AndroidView(
        factory = { ctx ->
            TextureView(ctx).apply {
                surfaceTextureListener = object : TextureView.SurfaceTextureListener {
                    override fun onSurfaceTextureAvailable(
                        surface: SurfaceTexture,
                        width: Int,
                        height: Int,
                    ) {
                        scanner.start(surface)
                    }

                    override fun onSurfaceTextureSizeChanged(
                        surface: SurfaceTexture,
                        width: Int,
                        height: Int,
                    ) {
                    }

                    override fun onSurfaceTextureDestroyed(surface: SurfaceTexture): Boolean {
                        scanner.release()
                        return true
                    }

                    override fun onSurfaceTextureUpdated(surface: SurfaceTexture) {
                    }
                }
            }
        },
        modifier = modifier,
    )
}

private class QrScanner(
    private val context: Context,
    private val onResult: (String) -> Unit,
) {
    private var thread: HandlerThread? = null
    private var handler: Handler? = null
    private var camera: CameraDevice? = null
    private var session: CameraCaptureSession? = null
    private var reader: ImageReader? = null
    private val done = AtomicBoolean(false)
    private val released = AtomicBoolean(false)
    @Volatile
    private var lastDecodeAt = 0L

    @SuppressLint("MissingPermission")
    fun start(surfaceTexture: SurfaceTexture) {
        if (released.get() || thread != null) return
        val bgThread = HandlerThread("config-sync-scan").apply { start() }
        thread = bgThread
        val bgHandler = Handler(bgThread.looper)
        handler = bgHandler
        try {
            val manager = context.getSystemService(Context.CAMERA_SERVICE) as CameraManager
            val cameraId = manager.cameraIdList.firstOrNull { id ->
                manager.getCameraCharacteristics(id)
                    .get(CameraCharacteristics.LENS_FACING) == CameraCharacteristics.LENS_FACING_BACK
            } ?: manager.cameraIdList.firstOrNull() ?: return
            surfaceTexture.setDefaultBufferSize(PREVIEW_WIDTH, PREVIEW_HEIGHT)
            val previewSurface = Surface(surfaceTexture)
            val imageReader = ImageReader.newInstance(
                PREVIEW_WIDTH, PREVIEW_HEIGHT, ImageFormat.YUV_420_888, 2,
            )
            reader = imageReader
            imageReader.setOnImageAvailableListener({ r -> decodeFrame(r) }, bgHandler)
            manager.openCamera(cameraId, object : CameraDevice.StateCallback() {
                override fun onOpened(device: CameraDevice) {
                    camera = device
                    createSession(device, previewSurface, imageReader.surface, bgHandler)
                }

                override fun onDisconnected(device: CameraDevice) {
                    device.close()
                }

                override fun onError(device: CameraDevice, error: Int) {
                    AppLog.e("config-sync camera error $error")
                    device.close()
                }
            }, bgHandler)
        } catch (e: Throwable) {
            AppLog.e("config-sync camera start failed: " + e.message)
        }
    }

    private fun createSession(
        device: CameraDevice,
        previewSurface: Surface,
        readerSurface: Surface,
        bgHandler: Handler,
    ) {
        try {
            @Suppress("DEPRECATION")
            device.createCaptureSession(
                listOf(previewSurface, readerSurface),
                object : CameraCaptureSession.StateCallback() {
                    override fun onConfigured(captureSession: CameraCaptureSession) {
                        session = captureSession
                        try {
                            val request = device.createCaptureRequest(
                                CameraDevice.TEMPLATE_PREVIEW,
                            ).apply {
                                addTarget(previewSurface)
                                addTarget(readerSurface)
                                set(
                                    CaptureRequest.CONTROL_AF_MODE,
                                    CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE,
                                )
                            }.build()
                            captureSession.setRepeatingRequest(request, null, bgHandler)
                        } catch (e: Throwable) {
                            AppLog.e("config-sync preview failed: " + e.message)
                        }
                    }

                    override fun onConfigureFailed(captureSession: CameraCaptureSession) {
                        AppLog.e("config-sync session configure failed")
                    }
                },
                bgHandler,
            )
        } catch (e: Throwable) {
            AppLog.e("config-sync session failed: " + e.message)
        }
    }

    private fun decodeFrame(imageReader: ImageReader) {
        val image = try {
            imageReader.acquireLatestImage()
        } catch (e: Throwable) {
            null
        } ?: return
        try {
            if (done.get()) return
            val now = System.currentTimeMillis()
            if (now - lastDecodeAt < 300) return
            lastDecodeAt = now
            val plane = image.planes.firstOrNull() ?: return
            val width = image.width
            val height = image.height
            val rowStride = plane.rowStride
            val buffer = plane.buffer
            val data = ByteArray(width * height)
            if (rowStride == width) {
                buffer.get(data, 0, minOf(data.size, buffer.remaining()))
            } else {
                val row = ByteArray(rowStride)
                for (y in 0 until height) {
                    if (buffer.remaining() < rowStride) break
                    buffer.get(row, 0, rowStride)
                    System.arraycopy(row, 0, data, y * width, width)
                }
            }
            val source = PlanarYUVLuminanceSource(
                data, width, height, 0, 0, width, height, false,
            )
            val bitmap = BinaryBitmap(HybridBinarizer(source))
            val hints = mapOf(
                DecodeHintType.POSSIBLE_FORMATS to listOf(com.google.zxing.BarcodeFormat.QR_CODE),
                DecodeHintType.TRY_HARDER to true,
            )
            val result = try {
                MultiFormatReader().decode(bitmap, hints)
            } catch (e: Throwable) {
                null
            } ?: return
            val text = result.text ?: return
            if (done.compareAndSet(false, true)) {
                Handler(context.mainLooper).post { onResult(text) }
            }
        } finally {
            image.close()
        }
    }

    fun release() {
        if (!released.compareAndSet(false, true)) return
        try {
            session?.close()
        } catch (e: Throwable) {
            AppLog.e("config-sync session close failed: " + e.message)
        }
        try {
            camera?.close()
        } catch (e: Throwable) {
            AppLog.e("config-sync camera close failed: " + e.message)
        }
        try {
            reader?.close()
        } catch (e: Throwable) {
            AppLog.e("config-sync reader close failed: " + e.message)
        }
        thread?.quitSafely()
        session = null
        camera = null
        reader = null
        thread = null
        handler = null
    }

    private companion object {
        const val PREVIEW_WIDTH = 1280
        const val PREVIEW_HEIGHT = 720
    }
}
EOF57

mkdir -p "$(dirname avbox/app/src/main/res/drawable/ic_settings_receive.xml)"
cat > avbox/app/src/main/res/drawable/ic_settings_receive.xml <<'EOF57'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="960"
    android:viewportHeight="960">
    <group android:translateY="960">
        <path
            android:fillColor="#FF1F1F1F"
            android:pathData="M440,-840h80v360h-80zM480,-320L300,-500h360zM160,-200h640v-80H160z" />
    </group>
</vector>
EOF57

mkdir -p "$(dirname avbox/app/src/main/res/drawable/ic_settings_send.xml)"
cat > avbox/app/src/main/res/drawable/ic_settings_send.xml <<'EOF57'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="960"
    android:viewportHeight="960">
    <group android:translateY="960">
        <path
            android:fillColor="#FF1F1F1F"
            android:pathData="M440,-480h80v-360h-80zM480,-640L300,-460h360zM160,-200h640v-80H160z" />
    </group>
</vector>
EOF57

# 收尾断言：关键文件与标记在位
grep -q "config-sync" avbox/app/src/main/java/com/github/avbox/osc/server/ConfigSyncRequestProcess.kt
grep -q "多设备" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt
grep -q "ConfigSyncActivity" avbox/app/src/main/AndroidManifest.xml
echo "[57v1] 完成"

# === 57 v2 发送端自定义勾选同步内容（用户 2026-12-06 定）===
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v2] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v2]" in text and next((l.strip() for l in new.splitlines() if "[57v2]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v2] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

CS = "app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt"
PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"
AC = "app/src/main/java/com/github/avbox/osc/ui/ConfigSyncActivity.kt"

# Applied 结果类（未勾选的项为 null，接收端不动）
patch(CS,
"""    class Pending(val payload: JSONObject, val summary: String)
""",
"""    class Pending(val payload: JSONObject, val summary: String)

    // [57v2] 未勾选的项为 null，接收端不覆盖
    class Applied(val apiUrl: String?, val liveApiUrl: String?)

    // [57v2] 发送页逐个勾选用的自定义源信息（读 sources.json 元数据）
    class LxSourceInfo(val id: String, val name: String)

    fun listLxSources(context: Context): List<LxSourceInfo> {
        val file = File(context.filesDir, "lx-sources/sources.json")
        if (!file.isFile) return emptyList()
        return try {
            val array = JSONArray(file.readText(Charsets.UTF_8))
            (0 until array.length()).mapNotNull { i ->
                val item = array.optJSONObject(i) ?: return@mapNotNull null
                val id = item.optString("id", "")
                if (id.isEmpty()) null
                else LxSourceInfo(id, item.optString("name", "").ifEmpty { id })
            }
        } catch (e: Throwable) {
            AppLog.e("config-sync list lx failed: " + e.message)
            emptyList()
        }
    }
""", "ConfigSync Applied/LxSourceInfo")

# summaryOf：列明包里有哪些项
patch(CS,
"""    private fun summaryOf(payload: JSONObject): String {
        val vod = if (payload.optString("apiUrl", "").isEmpty()) "无" else "有"
        val liveUrl = payload.optString("liveApiUrl", "")
        val live = if (liveUrl.isEmpty()) "跟随点播" else "独立"
        val lx = try {
            JSONArray(payload.optJSONObject("lxSources")?.optString("metadata", "[]") ?: "[]").length()
        } catch (e: Throwable) {
            0
        }
        return "当前点播订阅：$vod · 当前直播订阅：$live · myMusic 自定义源 $lx 个"
    }
""",
"""    // [57v2] 只列包里实际带的项，接收弹窗照此确认
    private fun summaryOf(payload: JSONObject): String {
        val parts = ArrayList<String>()
        if (payload.has("apiUrl")) parts.add("当前点播订阅")
        if (payload.has("liveApiUrl")) parts.add("当前直播订阅")
        val lx = payload.optJSONObject("lxSources")
        if (lx != null) {
            val names = try {
                val array = JSONArray(lx.optString("metadata", "[]"))
                (0 until array.length()).mapNotNull {
                    array.optJSONObject(it)?.optString("name", "")?.ifEmpty { null }
                }
            } catch (e: Throwable) {
                emptyList()
            }
            val mode = if (lx.optString("mode", "replace") == "merge") "合并" else "整组覆盖"
            parts.add(
                if (names.isEmpty()) "myMusic 自定义源（$mode）"
                else "myMusic 自定义源（$mode）：" + names.joinToString("、"),
            )
        }
        return parts.joinToString(" · ")
    }
""", "ConfigSync summaryOf")

# validate：项可选，至少一项
patch(CS,
"""    private fun validate(payload: JSONObject): Boolean {
        if (payload.optInt("version", -1) != PAYLOAD_VERSION) return false
        if (payload.optString("apiUrl", "").length > MAX_ENTRY_CHARS) return false
        if (payload.optString("liveApiUrl", "").length > MAX_ENTRY_CHARS) return false
        val lx = payload.optJSONObject("lxSources") ?: return false
""",
"""    // [57v2] 勾选后项可选，至少带一项
    private fun validate(payload: JSONObject): Boolean {
        if (payload.optInt("version", -1) != PAYLOAD_VERSION) return false
        if (!payload.has("apiUrl") && !payload.has("liveApiUrl") &&
            !payload.has("lxSources")
        ) return false
        if (payload.optString("apiUrl", "").length > MAX_ENTRY_CHARS) return false
        if (payload.optString("liveApiUrl", "").length > MAX_ENTRY_CHARS) return false
        val lx = payload.optJSONObject("lxSources") ?: return true
        val mode = lx.optString("mode", "replace")
        if (mode != "replace" && mode != "merge") return false
""", "ConfigSync validate")

# buildPayload：按勾选组装
patch(CS,
"""    /** 发送端打包：只带使用中的点播/直播订阅地址 + lx-sources 目录（元数据/脚本/墓碑），未使用列表不带。 */
    fun buildPayload(context: Context): String {
        val lxDir = File(context.filesDir, "lx-sources")
        val metadata = File(lxDir, "sources.json").takeIf { it.isFile }
            ?.readText(Charsets.UTF_8) ?: "[]"
        val deleted = File(lxDir, "deleted.json").takeIf { it.isFile }
            ?.readText(Charsets.UTF_8) ?: ""
        val scripts = JSONObject()
        lxDir.listFiles()
            ?.filter { it.isFile && scriptNameRegex.matches(it.name) }
            ?.sortedBy { it.name }
            ?.take(MAX_LX_SCRIPTS)
            ?.forEach { scripts.put(it.name, it.readText(Charsets.UTF_8)) }
        val lx = JSONObject()
            .put("metadata", metadata)
            .put("deleted", deleted)
            .put("scripts", scripts)
        return JSONObject()
            .put("version", PAYLOAD_VERSION)
            .put("apiUrl", KV.get(KVKeys.API_URL, ""))
            .put("liveApiUrl", KV.get(KVKeys.LIVE_API_URL, ""))
            .put("lxSources", lx)
            .toString()
    }
""",
"""    /**
     * [57v2] 发送端按勾选打包：未勾选的项不带。
     * lxIds 为 null 表示不带自定义源；全选时整组覆盖（带墓碑），
     * 部分选时合并（只带选中源的元数据与脚本）。
     */
    fun buildPayload(
        context: Context,
        includeVod: Boolean,
        includeLive: Boolean,
        lxIds: Set<String>?,
    ): String {
        val payload = JSONObject().put("version", PAYLOAD_VERSION)
        if (includeVod) payload.put("apiUrl", KV.get(KVKeys.API_URL, ""))
        if (includeLive) payload.put("liveApiUrl", KV.get(KVKeys.LIVE_API_URL, ""))
        if (lxIds != null) {
            val lxDir = File(context.filesDir, "lx-sources")
            val all = try {
                JSONArray(
                    File(lxDir, "sources.json").takeIf { it.isFile }
                        ?.readText(Charsets.UTF_8) ?: "[]",
                )
            } catch (e: Throwable) {
                JSONArray()
            }
            val allIds = (0 until all.length()).mapNotNull {
                all.optJSONObject(it)?.optString("id", "")?.ifEmpty { null }
            }.toSet()
            val replace = lxIds.containsAll(allIds)
            val metadata = JSONArray()
            val scripts = JSONObject()
            for (i in 0 until all.length()) {
                val item = all.optJSONObject(i) ?: continue
                val id = item.optString("id", "")
                if (id.isEmpty() || id !in lxIds) continue
                metadata.put(item)
                val hash = item.optString("scriptHash", "")
                val script = File(lxDir, "$id-$hash.js")
                if (script.isFile && scriptNameRegex.matches(script.name)) {
                    scripts.put(script.name, script.readText(Charsets.UTF_8))
                }
            }
            val lx = JSONObject()
                .put("mode", if (replace) "replace" else "merge")
                .put("metadata", metadata.toString())
                .put("scripts", scripts)
            if (replace) {
                lx.put(
                    "deleted",
                    File(lxDir, "deleted.json").takeIf { it.isFile }
                        ?.readText(Charsets.UTF_8) ?: "",
                )
            }
            payload.put("lxSources", lx)
        }
        return payload.toString()
    }
""", "ConfigSync buildPayload")

# applyPending：只覆盖包里有的项
patch(CS,
"""    /**
     * 确认后覆盖订阅与自定义源。返回 (apiUrl, liveApiUrl)，
     * 由调用方走 AppBootstrap/ConfigRepository 切换生效。
     */
    fun applyPending(context: Context): Pair<String, String>? {
        val pending = _pending.value ?: return null
        val payload = pending.payload
        if (!validate(payload)) {
            _pending.value = null
            return null
        }
        val apiUrl = payload.optString("apiUrl", "")
        val liveApiUrl = payload.optString("liveApiUrl", "")
        ensureInSubscribeList(KVKeys.SUBSCRIBE_LIST, apiUrl)
        ensureInSubscribeList(KVKeys.LIVE_SUBSCRIBE_LIST, liveApiUrl)
        KV.put(KVKeys.API_URL, apiUrl)
        KV.put(KVKeys.LIVE_API_URL, liveApiUrl)
        applyLxSources(context, payload.optJSONObject("lxSources"))
        _pending.value = null
        return apiUrl to liveApiUrl
    }
""",
"""    /**
     * [57v2] 确认后只覆盖包里有的项，未勾选的不动。
     * 返回 Applied（未带的项为 null），由调用方切换生效。
     */
    fun applyPending(context: Context): Applied? {
        val pending = _pending.value ?: return null
        val payload = pending.payload
        if (!validate(payload)) {
            _pending.value = null
            return null
        }
        var apiUrl: String? = null
        var liveApiUrl: String? = null
        if (payload.has("apiUrl")) {
            apiUrl = payload.optString("apiUrl", "")
            ensureInSubscribeList(KVKeys.SUBSCRIBE_LIST, apiUrl)
            KV.put(KVKeys.API_URL, apiUrl)
        }
        if (payload.has("liveApiUrl")) {
            liveApiUrl = payload.optString("liveApiUrl", "")
            ensureInSubscribeList(KVKeys.LIVE_SUBSCRIBE_LIST, liveApiUrl)
            KV.put(KVKeys.LIVE_API_URL, liveApiUrl)
        }
        if (payload.has("lxSources")) {
            applyLxSources(context, payload.optJSONObject("lxSources"))
        }
        _pending.value = null
        return Applied(apiUrl, liveApiUrl)
    }
""", "ConfigSync applyPending")

# applyLxSources：merge 只合并选中源，replace 整组覆盖
patch(CS,
"""    private fun applyLxSources(context: Context, lx: JSONObject?) {
        if (lx == null) return
        val dir = File(context.filesDir, "lx-sources")
        dir.mkdirs()
        val scripts = lx.optJSONObject("scripts") ?: JSONObject()
        val keep = HashSet<String>()
        val names = scripts.keys()
        while (names.hasNext()) {
            val name = names.next()
            if (!scriptNameRegex.matches(name)) continue
            keep.add(name)
            writeFileAtomic(File(dir, name), scripts.optString(name, ""))
        }
        dir.listFiles()
            ?.filter { it.isFile && scriptNameRegex.matches(it.name) && it.name !in keep }
            ?.forEach { it.delete() }
        writeFileAtomic(File(dir, "sources.json"), lx.optString("metadata", "[]"))
        val deleted = lx.optString("deleted", "")
        val deletedFile = File(dir, "deleted.json")
        if (deleted.isEmpty()) {
            deletedFile.delete()
        } else {
            writeFileAtomic(deletedFile, deleted)
        }
    }
""",
"""    // [57v2] replace 整组覆盖；merge 只合并包里的源，接收端其他源保留
    private fun applyLxSources(context: Context, lx: JSONObject?) {
        if (lx == null) return
        val dir = File(context.filesDir, "lx-sources")
        dir.mkdirs()
        val merge = lx.optString("mode", "replace") == "merge"
        val scripts = lx.optJSONObject("scripts") ?: JSONObject()
        val keep = HashSet<String>()
        val names = scripts.keys()
        while (names.hasNext()) {
            val name = names.next()
            if (!scriptNameRegex.matches(name)) continue
            keep.add(name)
            writeFileAtomic(File(dir, name), scripts.optString(name, ""))
        }
        if (!merge) {
            dir.listFiles()
                ?.filter { it.isFile && scriptNameRegex.matches(it.name) && it.name !in keep }
                ?.forEach { it.delete() }
            writeFileAtomic(File(dir, "sources.json"), lx.optString("metadata", "[]"))
            val deleted = lx.optString("deleted", "")
            val deletedFile = File(dir, "deleted.json")
            if (deleted.isEmpty()) {
                deletedFile.delete()
            } else {
                writeFileAtomic(deletedFile, deleted)
            }
            return
        }
        val incoming = try {
            JSONArray(lx.optString("metadata", "[]"))
        } catch (e: Throwable) {
            JSONArray()
        }
        val incomingIds = (0 until incoming.length()).mapNotNull {
            incoming.optJSONObject(it)?.optString("id", "")?.ifEmpty { null }
        }.toSet()
        val merged = JSONArray()
        val existingFile = File(dir, "sources.json")
        val existing = try {
            if (existingFile.isFile) JSONArray(existingFile.readText(Charsets.UTF_8))
            else JSONArray()
        } catch (e: Throwable) {
            JSONArray()
        }
        for (i in 0 until existing.length()) {
            val item = existing.optJSONObject(i) ?: continue
            if (item.optString("id", "") !in incomingIds) merged.put(item)
        }
        for (i in 0 until incoming.length()) {
            incoming.optJSONObject(i)?.let { merged.put(it) }
        }
        writeFileAtomic(existingFile, merged.toString())
    }
""", "ConfigSync applyLxSources")

# 页面 import：Row / Checkbox
patch(PG,
"import androidx.compose.foundation.layout.Column\n",
"import androidx.compose.foundation.layout.Column\n"
"import androidx.compose.foundation.layout.Row // [57v2]\n",
"ConfigSyncPage Row import")
patch(PG,
"import androidx.compose.material3.Button\n",
"import androidx.compose.material3.Button\n"
"import androidx.compose.material3.Checkbox // [57v2]\n",
"ConfigSyncPage Checkbox import")

# 回调类型改可空
patch(PG,
"    onApplied: (apiUrl: String, liveApiUrl: String) -> Unit,\n",
"    onApplied: (apiUrl: String?, liveApiUrl: String?) -> Unit, // [57v2]\n",
"ConfigSyncPage onApplied 类型")
patch(PG,
"private fun ReceiveContent(onApplied: (String, String) -> Unit) {\n",
"private fun ReceiveContent(onApplied: (String?, String?) -> Unit) { // [57v2]\n",
"ConfigSyncPage ReceiveContent 类型")
patch(PG,
"                        onApplied(applied.first, applied.second)\n",
"                        onApplied(applied.apiUrl, applied.liveApiUrl) // [57v2]\n",
"ConfigSyncPage onApplied 调用")
patch(PG,
"""                Text("对方发来：${current.summary}。确认后将覆盖本机当前使用的订阅和全部 myMusic 自定义源，未使用列表、历史、收藏不动。")
""",
"""                Text("对方发来：${current.summary}。确认后只覆盖上面列出的项，未列出的、未使用列表、历史、收藏都不动。") // [57v2]
""",
"ConfigSyncPage 接收弹窗文案")

# 发送页勾选状态
patch(PG,
"""    var manual by remember { mutableStateOf("") }
""",
"""    var manual by remember { mutableStateOf("") }
    // [57v2] 自定义勾选：默认全选，至少选一项
    var includeVod by remember { mutableStateOf(true) }
    var includeLive by remember { mutableStateOf(true) }
    val lxSources = remember { ConfigSync.listLxSources(context) }
    var selectedLx by remember { mutableStateOf(lxSources.map { it.id }.toSet()) }
    val canSend = includeVod || includeLive || selectedLx.isNotEmpty()
""",
"ConfigSyncPage 勾选状态")
patch(PG,
"""    fun send(content: String) {
        if (sending) return
""",
"""    fun send(content: String) {
        if (sending) return
        if (!canSend) { // [57v2]
            status = "至少勾选一项再发送"
            return
        }
""",
"ConfigSyncPage send 守卫")
patch(PG,
"                    val body = ConfigSync.buildPayload(context)\n",
"""                    val body = ConfigSync.buildPayload( // [57v2]
                        context,
                        includeVod,
                        includeLive,
                        if (selectedLx.isEmpty()) null else selectedLx,
                    )
""",
"ConfigSyncPage buildPayload 调用")

# 勾选 UI（扫码区上方）
patch(PG,
"""            if (hasPermission) {
                QrScanView(
""",
"""            // [57v2] 自定义勾选同步内容
            Column(modifier = Modifier.fillMaxWidth()) {
                Text(
                    text = "同步内容（自定义勾选）",
                    style = MaterialTheme.typography.titleSmall,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Checkbox(
                        checked = includeVod,
                        onCheckedChange = { includeVod = it },
                    )
                    Text(
                        text = "当前点播订阅",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurface,
                    )
                }
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Checkbox(
                        checked = includeLive,
                        onCheckedChange = { includeLive = it },
                    )
                    Text(
                        text = "当前直播订阅",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurface,
                    )
                }
                if (lxSources.isEmpty()) {
                    Text(
                        text = "myMusic 自定义源：无",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                } else {
                    lxSources.forEach { source ->
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Checkbox(
                                checked = source.id in selectedLx,
                                onCheckedChange = { checked ->
                                    selectedLx = if (checked) {
                                        selectedLx + source.id
                                    } else {
                                        selectedLx - source.id
                                    }
                                },
                            )
                            Text(
                                text = "自定义源：" + source.name,
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSurface,
                            )
                        }
                    }
                }
                if (!canSend) {
                    Text(
                        text = "至少勾选一项才能发送",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.error,
                    )
                }
            }
            if (hasPermission) {
                QrScanView(
""",
"ConfigSyncPage 勾选 UI")
patch(PG,
"                enabled = !sending && manual.isNotBlank(),\n",
"                enabled = !sending && manual.isNotBlank() && canSend, // [57v2]\n",
"ConfigSyncPage 发送按钮")

# Activity：未勾选不切换
patch(AC,
"""                        onApplied = { apiUrl, liveApiUrl ->
                            if (apiUrl.isNotEmpty()) {
                                AppBootstrap.switchVodSubscription(apiUrl)
                            }
                            ConfigRepository.switchLiveSource(liveApiUrl)
                        },
""",
"""                        onApplied = { apiUrl, liveApiUrl -> // [57v2] 未勾选不切换
                            if (!apiUrl.isNullOrEmpty()) {
                                AppBootstrap.switchVodSubscription(apiUrl)
                            }
                            if (liveApiUrl != null) {
                                ConfigRepository.switchLiveSource(liveApiUrl)
                            }
                        },
""",
"ConfigSyncActivity onApplied")

print("[57v2] 补丁完成")
PYEOF
grep -q "57v2" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "57v2" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v2] 完成"

# === 57 v3 发送页自定义输入链接/脚本（用户 2026-12-06 定）===
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v3] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v3]" in text and next((l.strip() for l in new.splitlines() if "[57v3]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v3] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

CS = "app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt"
PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"
AC = "app/src/main/java/com/github/avbox/osc/ui/ConfigSyncActivity.kt"

patch(CS,
"import java.security.SecureRandom\n",
"import java.security.MessageDigest // [57v3]\n"
"import java.security.SecureRandom\n"
"import java.util.UUID // [57v3]\n",
"ConfigSync import")

patch(CS,
"    class Applied(val apiUrl: String?, val liveApiUrl: String?)\n",
"    class Applied(val apiUrl: String?, val liveApiUrl: String?, val lxUrl: String?) // [57v3]\n",
"ConfigSync Applied")

# summaryOf 加自定义项
patch(CS,
"""        return parts.joinToString(" · ")
""",
"""        // [57v3] 自定义输入项在弹窗里列明
        if (payload.has("customApiUrl")) parts.add("自定义点播链接")
        if (payload.has("customLiveApiUrl")) parts.add("自定义直播链接")
        if (payload.has("customLxUrl")) parts.add("myMusic 源链接（确认后下载导入）")
        if (payload.has("customLxScript")) {
            parts.add("myMusic 脚本：" + payload.optString("customLxScriptName", "未命名"))
        }
        return parts.joinToString(" · ")
""",
"ConfigSync summaryOf 自定义")

# validate 加自定义校验
patch(CS,
"""        if (!payload.has("apiUrl") && !payload.has("liveApiUrl") &&
            !payload.has("lxSources")
        ) return false
""",
"""        if (!payload.has("apiUrl") && !payload.has("liveApiUrl") &&
            !payload.has("lxSources") && !payload.has("customApiUrl") &&
            !payload.has("customLiveApiUrl") && !payload.has("customLxUrl") &&
            !payload.has("customLxScript")
        ) return false
        // [57v3] 自定义链接须 http/https，脚本不超 2MB
        for (key in listOf("customApiUrl", "customLiveApiUrl", "customLxUrl")) {
            val value = payload.optString(key, "")
            if (payload.has(key) && !isHttpUrl(value)) return false
        }
        if (payload.has("customLxScript")) {
            val script = payload.optString("customLxScript", "")
            if (script.isBlank() || script.length > MAX_SCRIPT_CHARS) return false
            if (payload.optString("customLxScriptName", "").length > 100) return false
        }
""",
"ConfigSync validate 自定义")

# buildPayload 加自定义参数
patch(CS,
"""    fun buildPayload(
        context: Context,
        includeVod: Boolean,
        includeLive: Boolean,
        lxIds: Set<String>?,
    ): String {
""",
"""    fun buildPayload(
        context: Context,
        includeVod: Boolean,
        includeLive: Boolean,
        lxIds: Set<String>?,
        // [57v3] 自定义输入，空字符串不带
        customApiUrl: String = "",
        customLiveApiUrl: String = "",
        customLxUrl: String = "",
        customLxScriptName: String = "",
        customLxScript: String = "",
    ): String {
""",
"ConfigSync buildPayload 签名")
patch(CS,
"""            payload.put("lxSources", lx)
        }
        return payload.toString()
""",
"""            payload.put("lxSources", lx)
        }
        // [57v3] 自定义输入填了才带
        if (customApiUrl.isNotBlank()) payload.put("customApiUrl", customApiUrl.trim())
        if (customLiveApiUrl.isNotBlank()) {
            payload.put("customLiveApiUrl", customLiveApiUrl.trim())
        }
        if (customLxUrl.isNotBlank()) payload.put("customLxUrl", customLxUrl.trim())
        if (customLxScript.isNotBlank()) {
            payload.put("customLxScriptName", customLxScriptName.trim().ifEmpty { "自定义脚本" })
            payload.put("customLxScript", customLxScript)
        }
        return payload.toString()
""",
"ConfigSync buildPayload 自定义")

# applyPending：自定义链接覆盖订阅、脚本落盘、lxUrl 交调用方导入
patch(CS,
"""        if (payload.has("lxSources")) {
            applyLxSources(context, payload.optJSONObject("lxSources"))
        }
        _pending.value = null
        return Applied(apiUrl, liveApiUrl)
""",
"""        if (payload.has("lxSources")) {
            applyLxSources(context, payload.optJSONObject("lxSources"))
        }
        // [57v3] 自定义链接确认后切换为该订阅（优先于勾选的当前订阅）
        if (payload.has("customApiUrl")) {
            apiUrl = payload.optString("customApiUrl", "")
            ensureInSubscribeList(KVKeys.SUBSCRIBE_LIST, apiUrl)
            KV.put(KVKeys.API_URL, apiUrl)
        }
        if (payload.has("customLiveApiUrl")) {
            liveApiUrl = payload.optString("customLiveApiUrl", "")
            ensureInSubscribeList(KVKeys.LIVE_SUBSCRIBE_LIST, liveApiUrl)
            KV.put(KVKeys.LIVE_API_URL, liveApiUrl)
        }
        if (payload.has("customLxScript")) {
            applyCustomLxScript(
                context,
                payload.optString("customLxScriptName", "").ifEmpty { "自定义脚本" },
                payload.optString("customLxScript", ""),
            )
        }
        val lxUrl = payload.optString("customLxUrl", "").ifEmpty { null }
        _pending.value = null
        return Applied(apiUrl, liveApiUrl, lxUrl)
""",
"ConfigSync applyPending 自定义")

# 辅助函数：链接校验 + 脚本落盘（id/hash 照 LxSourceStore 规则）
patch(CS,
"""    /** 当前订阅不在接收端列表里时补一条（接收端未使用列表原样保留，不被覆盖）。 */
""",
"""    // [57v3] 自定义链接校验（发送页与接收端共用）
    fun isHttpUrl(value: String): Boolean {
        val url = value.trim()
        return (url.startsWith("http://") || url.startsWith("https://")) &&
            url.length in 8..MAX_ENTRY_CHARS && !url.contains(' ') &&
            !url.contains('\\n')
    }

    /**
     * [57v3] 粘贴脚本按 lx-sources 格式落盘：id = lx_ + UUID 去横线，
     * 脚本文件 <id>-<sha256>.js，元数据并入 sources.json（同 hash 更新名称，
     * 上限 12 个，满了且是新脚本则跳过）。
     */
    private fun applyCustomLxScript(context: Context, name: String, script: String) {
        if (script.isBlank() || script.length > MAX_SCRIPT_CHARS) return
        val dir = File(context.filesDir, "lx-sources")
        dir.mkdirs()
        val hash = MessageDigest.getInstance("SHA-256")
            .digest(script.toByteArray(Charsets.UTF_8))
            .joinToString("") { "%02x".format(it) }
        val metadataFile = File(dir, "sources.json")
        val existing = try {
            if (metadataFile.isFile) JSONArray(metadataFile.readText(Charsets.UTF_8))
            else JSONArray()
        } catch (e: Throwable) {
            JSONArray()
        }
        val now = System.currentTimeMillis()
        var found = false
        val merged = JSONArray()
        for (i in 0 until existing.length()) {
            val item = existing.optJSONObject(i) ?: continue
            if (item.optString("scriptHash", "") == hash) {
                found = true
                item.put("name", name)
                item.put("updatedAt", now)
            }
            merged.put(item)
        }
        if (!found) {
            if (merged.length() >= MAX_LX_SCRIPTS) {
                AppLog.e("config-sync custom lx script skipped: full")
                return
            }
            val id = "lx_" + UUID.randomUUID().toString().replace("-", "")
            writeFileAtomic(File(dir, "$id-$hash.js"), script)
            merged.put(
                JSONObject()
                    .put("id", id)
                    .put("name", name)
                    .put("description", "")
                    .put("version", "")
                    .put("author", "")
                    .put("homepage", "")
                    .put("sourceUrl", "")
                    .put("scriptHash", hash)
                    .put("enabled", true)
                    .put("importedAt", now)
                    .put("updatedAt", now)
                    .put("capabilities", JSONObject())
                    .put("desktop", false),
            )
        } else {
            val id = (0 until merged.length()).firstNotNullOfOrNull {
                merged.optJSONObject(it)
                    ?.takeIf { item -> item.optString("scriptHash", "") == hash }
                    ?.optString("id", "")
            } ?: return
            writeFileAtomic(File(dir, "$id-$hash.js"), script)
        }
        writeFileAtomic(metadataFile, merged.toString())
    }

    /** 当前订阅不在接收端列表里时补一条（接收端未使用列表原样保留，不被覆盖）。 */
""",
"ConfigSync 自定义辅助")

# 页面回调加 lxUrl
patch(PG,
"    onApplied: (apiUrl: String?, liveApiUrl: String?) -> Unit, // [57v2]\n",
"    onApplied: (apiUrl: String?, liveApiUrl: String?, lxUrl: String?) -> Unit, // [57v3]\n",
"ConfigSyncPage onApplied 类型 v3")
patch(PG,
"private fun ReceiveContent(onApplied: (String?, String?) -> Unit) { // [57v2]\n",
"private fun ReceiveContent(onApplied: (String?, String?, String?) -> Unit) { // [57v3]\n",
"ConfigSyncPage ReceiveContent 类型 v3")
patch(PG,
"                        onApplied(applied.apiUrl, applied.liveApiUrl) // [57v2]\n",
"                        onApplied(applied.apiUrl, applied.liveApiUrl, applied.lxUrl) // [57v3]\n",
"ConfigSyncPage onApplied 调用 v3")

# 发送页自定义输入状态与校验
patch(PG,
"""    val canSend = includeVod || includeLive || selectedLx.isNotEmpty()
""",
"""    // [57v3] 自定义输入：填了才带，可与勾选叠加
    var customApiUrl by remember { mutableStateOf("") }
    var customLiveApiUrl by remember { mutableStateOf("") }
    var customLxUrl by remember { mutableStateOf("") }
    var customLxScriptName by remember { mutableStateOf("") }
    var customLxScript by remember { mutableStateOf("") }
    val hasCustom = customApiUrl.isNotBlank() || customLiveApiUrl.isNotBlank() ||
        customLxUrl.isNotBlank() || customLxScript.isNotBlank()
    val canSend = includeVod || includeLive || selectedLx.isNotEmpty() || hasCustom
    fun customError(): String? {
        if (customApiUrl.isNotBlank() && !ConfigSync.isHttpUrl(customApiUrl)) {
            return "自定义点播链接须以 http:// 或 https:// 开头"
        }
        if (customLiveApiUrl.isNotBlank() && !ConfigSync.isHttpUrl(customLiveApiUrl)) {
            return "自定义直播链接须以 http:// 或 https:// 开头"
        }
        if (customLxUrl.isNotBlank() && !ConfigSync.isHttpUrl(customLxUrl)) {
            return "myMusic 源链接须以 http:// 或 https:// 开头"
        }
        if (customLxScript.length > 2 * 1024 * 1024) return "脚本超过 2MB，不能发送"
        return null
    }
""",
"ConfigSyncPage 自定义状态")
patch(PG,
"""        if (!canSend) { // [57v2]
            status = "至少勾选一项再发送"
            return
        }
""",
"""        if (!canSend) { // [57v3]
            status = "至少勾选一项或填一项自定义再发送"
            return
        }
        val error = customError()
        if (error != null) {
            status = error
            return
        }
""",
"ConfigSyncPage send 校验 v3")
patch(PG,
"""                    val body = ConfigSync.buildPayload( // [57v2]
                        context,
                        includeVod,
                        includeLive,
                        if (selectedLx.isEmpty()) null else selectedLx,
                    )
""",
"""                    val body = ConfigSync.buildPayload( // [57v3]
                        context,
                        includeVod,
                        includeLive,
                        if (selectedLx.isEmpty()) null else selectedLx,
                        customApiUrl,
                        customLiveApiUrl,
                        customLxUrl,
                        customLxScriptName,
                        customLxScript,
                    )
""",
"ConfigSyncPage buildPayload 调用 v3")
patch(PG,
"""                if (!canSend) {
                    Text(
                        text = "至少勾选一项才能发送",
""",
"""                if (!canSend) {
                    Text(
                        text = "至少勾选一项或填一项自定义才能发送", // [57v3]
""",
"ConfigSyncPage 至少一项文案 v3")

# 自定义输入 UI（勾选区下、扫码区上）
patch(PG,
"""            if (hasPermission) {
                QrScanView(
""",
"""            // [57v3] 自定义输入链接/脚本，填了才带
            Column(
                modifier = Modifier.fillMaxWidth(),
                verticalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                Text(
                    text = "自定义输入（填了才带，可与勾选叠加）",
                    style = MaterialTheme.typography.titleSmall,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                OutlinedTextField(
                    value = customApiUrl,
                    onValueChange = { customApiUrl = it },
                    modifier = Modifier.fillMaxWidth(),
                    label = { Text("自定义点播订阅链接") },
                    singleLine = true,
                )
                OutlinedTextField(
                    value = customLiveApiUrl,
                    onValueChange = { customLiveApiUrl = it },
                    modifier = Modifier.fillMaxWidth(),
                    label = { Text("自定义直播订阅链接") },
                    singleLine = true,
                )
                OutlinedTextField(
                    value = customLxUrl,
                    onValueChange = { customLxUrl = it },
                    modifier = Modifier.fillMaxWidth(),
                    label = { Text("myMusic 源链接") },
                    singleLine = true,
                )
                OutlinedTextField(
                    value = customLxScriptName,
                    onValueChange = { customLxScriptName = it },
                    modifier = Modifier.fillMaxWidth(),
                    label = { Text("myMusic 脚本名称") },
                    singleLine = true,
                )
                OutlinedTextField(
                    value = customLxScript,
                    onValueChange = { customLxScript = it },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(160.dp),
                    label = { Text("myMusic 脚本（粘贴）") },
                    singleLine = false,
                )
            }
            if (hasPermission) {
                QrScanView(
""",
"ConfigSyncPage 自定义输入 UI")

# Activity：lxUrl 走 myMusic 现成 importOnline 导入
patch(AC,
"import com.github.avbox.osc.ui.theme.enableTransparentEdgeToEdge\n",
"import com.github.avbox.osc.ui.theme.enableTransparentEdgeToEdge\n"
"import com.github.mytv.music.data.lx.LxSources // [57v3][57v21]\n"
"import kotlinx.coroutines.CoroutineScope // [57v3]\n"
"import kotlinx.coroutines.Dispatchers // [57v3]\n"
"import kotlinx.coroutines.launch // [57v3]\n",
"ConfigSyncActivity import v3")
patch(AC,
"""                        onApplied = { apiUrl, liveApiUrl -> // [57v2] 未勾选不切换
                            if (!apiUrl.isNullOrEmpty()) {
                                AppBootstrap.switchVodSubscription(apiUrl)
                            }
                            if (liveApiUrl != null) {
                                ConfigRepository.switchLiveSource(liveApiUrl)
                            }
                        },
""",
"""                        onApplied = { apiUrl, liveApiUrl, lxUrl -> // [57v3]
                            if (!apiUrl.isNullOrEmpty()) {
                                AppBootstrap.switchVodSubscription(apiUrl)
                            }
                            if (liveApiUrl != null) {
                                ConfigRepository.switchLiveSource(liveApiUrl)
                            }
                            if (!lxUrl.isNullOrEmpty()) {
                                // myMusic 现成 URL 导入入口
                                CoroutineScope(Dispatchers.IO).launch {
                                    runCatching {
                                        LxSources.attach(applicationContext)
                                        LxSources.importOnline(lxUrl)
                                    }
                                }
                            }
                        },
""",
"ConfigSyncActivity onApplied v3")

print("[57v3] 补丁完成")
PYEOF
grep -q "57v3" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "57v3" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q "57v3" avbox/app/src/main/java/com/github/avbox/osc/ui/ConfigSyncActivity.kt
echo "[57v3] 完成"

# === 57 v4 发送流程改序 + 接收页地址兜底（用户 2026-12-06 定）===
# 发送：首屏只留扫码区 + 粘贴二维码内容兜底；扫码成功或粘贴确认后
# 弹出同步内容选择（勾选 + 自定义输入），点“发送”才发，取消回扫码。
# 接收：ControlManager 拿不到地址时枚举 NetworkInterface 兜底
# （wlan/ap/热点接口的 IPv4 私有地址），纯移动数据无局域网时提示
# 连同一 Wi-Fi 或开热点让对方连。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v4] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v4]" in text and next((l.strip() for l in new.splitlines() if "[57v4]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v4] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

# import：key（扫码器重挂）+ 网络接口枚举
patch(PG,
"import androidx.compose.runtime.getValue\n",
"import androidx.compose.runtime.getValue\n"
"import androidx.compose.runtime.key // [57v4]\n",
"ConfigSyncPage key import")
patch(PG,
"import kotlinx.coroutines.Dispatchers\n",
"import java.net.Inet4Address // [57v4]\n"
"import java.net.NetworkInterface // [57v4]\n"
"import kotlinx.coroutines.Dispatchers\n",
"ConfigSyncPage 网络 import")

# 接收页地址兜底
patch(PG,
"""        val address = ControlManager.get().getAddress(false)
        val host = address.removePrefix("http://").substringBefore(":").trimEnd('/')
""",
"""        val address = ControlManager.get().getAddress(false)
        val hostFromServer = address.removePrefix("http://").substringBefore(":").trimEnd('/')
        // [57v4] 服务器地址拿不到时枚举网络接口兜底（Wi-Fi/热点）
        val host = if (hostFromServer.isNotEmpty() && hostFromServer != "0.0.0.0") {
            hostFromServer
        } else {
            localLanHost() ?: ""
        }
""",
"ConfigSyncPage 接收地址兜底")
patch(PG,
"""                    text = "没拿到本机局域网地址，确认已连 Wi-Fi 后重试",
""",
"""                    text = "没拿到本机局域网地址。两台设备需连同一 Wi-Fi，或在本机开热点让对方连上后重试", // [57v4]
""",
"ConfigSyncPage 无地址文案")

# 地址枚举辅助（wlan/ap/热点优先，IPv4 私有地址）
patch(PG,
"""private fun parseQrContent(content: String): Triple<String, Int, String>? {
""",
"""// [57v4] 枚举本机局域网 IPv4：wlan/ap/热点接口优先，只认私有地址。
private fun localLanHost(): String? {
    return try {
        val candidates = mutableListOf<Pair<Int, String>>()
        val interfaces = NetworkInterface.getNetworkInterfaces() ?: return null
        for (networkInterface in interfaces) {
            if (!networkInterface.isUp || networkInterface.isLoopback) continue
            val name = networkInterface.name.lowercase()
            val priority = when {
                name.startsWith("wlan") -> 0
                name.startsWith("ap") || name.contains("softap") ||
                    name.contains("hotspot") -> 1
                name.startsWith("eth") -> 2
                else -> 3
            }
            for (address in networkInterface.inetAddresses) {
                if (address !is Inet4Address || address.isLoopbackAddress) continue
                val host = address.hostAddress ?: continue
                if (!isPrivateIpv4(host)) continue
                candidates.add(priority to host)
            }
        }
        candidates.minByOrNull { it.first }?.second
    } catch (e: Throwable) {
        null
    }
}

private fun isPrivateIpv4(host: String): Boolean {
    val parts = host.split(".").mapNotNull { it.toIntOrNull() }
    if (parts.size != 4) return false
    return parts[0] == 10 ||
        (parts[0] == 172 && parts[1] in 16..31) ||
        (parts[0] == 192 && parts[1] == 168)
}

private fun parseQrContent(content: String): Triple<String, Int, String>? {
""",
"ConfigSyncPage 地址枚举辅助")

# 发送页状态：已扫内容 + 扫码轮次（取消/发送后重挂扫码器）
patch(PG,
"""    var manual by remember { mutableStateOf("") }
""",
"""    var manual by remember { mutableStateOf("") }
    // [57v4] 先扫码，扫完再弹出同步内容选择
    var scanned by remember { mutableStateOf<String?>(null) }
    var scanRound by remember { mutableIntStateOf(0) }
""",
"ConfigSyncPage 扫码状态")

# 扫码/粘贴只登记不直发
patch(PG,
"""    fun send(content: String) {
""",
"""    // [57v4] 扫码成功或粘贴确认后先登记，弹窗选完内容再发送
    fun onScanned(content: String) {
        if (sending || scanned != null) return
        if (parseQrContent(content) == null) {
            status = "二维码不对，请扫对方接收页的二维码"
            return
        }
        scanned = content
        status = "已扫到对方设备，选择要同步的内容"
    }

    fun send(content: String) {
""",
"ConfigSyncPage onScanned")
patch(PG,
"                    onResult = { send(it) },\n",
"                    onResult = { onScanned(it) }, // [57v4]\n",
"ConfigSyncPage 扫码回调")
patch(PG,
"""            Button(
                onClick = { send(manual.trim()) },
                enabled = !sending && manual.isNotBlank() && canSend, // [57v2]
            ) {
                Text("发送")
            }
""",
"""            Button(
                onClick = { onScanned(manual.trim()) }, // [57v4] 粘贴确认后同样先选内容
                enabled = !sending && manual.isNotBlank(),
            ) {
                Text("下一步")
            }
""",
"ConfigSyncPage 粘贴按钮")

# 扫码器按轮次重挂（取消回扫码能再扫）
patch(PG,
"""            if (hasPermission) {
                QrScanView(
""",
"""            if (hasPermission) {
                key(scanRound) { // [57v4] 取消/发送后重挂扫码器
                QrScanView(
""",
"ConfigSyncPage 扫码器重挂开")
patch(PG,
"""                        .height(320.dp),
                )
            } else {
""",
"""                        .height(320.dp),
                )
                } // [57v4] 扫码器重挂闭合
            } else {
""",
"ConfigSyncPage 扫码器重挂闭")

# 勾选 + 自定义输入整段搬进弹窗（扫码后才出现）
path = root / PG
text = path.read_text(encoding="utf-8")
if "[57v4] 扫码后弹出同步内容选择" not in text:
    start_marker = "            // [57v2] 自定义勾选同步内容\n"
    end_marker = "            if (hasPermission) {\n"
    if text.count(start_marker) != 1 or text.count(end_marker) != 1:
        print("[57v4] ERROR 同步内容段锚点异常", file=sys.stderr); sys.exit(1)
    start = text.index(start_marker)
    end = text.index(end_marker)
    if end <= start:
        print("[57v4] ERROR 同步内容段顺序异常", file=sys.stderr); sys.exit(1)
    segment = text[start:end]
    if "[57v3] 自定义输入链接/脚本" not in segment:
        print("[57v4] ERROR 同步内容段缺自定义输入", file=sys.stderr); sys.exit(1)
    dialog = (
        "            // [57v4] 扫码后弹出同步内容选择，确认才发送\n"
        "            if (scanned != null) {\n"
        "                AVBoxAlertDialog(\n"
        "                    onDismissRequest = {\n"
        "                        scanned = null\n"
        "                        scanRound++\n"
        "                        status = \"扫对方接收页的二维码\"\n"
        "                    },\n"
        "                    title = { Text(\"选择同步内容\") },\n"
        "                    text = {\n"
        "                        Column(\n"
        "                            verticalArrangement = Arrangement.spacedBy(16.dp),\n"
        "                        ) {\n"
        + segment +
        "                        }\n"
        "                    },\n"
        "                    dismissButton = {\n"
        "                        TextButton(onClick = {\n"
        "                            scanned = null\n"
        "                            scanRound++\n"
        "                            status = \"扫对方接收页的二维码\"\n"
        "                        }) {\n"
        "                            Text(\"取消\")\n"
        "                        }\n"
        "                    },\n"
        "                    confirmButton = {\n"
        "                        Button(\n"
        "                            onClick = {\n"
        "                                val error = customError()\n"
        "                                if (!canSend) {\n"
        "                                    status = \"至少勾选一项或填一项自定义再发送\"\n"
        "                                } else if (error != null) {\n"
        "                                    status = error\n"
        "                                } else {\n"
        "                                    val content = scanned\n"
        "                                    scanned = null\n"
        "                                    scanRound++\n"
        "                                    if (content != null) send(content)\n"
        "                                }\n"
        "                            },\n"
        "                            enabled = !sending && canSend,\n"
        "                        ) {\n"
        "                            Text(\"发送\")\n"
        "                        }\n"
        "                    },\n"
        "                )\n"
        "            }\n"
    )
    path.write_text(text[:start] + dialog + text[end:], encoding="utf-8")

print("[57v4] 补丁完成")
PYEOF
grep -q "57v4" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v4] 完成"

# === 57 v5 CF Worker 中转同步（用户 2026-12-06 定）===
# 异地同步：发送端 AES-GCM 加密数据包后 POST 到用户自己的 CF Worker
# （harbox-relay-worker.js，KV 存密文、8 位取件码、10 分钟过期、一次性），
# 密钥只进取件二维码/取件信息、不上传；接收端扫码或粘贴取件信息，
# 拉密文解密后走现有确认弹窗。局域网直连保留不动。
# 中转服务器地址在设置页多设备节填写，存 KV，https 校验。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v5] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v5]" in text and next((l.strip() for l in new.splitlines() if "[57v5]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v5] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

CS = "app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt"
PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"
SP = "app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt"

# ConfigSync import：Base64 + AES-GCM
patch(CS,
"import android.content.Context\n",
"import android.content.Context\n"
"import android.util.Base64 // [57v5]\n"
"import javax.crypto.Cipher // [57v5]\n"
"import javax.crypto.spec.GCMParameterSpec // [57v5]\n"
"import javax.crypto.spec.SecretKeySpec // [57v5]\n",
"ConfigSync 中转 import")

# 中转核心：地址存取、加密上传、取件解密
patch(CS,
"""    /** 发送端 POST 数据包到接收端。返回给用户看的结果文案。 */
""",
"""    // [57v5] CF Worker 中转：端到端加密，服务器只存密文，密钥不上传
    private const val RELAY_URL_KEY = "config_sync_relay_url"
    private const val MAX_RELAY_BYTES = 5 * 1024 * 1024
    private val relayCodeRegex = Regex("^[A-Z2-9]{8}$")

    class RelayPush(val ticket: String, val code: String)

    fun relayUrl(): String = KV.get(RELAY_URL_KEY, "")

    fun saveRelayUrl(raw: String): Boolean {
        val url = raw.trim().trimEnd('/')
        if (!url.startsWith("https://") || url.length < 12 ||
            url.contains(' ') || url.contains('\\n')
        ) return false
        KV.put(RELAY_URL_KEY, url)
        return true
    }

    private fun b64(bytes: ByteArray): String =
        Base64.encodeToString(bytes, Base64.URL_SAFE or Base64.NO_WRAP)

    private fun unb64(text: String): ByteArray =
        Base64.decode(text, Base64.URL_SAFE or Base64.NO_WRAP)

    /** 加密数据包并上传中转。返回 (取件信息, 给用户看的结果文案)。 */
    fun relayPush(body: String): Pair<RelayPush?, String> {
        val relay = relayUrl()
        if (relay.isEmpty()) {
            return null to "还没填中转服务器，先到 设置 > 多设备 填 Worker 地址并保存"
        }
        var connection: HttpURLConnection? = null
        return try {
            val key = ByteArray(32).also { SecureRandom().nextBytes(it) }
            val iv = ByteArray(12).also { SecureRandom().nextBytes(it) }
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(
                Cipher.ENCRYPT_MODE,
                SecretKeySpec(key, "AES"),
                GCMParameterSpec(128, iv),
            )
            val encrypted = cipher.doFinal(body.toByteArray(Charsets.UTF_8))
            val text = "v1." + b64(iv) + "." + b64(encrypted)
            if (text.toByteArray(Charsets.UTF_8).size > MAX_RELAY_BYTES) {
                return null to "数据太大，超过中转 5MB 上限，减少勾选的自定义源再试"
            }
            connection = (URL(relay + "/push").openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 10_000
                readTimeout = 30_000
                doOutput = true
                setRequestProperty("Content-Type", "text/plain; charset=utf-8")
            }
            connection.outputStream.use { it.write(text.toByteArray(Charsets.UTF_8)) }
            val responseCode = connection.responseCode
            if (responseCode != 200) {
                return null to "中转发送失败：服务器返回 " + responseCode
            }
            val responseText = connection.inputStream.bufferedReader().readText()
            val code = JSONObject(responseText).optString("code", "")
            if (!relayCodeRegex.matches(code)) {
                return null to "中转发送失败：服务器没给取件码"
            }
            val ticket = JSONObject()
                .put("type", "harbox-config-sync-relay")
                .put("version", 1)
                .put("relay", relay)
                .put("code", code)
                .put("key", b64(key))
                .toString()
            RelayPush(ticket, code) to "已上传中转，10 分钟内让对方扫码取件"
        } catch (e: Throwable) {
            AppLog.e("config-sync relay push failed: " + e.message)
            null to "中转发送失败：连不上中转服务器，检查地址和网络"
        } finally {
            connection?.disconnect()
        }
    }

    /** 凭取件信息拉密文解密，成功后暂存等用户确认。返回给用户看的结果文案。 */
    fun relayPull(ticketContent: String): String {
        val ticket = try {
            JSONObject(ticketContent.trim())
        } catch (e: Throwable) {
            return "取件信息不对，请扫对方中转发送的二维码"
        }
        if (ticket.optString("type") != "harbox-config-sync-relay") {
            return "取件信息不对，请扫对方中转发送的二维码"
        }
        val relay = ticket.optString("relay", "").trimEnd('/')
        val code = ticket.optString("code", "")
        val key = try {
            unb64(ticket.optString("key", ""))
        } catch (e: Throwable) {
            return "取件信息不对，密钥损坏"
        }
        if (!relay.startsWith("https://") || !relayCodeRegex.matches(code) ||
            key.size != 32
        ) {
            return "取件信息不对，请扫对方中转发送的二维码"
        }
        var connection: HttpURLConnection? = null
        return try {
            connection = (URL(relay + "/pull?code=" + code)
                .openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 10_000
                readTimeout = 30_000
            }
            when (val responseCode = connection.responseCode) {
                200 -> Unit
                404 -> return "取件失败：已过期或已被取走，让对方重新发送"
                else -> return "取件失败：服务器返回 " + responseCode
            }
            val text = connection.inputStream.bufferedReader().readText()
            val parts = text.trim().split(".")
            if (parts.size != 3 || parts[0] != "v1") {
                return "取到的内容不对，已丢弃"
            }
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(
                Cipher.DECRYPT_MODE,
                SecretKeySpec(key, "AES"),
                GCMParameterSpec(128, unb64(parts[1])),
            )
            val plain = String(cipher.doFinal(unb64(parts[2])), Charsets.UTF_8)
            if (offerPayload(plain)) {
                "已从中转取到配置，确认后覆盖"
            } else {
                "取到的配置不对，已丢弃"
            }
        } catch (e: Throwable) {
            AppLog.e("config-sync relay pull failed: " + e.message)
            "取件失败：连不上中转服务器或解密失败"
        } finally {
            connection?.disconnect()
        }
    }

    /** 发送端 POST 数据包到接收端。返回给用户看的结果文案。 */
""",
"ConfigSync 中转核心")

# 设置页 import + 多设备节加中转服务器输入
patch(SP,
"import com.github.avbox.osc.ui.ConfigSyncActivity // [57v1]\n",
"import com.github.avbox.osc.ui.ConfigSyncActivity // [57v1]\n"
"import com.github.avbox.osc.util.ConfigSync // [57v5]\n",
"SettingsPage ConfigSync import")
patch(SP,
"""                SettingsCard(SettingsCardPosition.LAST) {
                    SettingsRow(
                        title = "发送到其他设备",
                        subtitle = "扫描对方的二维码，同步订阅和 myMusic 自定义源",
                        iconRes = R.drawable.ic_settings_send,
                        onClick = { ConfigSyncActivity.start(context, receive = false) },
                    )
                }
            }
""",
"""                SettingsCard(SettingsCardPosition.MIDDLE) {
                    SettingsRow(
                        title = "发送到其他设备",
                        subtitle = "扫描对方的二维码，同步订阅和 myMusic 自定义源",
                        iconRes = R.drawable.ic_settings_send,
                        onClick = { ConfigSyncActivity.start(context, receive = false) },
                    )
                }
                SettingsCard(SettingsCardPosition.LAST) {
                    // [57v5] 中转服务器地址（CF Worker），存 KV，https 校验
                    var relayUrl by remember { mutableStateOf(ConfigSync.relayUrl()) }
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 16.dp, vertical = 12.dp),
                        verticalArrangement = Arrangement.spacedBy(8.dp),
                    ) {
                        Text(
                            text = "中转服务器",
                            style = MaterialTheme.typography.bodyLarge,
                            color = MaterialTheme.colorScheme.onSurface,
                        )
                        Text(
                            text = "填你的 CF Worker 地址，异地也能同步；不填只走局域网直连",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                        OutlinedTextField(
                            value = relayUrl,
                            onValueChange = { relayUrl = it },
                            modifier = Modifier.fillMaxWidth(),
                            label = { Text("https://你的Worker地址") },
                            singleLine = true,
                        )
                        TextButton(onClick = {
                            val ok = ConfigSync.saveRelayUrl(relayUrl)
                            Toast.makeText(
                                context,
                                if (ok) "中转服务器已保存"
                                else "地址不对，须以 https:// 开头",
                                Toast.LENGTH_SHORT,
                            ).show()
                            if (ok) relayUrl = ConfigSync.relayUrl()
                        }) {
                            Text("保存")
                        }
                    }
                }
            }
""",
"SettingsPage 中转服务器输入")

# 接收页：中转取件状态与扫码/粘贴
patch(PG,
"""    var status by remember { mutableStateOf("等待连接…") }
""",
"""    var status by remember { mutableStateOf("等待连接…") }
    // [57v5] 经中转接收：扫码或粘贴取件信息
    val scope = rememberCoroutineScope()
    var relayManual by remember { mutableStateOf("") }
    var showRelayScan by remember { mutableStateOf(false) }
    var relayPulling by remember { mutableStateOf(false) }
    var hasCameraPermission by remember {
        mutableStateOf(
            ContextCompat.checkSelfPermission(
                context, Manifest.permission.CAMERA,
            ) == PackageManager.PERMISSION_GRANTED,
        )
    }
    val cameraLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted ->
        hasCameraPermission = granted
        if (granted) {
            showRelayScan = true
        } else {
            status = "没给相机权限，可以粘贴取件信息接收"
        }
    }
    fun pullRelay(content: String) {
        if (relayPulling) return
        relayPulling = true
        status = "正在从中转取件…"
        scope.launch {
            val message = withContext(Dispatchers.IO) {
                ConfigSync.relayPull(content)
            }
            status = message
            relayPulling = false
        }
    }
""",
"ConfigSyncPage 接收中转状态")
patch(PG,
"""    val current = pending
""",
"""    // [57v5] 经中转接收卡片
    SettingsCard(SettingsCardPosition.SINGLE) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 24.dp, horizontal = 16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            Text(
                text = "经中转接收",
                style = MaterialTheme.typography.titleMedium,
                color = MaterialTheme.colorScheme.onSurface,
            )
            Text(
                text = "不在同一局域网时，扫对方中转发送的二维码，或粘贴取件信息。",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center,
            )
            if (showRelayScan && hasCameraPermission) {
                QrScanView(
                    onResult = {
                        showRelayScan = false
                        pullRelay(it)
                    },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(320.dp),
                )
            }
            Button(
                onClick = {
                    if (hasCameraPermission) {
                        showRelayScan = !showRelayScan
                    } else {
                        cameraLauncher.launch(Manifest.permission.CAMERA)
                    }
                },
                enabled = !relayPulling,
            ) {
                Text(if (showRelayScan) "收起扫码" else "扫码取件")
            }
            OutlinedTextField(
                value = relayManual,
                onValueChange = { relayManual = it },
                modifier = Modifier.fillMaxWidth(),
                label = { Text("或粘贴取件信息") },
                singleLine = false,
            )
            Button(
                onClick = { pullRelay(relayManual.trim()) },
                enabled = !relayPulling && relayManual.isNotBlank(),
            ) {
                Text("粘贴取件")
            }
        }
    }

    val current = pending
""",
"ConfigSyncPage 接收中转卡片")

# 发送页：中转状态
patch(PG,
"""    var scanned by remember { mutableStateOf<String?>(null) }
    var scanRound by remember { mutableIntStateOf(0) }
""",
"""    var scanned by remember { mutableStateOf<String?>(null) }
    var scanRound by remember { mutableIntStateOf(0) }
    // [57v5] 经中转发送状态
    var relayMode by remember { mutableStateOf(false) }
    var relayTicket by remember { mutableStateOf<String?>(null) }
    var relayCode by remember { mutableStateOf("") }
""",
"ConfigSyncPage 发送中转状态")

# 共用打包 + 中转发送函数
patch(PG,
"""    fun send(content: String) {
""",
"""    // [57v5] 局域网与中转共用同一数据包（勾选 + 自定义输入）
    fun buildBody(): String = ConfigSync.buildPayload(
        context,
        includeVod,
        includeLive,
        if (selectedLx.isEmpty()) null else selectedLx,
        customApiUrl,
        customLiveApiUrl,
        customLxUrl,
        customLxScriptName,
        customLxScript,
    )

    fun relaySend() {
        if (sending) return
        sending = true
        status = "正在加密上传中转…"
        scope.launch {
            val result = withContext(Dispatchers.IO) {
                try {
                    ConfigSync.relayPush(buildBody())
                } catch (e: Throwable) {
                    null to ("中转发送失败：" + (e.message ?: "打包出错"))
                }
            }
            val push = result.first
            if (push != null) {
                relayTicket = push.ticket
                relayCode = push.code
            }
            status = result.second
            sending = false
        }
    }

    fun send(content: String) {
""",
"ConfigSyncPage 共用打包与中转发送")
patch(PG,
"""                    val body = ConfigSync.buildPayload( // [57v3]
                        context,
                        includeVod,
                        includeLive,
                        if (selectedLx.isEmpty()) null else selectedLx,
                        customApiUrl,
                        customLiveApiUrl,
                        customLxUrl,
                        customLxScriptName,
                        customLxScript,
                    )
""",
"""                    val body = buildBody() // [57v5] 与中转共用打包
""",
"ConfigSyncPage 局域网打包改共用")

# 选择弹窗：中转模式同样弹出，确认分流
patch(PG,
"""            if (scanned != null) {
""",
"""            if (scanned != null || relayMode) { // [57v5] 中转发送同样先选内容
""",
"ConfigSyncPage 弹窗条件中转")
patch(PG,
"""                    onDismissRequest = {
                        scanned = null
                        scanRound++
                        status = "扫对方接收页的二维码"
                    },
""",
"""                    onDismissRequest = {
                        scanned = null
                        relayMode = false // [57v5] 关闭弹窗退出中转选择
                        scanRound++
                        status = "扫对方接收页的二维码"
                    },
""",
"ConfigSyncPage 弹窗关闭中转")
patch(PG,
"""                        TextButton(onClick = {
                            scanned = null
                            scanRound++
                            status = "扫对方接收页的二维码"
                        }) {
""",
"""                        TextButton(onClick = {
                            scanned = null
                            relayMode = false // [57v5] 取消退出中转选择
                            scanRound++
                            status = "扫对方接收页的二维码"
                        }) {
""",
"ConfigSyncPage 弹窗取消中转")
patch(PG,
"""                                } else {
                                    val content = scanned
                                    scanned = null
                                    scanRound++
                                    if (content != null) send(content)
                                }
""",
"""                                } else if (relayMode) { // [57v5] 经中转发送
                                    relayMode = false
                                    relaySend()
                                } else {
                                    val content = scanned
                                    scanned = null
                                    scanRound++
                                    if (content != null) send(content)
                                }
""",
"ConfigSyncPage 弹窗确认分流")

# 发送页主卡：中转按钮 + 取件二维码
patch(PG,
"""            Button(
                onClick = { onScanned(manual.trim()) }, // [57v4] 粘贴确认后同样先选内容
                enabled = !sending && manual.isNotBlank(),
            ) {
                Text("下一步")
            }
""",
"""            Button(
                onClick = { onScanned(manual.trim()) }, // [57v4] 粘贴确认后同样先选内容
                enabled = !sending && manual.isNotBlank(),
            ) {
                Text("下一步")
            }
            // [57v5] 经中转发送入口（异地，不需同一局域网）
            Button(
                onClick = { relayMode = true },
                enabled = !sending,
            ) {
                Text("经中转发送（异地）")
            }
            val ticket = relayTicket
            if (ticket != null) {
                val ticketBitmap = remember(ticket) { makeQrBitmap(ticket) }
                Box(
                    modifier = Modifier
                        .background(Color.White)
                        .padding(12.dp),
                ) {
                    Image(
                        bitmap = ticketBitmap.asImageBitmap(),
                        contentDescription = "中转取件二维码",
                        modifier = Modifier.size(240.dp),
                    )
                }
                Text(
                    text = "取件码 " + relayCode +
                        "，10 分钟内有效、只能取一次。让对方在接收页点经中转接收，扫这个二维码。",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                    textAlign = TextAlign.Center,
                )
                OutlinedTextField(
                    value = ticket,
                    onValueChange = {},
                    modifier = Modifier.fillMaxWidth(),
                    label = { Text("取件信息（可复制发给对方粘贴）") },
                    singleLine = false,
                    readOnly = true,
                )
            }
""",
"ConfigSyncPage 中转入口与取件码")

print("[57v5] 补丁完成")
PYEOF
grep -q "57v5" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "57v5" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q "57v5" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt
echo "[57v5] 完成"

# === 57 v6 中转地址内置默认值（用户 2026-12-06 定）===
# 内置用户自己的 CF Worker 地址：KV 为空时 relayUrl() 回落默认，
# 设置页输入框以 relayUrl() 预填即显示默认值；用户改填以改填为准，
# 清空保存写空 KV、回落默认。手机上只扫码操作，不用再填地址。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v6] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v6]" in text and next((l.strip() for l in new.splitlines() if "[57v6]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v6] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

CS = "app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt"
SP = "app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt"

# 内置默认地址 + 读取回落
patch(CS,
"""    private const val RELAY_URL_KEY = "config_sync_relay_url"
    private const val MAX_RELAY_BYTES = 5 * 1024 * 1024
    private val relayCodeRegex = Regex("^[A-Z2-9]{8}$")

    class RelayPush(val ticket: String, val code: String)

    fun relayUrl(): String = KV.get(RELAY_URL_KEY, "")
""",
"""    private const val RELAY_URL_KEY = "config_sync_relay_url"
    // [57v6] 内置默认中转地址（用户自己的 CF Worker），KV 为空时用它
    private const val DEFAULT_RELAY_URL =
        "https://small-flower-82ab.1486877898.workers.dev"
    private const val MAX_RELAY_BYTES = 5 * 1024 * 1024
    private val relayCodeRegex = Regex("^[A-Z2-9]{8}$")

    class RelayPush(val ticket: String, val code: String)

    fun relayUrl(): String =
        KV.get(RELAY_URL_KEY, "").trim().trimEnd('/').ifEmpty { DEFAULT_RELAY_URL }
""",
"ConfigSync 中转默认地址")

# 清空保存回落默认（改填以改填为准）
patch(CS,
"""    fun saveRelayUrl(raw: String): Boolean {
        val url = raw.trim().trimEnd('/')
        if (!url.startsWith("https://") || url.length < 12 ||
""",
"""    fun saveRelayUrl(raw: String): Boolean {
        val url = raw.trim().trimEnd('/')
        if (url.isEmpty()) { // [57v6] 清空回落内置默认
            KV.put(RELAY_URL_KEY, "")
            return true
        }
        if (!url.startsWith("https://") || url.length < 12 ||
""",
"ConfigSync 中转清空回落")

# 设置页文案：输入框已由 relayUrl() 预填默认值，说明改填/清空规则
patch(SP,
"""                        Text(
                            text = "填你的 CF Worker 地址，异地也能同步；不填只走局域网直连",
""",
"""                        // [57v6] 输入框预填内置默认地址，清空保存恢复默认
                        Text(
                            text = "已内置默认中转地址，异地也能同步；改填自己的 Worker 以改填为准，清空保存恢复默认",
""",
"SettingsPage 中转默认文案")

print("[57v6] 补丁完成")
PYEOF
grep -q "57v6" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "57v6" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt
echo "[57v6] 完成"

# === 57 v7 内置默认中转改 Pages（用户 2026-12-06 定）===
# workers.dev 中转正式地址 1101 不通，改走 Pages 中转
# https://jyw-9zy.pages.dev（已实测 ok）。只换 DEFAULT_RELAY_URL 的值，
# [57v6] 标记行原样保留（v6 守卫靠它判重入）；KV 改填/清空回落逻辑不动。
python3 - <<'PYEOF'
import pathlib, sys
path = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt")
if not path.is_file():
    print("[57v7] ERROR 缺文件 ConfigSync.kt", file=sys.stderr); sys.exit(1)
text = path.read_text(encoding="utf-8")
old = '        "https://small-flower-82ab.1486877898.workers.dev"\n'
new = '        "https://jyw-9zy.pages.dev" // [57v7] Pages 中转（已实测 ok）\n'
if "[57v7]" in text and new.strip() in text:
    print("[57v7] 已应用，跳过")
else:
    count = text.count(old)
    if count != 1:
        print(f"[57v7] ERROR 默认中转地址锚点异常（期望 1，实际 {count}）", file=sys.stderr)
        sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")
    print("[57v7] 补丁完成")
PYEOF
grep -q "57v7" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "jyw-9zy.pages.dev" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
echo "[57v7] 完成"

# === 57 v8 同步优先局域网直连、连不上自动回落中转（用户 2026-12-06 定）===
# 发送时先短超时试局域网直连（连接 3s/读 8s）：拿到任何 HTTP 响应
# （200 成功、403 令牌过期、其他状态码）都算直连可达、不回落；
# 只有连不上（异常）才自动改走内置 Pages 中转（同一数据包加密上传，
# 显示取件二维码），状态文案明示走了哪条。接收端不变，
# 手动“经中转发送（异地）”入口保留。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v8] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v8]" in text and next((l.strip() for l in new.splitlines() if "[57v8]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v8] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

CS = "app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt"
PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

# 直连拆出可达性结果：reached=false 才是连不上、可回落中转
patch(CS,
"""    /** 发送端 POST 数据包到接收端。返回给用户看的结果文案。 */
    fun sendPayload(host: String, port: Int, token: String, body: String): String {
        var connection: HttpURLConnection? = null
        return try {
            val url = URL("http://$host:$port/config-sync?token=$token")
            connection = (url.openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 10_000
                readTimeout = 15_000
                doOutput = true
                setRequestProperty("Content-Type", "application/json; charset=utf-8")
            }
            connection.outputStream.use { it.write(body.toByteArray(Charsets.UTF_8)) }
            val code = connection.responseCode
            when (code) {
                200 -> "已发送，等对方在接收页确认"
                403 -> "发送失败：二维码已过期或已被使用，请让对方刷新二维码"
                else -> "发送失败：对方返回 $code"
            }
        } catch (e: Throwable) {
            AppLog.e("config-sync send failed: " + e.message)
            "发送失败：连不上对方，确认两台设备在同一局域网"
        } finally {
            connection?.disconnect()
        }
    }
""",
"""    // [57v8] 局域网直连优先：短超时试直连，返回 (是否可达, 结果文案)。
    // 拿到任何 HTTP 响应都算可达、不回落中转；只有连不上才回落。
    fun sendPayloadDirect(
        host: String, port: Int, token: String, body: String,
    ): Pair<Boolean, String> =
        sendPayloadInternal(host, port, token, body, 3_000, 8_000)

    /** 发送端 POST 数据包到接收端。返回给用户看的结果文案。 */
    fun sendPayload(host: String, port: Int, token: String, body: String): String =
        sendPayloadInternal(host, port, token, body, 10_000, 15_000).second

    private fun sendPayloadInternal(
        host: String,
        port: Int,
        token: String,
        body: String,
        connectTimeoutMs: Int,
        readTimeoutMs: Int,
    ): Pair<Boolean, String> {
        var connection: HttpURLConnection? = null
        return try {
            val url = URL("http://$host:$port/config-sync?token=$token")
            connection = (url.openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = connectTimeoutMs
                readTimeout = readTimeoutMs
                doOutput = true
                setRequestProperty("Content-Type", "application/json; charset=utf-8")
            }
            connection.outputStream.use { it.write(body.toByteArray(Charsets.UTF_8)) }
            val code = connection.responseCode
            when (code) {
                200 -> true to "已通过局域网直连发送，等对方在接收页确认"
                403 -> true to "发送失败：二维码已过期或已被使用，请让对方刷新二维码"
                else -> true to "发送失败：对方返回 $code"
            }
        } catch (e: Throwable) {
            AppLog.e("config-sync send failed: " + e.message)
            false to "发送失败：连不上对方，确认两台设备在同一局域网"
        } finally {
            connection?.disconnect()
        }
    }
""",
"ConfigSync 直连可达性")

# 发送流程：先直连，连不上自动改走中转并显示取件二维码
patch(PG,
"""        sending = true
        status = "正在发送…"
        scope.launch {
            val message = withContext(Dispatchers.IO) {
                try {
                    val body = buildBody() // [57v5] 与中转共用打包
                    ConfigSync.sendPayload(parsed.first, parsed.second, parsed.third, body)
                } catch (e: Throwable) {
                    "发送失败：" + (e.message ?: "打包出错")
                }
            }
            status = message
            sending = false
        }
""",
"""        sending = true
        relayTicket = null
        relayCode = ""
        status = "正在发送（优先局域网直连）…" // [57v8]
        scope.launch {
            val result: Pair<ConfigSync.RelayPush?, String> =
                withContext(Dispatchers.IO) {
                    try {
                        val body = buildBody() // [57v5] 与中转共用打包
                        val direct = ConfigSync.sendPayloadDirect(
                            parsed.first, parsed.second, parsed.third, body,
                        )
                        if (direct.first) {
                            null to direct.second
                        } else {
                            // [57v8] 局域网连不上，自动改走内置中转
                            val relay = ConfigSync.relayPush(body)
                            if (relay.first != null) {
                                relay.first to
                                    "局域网连不上，已自动改走中转：" +
                                    "让对方在接收页点经中转接收，扫下面二维码取件"
                            } else {
                                null to ("局域网连不上，自动改走中转也失败：" +
                                    relay.second)
                            }
                        }
                    } catch (e: Throwable) {
                        null to ("发送失败：" + (e.message ?: "打包出错"))
                    }
                }
            val push = result.first
            if (push != null) {
                relayTicket = push.ticket
                relayCode = push.code
            }
            status = result.second
            sending = false
        }
""",
"ConfigSyncPage 直连优先回落中转")

# 发送页说明文案与新流程对齐
patch(PG,
"""                text = "只同步使用中的订阅和 myMusic 自定义源，未使用列表、历史、收藏不同步。两台设备需要连在同一个局域网。",
""",
"""                text = "只同步使用中的订阅和 myMusic 自定义源，未使用列表、历史、收藏不同步。同一局域网优先直连，连不上自动改走内置中转。", // [57v8]
""",
"ConfigSyncPage 直连优先文案")

print("[57v8] 补丁完成")
PYEOF
grep -q "57v8" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "57v8" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v8] 完成"

# === 57 v9 设置页隐藏中转服务器卡片（用户 2026-12-06 定）===
# 中转地址已内置默认开启，设置页不再显示中转服务器输入框/保存；
# 后台 ConfigSync.relayUrl()/saveRelayUrl() 逻辑保留不动。
# 发送行恢复 LAST 位置（原 v5 为给中转卡片让位改成 MIDDLE）。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v9] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v9]" in text and next((l.strip() for l in new.splitlines() if "[57v9]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v9] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

SP = "app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt"

# 删中转卡片，发送行恢复 LAST；[57v9] 标记留发送卡行尾判重入
patch(SP,
"""                SettingsCard(SettingsCardPosition.MIDDLE) {
                    SettingsRow(
                        title = "发送到其他设备",
                        subtitle = "扫描对方的二维码，同步订阅和 myMusic 自定义源",
                        iconRes = R.drawable.ic_settings_send,
                        onClick = { ConfigSyncActivity.start(context, receive = false) },
                    )
                }
                SettingsCard(SettingsCardPosition.LAST) {
                    // [57v5] 中转服务器地址（CF Worker），存 KV，https 校验
                    var relayUrl by remember { mutableStateOf(ConfigSync.relayUrl()) }
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 16.dp, vertical = 12.dp),
                        verticalArrangement = Arrangement.spacedBy(8.dp),
                    ) {
                        Text(
                            text = "中转服务器",
                            style = MaterialTheme.typography.bodyLarge,
                            color = MaterialTheme.colorScheme.onSurface,
                        )
                        // [57v6] 输入框预填内置默认地址，清空保存恢复默认
                        Text(
                            text = "已内置默认中转地址，异地也能同步；改填自己的 Worker 以改填为准，清空保存恢复默认",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                        OutlinedTextField(
                            value = relayUrl,
                            onValueChange = { relayUrl = it },
                            modifier = Modifier.fillMaxWidth(),
                            label = { Text("https://你的Worker地址") },
                            singleLine = true,
                        )
                        TextButton(onClick = {
                            val ok = ConfigSync.saveRelayUrl(relayUrl)
                            Toast.makeText(
                                context,
                                if (ok) "中转服务器已保存"
                                else "地址不对，须以 https:// 开头",
                                Toast.LENGTH_SHORT,
                            ).show()
                            if (ok) relayUrl = ConfigSync.relayUrl()
                        }) {
                            Text("保存")
                        }
                    }
                }
            }
""",
"""                // [57v5] 中转服务器地址（CF Worker），存 KV，https 校验
                // [57v6] 输入框预填内置默认地址，清空保存恢复默认
                SettingsCard(SettingsCardPosition.LAST) { // [57v9] 中转已内置默认开启，设置页不再显示中转卡片
                    SettingsRow(
                        title = "发送到其他设备",
                        subtitle = "扫描对方的二维码，同步订阅和 myMusic 自定义源",
                        iconRes = R.drawable.ic_settings_send,
                        onClick = { ConfigSyncActivity.start(context, receive = false) },
                    )
                }
            }
""",
"SettingsPage 隐藏中转卡片")

print("[57v9] 补丁完成")
PYEOF
grep -q "57v9" avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt
! grep -q 'text = "中转服务器"' avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt
grep -q "jyw-9zy.pages.dev" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
echo "[57v9] 完成"

# === 57 v10 统一扫码（用户 2026-12-06 定）===
# 去掉接收页“经中转接收”卡片与发送页“经中转发送（异地）”按钮；
# 共用一套二维码/扫码：接收页只留一个局域网二维码，发送页扫它
# 直连优先、连不上自动中转出取件二维码（57v8 已有）；接收页在
# 接收卡内加“扫码取件”小入口，与发送页共用 QrScanView 组件，
# 按内容自动识别取件信息走中转拉取；粘贴入口并入发送页现有
# 粘贴框，粘贴/扫到取件信息同样自动识别拉取（确认弹窗在接收页）。
# 旧 [57v5] 标记行保留，整脚本重跑时旧块守卫不失效。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v10] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v10]" in text and next((l.strip() for l in new.splitlines() if "[57v10]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v10] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

# 接收页状态：去掉粘贴取件框的状态，只留扫码取件
patch(PG,
"""    // [57v5] 经中转接收：扫码或粘贴取件信息
    val scope = rememberCoroutineScope()
    var relayManual by remember { mutableStateOf("") }
    var showRelayScan by remember { mutableStateOf(false) }
""",
"""    // [57v5] 经中转接收：扫码或粘贴取件信息
    // [57v10] 统一扫码：接收页只留扫码取件小入口，无中转卡片/粘贴框
    val scope = rememberCoroutineScope()
    var showRelayScan by remember { mutableStateOf(false) }
""",
"ConfigSyncPage 接收统一扫码状态")

patch(PG,
"""            status = "没给相机权限，可以粘贴取件信息接收"
""",
"""            status = "没给相机权限，无法扫码取件" // [57v10] 无粘贴取件框
""",
"ConfigSyncPage 接收相机权限文案")

# 接收页取件：按内容自动识别，不是取件二维码不拉取
patch(PG,
"""    fun pullRelay(content: String) {
        if (relayPulling) return
        relayPulling = true
""",
"""    fun pullRelay(content: String) {
        if (relayPulling) return
        if (!isRelayTicket(content)) { // [57v10] 按内容自动识别取件信息
            status = "这不是取件二维码，请扫对方发送页的取件二维码"
            return
        }
        relayPulling = true
""",
"ConfigSyncPage 接收取件自动识别")

# 接收页说明：一个二维码，同网直连、连不上自动中转
patch(PG,
"""                    text = "在另一台设备上打开本应用，进入 设置 > 多设备 > 发送到其他设备，扫这个二维码。两台设备需要连在同一个局域网。只同步使用中的订阅和 myMusic 自定义源，未使用列表、历史、收藏不同步。",
""",
"""                    text = "在另一台设备上打开本应用，进入 设置 > 多设备 > 发送到其他设备，扫这个二维码。同网直连优先，连不上自动改走内置中转。只同步使用中的订阅和 myMusic 自定义源，未使用列表、历史、收藏不同步。", // [57v10] 接收页统一二维码说明
""",
"ConfigSyncPage 接收统一二维码说明")

# 接收卡内加扫码取件小入口，删整张经中转接收卡片
patch(PG,
"""            Button(onClick = {
                ConfigSync.discardPending()
                status = "等待连接…"
                round++
            }) {
                Text("刷新二维码")
            }
        }
    }

    // [57v5] 经中转接收卡片
    SettingsCard(SettingsCardPosition.SINGLE) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 24.dp, horizontal = 16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            Text(
                text = "经中转接收",
                style = MaterialTheme.typography.titleMedium,
                color = MaterialTheme.colorScheme.onSurface,
            )
            Text(
                text = "不在同一局域网时，扫对方中转发送的二维码，或粘贴取件信息。",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center,
            )
            if (showRelayScan && hasCameraPermission) {
                QrScanView(
                    onResult = {
                        showRelayScan = false
                        pullRelay(it)
                    },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(320.dp),
                )
            }
            Button(
                onClick = {
                    if (hasCameraPermission) {
                        showRelayScan = !showRelayScan
                    } else {
                        cameraLauncher.launch(Manifest.permission.CAMERA)
                    }
                },
                enabled = !relayPulling,
            ) {
                Text(if (showRelayScan) "收起扫码" else "扫码取件")
            }
            OutlinedTextField(
                value = relayManual,
                onValueChange = { relayManual = it },
                modifier = Modifier.fillMaxWidth(),
                label = { Text("或粘贴取件信息") },
                singleLine = false,
            )
            Button(
                onClick = { pullRelay(relayManual.trim()) },
                enabled = !relayPulling && relayManual.isNotBlank(),
            ) {
                Text("粘贴取件")
            }
        }
    }

    val current = pending
""",
"""            Button(onClick = {
                ConfigSync.discardPending()
                status = "等待连接…"
                round++
            }) {
                Text("刷新二维码")
            }
            // [57v10] 扫码取件小入口，与发送页共用 QrScanView 扫码组件
            if (showRelayScan && hasCameraPermission) {
                QrScanView(
                    onResult = {
                        showRelayScan = false
                        pullRelay(it)
                    },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(320.dp),
                )
            }
            TextButton(
                onClick = {
                    if (hasCameraPermission) {
                        showRelayScan = !showRelayScan
                    } else {
                        cameraLauncher.launch(Manifest.permission.CAMERA)
                    }
                },
                enabled = !relayPulling,
            ) {
                Text(if (showRelayScan) "收起扫码" else "扫码取件")
            }
            if (qr == null && status != "等待连接…") {
                Text(
                    text = status,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    textAlign = TextAlign.Center,
                )
            }
        }
    }

    // [57v5] 经中转接收卡片
    // [57v10] 经中转接收卡片已去掉，取件入口并入上方接收卡

    val current = pending
""",
"ConfigSyncPage 接收删中转卡留小入口")

# 发送页：扫码/粘贴自动识别取件信息，走中转拉取
patch(PG,
"""    // [57v4] 扫码成功或粘贴确认后先登记，弹窗选完内容再发送
    fun onScanned(content: String) {
        if (sending || scanned != null) return
        if (parseQrContent(content) == null) {
""",
"""    // [57v10] 发送页扫码/粘贴自动识别取件信息，走中转拉取
    fun pullRelay(content: String) {
        if (sending) return
        sending = true
        status = "正在从中转取件…"
        scope.launch {
            val message = withContext(Dispatchers.IO) {
                ConfigSync.relayPull(content)
            }
            status = if (message.startsWith("已从中转取到配置")) {
                message + "，到接收页确认覆盖"
            } else {
                message
            }
            sending = false
        }
    }

    // [57v4] 扫码成功或粘贴确认后先登记，弹窗选完内容再发送
    fun onScanned(content: String) {
        if (sending || scanned != null) return
        if (isRelayTicket(content)) {
            pullRelay(content)
            return
        }
        if (parseQrContent(content) == null) {
""",
"ConfigSyncPage 发送自动识别取件")

# 自动中转状态文案：对方在发送页扫码取件（57v11 起接收页无取件入口）
patch(PG,
"""                                    "让对方在接收页点经中转接收，扫下面二维码取件"
""",
"""                                    "让对方在发送页扫码取件，扫下面二维码" // [57v10] 统一扫码取件文案
""",
"ConfigSyncPage 自动中转文案")

# 粘贴框标签：二维码与取件信息共用
patch(PG,
"""                label = { Text("或粘贴二维码内容") },
""",
"""                label = { Text("或粘贴二维码/取件信息") }, // [57v10] 粘贴入口共用自动识别
""",
"ConfigSyncPage 粘贴框共用标签")

# 删经中转发送按钮，取件二维码展示保留（自动回落时显示）
patch(PG,
"""            // [57v5] 经中转发送入口（异地，不需同一局域网）
            Button(
                onClick = { relayMode = true },
                enabled = !sending,
            ) {
                Text("经中转发送（异地）")
            }
            val ticket = relayTicket
""",
"""            // [57v5] 经中转发送入口（异地，不需同一局域网）
            // [57v10] 经中转发送按钮已去掉，连不上自动中转出取件二维码
            val ticket = relayTicket
""",
"ConfigSyncPage 删经中转发送按钮")

patch(PG,
"""                        "，10 分钟内有效、只能取一次。让对方在接收页点经中转接收，扫这个二维码。",
""",
"""                        "，10 分钟内有效、只能取一次。让对方在发送页扫码取件，扫这个二维码。", // [57v10] 取件二维码文案
""",
"ConfigSyncPage 取件二维码文案")

# 取件信息识别 helper，与局域网二维码共用入口
patch(PG,
"""private fun parseQrContent(content: String): Triple<String, Int, String>? {
""",
"""// [57v10] 取件信息识别：与局域网二维码共用扫码/粘贴入口
private fun isRelayTicket(content: String): Boolean {
    return try {
        JSONObject(content.trim()).optString("type") == "harbox-config-sync-relay"
    } catch (e: Throwable) {
        false
    }
}

private fun parseQrContent(content: String): Triple<String, Int, String>? {
""",
"ConfigSyncPage 取件信息识别")

print("[57v10] 补丁完成")
PYEOF
grep -q "57v10" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
! grep -q 'text = "经中转接收"' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
! grep -q 'Text("经中转发送（异地）")' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
! grep -q 'label = { Text("或粘贴取件信息") }' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v10] 完成"

# === 57 v11 接收页删扫码取件入口（用户 2026-12-06 定）===
# 接收页只留一个二维码+刷新按钮；取件走发送页统一扫码自动识别
# （57v10 已有 isRelayTicket+pullRelay）。[57v10] 标记注释行保留，
# 整脚本重跑时 v10 块守卫不失效；v10 尾部“扫码取件在位”断言
# 已随本版删除，取件文案改“发送页扫码取件”。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v11] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v11]" in text and next((l.strip() for l in new.splitlines() if "[57v11]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v11] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

# 删接收卡内扫码取件小入口（扫码视图+按钮），只留二维码+刷新
patch(PG,
"""            // [57v10] 扫码取件小入口，与发送页共用 QrScanView 扫码组件
            if (showRelayScan && hasCameraPermission) {
                QrScanView(
                    onResult = {
                        showRelayScan = false
                        pullRelay(it)
                    },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(320.dp),
                )
            }
            TextButton(
                onClick = {
                    if (hasCameraPermission) {
                        showRelayScan = !showRelayScan
                    } else {
                        cameraLauncher.launch(Manifest.permission.CAMERA)
                    }
                },
                enabled = !relayPulling,
            ) {
                Text(if (showRelayScan) "收起扫码" else "扫码取件")
            }
""",
"""            // [57v10] 扫码取件小入口，与发送页共用 QrScanView 扫码组件
            // [57v11] 接收页删扫码取件入口，只留二维码+刷新，取件走发送页统一扫码
""",
"ConfigSyncPage 接收删扫码取件入口")

print("[57v11] 补丁完成")
PYEOF
grep -q "57v11" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
! grep -q 'Text(if (showRelayScan) "收起扫码" else "扫码取件")' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q 'Text("刷新二维码")' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v11] 完成"

# === 57 v12 发送页删粘贴框与下一步按钮（用户 2026-12-06 定）===
# 发送页只留扫码：删“或粘贴二维码/取件信息”输入框和“下一步”
# 按钮及粘贴状态；扫码回调 onScanned 与 isRelayTicket 自动识别
# 取件信息逻辑保留，无相机权限文案同步去掉粘贴兜底说法。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v12] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v12]" in text and next((l.strip() for l in new.splitlines() if "[57v12]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v12] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

# 删粘贴状态，发送页只留扫码
patch(PG,
"""    var sending by remember { mutableStateOf(false) }
    var manual by remember { mutableStateOf("") }
    // [57v4] 先扫码，扫完再弹出同步内容选择
""",
"""    var sending by remember { mutableStateOf(false) }
    // [57v12] 发送页只留扫码，无粘贴框状态
    // [57v4] 先扫码，扫完再弹出同步内容选择
""",
"ConfigSyncPage 发送删粘贴状态")

patch(PG,
"""        if (!granted) status = "没给相机权限，可以在下面粘贴二维码内容发送"
""",
"""        if (!granted) status = "没给相机权限，无法扫码" // [57v12] 无粘贴兜底
""",
"ConfigSyncPage 发送相机权限文案")

# 删粘贴框与下一步按钮，扫码自动识别保留
patch(PG,
"""            OutlinedTextField(
                value = manual,
                onValueChange = { manual = it },
                modifier = Modifier.fillMaxWidth(),
                label = { Text("或粘贴二维码/取件信息") }, // [57v10] 粘贴入口共用自动识别
                singleLine = false,
            )
            Button(
                onClick = { onScanned(manual.trim()) }, // [57v4] 粘贴确认后同样先选内容
                enabled = !sending && manual.isNotBlank(),
            ) {
                Text("下一步")
            }
""",
"""            // [57v12] 发送页删粘贴框与下一步按钮，只留扫码自动识别
""",
"ConfigSyncPage 发送删粘贴框与下一步")

print("[57v12] 补丁完成")
PYEOF
grep -q "57v12" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
! grep -q 'label = { Text("或粘贴二维码/取件信息") }' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
! grep -q 'Text("下一步")' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
! grep -q 'value = manual' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q 'onResult = { onScanned(it) }' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q 'if (isRelayTicket(content))' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v12] 完成"

# === 57 v13 发送页加相册导入（用户 2026-12-06 定）===
# 复用主体已有 zxing core（libs.zxing.core）解码图片二维码，
# 选图走 ActivityResultContracts.OpenDocument（48 壁纸选图同款），
# 不新引依赖；解出内容走现有 onScanned 自动识别（局域网/取件）。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v13] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v13]" in text and next((l.strip() for l in new.splitlines() if "[57v13]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v13] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

# 解码图片二维码所需 import（zxing core 主体已有）
patch(PG,
"""import android.graphics.Bitmap
""",
"""import android.graphics.Bitmap
import android.graphics.BitmapFactory // [57v13] 相册导入解码
import android.net.Uri // [57v13] 相册导入选图
""",
"ConfigSyncPage 相册导入 android import")

patch(PG,
"""import com.google.zxing.BarcodeFormat
import com.google.zxing.MultiFormatWriter
""",
"""import com.google.zxing.BarcodeFormat
import com.google.zxing.BinaryBitmap // [57v13] 相册导入解码
import com.google.zxing.DecodeHintType // [57v13] 相册导入解码
import com.google.zxing.MultiFormatReader // [57v13] 相册导入解码
import com.google.zxing.MultiFormatWriter
import com.google.zxing.RGBLuminanceSource // [57v13] 相册导入解码
import com.google.zxing.common.HybridBinarizer // [57v13] 相册导入解码
""",
"ConfigSyncPage 相册导入 zxing import")

# 选图启动器：解码在 IO 线程，成功走 onScanned 自动识别
patch(PG,
"""    // [57v5] 局域网与中转共用同一数据包（勾选 + 自定义输入）
""",
"""    // [57v13] 相册导入：选图片解码二维码，走 onScanned 自动识别
    val pickImage = rememberLauncherForActivityResult(
        ActivityResultContracts.OpenDocument(),
    ) { uri ->
        if (uri != null) {
            status = "正在识别图片里的二维码…"
            scope.launch {
                val content = withContext(Dispatchers.IO) {
                    decodeQrFromImage(context, uri)
                }
                if (content != null) {
                    onScanned(content)
                } else {
                    status = "图片里没识别到二维码"
                }
            }
        }
    }

    // [57v5] 局域网与中转共用同一数据包（勾选 + 自定义输入）
""",
"ConfigSyncPage 相册导入选图启动器")

# 相册导入按钮（保留 [57v12] 标记行，旧块守卫靠它判重入）
patch(PG,
"""            // [57v12] 发送页删粘贴框与下一步按钮，只留扫码自动识别
""",
"""            // [57v12] 发送页删粘贴框与下一步按钮，只留扫码自动识别
            Button(
                onClick = { pickImage.launch(arrayOf("image/*")) }, // [57v13] 相册导入
                enabled = !sending,
            ) {
                Text("相册导入")
            }
""",
"ConfigSyncPage 相册导入按钮")

# 文件尾加图片二维码解码函数（zxing，含反色兜底）
patch(PG,
"""private fun isRelayTicket(content: String): Boolean {
""",
"""// [57v13] 相册导入：zxing 解码图片里的二维码，失败返回 null
private fun decodeQrFromImage(context: android.content.Context, uri: Uri): String? {
    return try {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        context.contentResolver.openInputStream(uri)?.use {
            BitmapFactory.decodeStream(it, null, bounds)
        }
        var sample = 1
        while (bounds.outWidth / sample > 2048 || bounds.outHeight / sample > 2048) {
            sample *= 2
        }
        val bitmap = context.contentResolver.openInputStream(uri)?.use {
            BitmapFactory.decodeStream(
                it, null, BitmapFactory.Options().apply { inSampleSize = sample },
            )
        } ?: return null
        val pixels = IntArray(bitmap.width * bitmap.height)
        bitmap.getPixels(pixels, 0, bitmap.width, 0, 0, bitmap.width, bitmap.height)
        val source = RGBLuminanceSource(bitmap.width, bitmap.height, pixels)
        val hints = mapOf(
            DecodeHintType.POSSIBLE_FORMATS to listOf(BarcodeFormat.QR_CODE),
            DecodeHintType.TRY_HARDER to true,
        )
        val reader = MultiFormatReader()
        try {
            reader.decode(BinaryBitmap(HybridBinarizer(source)), hints).text
        } catch (e: Exception) {
            reader.decode(BinaryBitmap(HybridBinarizer(source.invert())), hints).text
        }
    } catch (e: Exception) {
        null
    }
}

private fun isRelayTicket(content: String): Boolean {
""",
"ConfigSyncPage 相册导入解码函数")

print("[57v13] 补丁完成")
PYEOF
grep -q "57v13" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q 'Text("相册导入")' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q 'pickImage.launch(arrayOf("image/\*"))' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q 'decodeQrFromImage(context, uri)' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q 'onScanned(content)' avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v13] 完成"

# === 57 v14 单码同步（用户 2026-12-07 定）===
# 接收端只出一个码：码内带局域网地址 + 中转会话信箱 + 加密密钥；
# 发送端只扫一次，发送页勾选确认后先试直连，失败自动加密投进
# 该会话信箱（不再出取件码）；接收页本页轮询信箱，拿到后本页
# 弹窗确认覆盖。旧版二维码（无会话）仍走旧取件码流程兼容。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v14] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v14]" in text and new.splitlines() and next((l.strip() for l in new.splitlines() if "[57v14]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v14] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

CS = "app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt"
PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

# ConfigSync：会话信箱投递/轮询（密钥只在二维码里，不上传）
patch(CS,
"""    /** 加密数据包并上传中转。返回 (取件信息, 给用户看的结果文案)。 */
""",
"""    // [57v14] 单码会话信箱：接收端生成会话+密钥放进二维码，
    // 发送端直连失败时加密投进信箱，接收端本页轮询取件。
    private val relayBoxRegex = Regex("^[a-f0-9]{32}$")

    fun newRelaySession(): Pair<String, String> {
        val sessionBytes = ByteArray(16).also { SecureRandom().nextBytes(it) }
        val session = sessionBytes.joinToString("") { "%02x".format(it) }
        val key = ByteArray(32).also { SecureRandom().nextBytes(it) }
        return session to b64(key)
    }

    /** 发送端把数据包加密投进接收端会话信箱。 */
    fun relayPushToBox(
        body: String, relayRaw: String, session: String, keyText: String,
    ): Pair<Boolean, String> {
        val relay = relayRaw.trim().trimEnd('/')
        val key = try { unb64(keyText) } catch (e: Throwable) { ByteArray(0) }
        if (!relay.startsWith("https://") || !relayBoxRegex.matches(session) ||
            key.size != 32
        ) {
            return false to "二维码里的中转信息不对"
        }
        var connection: HttpURLConnection? = null
        return try {
            val iv = ByteArray(12).also { SecureRandom().nextBytes(it) }
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(
                Cipher.ENCRYPT_MODE,
                SecretKeySpec(key, "AES"),
                GCMParameterSpec(128, iv),
            )
            val encrypted = cipher.doFinal(body.toByteArray(Charsets.UTF_8))
            val text = "v1." + b64(iv) + "." + b64(encrypted)
            if (text.toByteArray(Charsets.UTF_8).size > MAX_RELAY_BYTES) {
                return false to "数据太大，超过中转 5MB 上限"
            }
            connection = (URL(relay + "/push?box=" + session)
                .openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 10_000
                readTimeout = 30_000
                doOutput = true
                setRequestProperty("Content-Type", "text/plain; charset=utf-8")
            }
            connection.outputStream.use { it.write(text.toByteArray(Charsets.UTF_8)) }
            when (val code = connection.responseCode) {
                200 -> true to "已投进对方信箱"
                409 -> false to "对方二维码已被使用，请让对方刷新二维码"
                else -> false to "中转服务器返回 " + code
            }
        } catch (e: Throwable) {
            AppLog.e("config-sync relay box push failed: " + e.message)
            false to "连不上中转服务器"
        } finally {
            connection?.disconnect()
        }
    }

    /** 接收端轮询自己信箱：0 还没到，1 已取到暂存，-1 失败。 */
    fun relayPullBox(session: String, keyText: String): Int {
        val key = try { unb64(keyText) } catch (e: Throwable) { ByteArray(0) }
        if (!relayBoxRegex.matches(session) || key.size != 32) return -1
        var connection: HttpURLConnection? = null
        return try {
            connection = (URL(relayUrl() + "/pull?box=" + session)
                .openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 10_000
                readTimeout = 15_000
            }
            when (connection.responseCode) {
                200 -> Unit
                404 -> return 0
                else -> return -1
            }
            val text = connection.inputStream.bufferedReader().readText()
            val parts = text.trim().split(".")
            if (parts.size != 3 || parts[0] != "v1") return -1
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(
                Cipher.DECRYPT_MODE,
                SecretKeySpec(key, "AES"),
                GCMParameterSpec(128, unb64(parts[1])),
            )
            val plain = String(cipher.doFinal(unb64(parts[2])), Charsets.UTF_8)
            if (offerPayload(plain)) 1 else -1
        } catch (e: Throwable) {
            AppLog.e("config-sync relay box pull failed: " + e.message)
            -1
        } finally {
            connection?.disconnect()
        }
    }

    /** 加密数据包并上传中转。返回 (取件信息, 给用户看的结果文案)。 */
""",
"ConfigSync 会话信箱")

patch(PG,
"""import kotlinx.coroutines.Dispatchers
""",
"""import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay // [57v14] 接收页轮询信箱
""",
"ConfigSyncPage delay import")

# 接收页：生成会话，码内带中转信息；无局域网地址也出码（纯中转）
patch(PG,
"""    val qr = remember(round) {
""",
"""    val relaySession = remember(round) { ConfigSync.newRelaySession() } // [57v14] 单码会话
    val qr = remember(round) {
""",
"接收页会话生成")

patch(PG,
"""        val port = RemoteServer.serverPort
        if (host.isEmpty() || host == "0.0.0.0") {
            null
        } else {
            val token = ConfigSync.newToken()
            val content = JSONObject()
                .put("type", "harbox-config-sync")
                .put("version", 1)
                .put("host", host)
                .put("port", port)
                .put("token", token)
                .toString()
            Triple(host, port, makeQrBitmap(content))
        }
""",
"""        val port = RemoteServer.serverPort
        // [57v14] 单码：局域网地址可空（纯中转），码内带会话信箱+密钥
        val token = ConfigSync.newToken()
        val content = JSONObject()
            .put("type", "harbox-config-sync")
            .put("version", 2)
            .put("host", if (host == "0.0.0.0") "" else host)
            .put("port", port)
            .put("token", token)
            .put("relay", ConfigSync.relayUrl())
            .put("session", relaySession.first)
            .put("key", relaySession.second)
            .toString()
        Triple(host, port, makeQrBitmap(content))
""",
"接收页单码内容")

# 接收页本页轮询信箱，拿到后走现有确认弹窗
patch(PG,
"""    SettingsCard(SettingsCardPosition.SINGLE) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 24.dp, horizontal = 16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            if (qr == null) {
                Text(
                    text = "没拿到本机局域网地址。两台设备需连同一 Wi-Fi，或在本机开热点让对方连上后重试", // [57v4]
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                    textAlign = TextAlign.Center,
                )
            } else {
""",
"""    // [57v14] 本页轮询会话信箱（约 5 分钟，与二维码有效期一致）
    LaunchedEffect(round) {
        repeat(100) {
            if (ConfigSync.pending.value != null) return@LaunchedEffect
            delay(3_000)
            val result = withContext(Dispatchers.IO) {
                ConfigSync.relayPullBox(relaySession.first, relaySession.second)
            }
            if (result == 1) {
                status = "已收到配置，确认后覆盖"
                return@LaunchedEffect
            }
        }
    }

    SettingsCard(SettingsCardPosition.SINGLE) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 24.dp, horizontal = 16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            run {
""",
"接收页轮询信箱")

patch(PG,
"""                    text = "本机地址 ${qr.first}:${qr.second}，$status",
""",
"""                    text = if (qr.first.isEmpty() || qr.first == "0.0.0.0") {
                        "等待对方扫码（中转），$status" // [57v14] 无局域网地址纯中转
                    } else {
                        "本机地址 ${qr.first}:${qr.second}，$status"
                    },
""",
"接收页地址文案")

patch(PG,
"""            if (qr == null && status != "等待连接…") {
                Text(
                    text = status,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    textAlign = TextAlign.Center,
                )
            }
""",
"""""",
"接收页删无地址状态块")

# 发送端：解析单码（兼容旧版无会话二维码）
patch(PG,
"""private fun parseQrContent(content: String): Triple<String, Int, String>? {
    return try {
        val json = JSONObject(content)
        if (json.optString("type") != "harbox-config-sync") return null
        val host = json.optString("host", "")
        val port = json.optInt("port", 0)
        val token = json.optString("token", "")
        if (host.isEmpty() || port !in 1..65535 || token.isEmpty()) null
        else Triple(host, port, token)
    } catch (e: Throwable) {
        null
    }
}
""",
"""// [57v14] 单码目标：局域网地址可空，session/key 为中转会话信箱
private class QrTarget(
    val host: String,
    val port: Int,
    val token: String,
    val relay: String,
    val session: String,
    val key: String,
)

private fun parseQrContent(content: String): QrTarget? {
    return try {
        val json = JSONObject(content)
        if (json.optString("type") != "harbox-config-sync") return null
        val host = json.optString("host", "")
        val port = json.optInt("port", 0)
        val token = json.optString("token", "")
        val session = json.optString("session", "")
        if (token.isEmpty()) return null
        if (host.isEmpty() && session.isEmpty()) return null
        if (host.isNotEmpty() && port !in 1..65535) return null
        QrTarget(
            host, port, token,
            json.optString("relay", ""), session, json.optString("key", ""),
        )
    } catch (e: Throwable) {
        null
    }
}
""",
"发送端单码解析")

# 发送：直连失败投信箱，不再出取件码（旧码才走旧流程）
patch(PG,
"""                        val body = buildBody() // [57v5] 与中转共用打包
                        val direct = ConfigSync.sendPayloadDirect(
                            parsed.first, parsed.second, parsed.third, body,
                        )
                        if (direct.first) {
                            null to direct.second
                        } else {
""",
"""                        val body = buildBody() // [57v5] 与中转共用打包
                        val direct = if (parsed.host.isEmpty()) {
                            false to "" // [57v14] 无局域网地址直接走信箱
                        } else {
                            ConfigSync.sendPayloadDirect(
                                parsed.host, parsed.port, parsed.token, body,
                            )
                        }
                        if (direct.first) {
                            null to direct.second
                        } else if (parsed.session.isNotEmpty()) {
                            // [57v14] 单码：投进对方会话信箱，不出取件码
                            val box = ConfigSync.relayPushToBox(
                                body, parsed.relay, parsed.session, parsed.key,
                            )
                            null to if (box.first) {
                                "局域网连不上，已改走中转发送，等对方在接收页确认"
                            } else {
                                "局域网连不上，中转发送也失败：" + box.second
                            }
                        } else {
""",
"发送端投信箱")

print("[57v14] 补丁完成")
PYEOF
grep -q "57v14" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "57v14" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q "relayPushToBox" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q "relayPullBox" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v14] 完成"

# === 57 v15 接收页确认弹窗修复（用户 2026-12-07 实机）===
# 根因：直连拿到非 200（令牌过期/数据包被拒）时 sendPayloadInternal
# 仍返回 true，发送端以为已送达、不再回落中转信箱，接收页永远等
# 不到；轮询失败又静默无提示。v15：只有 200 算直连成功，其余一律
# 回落信箱；接收页加转圈+状态文案，轮询失败明示重试，信箱取走后
# 解密/校验失败明示刷新重发（服务端取走即删，无法重试同一份）。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v15] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v15]" in text and new.splitlines() and next((l.strip() for l in new.splitlines() if "[57v15]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v15] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

CS = "app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt"
PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

# 直连只有 200 算成功，非 200 回落中转信箱（v8 旧口径拿到响应不回落，
# 单码下信箱与直连令牌无关，必须回落，否则接收页永远等不到）
patch(CS,
"""                200 -> true to "已通过局域网直连发送，等对方在接收页确认"
                403 -> true to "发送失败：二维码已过期或已被使用，请让对方刷新二维码"
                else -> true to "发送失败：对方返回 $code"
""",
"""                200 -> true to "已通过局域网直连发送，等对方在接收页确认"
                // [57v15] 非 200 一律算直连失败，发送端回落中转信箱
                403 -> false to "直连令牌已过期或已被使用"
                else -> false to "直连对方返回 $code"
""",
"直连非200回落")

# 信箱取走后解密/校验失败单独报 -2（服务端取走即删，重试无用）
patch(CS,
"""    /** 接收端轮询自己信箱：0 还没到，1 已取到暂存，-1 失败。 */
    fun relayPullBox(session: String, keyText: String): Int {
        val key = try { unb64(keyText) } catch (e: Throwable) { ByteArray(0) }
        if (!relayBoxRegex.matches(session) || key.size != 32) return -1
        var connection: HttpURLConnection? = null
        return try {
""",
"""    /** 接收端轮询自己信箱：0 还没到，1 已取到暂存，-1 网络失败可重试，
     *  -2 已取走但解密/校验失败（[57v15] 服务端取走即删，须刷新重发）。 */
    fun relayPullBox(session: String, keyText: String): Int {
        val key = try { unb64(keyText) } catch (e: Throwable) { ByteArray(0) }
        if (!relayBoxRegex.matches(session) || key.size != 32) return -1
        var connection: HttpURLConnection? = null
        var taken = false // [57v15] 已从信箱取走
        return try {
""",
"信箱取走标记")

patch(CS,
"""            when (connection.responseCode) {
                200 -> Unit
                404 -> return 0
                else -> return -1
            }
            val text = connection.inputStream.bufferedReader().readText()
            val parts = text.trim().split(".")
            if (parts.size != 3 || parts[0] != "v1") return -1
""",
"""            when (connection.responseCode) {
                200 -> taken = true // [57v15]
                404 -> return 0
                else -> return -1
            }
            val text = connection.inputStream.bufferedReader().readText()
            val parts = text.trim().split(".")
            if (parts.size != 3 || parts[0] != "v1") return -2 // [57v15]
""",
"信箱格式失败码")

patch(CS,
"""            val plain = String(cipher.doFinal(unb64(parts[2])), Charsets.UTF_8)
            if (offerPayload(plain)) 1 else -1
        } catch (e: Throwable) {
            AppLog.e("config-sync relay box pull failed: " + e.message)
            -1
""",
"""            val plain = String(cipher.doFinal(unb64(parts[2])), Charsets.UTF_8)
            if (offerPayload(plain)) 1 else -2 // [57v15] 校验不过已取走
        } catch (e: Throwable) {
            AppLog.e("config-sync relay box pull failed: " + e.message)
            if (taken) -2 else -1 // [57v15]
""",
"信箱解密失败码")

# 接收页转圈 import
patch(PG,
"""import androidx.compose.material3.Button
""",
"""import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator // [57v15] 接收页等待转圈
""",
"转圈 import")

# 轮询：立即先拉一次，失败明示，-2 停轮询提示刷新
patch(PG,
"""    // [57v14] 本页轮询会话信箱（约 5 分钟，与二维码有效期一致）
    LaunchedEffect(round) {
        repeat(100) {
            if (ConfigSync.pending.value != null) return@LaunchedEffect
            delay(3_000)
            val result = withContext(Dispatchers.IO) {
                ConfigSync.relayPullBox(relaySession.first, relaySession.second)
            }
            if (result == 1) {
                status = "已收到配置，确认后覆盖"
                return@LaunchedEffect
            }
        }
    }
""",
"""    // [57v14] 本页轮询会话信箱（约 5 分钟，与二维码有效期一致）
    // [57v15] 立即先拉一次；失败明示重试，不再静默
    LaunchedEffect(round) {
        repeat(100) {
            if (ConfigSync.pending.value != null) return@LaunchedEffect
            val result = withContext(Dispatchers.IO) {
                ConfigSync.relayPullBox(relaySession.first, relaySession.second)
            }
            when (result) {
                1 -> {
                    status = "已收到配置，待确认"
                    return@LaunchedEffect
                }
                -2 -> {
                    status = "收到但解不开，请刷新二维码让对方重发"
                    return@LaunchedEffect
                }
                -1 -> status = "中转连接失败，正在重试…"
                else -> if (status.startsWith("中转连接失败")) {
                    status = "等待连接…"
                }
            }
            delay(3_000)
        }
        if (ConfigSync.pending.value == null) {
            status = "二维码已过期，请刷新二维码"
        }
    }
    // [57v15] 直连送达同样明示待确认（弹窗由 pending 触发）
    LaunchedEffect(pending) {
        if (pending != null) status = "已收到配置，待确认"
    }
""",
"接收页轮询明示")

# 接收页等待转圈+状态行（二维码卡内、刷新按钮上方）
patch(PG,
"""            Button(onClick = {
                ConfigSync.discardPending()
                status = "等待连接…"
                round++
            }) {
                Text("刷新二维码")
            }
""",
"""            // [57v15] 等待转圈+状态文案：等待连接/已收到待确认
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                if (pending == null) {
                    CircularProgressIndicator(modifier = Modifier.size(18.dp))
                }
                Text(
                    text = if (pending != null) "已收到配置，待确认" else status,
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                )
            }
            Button(onClick = {
                ConfigSync.discardPending()
                status = "等待连接…"
                round++
            }) {
                Text("刷新二维码")
            }
""",
"接收页转圈状态行")

print("[57v15] 补丁完成")
PYEOF
grep -q "57v15" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "57v15" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q "CircularProgressIndicator" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v15] 完成"

# === 57 v16 接收页百分比进度条（用户 2026-12-07 定）===
# 接收进度 StateFlow：等待 0%；中转下载按已收字节/Content-Length
# 真算（占 0-70%），无总长只报阶段 10%+已收字节数不编百分比；
# 解密 75%、校验 80%、待确认 90%、应用 95%、成功 100%。
# 直连 body 由 NanoHTTPD 先整包解析、拿不到逐字节进度，到达后
# 直接进校验阶段（80%），不假装逐字节。失败停在当前百分比并
# 显示失败原因；成功显示同步成功。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v16] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v16]" in text and new.splitlines() and next((l.strip() for l in new.splitlines() if "[57v16]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v16] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

CS = "app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt"
PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

patch(CS,
"""import java.io.File
""",
"""import java.io.ByteArrayOutputStream // [57v16] 中转下载按字节报进度
import java.io.File
""",
"进度 import")

# 接收进度状态（private MutableStateFlow，只读投影）
patch(CS,
"""    private val _pending = MutableStateFlow<Pending?>(null)
    val pending: StateFlow<Pending?> = _pending.asStateFlow()
""",
"""    private val _pending = MutableStateFlow<Pending?>(null)
    val pending: StateFlow<Pending?> = _pending.asStateFlow()

    // [57v16] 接收进度：百分比+文案，传完 finished 标成功/失败
    class ReceiveProgress(
        val percent: Int,
        val text: String,
        val finished: Boolean,
        val success: Boolean,
    )

    private val _receiveProgress =
        MutableStateFlow(ReceiveProgress(0, "等待连接…", false, false))
    val receiveProgress: StateFlow<ReceiveProgress> =
        _receiveProgress.asStateFlow()

    fun resetReceiveProgress() { // [57v16]
        _receiveProgress.value = ReceiveProgress(0, "等待连接…", false, false)
    }

    private fun reportReceiveProgress(percent: Int, text: String) {
        val current = _receiveProgress.value
        val next = percent.coerceIn(0, 100)
        // 已结束的上一轮不挡新一轮；同一轮内只进不退
        val value = if (current.finished) next else maxOf(current.percent, next)
        _receiveProgress.value = ReceiveProgress(value, text, false, false)
    }

    /** [57v16] 接收失败：停在当前百分比，文案带原因。 */
    fun failReceive(reason: String) {
        val current = _receiveProgress.value
        if (current.finished && current.success) return
        _receiveProgress.value =
            ReceiveProgress(current.percent, reason, true, false)
    }

    private fun succeedReceive() { // [57v16]
        _receiveProgress.value = ReceiveProgress(100, "同步成功", true, true)
    }
""",
"接收进度状态")

# 校验阶段 80% -> 待确认 90%，校验不过报失败
patch(CS,
"""    /** 接收端点收到数据后暂存，等用户在接收页确认。 */
    fun offerPayload(body: String): Boolean {
        val payload = try {
            JSONObject(body)
        } catch (e: Throwable) {
            AppLog.e("config-sync parse failed: " + e.message)
            return false
        }
        if (!validate(payload)) return false
        _pending.value = Pending(payload, summaryOf(payload))
        return true
    }

    fun discardPending() {
        _pending.value = null
    }
""",
"""    /** 接收端点收到数据后暂存，等用户在接收页确认。 */
    fun offerPayload(body: String): Boolean {
        // [57v16] 数据已整包到达（直连由 NanoHTTPD 先解析），进校验阶段
        reportReceiveProgress(80, "正在校验配置…")
        val payload = try {
            JSONObject(body)
        } catch (e: Throwable) {
            AppLog.e("config-sync parse failed: " + e.message)
            failReceive("接收失败：配置数据损坏")
            return false
        }
        if (!validate(payload)) {
            failReceive("接收失败：配置校验不过")
            return false
        }
        _pending.value = Pending(payload, summaryOf(payload))
        reportReceiveProgress(90, "已收到配置，待确认") // [57v16]
        return true
    }

    fun discardPending() {
        if (_pending.value != null) failReceive("已取消接收") // [57v16]
        _pending.value = null
    }
""",
"校验进度")

# 应用阶段 95% -> 成功 100%
patch(CS,
"""    fun applyPending(context: Context): Applied? {
        val pending = _pending.value ?: return null
        val payload = pending.payload
        if (!validate(payload)) {
            _pending.value = null
            return null
        }
""",
"""    fun applyPending(context: Context): Applied? {
        val pending = _pending.value ?: return null
        val payload = pending.payload
        reportReceiveProgress(95, "正在应用配置…") // [57v16]
        if (!validate(payload)) {
            _pending.value = null
            failReceive("同步失败：配置校验不过") // [57v16]
            return null
        }
""",
"应用进度")

patch(CS,
"""        val lxUrl = payload.optString("customLxUrl", "").ifEmpty { null }
        _pending.value = null
        return Applied(apiUrl, liveApiUrl, lxUrl)
""",
"""        val lxUrl = payload.optString("customLxUrl", "").ifEmpty { null }
        _pending.value = null
        succeedReceive() // [57v16] 100% 同步成功
        return Applied(apiUrl, liveApiUrl, lxUrl)
""",
"成功进度")

# 中转下载按字节报进度（0-70%），无总长只报阶段+字节数
patch(CS,
"""    /** 接收端轮询自己信箱：0 还没到，1 已取到暂存，-1 网络失败可重试，
""",
"""    /** [57v16] 读响应体并按已收字节报进度（下载占 0-70%）。
     *  无 Content-Length 时只报阶段 10%，文案带已收字节数，不编百分比。 */
    private fun readBodyWithProgress(connection: HttpURLConnection): String {
        val total = connection.contentLengthLong
        val output = ByteArrayOutputStream()
        val buffer = ByteArray(16 * 1024)
        var received = 0L
        reportReceiveProgress(0, "正在接收…")
        connection.inputStream.use { input ->
            while (true) {
                val count = input.read(buffer)
                if (count < 0) break
                output.write(buffer, 0, count)
                received += count
                val percent = if (total > 0) {
                    (received * 70 / total).toInt().coerceIn(0, 70)
                } else {
                    10
                }
                val receivedKb = if (received > 0) {
                    maxOf(1L, received / 1024)
                } else {
                    0L
                }
                val sizeText = if (total > 0) {
                    receivedKb.toString() + "KB/" +
                        maxOf(1L, total / 1024).toString() + "KB"
                } else {
                    receivedKb.toString() + "KB"
                }
                reportReceiveProgress(percent, "正在接收 " + sizeText)
            }
        }
        reportReceiveProgress(70, "接收完成，正在解密…")
        return String(output.toByteArray(), Charsets.UTF_8)
    }

    /** 接收端轮询自己信箱：0 还没到，1 已取到暂存，-1 网络失败可重试，
""",
"下载进度函数")

# 信箱下载走字节进度，格式/解密失败报失败原因
patch(CS,
"""            val text = connection.inputStream.bufferedReader().readText()
            val parts = text.trim().split(".")
            if (parts.size != 3 || parts[0] != "v1") return -2 // [57v15]
""",
"""            val text = readBodyWithProgress(connection) // [57v16]
            val parts = text.trim().split(".")
            if (parts.size != 3 || parts[0] != "v1") {
                failReceive("接收失败：数据格式不对，请刷新二维码让对方重发")
                return -2 // [57v15]
            }
            reportReceiveProgress(75, "正在解密…") // [57v16]
""",
"信箱下载进度")

patch(CS,
"""            if (offerPayload(plain)) 1 else -2 // [57v15] 校验不过已取走
        } catch (e: Throwable) {
            AppLog.e("config-sync relay box pull failed: " + e.message)
            if (taken) -2 else -1 // [57v15]
""",
"""            if (offerPayload(plain)) 1 else -2 // [57v15] 校验不过已取走
        } catch (e: Throwable) {
            AppLog.e("config-sync relay box pull failed: " + e.message)
            if (taken) {
                // [57v16] 已取走后失败（下载中断/解密失败）明示原因
                failReceive("接收失败：解密失败，请刷新二维码让对方重发")
                -2
            } else {
                -1 // [57v15]
            }
""",
"信箱失败进度")

# 旧取件码下载同样走字节进度+失败原因
patch(CS,
"""            when (val responseCode = connection.responseCode) {
                200 -> Unit
                404 -> return "取件失败：已过期或已被取走，让对方重新发送"
                else -> return "取件失败：服务器返回 " + responseCode
            }
            val text = connection.inputStream.bufferedReader().readText()
            val parts = text.trim().split(".")
            if (parts.size != 3 || parts[0] != "v1") {
                return "取到的内容不对，已丢弃"
            }
""",
"""            when (val responseCode = connection.responseCode) {
                200 -> Unit
                404 -> {
                    failReceive("接收失败：已过期或已被取走") // [57v16]
                    return "取件失败：已过期或已被取走，让对方重新发送"
                }
                else -> {
                    failReceive("接收失败：中转服务器返回 " + responseCode)
                    return "取件失败：服务器返回 " + responseCode
                }
            }
            val text = readBodyWithProgress(connection) // [57v16]
            val parts = text.trim().split(".")
            if (parts.size != 3 || parts[0] != "v1") {
                failReceive("接收失败：取到的内容不对，已丢弃") // [57v16]
                return "取到的内容不对，已丢弃"
            }
            reportReceiveProgress(75, "正在解密…") // [57v16]
""",
"取件下载进度")

patch(CS,
"""        } catch (e: Throwable) {
            AppLog.e("config-sync relay pull failed: " + e.message)
            "取件失败：连不上中转服务器或解密失败"
""",
"""        } catch (e: Throwable) {
            AppLog.e("config-sync relay pull failed: " + e.message)
            failReceive("接收失败：连不上中转服务器或解密失败") // [57v16]
            "取件失败：连不上中转服务器或解密失败"
""",
"取件失败进度")

# 接收页进度条 import
patch(PG,
"""import androidx.compose.material3.CircularProgressIndicator // [57v15] 接收页等待转圈
""",
"""import androidx.compose.material3.CircularProgressIndicator // [57v15] 接收页等待转圈
import androidx.compose.material3.LinearProgressIndicator // [57v16] 接收进度条
""",
"进度条 import")

patch(PG,
"""    val pending by ConfigSync.pending.collectAsState()
""",
"""    val pending by ConfigSync.pending.collectAsState()
    val receiveProgress by ConfigSync.receiveProgress.collectAsState() // [57v16]
    // [57v16] 进接收页重置进度（已有待确认配置时不重置）
    LaunchedEffect(Unit) {
        if (ConfigSync.pending.value == null) ConfigSync.resetReceiveProgress()
    }
""",
"进度收集")

patch(PG,
"""        if (ConfigSync.pending.value == null) {
            status = "二维码已过期，请刷新二维码"
        }
""",
"""        if (ConfigSync.pending.value == null) {
            status = "二维码已过期，请刷新二维码"
            ConfigSync.failReceive("接收失败：二维码已过期，请刷新二维码") // [57v16]
        }
""",
"过期失败进度")

# 进度条+百分比+成功/失败文案（替换 v15 转圈状态行）
patch(PG,
"""            // [57v15] 等待转圈+状态文案：等待连接/已收到待确认
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                if (pending == null) {
                    CircularProgressIndicator(modifier = Modifier.size(18.dp))
                }
                Text(
                    text = if (pending != null) "已收到配置，待确认" else status,
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurface,
                )
            }
""",
"""            // [57v16] 接收进度条+百分比，传完实时显示成功/失败
            Column(
                modifier = Modifier.fillMaxWidth(),
                verticalArrangement = Arrangement.spacedBy(6.dp),
            ) {
                LinearProgressIndicator(
                    progress = { receiveProgress.percent / 100f },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(6.dp),
                    color = if (receiveProgress.finished &&
                        !receiveProgress.success
                    ) {
                        MaterialTheme.colorScheme.error
                    } else {
                        MaterialTheme.colorScheme.primary
                    },
                    trackColor = MaterialTheme.colorScheme.surfaceContainerHighest,
                    drawStopIndicator = {},
                )
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    if (!receiveProgress.finished && pending == null) {
                        CircularProgressIndicator(modifier = Modifier.size(18.dp))
                    }
                    Text(
                        text = (when {
                            pending != null -> "已收到配置，待确认"
                            receiveProgress.finished -> receiveProgress.text
                            status.startsWith("中转连接失败") -> status
                            else -> receiveProgress.text
                        }) + " " + receiveProgress.percent + "%",
                        style = MaterialTheme.typography.bodyMedium,
                        color = if (receiveProgress.finished &&
                            !receiveProgress.success
                        ) {
                            MaterialTheme.colorScheme.error
                        } else {
                            MaterialTheme.colorScheme.onSurface
                        },
                    )
                }
            }
""",
"接收进度条 UI")

patch(PG,
"""            Button(onClick = {
                ConfigSync.discardPending()
                status = "等待连接…"
                round++
            }) {
                Text("刷新二维码")
            }
""",
"""            Button(onClick = {
                ConfigSync.discardPending()
                ConfigSync.resetReceiveProgress() // [57v16] 刷新回 0%
                status = "等待连接…"
                round++
            }) {
                Text("刷新二维码")
            }
""",
"刷新重置进度")

print("[57v16] 补丁完成")
PYEOF
grep -q "57v16" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "57v16" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q "LinearProgressIndicator" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v16] 完成"

# === 57 v17 接收页扫码识别状态（用户 2026-12-07 定）===
# 没扫之前接收页只显示静态"等待扫码"，不转圈不显示百分比；
# 发送端扫码解析后立即通知接收端：新版二维码（version>=3）先
# 直连 ping（只验令牌不消费），连不上投中转 presence 标记
# （由会话派生的独立信箱号，不占数据信箱、不用改中转协议）；
# 接收端识别到才显示"等待接收"+转圈+进度条。旧版二维码不
# 直连 ping（旧端点会消费令牌），只投 presence 标记无副作用；
# 旧发送端无通知时数据到达同样点亮进度。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v17] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v17]" in text and new.splitlines() and next((l.strip() for l in new.splitlines() if "[57v17]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v17] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

CS = "app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt"
PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"
RQ = "app/src/main/java/com/github/avbox/osc/server/ConfigSyncRequestProcess.kt"

# 已扫码状态：识别到对方扫码才点亮转圈+进度
patch(CS,
"""    private val _receiveProgress =
        MutableStateFlow(ReceiveProgress(0, "等待连接…", false, false))
    val receiveProgress: StateFlow<ReceiveProgress> =
        _receiveProgress.asStateFlow()

    fun resetReceiveProgress() { // [57v16]
        _receiveProgress.value = ReceiveProgress(0, "等待连接…", false, false)
    }
""",
"""    private val _receiveProgress =
        MutableStateFlow(ReceiveProgress(0, "等待扫码", false, false)) // [57v17]
    val receiveProgress: StateFlow<ReceiveProgress> =
        _receiveProgress.asStateFlow()

    // [57v17] 对方已扫码：识别到才显示等待接收+转圈+进度
    private val _peerScanned = MutableStateFlow(false)
    val peerScanned: StateFlow<Boolean> = _peerScanned.asStateFlow()

    fun markPeerScanned() { // [57v17]
        if (_peerScanned.value) return
        _peerScanned.value = true
        reportReceiveProgress(0, "等待接收…")
    }

    fun resetReceiveProgress() { // [57v16]
        _peerScanned.value = false // [57v17] 回到未扫码静态状态
        _receiveProgress.value = ReceiveProgress(0, "等待扫码", false, false)
    }
""",
"已扫码状态")

# 直连 ping 只验令牌不消费（数据发送还要用同一令牌）
patch(CS,
"""        tokenValue = ""
        tokenExpiry = 0L
        return true
    }
""",
"""        tokenValue = ""
        tokenExpiry = 0L
        return true
    }

    /** [57v17] 只验令牌不消费，供扫码 ping 用。 */
    @Synchronized
    fun peekToken(token: String?): Boolean {
        if (token.isNullOrEmpty() || tokenValue.isEmpty()) return false
        if (System.currentTimeMillis() > tokenExpiry) return false
        return token == tokenValue
    }
""",
"令牌只验不消费")

# 数据到达即视为已扫码（旧发送端无通知时同样点亮进度）
patch(CS,
"""        // [57v16] 数据已整包到达（直连由 NanoHTTPD 先解析），进校验阶段
        reportReceiveProgress(80, "正在校验配置…")
""",
"""        _peerScanned.value = true // [57v17] 数据到达即已扫码
        // [57v16] 数据已整包到达（直连由 NanoHTTPD 先解析），进校验阶段
        reportReceiveProgress(80, "正在校验配置…")
""",
"数据到达点亮")

patch(CS,
"""        reportReceiveProgress(0, "正在接收…")
""",
"""        _peerScanned.value = true // [57v17] 数据到达即已扫码
        reportReceiveProgress(0, "正在接收…")
""",
"下载到达点亮")

# 扫码通知：直连 ping 优先，失败投中转 presence 标记
patch(CS,
"""    /** 发送端把数据包加密投进接收端会话信箱。 */
""",
"""    // [57v17] presence 信箱号由会话派生，与数据信箱互不占用，
    // 沿用现有 /push?box=、/pull?box= 协议，中转端不用改。
    private fun presenceBox(session: String): String {
        val digest = MessageDigest.getInstance("SHA-256")
            .digest(("harbox-presence:" + session).toByteArray(Charsets.UTF_8))
        return digest.joinToString("") { "%02x".format(it) }.substring(0, 32)
    }

    /** [57v17] 发送端扫码后立即通知接收端（失败静默，不挡发送）。
     *  version>=3 才直连 ping，旧版端点会消费令牌、只投 presence。 */
    fun notifyScanned(
        host: String, port: Int, token: String,
        relayRaw: String, session: String, version: Int,
    ) {
        if (version >= 3 && host.isNotEmpty() && port in 1..65535) {
            var connection: HttpURLConnection? = null
            try {
                val url = "http://" + host + ":" + port +
                    "/config-sync?token=" + token + "&ping=1"
                connection = (URL(url).openConnection() as HttpURLConnection).apply {
                    requestMethod = "POST"
                    connectTimeout = 2_000
                    readTimeout = 3_000
                    doOutput = true
                }
                connection.outputStream.use {
                    it.write("ping".toByteArray(Charsets.UTF_8))
                }
                if (connection.responseCode == 200) return
            } catch (e: Throwable) {
                AppLog.e("config-sync scan ping failed: " + e.message)
            } finally {
                connection?.disconnect()
            }
        }
        val relay = relayRaw.trim().trimEnd('/')
        if (!relay.startsWith("https://") || !relayBoxRegex.matches(session)) return
        var connection: HttpURLConnection? = null
        try {
            connection = (URL(relay + "/push?box=" + presenceBox(session))
                .openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 5_000
                readTimeout = 10_000
                doOutput = true
                setRequestProperty("Content-Type", "text/plain; charset=utf-8")
            }
            connection.outputStream.use {
                it.write("presence".toByteArray(Charsets.UTF_8))
            }
            connection.responseCode // 200 已标记，409 已标记过，都算通知到
        } catch (e: Throwable) {
            AppLog.e("config-sync scan presence failed: " + e.message)
        } finally {
            connection?.disconnect()
        }
    }

    /** [57v17] 接收端查 presence 标记：取到即已扫码（取走即删）。 */
    fun relayPullPresence(session: String): Boolean {
        if (_peerScanned.value) return true
        if (!relayBoxRegex.matches(session)) return false
        var connection: HttpURLConnection? = null
        return try {
            connection = (URL(relayUrl() + "/pull?box=" + presenceBox(session))
                .openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 5_000
                readTimeout = 10_000
            }
            if (connection.responseCode == 200) {
                markPeerScanned()
                true
            } else {
                false
            }
        } catch (e: Throwable) {
            false
        } finally {
            connection?.disconnect()
        }
    }

    /** 发送端把数据包加密投进接收端会话信箱。 */
""",
"扫码通知")

# 接收端点 ping：验令牌不消费，点亮已扫码状态
patch(RQ,
"""        val body = files?.get("postData") ?: params?.get("postData") ?: ""
""",
"""        // [57v17] 扫码 ping：只验令牌不消费，接收页点亮等待接收
        if (params?.get("ping") == "1") {
            if (!ConfigSync.peekToken(params?.get("token"))) {
                return RemoteServer.createPlainTextResponse(
                    NanoHTTPD.Response.Status.FORBIDDEN, "bad token",
                )
            }
            ConfigSync.markPeerScanned()
            return RemoteServer.createPlainTextResponse(
                NanoHTTPD.Response.Status.OK, "OK",
            )
        }
        val body = files?.get("postData") ?: params?.get("postData") ?: ""
""",
"端点 ping")

# 接收页收集已扫码状态
patch(PG,
"""    val receiveProgress by ConfigSync.receiveProgress.collectAsState() // [57v16]
""",
"""    val receiveProgress by ConfigSync.receiveProgress.collectAsState() // [57v16]
    val peerScanned by ConfigSync.peerScanned.collectAsState() // [57v17]
""",
"已扫码收集")

patch(PG,
"""    var status by remember { mutableStateOf("等待连接…") }
""",
"""    var status by remember { mutableStateOf("等待扫码") } // [57v17]
""",
"接收页初始状态")

# 二维码 version 3：发送端据此决定能否直连 ping
patch(PG,
"""            .put("version", 2)
""",
"""            .put("version", 3) // [57v17] 支持扫码 ping
""",
"二维码版本")

# 轮询同时查 presence，识别更快（1.5 秒一轮，仍约 5 分钟）
patch(PG,
"""    LaunchedEffect(round) {
        repeat(100) {
            if (ConfigSync.pending.value != null) return@LaunchedEffect
            val result = withContext(Dispatchers.IO) {
                ConfigSync.relayPullBox(relaySession.first, relaySession.second)
            }
            when (result) {
                1 -> {
                    status = "已收到配置，待确认"
                    return@LaunchedEffect
                }
                -2 -> {
                    status = "收到但解不开，请刷新二维码让对方重发"
                    return@LaunchedEffect
                }
                -1 -> status = "中转连接失败，正在重试…"
                else -> if (status.startsWith("中转连接失败")) {
                    status = "等待连接…"
                }
            }
            delay(3_000)
        }
""",
"""    LaunchedEffect(round) {
        repeat(200) { // [57v17] 1.5 秒一轮，扫码识别更快
            if (ConfigSync.pending.value != null) return@LaunchedEffect
            val result = withContext(Dispatchers.IO) {
                // [57v17] 先查扫码 presence，再拉数据信箱
                if (!ConfigSync.peerScanned.value) {
                    ConfigSync.relayPullPresence(relaySession.first)
                }
                ConfigSync.relayPullBox(relaySession.first, relaySession.second)
            }
            when (result) {
                1 -> {
                    status = "已收到配置，待确认"
                    return@LaunchedEffect
                }
                -2 -> {
                    status = "收到但解不开，请刷新二维码让对方重发"
                    return@LaunchedEffect
                }
                -1 -> status = "中转连接失败，正在重试…"
                else -> if (status.startsWith("中转连接失败")) {
                    status = if (ConfigSync.peerScanned.value) {
                        "等待接收…"
                    } else {
                        "等待扫码"
                    }
                }
            }
            delay(1_500)
        }
""",
"轮询 presence")

patch(PG,
"""    LaunchedEffect(pending) {
        if (pending != null) status = "已收到配置，待确认"
    }
""",
"""    LaunchedEffect(pending) {
        if (pending != null) status = "已收到配置，待确认"
    }
    // [57v17] 识别到扫码后状态行改等待接收
    LaunchedEffect(peerScanned) {
        if (peerScanned && pending == null) status = "等待接收…"
    }
""",
"扫码状态行")

# 未扫码只显示静态等待扫码，不转圈不显示百分比
patch(PG,
"""            // [57v16] 接收进度条+百分比，传完实时显示成功/失败
            Column(
""",
"""            // [57v17] 未扫码只显示静态等待扫码，识别到才转圈+进度
            if (!peerScanned && pending == null &&
                !(receiveProgress.finished && receiveProgress.success)
            ) {
                Text(
                    text = if (receiveProgress.finished) {
                        receiveProgress.text
                    } else {
                        "等待扫码"
                    },
                    style = MaterialTheme.typography.bodyMedium,
                    color = if (receiveProgress.finished) {
                        MaterialTheme.colorScheme.error
                    } else {
                        MaterialTheme.colorScheme.onSurfaceVariant
                    },
                )
            } else Column(
""",
"未扫码静态状态")

patch(PG,
"""                status = "等待连接…"
                round++
""",
"""                status = "等待扫码" // [57v17] 刷新回未扫码静态状态
                round++
""",
"刷新状态")

# 发送端解析带 version，扫码后立即通知
patch(PG,
"""private class QrTarget(
    val host: String,
    val port: Int,
    val token: String,
    val relay: String,
    val session: String,
    val key: String,
)
""",
"""private class QrTarget(
    val host: String,
    val port: Int,
    val token: String,
    val relay: String,
    val session: String,
    val key: String,
    val version: Int, // [57v17] 二维码版本，决定能否直连 ping
)
""",
"目标带版本")

patch(PG,
"""        QrTarget(
            host, port, token,
            json.optString("relay", ""), session, json.optString("key", ""),
        )
""",
"""        QrTarget(
            host, port, token,
            json.optString("relay", ""), session, json.optString("key", ""),
            json.optInt("version", 1), // [57v17]
        )
""",
"解析版本")

patch(PG,
"""        if (parseQrContent(content) == null) {
            status = "二维码不对，请扫对方接收页的二维码"
            return
        }
        scanned = content
""",
"""        val target = parseQrContent(content)
        if (target == null) {
            status = "二维码不对，请扫对方接收页的二维码"
            return
        }
        // [57v17] 扫码解析后立即通知接收端点亮等待接收
        scope.launch {
            withContext(Dispatchers.IO) {
                ConfigSync.notifyScanned(
                    target.host, target.port, target.token,
                    target.relay, target.session, target.version,
                )
            }
        }
        scanned = content
""",
"扫码立即通知")

print("[57v17] 补丁完成")
PYEOF
grep -q "57v17" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "57v17" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q "57v17" avbox/app/src/main/java/com/github/avbox/osc/server/ConfigSyncRequestProcess.kt
grep -q "notifyScanned" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
grep -q "peerScanned" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v17] 完成"

# === 57 v18 接收页三段状态（用户 2026-12-07 定）===
# 未扫码静态等待扫码；扫到后等待接收+转圈，不显示百分比进度条；
# 开始接收数据后文案变正在接收，才显示百分比进度条；完成成功/失败。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v18] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v18]" in text and new.splitlines() and next((l.strip() for l in new.splitlines() if "[57v18]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v18] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

# 等待接收只转圈；开始接收（正在接收/解密/校验/已收到/应用，
# 或百分比已推进、待确认、成功）才显示进度条+百分比
patch(PG,
"""            } else Column(
                modifier = Modifier.fillMaxWidth(),
                verticalArrangement = Arrangement.spacedBy(6.dp),
            ) {
                LinearProgressIndicator(
""",
"""            } else Column(
                modifier = Modifier.fillMaxWidth(),
                verticalArrangement = Arrangement.spacedBy(6.dp),
            ) {
                // [57v18] 开始接收后才显示百分比进度条，等待接收只转圈
                val receiving = pending != null ||
                    receiveProgress.percent > 0 ||
                    receiveProgress.text.startsWith("正在") ||
                    receiveProgress.text.startsWith("已收到") ||
                    (receiveProgress.finished && receiveProgress.success)
                if (receiving) LinearProgressIndicator(
""",
"进度条显示时机")

patch(PG,
"""                        }) + " " + receiveProgress.percent + "%",
""",
"""                        }) + if (receiving) {
                            " " + receiveProgress.percent + "%"
                        } else {
                            ""
                        }, // [57v18] 等待接收不显示百分比
""",
"百分比显示时机")

print("[57v18] 补丁完成")
PYEOF
grep -q "57v18" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v18] 完成"

# === 57 v19 配置同步提速（用户 2026-12-07 实机慢）===
# 直连短超时快速回落中转；扫码 ping/presence 超时收紧；
# 接收轮询 0.7 秒一轮且数据信箱优先于 presence 查询。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v19] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v19]" in text and new.splitlines() and next((l.strip() for l in new.splitlines() if "[57v19]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v19] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

CS = "app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt"
PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

# 直连试探收紧：局域网内 1.2 秒连不上基本就是不在同一网，
# 不再等满 3+8 秒才回落中转
patch(CS,
"""        sendPayloadInternal(host, port, token, body, 3_000, 8_000)
""",
"""        sendPayloadInternal(host, port, token, body, 1_200, 4_000) // [57v19] 直连短超时快速回落
""",
"直连超时")

# 扫码 ping 收紧：ping 失败后还要投 presence 标记，
# 原 2+3 秒串行等待拖慢接收页点亮
patch(CS,
"""                connection = (URL(url).openConnection() as HttpURLConnection).apply {
                    requestMethod = "POST"
                    connectTimeout = 2_000
                    readTimeout = 3_000
""",
"""                connection = (URL(url).openConnection() as HttpURLConnection).apply {
                    requestMethod = "POST"
                    connectTimeout = 800 // [57v19] ping 短超时
                    readTimeout = 1_200
""",
"ping 超时")

# presence 投递/查询与信箱拉取超时收紧，轮询不被单次请求拖住
patch(CS,
"""            connection = (URL(relay + "/push?box=" + presenceBox(session))
                .openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 5_000
                readTimeout = 10_000
""",
"""            connection = (URL(relay + "/push?box=" + presenceBox(session))
                .openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 3_000 // [57v19] presence 投递短超时
                readTimeout = 5_000
""",
"presence 投递超时")

patch(CS,
"""            connection = (URL(relayUrl() + "/pull?box=" + presenceBox(session))
                .openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 5_000
                readTimeout = 10_000
""",
"""            connection = (URL(relayUrl() + "/pull?box=" + presenceBox(session))
                .openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 3_000 // [57v19] presence 查询短超时
                readTimeout = 5_000
""",
"presence 查询超时")

patch(CS,
"""            connection = (URL(relayUrl() + "/pull?box=" + session)
                .openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 10_000
                readTimeout = 15_000
""",
"""            connection = (URL(relayUrl() + "/pull?box=" + session)
                .openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 5_000 // [57v19] 信箱拉取短超时
                readTimeout = 8_000
""",
"信箱拉取超时")

# 接收轮询：数据信箱优先，presence 只在数据还没到时顺带查，
# 不再每轮串行两次请求；间隔 1.5 秒改 0.7 秒（轮数补足约 5 分钟）
patch(PG,
"""        repeat(200) { // [57v17] 1.5 秒一轮，扫码识别更快
            if (ConfigSync.pending.value != null) return@LaunchedEffect
            val result = withContext(Dispatchers.IO) {
                // [57v17] 先查扫码 presence，再拉数据信箱
                if (!ConfigSync.peerScanned.value) {
                    ConfigSync.relayPullPresence(relaySession.first)
                }
                ConfigSync.relayPullBox(relaySession.first, relaySession.second)
            }
""",
"""        repeat(430) { // [57v19] 0.7 秒一轮，约 5 分钟
            if (ConfigSync.pending.value != null) return@LaunchedEffect
            val result = withContext(Dispatchers.IO) {
                // [57v19] 数据信箱优先，presence 顺带查，不串行拖慢取件
                val box = ConfigSync.relayPullBox(relaySession.first, relaySession.second)
                if (box == 0 && !ConfigSync.peerScanned.value) {
                    ConfigSync.relayPullPresence(relaySession.first)
                }
                box
            }
""",
"轮询顺序")

patch(PG,
"""            delay(1_500)
""",
"""            delay(700) // [57v19] 轮询加密
""",
"轮询间隔")

print("[57v19] 补丁完成")
PYEOF
grep -q "57v19" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "57v19" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v19] 完成"

# === 57 v20 局域网/中转分类（用户 2026-12-07 提议先分类不用试）===
# 发送端扫码后比对本机网段与二维码局域网地址：同网段直接直连、
# 不同网段直接中转，不再串行试探；直连失败仍回落中转兜底。
# 发送页/接收页显示走的通道（局域网/中转）。
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("avbox")
def patch(rel, old, new, label):
    path = root / rel
    if not path.is_file():
        print(f"[57v20] ERROR 缺文件 {rel}", file=sys.stderr); sys.exit(1)
    text = path.read_text(encoding="utf-8")
    if "[57v20]" in text and new.splitlines() and next((l.strip() for l in new.splitlines() if "[57v20]" in l), new.splitlines()[0].strip()) in text:
        return
    count = text.count(old)
    if count != 1:
        print(f"[57v20] ERROR {label} 锚点异常（期望 1，实际 {count}）", file=sys.stderr); sys.exit(1)
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

CS = "app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt"
PG = "app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt"

# 接收通道状态：局域网/中转，接收页显示
patch(CS,
"""    fun markPeerScanned() { // [57v17]
        if (_peerScanned.value) return
        _peerScanned.value = true
        reportReceiveProgress(0, "等待接收…")
    }
""",
"""    // [57v20] 本次接收走的通道（局域网/中转），未识别为 null
    private val _receiveChannel = MutableStateFlow<String?>(null)
    val receiveChannel: StateFlow<String?> = _receiveChannel.asStateFlow()

    fun markPeerScanned(channel: String = "局域网") { // [57v17]
        _receiveChannel.value = channel // [57v20]
        if (_peerScanned.value) return
        _peerScanned.value = true
        reportReceiveProgress(0, "等待接收…")
    }
""",
"接收通道状态")

patch(CS,
"""        _peerScanned.value = false // [57v17] 回到未扫码静态状态
""",
"""        _peerScanned.value = false // [57v17] 回到未扫码静态状态
        _receiveChannel.value = null // [57v20]
""",
"重置通道")

# 扫码通知带分类：中转分类不试直连 ping，只投 presence（带通道标记）
patch(CS,
"""    fun notifyScanned(
        host: String, port: Int, token: String,
        relayRaw: String, session: String, version: Int,
    ) {
        if (version >= 3 && host.isNotEmpty() && port in 1..65535) {
""",
"""    fun notifyScanned(
        host: String, port: Int, token: String,
        relayRaw: String, session: String, version: Int,
        channel: String = "局域网", // [57v20] 网段分类结果
    ) {
        // [57v20] 分类为中转时不试直连 ping，直接投 presence
        if (channel == "局域网" && version >= 3 &&
            host.isNotEmpty() && port in 1..65535
        ) {
""",
"通知分类")

patch(CS,
"""            connection.outputStream.use {
                it.write("presence".toByteArray(Charsets.UTF_8))
            }
""",
"""            connection.outputStream.use {
                // [57v20] presence 带通道，接收页显示局域网/中转
                val mark = if (channel == "中转") {
                    "presence:relay"
                } else {
                    "presence:lan"
                }
                it.write(mark.toByteArray(Charsets.UTF_8))
            }
""",
"presence 通道标记")

patch(CS,
"""            if (connection.responseCode == 200) {
                markPeerScanned()
                true
""",
"""            if (connection.responseCode == 200) {
                // [57v20] 读 presence 通道标记（旧版无标记按局域网）
                val mark = runCatching {
                    connection.inputStream.bufferedReader().readText()
                }.getOrDefault("")
                markPeerScanned(if (mark.contains("relay")) "中转" else "局域网")
                true
""",
"presence 读通道")

# 数据从信箱到达即中转通道（直连失败回落时也更新显示）
patch(CS,
"""                200 -> taken = true // [57v15]
""",
"""                200 -> {
                    taken = true // [57v15]
                    _receiveChannel.value = "中转" // [57v20]
                    _peerScanned.value = true // [57v20]
                }
""",
"信箱通道")

# 接收页显示通道
patch(PG,
"""    val peerScanned by ConfigSync.peerScanned.collectAsState() // [57v17]
""",
"""    val peerScanned by ConfigSync.peerScanned.collectAsState() // [57v17]
    val receiveChannel by ConfigSync.receiveChannel.collectAsState() // [57v20]
""",
"接收页通道状态")

patch(PG,
"""                    Text(
                        text = (when {
""",
"""                    Text(
                        // [57v20] 状态前显示通道：局域网/中转
                        text = (receiveChannel?.let { it + " · " } ?: "") + (when {
""",
"接收页通道显示")

# 发送端扫码即分类，状态明示通道，通知按分类走
patch(PG,
"""        // [57v17] 扫码解析后立即通知接收端点亮等待接收
        scope.launch {
            withContext(Dispatchers.IO) {
                ConfigSync.notifyScanned(
                    target.host, target.port, target.token,
                    target.relay, target.session, target.version,
                )
            }
        }
        scanned = content
        status = "已扫到对方设备，选择要同步的内容"
""",
"""        // [57v20] 先按网段分类：同网段局域网，不同网段中转，不试探
        val channel = syncChannel(target.host)
        // [57v17] 扫码解析后立即通知接收端点亮等待接收
        scope.launch {
            withContext(Dispatchers.IO) {
                ConfigSync.notifyScanned(
                    target.host, target.port, target.token,
                    target.relay, target.session, target.version,
                    channel,
                )
            }
        }
        scanned = content
        status = "已扫到对方设备（" + channel + "），选择要同步的内容" // [57v20]
""",
"扫码分类")

# 发送按分类走：中转分类跳过直连试探；局域网直连失败仍回落中转
patch(PG,
"""        status = "正在发送（优先局域网直连）…" // [57v8]
""",
"""        val channel = syncChannel(parsed.host) // [57v20] 网段分类
        status = if (channel == "局域网") {
            "正在通过局域网发送…" // [57v20]
        } else {
            "正在通过中转发送…" // [57v20]
        }
""",
"发送分类状态")

patch(PG,
"""                        val direct = if (parsed.host.isEmpty()) {
                            false to "" // [57v14] 无局域网地址直接走信箱
""",
"""                        // [57v20] 分类为中转不试直连；局域网失败仍回落下方中转
                        val direct = if (parsed.host.isEmpty() ||
                            channel == "中转"
                        ) {
                            false to "" // [57v14] 无局域网地址直接走信箱
""",
"中转跳过直连")

patch(PG,
"""                            null to if (box.first) {
                                "局域网连不上，已改走中转发送，等对方在接收页确认"
                            } else {
                                "局域网连不上，中转发送也失败：" + box.second
                            }
""",
"""                            null to if (box.first) {
                                // [57v20] 区分直接中转与直连失败回落
                                if (channel == "中转") {
                                    "已通过中转发送，等对方在接收页确认"
                                } else {
                                    "局域网连不上，已改走中转发送，等对方在接收页确认"
                                }
                            } else {
                                "中转发送失败：" + box.second // [57v20]
                            }
""",
"中转结果文案")

# 网段分类实现：本机任一私有 IPv4 接口与目标同网段（按接口前缀长）判局域网
patch(PG,
"""private fun isPrivateIpv4(host: String): Boolean {
""",
"""// [57v20] 通道分类：目标地址与本机任一接口同网段走局域网，否则中转。
// 同网段巧合（不同网络同为 192.168.1.x）直连失败仍回落中转兜底。
private fun syncChannel(host: String): String {
    if (host.isEmpty() || !isPrivateIpv4(host)) return "中转"
    val target = ipv4ToLong(host) ?: return "中转"
    return try {
        val interfaces = NetworkInterface.getNetworkInterfaces()
            ?: return "中转"
        for (networkInterface in interfaces) {
            if (!networkInterface.isUp || networkInterface.isLoopback) continue
            val name = networkInterface.name.lowercase()
            if (name.startsWith("tun") || name.startsWith("ppp")) continue
            for (interfaceAddress in networkInterface.interfaceAddresses) {
                val address = interfaceAddress.address
                if (address !is Inet4Address || address.isLoopbackAddress) {
                    continue
                }
                val localHost = address.hostAddress ?: continue
                if (!isPrivateIpv4(localHost)) continue
                val local = ipv4ToLong(localHost) ?: continue
                val prefix = interfaceAddress.networkPrefixLength.toInt()
                if (prefix !in 0..32) continue
                val mask = if (prefix == 0) {
                    0L
                } else {
                    (-1L shl (32 - prefix)) and 0xFFFFFFFFL
                }
                if ((local and mask) == (target and mask)) return "局域网"
            }
        }
        "中转"
    } catch (e: Throwable) {
        "中转"
    }
}

private fun ipv4ToLong(host: String): Long? { // [57v20]
    val parts = host.split(".")
    if (parts.size != 4) return null
    var value = 0L
    for (part in parts) {
        val number = part.toIntOrNull() ?: return null
        if (number !in 0..255) return null
        value = (value shl 8) or number.toLong()
    }
    return value
}

private fun isPrivateIpv4(host: String): Boolean {
""",
"网段分类函数")

print("[57v20] 补丁完成")
PYEOF
grep -q "57v20" avbox/app/src/main/java/com/github/avbox/osc/util/ConfigSync.kt
grep -q "57v20" avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigSyncPage.kt
echo "[57v20] 完成"

# === 57 v21 myMusic 包名迁移（2026-12-09 构建红修）===
# 上游 v1.1.156 包名 com.mytv.mymusic -> com.github.mytv.music，
# ConfigSyncActivity 的 LxSources import 改新包（v3 注入行同步改，尾块修已生成文件）。
python3 - <<'PYEOF57V21'
import pathlib, sys
rel = "avbox/app/src/main/java/com/github/avbox/osc/ui/ConfigSyncActivity.kt"
path = pathlib.Path(rel)
if not path.is_file():
    print("[57v21] ERROR 缺文件 " + rel, file=sys.stderr); sys.exit(1)
text = path.read_text(encoding="utf-8")
old = "import com.mytv.mymusic.data.lx.LxSources"
new = "import com.github.mytv.music.data.lx.LxSources"
if old in text:
    if text.count(old) != 1:
        print("[57v21] ERROR LxSources 锚点异常", file=sys.stderr); sys.exit(1)
    text = text.replace(old, new, 1)
    path.write_text(text, encoding="utf-8")
if text.count(new) != 1 or old in text:
    print("[57v21] ERROR LxSources import 未改好", file=sys.stderr); sys.exit(1)
print("[57v21] 补丁完成")
PYEOF57V21
grep -q "57v21" avbox/app/src/main/java/com/github/avbox/osc/ui/ConfigSyncActivity.kt || grep -q "com.github.mytv.music.data.lx.LxSources" avbox/app/src/main/java/com/github/avbox/osc/ui/ConfigSyncActivity.kt
echo "[57v21] 完成"
# === 57 v22 配置同步数据真实性（2026-12-17 第3批3a）：逐项回传成功/跳过/失败+原因，
# 全成且落盘回读校验过才100%同步成功；部分成功停95%明说；lxUrl异步导入终态回填，不再无条件100/Toast假成功 ===
python3 - <<'PYEOF57V22'
import pathlib, sys
ROOT = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc")
FILES = {
 "sync": ROOT/"util/ConfigSync.kt",
 "page": ROOT/"ui/page/ConfigSyncPage.kt",
 "act": ROOT/"ui/ConfigSyncActivity.kt",
}
def die(m):
    print("[57v22] ERROR "+m, file=sys.stderr); sys.exit(1)
texts={}
for k,p in FILES.items():
    if not p.is_file(): die("缺文件 "+str(p))
    texts[k]=p.read_text(encoding="utf-8")
if "[57v22]" in texts["sync"]:
    for tok in ["finishReceive22","finishCustomLxUrl22","部分成功"]:
        if tok not in texts["sync"]: die("已有[57v22]但缺 "+tok)
    if "[57v22]" not in texts["page"] or "[57v22]" not in texts["act"]:
        die("已有[57v22]但 page/act 未齐")
    print("[57v22] 已应用，跳过")
    sys.exit(0)

def rep(key, old, new, label):
    c=texts[key].count(old)
    if c!=1: die(f"锚点计数不符 {label} 期望1实际{c}")
    texts[key]=texts[key].replace(old,new,1)

# Applied 带逐项汇总与是否终态
rep("sync",
 '    class Applied(val apiUrl: String?, val liveApiUrl: String?, val lxUrl: String?) // [57v3]',
 '    class Applied(val apiUrl: String?, val liveApiUrl: String?, val lxUrl: String?, val summary: String = "", val complete: Boolean = true) // [57v3][57v22] summary=逐项结果 complete=false 表示 lxUrl 还在异步导入',
 "Applied")

rep("sync",
 """    fun resetReceiveProgress() { // [57v16]
        _peerScanned.value = false // [57v17] 回到未扫码静态状态""",
 """    fun resetReceiveProgress() { // [57v16]
        pendingItemResults22 = emptyList() // [57v22]
        _peerScanned.value = false // [57v17] 回到未扫码静态状态""",
 "reset")

rep("sync",
 """    private fun succeedReceive() { // [57v16]
        _receiveProgress.value = ReceiveProgress(100, "同步成功", true, true)
    }""",
 """    // [57v22] 逐项结果暂存：lxUrl 异步导入回来再合并终态
    private var pendingItemResults22: List<String> = emptyList()

    // [57v22] 全成才 100% 同步成功；有跳过/失败停 95%，部分成功/同步失败明说逐项原因
    private fun finishReceive22(results: List<String>): String {
        val bad = results.filter { it.contains("跳过") || it.contains("失败") }
        val okCount = results.size - bad.size
        val text = when {
            bad.isEmpty() -> "同步成功"
            okCount > 0 -> "部分成功：" + results.joinToString("；")
            else -> "同步失败：" + results.joinToString("；")
        }
        _receiveProgress.value = ReceiveProgress(
            if (bad.isEmpty()) 100 else 95, text, true, bad.isEmpty(),
        )
        return text
    }

    /** [57v22] lxUrl 异步下载导入终态回填（ConfigSyncActivity 调用）。 */
    fun finishCustomLxUrl22(success: Boolean, reason: String = "") {
        val item = if (success) {
            "myMusic源链接成功"
        } else {
            "myMusic源链接失败：" + reason.ifEmpty { "下载或导入失败" }
        }
        val results = pendingItemResults22 + item
        pendingItemResults22 = emptyList()
        finishReceive22(results)
    }""",
 "succeedReceive")

# applyPending 整函数重写：逐项 try、回读校验、lxUrl 不提前报成功
old_apply = texts["sync"][texts["sync"].index("    fun applyPending(context: Context): Applied? {"):texts["sync"].index("    // [57v3] 自定义链接校验")]
new_apply = """    fun applyPending(context: Context): Applied? { // [57v22] 逐项回传
        val pending = _pending.value ?: return null
        val payload = pending.payload
        reportReceiveProgress(95, "正在应用配置…") // [57v16]
        if (!validate(payload)) {
            _pending.value = null
            failReceive("同步失败：配置校验不过") // [57v16]
            return null
        }
        val results = ArrayList<String>()
        var apiUrl: String? = null
        var liveApiUrl: String? = null
        fun item(name: String, block: () -> String?) {
            try {
                val problem = block()
                results.add(if (problem == null) name + "成功" else name + problem)
            } catch (e: Throwable) {
                AppLog.e("config-sync apply " + name + " failed: " + e.message)
                results.add(name + "失败：" + (e.message ?: "写入失败"))
            }
        }
        fun applyUrl(name: String, key: String, listKey: String, value: String): String? {
            ensureInSubscribeList(listKey, value)
            KV.put(key, value)
            if (KV.get(key, "") != value) return "失败：落盘回读不一致"
            if (value.isNotEmpty()) {
                val list: ArrayList<String> = KV.get(listKey, ArrayList<String>())
                if (list.none { it.substringAfter('\\t', it) == value }) {
                    return "失败：订阅列表回读无此项"
                }
            }
            return null
        }
        if (payload.has("apiUrl")) {
            val value = payload.optString("apiUrl", "")
            item("点播订阅") {
                val problem = applyUrl("点播订阅", KVKeys.API_URL, KVKeys.SUBSCRIBE_LIST, value)
                if (problem == null) apiUrl = value
                problem
            }
        }
        if (payload.has("liveApiUrl")) {
            val value = payload.optString("liveApiUrl", "")
            item("直播订阅") {
                val problem = applyUrl(
                    "直播订阅", KVKeys.LIVE_API_URL, KVKeys.LIVE_SUBSCRIBE_LIST, value,
                )
                if (problem == null) liveApiUrl = value
                problem
            }
        }
        if (payload.has("lxSources")) {
            item("myMusic自定义源") {
                applyLxSources(context, payload.optJSONObject("lxSources"))
            }
        }
        // [57v3] 自定义链接确认后切换为该订阅（优先于勾选的当前订阅）
        if (payload.has("customApiUrl")) {
            val value = payload.optString("customApiUrl", "")
            item("自定义点播链接") {
                val problem = applyUrl("自定义点播链接", KVKeys.API_URL, KVKeys.SUBSCRIBE_LIST, value)
                if (problem == null) apiUrl = value
                problem
            }
        }
        if (payload.has("customLiveApiUrl")) {
            val value = payload.optString("customLiveApiUrl", "")
            item("自定义直播链接") {
                val problem = applyUrl(
                    "自定义直播链接", KVKeys.LIVE_API_URL, KVKeys.LIVE_SUBSCRIBE_LIST, value,
                )
                if (problem == null) liveApiUrl = value
                problem
            }
        }
        if (payload.has("customLxScript")) {
            item("myMusic脚本") {
                applyCustomLxScript(
                    context,
                    payload.optString("customLxScriptName", "").ifEmpty { "自定义脚本" },
                    payload.optString("customLxScript", ""),
                )
            }
        }
        val lxUrl = payload.optString("customLxUrl", "").ifEmpty { null }
        _pending.value = null
        if (lxUrl != null) {
            // [57v22] 源链接还要联网下载导入，终态未定，不报 100%
            pendingItemResults22 = results.toList()
            reportReceiveProgress(95, "正在下载导入 myMusic 源链接…")
            val done = if (results.isEmpty()) "" else results.joinToString("；") + "；"
            return Applied(apiUrl, liveApiUrl, lxUrl, done + "myMusic源链接导入中…", false)
        }
        val summary = finishReceive22(results)
        return Applied(apiUrl, liveApiUrl, null, summary, true)
    }

"""
texts["sync"]=texts["sync"].replace(old_apply,new_apply,1)

# applyCustomLxScript 返回跳过/失败原因 + 回读
rep("sync",
 "    private fun applyCustomLxScript(context: Context, name: String, script: String) {\n        if (script.isBlank() || script.length > MAX_SCRIPT_CHARS) return",
 "    private fun applyCustomLxScript(context: Context, name: String, script: String): String? { // [57v22] null=成功\n        if (script.isBlank() || script.length > MAX_SCRIPT_CHARS) return \"失败：脚本为空或超过大小上限\"",
 "customScript签名")
rep("sync",
 """        val existing = try {
            if (metadataFile.isFile) JSONArray(metadataFile.readText(Charsets.UTF_8))
            else JSONArray()
        } catch (e: Throwable) {
            JSONArray()
        }""",
 """        val existing = try {
            if (metadataFile.isFile) JSONArray(metadataFile.readText(Charsets.UTF_8))
            else JSONArray()
        } catch (e: Throwable) {
            return "失败：本机 sources.json 损坏，未覆盖" // [57v22]
        }""",
 "customScript元数据损坏")
rep("sync",
 """            if (merged.length() >= MAX_LX_SCRIPTS) {
                AppLog.e("config-sync custom lx script skipped: full")
                return
            }""",
 """            if (merged.length() >= MAX_LX_SCRIPTS) {
                AppLog.e("config-sync custom lx script skipped: full")
                return "跳过：已满 " + MAX_LX_SCRIPTS + " 个脚本，先删一个再同步" // [57v22]
            }""",
 "customScript满额")
rep("sync",
 """            } ?: return
            writeFileAtomic(File(dir, "$id-$hash.js"), script)
        }
        writeFileAtomic(metadataFile, merged.toString())
    }""",
 """            } ?: return "失败：同脚本元数据缺 id" // [57v22]
            writeFileAtomic(File(dir, "$id-$hash.js"), script)
        }
        writeFileAtomic(metadataFile, merged.toString())
        // [57v22] 落盘回读：元数据含此 hash 且脚本文件内容一致才算成功
        val back = JSONArray(metadataFile.readText(Charsets.UTF_8))
        val backId = (0 until back.length()).firstNotNullOfOrNull {
            back.optJSONObject(it)
                ?.takeIf { entry -> entry.optString("scriptHash", "") == hash }
                ?.optString("id", "")?.ifEmpty { null }
        } ?: return "失败：落盘回读无此脚本"
        val scriptFile = File(dir, "$backId-$hash.js")
        if (!scriptFile.isFile || scriptFile.readText(Charsets.UTF_8) != script) {
            return "失败：脚本文件回读不一致"
        }
        return null
    }""",
 "customScript回读")

# applyLxSources 返回原因：无效脚本名/合并超上限跳过、缺脚本失败、回读校验
rep("sync",
 """    private fun applyLxSources(context: Context, lx: JSONObject?) {
        if (lx == null) return""",
 """    private fun applyLxSources(context: Context, lx: JSONObject?): String? { // [57v22] null=成功
        if (lx == null) return "失败：自定义源数据为空\"""",
 "lxSources签名")
rep("sync",
 """        val keep = HashSet<String>()
        val names = scripts.keys()
        while (names.hasNext()) {
            val name = names.next()
            if (!scriptNameRegex.matches(name)) continue
            keep.add(name)
            writeFileAtomic(File(dir, name), scripts.optString(name, ""))
        }""",
 """        val keep = HashSet<String>()
        var skippedNames = 0 // [57v22]
        val names = scripts.keys()
        while (names.hasNext()) {
            val name = names.next()
            if (!scriptNameRegex.matches(name)) {
                skippedNames++
                continue
            }
            keep.add(name)
            writeFileAtomic(File(dir, name), scripts.optString(name, ""))
        }""",
 "lxSources无效名")
rep("sync",
 """            writeFileAtomic(File(dir, "sources.json"), lx.optString("metadata", "[]"))
            val deleted = lx.optString("deleted", "")
            val deletedFile = File(dir, "deleted.json")
            if (deleted.isEmpty()) {
                deletedFile.delete()
            } else {
                writeFileAtomic(deletedFile, deleted)
            }
            return
        }""",
 """            writeFileAtomic(File(dir, "sources.json"), lx.optString("metadata", "[]"))
            val deleted = lx.optString("deleted", "")
            val deletedFile = File(dir, "deleted.json")
            if (deleted.isEmpty()) {
                deletedFile.delete()
            } else {
                writeFileAtomic(deletedFile, deleted)
            }
            val problem = verifyLxSources22(dir, lx.optString("metadata", "[]"), scripts)
            if (problem != null) return problem
            return if (skippedNames > 0) {
                "跳过：" + skippedNames + " 个脚本文件名不合法"
            } else {
                null
            }
        }""",
 "lxSources覆盖回读")
rep("sync",
 """        val incoming = try {
            JSONArray(lx.optString("metadata", "[]"))
        } catch (e: Throwable) {
            JSONArray()
        }""",
 """        val incoming = try {
            JSONArray(lx.optString("metadata", "[]"))
        } catch (e: Throwable) {
            return "失败：对方自定义源元数据损坏" // [57v22]
        }""",
 "lxSources元数据损坏")
rep("sync",
 """        val existing = try {
            if (existingFile.isFile) JSONArray(existingFile.readText(Charsets.UTF_8))
            else JSONArray()
        } catch (e: Throwable) {
            JSONArray()
        }
        for (i in 0 until existing.length()) {
            val item = existing.optJSONObject(i) ?: continue
            if (item.optString("id", "") !in incomingIds) merged.put(item)
        }
        for (i in 0 until incoming.length()) {
            incoming.optJSONObject(i)?.let { merged.put(it) }
        }
        writeFileAtomic(existingFile, merged.toString())
    }""",
 """        val existing = try {
            if (existingFile.isFile) JSONArray(existingFile.readText(Charsets.UTF_8))
            else JSONArray()
        } catch (e: Throwable) {
            return "失败：本机 sources.json 损坏，未覆盖" // [57v22]
        }
        for (i in 0 until existing.length()) {
            val item = existing.optJSONObject(i) ?: continue
            if (item.optString("id", "") !in incomingIds) merged.put(item)
        }
        var skippedFull = 0 // [57v22] 合并超 12 个的跳过并明说
        val accepted = JSONArray()
        for (i in 0 until incoming.length()) {
            val entry = incoming.optJSONObject(i) ?: continue
            if (merged.length() >= MAX_LX_SCRIPTS) {
                skippedFull++
            } else {
                merged.put(entry)
                accepted.put(entry)
            }
        }
        writeFileAtomic(existingFile, merged.toString())
        val problem = verifyLxSources22(dir, accepted.toString(), scripts)
        if (problem != null) return problem
        val skips = ArrayList<String>()
        if (skippedFull > 0) skips.add(skippedFull.toString() + " 个源因已满 " + MAX_LX_SCRIPTS + " 个")
        if (skippedNames > 0) skips.add(skippedNames.toString() + " 个脚本文件名不合法")
        return if (skips.isEmpty()) null else "跳过：" + skips.joinToString("、")
    }

    // [57v22] 回读 sources.json：目标 id 都在、对应脚本文件在且与包内一致
    private fun verifyLxSources22(dir: File, metadata: String, scripts: JSONObject): String? {
        val target = try {
            JSONArray(metadata)
        } catch (e: Throwable) {
            return "失败：自定义源元数据损坏"
        }
        val back = try {
            JSONArray(File(dir, "sources.json").readText(Charsets.UTF_8))
        } catch (e: Throwable) {
            return "失败：落盘回读 sources.json 失败"
        }
        val backIds = (0 until back.length()).mapNotNull {
            back.optJSONObject(it)?.optString("id", "")?.ifEmpty { null }
        }.toSet()
        for (i in 0 until target.length()) {
            val entry = target.optJSONObject(i) ?: continue
            val id = entry.optString("id", "")
            if (id.isEmpty() || id !in backIds) return "失败：落盘回读缺源 " + id
            val hash = entry.optString("scriptHash", "")
            if (hash.isNotEmpty()) {
                val file = File(dir, "$id-$hash.js")
                if (!file.isFile) return "失败：缺脚本文件 " + file.name
                if (scripts.has(file.name) &&
                    file.readText(Charsets.UTF_8) != scripts.optString(file.name, "")
                ) {
                    return "失败：脚本文件回读不一致 " + file.name
                }
            }
        }
        return null
    }""",
 "lxSources合并回读")

# writeFileAtomic 落盘回读
rep("sync",
 """    private fun writeFileAtomic(file: File, text: String) {
        val tmp = File(file.parentFile, file.name + ".tmp57")
        tmp.writeText(text, Charsets.UTF_8)
        if (!tmp.renameTo(file)) {
            file.writeText(text, Charsets.UTF_8)
            tmp.delete()
        }
    }""",
 """    private fun writeFileAtomic(file: File, text: String) {
        val tmp = File(file.parentFile, file.name + ".tmp57")
        tmp.writeText(text, Charsets.UTF_8)
        if (!tmp.renameTo(file)) {
            file.writeText(text, Charsets.UTF_8)
            tmp.delete()
        }
        // [57v22] 落盘回读不一致直接抛，逐项结果记失败，不假成功
        if (!file.isFile || file.readText(Charsets.UTF_8) != text) {
            throw IllegalStateException("落盘回读不一致：" + file.name)
        }
    }""",
 "writeFileAtomic回读")

# 页面 Toast/status 用逐项汇总
rep("page",
 """                        status = "已同步完成"
                        Toast.makeText(context, "配置已同步", Toast.LENGTH_LONG).show()""",
 """                        status = applied.summary // [57v22] 逐项结果，不无条件报完成
                        Toast.makeText(context, applied.summary, Toast.LENGTH_LONG).show()""",
 "page汇总")

# Activity lxUrl 异步终态回填
rep("act",
 "import com.github.mytv.music.data.lx.LxSources // [57v3][57v21]",
 "import com.github.avbox.osc.util.ConfigSync // [57v22]\nimport com.github.mytv.music.data.lx.LxSources // [57v3][57v21]",
 "act import")
rep("act",
 """                                CoroutineScope(Dispatchers.IO).launch {
                                    runCatching {
                                        LxSources.attach(applicationContext)
                                        LxSources.importOnline(lxUrl)
                                    }
                                }""",
 """                                CoroutineScope(Dispatchers.IO).launch {
                                    // [57v22] 导入终态回填进度：断网/下载失败不报 100%
                                    runCatching {
                                        LxSources.attach(applicationContext)
                                        LxSources.importOnline(lxUrl)
                                    }.onSuccess {
                                        ConfigSync.finishCustomLxUrl22(true)
                                    }.onFailure { error ->
                                        ConfigSync.finishCustomLxUrl22(
                                            false, error.message ?: "下载或导入失败",
                                        )
                                    }
                                }""",
 "act终态")

for k,p in FILES.items():
    t=texts[k]
    if "[57v22]" not in t: die(k+" 缺 [57v22]")
    if t.count("{")!=t.count("}"): die(k+" 括号不平衡")
    p.write_text(t,encoding="utf-8",newline="\n")
    print("[57v22] patched "+str(p))
print("[57v22] OK")
PYEOF57V22
