#!/bin/bash
# [50] 应用内检查更新：设置页去掉“访问 GitHub 仓库”，关于弹窗底部加“检查更新”
#
# 用法：由 .github/workflows/build.yml 在全新 clone 后调用（build.yml 调用行由用户在网页端加，
#       App 无 workflows 权限）。脚本在仓库根目录执行，内部 cd 到 avbox/ 操作。
#       构建顺序：50 与音乐专区解耦（不改 05/11/12/13/14/15/16/17 及 48/49 的文件），放 49 之后即可。
#
# 覆盖范围（用户 2026-12-01 定）：
#   ① strings.xml（主 values）：settings_about_version “版本 v%1$s”→“版本 %1$s”
#      （修关于弹窗显示“版本 vg1.0.0”）；删 settings_github / settings_github_subtitle；
#      新增 13 条 update_* 文案（检查更新各状态，全部走 stringResource，禁写死文案）；
#      [50v2] 再加 6 条（进度百分比 + 确认弹窗 5 条），共 19 条。
#   ② SettingsPage.kt：删 GitHub 卡片（About 卡片 FIRST→SINGLE）；删 GITHUB_REPO_URL /
#      openExternalUrl 及三处无用 import（Intent/Uri/SpiderStorageNotice）；
#      ViewModel 加更新状态机（UpdateUiState，私有 mutableStateOf + 只读 State 投影）；
#      AboutSheet 底部加检查更新区（状态文案 + 全宽按钮，参数进、Lambda 回调出）。
#   ③ 新文件 util/AppUpdater.kt：查 Xiaomu783/my.apk 最新 Release（HttpURLConnection +
#      org.json，零新依赖，不碰应用层网络栈）；版本号比较（去 v/g 前缀、按点分段比数字）；
#      同版本重打靠发布时间识别（APK updated_at > 本机安装时间）；下载 APK 到 cacheDir；
#      调系统安装器覆盖安装（FileProvider，签名相同、versionCode 递增，越级也能装）。
#   ⑤ [50v2]（用户 2026-12-01 定）：下载进度条（downloadApk 进度回调 + Downloading 带
#      progress + LinearProgressIndicator 定量百分比/不定量；无总大小时 -1f）；
#      下载前确认弹窗（点下载/重装先弹确认，取消/下载，带版本号）。
#   ⑥ [50v5]（用户 2026-12-01 连追四问）：删细线进度条、进度进按钮；下载中可点暂停/继续
#      （Range 断点续传 + Paused 态）；已下好直接装（本次 Release asset size 比对）；
#      关于弹窗每次打开自动查一次（LaunchedEffect(Unit)）。
#   ⑦ [50v6]（用户 2026-12-04 定：只做停用开关，不要强制更新）：新增 util/AppGate.kt
#      拉仓库根目录 version.json（三级镜像 raw/jsDelivr/statically），只看 enabled；enabled=false
#      时 MainActivity 全屏停用墙（重试检查/退出，返回键吞掉）；上次有效配置存 KV 缓存，
#      缓存停用断网继续拦、无缓存拉不到放行；启动/回前台查、前台 5 分钟轻查、墙上 30 秒重试。
#      现有检查更新保持可选原样，不改强制。
#   ⑧ [50v7]（2026-12-06 修 bug）：normalizeVersion 每段只取前导数字，tag 带上标加号
#      （如 g1.0.1⁺）不再把末段解析成 0 误判已是最新；同版走 APK updated_at 逻辑。
#   ⑨ [50v9]（2026-12-06 修 bug）：缓存直装/续传须 asset id+updated_at+size 与 sidecar
#      meta 全一致，不一致删缓存重下（原只比 size 会装旧包）；asset 取 updated_at 最新。
#   ⑩ [50v10]（2026-12-06 构建红修复）：v9 替换 checkUpdate 两处缓存调用时行尾注释
#      吞掉了原行尾的 != null，File? 直接赋给 Boolean（CI SettingsPage.kt:187,194）；
#      v10 把 != null 移回注释前。
#   ⑪ [50v11]（2026-12-07 修 bug）：同版本 App 内下载报“已安装更高版本”（手动下同一
#      Release 包能覆盖，单 asset 排除选错，系旧缓存/拼接包或 stale pendingRelease 穿过
#      v9 身份校验）；缓存直装、existing==size 直返、下载完成、调安装器前四处验包内
#      versionCode（getPackageArchiveInfo），低于已装删缓存不装、回 AlreadyNewer 显示
#      已是最新，等于已装允许重装；checkUpdate 失败清 pendingRelease；asset 选择改
#      文件名含 tag/版本号、harbox_ 前缀优先，再比 updated_at。
#   ⑫ [50v12]（2026-12-07 修 bug）：已装与最新 Release 同一构建时包内 versionCode
#      与已装相等，v11 等号放行后 OPPO 安装器拒装报已装更高；统一 archiveIsNewer
#      严格大于才装，相等/低于/读不出删缓存不调安装器，installedVersionCode 异常
#      回 Long.MAX_VALUE fail-closed。
#   ⑬ [50v13]（2026-12-07 修 bug）：v12 等号拦截后回 UpToDate，但 UpToDate 仍给
#      “重新安装”按钮，用户点下载→下完等号拦截→回 UpToDate 无限循环。修法：
#      UpToDate 按钮改“已是最新版本”且禁用、下载入口守卫非 Available 不下；
#      等号/旧包拦截后清 pending 并持久化已验证 asset 身份（assetId+updatedAt+size），
#      同一 asset 再查直接判已是最新，不再重复下载验证；新 asset 不受影响。
#   ⑭ [50v14]（2026-12-07 修 bug）：1.0.9 外部包可覆盖、OPPO App 内下载报已装更高，
#      包 versionCode 递增正常，问题在 App 内链路。下载前重新 check 刷新 pendingRelease；
#      下载文件名带 assetId 防固定名并发覆盖；asset digest SHA256 校验对上才装；
#      安装 intent 补 ClipData URI 授权。
#   ④ Manifest 不用改：REQUEST_INSTALL_PACKAGES 与 FileProvider（cache-path）已在基线里。
#
# 约定：set -e；UTF-8/LF；幂等可重入（重跑只跳过已完成的步骤，不报错）；
#       注入的 UI 代码只用 MaterialTheme / stringResource，不写死颜色与文案（i18n 门禁）；
#       Composable 文件不 import net/api/base/data/sourcedata（更新逻辑在 util/AppUpdater，
#       ViewModel 只调它）；禁裸 !!；状态只在 ViewModel 里产生，UI 只读。
set -e
# [debt-guard-50] 工程债批1终态总守卫三态：全命中跳过/零命中首跑/部分命中 exit 1 不落盘
_debt_root="$(cd "$(dirname "$0")/../.." && pwd)"
_debt_hit=0; _debt_total=2
grep -qF '[50v14]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
grep -qF '[50v14]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/util/AppUpdater.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
if [ "$_debt_hit" -eq "$_debt_total" ]; then echo "[debt-guard-50] 终态 token 全命中，已应用，跳过整脚本"; exit 0; fi
if [ "$_debt_hit" -ne 0 ]; then echo "[debt-guard-50] ERROR 部分命中 $_debt_hit/$_debt_total，部分应用态，exit 1 不落盘" >&2; exit 1; fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
AVBOX_DIR="${REPO_ROOT}/avbox"

die() { echo "[50] ERROR: $*" >&2; exit 1; }
info() { echo "[50] $*"; }

# 断言：文件 $1 中固定字符串 $2 出现行数 == $3（grep -F -c，按行计）。不符即 exit 1 报明。
assert_count() {
  local file="$1" pattern="$2" expected="$3" label="$4"
  local n
  n="$(grep -F -c -- "$pattern" "$file" || true)"
  if [ "$n" != "$expected" ]; then
    die "锚点不符 [$label]：文件 $file 中 '$pattern' 出现 $n 行，期望 $expected 行"
  fi
}

cd "${AVBOX_DIR}" || die "avbox 目录不在 ${AVBOX_DIR}"

SP="app/src/main/java/com/github/avbox/osc/ui/page/SettingsPage.kt"
SX="app/src/main/res/values/strings.xml"
UP="app/src/main/java/com/github/avbox/osc/util/AppUpdater.kt"

for f in "$SP" "$SX"; do
  [ -f "$f" ] || die "缺失前置文件: $f"
done

# ============ 1. strings.xml：修版本 v 前缀、删 GitHub 文案、加 update 文案 ============
info "== 1. strings.xml =="
python3 - "$SX" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()

# 1a. 版本 v 前缀：关于弹窗“版本 vg1.0.0”→“版本 g1.0.0”
old_v = '<string name="settings_about_version">版本 v%1$s</string>'
new_v = '<string name="settings_about_version">版本 %1$s</string>'
if s.count(old_v) == 1:
    s = s.replace(old_v, new_v)
    print("[50] settings_about_version 已去 v 前缀")
elif s.count(new_v) == 1:
    print("[50] settings_about_version 已是无 v 版，跳过")
else:
    raise SystemExit("[50] settings_about_version 锚点异常（旧版与新版都不是唯一）")

# 1b. 删 GitHub 两行（设置页那行已去掉，不保留）
for line in [
    '    <string name="settings_github">访问 GitHub 仓库</string>\n',
    '    <string name="settings_github_subtitle">访问项目源代码仓库</string>\n',
]:
    if s.count(line) == 1:
        s = s.replace(line, "")
        print("[50] 已删 " + line.strip()[:40])
    elif s.count(line) == 0:
        print("[50] 已无该行，跳过")
    else:
        raise SystemExit("[50] github 行锚点异常：" + line.strip()[:40])

# 1c. 插入 update 文案（锚在修好的版本行之后）
if 'name="update_check"' in s:
    print("[50] update 文案已存在，跳过")
else:
    anchor = '    <string name="settings_about_version">版本 %1$s</string>\n'
    assert s.count(anchor) == 1, "[50] update 文案插入锚点异常"
    block = anchor + (
        '    <string name="update_check">检查更新</string>\n'
        '    <string name="update_checking">正在检查…</string>\n'
        '    <string name="update_up_to_date">已是最新版本</string>\n'
        '    <string name="update_available">发现新版本 %1$s</string>\n'
        '    <string name="update_new_build">发现新构建</string>\n'
        '    <string name="update_downloading">正在下载…</string>\n'
        '    <string name="update_download">下载安装</string>\n'
        '    <string name="update_reinstall">重新安装</string>\n'
        '    <string name="update_check_failed">检查失败，点按重试</string>\n'
        '    <string name="update_download_failed">下载失败，点按重试</string>\n'
        '    <string name="update_need_install_permission">请先允许安装未知应用，然后返回重新下载</string>\n'
        '    <string name="update_retry_check">重新检查</string>\n'
        '    <string name="update_install_failed">安装失败，点按重试</string>\n'
    )
    s = s.replace(anchor, block)
    print("[50] update 文案已插入（13 条）")

open(path, "w", encoding="utf-8").write(s)
PYEOF
# 1 收尾断言
grep -F -q '<string name="settings_about_version">版本 %1$s</string>' "$SX" || die "1 收尾：版本行未去 v 前缀"
if grep -F -q 'name="settings_github"' "$SX"; then die "1 收尾：strings.xml 仍有 settings_github"; fi
for k in update_check update_checking update_up_to_date update_available update_new_build update_downloading update_download update_reinstall update_check_failed update_download_failed update_need_install_permission update_retry_check update_install_failed; do
  grep -F -q "name=\"$k\"" "$SX" || die "1 收尾：strings.xml 缺 update 文案 $k"
done
info "[50] strings.xml 完成"

# ============ 2. 新文件 util/AppUpdater.kt ============
info "== 2. AppUpdater.kt =="
if [ -f "$UP" ] && grep -F -q "object AppUpdater" "$UP"; then
  info "AppUpdater.kt 已存在，跳过写入"
else
  cat > "$UP" <<'KOTLIN_EOF'
package com.github.avbox.osc.util

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

/**
 * [50] 应用内检查更新：查 Xiaomu783/my.apk 的最新 Release。
 *
 * 判定新版有两条：
 * ① 版本号更新：Release tag 比已装 versionName 新（去 v/g 前缀、按点分段比数字）。
 * ② 同版本重打：tag 相同，但 Release 里 APK 的更新时间比本机安装时间新（构建 run 号递增，
 *    同版本号再打一次也会更新 Release），也算有更新。
 * 两条都不满足 → 已是最新。下载完调系统安装器覆盖安装（签名相同、versionCode 递增，
 * 越级也能装）。只用 HttpURLConnection + org.json，零新依赖；不碰应用层网络栈。
 */
object AppUpdater {

    private const val LATEST_RELEASE_URL = "https://api.github.com/repos/Xiaomu783/my.apk/releases/latest"
    private const val APK_FILE_NAME = "harbox_update.apk"

    data class ReleaseInfo(
        val tagName: String,
        val apkUrl: String,
        val apkUpdatedAtMs: Long,
    )

    sealed class CheckOutcome {
        data class UpdateAvailable(val release: ReleaseInfo, val isNewVersion: Boolean) : CheckOutcome()
        data class UpToDate(val release: ReleaseInfo) : CheckOutcome()
        object Failed : CheckOutcome()
    }

    sealed class InstallOutcome {
        object Launched : InstallOutcome()
        object NeedInstallPermission : InstallOutcome()
        object Failed : InstallOutcome()
    }

    fun checkForUpdate(context: Context): CheckOutcome {
        return try {
            val conn = (URL(LATEST_RELEASE_URL).openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                setRequestProperty("Accept", "application/vnd.github+json")
                setRequestProperty("User-Agent", "HarBox")
                connectTimeout = 10_000
                readTimeout = 10_000
            }
            if (conn.responseCode != HttpURLConnection.HTTP_OK) {
                conn.disconnect()
                return CheckOutcome.Failed
            }
            val body = conn.inputStream.bufferedReader(Charsets.UTF_8).use { it.readText() }
            conn.disconnect()
            val json = JSONObject(body)
            val tagName = json.optString("tag_name", "")
            if (tagName.isEmpty()) return CheckOutcome.Failed
            val assets = json.optJSONArray("assets") ?: return CheckOutcome.Failed
            var apkUrl: String? = null
            var apkUpdatedAtMs = 0L
            for (i in 0 until assets.length()) {
                val asset = assets.optJSONObject(i) ?: continue
                val name = asset.optString("name", "")
                if (name.endsWith(".apk")) {
                    apkUrl = asset.optString("browser_download_url", "")
                    apkUpdatedAtMs = parseIso8601(asset.optString("updated_at", ""))
                    break
                }
            }
            val url = apkUrl
            if (url.isNullOrEmpty()) return CheckOutcome.Failed
            val release = ReleaseInfo(tagName, url, apkUpdatedAtMs)
            val installedName = DefaultConfig.appVersionName(context) ?: ""
            val cmp = compareVersion(tagName, installedName)
            if (cmp > 0) return CheckOutcome.UpdateAvailable(release, true)
            if (cmp == 0) {
                val lastUpdate = installedLastUpdateTime(context)
                if (apkUpdatedAtMs > 0L && lastUpdate > 0L && apkUpdatedAtMs > lastUpdate) {
                    return CheckOutcome.UpdateAvailable(release, false)
                }
            }
            CheckOutcome.UpToDate(release)
        } catch (e: Exception) {
            CheckOutcome.Failed
        }
    }

    fun downloadApk(context: Context, url: String): File? {
        val outFile = File(context.cacheDir, APK_FILE_NAME)
        return try {
            val conn = (URL(url).openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                setRequestProperty("User-Agent", "HarBox")
                connectTimeout = 15_000
                readTimeout = 30_000
            }
            if (conn.responseCode != HttpURLConnection.HTTP_OK) {
                conn.disconnect()
                return null
            }
            conn.inputStream.use { input ->
                FileOutputStream(outFile).use { output ->
                    val buf = ByteArray(8192)
                    while (true) {
                        val n = input.read(buf)
                        if (n < 0) break
                        output.write(buf, 0, n)
                    }
                    output.flush()
                }
            }
            conn.disconnect()
            if (outFile.exists() && outFile.length() > 0) outFile else null
        } catch (e: Exception) {
            outFile.delete()
            null
        }
    }

    fun installApk(context: Context, apkFile: File): InstallOutcome {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                if (!context.packageManager.canRequestPackageInstalls()) {
                    val settingsIntent = Intent(
                        Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                        Uri.parse("package:" + context.packageName),
                    ).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    context.startActivity(settingsIntent)
                    return InstallOutcome.NeedInstallPermission
                }
            }
            val apkUri = FileProvider.getUriForFile(
                context,
                context.packageName + ".fileprovider",
                apkFile,
            )
            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(apkUri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            context.startActivity(installIntent)
            InstallOutcome.Launched
        } catch (e: Exception) {
            InstallOutcome.Failed
        }
    }

    /** 版本号比较：去 v/g 前缀、去 -xxx 后缀，按点分段比数字。返回 >0（a 新）、0（相同）、<0（a 旧）。 */
    fun compareVersion(a: String, b: String): Int {
        val pa = normalizeVersion(a)
        val pb = normalizeVersion(b)
        val len = maxOf(pa.size, pb.size)
        for (i in 0 until len) {
            val x = pa.getOrNull(i) ?: 0
            val y = pb.getOrNull(i) ?: 0
            if (x != y) return x.compareTo(y)
        }
        return 0
    }

    private fun normalizeVersion(v: String): List<Int> {
        var s = v.trim()
        while (s.isNotEmpty() && (s[0] == 'v' || s[0] == 'V' || s[0] == 'g' || s[0] == 'G')) {
            s = s.substring(1)
        }
        val core = s.substringBefore('-').substringBefore('+')
        if (core.isEmpty()) return listOf(0)
        return core.split('.').map { it.toIntOrNull() ?: 0 }
    }

    private fun parseIso8601(text: String): Long {
        if (text.isEmpty()) return 0L
        return try {
            val fmt = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'", Locale.US)
            fmt.timeZone = TimeZone.getTimeZone("UTC")
            fmt.parse(text)?.time ?: 0L
        } catch (e: Exception) {
            0L
        }
    }

    private fun installedLastUpdateTime(context: Context): Long {
        return try {
            context.packageManager.getPackageInfo(context.packageName, 0).lastUpdateTime
        } catch (e: PackageManager.NameNotFoundException) {
            0L
        }
    }
}
KOTLIN_EOF
fi
# 2 收尾断言
grep -F -q "object AppUpdater" "$UP" || die "2 收尾：AppUpdater.kt 未写入"
grep -F -q "fun checkForUpdate" "$UP" || die "2 收尾：AppUpdater 缺 checkForUpdate"
grep -F -q "fun downloadApk" "$UP" || die "2 收尾：AppUpdater 缺 downloadApk"
grep -F -q "fun installApk" "$UP" || die "2 收尾：AppUpdater 缺 installApk"
grep -F -q "fun compareVersion" "$UP" || die "2 收尾：AppUpdater 缺 compareVersion"
if grep -F -q '!!' "$UP"; then die "2 收尾：AppUpdater 含裸 !!"; fi
info "[50] AppUpdater.kt 完成"

# ============ 3. SettingsPage.kt ============
info "== 3. SettingsPage.kt =="
python3 - "$SP" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")

# 3a. 加 import：Button 与 AppUpdater（幂等：已存在则跳过）
if "import androidx.compose.material3.Button" not in s:
    anchor = "import androidx.compose.material3.MaterialTheme"
    assert s.count(anchor) == 1, "[50] Button import 锚点异常"
    s = s.replace(anchor, "import androidx.compose.material3.Button\n" + anchor)
    print("[50] 已加 Button import")
else:
    print("[50] Button import 已存在，跳过")
if "import com.github.avbox.osc.util.AppUpdater" not in s:
    anchor = "import com.github.avbox.osc.util.DefaultConfig"
    assert s.count(anchor) == 1, "[50] AppUpdater import 锚点异常"
    s = s.replace(anchor, "import com.github.avbox.osc.util.AppUpdater\n" + anchor)
    print("[50] 已加 AppUpdater import")
else:
    print("[50] AppUpdater import 已存在，跳过")

# 3b. 删三处无用 import（GitHub 行删后 Intent/Uri/SpiderStorageNotice 不再被用）
for imp in [
    "import android.content.Intent\n",
    "import android.net.Uri\n",
    "import com.github.avbox.osc.util.SpiderStorageNotice\n",
]:
    if s.count(imp) == 1:
        s = s.replace(imp, "")
        print("[50] 已删 import：" + imp.strip())
    elif s.count(imp) == 0:
        print("[50] import 已删，跳过：" + imp.strip())
    else:
        raise SystemExit("[50] import 锚点异常：" + imp.strip())

