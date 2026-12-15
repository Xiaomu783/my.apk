#!/bin/bash
# [63] JS/Py 源首页超时 30 秒 + Python FongMi 接口兼容层（用户 2026-12-15 定“修/补”）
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
# jar 源首页、播放/详情/列表等其他 playTimeoutSeconds 调用一律不动，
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
PY_SPIDER="${AVBOX_DIR}/pyramid/src/python/base/spider.py"
PY_APP="${AVBOX_DIR}/pyramid/src/python/app.py"
PY_KT="${AVBOX_DIR}/app/src/python/java/com/undcover/freedom/pyramid/PythonSpider.kt"

die() { echo "[63] ERROR: $*" >&2; exit 1; }
info() { echo "[63] $*"; }

[ -f "$SORT_LOADER" ] || die "缺文件：$SORT_LOADER"
[ -f "$PY_SPIDER" ] || die "缺文件：$PY_SPIDER"
[ -f "$PY_APP" ] || die "缺文件：$PY_APP"
[ -f "$PY_KT" ] || die "缺文件：$PY_KT"

# --- [63v1] SortLoader：JS 源首页超时下限 30 秒 ---
python3 - "$SORT_LOADER" <<'PYEOF'
import sys

path = sys.argv[1]
s = open(path, encoding='utf-8').read()

new_tokens = [
    '[63v1]',
    'maxOf(sourceBean.playTimeoutSeconds(), 30)',
    'homeTimeoutSeconds * 1000L',
]
cond_old = 'val homeTimeoutSeconds = if (api.endsWith(".js") || api.contains(".js?")) {'
cond_new = 'val homeTimeoutSeconds = if (api.endsWith(".js") || api.contains(".js?") || api.endsWith(".py") || api.contains(".py?")) {'

