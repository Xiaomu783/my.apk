#!/bin/bash
# [63] JS 源首页超时 15 秒→30 秒（用户 2026-12-15 定“修”）
#
# 问题：JS 豆瓣源（蝴蝶全量独享专线）在 FongMi 能看、HarBox 首页“加载失败”。
# 根因：该源 init 同步连发多次请求填筛选，home 本身不联网；HarBox 首页
# SortLoader.sortFromSpider 把建 spider + init + homeContent 整段塞进
# BoundedCall，超时取 sourceBean.playTimeoutSeconds()，站点没写 timeout 时
# 默认 15 秒（SourceBean），init 没跑完就被掐、重试还排在 init 后面；
# FongMi 点播爬虫超时 30 秒，所以能等完。
#
# 修法（最小改动，只动 SortLoader.kt 首页一处）：
# JS 源（api 以 .js 结尾或含 .js?，与 SpiderLoader.getCSP 同判定）首页超时
# 下限抬到 30 秒；站点显式 timeout 更大时保留原值（maxOf）。
# jar/py 源首页、播放/详情/列表等其他 playTimeoutSeconds 调用一律不动，
# SourceBean 默认值也不动，避免全链路一起变慢。
#
# 用法：build.yml 在 62 步之后、“设置 JDK”之前加：
#   - name: 63 JS源首页超时
#     run: bash .github/scripts/63_js_home_timeout.sh
# 约定：set -e；UTF-8/LF；幂等可重入；锚点未命中 exit 1 大声失败。
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
AVBOX_DIR="${REPO_ROOT}/avbox"
SORT_LOADER="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/sourcedata/SortLoader.kt"

die() { echo "[63] ERROR: $*" >&2; exit 1; }
info() { echo "[63] $*"; }

[ -f "$SORT_LOADER" ] || die "缺文件：$SORT_LOADER"

# --- [63v1] SortLoader：JS 源首页超时下限 30 秒 ---
python3 - "$SORT_LOADER" <<'PYEOF'
import sys

path = sys.argv[1]
s = open(path, encoding='utf-8').read()

new_tokens = [
    '[63v1]',
    'val homeTimeoutSeconds = if (api.endsWith(".js") || api.contains(".js?")) {',
    'maxOf(sourceBean.playTimeoutSeconds(), 30)',
    'homeTimeoutSeconds * 1000L',
]

if '[63v1]' in s:
    missing = [t for t in new_tokens if t not in s]
    if missing:
        print('[63] ERROR: SortLoader 已有 [63v1] 标记但缺 %r，部分应用态，拒绝静默跳过' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v1] SortLoader 已应用，跳过')
    sys.exit(0)

old = """    private suspend fun sortFromSpider(sourceKey: String, sourceBean: SourceBean, withRec: Boolean) {
        val sortJson = withContext(Dispatchers.IO) {
            BoundedCall.call(Callable<String> {
                val sp = ApiConfig.get().getCSP(sourceBean)
                val json = SpiderReaper.track(sp) { sp.homeContent(true) }
                json
            }, sourceBean.playTimeoutSeconds() * 1000L, "echo--getSort--" + sourceBean.key)
        }"""

new = """    private suspend fun sortFromSpider(sourceKey: String, sourceBean: SourceBean, withRec: Boolean) {
        // [63v1] JS 源 init 可能连发多次请求，默认 15 秒不够（FongMi 给 30 秒）；只抬 JS 源首页下限，显式 timeout 更大时保留
        val api = sourceBean.api ?: ""
        val homeTimeoutSeconds = if (api.endsWith(".js") || api.contains(".js?")) {
            maxOf(sourceBean.playTimeoutSeconds(), 30)
        } else {
            sourceBean.playTimeoutSeconds()
        }
        val sortJson = withContext(Dispatchers.IO) {
            BoundedCall.call(Callable<String> {
                val sp = ApiConfig.get().getCSP(sourceBean)
                val json = SpiderReaper.track(sp) { sp.homeContent(true) }
                json
            }, homeTimeoutSeconds * 1000L, "echo--getSort--" + sourceBean.key)
        }"""

n = s.count(old)
if n != 1:
    print('[63] ERROR: SortLoader 锚点「sortFromSpider 首页 BoundedCall」出现 %d 次，应为 1' % n, file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)

for token in new_tokens:
    if token not in s:
        print('[63] ERROR: SortLoader 后验失败：%r 未落地' % token, file=sys.stderr)
        sys.exit(1)
if 'sourceBean.playTimeoutSeconds() * 1000L' in s:
    print('[63] ERROR: SortLoader 后验失败：旧首页超时表达式仍在', file=sys.stderr)
    sys.exit(1)
if s.count('[63v1]') != 1:
    print('[63] ERROR: SortLoader 后验失败：[63v1] 标记应为 1 处，实际 %d 处' % s.count('[63v1]'), file=sys.stderr)
    sys.exit(1)

open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63v1] SortLoader 已应用')
PYEOF

info "done"