# 3c. About 卡片 FIRST→SINGLE（锚含 settings_about 行，全文唯一）
old_about_head = """            SettingsGroup(title = null) {
                SettingsCard(SettingsCardPosition.FIRST) {
                    SettingsRow(
                        title = stringResource(R.string.settings_about),"""
new_about_head = """            SettingsGroup(title = null) {
                SettingsCard(SettingsCardPosition.SINGLE) {
                    SettingsRow(
                        title = stringResource(R.string.settings_about),"""
if s.count(old_about_head) == 1:
    s = s.replace(old_about_head, new_about_head)
    print("[50] About 卡片已改 SINGLE")
elif s.count(new_about_head) == 1:
    print("[50] About 卡片已是 SINGLE，跳过")
else:
    raise SystemExit("[50] About 卡片锚点异常")

# 3d. 删 GitHub 卡片整块（含其前空行，About 卡片独占一组）
old_github_card = """
                SettingsCard(SettingsCardPosition.LAST) {
                    SettingsRow(
                        title = stringResource(R.string.settings_github),
                        subtitle = stringResource(R.string.settings_github_subtitle),
                        iconRes = R.drawable.ic_settings_github,
                        onClick = { openExternalUrl(context, GITHUB_REPO_URL) },
                    )
                }
"""
if s.count(old_github_card) == 1:
    s = s.replace(old_github_card, "")
    print("[50] GitHub 卡片已删")
elif "settings_github" not in s:
    print("[50] GitHub 卡片已删，跳过")
else:
    raise SystemExit("[50] GitHub 卡片锚点异常")

# 3e. 删 GITHUB_REPO_URL 常量 + openExternalUrl 函数
old_repo = """private const val GITHUB_REPO_URL = "https://github.com/XiaochangXu/AVBox"

"""
if s.count(old_repo) == 1:
    s = s.replace(old_repo, "")
    print("[50] GITHUB_REPO_URL 已删")
elif "GITHUB_REPO_URL" not in s:
    print("[50] GITHUB_REPO_URL 已删，跳过")
else:
    raise SystemExit("[50] GITHUB_REPO_URL 锚点异常")
old_open = """private fun openExternalUrl(context: Context, url: String) {
    try {
        SpiderStorageNotice.suppress()
        context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
    } catch (e: Exception) {
        Toast.makeText(context, context.getString(R.string.toast_no_app_for_link), Toast.LENGTH_SHORT).show()
    }
}

"""
if s.count(old_open) == 1:
    s = s.replace(old_open, "")
    print("[50] openExternalUrl 已删")
elif "openExternalUrl" not in s:
    print("[50] openExternalUrl 已删，跳过")
else:
    raise SystemExit("[50] openExternalUrl 锚点异常")

# 3f. 加 UpdateUiState（锚在 SettingsState 之后）
if "sealed interface UpdateUiState" not in s:
    anchor = """data class SettingsState(
    val cacheSizeText: String = "",
)
"""
    assert s.count(anchor) == 1, "[50] UpdateUiState 插入锚点异常"
    state = anchor + """
/** [50] 检查更新 UI 状态（单向数据流：ViewModel 持有，AboutSheet 只读）。 */
sealed interface UpdateUiState {
    object Idle : UpdateUiState
    object Checking : UpdateUiState
    data class UpToDate(val release: AppUpdater.ReleaseInfo) : UpdateUiState
    data class Available(val release: AppUpdater.ReleaseInfo, val isNewVersion: Boolean) : UpdateUiState
    object Downloading : UpdateUiState
    object CheckFailed : UpdateUiState
    object DownloadFailed : UpdateUiState
    object NeedInstallPermission : UpdateUiState
    object InstallFailed : UpdateUiState
}
"""
    s = s.replace(anchor, state)
    print("[50] UpdateUiState 已加")
else:
    print("[50] UpdateUiState 已存在，跳过")

# 3g. ViewModel 加更新状态机（锚在 loadState 末尾 + 类收尾括号）
if "fun checkUpdate(" not in s:
    anchor = """    private fun loadState(): SettingsState = SettingsState(
        cacheSizeText = cacheSizeText,
    )
}
"""
    assert s.count(anchor) == 1, "[50] ViewModel 更新状态机插入锚点异常"
    vm = """    private fun loadState(): SettingsState = SettingsState(
        cacheSizeText = cacheSizeText,
    )

    private val _updateState = mutableStateOf<UpdateUiState>(UpdateUiState.Idle)
    val updateState: State<UpdateUiState> = _updateState

    private var pendingRelease: AppUpdater.ReleaseInfo? = null
    private var pendingWasAvailable = false
    private var pendingWasNewVersion = false

    /** [50] 点“检查更新”：查最新 Release，比版本号，不够再比发布时间（同版本重打的包也能认出）。 */
    fun checkUpdate(appContext: Context) {
        val cur = _updateState.value
        if (cur is UpdateUiState.Checking || cur is UpdateUiState.Downloading) return
        viewModelScope.launch {
            _updateState.value = UpdateUiState.Checking
            val outcome = withContext(Dispatchers.IO) { AppUpdater.checkForUpdate(appContext) }
            when (outcome) {
                is AppUpdater.CheckOutcome.UpdateAvailable -> {
                    pendingRelease = outcome.release
                    pendingWasAvailable = true
                    pendingWasNewVersion = outcome.isNewVersion
                    _updateState.value = UpdateUiState.Available(outcome.release, outcome.isNewVersion)
                }
                is AppUpdater.CheckOutcome.UpToDate -> {
                    pendingRelease = outcome.release
                    pendingWasAvailable = false
                    pendingWasNewVersion = false
                    _updateState.value = UpdateUiState.UpToDate(outcome.release)
                }
                AppUpdater.CheckOutcome.Failed -> {
                    _updateState.value = UpdateUiState.CheckFailed
                }
            }
        }
    }

    /** [50] 点“下载安装”/“重新安装”：下载 APK，下完调系统安装器覆盖安装。 */
    fun downloadAndInstall(appContext: Context) {
        val release = pendingRelease ?: return
        val cur = _updateState.value
        if (cur is UpdateUiState.Checking || cur is UpdateUiState.Downloading) return
        viewModelScope.launch {
            _updateState.value = UpdateUiState.Downloading
            val file = withContext(Dispatchers.IO) { AppUpdater.downloadApk(appContext, release.apkUrl) }
            if (file == null) {
                _updateState.value = UpdateUiState.DownloadFailed
                return@launch
            }
            when (AppUpdater.installApk(appContext, file)) {
                AppUpdater.InstallOutcome.Launched -> {
                    _updateState.value = if (pendingWasAvailable) {
                        UpdateUiState.Available(release, pendingWasNewVersion)
                    } else {
                        UpdateUiState.UpToDate(release)
                    }
                }
                AppUpdater.InstallOutcome.NeedInstallPermission -> {
                    _updateState.value = UpdateUiState.NeedInstallPermission
                }
                AppUpdater.InstallOutcome.Failed -> {
                    _updateState.value = UpdateUiState.InstallFailed
                }
            }
        }
    }
}
"""
    s = s.replace(anchor, vm)
    print("[50] ViewModel 更新状态机已加")
else:
    print("[50] ViewModel 更新状态机已存在，跳过")

# 3h. SettingsPage 读更新状态（锚在 val state by vm.state）
if "val updateState by vm.updateState" not in s:
    anchor = "    val state by vm.state"
    assert s.count(anchor) == 1, "[50] updateState 读取锚点异常"
    s = s.replace(anchor, anchor + "\n    val updateState by vm.updateState")
    print("[50] SettingsPage 已读 updateState")
else:
    print("[50] updateState 已读，跳过")

# 3i. AboutSheet 调用点传状态与回调
old_call = "        AboutSheet(versionName = versionName, onDismiss = { aboutSheet = false })"
new_call = """        AboutSheet(
            versionName = versionName,
            updateState = updateState,
            onCheckUpdate = { vm.checkUpdate(context.applicationContext) },
            onDownloadAndInstall = { vm.downloadAndInstall(context.applicationContext) },
            onDismiss = { aboutSheet = false },
        )"""
if s.count(old_call) == 1:
    s = s.replace(old_call, new_call)
    print("[50] AboutSheet 调用点已传更新状态")
elif "onCheckUpdate = { vm.checkUpdate" in s:
    print("[50] AboutSheet 调用点已传更新状态，跳过")
else:
    raise SystemExit("[50] AboutSheet 调用点锚点异常")

# 3j. AboutSheet 签名改 5 参数（锚在原签名行）
old_sig = "private fun AboutSheet(versionName: String, onDismiss: () -> Unit) {"
new_sig = """private fun AboutSheet(
    versionName: String,
    updateState: UpdateUiState,
    onCheckUpdate: () -> Unit,
    onDownloadAndInstall: () -> Unit,
    onDismiss: () -> Unit,
) {"""
if s.count(old_sig) == 1:
    s = s.replace(old_sig, new_sig)
    print("[50] AboutSheet 签名已改")
elif "updateState: UpdateUiState," in s:
    print("[50] AboutSheet 签名已改，跳过")
else:
    raise SystemExit("[50] AboutSheet 签名锚点异常")

# 3k. AboutSheet 底部加检查更新区（锚在免责声明 Text 块之后）
if "R.string.update_check" not in s:
    anchor = """            Text(
                text = stringResource(R.string.settings_about_disclaimer),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurface,
                modifier = Modifier.padding(top = 8.dp),
            )
"""
    assert s.count(anchor) == 1, "[50] 检查更新区插入锚点异常"
    section = anchor + """            // [50] 检查更新
            Spacer(Modifier.height(16.dp))
            val statusText = when (updateState) {
                UpdateUiState.Idle -> null
                UpdateUiState.Checking -> stringResource(R.string.update_checking)
                is UpdateUiState.UpToDate -> stringResource(R.string.update_up_to_date)
                is UpdateUiState.Available -> if (updateState.isNewVersion) {
                    stringResource(R.string.update_available, updateState.release.tagName)
                } else {
                    stringResource(R.string.update_new_build)
                }
                is UpdateUiState.Downloading -> stringResource(R.string.update_downloading)
                UpdateUiState.CheckFailed -> stringResource(R.string.update_check_failed)
                UpdateUiState.DownloadFailed -> stringResource(R.string.update_download_failed)
                is UpdateUiState.NeedInstallPermission -> stringResource(R.string.update_need_install_permission)
                is UpdateUiState.InstallFailed -> stringResource(R.string.update_install_failed)
            }
            if (statusText != null) {
                Text(
                    text = statusText,
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.padding(bottom = 12.dp),
                )
            }
            val buttonText = when (updateState) {
                UpdateUiState.Idle -> stringResource(R.string.update_check)
                UpdateUiState.Checking -> stringResource(R.string.update_checking)
                is UpdateUiState.UpToDate -> stringResource(R.string.update_reinstall)
                is UpdateUiState.Available -> stringResource(R.string.update_download)
                is UpdateUiState.Downloading -> stringResource(R.string.update_downloading)
                UpdateUiState.CheckFailed -> stringResource(R.string.update_retry_check)
                UpdateUiState.DownloadFailed -> stringResource(R.string.update_download)
                is UpdateUiState.NeedInstallPermission -> stringResource(R.string.update_download)
                is UpdateUiState.InstallFailed -> stringResource(R.string.update_download)
            }
            val buttonEnabled = updateState !is UpdateUiState.Checking && updateState !is UpdateUiState.Downloading
            val onButtonClick = when (updateState) {
                UpdateUiState.Idle -> onCheckUpdate
                UpdateUiState.Checking -> onCheckUpdate
                is UpdateUiState.UpToDate -> onDownloadAndInstall
                is UpdateUiState.Available -> onDownloadAndInstall
                is UpdateUiState.Downloading -> onDownloadAndInstall
                UpdateUiState.CheckFailed -> onCheckUpdate
                UpdateUiState.DownloadFailed -> onDownloadAndInstall
                is UpdateUiState.NeedInstallPermission -> onDownloadAndInstall
                is UpdateUiState.InstallFailed -> onDownloadAndInstall
            }
            Button(
                onClick = onButtonClick,
                enabled = buttonEnabled,
                modifier = Modifier.fillMaxWidth(),
            ) {
                Text(buttonText)
            }
"""
    s = s.replace(anchor, section)
    print("[50] 检查更新区已加")
else:
    print("[50] 检查更新区已存在，跳过")

brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50] SettingsPage.kt 花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
open(path, "w", encoding="utf-8").write(s)
print("[50] SettingsPage.kt 花括号差值未变")
PYEOF
# 3 收尾断言
assert_count "$SP" "settings_github" 0 "GitHub 行已删"
assert_count "$SP" "GITHUB_REPO_URL" 0 "GITHUB_REPO_URL 已删"
assert_count "$SP" "openExternalUrl" 0 "openExternalUrl 已删"
assert_count "$SP" "import android.content.Intent" 0 "Intent import 已删"
assert_count "$SP" "import android.net.Uri" 0 "Uri import 已删"
assert_count "$SP" "SpiderStorageNotice" 0 "SpiderStorageNotice 已删"
grep -F -q "SettingsCard(SettingsCardPosition.SINGLE) {" "$SP" || die "3 收尾：About 卡片未改 SINGLE"
grep -F -q "sealed interface UpdateUiState" "$SP" || die "3 收尾：UpdateUiState 未加"
grep -F -q "fun checkUpdate(" "$SP" || die "3 收尾：checkUpdate 未加"
grep -F -q "fun downloadAndInstall(" "$SP" || die "3 收尾：downloadAndInstall 未加"
grep -F -q "onCheckUpdate = { vm.checkUpdate" "$SP" || die "3 收尾：AboutSheet 未接 checkUpdate"
grep -F -q "R.string.update_check" "$SP" || die "3 收尾：检查更新区未加"
grep -F -q "import androidx.compose.material3.Button" "$SP" || die "3 收尾：Button import 未加"
grep -F -q "import com.github.avbox.osc.util.AppUpdater" "$SP" || die "3 收尾：AppUpdater import 未加"
if grep -F -q '!!' "$SP"; then die "3 收尾：SettingsPage.kt 含裸 !!"; fi
info "[50] SettingsPage.kt 完成"

# ============ 4. [50v2] 下载进度条 + 下载前确认弹窗 ============
info "== 4. [50v2] 下载进度条 + 确认弹窗 =="
# 4a. strings.xml 加进度与确认文案（锚在 update_install_failed 行之后）
python3 - "$SX" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
if 'name="update_download_percent"' not in s:
    anchor = '    <string name="update_install_failed">安装失败，点按重试</string>\n'
    assert s.count(anchor) == 1, "[50v2] strings 文案锚点异常"
    block = anchor + (
        '    <string name="update_download_percent">%1$d%%</string>\n'
        '    <string name="update_confirm_title">确认下载</string>\n'
        '    <string name="update_confirm_message">下载 %1$s 并安装吗？</string>\n'
        '    <string name="update_confirm_message_generic">下载并安装吗？</string>\n'
        '    <string name="update_confirm_download">下载</string>\n'
        '    <string name="update_confirm_cancel">取消</string>\n'
    )
    s = s.replace(anchor, block)
    print("[50v2] strings 文案已加（6 条）")
else:
    print("[50v2] strings 文案已存在，跳过")
open(path, "w", encoding="utf-8").write(s)
PYEOF
# 4a 收尾断言
for k in update_download_percent update_confirm_title update_confirm_message update_confirm_message_generic update_confirm_download update_confirm_cancel; do
  grep -F -q "name=\"$k\"" "$SX" || die "4a 收尾：strings.xml 缺文案 $k"
done
info "[50v2] strings.xml 完成"

# 4b. AppUpdater.kt downloadApk 加进度回调（整函数替换，锚在 downloadApk 签名与 installApk 之间）
python3 - "$UP" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")
if "onProgress" in s:
    print("[50v2] downloadApk 已带进度，跳过")
else:
    start_marker = "    fun downloadApk(context: Context, url: String): File? {"
    end_marker = "    fun installApk("
    assert s.count(start_marker) == 1, "[50v2] downloadApk 起始锚点异常"
    assert s.count(end_marker) == 1, "[50v2] downloadApk 结束锚点异常"
    start = s.index(start_marker)
    end = s.index(end_marker, start)
    new_fn = '''    /** [50v2] 下载 APK，边下边回调进度（downloaded/total 字节；total<=0 表示未知总大小）。 */
    fun downloadApk(
        context: Context,
        url: String,
        onProgress: (downloaded: Long, total: Long) -> Unit = { _, _ -> },
    ): File? {
        val outFile = File(context.cacheDir, APK_FILE_NAME)
        return try {
            val conn = (URL(url).openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                setRequestProperty("User-Agent", "HarBox")
                connectTimeout = 15_000
                readTimeout = 30_000
            }
            if (conn.responseCode != HttpURLConnection.HTTP_OK) {
                conn.disconnect()
                return null
            }
            val total = conn.contentLengthLong
            var downloaded = 0L
            var lastPercent = -1
            onProgress(0L, total)
            conn.inputStream.use { input ->
                FileOutputStream(outFile).use { output ->
                    val buf = ByteArray(8192)
                    while (true) {
                        val n = input.read(buf)
                        if (n < 0) break
                        output.write(buf, 0, n)
                        downloaded += n
                        if (total > 0) {
                            val percent = ((downloaded * 100L) / total).toInt()
                            if (percent != lastPercent) {
                                lastPercent = percent
                                onProgress(downloaded, total)
                            }
                        }
                    }
                    output.flush()
                }
            }
            onProgress(downloaded, total)
            conn.disconnect()
            if (outFile.exists() && outFile.length() > 0) outFile else null
        } catch (e: Exception) {
            outFile.delete()
            null
        }
    }

'''
    s = s[:start] + new_fn + s[end:]
    print("[50v2] downloadApk 已加进度回调")
brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v2] AppUpdater.kt 花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
open(path, "w", encoding="utf-8").write(s)
print("[50v2] AppUpdater.kt 花括号差值未变")
PYEOF
# 4b 收尾断言
grep -F -q "onProgress" "$UP" || die "4b 收尾：AppUpdater 缺 onProgress"
grep -F -q "contentLengthLong" "$UP" || die "4b 收尾：AppUpdater 缺 contentLengthLong"
info "[50v2] AppUpdater.kt 完成"

# 4c. SettingsPage.kt：Downloading 带进度 + 确认弹窗 + 进度条
python3 - "$SP" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")

# 4c1. 加 import：AlertDialog 与 LinearProgressIndicator（幂等）
# [50v5] 加宽：v5 已删细线（按钮内填充，见 MaterialTheme.shapes.large）时，不再补 LinearProgressIndicator import，否则二跑会把它加回来。
if "import androidx.compose.material3.AlertDialog" not in s or ("import androidx.compose.material3.LinearProgressIndicator" not in s and "MaterialTheme.shapes.large" not in s):
    anchor = "import androidx.compose.material3.Button"
    assert s.count(anchor) == 1, "[50v2] import 锚点异常"
    add = ""
    if "import androidx.compose.material3.AlertDialog" not in s:
        add += "import androidx.compose.material3.AlertDialog\n"
    if "import androidx.compose.material3.LinearProgressIndicator" not in s and "MaterialTheme.shapes.large" not in s:
        add += "import androidx.compose.material3.LinearProgressIndicator\n"
    s = s.replace(anchor, add + anchor)
    print("[50v2] 已加 AlertDialog/LinearProgressIndicator import")
else:
    print("[50v2] import 已存在，跳过")

# 4c2. Downloading 改带进度（0f..1f，-1f 表示未知总大小）
if "data class Downloading" not in s:
    old = "    object Downloading : UpdateUiState"
    assert s.count(old) == 1, "[50v2] Downloading 锚点异常"
    s = s.replace(old, "    /** [50v2] 下载中进度：0f..1f；-1f 表示总大小未知（不定量）。 */\n    data class Downloading(val progress: Float) : UpdateUiState")
    print("[50v2] Downloading 已改带进度")
else:
    print("[50v2] Downloading 已带进度，跳过")