if '[63v1]' in s:
    missing = [t for t in new_tokens if t not in s]
    if cond_old not in s and cond_new not in s:
        missing.append(cond_new)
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
        // [63v1][63v2] JS/Py 源 init 可能连发多次请求，默认 15 秒不够（FongMi 给 30 秒）；只抬 JS/Py 源首页下限，显式 timeout 更大时保留
        val api = sourceBean.api ?: ""
        val homeTimeoutSeconds = if (api.endsWith(".js") || api.contains(".js?") || api.endsWith(".py") || api.contains(".py?")) {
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


# --- [63v2] SortLoader：已应用 v1 的树补 py 首页超时 ---
python3 - "$SORT_LOADER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
cond_old = 'val homeTimeoutSeconds = if (api.endsWith(".js") || api.contains(".js?")) {'
cond_new = 'val homeTimeoutSeconds = if (api.endsWith(".js") || api.contains(".js?") || api.endsWith(".py") || api.contains(".py?")) {'
if cond_new in s:
    print('[63v2] SortLoader py 超时已应用，跳过')
elif s.count(cond_old) == 1:
    s = s.replace(cond_old, cond_new)
    s = s.replace('// [63v1] JS 源 init', '// [63v1][63v2] JS/Py 源 init')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    print('[63v2] SortLoader py 超时已应用')
else:
    print('[63] ERROR: SortLoader v2 锚点出现 %d 次，应为 1' % s.count(cond_old), file=sys.stderr)
    sys.exit(1)
PYEOF

# --- [63v2] pyramid base/spider.py：FongMi 接口兼容层 + 默认值 ---
python3 - "$PY_SPIDER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()

defaults = [
    ('    @abstractmethod\n    def init(self, extend=""):\n        pass',
     '    def init(self, extend=""):\n        pass'),
    ('    def homeContent(self, filter):\n        pass',
     "    def homeContent(self, filter):\n        return {'class': []}"),
    ('    def homeVideoContent(self):\n        pass',
     "    def homeVideoContent(self):\n        return {'list': []}"),
    ('    def categoryContent(self, tid, pg, filter, extend):\n        pass',
     "    def categoryContent(self, tid, pg, filter, extend):\n        return {'list': [], 'pagecount': 1}"),
    ('    def detailContent(self, ids):\n        pass',
     "    def detailContent(self, ids):\n        return {'list': []}"),
    ('    def searchContent(self, key, quick, pg="1"):\n        pass',
     "    def searchContent(self, key, quick, pg=\"1\"):\n        return {'list': [], 'pagecount': 1}"),
    ('    def playerContent(self, flag, id, vipFlags):\n        pass',
     '    def playerContent(self, flag, id, vipFlags):\n        return {}'),
    ('    def liveContent(self, url):\n        pass',
     "    def liveContent(self, url):\n        return ''"),
    ('    def isVideoFormat(self, url):\n        pass',
     '    def isVideoFormat(self, url):\n        return False'),
    ('    def manualVideoCheck(self):\n        pass',
     '    def manualVideoCheck(self):\n        return False'),
    ('    def action(self, action):\n        pass',
     '    def action(self, action):\n        return {}'),
]
for old, new in defaults:
    if new in s and old not in s:
        continue
    if s.count(old) != 1:
        print('[63] ERROR: spider.py 默认值锚点 %r 出现 %d 次，应为 1' % (old[:40], s.count(old)), file=sys.stderr)
        sys.exit(1)
    s = s.replace(old, new)

COMPAT = r'''
# [63v2] FongMi Python 接口兼容层：self.net / self.local / self.proxyUrl / proxy 桥
# 新版 FongMi 脚本等运行时注入 net/local，HarBox 旧基类只有 fetch/post/getCache，
# 脚本一联网就 AttributeError。本层用 requests + 现有 /cache KV 实现同名接口，
# 旧 fetch/post/getCache/setCache/getProxyUrl/localProxy 全部保留不动。
import base64 as _b64
import threading as _threading
from concurrent.futures import ThreadPoolExecutor as _Pool
from urllib.parse import quote as _quote

_FONGMI_UA = ('Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 '
              '(KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36')


class _Local:
    """self.local：按站点隔离的小型 JSON 存储，落现有 /cache KV。"""

    def __init__(self, spider):
        self._spider = spider

    def _key(self, key):
        site = getattr(self._spider, 'siteKey', None) or type(self._spider).__name__
        return 'local_%s_%s' % (site, key)

    def get(self, key):
        value = self._spider.getCache(self._key(key))
        if isinstance(value, dict) and 'v' in value:
            return value['v']
        return None

    def set(self, key, value):
        self._spider.setCache(self._key(key), {'v': value})

    def delete(self, key):
        self._spider.delCache(self._key(key))


class _StreamReader:
    def __init__(self, rsp):
        self._rsp = rsp
        self.code = rsp.status_code
        self.headers = dict(rsp.headers)
        self.contentType = rsp.headers.get('Content-Type', '')

    def read(self, size=65536):
        chunk = self._rsp.raw.read(size) if self._rsp.raw else b''
        return chunk if chunk else None

    def close(self):
        self._rsp.close()

    def __enter__(self):
        return self

    def __exit__(self, *args):
        self.close()


class _Net:
    """self.net：FongMi 共用网络接口的 requests 实现。时间单位毫秒。"""

    def __init__(self, spider):
        self._spider = spider
        self._session = requests.Session()
        self._cache = {}
        self._lock = _threading.Lock()
        self._closed = False

    # ---- 基础 ----
    def getUserAgent(self):
        return _FONGMI_UA

    def sleep(self, ms):
        time.sleep(max(0, ms) / 1000.0)

    def _request(self, url, options, stream=False):
        options = options or {}
        headers = dict(options.get('headers') or {})
        data = options.get('data')
        body = options.get('body')
        method = options.get('method') or ('POST' if (data is not None or body is not None) else 'GET')
        kwargs = {
            'headers': headers,
            'params': options.get('params'),
            'allow_redirects': options.get('redirect', 1) != 0,
            'verify': options.get('verify', True),
            'stream': stream,
        }
        timeout_ms = options.get('callTimeout') or options.get('timeout') or 15000
        kwargs['timeout'] = max(1, timeout_ms) / 1000.0
        if body is not None:
            if isinstance(body, (list, tuple)):
                body = bytes(body)
            kwargs['data'] = body
        elif data is not None:
            post_type = options.get('postType')
            if post_type == 'json' or (post_type is None and isinstance(data, (dict, list))):
                kwargs['json'] = data
            elif post_type == 'form-data' and isinstance(data, dict):
                kwargs['files'] = {k: (None, str(v)) for k, v in data.items()}
            else:
                kwargs['data'] = data
        client = self._session if options.get('cookie') else requests
        return client.request(method, url, **kwargs)

    def req(self, url, options=None):
        options = options or {}
        try:
            rsp = self._request(url, options)
        except Exception as e:
            return {'code': 0, 'headers': {}, 'content': '', 'error': str(e)}
        buffer_mode = options.get('buffer', 0)
        if buffer_mode == 3:
            content = rsp.content
        elif buffer_mode == 1:
            content = list(rsp.content)
        elif buffer_mode == 2:
            content = _b64.b64encode(rsp.content).decode('ascii')
        else:
            rsp.encoding = rsp.encoding or 'utf-8'
            content = rsp.text
        return {'code': rsp.status_code, 'headers': dict(rsp.headers),
                'content': content, 'error': ''}

    def json(self, url, options=None):
        result = self.req(url, options)
        if result['error']:
            raise Exception(result['error'])
        if not 200 <= result['code'] < 300:
            raise Exception('HTTP %d' % result['code'])
        return json.loads(result['content'])

    def get(self, url, headers=None):
        return self.req(url, {'headers': headers or {}})['content']

    def post(self, url, data=None, headers=None):
        options = {'method': 'POST', 'headers': headers or {}}
        if isinstance(data, str):
            try:
                options['data'] = json.loads(data)
                options['postType'] = 'json'
            except Exception:
                options['body'] = data
        else:
            options['data'] = data
        return self.req(url, options)['content']

    # ---- Cookie / Session ----
    def getCookie(self, url):
        return '; '.join('%s=%s' % (c.name, c.value)
                         for c in self._session.cookies if c.value)

    def setCookie(self, url, cookie):
        try:
            pair = cookie.split(';')[0].strip()
            name, _, value = pair.partition('=')
            if 'max-age=0' in cookie.lower():
                self._session.cookies.set(name.strip(), None)
            else:
                self._session.cookies.set(name.strip(), value.strip())
            return True
        except Exception:
            return False

    def session(self):
        return _Net(self._spider)

    def close(self):
        self._closed = True
        self._session.close()

    def __enter__(self):
        return self

    def __exit__(self, *args):
        self.close()

    # ---- 并行 ----
    def batch(self, requests_list, limit=4):
        def one(item):
            return self.req(item.get('url', ''), item.get('options'))
        with _Pool(max_workers=max(1, limit)) as pool:
            return list(pool.map(one, requests_list))

    def map(self, items, mapper, limit=4):
        with _Pool(max_workers=max(1, limit)) as pool:
            return list(pool.map(lambda pair: mapper(pair[1], pair[0]),
                                 list(enumerate(items))))

    # ---- 下载 / 串流 ----
    def download(self, url, path, options=None):
        options = options or {}
        rsp = self._request(url, options, stream=True)
        tmp = path + '.tmp'
        written = 0
        with open(tmp, 'wb') as f:
            for chunk in rsp.iter_content(65536):
                if not chunk:
                    continue
                written += len(chunk)
                if options.get('maxBytes') and written > options['maxBytes']:
                    f.close()
                    os.remove(tmp)
                    raise Exception('download exceeds maxBytes')
                f.write(chunk)
        if options.get('size') and written != options['size']:
            os.remove(tmp)
            raise Exception('download size mismatch')
        os.replace(tmp, path)
        return path

    def openStream(self, url, options=None):
        return _StreamReader(self._request(url, options, stream=True))

    def stream(self, arg, options=None):
        # HarBox proxy 第三格只认 bytes/str，这里收齐后交付（非真串流）。
        if isinstance(arg, str):
            reader = self.openStream(arg, options)
            chunks = []
            try:
                while True:
                    chunk = reader.read()
                    if chunk is None:
                        break
                    chunks.append(chunk)
            finally:
                reader.close()
            return {'code': reader.code, 'contentType': reader.contentType,
                    'stream': b''.join(chunks), 'headers': reader.headers}
        return b''.join(bytes(c) for c in arg)

    def ws(self, url, options=None):
        raise NotImplementedError('self.net.ws 未补：pyramid 无 websocket 库')

    def connect(self, url, options=None, callback=None):
        raise NotImplementedError('self.net.connect 未补：pyramid 无 websocket 库')

    # ---- TTL 快取 ----
    def _persist_key(self, key):
        site = getattr(self._spider, 'siteKey', None) or type(self._spider).__name__
        return 'netcache_%s_%s' % (site, key)

    def _load(self, key, options, loader):
        value = loader()
        ttl = (options or {}).get('ttl', 0)
        entry = (time.time() + ttl / 1000.0, value)
        with self._lock:
            self._cache[key] = entry
        if (options or {}).get('persist'):
            self._spider.setCache(self._persist_key(key),
                                  {'exp': entry[0], 'v': value})
        return value

    def cached(self, key, options, loader):
        options = options or {}
        if not options.get('ttl'):
            return loader()
        now = time.time()
        with self._lock:
            entry = self._cache.get(key)
        if entry is None and options.get('persist'):
            saved = self._spider.getCache(self._persist_key(key))
            if isinstance(saved, dict) and 'exp' in saved:
                entry = (saved['exp'], saved.get('v'))
                with self._lock:
                    self._cache[key] = entry
        if entry is not None:
            if entry[0] >= now:
                return entry[1]
            if options.get('stale', True):
                _threading.Thread(target=self._load,
                                  args=(key, options, loader), daemon=True).start()
                return entry[1]
        return self._load(key, options, loader)

    def cachedText(self, key, options, loader):
        return json.dumps(self.cached(key, options, loader), ensure_ascii=False)

    def peek(self, key):
        with self._lock:
            entry = self._cache.get(key)
        return entry[1] if entry else None

    def refresh(self, key, options, loader):
        _threading.Thread(target=self._load, args=(key, options, loader),
                          daemon=True).start()

    def clearCache(self, key=None):
        with self._lock:
            if key is None:
                self._cache.clear()
            else:
                self._cache.pop(key, None)
        if key is not None:
            self._spider.delCache(self._persist_key(key))


class _Js:
    def eval(self, source, options=None):
        raise NotImplementedError('self.js.eval 未补：Python 侧未桥 QuickJS')


def _spider_net(self):
    net = self.__dict__.get('_compat_net')
    if net is None:
        net = _Net(self)
        self.__dict__['_compat_net'] = net
    return net


def _spider_local(self):
    local = self.__dict__.get('_compat_local')
    if local is None:
        local = _Local(self)
        self.__dict__['_compat_local'] = local
    return local


def _spider_proxy_url(self, params=None, local=True):
    parts = ['do=py']
    site = getattr(self, 'siteKey', None)
    if site:
        parts.append('siteKey=' + _quote(str(site), safe=''))
    for key, value in (params or {}).items():
        if key in ('do', 'siteKey'):
            continue
        parts.append('%s=%s' % (_quote(str(key), safe=''),
                                _quote(str(value), safe='')))
    return '%s?%s' % (Proxy.getUrl(self, local), '&'.join(parts))


def _spider_proxy(self, params):
    return [404, 'text/plain; charset=utf-8', '', {}]


def _spider_local_proxy(self, param):
    # 子类覆写了 FongMi 式 proxy(params) 时桥过去；旧 localProxy 覆写不受影响
    # （app.py 调 ru.localProxy，子类自己的 localProxy 优先于本基类方法）。
    if type(self).proxy is not Spider.proxy:
        return self.proxy(param)
    return [404, 'text/plain; charset=utf-8', '', {}]


def _spider_page(self, items, pg, limit, total=None):
    pg = int(pg)
    if total is not None:
        pagecount = (int(total) + limit - 1) // limit if limit else 1
        return {'list': items, 'page': pg, 'pagecount': pagecount, 'limit': limit}
    start = (pg - 1) * limit
    pagecount = (len(items) + limit - 1) // limit if limit else 1
    return {'list': items[start:start + limit], 'page': pg,
            'pagecount': pagecount, 'limit': limit}


def _spider_link(self, name, target):
    result = {'name': name}
    if isinstance(target, dict):
        result.update(target)
    return result


def _spider_danmaku_url(self, danmaku_id):
    return self.proxyUrl({'danmaku': str(danmaku_id)})


def _spider_get_activity(self):
    return None


def _spider_dialog(self, options, callback=None):
    raise NotImplementedError('self.dialog 未补：宿主无 Python dialog 桥')


Spider.net = property(_spider_net)
Spider.local = property(_spider_local)
Spider.js = property(lambda self: _Js())
Spider.proxyUrl = _spider_proxy_url
Spider.proxy = _spider_proxy
Spider.localProxy = _spider_local_proxy
Spider.page = _spider_page
Spider.link = _spider_link
Spider.danmakuUrl = _spider_danmaku_url
Spider.getActivity = _spider_get_activity
Spider.dialog = _spider_dialog
'''
if '[63v2] FongMi Python' in s:
    for token in ['class _Net:', 'class _Local:', 'Spider.proxyUrl', 'Spider.localProxy']:
        if token not in s:
            print('[63] ERROR: spider.py 已有 [63v2] 标记但缺 %r，部分应用态' % token, file=sys.stderr)
            sys.exit(1)
    print('[63v2] spider.py 兼容层已应用，跳过')
else:
    s = s.rstrip('\n') + '\n' + COMPAT
    print('[63v2] spider.py 兼容层已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

# --- [63v2] pyramid app.py：search pg + action 桥 ---
python3 - "$PY_APP" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
old_search = """def searchContent(ru,key,quick):
    result = ru.searchContent(key,quick)"""
new_search = """def searchContent(ru,key,quick,pg="1"):
    # [63v2] FongMi searchContent 带 pg；旧脚本只有两参时回落
    try:
        result = ru.searchContent(key,quick,pg)
    except TypeError:
        result = ru.searchContent(key,quick)"""
if '[63v2] FongMi searchContent' in s:
    print('[63v2] app.py search 已应用，跳过')
elif s.count(old_search) == 1:
    s = s.replace(old_search, new_search)
    print('[63v2] app.py search 已应用')
else:
    print('[63] ERROR: app.py searchContent 锚点出现 %d 次，应为 1' % s.count(old_search), file=sys.stderr)
    sys.exit(1)
old_destroy = 'def destroy(ru):'
new_action = """def action(ru,action):
    # [63v2] FongMi action 桥
    result = ru.action(action)
    return json.dumps(result,ensure_ascii=False)

def destroy(ru):"""
if 'def action(ru,action):' in s:
    print('[63v2] app.py action 已应用，跳过')
elif s.count(old_destroy) == 1:
    s = s.replace(old_destroy, new_action)
    print('[63v2] app.py action 已应用')
else:
    print('[63] ERROR: app.py destroy 锚点出现 %d 次，应为 1' % s.count(old_destroy), file=sys.stderr)
    sys.exit(1)
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

# --- [63v2] PythonSpider.kt：search pg + action 入口 ---
python3 - "$PY_KT" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
anchor = '    override fun playerContent(flag: String?, id: String, vipFlags: List<String>?): String {'
addition = """    // [63v2] FongMi searchContent 带 pg、action 入口
    override fun searchContent(key: String?, quick: Boolean, pg: String?): String {
        if (pySpider == null) return "{}"
        val po = requireNotNull(app).callAttr("searchContent", pySpider, key, quick, pg ?: "1")
        return po.toString()
    }

    override fun action(action: String): String? {
        if (pySpider == null) return null
        val po = requireNotNull(app).callAttr("action", pySpider, action)
        return po?.toString()
    }

"""
if '[63v2] FongMi searchContent' in s:
    for token in ['override fun searchContent(key: String?, quick: Boolean, pg: String?)',
                  'override fun action(action: String)']:
        if token not in s:
            print('[63] ERROR: PythonSpider.kt 已有 [63v2] 标记但缺 %r，部分应用态' % token, file=sys.stderr)
            sys.exit(1)
    print('[63v2] PythonSpider.kt 已应用，跳过')
elif s.count(anchor) == 1:
    s = s.replace(anchor, addition + anchor)
    print('[63v2] PythonSpider.kt 已应用')
else:
    print('[63] ERROR: PythonSpider.kt playerContent 锚点出现 %d 次，应为 1' % s.count(anchor), file=sys.stderr)
    sys.exit(1)
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

info "done"