# 4c3. downloadAndInstall 接进度回调
# [50v5] 加宽：v5 的 downloadAndInstall 用 Downloading(startProgress)（续传起点），也算已接进度，二跑不再误判。
if "UpdateUiState.Downloading(0f)" not in s and "UpdateUiState.Downloading(startProgress)" not in s:
    old = """            _updateState.value = UpdateUiState.Downloading
            val file = withContext(Dispatchers.IO) { AppUpdater.downloadApk(appContext, release.apkUrl) }"""
    assert s.count(old) == 1, "[50v2] downloadAndInstall 锚点异常"
    new = """            _updateState.value = UpdateUiState.Downloading(0f)
            val file = withContext(Dispatchers.IO) {
                AppUpdater.downloadApk(appContext, release.apkUrl) { downloaded, total ->
                    _updateState.value = if (total > 0) {
                        UpdateUiState.Downloading(downloaded.toFloat() / total.toFloat())
                    } else {
                        UpdateUiState.Downloading(-1f)
                    }
                }
            }"""
    s = s.replace(old, new)
    print("[50v2] downloadAndInstall 已接进度回调")
else:
    print("[50v2] downloadAndInstall 已接进度，跳过")

# 4c4. 检查更新区加确认弹窗状态（锚在 [50] 检查更新注释 + Spacer）
if "showDownloadConfirm" not in s:
    anchor = """            // [50] 检查更新
            Spacer(Modifier.height(16.dp))"""
    assert s.count(anchor) == 1, "[50v2] 确认弹窗状态锚点异常"
    s = s.replace(anchor, anchor + "\n            var showDownloadConfirm by remember { mutableStateOf(false) }")
    print("[50v2] 确认弹窗状态已加")
else:
    print("[50v2] 确认弹窗状态已存在，跳过")

# 4c5. 下载进度条（锚在状态文案 if 块之后，按钮文案 when 之前；用 as? 安全转避免委托属性 smart cast 失效）
# [50v5] 加宽：v5 已删细线（进度进按钮，见 MaterialTheme.shapes.large）时不再加回来，否则二跑会把它加回来。
if "LinearProgressIndicator(" not in s and "MaterialTheme.shapes.large" not in s:
    anchor = """            if (statusText != null) {
                Text(
                    text = statusText,
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.padding(bottom = 12.dp),
                )
            }"""
    assert s.count(anchor) == 1, "[50v2] 进度条锚点异常"
    bar = anchor + """
            // [50v2] 下载进度条（有总大小时定量百分比，无总大小时不定量）
            val downloading = updateState as? UpdateUiState.Downloading
            if (downloading != null) {
                val p = downloading.progress
                if (p >= 0f) {
                    LinearProgressIndicator(
                        progress = { p },
                        modifier = Modifier.fillMaxWidth().padding(bottom = 8.dp),
                    )
                    Text(
                        text = stringResource(R.string.update_download_percent, (p * 100).toInt()),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.padding(bottom = 12.dp),
                    )
                } else {
                    LinearProgressIndicator(
                        modifier = Modifier.fillMaxWidth().padding(bottom = 12.dp),
                    )
                }
            }"""
    s = s.replace(anchor, bar)
    print("[50v2] 下载进度条已加")
else:
    print("[50v2] 下载进度条已存在，跳过")

# 4c6. 按钮 onClick：下载类点按先弹确认（检查类直接查）
if "showDownloadConfirm = true" not in s:
    old = """            val onButtonClick = when (updateState) {
                UpdateUiState.Idle -> onCheckUpdate
                UpdateUiState.Checking -> onCheckUpdate
                is UpdateUiState.UpToDate -> onDownloadAndInstall
                is UpdateUiState.Available -> onDownloadAndInstall
                is UpdateUiState.Downloading -> onDownloadAndInstall
                UpdateUiState.CheckFailed -> onCheckUpdate
                UpdateUiState.DownloadFailed -> onDownloadAndInstall
                is UpdateUiState.NeedInstallPermission -> onDownloadAndInstall
                is UpdateUiState.InstallFailed -> onDownloadAndInstall
            }"""
    assert s.count(old) == 1, "[50v2] onButtonClick 锚点异常"
    new = """            val onButtonClick = when (updateState) {
                UpdateUiState.Idle -> onCheckUpdate
                UpdateUiState.Checking -> onCheckUpdate
                is UpdateUiState.UpToDate -> { showDownloadConfirm = true }
                is UpdateUiState.Available -> { showDownloadConfirm = true }
                is UpdateUiState.Downloading -> onDownloadAndInstall
                UpdateUiState.CheckFailed -> onCheckUpdate
                UpdateUiState.DownloadFailed -> { showDownloadConfirm = true }
                is UpdateUiState.NeedInstallPermission -> { showDownloadConfirm = true }
                is UpdateUiState.InstallFailed -> { showDownloadConfirm = true }
            }"""
    s = s.replace(old, new)
    print("[50v2] 按钮 onClick 已改确认弹窗")
else:
    print("[50v2] 按钮 onClick 已改，跳过")

# 4c7. 确认弹窗（锚在 Button 块之后）
if "R.string.update_confirm_title" not in s:
    anchor = """            Button(
                onClick = onButtonClick,
                enabled = buttonEnabled,
                modifier = Modifier.fillMaxWidth(),
            ) {
                Text(buttonText)
            }"""
    assert s.count(anchor) == 1, "[50v2] 确认弹窗锚点异常"
    dlg = anchor + """
            // [50v2] 下载前确认（取消/下载）
            if (showDownloadConfirm) {
                val confirmTag = when (updateState) {
                    is UpdateUiState.Available -> updateState.release.tagName
                    is UpdateUiState.UpToDate -> updateState.release.tagName
                    else -> null
                }
                AlertDialog(
                    onDismissRequest = { showDownloadConfirm = false },
                    title = { Text(stringResource(R.string.update_confirm_title)) },
                    text = {
                        Text(
                            if (confirmTag != null) {
                                stringResource(R.string.update_confirm_message, confirmTag)
                            } else {
                                stringResource(R.string.update_confirm_message_generic)
                            },
                        )
                    },
                    confirmButton = {
                        TextButton(onClick = {
                            showDownloadConfirm = false
                            onDownloadAndInstall()
                        }) {
                            Text(stringResource(R.string.update_confirm_download))
                        }
                    },
                    dismissButton = {
                        TextButton(onClick = { showDownloadConfirm = false }) {
                            Text(stringResource(R.string.update_confirm_cancel))
                        }
                    },
                )
            }"""
    s = s.replace(anchor, dlg)
    print("[50v2] 确认弹窗已加")
else:
    print("[50v2] 确认弹窗已存在，跳过")

brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v2] SettingsPage.kt 花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
open(path, "w", encoding="utf-8").write(s)
print("[50v2] SettingsPage.kt 花括号差值未变")
PYEOF
# 4c 收尾断言
# [50v5] 加宽：v5 已删细线 import（进度进按钮，见 MaterialTheme.shapes.large）时不再强制要求。
if ! grep -F -q "import androidx.compose.material3.LinearProgressIndicator" "$SP" && ! grep -F -q "MaterialTheme.shapes.large" "$SP"; then die "4c 收尾：缺 LinearProgressIndicator import"; fi
grep -F -q "import androidx.compose.material3.AlertDialog" "$SP" || die "4c 收尾：缺 AlertDialog import"
grep -F -q "data class Downloading(val progress: Float)" "$SP" || die "4c 收尾：Downloading 未改带进度"
# [50v5] 加宽：v5 用 Downloading(startProgress) 接进度，也算已接。
if ! grep -F -q "UpdateUiState.Downloading(0f)" "$SP" && ! grep -F -q "UpdateUiState.Downloading(startProgress)" "$SP"; then die "4c 收尾：downloadAndInstall 未接进度"; fi
grep -F -q "showDownloadConfirm" "$SP" || die "4c 收尾：确认弹窗状态未加"
# [50v5] 加宽：v5 已删细线（进度进按钮）时不再强制要求细线调用。
if ! grep -F -q "LinearProgressIndicator(" "$SP" && ! grep -F -q "MaterialTheme.shapes.large" "$SP"; then die "4c 收尾：进度条未加"; fi
grep -F -q "R.string.update_confirm_title" "$SP" || die "4c 收尾：确认弹窗未加"
if grep -F -q '!!' "$SP"; then die "4c 收尾：SettingsPage.kt 含裸 !!"; fi
info "[50v2] SettingsPage.kt 完成"

# === [50v3] 构建红修复：onButtonClick 加显式类型 ===
# 根因：v2 的 onButtonClick 用 when 混了函数引用（onCheckUpdate/onDownloadAndInstall）与 lambda（{ showDownloadConfirm = true }），
# 无显式类型时 Kotlin 把 when 推成 Any，Button(onClick = onButtonClick) 报 Argument type mismatch（CI SettingsPage.kt:518:27）。
# 修法：给 val 加显式类型 () -> Unit，lambda 按期望类型检查即合。
info "[50v3] 修复 onButtonClick 类型（构建红）"
python3 - "$SP" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if 'val onButtonClick: () -> Unit = when' not in s and 'val onButtonClick: () -> Unit = {' not in s:
    old = '            val onButtonClick = when (updateState) {'
    assert s.count(old) == 1, '[50v3] onButtonClick 锚点异常'
    new = '            val onButtonClick: () -> Unit = when (updateState) {'
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[50v3] onButtonClick 已加显式类型 () -> Unit')
else:
    print('[50v3] onButtonClick 已有显式类型或已由 v4 替换，跳过')
PYEOF
if ! grep -F -q 'val onButtonClick: () -> Unit = when' "$SP" && ! grep -F -q 'val onButtonClick: () -> Unit = {' "$SP"; then die "[50v3] 收尾：onButtonClick 未加显式类型"; fi
info "[50v3] onButtonClick 类型修复完成"

# === [50v4] 构建红再修复：onButtonClick 改 lambda 包 when 语句 ===
# 根因：v3 只加了显式类型，但 when 本身仍推 Any（CI 506:43 Initializer type mismatch）——
# when 混函数引用与 lambda 时，分支类型不归一，显式类型只让错从 Button 调用点挪到初始化点，根因未动。
# 修法：不再让 when 返回函数，改成 lambda 包 when 语句（分支全改直接调用/赋值语句），彻底避开函数类型归一。
info "[50v4] onButtonClick 改 lambda 包 when 语句（构建红再修）"
python3 - "$SP" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if 'val onButtonClick: () -> Unit = {' not in s:
    old = """            val onButtonClick: () -> Unit = when (updateState) {
                UpdateUiState.Idle -> onCheckUpdate
                UpdateUiState.Checking -> onCheckUpdate
                is UpdateUiState.UpToDate -> { showDownloadConfirm = true }
                is UpdateUiState.Available -> { showDownloadConfirm = true }
                is UpdateUiState.Downloading -> onDownloadAndInstall
                UpdateUiState.CheckFailed -> onCheckUpdate
                UpdateUiState.DownloadFailed -> { showDownloadConfirm = true }
                is UpdateUiState.NeedInstallPermission -> { showDownloadConfirm = true }
                is UpdateUiState.InstallFailed -> { showDownloadConfirm = true }
            }"""
    assert s.count(old) == 1, '[50v4] onButtonClick 锚点异常'
    new = """            val onButtonClick: () -> Unit = {
                when (updateState) {
                    UpdateUiState.Idle -> onCheckUpdate()
                    UpdateUiState.Checking -> onCheckUpdate()
                    is UpdateUiState.UpToDate -> showDownloadConfirm = true
                    is UpdateUiState.Available -> showDownloadConfirm = true
                    is UpdateUiState.Downloading -> onDownloadAndInstall()
                    UpdateUiState.CheckFailed -> onCheckUpdate()
                    UpdateUiState.DownloadFailed -> showDownloadConfirm = true
                    is UpdateUiState.NeedInstallPermission -> showDownloadConfirm = true
                    is UpdateUiState.InstallFailed -> showDownloadConfirm = true
                }
            }"""
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[50v4] onButtonClick 已改 lambda 包 when 语句')
else:
    print('[50v4] onButtonClick 已是 lambda 包 when 语句，跳过')
PYEOF
grep -F -q 'val onButtonClick: () -> Unit = {' "$SP" || die "[50v4] 收尾：onButtonClick 未改 lambda 包 when"
# [50v5] 加宽：v5 的 UpToDate 分支先判 apkCached（已下好直装），也算分支已落盘。
if ! grep -F -q 'is UpdateUiState.UpToDate -> showDownloadConfirm = true' "$SP" && ! grep -F -q 'is UpdateUiState.UpToDate -> if (apkCached) onDownloadAndInstall() else showDownloadConfirm = true' "$SP" && ! grep -F -q 'is UpdateUiState.UpToDate -> onCheckUpdate() // [50v13]' "$SP"; then die "[50v4] 收尾：when 语句分支未落盘"; fi
info "[50v4] onButtonClick lambda 包 when 完成"

# === [50v5] 按钮内进度 + 暂停/继续 + 已下好直接装 + 打开自动检查 ===
# 四件事一次做（用户 2026-12-01 连追四问）：
# ① 删细线 LinearProgressIndicator，进度做到“正在下载…”粗按钮里（按钮背景随进度填充）。
# ② 下载中按钮可点：点一次暂停，再点继续（Range 断点续传；服务器不支持 Range 则从头重下）。
#    状态机加 Paused 态；下载中按钮文案“暂停”、已暂停“继续下载”，进度保留；取消逻辑不变
#    （确认弹窗的取消仍是取消下载、清临时文件；暂停不删临时文件、不清进度）。
# ③ 已下好直接装：点按钮前按本次 Release 的 asset size 比对缓存文件，大小一致即同一包直接装、
#    不一致（旧包/残缺）删掉重下；同版本新构建也按 size 比对；暂停的临时文件不算已下载。
#    判定只认本次要装的那个 Release（checkUpdate 刚查到的 latest），绝不能把旧包当新包装。
# ④ 关于弹窗每次打开自动查一次（LaunchedEffect(Unit)，只在进组合时跑一次，重组不重跑；
#    关弹窗再开重新进组合再查一次）；“检查更新”按钮保留作手动重查。
# 注意：仿真验不了编译与真机（Range 续传、安装器、自动检查时序以 CI 构建与装机为准）。
info "== 5. [50v5] 按钮内进度 + 暂停/继续 + 已下好直接装 + 打开自动检查 =="
# 5a. strings.xml 加 4 条文案
python3 - "$SX" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
if 'name="update_pause"' not in s:
    anchor = '    <string name="update_confirm_cancel">取消</string>\n'
    assert s.count(anchor) == 1, "[50v5] strings 文案锚点异常"
    block = anchor + (
        '    <string name="update_pause">暂停</string>\n'
        '    <string name="update_resume">继续下载</string>\n'
        '    <string name="update_install">安装</string>\n'
        '    <string name="update_paused">已暂停</string>\n'
    )
    s = s.replace(anchor, block)
    open(path, "w", encoding="utf-8").write(s)
    print("[50v5] strings.xml 4 条文案已加")
else:
    print("[50v5] strings.xml 文案已存在，跳过")
PYEOF
for k in update_pause update_resume update_install update_paused; do grep -F -q "name=\"$k\"" "$SX" || die "5a 收尾：strings 缺 $k"; done
info "[50v5] strings.xml 完成"
# 5b. AppUpdater.kt：ReleaseInfo 加 apkSize + cachedApkIfComplete + downloadApk（Range 续传 + 暂停）
python3 - "$UP" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")

# 5b1. ReleaseInfo 加 apkSize（本次 Release 的 asset size，供缓存比对）
if "val apkSize: Long" not in s:
    old = """    data class ReleaseInfo(
        val tagName: String,
        val apkUrl: String,
        val apkUpdatedAtMs: Long,
    )"""
    assert s.count(old) == 1, "[50v5] ReleaseInfo 锚点异常"
    new = """    data class ReleaseInfo(
        val tagName: String,
        val apkUrl: String,
        val apkUpdatedAtMs: Long,
        /** [50v5] 本次 Release 里 APK 的字节数（asset size）；<=0 表示取不到。 */
        val apkSize: Long,
    )"""
    s = s.replace(old, new)
    print("[50v5] ReleaseInfo 已加 apkSize")
else:
    print("[50v5] ReleaseInfo 已有 apkSize，跳过")

# 5b2. checkForUpdate 解析 size 并传入 ReleaseInfo
if "apkSize = asset.optLong" not in s:
    old = """            var apkUrl: String? = null
            var apkUpdatedAtMs = 0L"""
    assert s.count(old) == 1, "[50v5] checkForUpdate 变量锚点异常"
    new = """            var apkUrl: String? = null
            var apkUpdatedAtMs = 0L
            var apkSize = 0L"""
    s = s.replace(old, new)
    old2 = """                    apkUrl = asset.optString("browser_download_url", "")
                    apkUpdatedAtMs = parseIso8601(asset.optString("updated_at", ""))"""
    assert s.count(old2) == 1, "[50v5] checkForUpdate 解析锚点异常"
    new2 = """                    apkUrl = asset.optString("browser_download_url", "")
                    apkUpdatedAtMs = parseIso8601(asset.optString("updated_at", ""))
                    apkSize = asset.optLong("size", 0L)"""
    s = s.replace(old2, new2)
    old3 = "            val release = ReleaseInfo(tagName, url, apkUpdatedAtMs)"
    assert s.count(old3) == 1, "[50v5] ReleaseInfo 构造锚点异常"
    s = s.replace(old3, "            val release = ReleaseInfo(tagName, url, apkUpdatedAtMs, apkSize)")
    print("[50v5] checkForUpdate 已解析 size")
else:
    print("[50v5] checkForUpdate 已解析 size，跳过")

# 5b3. downloadApk 整函数替换：Range 续传 + 暂停（shouldStop）+ DownloadResult；附 cachedApkIfComplete
if "cachedApkIfComplete" not in s:
    start_marker = "    /** [50v2] 下载 APK，边下边回调进度（downloaded/total 字节；total<=0 表示未知总大小）。 */"
    end_marker = "    fun installApk("
    assert s.count(start_marker) == 1, "[50v5] downloadApk 起始锚点异常"
    assert s.count(end_marker) == 1, "[50v5] downloadApk 结束锚点异常"
    start = s.index(start_marker)
    end = s.index(end_marker, start)
    new_fn = '''    /** [50v5] 缓存文件是不是本次要装的那个包：只认本次 Release 的 asset size。
     * 大小一致即同一包，直接返回文件（跳过下载）；不一致（旧包/残缺）删掉返回 null（重下）；
     * size 取不到（<=0）时文件存在且 >0 也当已下载。暂停中的临时文件因大小不完整，不会命中。
     * 同版本新构建也按 size 比对走同一分支。绝不能把旧包当新包装。 */
    fun cachedApkIfComplete(context: Context, expectedSize: Long): File? {
        val f = File(context.cacheDir, APK_FILE_NAME)
        if (!f.exists()) return null
        if (expectedSize > 0L) {
            if (f.length() == expectedSize) return f
            f.delete()
            return null
        }
        if (f.length() > 0L) return f
        f.delete()
        return null
    }

    /** [50v5] 下载结果：Done（下好）、Paused（暂停，文件与进度保留）、Failed（失败，文件已删）。 */
    sealed class DownloadResult {
        data class Done(val file: File) : DownloadResult()
        data class Paused(val downloaded: Long, val total: Long) : DownloadResult()
        object Failed : DownloadResult()
    }

    /** [50v5] 下载 APK：断点续传（Range）+ 暂停（shouldStop）+ 进度回调。
     * 续传：缓存文件存在且 >0 时带 Range 请求头；服务器回 206 则追加续下，
     * 回 200（不支持 Range）则删旧文件从头重下。暂停：每块前检查 shouldStop()，为真则停下、
     * 保留临时文件、返回 Paused；不删文件、不清进度。失败（异常且非暂停）才删文件。
     * 注意：shouldStop 在网络阻塞读块时最多等一个 readTimeout（30s）才生效。 */
    fun downloadApk(
        context: Context,
        url: String,
        onProgress: (downloaded: Long, total: Long) -> Unit = { _, _ -> },
        shouldStop: () -> Boolean = { false },
    ): DownloadResult {
        val outFile = File(context.cacheDir, APK_FILE_NAME)
        var downloaded = 0L
        var total = 0L
        return try {
            val existing = if (outFile.exists()) outFile.length() else 0L
            val conn = (URL(url).openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                setRequestProperty("User-Agent", "HarBox")
                if (existing > 0L) setRequestProperty("Range", "bytes=" + existing + "-")
                connectTimeout = 15_000
                readTimeout = 30_000
            }
            val code = conn.responseCode
            if (code != HttpURLConnection.HTTP_OK && code != HttpURLConnection.HTTP_PARTIAL) {
                conn.disconnect()
                return DownloadResult.Failed
            }
            val resumed = code == HttpURLConnection.HTTP_PARTIAL
            val remaining = conn.contentLengthLong
            total = if (resumed) {
                if (remaining > 0L) existing + remaining else -1L
            } else {
                remaining
            }
            downloaded = if (resumed) existing else 0L
            if (!resumed && existing > 0L) {
                outFile.delete()
            }
            var lastPercent = -1
            var paused = false
            onProgress(downloaded, total)
            conn.inputStream.use { input ->
                FileOutputStream(outFile, resumed).use { output ->
                    val buf = ByteArray(8192)
                    while (true) {
                        if (shouldStop()) {
                            paused = true
                            break
                        }
                        val n = input.read(buf)
                        if (n < 0) break
                        output.write(buf, 0, n)
                        downloaded += n
                        if (total > 0) {
                            val percent = ((downloaded * 100L) / total).toInt()
                            if (percent != lastPercent) {
                                lastPercent = percent
                                onProgress(downloaded, total)
                            }
                        }
                    }
                    output.flush()
                }
            }
            onProgress(downloaded, total)
            conn.disconnect()
            if (paused) {
                DownloadResult.Paused(downloaded, total)
            } else if (outFile.exists() && outFile.length() > 0) {
                DownloadResult.Done(outFile)
            } else {
                DownloadResult.Failed
            }
        } catch (e: Exception) {
            if (shouldStop()) {
                DownloadResult.Paused(downloaded, total)
            } else {
                outFile.delete()
                DownloadResult.Failed
            }
        }
    }

'''
    s = s[:start] + new_fn + s[end:]
    print("[50v5] downloadApk 已换 Range 续传 + 暂停")
else:
    print("[50v5] downloadApk 已是 v5，跳过")
brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v5] AppUpdater.kt 花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
open(path, "w", encoding="utf-8").write(s)
print("[50v5] AppUpdater.kt 花括号差值未变")
PYEOF
# 5b 收尾断言
grep -F -q "val apkSize: Long" "$UP" || die "5b 收尾：ReleaseInfo 缺 apkSize"
grep -F -q "cachedApkIfComplete" "$UP" || die "5b 收尾：缺 cachedApkIfComplete"
grep -F -q "sealed class DownloadResult" "$UP" || die "5b 收尾：缺 DownloadResult"
grep -F -q "shouldStop" "$UP" || die "5b 收尾：downloadApk 缺 shouldStop"
grep -F -q "HTTP_PARTIAL" "$UP" || die "5b 收尾：downloadApk 缺 Range 206 判断"
grep -F -q 'setRequestProperty("Range"' "$UP" || die "5b 收尾：downloadApk 缺 Range 请求头"
if grep -F -q '!!' "$UP"; then die "5b 收尾：AppUpdater 含裸 !!"; fi
info "[50v5] AppUpdater.kt 完成"
# 5c. SettingsPage.kt ViewModel：Paused 态 + 暂停/继续 + 缓存直装 + 防抖
python3 - "$SP" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")

# 5c1. UpdateUiState 加 Paused 态
if "data class Paused" not in s:
    old = """    /** [50v2] 下载中进度：0f..1f；-1f 表示总大小未知（不定量）。 */
    data class Downloading(val progress: Float) : UpdateUiState"""
    assert s.count(old) == 1, "[50v5] Paused 锚点异常"
    new = old + """
    /** [50v5] 已暂停：进度保留（同 Downloading 的 0f..1f / -1f），点继续走 Range 续传。 */
    data class Paused(val progress: Float) : UpdateUiState"""
    s = s.replace(old, new)
    print("[50v5] UpdateUiState 已加 Paused")
else:
    print("[50v5] UpdateUiState 已有 Paused，跳过")

# 5c2. 加 _apkCached + downloadJob + pauseRequested
if "val apkCached" not in s:
    old = """    private val _updateState = mutableStateOf<UpdateUiState>(UpdateUiState.Idle)
    val updateState: State<UpdateUiState> = _updateState"""
    assert s.count(old) == 1, "[50v5] ViewModel 状态锚点异常"
    new = old + """
    private val _apkCached = mutableStateOf(false)
    val apkCached: State<Boolean> = _apkCached
    private var downloadJob: Job? = null
    @kotlin.jvm.Volatile
    private var pauseRequested = false"""
    s = s.replace(old, new)
    print("[50v5] ViewModel 已加 apkCached/downloadJob/pauseRequested")
else:
    print("[50v5] ViewModel 状态已加，跳过")

# 5c3. checkUpdate 守卫加 Paused（暂停时不重查，防 pendingRelease 被新 Release 顶掉导致续传错文件）；查完更新 apkCached
if "cur is UpdateUiState.Paused" not in s:
    old = """    fun checkUpdate(appContext: Context) {
        val cur = _updateState.value
        if (cur is UpdateUiState.Checking || cur is UpdateUiState.Downloading) return"""
    assert s.count(old) == 1, "[50v5] checkUpdate 守卫锚点异常"
    new = """    fun checkUpdate(appContext: Context) {
        val cur = _updateState.value
        if (cur is UpdateUiState.Checking || cur is UpdateUiState.Downloading || cur is UpdateUiState.Paused) return"""
    s = s.replace(old, new)
    print("[50v5] checkUpdate 守卫已加 Paused")
else:
    print("[50v5] checkUpdate 守卫已有 Paused，跳过")
if "_apkCached.value = AppUpdater.cachedApkIfComplete" not in s:
    old = "                    _updateState.value = UpdateUiState.Available(outcome.release, outcome.isNewVersion)"
    assert s.count(old) == 1, "[50v5] checkUpdate Available 锚点异常"
    s = s.replace(old, old + "\n                    _apkCached.value = AppUpdater.cachedApkIfComplete(appContext, outcome.release.apkSize) != null")
    old2 = "                    _updateState.value = UpdateUiState.UpToDate(outcome.release)"
    assert s.count(old2) == 1, "[50v5] checkUpdate UpToDate 锚点异常"
    s = s.replace(old2, old2 + "\n                    _apkCached.value = AppUpdater.cachedApkIfComplete(appContext, outcome.release.apkSize) != null")
    print("[50v5] checkUpdate 查完已更新 apkCached")
else:
    print("[50v5] checkUpdate apkCached 已接，跳过")

# 5c4. downloadAndInstall 重写（缓存直装 + 续传 + 暂停 + 防抖）；加 pauseDownload + installFile
if "fun pauseDownload()" not in s:
    start_marker = "    /** [50] 点“下载安装”/“重新安装”：下载 APK，下完调系统安装器覆盖安装。 */"
    end_marker = "}\n\n@Composable\nfun SettingsPage("
    assert s.count(start_marker) == 1, "[50v5] downloadAndInstall 起始锚点异常"
    assert s.count(end_marker) == 1, "[50v5] downloadAndInstall 结束锚点异常"
    start = s.index(start_marker)
    end = s.index(end_marker, start)
    new_fns = '''    /** [50v5] 点“下载/安装”/“继续下载”：先查缓存（本次 Release 的 asset size 比对），
     * 已下好直接装、不重下；否则下载（暂停后点继续走 Range 续传）。暂停中的临时文件不走直装分支。
     * 防抖：已有下载任务在跑时直接返回，重复点不起新任务。 */
    fun downloadAndInstall(appContext: Context) {
        val release = pendingRelease ?: return
        if (downloadJob?.isActive == true) return
        val cur = _updateState.value
        if (cur is UpdateUiState.Checking) return
        if (cur is UpdateUiState.Downloading) return
        if (cur !is UpdateUiState.Paused) {
            val cached = AppUpdater.cachedApkIfComplete(appContext, release.apkSize)
            if (cached != null) {
                _apkCached.value = true
                installFile(appContext, cached)
                return
            }
        }
        pauseRequested = false
        _apkCached.value = false
        downloadJob = viewModelScope.launch {
            val startProgress = (cur as? UpdateUiState.Paused)?.progress ?: 0f
            _updateState.value = UpdateUiState.Downloading(startProgress)
            val result = withContext(Dispatchers.IO) {
                AppUpdater.downloadApk(
                    appContext,
                    release.apkUrl,
                    onProgress = { downloaded, total ->
                        _updateState.value = if (total > 0) {
                            UpdateUiState.Downloading(downloaded.toFloat() / total.toFloat())
                        } else {
                            UpdateUiState.Downloading(-1f)
                        }
                    },
                    shouldStop = { pauseRequested },
                )
            }
            when (result) {
                is AppUpdater.DownloadResult.Done -> {
                    _apkCached.value = true
                    installFile(appContext, result.file)
                }
                is AppUpdater.DownloadResult.Paused -> {
                    val p = if (result.total > 0) result.downloaded.toFloat() / result.total.toFloat() else -1f
                    _updateState.value = UpdateUiState.Paused(p)
                }
                AppUpdater.DownloadResult.Failed -> {
                    _updateState.value = UpdateUiState.DownloadFailed
                }
            }
        }
    }

    /** [50v5] 点“暂停”：只置标志，下载循环下次读块前停下、保留临时文件与进度。 */
    fun pauseDownload() {
        if (_updateState.value is UpdateUiState.Downloading) {
            pauseRequested = true
        }
    }

    /** [50v5] 调安装器（缓存直装与下载完成共用）。 */
    private fun installFile(appContext: Context, file: File) {
        viewModelScope.launch {
            val release = pendingRelease ?: return@launch
            when (AppUpdater.installApk(appContext, file)) {
                AppUpdater.InstallOutcome.Launched -> {
                    _updateState.value = if (pendingWasAvailable) {
                        UpdateUiState.Available(release, pendingWasNewVersion)
                    } else {
                        UpdateUiState.UpToDate(release)
                    }
                }
                AppUpdater.InstallOutcome.NeedInstallPermission -> {
                    _updateState.value = UpdateUiState.NeedInstallPermission
                }
                AppUpdater.InstallOutcome.Failed -> {
                    _updateState.value = UpdateUiState.InstallFailed
                }
            }
        }
    }
'''
    s = s[:start] + new_fns + s[end:]
    print("[50v5] downloadAndInstall 已重写 + pauseDownload/installFile 已加")
else:
    print("[50v5] downloadAndInstall 已是 v5，跳过")
brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v5] SettingsPage.kt（ViewModel）花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
open(path, "w", encoding="utf-8").write(s)
print("[50v5] SettingsPage.kt（ViewModel）花括号差值未变")
PYEOF
# 5c 收尾断言
grep -F -q "data class Paused(val progress: Float)" "$SP" || die "5c 收尾：缺 Paused 态"
grep -F -q "val apkCached" "$SP" || die "5c 收尾：缺 apkCached"
grep -F -q "fun pauseDownload()" "$SP" || die "5c 收尾：缺 pauseDownload"
grep -F -q "downloadJob?.isActive" "$SP" || die "5c 收尾：缺下载防抖"
if ! grep -F -q "cachedApkIfComplete(appContext, release.apkSize)" "$SP" && ! grep -F -q "cachedApkIfComplete(appContext, release)" "$SP"; then die "5c 收尾：缺缓存直装分支"; fi # [50v9] 加宽认新调用
grep -F -q "private fun installFile" "$SP" || die "5c 收尾：缺 installFile"
if grep -F -q '!!' "$SP"; then die "5c 收尾：SettingsPage.kt 含裸 !!"; fi
info "[50v5] SettingsPage.kt ViewModel 完成"
# 5d. SettingsPage.kt AboutSheet：自动检查 + 按钮内进度 + 暂停/继续 + 缓存文案
python3 - "$SP" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")

# 5d0. 补 import（v5 新增：Box/background/LaunchedEffect/Alignment/clip/File/Job）
if "import androidx.compose.foundation.background" not in s or "import androidx.compose.foundation.layout.Box" not in s or "import androidx.compose.runtime.LaunchedEffect" not in s or "import androidx.compose.ui.Alignment" not in s or "import androidx.compose.ui.draw.clip" not in s or "import java.io.File" not in s or "import kotlinx.coroutines.Job" not in s:
    anchor = "import androidx.compose.material3.Button"
    assert s.count(anchor) == 1, "[50v5] import 锚点异常"
    add = ""
    if "import androidx.compose.foundation.background" not in s:
        add += "import androidx.compose.foundation.background\n"
    if "import androidx.compose.foundation.layout.Box" not in s:
        add += "import androidx.compose.foundation.layout.Box\n"
    if "import androidx.compose.runtime.LaunchedEffect" not in s:
        add += "import androidx.compose.runtime.LaunchedEffect\n"
    if "import androidx.compose.ui.Alignment" not in s:
        add += "import androidx.compose.ui.Alignment\n"
    if "import androidx.compose.ui.draw.clip" not in s:
        add += "import androidx.compose.ui.draw.clip\n"
    if "import java.io.File" not in s:
        add += "import java.io.File\n"
    if "import kotlinx.coroutines.Job" not in s:
        add += "import kotlinx.coroutines.Job\n"
    s = s.replace(anchor, add + anchor)
    print("[50v5] v5 import 已补")
else:
    print("[50v5] v5 import 已存在，跳过")

# 5d1. SettingsPage 读 apkCached；AboutSheet 调用点传 apkCached + onPauseDownload；签名加 2 参数
if "val apkCached by vm.apkCached" not in s:
    anchor = "    val updateState by vm.updateState"
    assert s.count(anchor) == 1, "[50v5] apkCached 读取锚点异常"
    s = s.replace(anchor, anchor + "\n    val apkCached by vm.apkCached")
    print("[50v5] SettingsPage 已读 apkCached")
else:
    print("[50v5] SettingsPage 已读 apkCached，跳过")
if "onPauseDownload" not in s:
    old_call = """        AboutSheet(
            versionName = versionName,
            updateState = updateState,
            onCheckUpdate = { vm.checkUpdate(context.applicationContext) },
            onDownloadAndInstall = { vm.downloadAndInstall(context.applicationContext) },
            onDismiss = { aboutSheet = false },
        )"""
    assert s.count(old_call) == 1, "[50v5] AboutSheet 调用点锚点异常"
    new_call = """        AboutSheet(
            versionName = versionName,
            updateState = updateState,
            apkCached = apkCached,
            onCheckUpdate = { vm.checkUpdate(context.applicationContext) },
            onDownloadAndInstall = { vm.downloadAndInstall(context.applicationContext) },
            onPauseDownload = { vm.pauseDownload() },
            onDismiss = { aboutSheet = false },
        )"""
    s = s.replace(old_call, new_call)
    old_sig = """private fun AboutSheet(
    versionName: String,
    updateState: UpdateUiState,
    onCheckUpdate: () -> Unit,
    onDownloadAndInstall: () -> Unit,
    onDismiss: () -> Unit,
) {"""
    assert s.count(old_sig) == 1, "[50v5] AboutSheet 签名锚点异常"
    new_sig = """private fun AboutSheet(
    versionName: String,
    updateState: UpdateUiState,
    apkCached: Boolean,
    onCheckUpdate: () -> Unit,
    onDownloadAndInstall: () -> Unit,
    onPauseDownload: () -> Unit,
    onDismiss: () -> Unit,
) {"""
    s = s.replace(old_sig, new_sig)
    print("[50v5] AboutSheet 调用点与签名已加 apkCached/onPauseDownload")
else:
    print("[50v5] AboutSheet 调用点与签名已加，跳过")

# 5d2. 打开自动检查一次（LaunchedEffect(Unit)：只在 AboutSheet 进组合时跑一次；重组不重跑；关弹窗再开重新进组合再查一次）
if "LaunchedEffect(Unit)" not in s:
    anchor = """    AVBoxBottomSheet(
        onDismissRequest = onDismiss,"""
    assert s.count(anchor) == 1, "[50v5] 自动检查锚点异常"
    auto = """    // [50v5] 弹窗每次打开自动查一次（LaunchedEffect(Unit) 只在进组合时跑一次；检查中/下载中/暂停时 ViewModel 守卫会挡重复请求；关弹窗时检查在 viewModelScope 里照常跑完，不崩）
    LaunchedEffect(Unit) {
        onCheckUpdate()
    }
"""
    s = s.replace(anchor, auto + anchor)
    print("[50v5] 打开自动检查已加")
else:
    print("[50v5] 打开自动检查已存在，跳过")

# 5d3. statusText 加 Paused 分支
if "R.string.update_paused" not in s:
    old = """                is UpdateUiState.Downloading -> stringResource(R.string.update_downloading)
                UpdateUiState.CheckFailed -> stringResource(R.string.update_check_failed)"""
    assert s.count(old) == 1, "[50v5] statusText Paused 锚点异常"
    new = """                is UpdateUiState.Downloading -> stringResource(R.string.update_downloading)
                is UpdateUiState.Paused -> stringResource(R.string.update_paused)
                UpdateUiState.CheckFailed -> stringResource(R.string.update_check_failed)"""
    s = s.replace(old, new)
    print("[50v5] statusText 已加 Paused")
else:
    print("[50v5] statusText 已有 Paused，跳过")

# 5d4. 删细线进度条 + 百分比 Text + LinearProgressIndicator import
if "LinearProgressIndicator(" in s:
    old = """            // [50v2] 下载进度条（有总大小时定量百分比，无总大小时不定量）
            val downloading = updateState as? UpdateUiState.Downloading
            if (downloading != null) {
                val p = downloading.progress
                if (p >= 0f) {
                    LinearProgressIndicator(
                        progress = { p },
                        modifier = Modifier.fillMaxWidth().padding(bottom = 8.dp),
                    )
                    Text(
                        text = stringResource(R.string.update_download_percent, (p * 100).toInt()),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.padding(bottom = 12.dp),
                    )
                } else {
                    LinearProgressIndicator(
                        modifier = Modifier.fillMaxWidth().padding(bottom = 12.dp),
                    )
                }
            }
"""
    assert s.count(old) == 1, "[50v5] 细线进度条锚点异常"
    s = s.replace(old, "")
    imp = "import androidx.compose.material3.LinearProgressIndicator\n"
    assert s.count(imp) == 1, "[50v5] LinearProgressIndicator import 锚点异常"
    s = s.replace(imp, "")
    print("[50v5] 细线进度条与 import 已删")
else:
    print("[50v5] 细线进度条已删，跳过")

# 5d5. 进度提取 + buttonText 重写 + buttonEnabled 只禁 Checking
if "val paused = updateState as? UpdateUiState.Paused" not in s:
    old = """            val buttonText = when (updateState) {
                UpdateUiState.Idle -> stringResource(R.string.update_check)
                UpdateUiState.Checking -> stringResource(R.string.update_checking)
                is UpdateUiState.UpToDate -> stringResource(R.string.update_reinstall)
                is UpdateUiState.Available -> stringResource(R.string.update_download)
                is UpdateUiState.Downloading -> stringResource(R.string.update_downloading)
                UpdateUiState.CheckFailed -> stringResource(R.string.update_retry_check)
                UpdateUiState.DownloadFailed -> stringResource(R.string.update_download)
                is UpdateUiState.NeedInstallPermission -> stringResource(R.string.update_download)
                is UpdateUiState.InstallFailed -> stringResource(R.string.update_download)
            }"""
    assert s.count(old) == 1, "[50v5] buttonText 锚点异常"
    new = """            // [50v5] 下载/暂停共用进度（0f..1f；-1f 未知总大小），按钮内填充与文案共用
            val downloading = updateState as? UpdateUiState.Downloading
            val paused = updateState as? UpdateUiState.Paused
            val progress = downloading?.progress ?: paused?.progress ?: -1f
            val buttonText = when (updateState) {
                UpdateUiState.Idle -> stringResource(R.string.update_check)
                UpdateUiState.Checking -> stringResource(R.string.update_checking)
                is UpdateUiState.UpToDate -> if (apkCached) stringResource(R.string.update_install) else stringResource(R.string.update_reinstall)
                is UpdateUiState.Available -> if (apkCached) stringResource(R.string.update_install) else stringResource(R.string.update_download)
                is UpdateUiState.Downloading -> if (progress >= 0f) stringResource(R.string.update_pause) + " " + stringResource(R.string.update_download_percent, (progress * 100).toInt()) else stringResource(R.string.update_pause)
                is UpdateUiState.Paused -> if (progress >= 0f) stringResource(R.string.update_resume) + " " + stringResource(R.string.update_download_percent, (progress * 100).toInt()) else stringResource(R.string.update_resume)
                UpdateUiState.CheckFailed -> stringResource(R.string.update_retry_check)
                UpdateUiState.DownloadFailed -> stringResource(R.string.update_download)
                is UpdateUiState.NeedInstallPermission -> stringResource(R.string.update_download)
                is UpdateUiState.InstallFailed -> stringResource(R.string.update_download)
            }"""
    s = s.replace(old, new)
    print("[50v5] buttonText 已重写")
else:
    print("[50v5] buttonText 已重写，跳过")
if "val buttonEnabled = updateState !is UpdateUiState.Checking\n" not in s and "[50v13]" not in s:
    old = "            val buttonEnabled = updateState !is UpdateUiState.Checking && updateState !is UpdateUiState.Downloading"
    assert s.count(old) == 1, "[50v5] buttonEnabled 锚点异常"
    s = s.replace(old, "            val buttonEnabled = updateState !is UpdateUiState.Checking")
    print("[50v5] buttonEnabled 已改只禁 Checking")
else:
    print("[50v5] buttonEnabled 已是只禁 Checking，跳过")

# 5d6. onButtonClick 改（Downloading→暂停，Paused→继续，Available/UpToDate→缓存直装否则确认）+ Button 改进度填充式
if "is UpdateUiState.Downloading -> onPauseDownload()" not in s:
    old = """            val onButtonClick: () -> Unit = {
                when (updateState) {
                    UpdateUiState.Idle -> onCheckUpdate()
                    UpdateUiState.Checking -> onCheckUpdate()
                    is UpdateUiState.UpToDate -> showDownloadConfirm = true
                    is UpdateUiState.Available -> showDownloadConfirm = true
                    is UpdateUiState.Downloading -> onDownloadAndInstall()
                    UpdateUiState.CheckFailed -> onCheckUpdate()
                    UpdateUiState.DownloadFailed -> showDownloadConfirm = true
                    is UpdateUiState.NeedInstallPermission -> showDownloadConfirm = true
                    is UpdateUiState.InstallFailed -> showDownloadConfirm = true
                }
            }"""
    assert s.count(old) == 1, "[50v5] onButtonClick 锚点异常"
    new = """            val onButtonClick: () -> Unit = {
                when (updateState) {
                    UpdateUiState.Idle -> onCheckUpdate()
                    UpdateUiState.Checking -> onCheckUpdate()
                    is UpdateUiState.UpToDate -> if (apkCached) onDownloadAndInstall() else showDownloadConfirm = true
                    is UpdateUiState.Available -> if (apkCached) onDownloadAndInstall() else showDownloadConfirm = true
                    is UpdateUiState.Downloading -> onPauseDownload()
                    is UpdateUiState.Paused -> onDownloadAndInstall()
                    UpdateUiState.CheckFailed -> onCheckUpdate()
                    UpdateUiState.DownloadFailed -> showDownloadConfirm = true
                    is UpdateUiState.NeedInstallPermission -> showDownloadConfirm = true
                    is UpdateUiState.InstallFailed -> showDownloadConfirm = true
                }
            }"""
    s = s.replace(old, new)
    print("[50v5] onButtonClick 已改")
else:
    print("[50v5] onButtonClick 已改，跳过")
if "MaterialTheme.shapes.large" not in s:
    old = """            Button(
                onClick = onButtonClick,
                enabled = buttonEnabled,
                modifier = Modifier.fillMaxWidth(),
            ) {
                Text(buttonText)
            }"""
    assert s.count(old) == 1, "[50v5] Button 锚点异常"
    new = """            Button(
                onClick = onButtonClick,
                enabled = buttonEnabled,
                modifier = Modifier.fillMaxWidth(),
                contentPadding = PaddingValues(0.dp),
            ) {
                // [50v5] 进度做到按钮里：底层按 progress 宽度填充半透明主题色块，上层居中放文案；-1f（未知总大小）不填充
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(48.dp)
                        .clip(MaterialTheme.shapes.large),
                ) {
                    if (progress >= 0f) {
                        Box(
                            modifier = Modifier
                                .fillMaxWidth(progress.coerceIn(0f, 1f))
                                .fillMaxHeight()
                                .background(MaterialTheme.colorScheme.onPrimary.copy(alpha = 0.3f)),
                        )
                    }
                    Text(
                        text = buttonText,
                        modifier = Modifier.align(Alignment.Center),
                    )
                }
            }"""
    s = s.replace(old, new)
    print("[50v5] Button 已改进度填充式")
else:
    print("[50v5] Button 已是进度填充式，跳过")
brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v5] SettingsPage.kt（AboutSheet）花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
open(path, "w", encoding="utf-8").write(s)
print("[50v5] SettingsPage.kt（AboutSheet）花括号差值未变")
PYEOF
# 5d 收尾断言
grep -F -q "LaunchedEffect(Unit)" "$SP" || die "5d 收尾：缺打开自动检查"
grep -F -q "onPauseDownload" "$SP" || die "5d 收尾：缺 onPauseDownload"
grep -F -q "apkCached: Boolean" "$SP" || die "5d 收尾：AboutSheet 缺 apkCached 参数"
grep -F -q "R.string.update_paused" "$SP" || die "5d 收尾：缺已暂停文案"
grep -F -q "R.string.update_pause" "$SP" || die "5d 收尾：缺暂停文案"
grep -F -q "R.string.update_resume" "$SP" || die "5d 收尾：缺继续下载文案"
grep -F -q "R.string.update_install" "$SP" || die "5d 收尾：缺安装文案"
grep -F -q "MaterialTheme.shapes.large" "$SP" || die "5d 收尾：Button 未改进度填充式"
if grep -F -q "LinearProgressIndicator(" "$SP"; then die "5d 收尾：细线进度条未删干净"; fi
if grep -F -q '!!' "$SP"; then die "5d 收尾：SettingsPage.kt 含裸 !!"; fi
info "[50v5] SettingsPage.kt AboutSheet 完成"
# 5e. [50v5] 收尾断言
grep -F -q 'name="update_pause"' "$SX" || die "5 收尾：strings 缺 update_pause"
grep -F -q 'name="update_resume"' "$SX" || die "5 收尾：strings 缺 update_resume"
grep -F -q 'name="update_install"' "$SX" || die "5 收尾：strings 缺 update_install"
grep -F -q 'name="update_paused"' "$SX" || die "5 收尾：strings 缺 update_paused"
grep -F -q "val apkSize: Long" "$UP" || die "5 收尾：ReleaseInfo 缺 apkSize"
grep -F -q "cachedApkIfComplete" "$UP" || die "5 收尾：缺 cachedApkIfComplete"
grep -F -q "sealed class DownloadResult" "$UP" || die "5 收尾：缺 DownloadResult"
grep -F -q "HTTP_PARTIAL" "$UP" || die "5 收尾：缺 Range 206"
grep -F -q "data class Paused(val progress: Float)" "$SP" || die "5 收尾：缺 Paused 态"
grep -F -q "fun pauseDownload()" "$SP" || die "5 收尾：缺 pauseDownload"
grep -F -q "LaunchedEffect(Unit)" "$SP" || die "5 收尾：缺打开自动检查"
grep -F -q "MaterialTheme.shapes.large" "$SP" || die "5 收尾：Button 未改进度填充式"
if grep -F -q "LinearProgressIndicator(" "$SP"; then die "5 收尾：细线进度条未删干净"; fi
if grep -F -q '!!' "$SP"; then die "5 收尾：SettingsPage.kt 含裸 !!"; fi
if grep -F -q '!!' "$UP"; then die "5 收尾：AppUpdater.kt 含裸 !!"; fi
info "[50v5] 按钮内进度 + 暂停/继续 + 已下好直接装 + 打开自动检查完成"
# ============ 6. [50v6] 停用开关阀门（用户 2026-12-04 定：只做停用，不要强制更新） ============
info "== 6. [50v6] 停用开关阀门 =="
MA="app/src/main/java/com/github/avbox/osc/ui/MainActivity.kt"
GATE="app/src/main/java/com/github/avbox/osc/util/AppGate.kt"
[ -f "$MA" ] || die "[50v6] 缺失前置文件: $MA"

# 6a. strings：停用墙文案 3 条（锚在 update_paused 之后）
python3 - "$SX" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
if 'name="gate_disabled_message"' in s:
    print("[50v6] gate 文案已存在，跳过")
else:
    anchor = '    <string name="update_paused">已暂停</string>\n'
    assert s.count(anchor) == 1, "[50v6] gate 文案插入锚点异常"
    block = anchor + (
        '    <string name="gate_disabled_message">当前版本已停用</string>\n'
        '    <string name="gate_retry_check">重试检查</string>\n'
        '    <string name="gate_exit">退出</string>\n'
    )
    s = s.replace(anchor, block)
    print("[50v6] gate 文案已插入（3 条）")
open(path, "w", encoding="utf-8").write(s)
PYEOF
grep -F -q 'name="gate_disabled_message"' "$SX" || die "6a 收尾：strings 缺 gate_disabled_message"
grep -F -q 'name="gate_retry_check"' "$SX" || die "6a 收尾：strings 缺 gate_retry_check"
grep -F -q 'name="gate_exit"' "$SX" || die "6a 收尾：strings 缺 gate_exit"
info "[50v6] strings.xml 完成"

# 6b. 新文件 util/AppGate.kt：拉 version.json（主 raw + 备 jsDelivr）、解析 enabled/message、KV 缓存
if [ -f "$GATE" ]; then
  grep -F -q "[50v6]" "$GATE" || die "[50v6] AppGate.kt 已存在但无 [50v6] 标记，拒绝覆盖"
  info "[50v6] AppGate.kt 已存在，跳过写入"
else
  cat > "$GATE" <<'KOTLIN_EOF'
package com.github.avbox.osc.util

import android.os.Handler
import android.os.Looper
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.atomic.AtomicBoolean

/**
 * [50v6] 停用开关阀门：拉仓库根目录 version.json，只看 enabled。
 *
 * enabled=false → 停用（MainActivity 全屏墙）；true/缺省 → 放行。
 * 配置三级镜像顺序试：raw.githubusercontent（带时间戳防缓存）→ jsDelivr → statically，第一个有效响应为准。
 * 上次有效配置存 KV（cache_ 前缀，主体 KV 动态注册为 String）；畸形 JSON/字段类型错
 * 视为拉取失败，保留旧缓存不误锁。只用 HttpURLConnection + org.json，零新依赖。
 */
object AppGate {

    data class GateConfig(val enabled: Boolean, val message: String)

    private const val PRIMARY_URL = "https://raw.githubusercontent.com/Xiaomu783/my.apk/main/version.json"
    private const val BACKUP_URL = "https://cdn.jsdelivr.net/gh/Xiaomu783/my.apk@main/version.json"
    private const val BACKUP2_URL = "https://cdn.statically.io/gh/Xiaomu783/my.apk@main/version.json"
    private const val CACHE_KEY = "cache_harbox_gate_config"
    private const val TIMEOUT_MS = 5_000
    private const val MIN_INTERVAL_MS = 10_000L

    private val checking = AtomicBoolean(false)

    @Volatile
    private var lastAttemptMs = 0L

    /** 读本地缓存的上次有效配置；无缓存/缓存畸形返回 null（调用方按放行处理）。 */
    fun cachedConfig(): GateConfig? = try {
        val raw = KV.get(CACHE_KEY, "")
        if (raw.isEmpty()) null else parseConfig(raw)
    } catch (e: Throwable) {
        null
    }

    /** 解析配置：enabled 缺省 true、message 缺省空；类型不对返回 null（不误锁）。 */
    fun parseConfig(text: String): GateConfig? = try {
        val json = JSONObject(text)
        val enabledValue = if (json.has("enabled")) json.get("enabled") else true
        val messageValue = if (json.has("message")) json.get("message") else ""
        if (enabledValue !is Boolean || messageValue !is String) {
            null
        } else {
            GateConfig(enabledValue, messageValue)
        }
    } catch (e: Throwable) {
        null
    }

    /**
     * 异步刷新配置（IO 线程拉取，主线程回调）。在途去重；非强制刷新 10 秒内不重复拉。
     * 拉到有效配置才覆盖缓存并回调该配置；拉取失败回调 null，调用方保留缓存判定。
     */
    fun refresh(force: Boolean, onResult: (GateConfig?) -> Unit) {
        val now = System.currentTimeMillis()
        if (!force && now - lastAttemptMs < MIN_INTERVAL_MS) return
        if (!checking.compareAndSet(false, true)) return
        lastAttemptMs = now
        Thread {
            val config = fetchConfig()
            if (config != null) {
                try {
                    val cached = JSONObject()
                        .put("enabled", config.enabled)
                        .put("message", config.message)
                        .toString()
                    KV.put(CACHE_KEY, cached)
                } catch (e: Throwable) {
                    // 缓存写失败不影响本次判定
                }
            }
            checking.set(false)
            Handler(Looper.getMainLooper()).post { onResult(config) }
        }.start()
    }

    private fun fetchConfig(): GateConfig? {
        fetchFrom(PRIMARY_URL + "?t=" + System.currentTimeMillis())?.let { return it }
        fetchFrom(BACKUP_URL)?.let { return it }
        return fetchFrom(BACKUP2_URL)
    }

    private fun fetchFrom(url: String): GateConfig? = try {
        val conn = (URL(url).openConnection() as HttpURLConnection).apply {
            requestMethod = "GET"
            setRequestProperty("User-Agent", "HarBox")
            connectTimeout = TIMEOUT_MS
            readTimeout = TIMEOUT_MS
            useCaches = false
        }
        if (conn.responseCode != HttpURLConnection.HTTP_OK) {
            conn.disconnect()
            null
        } else {
            val body = conn.inputStream.bufferedReader(Charsets.UTF_8).use { it.readText() }
            conn.disconnect()
            parseConfig(body)
        }
    } catch (e: Throwable) {
        null
    }
}
KOTLIN_EOF
  info "[50v6] AppGate.kt 已写入"
fi
grep -F -q "object AppGate" "$GATE" || die "6b 收尾：AppGate.kt 未写入"
grep -F -q "raw.githubusercontent.com/Xiaomu783/my.apk/main/version.json" "$GATE" || die "6b 收尾：缺主配置地址"
grep -F -q "cdn.jsdelivr.net/gh/Xiaomu783/my.apk@main/version.json" "$GATE" || die "6b 收尾：缺备配置地址"
grep -F -q "cdn.statically.io/gh/Xiaomu783/my.apk@main/version.json" "$GATE" || die "6b 收尾：缺第三级配置地址"
grep -F -q "cache_harbox_gate_config" "$GATE" || die "6b 收尾：缺缓存 key"
if grep -F -q '!!' "$GATE"; then die "6b 收尾：AppGate.kt 含裸 !!"; fi
info "[50v6] AppGate.kt 完成"

# 6c. MainActivity 接入：启动/回前台查、前台 5 分钟轻查、墙上 30 秒重试、全屏停用墙
python3 - "$MA" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")

# 6c1. imports
if "import com.github.avbox.osc.util.AppGate" not in s:
    anchor = "import com.github.avbox.osc.util.PermissionHelper\n"
    assert s.count(anchor) == 1, "[50v6] MainActivity import 锚点异常"
    imports = anchor + (
        "import androidx.activity.compose.BackHandler\n"
        "import androidx.compose.foundation.background\n"
        "import androidx.compose.foundation.layout.Arrangement\n"
        "import androidx.compose.foundation.layout.Box\n"
        "import androidx.compose.foundation.layout.Column\n"
        "import androidx.compose.foundation.layout.fillMaxSize\n"
        "import androidx.compose.foundation.layout.padding\n"
        "import androidx.compose.material3.Button\n"
        "import androidx.compose.material3.MaterialTheme\n"
        "import androidx.compose.material3.Text\n"
        "import androidx.compose.material3.TextButton\n"
        "import androidx.compose.runtime.Composable\n"
        "import androidx.compose.runtime.LaunchedEffect\n"
        "import androidx.compose.runtime.getValue\n"
        "import androidx.compose.runtime.mutableStateOf\n"
        "import androidx.compose.runtime.remember\n"
        "import androidx.compose.runtime.setValue\n"
        "import androidx.compose.ui.Alignment\n"
        "import androidx.compose.ui.Modifier\n"
        "import androidx.compose.ui.res.stringResource\n"
        "import androidx.compose.ui.unit.dp\n"
        "import com.github.avbox.osc.util.AppGate\n"
        "import kotlinx.coroutines.delay\n"
    )
    s = s.replace(anchor, imports)
    print("[50v6] MainActivity imports 已加")
else:
    print("[50v6] MainActivity imports 已存在，跳过")

# 6c2. 回前台触发检查（gateRefreshTick + onResume 自增）
if "gateRefreshTick" not in s:
    old = """    override fun onResume() {
        super.onResume()
        applyStatusBarAppearance()"""
    assert s.count(old) == 1, "[50v6] onResume 锚点异常"
    new = """    // [50v6] 停用开关：回前台时自增，触发 Compose 侧重新拉配置
    private val gateRefreshTick = mutableStateOf(0)

    override fun onResume() {
        super.onResume()
        gateRefreshTick.value++
        applyStatusBarAppearance()"""
    s = s.replace(old, new)
    print("[50v6] onResume 已接停用开关检查")
else:
    print("[50v6] onResume 已接停用开关检查，跳过")

# 6c3. setContent：缓存先判定上墙/放行，异步刷新；停用时只画墙不画主界面
if "AppGate.cachedConfig()" not in s:
    old = """        findViewById<ComposeView>(R.id.compose_view).setContent {
            AVBoxTheme {
                MainScreen()
            }
        }"""
    assert s.count(old) == 1, "[50v6] setContent 锚点异常"
    new = """        findViewById<ComposeView>(R.id.compose_view).setContent {
            AVBoxTheme {
                // [50v6] 停用开关：先读缓存判定（缓存停用立刻上墙），再异步拉新配置；
                // 拉不到保留缓存判定（无缓存放行、缓存停用断网继续拦），拉到新配置覆盖判定。
                val gateConfigState = remember { mutableStateOf(AppGate.cachedConfig()) }
                val gateTick by gateRefreshTick
                val refreshGate: (Boolean) -> Unit = { force ->
                    AppGate.refresh(force) { config ->
                        if (config != null) gateConfigState.value = config
                    }
                }
                LaunchedEffect(gateTick) { refreshGate(false) }
                LaunchedEffect(Unit) {
                    while (true) {
                        delay(if (gateConfigState.value?.enabled == false) 30_000L else 300_000L)
                        refreshGate(false)
                    }
                }
                if (gateConfigState.value?.enabled == false) {
                    BackHandler { }
                    GateWall(
                        message = gateConfigState.value?.message.orEmpty(),
                        onRetry = { refreshGate(true) },
                        onExit = { finish() },
                    )
                } else {
                    MainScreen()
                }
            }
        }"""
    s = s.replace(old, new)
    print("[50v6] setContent 已接停用墙")
else:
    print("[50v6] setContent 已接停用墙，跳过")

# 6c4. 文件尾加 GateWall 全屏停用墙（颜色走 MaterialTheme，不写死）
if "fun GateWall" not in s:
    wall = """
// [50v6] 全屏停用墙：只留重试检查与退出，返回键由调用方 BackHandler 吞掉
@Composable
private fun GateWall(message: String, onRetry: () -> Unit, onExit: () -> Unit) {
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(24.dp),
        contentAlignment = Alignment.Center,
    ) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            Text(
                text = message.ifEmpty { stringResource(R.string.gate_disabled_message) },
                style = MaterialTheme.typography.titleLarge,
                color = MaterialTheme.colorScheme.onBackground,
            )
            Button(onClick = onRetry) {
                Text(stringResource(R.string.gate_retry_check))
            }
            TextButton(onClick = onExit) {
                Text(stringResource(R.string.gate_exit))
            }
        }
    }
}
"""
    if not s.endswith("\n"):
        s += "\n"
    s += wall
    print("[50v6] GateWall 已加")
else:
    print("[50v6] GateWall 已存在，跳过")

brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v6] MainActivity.kt 花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
open(path, "w", encoding="utf-8").write(s)
print("[50v6] MainActivity.kt 花括号差值未变")
PYEOF
grep -F -q "AppGate.cachedConfig()" "$MA" || die "6c 收尾：MainActivity 未读缓存判定"
grep -F -q "BackHandler" "$MA" || die "6c 收尾：缺 BackHandler"
grep -F -q "fun GateWall" "$MA" || die "6c 收尾：缺 GateWall"
grep -F -q "30_000L" "$MA" || die "6c 收尾：缺墙上 30 秒重试"
grep -F -q "300_000L" "$MA" || die "6c 收尾：缺前台 5 分钟轻查"
grep -F -q "gateRefreshTick" "$MA" || die "6c 收尾：缺回前台检查"
if grep -F -q '!!' "$MA"; then die "6c 收尾：MainActivity.kt 含裸 !!"; fi
info "[50v6] MainActivity 完成"
info "[50v6] 停用开关阀门完成"
# ============ 7. [50v7] normalizeVersion 每段只取前导数字（修 tag 带上标加号误判） ============
info "== 7. [50v7] normalizeVersion 前导数字 =="
[ -f "$UP" ] || die "[50v7] 缺失前置文件: $UP"
python3 - "$UP" <<'PYEOF2'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
old = "return core.split('.').map { it.toIntOrNull() ?: 0 }"
new = "return core.split('.').map { it.takeWhile { c -> c.isDigit() }.toIntOrNull() ?: 0 } // [50v7]"
if new in s:
    assert s.count(new) == 1, "[50v7] normalizeVersion 新行锚点异常"
    print("[50v7] normalizeVersion 已取前导数字，跳过")
else:
    assert s.count(old) == 1, "[50v7] normalizeVersion 旧行锚点异常（期望 1，实际 %d）" % s.count(old)
    s = s.replace(old, new)
    open(path, "w", encoding="utf-8").write(s)
    print("[50v7] normalizeVersion 已改每段只取前导数字")
PYEOF2
grep -F -q "takeWhile { c -> c.isDigit() }" "$UP" || die "7 收尾：normalizeVersion 未取前导数字"
info "[50v7] normalizeVersion 完成"
# ============ 8. [50v8] 停用开关配置加 Pages 镜像（国内免加速器，排最前） ============
info "== 8. [50v8] Pages 镜像优先 =="
[ -f "$GATE" ] || die "[50v8] 缺失前置文件: $GATE"
python3 - "$GATE" <<'PYEOF3'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
pages_const = '    private const val PAGES_URL = "https://jyw-9zy.pages.dev/version.json" // [50v8] Pages 镜像，国内免加速器'
if pages_const in s:
    assert s.count(pages_const) == 1, "[50v8] PAGES_URL 锚点异常"
    print("[50v8] Pages 镜像已存在，跳过")
else:
    anchor = '    private const val PRIMARY_URL = "https://raw.githubusercontent.com/Xiaomu783/my.apk/main/version.json"'
    assert s.count(anchor) == 1, "[50v8] PRIMARY_URL 锚点异常（期望 1，实际 %d）" % s.count(anchor)
    s = s.replace(anchor, pages_const + "\n" + anchor)
    fetch_anchor = '        fetchFrom(PRIMARY_URL + "?t=" + System.currentTimeMillis())?.let { return it }'
    assert s.count(fetch_anchor) == 1, "[50v8] fetchConfig 锚点异常（期望 1，实际 %d）" % s.count(fetch_anchor)
    s = s.replace(fetch_anchor,
        '        fetchFrom(PAGES_URL + "?t=" + System.currentTimeMillis())?.let { return it } // [50v8] Pages 优先\n' + fetch_anchor)
    open(path, "w", encoding="utf-8").write(s)
    print("[50v8] Pages 镜像已加到最前，原三级保留在后")
PYEOF3
grep -F -q "https://jyw-9zy.pages.dev/version.json" "$GATE" || die "8 收尾：缺 Pages 镜像地址"
grep -F -q "raw.githubusercontent.com/Xiaomu783/my.apk/main/version.json" "$GATE" || die "8 收尾：原主镜像丢了"
info "[50v8] Pages 镜像完成"
# ============ 9. [50v9] 缓存身份校验：asset id+updated_at+size 全一致才直装/续传 ============
# 根因：[50v5] cachedApkIfComplete 只比 asset size——size 取不到（<=0）时任意旧缓存都直装、
# 新旧包同 size 时旧包被误认成本次包；downloadApk 续传也不验身份，旧残包会被 Range 拼上新包尾巴。
# 结果 App 内装到内部号更小的旧包（GitHub 直接下载是新包故能覆盖）。修法：下载开始写 sidecar
# meta（assetId/updatedAt/size），直装与续传前三者全一致才认，不一致删缓存+meta 重下；
# 同 asset 残包保留续传；下载完成校验大小。asset 选择改取 updated_at 最新 APK，不再取第一个。
info "== 9. [50v9] 缓存身份校验 =="
[ -f "$UP" ] || die "[50v9] 缺失前置文件: $UP"
[ -f "$SP" ] || die "[50v9] 缺失前置文件: $SP"
python3 - "$UP" "$SP" <<'PYEOF9'
import sys
up_path, sp_path = sys.argv[1], sys.argv[2]

def rep(s, old, new, label, count=1):
    assert s.count(old) == count, "[50v9] %s 锚点异常（期望 %d，实际 %d）" % (label, count, s.count(old))
    return s.replace(old, new)

s = open(up_path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")
if "[50v9]" in s:
    assert s.count("val apkAssetId: Long") == 1, "[50v9] apkAssetId 锚点异常"
    assert s.count("fun cacheMetaMatches") == 1, "[50v9] cacheMetaMatches 锚点异常"
    print("[50v9] AppUpdater 缓存身份校验已存在，跳过")
else:
    s = rep(s,
        '    private const val APK_FILE_NAME = "harbox_update.apk"',
        '    private const val APK_FILE_NAME = "harbox_update.apk"\n'
        '    private const val APK_META_FILE_NAME = "harbox_update.apk.meta" // [50v9] 缓存身份 sidecar',
        "meta 常量")
    s = rep(s,
        """        /** [50v5] 本次 Release 里 APK 的字节数（asset size）；<=0 表示取不到。 */
        val apkSize: Long,
    )""",
        """        /** [50v5] 本次 Release 里 APK 的字节数（asset size）；<=0 表示取不到。 */
        val apkSize: Long,
        /** [50v9] 本次 Release 里 APK 的 asset id；<=0 表示取不到（缓存身份校验用）。 */
        val apkAssetId: Long,
    )""",
        "ReleaseInfo apkAssetId")
    s = rep(s,
        "            var apkSize = 0L",
        "            var apkSize = 0L\n            var apkAssetId = 0L // [50v9]",
        "checkForUpdate 变量")
    # asset 选择：取 updated_at 最新的 APK，不再取第一个就 break（多 asset 时防选错旧包）
    s = rep(s,
        """                if (name.endsWith(".apk")) {
                    apkUrl = asset.optString("browser_download_url", "")
                    apkUpdatedAtMs = parseIso8601(asset.optString("updated_at", ""))
                    apkSize = asset.optLong("size", 0L)
                    break
                }""",
        """                if (name.endsWith(".apk", ignoreCase = true)) { // [50v9] 取 updated_at 最新 APK
                    val updatedAtMs = parseIso8601(asset.optString("updated_at", ""))
                    if (apkUrl == null || updatedAtMs >= apkUpdatedAtMs) {
                        apkUrl = asset.optString("browser_download_url", "")
                        apkUpdatedAtMs = updatedAtMs
                        apkSize = asset.optLong("size", 0L)
                        apkAssetId = asset.optLong("id", 0L)
                    }
                }""",
        "asset 选择")
    s = rep(s,
        "            val release = ReleaseInfo(tagName, url, apkUpdatedAtMs, apkSize)",
        "            val release = ReleaseInfo(tagName, url, apkUpdatedAtMs, apkSize, apkAssetId) // [50v9]",
        "ReleaseInfo 构造")
    # cachedApkIfComplete 整函数替换：身份三验 + meta  helpers
    start_marker = "    /** [50v5] 缓存文件是不是本次要装的那个包：只认本次 Release 的 asset size。"
    end_marker = "    /** [50v5] 下载结果"
    assert s.count(start_marker) == 1, "[50v9] cachedApkIfComplete 起始锚点异常（期望 1，实际 %d）" % s.count(start_marker)
    assert s.count(end_marker) == 1, "[50v9] cachedApkIfComplete 结束锚点异常（期望 1，实际 %d）" % s.count(end_marker)
    start = s.index(start_marker)
    end = s.index(end_marker, start)
    new_fn = '''    /** [50v9] 缓存身份是否与本次 Release 的 asset 一致：sidecar meta 里的
     * assetId/updatedAt/size 须与本次三者全等；任一取不到（<=0）或 meta 缺失/对不上都判不一致。 */
    private fun cacheMetaMatches(context: Context, release: ReleaseInfo): Boolean {
        if (release.apkAssetId <= 0L || release.apkUpdatedAtMs <= 0L || release.apkSize <= 0L) return false
        return try {
            val meta = File(context.cacheDir, APK_META_FILE_NAME)
            if (!meta.exists()) return false
            val values = meta.readLines().mapNotNull { line ->
                val idx = line.indexOf('=')
                if (idx <= 0) null else line.substring(0, idx) to line.substring(idx + 1)
            }.toMap()
            values["assetId"]?.toLongOrNull() == release.apkAssetId &&
                values["updatedAt"]?.toLongOrNull() == release.apkUpdatedAtMs &&
                values["size"]?.toLongOrNull() == release.apkSize
        } catch (e: Exception) {
            false
        }
    }

    /** [50v9] 下载开始就写 sidecar meta，残包也能认出是哪个 asset 的。 */
    private fun writeCacheMeta(context: Context, release: ReleaseInfo) {
        try {
            File(context.cacheDir, APK_META_FILE_NAME).writeText(
                "assetId=" + release.apkAssetId + "\\n" +
                    "updatedAt=" + release.apkUpdatedAtMs + "\\n" +
                    "size=" + release.apkSize + "\\n"
            )
        } catch (e: Exception) {
            // meta 写失败则下次身份校验不过、删缓存重下，不会误装旧包
        }
    }

    /** [50v9] 缓存与 meta 一起删，防残留 meta 认错包。 */
    private fun deleteCache(context: Context) {
        File(context.cacheDir, APK_FILE_NAME).delete()
        File(context.cacheDir, APK_META_FILE_NAME).delete()
    }

    /** [50v9] 缓存文件是不是本次要装的那个包：asset id+updated_at+size 与 meta 全一致
     * 且大小等于本次 asset size 才直装；身份不一致（旧包/无 meta 的存量缓存）删缓存+meta 返回 null 重下；
     * 同 asset 残包（大小小于本次）保留供续传、返回 null 不直装。绝不能把旧包当新包装。 */
    fun cachedApkIfComplete(context: Context, release: ReleaseInfo): File? {
        val f = File(context.cacheDir, APK_FILE_NAME)
        if (!f.exists()) return null
        if (!cacheMetaMatches(context, release)) {
            deleteCache(context)
            return null
        }
        if (f.length() == release.apkSize) return f
        if (f.length() > release.apkSize) deleteCache(context)
        return null
    }

'''
    s = s[:start] + new_fn + s[end:]
    # downloadApk 改收 ReleaseInfo，续传前验身份
    s = rep(s,
        """    fun downloadApk(
        context: Context,
        url: String,
        onProgress: (downloaded: Long, total: Long) -> Unit = { _, _ -> },
        shouldStop: () -> Boolean = { false },
    ): DownloadResult {
        val outFile = File(context.cacheDir, APK_FILE_NAME)
        var downloaded = 0L
        var total = 0L
        return try {
            val existing = if (outFile.exists()) outFile.length() else 0L""",
        """    fun downloadApk(
        context: Context,
        release: ReleaseInfo,
        onProgress: (downloaded: Long, total: Long) -> Unit = { _, _ -> },
        shouldStop: () -> Boolean = { false },
    ): DownloadResult {
        val url = release.apkUrl // [50v9] 带 asset 身份下载，续传先验 meta
        val outFile = File(context.cacheDir, APK_FILE_NAME)
        var downloaded = 0L
        var total = 0L
        return try {
            var existing = if (outFile.exists()) outFile.length() else 0L
            if (existing > 0L && !cacheMetaMatches(context, release)) {
                // [50v9] 旧包/旧残包不许续传拼新包：删缓存从头下
                deleteCache(context)
                existing = 0L
            }
            if (existing > 0L && release.apkSize > 0L && existing > release.apkSize) {
                deleteCache(context)
                existing = 0L
            }
            if (existing > 0L && release.apkSize > 0L && existing == release.apkSize) {
                return DownloadResult.Done(outFile)
            }
            writeCacheMeta(context, release)""",
        "downloadApk 签名与续传验身份")
    # 下载完成校验大小
    s = rep(s,
        """            } else if (outFile.exists() && outFile.length() > 0) {
                DownloadResult.Done(outFile)
            } else {
                DownloadResult.Failed
            }""",
        """            } else if (outFile.exists() && outFile.length() > 0 &&
                (release.apkSize <= 0L || outFile.length() == release.apkSize)
            ) { // [50v9] 下完大小须与本次 asset 一致
                DownloadResult.Done(outFile)
            } else {
                deleteCache(context)
                DownloadResult.Failed
            }""",
        "下载完成大小校验")
    # 失败删缓存+meta
    s = rep(s,
        """            } else {
                outFile.delete()
                DownloadResult.Failed
            }""",
        """            } else {
                deleteCache(context) // [50v9]
                DownloadResult.Failed
            }""",
        "失败删缓存")
    open(up_path, "w", encoding="utf-8").write(s)
    print("[50v9] AppUpdater 缓存身份校验已加")
brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v9] AppUpdater.kt 花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
print("[50v9] AppUpdater.kt 花括号差值未变")

sp = open(sp_path, encoding="utf-8").read()
sp_brace_before = sp.count("{") - sp.count("}")
if "cachedApkIfComplete(appContext, outcome.release)" in sp:
    assert sp.count("cachedApkIfComplete(appContext, outcome.release)") == 2, "[50v9] SettingsPage checkUpdate 调用锚点异常"
    assert sp.count("cachedApkIfComplete(appContext, release)") == 1, "[50v9] SettingsPage 直装调用锚点异常"
    print("[50v9] SettingsPage 调用已是新签名，跳过")
else:
    sp = rep(sp,
        "cachedApkIfComplete(appContext, outcome.release.apkSize)",
        "cachedApkIfComplete(appContext, outcome.release) // [50v9] 身份三验",
        "checkUpdate 缓存调用", count=2)
    sp = rep(sp,
        "val cached = AppUpdater.cachedApkIfComplete(appContext, release.apkSize)",
        "val cached = AppUpdater.cachedApkIfComplete(appContext, release) // [50v9] 身份三验",
        "直装缓存调用")
    sp = rep(sp,
        """                AppUpdater.downloadApk(
                    appContext,
                    release.apkUrl,""",
        """                AppUpdater.downloadApk(
                    appContext,
                    release, // [50v9] 带 asset 身份""",
        "downloadApk 调用")
    open(sp_path, "w", encoding="utf-8").write(sp)
    print("[50v9] SettingsPage 调用已改新签名")
sp_brace_after = sp.count("{") - sp.count("}")
assert sp_brace_after == sp_brace_before, "[50v9] SettingsPage.kt 花括号差值变了：改前 %d，改后 %d" % (sp_brace_before, sp_brace_after)
print("[50v9] SettingsPage.kt 花括号差值未变")
PYEOF9
grep -F -q "val apkAssetId: Long" "$UP" || die "9 收尾：ReleaseInfo 缺 apkAssetId"
grep -F -q "APK_META_FILE_NAME" "$UP" || die "9 收尾：缺 meta sidecar"
grep -F -q "fun cacheMetaMatches" "$UP" || die "9 收尾：缺 cacheMetaMatches"
grep -F -q "cachedApkIfComplete(context: Context, release: ReleaseInfo)" "$UP" || die "9 收尾：cachedApkIfComplete 未改身份签名"
grep -F -q "cachedApkIfComplete(appContext, outcome.release)" "$SP" || die "9 收尾：SettingsPage 未改缓存调用"
if grep -F -q "cachedApkIfComplete(appContext, release.apkSize)" "$SP"; then die "9 收尾：SettingsPage 仍有只比 size 的旧调用"; fi
if grep -F -q '!!' "$UP"; then die "9 收尾：AppUpdater 含裸 !!"; fi
info "[50v9] 缓存身份校验完成"
# ============ 10. [50v10] 修 v9 行尾注释吞 != null（构建红） ============
# 根因：[50v5] 生成行是 _apkCached.value = cachedApkIfComplete(..., outcome.release.apkSize) != null，
# [50v9] 只替换了 apkSize) 之前的子串并在替换文本末尾加了 // 注释，原行尾的 != null 落进注释，
# 变成 File? 直接赋给 Boolean，CI 报 SettingsPage.kt:187,194 Assignment type mismatch。
# 修法：把 != null 移到注释前，[50v9] 标记保留（v9 守卫靠 cachedApkIfComplete(appContext, outcome.release) 计数）。
info "== 10. [50v10] 修 != null 被注释吞 =="
[ -f "$SP" ] || die "[50v10] 缺失前置文件: $SP"
python3 - "$SP" <<'PYEOF10'
import sys
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
broken = "_apkCached.value = AppUpdater.cachedApkIfComplete(appContext, outcome.release) // [50v9] 身份三验 != null"
fixed = "_apkCached.value = AppUpdater.cachedApkIfComplete(appContext, outcome.release) != null // [50v9][50v10] 身份三验"
brace_before = s.count("{") - s.count("}")
if fixed in s:
    assert s.count(fixed) == 2, "[50v10] SettingsPage 修复行锚点异常（期望 2，实际 %d）" % s.count(fixed)
    assert broken not in s, "[50v10] SettingsPage 仍有被注释吞 != null 的坏行"
    print("[50v10] SettingsPage 两处赋值已修复，跳过")
else:
    assert s.count(broken) == 2, "[50v10] SettingsPage 坏行锚点异常（期望 2，实际 %d）" % s.count(broken)
    s = s.replace(broken, fixed)
    assert s.count(fixed) == 2, "[50v10] SettingsPage 修复后计数异常（期望 2，实际 %d）" % s.count(fixed)
    open(path, "w", encoding="utf-8").write(s)
    print("[50v10] SettingsPage 两处 != null 已移回注释前")
brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v10] SettingsPage.kt 花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
print("[50v10] SettingsPage.kt 花括号差值未变")
PYEOF10
assert_count "$SP" "_apkCached.value = AppUpdater.cachedApkIfComplete(appContext, outcome.release) != null // [50v9][50v10]" 2 "10 收尾两处赋值"
if grep -F -q "身份三验 != null" "$SP"; then die "10 收尾：SettingsPage 仍有 != null 被注释吞的坏行"; fi
info "[50v10] != null 修复完成"
# ============ 11. [50v11] 包内 versionCode 预检：堵旧缓存/拼接包直装 ============
# 实证：已装 g1.0.5+，App 内下载同版本报“已安装更高版本”，GitHub 手动下同一 Release
# 单 asset 包能覆盖——App 内装到的不是那个包（旧缓存、续传拼接包，或 pendingRelease
# 停在旧 Release 时缓存身份与旧 pending 对上）。v9 只验 meta 身份+大小，不验包内容。
# 修法：缓存直装、existing==size 直返、下载完成、调安装器前四处用
# getPackageArchiveInfo 读待装包 packageName/versionCode 与已装比对；低于已装删缓存
# 不装（AlreadyNewer，UI 回已是最新），等于已装允许重装；checkUpdate 失败清
# pendingRelease 防 stale；asset 选择改文件名含 tag/版本号、harbox_ 前缀优先。
# meta 的 \n 已核：脚本内 "\\n" 经 Python 生成 Kotlin "\n" 转义，落盘是真换行，无误。
info "== 11. [50v11] 包内 versionCode 预检 =="
[ -f "$UP" ] || die "[50v11] 缺失前置文件: $UP"
[ -f "$SP" ] || die "[50v11] 缺失前置文件: $SP"
python3 - "$UP" "$SP" <<'PYEOF11'
import sys
up_path, sp_path = sys.argv[1], sys.argv[2]

def rep(s, old, new, label, count=1):
    assert s.count(old) == count, "[50v11] %s 锚点异常（期望 %d，实际 %d）" % (label, count, s.count(old))
    return s.replace(old, new)

s = open(up_path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")
if "[50v11]" in s:
    assert s.count("object AlreadyNewer : InstallOutcome()") == 1, "[50v11] InstallOutcome.AlreadyNewer 锚点异常"
    assert s.count("object AlreadyNewer : DownloadResult()") == 1, "[50v11] DownloadResult.AlreadyNewer 锚点异常"
    assert s.count("fun archiveVersionCode") == 1, "[50v11] archiveVersionCode 锚点异常"
    assert s.count("var apkScore") == 1, "[50v11] apkScore 锚点异常"
    print("[50v11] AppUpdater 预检已存在，跳过")
else:
    s = rep(s,
        """    sealed class InstallOutcome {
        object Launched : InstallOutcome()
        object NeedInstallPermission : InstallOutcome()
        object Failed : InstallOutcome()
    }""",
        """    sealed class InstallOutcome {
        object Launched : InstallOutcome()
        object NeedInstallPermission : InstallOutcome()
        /** [50v11] 待装包 versionCode 低于已装：不调安装器，缓存已删。 */
        object AlreadyNewer : InstallOutcome()
        object Failed : InstallOutcome()
    }""",
        "InstallOutcome.AlreadyNewer")
    s = rep(s,
        "            var apkAssetId = 0L // [50v9]",
        "            var apkAssetId = 0L // [50v9]\n            var apkScore = -1 // [50v11] asset 文件名评分",
        "apkScore 变量")
    s = rep(s,
        """                if (name.endsWith(".apk", ignoreCase = true)) { // [50v9] 取 updated_at 最新 APK
                    val updatedAtMs = parseIso8601(asset.optString("updated_at", ""))
                    if (apkUrl == null || updatedAtMs >= apkUpdatedAtMs) {
                        apkUrl = asset.optString("browser_download_url", "")
                        apkUpdatedAtMs = updatedAtMs
                        apkSize = asset.optLong("size", 0L)
                        apkAssetId = asset.optLong("id", 0L)
                    }
                }""",
        """                if (name.endsWith(".apk", ignoreCase = true)) { // [50v9][50v11] 文件名含 tag/版本号、harbox_ 前缀优先，再比 updated_at
                    val updatedAtMs = parseIso8601(asset.optString("updated_at", ""))
                    val tagCore = tagName.trim().trimStart('v', 'V', 'g', 'G').trimEnd('+', '⁺')
                    var score = 0
                    if (name.contains(tagName, ignoreCase = true)) {
                        score += 8
                    } else if (tagCore.isNotEmpty() && name.contains(tagCore, ignoreCase = true)) {
                        score += 4
                    }
                    if (name.startsWith("harbox_", ignoreCase = true)) {
                        score += 2
                    } else if (name.contains("harbox", ignoreCase = true)) {
                        score += 1
                    }
                    if (apkUrl == null || score > apkScore ||
                        (score == apkScore && updatedAtMs >= apkUpdatedAtMs)
                    ) {
                        apkUrl = asset.optString("browser_download_url", "")
                        apkUpdatedAtMs = updatedAtMs
                        apkSize = asset.optLong("size", 0L)
                        apkAssetId = asset.optLong("id", 0L)
                        apkScore = score
                    }
                }""",
        "asset 评分选择")
    s = rep(s,
        "        if (f.length() == release.apkSize) return f",
        """        if (f.length() == release.apkSize) { // [50v11] meta 对上也要验包内 versionCode，防旧包/拼接包直装
            if (archiveVersionCode(context, f) >= installedVersionCode(context)) return f
            deleteCache(context)
            return null
        }""",
        "缓存直装验包")
    s = rep(s,
        """    sealed class DownloadResult {
        data class Done(val file: File) : DownloadResult()
        data class Paused(val downloaded: Long, val total: Long) : DownloadResult()
        object Failed : DownloadResult()
    }""",
        """    sealed class DownloadResult {
        data class Done(val file: File) : DownloadResult()
        data class Paused(val downloaded: Long, val total: Long) : DownloadResult()
        /** [50v11] 下到的包 versionCode 低于已装（pendingRelease 已旧）：缓存已删，不装。 */
        object AlreadyNewer : DownloadResult()
        object Failed : DownloadResult()
    }""",
        "DownloadResult.AlreadyNewer")
    s = rep(s,
        """            if (existing > 0L && release.apkSize > 0L && existing == release.apkSize) {
                return DownloadResult.Done(outFile)
            }""",
        """            if (existing > 0L && release.apkSize > 0L && existing == release.apkSize) {
                if (archiveVersionCode(context, outFile) >= installedVersionCode(context)) { // [50v11] 直返前验包
                    return DownloadResult.Done(outFile)
                }
                deleteCache(context)
                existing = 0L
            }""",
        "existing 直返验包")
    s = rep(s,
        """            ) { // [50v9] 下完大小须与本次 asset 一致
                DownloadResult.Done(outFile)""",
        """            ) { // [50v9] 下完大小须与本次 asset 一致
                if (archiveVersionCode(context, outFile) < installedVersionCode(context)) { // [50v11] 下完验包，旧包不装
                    deleteCache(context)
                    DownloadResult.AlreadyNewer
                } else {
                    DownloadResult.Done(outFile)
                }""",
        "下载完成验包")
    s = rep(s,
        """    fun installApk(context: Context, apkFile: File): InstallOutcome {
        return try {""",
        """    /** [50v11] 已装包 versionCode（longVersionCode 兼容 minSdk 24）。 */
    private fun installedVersionCode(context: Context): Long {
        return try {
            val info = context.packageManager.getPackageInfo(context.packageName, 0)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.longVersionCode
            } else {
                info.versionCode.toLong()
            }
        } catch (e: Exception) {
            0L
        }
    }

    /** [50v11] 待装包 versionCode；读不出或包名不对返回 -1。 */
    private fun archiveVersionCode(context: Context, apkFile: File): Long {
        return try {
            val info = context.packageManager.getPackageArchiveInfo(apkFile.absolutePath, 0)
                ?: return -1L
            if (info.packageName != context.packageName) return -1L
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.longVersionCode
            } else {
                info.versionCode.toLong()
            }
        } catch (e: Exception) {
            -1L
        }
    }

    fun installApk(context: Context, apkFile: File): InstallOutcome {
        return try {
            val archiveCode = archiveVersionCode(context, apkFile) // [50v11] 调安装器前预检，防系统报已装更高
            if (archiveCode < 0L) return InstallOutcome.Failed
            if (archiveCode < installedVersionCode(context)) {
                deleteCache(context)
                apkFile.delete()
                return InstallOutcome.AlreadyNewer
            }""",
        "installApk 预检")
    open(up_path, "w", encoding="utf-8").write(s)
    print("[50v11] AppUpdater 预检已加")
brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v11] AppUpdater.kt 花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
print("[50v11] AppUpdater.kt 花括号差值未变")

sp = open(sp_path, encoding="utf-8").read()
sp_brace_before = sp.count("{") - sp.count("}")
if "[50v11]" in sp:
    assert sp.count("InstallOutcome.AlreadyNewer") == 1, "[50v11] SettingsPage InstallOutcome.AlreadyNewer 锚点异常"
    assert sp.count("DownloadResult.AlreadyNewer") == 1, "[50v11] SettingsPage DownloadResult.AlreadyNewer 锚点异常"
    print("[50v11] SettingsPage 已接 AlreadyNewer，跳过")
else:
    sp = rep(sp,
        """                AppUpdater.CheckOutcome.Failed -> {
                    _updateState.value = UpdateUiState.CheckFailed
                }""",
        """                AppUpdater.CheckOutcome.Failed -> {
                    pendingRelease = null // [50v11] 查失败清旧 pending，防拿旧 Release 缓存装旧包
                    _apkCached.value = false
                    _updateState.value = UpdateUiState.CheckFailed
                }""",
        "checkUpdate 失败清 pending")
    sp = rep(sp,
        """                AppUpdater.DownloadResult.Failed -> {
                    _updateState.value = UpdateUiState.DownloadFailed
                }""",
        """                AppUpdater.DownloadResult.AlreadyNewer -> { // [50v11] 已装更新，不装旧包
                    _apkCached.value = false
                    _updateState.value = UpdateUiState.UpToDate(release)
                }
                AppUpdater.DownloadResult.Failed -> {
                    _updateState.value = UpdateUiState.DownloadFailed
                }""",
        "downloadAndInstall AlreadyNewer 分支")
    sp = rep(sp,
        """                AppUpdater.InstallOutcome.NeedInstallPermission -> {
                    _updateState.value = UpdateUiState.NeedInstallPermission
                }
                AppUpdater.InstallOutcome.Failed -> {
                    _updateState.value = UpdateUiState.InstallFailed
                }""",
        """                AppUpdater.InstallOutcome.NeedInstallPermission -> {
                    _updateState.value = UpdateUiState.NeedInstallPermission
                }
                AppUpdater.InstallOutcome.AlreadyNewer -> { // [50v11] 已装更新，显示已是最新
                    _apkCached.value = false
                    _updateState.value = UpdateUiState.UpToDate(release)
                }
                AppUpdater.InstallOutcome.Failed -> {
                    _updateState.value = UpdateUiState.InstallFailed
                }""",
        "installFile AlreadyNewer 分支")
    open(sp_path, "w", encoding="utf-8").write(sp)
    print("[50v11] SettingsPage 已接 AlreadyNewer")
sp_brace_after = sp.count("{") - sp.count("}")
assert sp_brace_after == sp_brace_before, "[50v11] SettingsPage.kt 花括号差值变了：改前 %d，改后 %d" % (sp_brace_before, sp_brace_after)
print("[50v11] SettingsPage.kt 花括号差值未变")
PYEOF11
grep -F -q "object AlreadyNewer : InstallOutcome()" "$UP" || die "11 收尾：缺 InstallOutcome.AlreadyNewer"
grep -F -q "object AlreadyNewer : DownloadResult()" "$UP" || die "11 收尾：缺 DownloadResult.AlreadyNewer"
grep -F -q "fun archiveVersionCode" "$UP" || die "11 收尾：缺 archiveVersionCode"
grep -F -q "getPackageArchiveInfo" "$UP" || die "11 收尾：缺 getPackageArchiveInfo"
grep -F -q "var apkScore" "$UP" || die "11 收尾：缺 asset 评分"
grep -F -q "InstallOutcome.AlreadyNewer" "$SP" || die "11 收尾：SettingsPage 未接 InstallOutcome.AlreadyNewer"
grep -F -q "DownloadResult.AlreadyNewer" "$SP" || die "11 收尾：SettingsPage 未接 DownloadResult.AlreadyNewer"
if grep -F -q '!!' "$UP"; then die "11 收尾：AppUpdater 含裸 !!"; fi
info "[50v11] 包内 versionCode 预检完成"

# ============ 12. [50v12] 等号也拦：统一校验严格大于才装 ============
# 实证：已装 g1.0.6（带 50v11）App 内更新仍调安装器报“已安装更高版本”。核远端现行
# 脚本与仿真产物：v11 四处校验都在、唯一安装路径 installApk 也验，穿过点是等号——
# 已装包与最新 Release 是同一构建，包内 versionCode 与已装相等，v11“等于允许重装”
# 四处全放行，OPPO 安装器拒等号重装并报已装更高。另 installedVersionCode 异常回 0
# 是 fail-open（读不到已装号时任何包都判可装）。
# 修法：统一 helper archiveIsNewer，包内 versionCode 严格大于已装才可装；相等/低于/
# 读不出（-1）一律删缓存+meta、不调安装器、回 AlreadyNewer 显示已是最新（读不出回
# Failed 同样删缓存不调）；installedVersionCode 异常回 Long.MAX_VALUE fail-closed。
info "== 12. [50v12] 等号也拦统一校验 =="
[ -f "$UP" ] || die "[50v12] 缺失前置文件: $UP"
python3 - "$UP" <<'PYEOF12'
import sys
up_path = sys.argv[1]

def rep(s, old, new, label, count=1):
    assert s.count(old) == count, "[50v12] %s 锚点异常（期望 %d，实际 %d）" % (label, count, s.count(old))
    return s.replace(old, new)

s = open(up_path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")
if "[50v12]" in s:
    assert s.count("fun archiveIsNewer") == 1, "[50v12] archiveIsNewer 锚点异常"
    assert s.count("archiveCode <= installedVersionCode(context)") == 1, "[50v12] installApk 等号拦截锚点异常"
    assert s.count("Long.MAX_VALUE") == 1, "[50v12] fail-closed 锚点异常"
    print("[50v12] 统一校验已存在，跳过")
else:
    s = rep(s,
        "if (archiveVersionCode(context, f) >= installedVersionCode(context)) return f",
        "if (archiveIsNewer(context, f)) return f // [50v12] 等号不直装",
        "缓存直装统一校验")
    s = rep(s,
        "if (archiveVersionCode(context, outFile) >= installedVersionCode(context)) { // [50v11] 直返前验包",
        "if (archiveIsNewer(context, outFile)) { // [50v11][50v12] 直返前统一校验，等号不直返",
        "existing 直返统一校验")
    s = rep(s,
        "if (archiveVersionCode(context, outFile) < installedVersionCode(context)) { // [50v11] 下完验包，旧包不装",
        "if (!archiveIsNewer(context, outFile)) { // [50v11][50v12] 下完统一校验，等号/旧包/读不出不装",
        "下载完成统一校验")
    s = rep(s,
        """            val info = context.packageManager.getPackageInfo(context.packageName, 0)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.longVersionCode
            } else {
                info.versionCode.toLong()
            }
        } catch (e: Exception) {
            0L
        }""",
        """            val info = context.packageManager.getPackageInfo(context.packageName, 0)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.longVersionCode
            } else {
                info.versionCode.toLong()
            }
        } catch (e: Exception) {
            Long.MAX_VALUE // [50v12] 读不到已装号 fail-closed，任何包都不判可装
        }""",
        "installedVersionCode fail-closed")
    s = rep(s,
        "    fun installApk(context: Context, apkFile: File): InstallOutcome {",
        """    /** [50v12] 统一校验：包内 versionCode 严格大于已装才可装；相等/低于/读不出都不调安装器。 */
    private fun archiveIsNewer(context: Context, apkFile: File): Boolean {
        val archiveCode = archiveVersionCode(context, apkFile)
        return archiveCode > 0L && archiveCode > installedVersionCode(context)
    }

    fun installApk(context: Context, apkFile: File): InstallOutcome {""",
        "archiveIsNewer helper")
    s = rep(s,
        """            if (archiveCode < 0L) return InstallOutcome.Failed
            if (archiveCode < installedVersionCode(context)) {""",
        """            if (archiveCode < 0L) { // [50v12] 读不出包信息删缓存不调安装器
                deleteCache(context)
                apkFile.delete()
                return InstallOutcome.Failed
            }
            if (archiveCode <= installedVersionCode(context)) { // [50v12] 等号也拦，防安装器报已装更高""",
        "installApk 等号拦截")
    open(up_path, "w", encoding="utf-8").write(s)
    print("[50v12] 统一校验已加")
brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v12] AppUpdater.kt 花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
print("[50v12] AppUpdater.kt 花括号差值未变")
PYEOF12
grep -F -q "fun archiveIsNewer" "$UP" || die "12 收尾：缺 archiveIsNewer"
grep -F -q "archiveCode <= installedVersionCode(context)" "$UP" || die "12 收尾：缺等号拦截"
grep -F -q "Long.MAX_VALUE" "$UP" || die "12 收尾：缺 fail-closed"
if grep -F -q ">= installedVersionCode" "$UP"; then die "12 收尾：仍有等号放行"; fi
if grep -F -q '!!' "$UP"; then die "12 收尾：AppUpdater 含裸 !!"; fi
info "[50v12] 等号也拦统一校验完成"

# ============ 13. [50v13] 已是最新不再给重新安装，断下载循环 ============
# 实证：已是最新仍显示“重新安装”，点下载 g1.0.6+ 下完被 v12 等号拦截不调安装器，
# 回 UpToDate 后按钮还在，用户反复下载。根因是 UpToDate 态保留了可下载入口，
# 且同版本 asset updated_at 晚于安装时间时每次打开都会再判 Available 重下验证。
# 修法：UpToDate 按钮改“已是最新版本”且禁用，下载入口守卫非 Available 不下；
# 等号/旧包拦截后清 pending 并持久化已验证 asset 身份，同一 asset 再查直接已是最新。
info "== 13. [50v13] 已是最新断下载循环 =="
[ -f "$UP" ] || die "[50v13] 缺失前置文件: $UP"
[ -f "$SP" ] || die "[50v13] 缺失前置文件: $SP"
python3 - "$UP" "$SP" <<'PYEOF13'
import sys
up_path, sp_path = sys.argv[1], sys.argv[2]

def rep(s, old, new, label):
    assert s.count(old) == 1, "[50v13] %s 锚点异常（期望 1，实际 %d）" % (label, s.count(old))
    return s.replace(old, new)

s = open(up_path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")
if "[50v13]" in s:
    assert s.count("fun markVerifiedNotNewer") == 1, "[50v13] markVerifiedNotNewer 锚点异常"
    assert s.count("verifiedNotNewer(context, release)") == 1, "[50v13] 已验证 asset 检查锚点异常"
    print("[50v13] AppUpdater 已验证 asset 拦截已存在，跳过")
else:
    s = rep(s,
        """            val release = ReleaseInfo(tagName, url, apkUpdatedAtMs, apkSize, apkAssetId) // [50v9]
            val installedName = DefaultConfig.appVersionName(context) ?: \"\"""",
        """            val release = ReleaseInfo(tagName, url, apkUpdatedAtMs, apkSize, apkAssetId) // [50v9]
            if (verifiedNotNewer(context, release)) return CheckOutcome.UpToDate(release) // [50v13] 同一 asset 已下载验证过不比已装新，不再重复下载
            val installedName = DefaultConfig.appVersionName(context) ?: \"\"""",
        "checkForUpdate 已验证 asset 拦截")
    s = rep(s,
        "    /** [50v9] 缓存文件是不是本次要装的那个包",
        """    /** [50v13] 已下载验证过不比已装新的 asset 身份（assetId+updatedAt+size 全等才算同一包）。 */
    private fun verifiedNotNewer(context: Context, release: ReleaseInfo): Boolean {
        if (release.apkAssetId <= 0L || release.apkUpdatedAtMs <= 0L || release.apkSize <= 0L) return false
        val prefs = context.getSharedPreferences("harbox_update", Context.MODE_PRIVATE)
        return prefs.getLong("verified_asset_id", 0L) == release.apkAssetId &&
            prefs.getLong("verified_updated_at", 0L) == release.apkUpdatedAtMs &&
            prefs.getLong("verified_size", 0L) == release.apkSize
    }

    /** [50v13] 记下已验证不比已装新的 asset，同一包不再重复下载验证；新 asset 身份不同不受影响。 */
    fun markVerifiedNotNewer(context: Context, release: ReleaseInfo) {
        if (release.apkAssetId <= 0L || release.apkUpdatedAtMs <= 0L || release.apkSize <= 0L) return
        context.getSharedPreferences("harbox_update", Context.MODE_PRIVATE).edit()
            .putLong("verified_asset_id", release.apkAssetId)
            .putLong("verified_updated_at", release.apkUpdatedAtMs)
            .putLong("verified_size", release.apkSize)
            .apply()
    }

    /** [50v13] 包能读出且 versionCode 不大于已装（等号/旧包）；读不出不算已验证。 */
    private fun archiveValidNotNewer(context: Context, apkFile: File): Boolean {
        val code = archiveVersionCode(context, apkFile)
        return code > 0L && code <= installedVersionCode(context)
    }

    /** [50v9] 缓存文件是不是本次要装的那个包""",
        "已验证 asset helper")
    s = rep(s,
        """            if (archiveIsNewer(context, f)) return f // [50v12] 等号不直装
            deleteCache(context)
            return null""",
        """            if (archiveIsNewer(context, f)) return f // [50v12] 等号不直装
            if (archiveValidNotNewer(context, f)) markVerifiedNotNewer(context, release) // [50v13] 缓存已验等号/旧包，记身份防重下
            deleteCache(context)
            return null""",
        "缓存等号记已验证")
    s = rep(s,
        """            if (existing > 0L && release.apkSize > 0L && existing == release.apkSize) {
                if (archiveIsNewer(context, outFile)) { // [50v11][50v12] 直返前统一校验，等号不直返
                    return DownloadResult.Done(outFile)
                }
                deleteCache(context)
                existing = 0L
            }""",
        """            if (existing > 0L && release.apkSize > 0L && existing == release.apkSize) {
                if (archiveIsNewer(context, outFile)) { // [50v11][50v12] 直返前统一校验，等号不直返
                    return DownloadResult.Done(outFile)
                }
                if (archiveValidNotNewer(context, outFile)) { // [50v13] 已下满且等号/旧包，不删了重下
                    markVerifiedNotNewer(context, release)
                    deleteCache(context)
                    return DownloadResult.AlreadyNewer
                }
                deleteCache(context)
                existing = 0L
            }""",
        "已下满等号不重下")
    s = rep(s,
        """                if (!archiveIsNewer(context, outFile)) { // [50v11][50v12] 下完统一校验，等号/旧包/读不出不装
                    deleteCache(context)
                    DownloadResult.AlreadyNewer
                } else {
                    DownloadResult.Done(outFile)
                }""",
        """                if (archiveIsNewer(context, outFile)) { // [50v11][50v12] 下完统一校验，严格大于才装
                    DownloadResult.Done(outFile)
                } else if (archiveValidNotNewer(context, outFile)) { // [50v13] 等号/旧包记已验证，回已是最新不再循环下载
                    markVerifiedNotNewer(context, release)
                    deleteCache(context)
                    DownloadResult.AlreadyNewer
                } else {
                    deleteCache(context)
                    DownloadResult.Failed
                }""",
        "下完等号记已验证")
    open(up_path, "w", encoding="utf-8").write(s)
    print("[50v13] AppUpdater 已验证 asset 拦截已加")
brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v13] AppUpdater.kt 花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
print("[50v13] AppUpdater.kt 花括号差值未变")

sp = open(sp_path, encoding="utf-8").read()
sp_brace_before = sp.count("{") - sp.count("}")
if "[50v13]" in sp:
    assert sp.count("updateState !is UpdateUiState.UpToDate") == 1, "[50v13] UpToDate 禁用锚点异常"
    assert "update_reinstall" not in sp, "[50v13] SettingsPage 仍有重新安装入口"
    print("[50v13] SettingsPage 已是最新断循环已存在，跳过")
else:
    sp = rep(sp,
        """        if (cur is UpdateUiState.Checking) return
        if (cur is UpdateUiState.Downloading) return""",
        """        if (cur is UpdateUiState.Checking) return
        if (cur is UpdateUiState.Downloading) return
        if (!pendingWasAvailable) return // [50v13] 已是最新不下载，防等号拦截后循环重下""",
        "downloadAndInstall 非 Available 守卫")
    sp = rep(sp,
        """                AppUpdater.DownloadResult.AlreadyNewer -> { // [50v11] 已装更新，不装旧包
                    _apkCached.value = false
                    _updateState.value = UpdateUiState.UpToDate(release)
                }""",
        """                AppUpdater.DownloadResult.AlreadyNewer -> { // [50v11][50v13] 已装不旧于待装包，清状态回已是最新
                    AppUpdater.markVerifiedNotNewer(appContext, release)
                    pendingRelease = null
                    pendingWasAvailable = false
                    pendingWasNewVersion = false
                    _apkCached.value = false
                    _updateState.value = UpdateUiState.UpToDate(release)
                }""",
        "Download AlreadyNewer 清状态")
    sp = rep(sp,
        """                AppUpdater.InstallOutcome.AlreadyNewer -> { // [50v11] 已装更新，显示已是最新
                    _apkCached.value = false
                    _updateState.value = UpdateUiState.UpToDate(release)
                }""",
        """                AppUpdater.InstallOutcome.AlreadyNewer -> { // [50v11][50v13] 已装不旧于待装包，清状态回已是最新
                    AppUpdater.markVerifiedNotNewer(appContext, release)
                    pendingRelease = null
                    pendingWasAvailable = false
                    pendingWasNewVersion = false
                    _apkCached.value = false
                    _updateState.value = UpdateUiState.UpToDate(release)
                }""",
        "Install AlreadyNewer 清状态")
    sp = rep(sp,
        "                is UpdateUiState.UpToDate -> if (apkCached) stringResource(R.string.update_install) else stringResource(R.string.update_reinstall)",
        "                is UpdateUiState.UpToDate -> stringResource(R.string.update_up_to_date) // [50v13] 已是最新不再给重新安装",
        "UpToDate 按钮文案")
    sp = rep(sp,
        "            val buttonEnabled = updateState !is UpdateUiState.Checking",
        "            val buttonEnabled = updateState !is UpdateUiState.Checking && updateState !is UpdateUiState.UpToDate // [50v13] 已是最新按钮禁用",
        "UpToDate 按钮禁用")
    sp = rep(sp,
        "                    is UpdateUiState.UpToDate -> if (apkCached) onDownloadAndInstall() else showDownloadConfirm = true",
        "                    is UpdateUiState.UpToDate -> onCheckUpdate() // [50v13] 按钮已禁用，不再弹下载确认",
        "UpToDate 点击断下载")
    sp = rep(sp,
        """                    is UpdateUiState.Available -> updateState.release.tagName
                    is UpdateUiState.UpToDate -> updateState.release.tagName""",
        "                    is UpdateUiState.Available -> updateState.release.tagName // [50v13] 确认弹窗只给真有新版",
        "确认弹窗只给 Available")
    open(sp_path, "w", encoding="utf-8").write(sp)
    print("[50v13] SettingsPage 已是最新断循环已加")
sp_brace_after = sp.count("{") - sp.count("}")
assert sp_brace_after == sp_brace_before, "[50v13] SettingsPage.kt 花括号差值变了：改前 %d，改后 %d" % (sp_brace_before, sp_brace_after)
print("[50v13] SettingsPage.kt 花括号差值未变")
PYEOF13
grep -F -q "fun markVerifiedNotNewer" "$UP" || die "13 收尾：缺 markVerifiedNotNewer"
grep -F -q "verifiedNotNewer(context, release)" "$UP" || die "13 收尾：缺已验证 asset 检查"
grep -F -q "updateState !is UpdateUiState.UpToDate" "$SP" || die "13 收尾：UpToDate 按钮未禁用"
grep -F -q "if (!pendingWasAvailable) return" "$SP" || die "13 收尾：下载入口缺守卫"
if grep -F -q "update_reinstall" "$SP"; then die "13 收尾：SettingsPage 仍有重新安装入口"; fi
if grep -F -q "is UpdateUiState.UpToDate -> if (apkCached) onDownloadAndInstall" "$SP"; then die "13 收尾：UpToDate 仍可下载"; fi
if grep -F -q '!!' "$UP"; then die "13 收尾：AppUpdater 含裸 !!"; fi
if grep -F -q '!!' "$SP"; then die "13 收尾：SettingsPage 含裸 !!"; fi
info "[50v13] 已是最新断下载循环完成"
# ============ 14. [50v14] 下载前重查 + assetId 文件名 + digest 校验 + ClipData ============
# 实证：1.0.9 外部下载可覆盖 1.0.8，OPPO App 内下载调安装器报已装更高；两包
# versionCode 实测递增（29943798 -> 29943820），包本身没问题，问题在 App 内链路：
# pendingRelease 打开弹窗时钉死可能过期、固定文件名 harbox_update.apk 并发覆盖窗口、
# 无 digest 身份校验、安装 intent 缺 ClipData URI 授权（部分 OEM 读包异常）。
# 修法：下载前重新 checkForUpdate 刷新 pendingRelease；下载文件名带 assetId；
# asset digest SHA256 下完/直装前校验对上才装；安装 intent 补 ClipData 授权。
info "== 14. [50v14] 下载链路四修 =="
[ -f "$UP" ] || die "[50v14] 缺失前置文件: $UP"
[ -f "$SP" ] || die "[50v14] 缺失前置文件: $SP"
python3 - "$UP" "$SP" <<'PYEOF14'
import sys
up_path, sp_path = sys.argv[1], sys.argv[2]

def rep(s, old, new, label):
    assert s.count(old) == 1, "[50v14] %s 锚点异常（期望 1，实际 %d）" % (label, s.count(old))
    return s.replace(old, new)

s = open(up_path, encoding="utf-8").read()
brace_before = s.count("{") - s.count("}")
if "[50v14]" in s:
    assert s.count("fun digestMatches") == 1, "[50v14] digestMatches 锚点异常"
    assert s.count("apkDigest") >= 4, "[50v14] apkDigest 锚点异常"
    assert s.count("ClipData.newUri") == 1, "[50v14] ClipData 锚点异常"
    print("[50v14] AppUpdater 四修已存在，跳过")
else:
    s = rep(s,
        "import android.content.Context\n",
        "import android.content.ClipData // [50v14] 安装 intent URI 授权\nimport android.content.Context\n",
        "ClipData import")
    s = rep(s,
        "import java.net.URL\n",
        "import java.net.URL\nimport java.security.MessageDigest // [50v14] asset digest 校验\n",
        "MessageDigest import")
    s = rep(s,
        """        /** [50v9] 本次 Release 里 APK 的 asset id；<=0 表示取不到（缓存身份校验用）。 */
        val apkAssetId: Long,
    )""",
        """        /** [50v9] 本次 Release 里 APK 的 asset id；<=0 表示取不到（缓存身份校验用）。 */
        val apkAssetId: Long,
        /** [50v14] asset 的 SHA256 digest（去 sha256: 前缀）；空表示 API 没给。 */
        val apkDigest: String,
    )""",
        "ReleaseInfo digest 字段")
    s = rep(s,
        "            var apkAssetId = 0L // [50v9]\n",
        "            var apkAssetId = 0L // [50v9]\n            var apkDigest = \"\" // [50v14]\n",
        "apkDigest 变量")
    s = rep(s,
        "                        apkAssetId = asset.optLong(\"id\", 0L)\n",
        "                        apkAssetId = asset.optLong(\"id\", 0L)\n                        apkDigest = asset.optString(\"digest\", \"\").substringAfter(\"sha256:\", \"\").lowercase(Locale.ROOT) // [50v14]\n",
        "apkDigest 取值")
    s = rep(s,
        "            val release = ReleaseInfo(tagName, url, apkUpdatedAtMs, apkSize, apkAssetId) // [50v9]\n",
        "            val release = ReleaseInfo(tagName, url, apkUpdatedAtMs, apkSize, apkAssetId, apkDigest) // [50v9][50v14]\n",
        "ReleaseInfo 构造带 digest")
    s = rep(s,
        "            val meta = File(context.cacheDir, APK_META_FILE_NAME)\n",
        "            val meta = metaFile(context, release) // [50v14] meta 跟 assetId 文件名走\n",
        "cacheMetaMatches meta 路径")
    s = rep(s,
        "            File(context.cacheDir, APK_META_FILE_NAME).writeText(\n",
        "            metaFile(context, release).writeText( // [50v14]\n",
        "writeCacheMeta meta 路径")
    s = rep(s,
        """    /** [50v9] 缓存与 meta 一起删，防残留 meta 认错包。 */
    private fun deleteCache(context: Context) {
        File(context.cacheDir, APK_FILE_NAME).delete()
        File(context.cacheDir, APK_META_FILE_NAME).delete()
    }""",
        """    /** [50v14] 下载文件名带 assetId，防固定文件名并发覆盖/旧包混淆；assetId 取不到回落旧名。 */
    private fun apkFile(context: Context, release: ReleaseInfo): File {
        return File(
            context.cacheDir,
            if (release.apkAssetId > 0L) "harbox_update_" + release.apkAssetId + ".apk" else APK_FILE_NAME,
        )
    }

    /** [50v14] meta 跟 apk 文件名走（同名加 .meta）。 */
    private fun metaFile(context: Context, release: ReleaseInfo): File {
        return File(context.cacheDir, apkFile(context, release).name + ".meta")
    }

    /** [50v9] 缓存与 meta 一起删，防残留 meta 认错包。[50v14] 连旧固定名一起清。 */
    private fun deleteCache(context: Context, release: ReleaseInfo? = null) {
        File(context.cacheDir, APK_FILE_NAME).delete()
        File(context.cacheDir, APK_META_FILE_NAME).delete()
        if (release != null) {
            apkFile(context, release).delete()
            metaFile(context, release).delete()
        }
    }

    /** [50v14] 文件 SHA256 与 asset digest 对上才算下到的是本次包；API 没给 digest 时
     * 返回 true 靠 versionCode 校验兜底，算不出/对不上返回 false 不装。 */
    private fun digestMatches(file: File, release: ReleaseInfo): Boolean {
        if (release.apkDigest.isEmpty()) return true
        return try {
            val md = MessageDigest.getInstance("SHA-256")
            file.inputStream().use { input ->
                val buf = ByteArray(8192)
                while (true) {
                    val n = input.read(buf)
                    if (n < 0) break
                    md.update(buf, 0, n)
                }
            }
            md.digest().joinToString("") { "%02x".format(it) } == release.apkDigest
        } catch (e: Exception) {
            false
        }
    }""",
        "assetId 文件名与 digest helper")
    # release 在作用域内的 deleteCache 调用补 release 参数（前 11 处；installApk 两处无 release 不动）
    parts = s.split("deleteCache(context)")
    assert len(parts) - 1 == 13, "[50v14] deleteCache 调用数异常（期望 13，实际 %d）" % (len(parts) - 1)
    s = "deleteCache(context, release)".join(parts[:12]) + "deleteCache(context)" + "deleteCache(context)".join(parts[12:])
    s = rep(s,
        "        val f = File(context.cacheDir, APK_FILE_NAME)\n",
        "        val f = apkFile(context, release) // [50v14]\n",
        "cachedApkIfComplete 文件路径")
    s = rep(s,
        "            if (archiveIsNewer(context, f)) return f // [50v12] 等号不直装\n",
        "            if (archiveIsNewer(context, f) && digestMatches(f, release)) return f // [50v12][50v14] 等号不直装、digest 对上才直装\n",
        "缓存直装 digest 校验")
    s = rep(s,
        "            if (archiveValidNotNewer(context, f)) markVerifiedNotNewer(context, release) // [50v13] 缓存已验等号/旧包，记身份防重下\n",
        "            if (archiveValidNotNewer(context, f) && digestMatches(f, release)) markVerifiedNotNewer(context, release) // [50v13][50v14] 缓存已验等号/旧包且 digest 对上，记身份防重下\n",
        "缓存记已验证 digest 守卫")
    s = rep(s,
        "        val outFile = File(context.cacheDir, APK_FILE_NAME)\n",
        "        val outFile = apkFile(context, release) // [50v14] 文件名带 assetId\n",
        "downloadApk 文件路径")
    s = rep(s,
        "                if (archiveIsNewer(context, outFile)) { // [50v11][50v12] 直返前统一校验，等号不直返\n",
        "                if (archiveIsNewer(context, outFile) && digestMatches(outFile, release)) { // [50v11][50v12][50v14] 直返前统一校验，等号不直返、digest 对上才直返\n",
        "已下满直返 digest 校验")
    s = rep(s,
        "                if (archiveValidNotNewer(context, outFile)) { // [50v13] 已下满且等号/旧包，不删了重下\n",
        "                if (archiveValidNotNewer(context, outFile) && digestMatches(outFile, release)) { // [50v13][50v14] 已下满且等号/旧包且 digest 对上，不删了重下\n",
        "已下满记已验证 digest 守卫")
    s = rep(s,
        "                if (archiveIsNewer(context, outFile)) { // [50v11][50v12] 下完统一校验，严格大于才装\n",
        "                if (archiveIsNewer(context, outFile) && digestMatches(outFile, release)) { // [50v11][50v12][50v14] 下完统一校验，严格大于且 digest 对上才装\n",
        "下完 digest 校验")
    s = rep(s,
        "                } else if (archiveValidNotNewer(context, outFile)) { // [50v13] 等号/旧包记已验证，回已是最新不再循环下载\n",
        "                } else if (archiveValidNotNewer(context, outFile) && digestMatches(outFile, release)) { // [50v13][50v14] 等号/旧包且 digest 对上记已验证，回已是最新不再循环下载\n",
        "下完记已验证 digest 守卫")
    # installApk 删包时连 meta 一起删（两处）
    assert s.count("                apkFile.delete()\n") == 2, "[50v14] installApk 删包锚点异常（期望 2，实际 %d）" % s.count("                apkFile.delete()\n")
    s = s.replace(
        "                apkFile.delete()\n",
        "                apkFile.delete()\n                File(apkFile.absolutePath + \".meta\").delete() // [50v14] meta 一起删\n")
    s = rep(s,
        """            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(apkUri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }""",
        """            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(apkUri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                clipData = ClipData.newUri(context.contentResolver, "harbox_update", apkUri) // [50v14] 补 URI 授权，部分 OEM 安装器只认 ClipData
            }""",
        "installIntent ClipData 授权")
    open(up_path, "w", encoding="utf-8").write(s)
    print("[50v14] AppUpdater 四修已加")
brace_after = s.count("{") - s.count("}")
assert brace_after == brace_before, "[50v14] AppUpdater.kt 花括号差值变了：改前 %d，改后 %d" % (brace_before, brace_after)
print("[50v14] AppUpdater.kt 花括号差值未变")

sp = open(sp_path, encoding="utf-8").read()
sp_brace_before = sp.count("{") - sp.count("}")
if "[50v14]" in sp:
    assert sp.count("下载前重新查最新") == 1, "[50v14] 下载前重查锚点异常"
    print("[50v14] SettingsPage 下载前重查已存在，跳过")
else:
    sp = rep(sp,
        """    fun downloadAndInstall(appContext: Context) {
        val release = pendingRelease ?: return
        if (downloadJob?.isActive == true) return
        val cur = _updateState.value
        if (cur is UpdateUiState.Checking) return
        if (cur is UpdateUiState.Downloading) return
        if (!pendingWasAvailable) return // [50v13] 已是最新不下载，防等号拦截后循环重下
        if (cur !is UpdateUiState.Paused) {
            val cached = AppUpdater.cachedApkIfComplete(appContext, release) // [50v9] 身份三验
            if (cached != null) {
                _apkCached.value = true
                installFile(appContext, cached)
                return
            }
        }
        pauseRequested = false
        _apkCached.value = false
        downloadJob = viewModelScope.launch {
            val startProgress = (cur as? UpdateUiState.Paused)?.progress ?: 0f""",
        """    fun downloadAndInstall(appContext: Context) {
        val oldAssetId = pendingRelease?.apkAssetId ?: return
        if (downloadJob?.isActive == true) return
        val cur = _updateState.value
        if (cur is UpdateUiState.Checking) return
        if (cur is UpdateUiState.Downloading) return
        if (!pendingWasAvailable) return // [50v13] 已是最新不下载，防等号拦截后循环重下
        pauseRequested = false
        downloadJob = viewModelScope.launch {
            _updateState.value = UpdateUiState.Checking // [50v14] 下载前重新查最新，刷新 pendingRelease 防拿过期 Release 下旧包
            val outcome = withContext(Dispatchers.IO) { AppUpdater.checkForUpdate(appContext) }
            val release = when (outcome) {
                is AppUpdater.CheckOutcome.UpdateAvailable -> {
                    pendingRelease = outcome.release
                    pendingWasAvailable = true
                    pendingWasNewVersion = outcome.isNewVersion
                    outcome.release
                }
                is AppUpdater.CheckOutcome.UpToDate -> {
                    pendingRelease = outcome.release
                    pendingWasAvailable = false
                    pendingWasNewVersion = false
                    _apkCached.value = false
                    _updateState.value = UpdateUiState.UpToDate(outcome.release)
                    return@launch
                }
                AppUpdater.CheckOutcome.Failed -> {
                    _updateState.value = UpdateUiState.CheckFailed
                    return@launch
                }
            }
            if (cur !is UpdateUiState.Paused) {
                val cached = withContext(Dispatchers.IO) { AppUpdater.cachedApkIfComplete(appContext, release) }
                if (cached != null) {
                    _apkCached.value = true
                    installFile(appContext, cached)
                    return@launch
                }
            }
            _apkCached.value = false
            val startProgress = if (release.apkAssetId == oldAssetId) {
                (cur as? UpdateUiState.Paused)?.progress ?: 0f
            } else {
                0f // [50v14] 重查到新 asset，旧暂停进度不算数
            }""",
        "downloadAndInstall 下载前重查")
    open(sp_path, "w", encoding="utf-8").write(sp)
    print("[50v14] SettingsPage 下载前重查已加")
sp_brace_after = sp.count("{") - sp.count("}")
assert sp_brace_after == sp_brace_before, "[50v14] SettingsPage.kt 花括号差值变了：改前 %d，改后 %d" % (sp_brace_before, sp_brace_after)
print("[50v14] SettingsPage.kt 花括号差值未变")
PYEOF14
grep -F -q "fun digestMatches" "$UP" || die "14 收尾：缺 digestMatches"
grep -F -q "harbox_update_\" + release.apkAssetId" "$UP" || die "14 收尾：文件名未带 assetId"
grep -F -q "ClipData.newUri" "$UP" || die "14 收尾：缺 ClipData 授权"
grep -F -q "下载前重新查最新" "$SP" || die "14 收尾：下载前未重查"
if grep -F -q '!!' "$UP"; then die "14 收尾：AppUpdater 含裸 !!"; fi
if grep -F -q '!!' "$SP"; then die "14 收尾：SettingsPage 含裸 !!"; fi
info "[50v14] 下载链路四修完成"
echo "=== [50] 应用内检查更新脚本执行完成 ==="
echo "[50] 推后步骤：用户在网页端给 build.yml 加 50 调用行（放 49 之后）→ 手动触发 workflow_dispatch → 按验收清单装机验证。"
