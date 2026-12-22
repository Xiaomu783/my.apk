#!/bin/bash
# [63] JS/Py 源首页超时 30 秒 + Python FongMi 接口兼容层 + self.net 共用 OkHttp + 网络层三件（播放专用池/30 秒/py 桥攒块，用户 2026-12-15 定“修/补”）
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

# --- [63v3] PyNetBridge.kt：self.net 桥 HarBox 共用 OkHttp（FongMi 思路）---
# 根因：v2 self.net 用 Python requests 另起网络，无 cookie 请求每次新建
# Session 丢连接池（每请求重做 DNS/TCP/TLS），且绕过 HttpClients 的
# CustomDns(DoH/hosts)/OkProxySelector(代理规则)。FongMi 的 self.net 是
# App 共用网络接口。v3 新增 Kotlin 桥走 HttpClients.defaultClient/
# noRedirectClient 共用连接池（newBuilder 派生共享 pool/dispatcher/dns/
# proxy/SSL），cookie jar 按 siteKey+session 隔离，缓存仍按源隔离；
# 不动播放（Exo/ItvClient）与 JS（Connect/JsSession）任何代码。
# 桥不可用（桌面仿真/类缺失）时 Python 侧回落 requests，但无条件复用
# 同一 Session，不再每请求新建。localhost（/cache KV）走本地回落，
# 不进共用池，避免代理规则误伤本机请求。
PY_NET_KT="${AVBOX_DIR}/app/src/python/java/com/undcover/freedom/pyramid/PyNetBridge.kt"
python3 - "$PY_NET_KT" <<'PYEOF'
import os, sys
path = sys.argv[1]
KT = r'''package com.undcover.freedom.pyramid

import android.util.Base64

import com.github.avbox.osc.net.HttpClients
import com.github.avbox.osc.util.AppLog

import java.io.InputStream
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicLong

import okhttp3.Call
import okhttp3.Cookie
import okhttp3.CookieJar
import okhttp3.HttpUrl
import okhttp3.HttpUrl.Companion.toHttpUrlOrNull
import okhttp3.MediaType.Companion.toMediaTypeOrNull
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import okhttp3.Response

import org.json.JSONObject

// [63v3] Python self.net 共用 OkHttp 桥（FongMi 思路）：
// 走 HttpClients.defaultClient/noRedirectClient 共用连接池、CustomDns
// (DoH/hosts)、OkProxySelector(代理规则) 与信任全部证书的 SSL；
// cookie jar 按 siteKey+session 隔离，派生 client 由 newBuilder 生成，
// 与共用 client 共享 connectionPool/dispatcher，不影响播放与 JS。
// Python 侧经 Chaquopy jclass 调用，入参/出参一律 JSON 字符串，
// body/content 用 base64，避免跨语言类型摩擦。
object PyNetBridge {

    private class Jar : CookieJar {
        private val lock = Any()
        private val cookies = LinkedHashMap<String, Cookie>()

        override fun saveFromResponse(url: HttpUrl, cookies: List<Cookie>) {
            if (cookies.isEmpty()) return
            synchronized(lock) {
                val now = System.currentTimeMillis()
                for (cookie in cookies) {
                    val key = cookie.domain + "|" + cookie.path + "|" + cookie.name
                    if (cookie.expiresAt <= now) this.cookies.remove(key) else this.cookies[key] = cookie
                }
            }
        }

        override fun loadForRequest(url: HttpUrl): List<Cookie> {
            synchronized(lock) {
                val now = System.currentTimeMillis()
                val iterator = cookies.values.iterator()
                while (iterator.hasNext()) if (iterator.next().expiresAt <= now) iterator.remove()
                return cookies.values.filter { it.matches(url) }
            }
        }

        fun getCookie(url: String): String {
            val httpUrl = url.toHttpUrlOrNull() ?: return ""
            return loadForRequest(httpUrl).joinToString("; ") { it.name + "=" + it.value }
        }

        fun setCookie(url: String, cookie: String): Boolean {
            val httpUrl = url.toHttpUrlOrNull() ?: return false
            val parsed = Cookie.parse(httpUrl, cookie) ?: return false
            saveFromResponse(httpUrl, listOf(parsed))
            return true
        }

        fun clear() {
            synchronized(lock) { cookies.clear() }
        }
    }

    private val jars = ConcurrentHashMap<String, Jar>()
    private val clients = ConcurrentHashMap<String, OkHttpClient>()
    private val streams = ConcurrentHashMap<String, Response>()
    private val streamSeq = AtomicLong()

    private fun jarKey(site: String, session: String): String = site + "|" + session

    private fun jar(site: String, session: String): Jar =
        jars.getOrPut(jarKey(site, session)) { Jar() }

    private fun tag(site: String, session: String): String = "py_net_" + site + "_" + session

    private fun client(site: String, session: String, redirect: Boolean, cookie: Boolean): OkHttpClient {
        val base = if (redirect) HttpClients.defaultClient else HttpClients.noRedirectClient
        val baseClient = requireNotNull(base) { "okhttp client not ready" }
        if (!cookie && session.isEmpty()) return baseClient
        // 派生 client 缓存键含 base 身份：HttpClients 重建（代理/DoH 变更）
        // 后自动换新派生，不抱着旧 dns/proxy 不放；newBuilder 共享连接池。
        val key = jarKey(site, session) + "|" + redirect + "|" + System.identityHashCode(baseClient)
        return clients.getOrPut(key) { baseClient.newBuilder().cookieJar(jar(site, session)).build() }
    }

    private fun withTimeout(base: OkHttpClient, timeoutMs: Long, callTimeoutMs: Long): OkHttpClient {
        val timeout = if (timeoutMs > 0) timeoutMs else HttpClients.DEFAULT_MILLISECONDS
        if (timeout == HttpClients.DEFAULT_MILLISECONDS && callTimeoutMs <= 0) return base
        val builder = base.newBuilder()
        if (timeout != HttpClients.DEFAULT_MILLISECONDS) {
            builder.connectTimeout(timeout, TimeUnit.MILLISECONDS)
                .readTimeout(timeout, TimeUnit.MILLISECONDS)
                .writeTimeout(timeout, TimeUnit.MILLISECONDS)
        }
        if (callTimeoutMs > 0) builder.callTimeout(callTimeoutMs, TimeUnit.MILLISECONDS)
        return builder.build()
    }

    private fun buildCall(site: String, session: String, payload: JSONObject): Call {
        val redirect = payload.optBoolean("redirect", true)
        val cookie = payload.optBoolean("cookie", false)
        val base = client(site, session, redirect, cookie)
        val httpClient = withTimeout(base, payload.optLong("timeoutMs", 0), payload.optLong("callTimeoutMs", 0))
        val method = payload.optString("method", "GET").uppercase()
        val builder = Request.Builder().url(payload.getString("url")).tag(tag(site, session))
        val headers = payload.optJSONObject("headers")
        if (headers != null) {
            val names = headers.keys()
            while (names.hasNext()) {
                val name = names.next()
                val lower = name.lowercase()
                if (lower == "host" || lower == "content-length" || lower == "connection") continue
                builder.header(name, headers.optString(name))
            }
        }
        if (method == "GET" || method == "HEAD") {
            builder.method(method, null)
        } else {
            val bodyBase64 = if (payload.has("bodyBase64") && !payload.isNull("bodyBase64")) payload.optString("bodyBase64") else null
            val bytes = if (bodyBase64.isNullOrEmpty()) ByteArray(0) else Base64.decode(bodyBase64, Base64.DEFAULT)
            val mediaType = payload.optString("contentType", "").ifEmpty { null }?.toMediaTypeOrNull()
            builder.method(method, bytes.toRequestBody(mediaType))
        }
        return httpClient.newCall(builder.build())
    }

    private fun headersJson(response: Response): JSONObject {
        val obj = JSONObject()
        for ((name, values) in response.headers.toMultimap()) {
            obj.put(name, if (name.equals("set-cookie", true)) values.joinToString("\n") else values.joinToString(", "))
        }
        return obj
    }

    private fun errorJson(message: String): String =
        JSONObject().put("code", 0).put("headers", JSONObject()).put("contentBase64", "").put("error", message).toString()

    @JvmStatic
    fun request(site: String, session: String, payloadJson: String): String {
        return try {
            val payload = JSONObject(payloadJson)
            buildCall(site, session, payload).execute().use { response ->
                val bytes = response.body.bytes()
                JSONObject()
                    .put("code", response.code)
                    .put("headers", headersJson(response))
                    .put("contentBase64", Base64.encodeToString(bytes, Base64.NO_WRAP))
                    .put("error", "")
                    .toString()
            }
        } catch (e: Exception) {
            AppLog.d("PyNetBridge", "request failed: " + e.message)
            errorJson(e.message ?: e.javaClass.simpleName)
        }
    }

    @JvmStatic
    fun openStream(site: String, session: String, payloadJson: String): String {
        return try {
            val payload = JSONObject(payloadJson)
            val response = buildCall(site, session, payload).execute()
            val id = streamSeq.incrementAndGet().toString()
            streams[id] = response
            JSONObject()
                .put("id", id)
                .put("code", response.code)
                .put("headers", headersJson(response))
                .put("error", "")
                .toString()
        } catch (e: Exception) {
            AppLog.d("PyNetBridge", "openStream failed: " + e.message)
            JSONObject().put("id", "").put("code", 0).put("headers", JSONObject())
                .put("error", e.message ?: e.javaClass.simpleName).toString()
        }
    }

    @JvmStatic
    fun readStream(id: String, size: Int): String {
        val response = streams[id]
            ?: return JSONObject().put("dataBase64", "").put("eof", true).put("error", "stream closed").toString()
        return try {
            val input: InputStream = response.body.byteStream()
            val buffer = ByteArray(if (size > 0) size else 65536)
            val read = input.read(buffer)
            if (read < 0) {
                closeStream(id)
                JSONObject().put("dataBase64", "").put("eof", true).put("error", "").toString()
            } else {
                val chunk = if (read == buffer.size) buffer else buffer.copyOf(read)
                JSONObject()
                    .put("dataBase64", Base64.encodeToString(chunk, Base64.NO_WRAP))
                    .put("eof", false).put("error", "").toString()
            }
        } catch (e: Exception) {
            closeStream(id)
            JSONObject().put("dataBase64", "").put("eof", true)
                .put("error", e.message ?: e.javaClass.simpleName).toString()
        }
    }

    @JvmStatic
    fun closeStream(id: String) {
        try {
            streams.remove(id)?.close()
        } catch (ignored: Exception) {
        }
    }

    @JvmStatic
    fun getCookie(site: String, session: String, url: String): String = jar(site, session).getCookie(url)

    @JvmStatic
    fun setCookie(site: String, session: String, url: String, cookie: String): Boolean =
        jar(site, session).setCookie(url, cookie)

    @JvmStatic
    fun closeSession(site: String, session: String) {
        val target = tag(site, session)
        val prefix = jarKey(site, session) + "|"
        val keys = clients.keys.filter { it.startsWith(prefix) }
        for (key in keys) {
            val httpClient = clients.remove(key) ?: continue
            for (call in httpClient.dispatcher.queuedCalls()) if (target == call.request().tag()) call.cancel()
            for (call in httpClient.dispatcher.runningCalls()) if (target == call.request().tag()) call.cancel()
        }
        jars.remove(jarKey(site, session))?.clear()
    }
}
'''
tokens = ['[63v3]', 'object PyNetBridge', 'HttpClients.defaultClient', 'fun request(', 'fun openStream(', 'fun closeSession(']
if os.path.exists(path):
    s = open(path, encoding='utf-8').read()
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: PyNetBridge.kt 已存在但缺 %r，部分应用态，拒绝覆盖' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v3] PyNetBridge.kt 已应用，跳过')
else:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'w', encoding='utf-8', newline='\n').write(KT)
    print('[63v3] PyNetBridge.kt 已应用')
PYEOF

# --- [63v3] spider.py：_Net 改走共用 OkHttp 桥，requests 只作回落 ---
python3 - "$PY_SPIDER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[63v2] FongMi Python' not in s:
    print('[63] ERROR: spider.py 缺 [63v2] 兼容层，v3 无从叠加', file=sys.stderr)
    sys.exit(1)

V3 = r'''
# [63v3] self.net 桥 HarBox 共用 OkHttp（FongMi 思路，修 py 源网卡）：
# v2 用 requests 另起网络，无 cookie 请求每请求新建 Session 丢连接池，
# 且绕过 DoH/hosts/代理规则。v3 经 PyNetBridge 走 HttpClients 共用
# 连接池，cookie 按 siteKey+session 隔离、缓存按源隔离；桥不可用或
# localhost 时回落 requests 且无条件复用同一 Session。旧 fetch/post
# 同走此路（返回同形状响应），播放与 JS 不受影响。
import uuid as _uuid
from urllib.parse import urlencode as _urlencode, urlparse as _urlparse

try:
    from java import jclass as _jclass
    _PyNetBridge = _jclass('com.undcover.freedom.pyramid.PyNetBridge')
except Exception:
    _PyNetBridge = None


class _Rsp3:
    """requests.Response 形状垫片：status_code/headers/content/text/json。"""

    def __init__(self, code, headers, content=b'', reader=None):
        self.status_code = code
        self.headers = headers or {}
        self._content = content
        self._reader = reader
        self.encoding = None
        self.raw = None

    @property
    def content(self):
        if self._reader is not None:
            chunks = []
            try:
                while True:
                    chunk = self._reader.read()
                    if chunk is None:
                        break
                    chunks.append(chunk)
            finally:
                self._reader.close()
                self._reader = None
            self._content = b''.join(chunks)
        return self._content

    @property
    def text(self):
        charset = self.encoding
        if not charset:
            ctype = ''
            for key, value in self.headers.items():
                if key.lower() == 'content-type':
                    ctype = value
                    break
            charset = 'utf-8'
            for part in ctype.split(';'):
                part = part.strip()
                if part.lower().startswith('charset='):
                    charset = part.split('=', 1)[1].strip() or 'utf-8'
        try:
            return self.content.decode(charset, 'replace')
        except Exception:
            return self.content.decode('utf-8', 'replace')

    def json(self):
        return json.loads(self.text)

    def iter_content(self, size=65536):
        if self._reader is not None:
            try:
                while True:
                    chunk = self._reader.read(size)
                    if chunk is None:
                        break
                    yield chunk
            finally:
                self._reader.close()
                self._reader = None
        else:
            data = self._content
            for i in range(0, len(data), size):
                yield data[i:i + size]

    def close(self):
        if self._reader is not None:
            self._reader.close()
            self._reader = None


class _StreamReader3:
    def __init__(self, stream_id, code, headers):
        self._id = stream_id
        self.code = code
        self.headers = headers or {}
        self.contentType = ''
        for key, value in self.headers.items():
            if key.lower() == 'content-type':
                self.contentType = value
                break

    def read(self, size=65536):
        if not self._id:
            return None
        result = json.loads(str(_PyNetBridge.readStream(self._id, int(size))))
        if result.get('error'):
            self._id = ''
            raise Exception(result['error'])
        if result.get('eof'):
            self._id = ''
            return None
        return _b64.b64decode(result.get('dataBase64') or '')

    def close(self):
        if self._id:
            try:
                _PyNetBridge.closeStream(self._id)
            except Exception:
                pass
            self._id = ''

    def __enter__(self):
        return self

    def __exit__(self, *args):
        self.close()


class _Net3(_Net):
    """self.net 共用 OkHttp 实现；session() 隔离 cookie+cache。"""

    def __init__(self, spider, session_id=''):
        _Net.__init__(self, spider)
        self._session_id = session_id
        self._key_locks = {}

    def _site(self):
        return str(getattr(self._spider, 'siteKey', None) or type(self._spider).__name__)

    def _prepare(self, url, options):
        options = options or {}
        headers = {str(k): str(v) for k, v in (options.get('headers') or {}).items()}
        if not any(k.lower() == 'user-agent' for k in headers):
            headers['User-Agent'] = _FONGMI_UA
        params = options.get('params')
        if params:
            sep = '&' if '?' in url else '?'
            url = url + sep + _urlencode(params, doseq=True)
        data = options.get('data')
        body = options.get('body')
        method = str(options.get('method') or ('POST' if (data is not None or body is not None) else 'GET')).upper()
        body_bytes = None
        if body is not None:
            if isinstance(body, (list, tuple)):
                body_bytes = bytes(body)
            elif isinstance(body, str):
                body_bytes = body.encode('utf-8')
            else:
                body_bytes = bytes(body)
        elif data is not None:
            post_type = options.get('postType')
            if post_type == 'json' or (post_type is None and isinstance(data, (dict, list))):
                body_bytes = json.dumps(data, ensure_ascii=False).encode('utf-8')
                if not any(k.lower() == 'content-type' for k in headers):
                    headers['Content-Type'] = 'application/json'
            elif post_type == 'form-data' and isinstance(data, dict):
                boundary = '----py63' + _uuid.uuid4().hex
                parts = []
                for key, value in data.items():
                    parts.append(('--%s\r\nContent-Disposition: form-data; name="%s"\r\n\r\n%s\r\n'
                                  % (boundary, key, value)).encode('utf-8'))
                parts.append(('--%s--\r\n' % boundary).encode('utf-8'))
                body_bytes = b''.join(parts)
                headers['Content-Type'] = 'multipart/form-data; boundary=' + boundary
            elif isinstance(data, dict):
                body_bytes = _urlencode(data, doseq=True).encode('utf-8')
                if not any(k.lower() == 'content-type' for k in headers):
                    headers['Content-Type'] = 'application/x-www-form-urlencoded'
            elif isinstance(data, str):
                body_bytes = data.encode('utf-8')
            else:
                body_bytes = bytes(data)
        content_type = ''
        for key, value in headers.items():
            if key.lower() == 'content-type':
                content_type = value
                break
        return {
            'url': url, 'method': method, 'headers': headers,
            'body': body_bytes, 'contentType': content_type,
            'redirect': options.get('redirect', 1) != 0,
            'cookie': bool(options.get('cookie')) or bool(self._session_id),
            'timeoutMs': int(options.get('timeout') or 15000),
            'callTimeoutMs': int(options.get('callTimeout') or 0),
        }

    def _payload(self, prepared):
        payload = {
            'url': prepared['url'], 'method': prepared['method'],
            'headers': prepared['headers'], 'contentType': prepared['contentType'],
            'redirect': prepared['redirect'], 'cookie': prepared['cookie'],
            'timeoutMs': prepared['timeoutMs'], 'callTimeoutMs': prepared['callTimeoutMs'],
        }
        if prepared['body'] is not None:
            payload['bodyBase64'] = _b64.b64encode(prepared['body']).decode('ascii')
        return json.dumps(payload, ensure_ascii=False)

    def _use_bridge(self, url):
        if _PyNetBridge is None:
            return False
        host = (_urlparse(url).hostname or '').lower()
        return host not in ('127.0.0.1', 'localhost', '::1')

    def _fallback(self, prepared, stream=False):
        # 回落 requests：无条件复用同一 Session（连接池不断），
        # cookie 只在 cookie/session 模式下由 Session 携带。
        kwargs = {
            'headers': prepared['headers'],
            'allow_redirects': prepared['redirect'],
            'verify': False,
            'stream': stream,
            'timeout': max(1, prepared['timeoutMs']) / 1000.0,
        }
        if prepared['body'] is not None:
            kwargs['data'] = prepared['body']
        rsp = self._session.request(prepared['method'], prepared['url'], **kwargs)
        if stream:
            return rsp
        return _Rsp3(rsp.status_code, dict(rsp.headers), rsp.content)

    def _request(self, url, options, stream=False):
        prepared = self._prepare(url, options)
        if not self._use_bridge(prepared['url']):
            return self._fallback(prepared, stream=stream)
        if stream:
            result = json.loads(str(_PyNetBridge.openStream(
                self._site(), self._session_id, self._payload(prepared))))
            if result.get('error'):
                raise Exception(result['error'])
            reader = _StreamReader3(result.get('id') or '', result.get('code') or 0,
                                     result.get('headers') or {})
            return _Rsp3(reader.code, reader.headers, reader=reader)
        result = json.loads(str(_PyNetBridge.request(
            self._site(), self._session_id, self._payload(prepared))))
        if result.get('error'):
            raise Exception(result['error'])
        return _Rsp3(result.get('code') or 0, result.get('headers') or {},
                     _b64.b64decode(result.get('contentBase64') or ''))

    def openStream(self, url, options=None):
        prepared = self._prepare(url, options)
        if not self._use_bridge(prepared['url']):
            return _StreamReader(self._fallback(prepared, stream=True))
        result = json.loads(str(_PyNetBridge.openStream(
            self._site(), self._session_id, self._payload(prepared))))
        if result.get('error'):
            raise Exception(result['error'])
        return _StreamReader3(result.get('id') or '', result.get('code') or 0,
                              result.get('headers') or {})

    def getCookie(self, url):
        if _PyNetBridge is not None:
            return str(_PyNetBridge.getCookie(self._site(), self._session_id, url))
        return _Net.getCookie(self, url)

    def setCookie(self, url, cookie):
        if _PyNetBridge is not None:
            return bool(_PyNetBridge.setCookie(self._site(), self._session_id, url, cookie))
        return _Net.setCookie(self, url, cookie)

    def session(self):
        return _Net3(self._spider, _uuid.uuid4().hex)

    def close(self):
        self._closed = True
        if _PyNetBridge is not None:
            try:
                _PyNetBridge.closeSession(self._site(), self._session_id)
            except Exception:
                pass
        self._session.close()

    def cached(self, key, options, loader):
        # 同 key 并发合并载入（FongMi 语义），其余 TTL/stale/persist 同 v2。
        options = options or {}
        if not options.get('ttl'):
            return loader()
        with self._lock:
            key_lock = self._key_locks.get(key)
            if key_lock is None:
                key_lock = _threading.Lock()
                self._key_locks[key] = key_lock
        with key_lock:
            return _Net.cached(self, key, options, loader)


def _spider_net3(self):
    net = self.__dict__.get('_compat_net3')
    if net is None:
        net = _Net3(self)
        self.__dict__['_compat_net3'] = net
    return net


def _spider_fetch3(self, url, headers=None, cookies=None, params=None, timeout=15,
                   verify=True, stream=False, allow_redirects=True):
    hdrs = dict(headers or {})
    if cookies:
        hdrs['Cookie'] = '; '.join('%s=%s' % (k, v) for k, v in cookies.items())
    options = {'headers': hdrs, 'params': params, 'timeout': int(timeout * 1000),
               'redirect': 1 if allow_redirects else 0}
    rsp = self.net._request(url, options, stream=stream)
    if isinstance(rsp, _Rsp3):
        rsp.encoding = 'utf-8'
    return rsp


def _spider_post3(self, url, data=None, headers=None, cookies=None, params=None,
                  json=None, timeout=15, verify=True, stream=False, allow_redirects=True):
    hdrs = dict(headers or {})
    if cookies:
        hdrs['Cookie'] = '; '.join('%s=%s' % (k, v) for k, v in cookies.items())
    options = {'method': 'POST', 'headers': hdrs, 'params': params,
               'timeout': int(timeout * 1000),
               'redirect': 1 if allow_redirects else 0}
    if json is not None:
        options['data'] = json
        options['postType'] = 'json'
    elif data is not None:
        options['data'] = data
    rsp = self.net._request(url, options, stream=stream)
    if isinstance(rsp, _Rsp3):
        rsp.encoding = 'utf-8'
    return rsp


def _spider_post_json3(self, url, json, headers=None, cookies=None):
    return _spider_post3(self, url, headers=headers, cookies=cookies, json=json)


Spider.net = property(_spider_net3)
Spider.fetch = _spider_fetch3
Spider.post = _spider_post3
Spider.postJson = _spider_post_json3
'''
tokens = ['[63v3] self.net 桥', 'class _Net3', 'PyNetBridge', 'Spider.net = property(_spider_net3)']
if '[63v3] self.net 桥' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: spider.py 已有 [63v3] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v3] spider.py 共用 OkHttp 已应用，跳过')
else:
    s = s.rstrip('\n') + '\n' + V3
    print('[63v3] spider.py 共用 OkHttp 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

# --- [63v4] net.stream 真串流：直播 proxy 不再收齐 bytes 才交付 ---
# 根因：v2/v3 的 net.stream 把生成器/上游响应全部收齐 join 成 bytes 才返回，
# PythonSpider.getStream 也只认 bytes/str。FongMi 语义是生成器在播放器读时
# 才执行、原样转送边读边给；直播是连续流，收齐永远等不到尾，表现为卡死
# 低速。v4 三处一起改：spider.py stream 返回懒读对象（生成器不预消费、
# URL 转送走 openStream 分块）、PythonSpider 把带 read 的对象桥成
# InputStream 边读边给 NanoHTTPD、RemoteServer 非 m3u8 不再预读首字节
# 挡住响应头。proxy params 里的请求头补 Title-Case 别名（NanoHTTPD
# 头名小写，脚本按 Range/User-Agent 取时不落空）。
REMOTE_SERVER="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/server/RemoteServer.kt"
[ -f "$REMOTE_SERVER" ] || die "缺文件：$REMOTE_SERVER"

python3 - "$PY_SPIDER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[63v3] self.net 桥' not in s:
    print('[63] ERROR: spider.py 缺 [63v3]，v4 无从叠加', file=sys.stderr)
    sys.exit(1)
V4 = r'''

# [63v4] net.stream 真串流（FongMi 语义：生成器在播放器读时才执行）：
# v2/v3 收齐 join 成 bytes 才交付，直播连续流等不到尾就卡死。
# stream(url) 原样转送走 openStream 分块读；stream(generator) 懒迭代，
# read(size) 才拉下一块。返回对象带 code/contentType/headers，
# 并兼容旧 dict 取法 result['code'] / result['stream']。
class _ProxyStream4:
    def __init__(self, reader=None, iterator=None, code=200, content_type='', headers=None):
        self._reader = reader
        self._iterator = iterator
        self._buffer = b''
        self._closed = False
        self.code = getattr(reader, 'code', code) if reader is not None else code
        self.contentType = getattr(reader, 'contentType', content_type) if reader is not None else content_type
        self.headers = getattr(reader, 'headers', headers) if reader is not None else (headers or {})

    def __getitem__(self, key):
        if key == 'stream':
            return self
        if key == 'code':
            return self.code
        if key == 'contentType':
            return self.contentType
        if key == 'headers':
            return self.headers
        raise KeyError(key)

    def _pull(self):
        if self._reader is not None:
            chunk = self._reader.read(65536)
        elif self._iterator is not None:
            try:
                chunk = next(self._iterator)
            except StopIteration:
                chunk = None
        else:
            chunk = None
        if chunk is None:
            return False
        if isinstance(chunk, str):
            chunk = chunk.encode('utf-8')
        else:
            chunk = bytes(chunk)
        if not chunk:
            return self._pull()
        self._buffer += chunk
        return True

    def read(self, size=65536):
        if self._closed:
            return None
        size = int(size) if size else 65536
        while not self._buffer:
            if not self._pull():
                return None
        chunk = self._buffer[:size]
        self._buffer = self._buffer[size:]
        return chunk

    def close(self):
        if self._closed:
            return
        self._closed = True
        if self._reader is not None:
            try:
                self._reader.close()
            except Exception:
                pass
        close = getattr(self._iterator, 'close', None)
        if close is not None:
            try:
                close()
            except Exception:
                pass

    def __enter__(self):
        return self

    def __exit__(self, *args):
        self.close()


def _net_stream4(self, arg, options=None):
    if isinstance(arg, str):
        return _ProxyStream4(reader=self.openStream(arg, options))
    if isinstance(arg, (bytes, bytearray, memoryview)):
        return _ProxyStream4(iterator=iter([bytes(arg)]))
    return _ProxyStream4(iterator=iter(arg))


_HEADER_ALIASES4 = {
    'range': 'Range', 'user-agent': 'User-Agent', 'referer': 'Referer',
    'origin': 'Origin', 'cookie': 'Cookie', 'accept': 'Accept',
    'accept-language': 'Accept-Language', 'host': 'Host',
}


def _spider_local_proxy4(self, param):
    # NanoHTTPD 请求头名小写（range/user-agent），脚本常按 Title-Case 取；
    # 补别名不覆盖已有键，Range 等转发头不落空。
    if isinstance(param, dict):
        param = dict(param)
        for lower, title in _HEADER_ALIASES4.items():
            if lower in param and title not in param:
                param[title] = param[lower]
    if type(self).proxy is not Spider.proxy:
        result = self.proxy(param)
    else:
        result = Spider._local_proxy_base(self, param)
    # 第三格直接给生成器/迭代器时包装成懒读对象，播放器读时才执行。
    if isinstance(result, (list, tuple)) and len(result) >= 3:
        body = result[2]
        if hasattr(body, '__next__') and not hasattr(body, 'read'):
            result = list(result)
            result[2] = _ProxyStream4(iterator=body)
    return result


Spider._local_proxy_base = Spider.localProxy
_Net.stream = _net_stream4
Spider.localProxy = _spider_local_proxy4
'''
tokens = ['[63v4] net.stream 真串流', 'class _ProxyStream4', '_Net.stream = _net_stream4',
          'Spider.localProxy = _spider_local_proxy4']
if '[63v4] net.stream 真串流' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: spider.py 已有 [63v4] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v4] spider.py 真串流已应用，跳过')
else:
    s = s.rstrip('\n') + '\n' + V4
    print('[63v4] spider.py 真串流已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$PY_KT" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v4]', 'PyProxyInputStream']  # [63v6] read 判定认 hasAttr 旧形/containsKey 新形，v6 统一修复
if '[63v4]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: PythonSpider.kt 已有 [63v4] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v4] PythonSpider.kt 真串流已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
import_anchor = 'import java.io.ByteArrayInputStream\n'
if s.count(import_anchor) != 1:
    print('[63] ERROR: PythonSpider.kt import 锚点出现 %d 次，应为 1' % s.count(import_anchor), file=sys.stderr)
    sys.exit(1)
s = s.replace(import_anchor, import_anchor + 'import java.io.IOException\nimport java.io.InputStream\n')
old = '''    private fun getStream(o: PyObject?, base64: Boolean): ByteArrayInputStream {
        if (o == null) return ByteArrayInputStream(ByteArray(0))
        val typeStr = o.type().toString()
        if (typeStr.contains("bytes")) return ByteArrayInputStream(o.toJava(ByteArray::class.java))
        var content = o.toString()
        if (base64 && content.contains("base64,")) {
            content = RegexUtils.getPattern("base64,").split(content)[1]
        }
        return ByteArrayInputStream(if (base64) decode(content) else content.toByteArray(Charset.defaultCharset()))
    }
'''
new = '''    // [63v4] proxy 第三格真串流：带 read 的对象（net.stream 懒读对象/
    // 生成器包装）桥成 InputStream 边读边给，不再收齐 bytes 才交付，
    // 直播连续流才不会等尾卡死。dict 形状取 stream 格兼容旧写法。
    private fun getStream(o: PyObject?, base64: Boolean): InputStream {
        if (o == null) return ByteArrayInputStream(ByteArray(0))
        val typeStr = o.type().toString()
        if (typeStr.contains("bytes") || typeStr.contains("bytearray")) return ByteArrayInputStream(o.toJava(ByteArray::class.java))
        if (typeStr.contains("dict")) {
            for ((key, value) in o.asMap()) {
                if (key.toString() == "stream") return getStream(value, false)
            }
        }
        if (o.containsKey("read")) return PyProxyInputStream(o) // [63v6] Chaquopy PyObject 无 hasAttr，containsKey 即 hasattr 等价
        var content = o.toString()
        if (base64 && content.contains("base64,")) {
            content = RegexUtils.getPattern("base64,").split(content)[1]
        }
        return ByteArrayInputStream(if (base64) decode(content) else content.toByteArray(Charset.defaultCharset()))
    }

    private class PyProxyInputStream(private val stream: PyObject) : InputStream() {
        private var closed = false
        private var pending = ByteArray(0)
        private var pendingPos = 0
        private val single = ByteArray(1)

        override fun read(): Int {
            val count = read(single, 0, 1)
            return if (count < 0) -1 else single[0].toInt() and 0xFF
        }

        override fun read(b: ByteArray, off: Int, len: Int): Int {
            if (len == 0) return 0
            if (closed) return -1
            while (pendingPos >= pending.size) {
                val chunk = try {
                    stream.callAttr("read", len)
                } catch (e: Exception) {
                    throw IOException(e)
                } ?: return -1
                pending = try {
                    chunk.toJava(ByteArray::class.java)
                } catch (e: Exception) {
                    if (chunk.type().toString().contains("str")) {
                        chunk.toString().toByteArray(Charsets.UTF_8)
                    } else {
                        throw IOException(e)
                    }
                }
                pendingPos = 0
            }
            val count = minOf(len, pending.size - pendingPos)
            System.arraycopy(pending, pendingPos, b, off, count)
            pendingPos += count
            return count
        }

        override fun close() {
            if (closed) return
            closed = true
            try {
                stream.callAttr("close")
            } catch (ignored: Exception) {
            }
        }
    }
'''
if s.count(old) != 1:
    print('[63] ERROR: PythonSpider.kt getStream 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
print('[63v4] PythonSpider.kt 真串流已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$REMOTE_SERVER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v4]', 'val probe = if (body != null && m3u8)']
if '[63v4]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: RemoteServer.kt 已有 [63v4] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v4] RemoteServer.kt 已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = '''            val probe = if (body != null) PushbackInputStream(body, 1) else null
            val firstByte = try {
                probe?.read() ?: -1
            } catch (th: Throwable) {
                -1
            }
            val m3u8 = ProxyResponsePolicy.isM3u8Mime(mime)
            val status = ProxyResponsePolicy.effectiveStatus(code, mime, firstByte)
            if (status != code) {
                AppLog.e("echo-proxy-m3u8 empty body code=$code url=" + url.orEmpty().takeLast(80))
                return NanoHTTPD.newFixedLengthResponse(nanoStatus(status), NanoHTTPD.MIME_PLAINTEXT, "empty m3u8")
            }
            if (firstByte >= 0) probe?.unread(firstByte)
            val stream = if (probe != null && m3u8) ProxyBodyStream(probe, url) else probe
'''
new = '''            // [63v4] 只有 m3u8 需要预读首字节判空；直播/分片真串流
            // 不预读，响应头先行、边读边给，不挡首字节。
            val m3u8 = ProxyResponsePolicy.isM3u8Mime(mime)
            val probe = if (body != null && m3u8) PushbackInputStream(body, 1) else null
            val firstByte = if (m3u8) {
                try {
                    probe?.read() ?: -1
                } catch (th: Throwable) {
                    -1
                }
            } else {
                0
            }
            val status = ProxyResponsePolicy.effectiveStatus(code, mime, firstByte)
            if (status != code) {
                AppLog.e("echo-proxy-m3u8 empty body code=$code url=" + url.orEmpty().takeLast(80))
                return NanoHTTPD.newFixedLengthResponse(nanoStatus(status), NanoHTTPD.MIME_PLAINTEXT, "empty m3u8")
            }
            if (m3u8 && firstByte >= 0) probe?.unread(firstByte)
            val stream = if (probe != null) ProxyBodyStream(probe, url) else body
'''
if s.count(old) != 1:
    print('[63] ERROR: RemoteServer.kt getProxy 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
print('[63v4] RemoteServer.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

# --- [63v5] 网络层三件：播放专用连接池隔离 + 播放超时 30 秒 + py 桥攒块 ---
# 审计结论（用户 2026-12-15 定修三件，不影响爬虫/图片/JS）：
# 1) ItvClient 由 defaultClient.newBuilder() 派生，与爬虫/图片/JS/py
#    共用连接池与 Dispatcher（maxRequestsPerHost=10 一起挤），FongMi
#    player 独立池。修：播放独占 ConnectionPool + Dispatcher 单例。
# 2) 播放 client 继承共用 client 的 connect/read/write 10 秒，FongMi
#    30 秒。修：ItvClient 与 MediaSources 回落 client 均 30 秒；
#    default/noRedirect（爬虫/JS/py/图片/弹幕/字幕）超时一律不动。
# 3) py 桥每块 base64+JSON+多拷贝且不攒块：NanoHTTPD 小读（约 8KB）
#    一路穿到桥，每 8KB 一次跨语言调用+base64+JSON，_ProxyStream4
#    还用 bytes +=/切片反复拷贝整缓冲。修：桥首读阻塞、其后只填
#    已到达数据攒到 256KB（不为凑满等下一包，直播不加延迟），
#    reader 内缓冲切片服务小读，proxy 流整块持有+偏移，Kotlin 侧
#    一次向 Python 要 256KB。base64+JSON 仍在，但每 256KB 一次。
# 落点评估：63 已是 build.yml 末位网络层脚本（JS/py 超时、py 兼容层、
# 共用 OkHttp、真串流都在此），播放池同属网络层，按同类改原脚本加
# v5，不新建设号；63 之后无其他脚本，不存在下游锚点被改坏。
HTTP_CLIENTS="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/net/HttpClients.kt"
MEDIA_SOURCES="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/player/engine/MediaSources.kt"
[ -f "$HTTP_CLIENTS" ] || die "缺文件：$HTTP_CLIENTS"
[ -f "$MEDIA_SOURCES" ] || die "缺文件：$MEDIA_SOURCES"

python3 - "$HTTP_CLIENTS" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v5]', 'playerConnectionPool', 'playerDispatcher',
          'connectTimeout(PLAYER_TIMEOUT_SECONDS', 'readTimeout(PLAYER_TIMEOUT_SECONDS',
          'writeTimeout(PLAYER_TIMEOUT_SECONDS']
if '[63v5]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: HttpClients.kt 已有 [63v5] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v5] HttpClients.kt 播放专用池已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = 'import okhttp3.Cache\n'
new = 'import okhttp3.Cache\nimport okhttp3.ConnectionPool\nimport okhttp3.Dispatcher\n'
if s.count(old) != 1:
    print('[63] ERROR: HttpClients.kt import 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '    const val DEFAULT_MILLISECONDS = 10000L\n'
new = '''    const val DEFAULT_MILLISECONDS = 10000L

    // [63v5] 播放专用连接池/Dispatcher/超时（FongMi player 独立池口径）：
    // ItvClient 原由 defaultClient.newBuilder() 派生，共享连接池与
    // Dispatcher，播放分片与爬虫/图片/JS 请求互相挤占；且继承共用
    // client 的 10 秒超时。现播放独占池与 Dispatcher，connect/read/
    // write 30 秒；default/noRedirect 一律不动。池与 Dispatcher 做
    // 单例复用，init 重跑不丢暖连接、不泄漏旧池。
    private const val PLAYER_TIMEOUT_SECONDS = 30L

    private val playerConnectionPool: ConnectionPool by lazy {
        ConnectionPool(16, 5, TimeUnit.MINUTES)
    }

    private val playerDispatcher: Dispatcher by lazy {
        Dispatcher().apply {
            maxRequests = 32
            maxRequestsPerHost = 16
        }
    }
'''
if s.count(old) != 1:
    print('[63] ERROR: HttpClients.kt DEFAULT_MILLISECONDS 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '''        builder.retryOnConnectionFailure(true)
        builder.followRedirects(true)
        builder.followSslRedirects(true)
'''
new = '''        builder.retryOnConnectionFailure(true)
        builder.followRedirects(true)
        builder.followSslRedirects(true)
        builder.connectionPool(playerConnectionPool)
        builder.dispatcher(playerDispatcher)
        builder.connectTimeout(PLAYER_TIMEOUT_SECONDS, TimeUnit.SECONDS)
        builder.readTimeout(PLAYER_TIMEOUT_SECONDS, TimeUnit.SECONDS)
        builder.writeTimeout(PLAYER_TIMEOUT_SECONDS, TimeUnit.SECONDS)
'''
if s.count(old) != 1:
    print('[63] ERROR: HttpClients.kt initExoOkHttpClient 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: HttpClients.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v5] HttpClients.kt 播放专用池已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$MEDIA_SOURCES" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v5]', 'connectTimeout(30, TimeUnit.SECONDS)',
          'readTimeout(30, TimeUnit.SECONDS)', 'writeTimeout(30, TimeUnit.SECONDS)']
if '[63v5]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: MediaSources.kt 已有 [63v5] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v5] MediaSources.kt 回落 client 已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = 'import java.util.concurrent.atomic.AtomicBoolean\n'
new = 'import java.util.concurrent.TimeUnit\nimport java.util.concurrent.atomic.AtomicBoolean\n'
if s.count(old) != 1:
    print('[63] ERROR: MediaSources.kt import 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '            val INSTANCE: OkHttpClient = OkHttpClient.Builder().build()\n'
new = '''            // [63v5] ItvClient 未就绪时的播放回落 client 同步 30 秒超时
            // （自身 Builder 本就独占连接池/Dispatcher，不与共用池挤）。
            val INSTANCE: OkHttpClient = OkHttpClient.Builder()
                .connectTimeout(30, TimeUnit.SECONDS)
                .readTimeout(30, TimeUnit.SECONDS)
                .writeTimeout(30, TimeUnit.SECONDS)
                .build()
'''
if s.count(old) != 1:
    print('[63] ERROR: MediaSources.kt FallbackClient 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: MediaSources.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v5] MediaSources.kt 回落 client 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$PY_NET_KT" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v5]', 'input.available()', 'Base64.encodeToString(buffer, 0, read']
if '[63v5]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: PyNetBridge.kt 已有 [63v5] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v5] PyNetBridge.kt 攒块已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
if '[63v3]' not in s:
    print('[63] ERROR: PyNetBridge.kt 缺 [63v3]，v5 无从叠加', file=sys.stderr)
    sys.exit(1)
old = '''            val input: InputStream = response.body.byteStream()
            val buffer = ByteArray(if (size > 0) size else 65536)
            val read = input.read(buffer)
            if (read < 0) {
                closeStream(id)
                JSONObject().put("dataBase64", "").put("eof", true).put("error", "").toString()
            } else {
                val chunk = if (read == buffer.size) buffer else buffer.copyOf(read)
                JSONObject()
                    .put("dataBase64", Base64.encodeToString(chunk, Base64.NO_WRAP))
                    .put("eof", false).put("error", "").toString()
            }
'''
new = '''            // [63v5] 攒块：首读阻塞等数据，其后只把已到达（available>0）
            // 的数据继续填满本块，不为凑满而等下一包，直播不加延迟；
            // 块放大到至少 256KB，base64+JSON+跨语言调用次数随之大降。
            // 返回块可大于 size，唯一调用方 spider.py reader 内缓冲切片。
            // encodeToString 带 offset/len，省掉 copyOf 一次拷贝。
            val input: InputStream = response.body.byteStream()
            val capacity = maxOf(if (size > 0) size else 65536, 262144)
            val buffer = ByteArray(capacity)
            var read = input.read(buffer)
            if (read == 0) read = input.read(buffer)
            if (read < 0) {
                closeStream(id)
                JSONObject().put("dataBase64", "").put("eof", true).put("error", "").toString()
            } else {
                while (read < capacity) {
                    val ready = try {
                        input.available()
                    } catch (ignored: Exception) {
                        0
                    }
                    if (ready <= 0) break
                    val more = input.read(buffer, read, minOf(ready, capacity - read))
                    if (more <= 0) break
                    read += more
                }
                JSONObject()
                    .put("dataBase64", Base64.encodeToString(buffer, 0, read, Base64.NO_WRAP))
                    .put("eof", false).put("error", "").toString()
            }
'''
if s.count(old) != 1:
    print('[63] ERROR: PyNetBridge.kt readStream 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: PyNetBridge.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v5] PyNetBridge.kt 攒块已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$PY_SPIDER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
addition = '''

# [63v5] py 桥攒块减拷贝：reader 内缓冲一次向桥要 256KB，小读从
# 缓冲切片给（桥调用/base64/JSON 次数大降）；缓冲空才向桥拉、拉到
# 多少给多少不凑满等待，直播不加延迟。proxy 流整块持有+偏移切片，
# 不再 bytes += 反复拷贝整缓冲。语义与 v4 一致：read 可短读、
# EOF 返回 None、close 透传、dict 取法不变。
_BRIDGE_CHUNK5 = 262144


def _stream_reader_read5(self, size=65536):
    size = int(size) if size else 65536
    buf = getattr(self, '_buf5', None)
    if buf is None:
        buf = self._buf5 = bytearray()
        self._pos5 = 0
        self._eof5 = False
    while self._pos5 >= len(buf) and not self._eof5:
        if not self._id:
            self._eof5 = True
            break
        fetch = min(max(size, _BRIDGE_CHUNK5), 1048576)
        result = json.loads(str(_PyNetBridge.readStream(self._id, fetch)))
        if result.get('error'):
            self._id = ''
            self._eof5 = True
            raise Exception(result['error'])
        data = result.get('dataBase64') or ''
        if data:
            del buf[:]
            self._pos5 = 0
            buf += _b64.b64decode(data)
        if result.get('eof'):
            self._id = ''
            self._eof5 = True
        elif not data:
            break
    if self._pos5 >= len(buf):
        return None
    end = min(len(buf), self._pos5 + size)
    chunk = bytes(buf[self._pos5:end])
    self._pos5 = end
    if self._pos5 >= len(buf):
        del buf[:]
        self._pos5 = 0
    return chunk


def _stream_reader_close5(self):
    buf = getattr(self, '_buf5', None)
    if buf is not None:
        del buf[:]
        self._pos5 = 0
        self._eof5 = True
    if self._id:
        try:
            _PyNetBridge.closeStream(self._id)
        except Exception:
            pass
        self._id = ''


_StreamReader3.read = _stream_reader_read5
_StreamReader3.close = _stream_reader_close5


class _ProxyStream5:
    def __init__(self, reader=None, iterator=None, code=200, content_type='', headers=None):
        self._reader = reader
        self._iterator = iterator
        self._chunk = b''
        self._pos = 0
        self._closed = False
        self.code = getattr(reader, 'code', code) if reader is not None else code
        self.contentType = getattr(reader, 'contentType', content_type) if reader is not None else content_type
        self.headers = getattr(reader, 'headers', headers) if reader is not None else (headers or {})

    def __getitem__(self, key):
        if key == 'stream':
            return self
        if key == 'code':
            return self.code
        if key == 'contentType':
            return self.contentType
        if key == 'headers':
            return self.headers
        raise KeyError(key)

    def _pull(self):
        while True:
            if self._reader is not None:
                chunk = self._reader.read(_BRIDGE_CHUNK5)
            elif self._iterator is not None:
                try:
                    chunk = next(self._iterator)
                except StopIteration:
                    chunk = None
            else:
                chunk = None
            if chunk is None:
                return False
            if isinstance(chunk, str):
                chunk = chunk.encode('utf-8')
            elif not isinstance(chunk, bytes):
                chunk = bytes(chunk)
            if chunk:
                self._chunk = chunk
                self._pos = 0
                return True

    def read(self, size=65536):
        if self._closed:
            return None
        size = int(size) if size else 65536
        while self._pos >= len(self._chunk):
            if not self._pull():
                return None
        end = min(len(self._chunk), self._pos + size)
        chunk = self._chunk[self._pos:end]
        self._pos = end
        if self._pos >= len(self._chunk):
            self._chunk = b''
            self._pos = 0
        return chunk

    def close(self):
        if self._closed:
            return
        self._closed = True
        if self._reader is not None:
            try:
                self._reader.close()
            except Exception:
                pass
        close = getattr(self._iterator, 'close', None)
        if close is not None:
            try:
                close()
            except Exception:
                pass

    def __enter__(self):
        return self

    def __exit__(self, *args):
        self.close()


_ProxyStream4 = _ProxyStream5
'''
tokens = ['[63v5] py 桥攒块减拷贝', '_BRIDGE_CHUNK5 = 262144',
          '_StreamReader3.read = _stream_reader_read5', '_ProxyStream4 = _ProxyStream5']
if '[63v5] py 桥攒块减拷贝' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: spider.py 已有 [63v5] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v5] spider.py 攒块已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
if '[63v4] net.stream 真串流' not in s:
    print('[63] ERROR: spider.py 缺 [63v4]，v5 无从叠加', file=sys.stderr)
    sys.exit(1)
if 'class _StreamReader3' not in s or 'class _ProxyStream4' not in s:
    print('[63] ERROR: spider.py 缺 _StreamReader3/_ProxyStream4，v5 无从叠加', file=sys.stderr)
    sys.exit(1)
s = s.rstrip('\n') + '\n' + addition
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: spider.py 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v5] spider.py 攒块已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$PY_KT" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v5]', 'stream.callAttr("read", maxOf(len, 262144))']
if '[63v5]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: PythonSpider.kt 已有 [63v5] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v5] PythonSpider.kt 攒块已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
if '[63v4]' not in s:
    print('[63] ERROR: PythonSpider.kt 缺 [63v4]，v5 无从叠加', file=sys.stderr)
    sys.exit(1)
old = '''                val chunk = try {
                    stream.callAttr("read", len)
'''
new = '''                val chunk = try {
                    // [63v5] 一次向 Python 要 256KB 攒块，pending 缓冲
                    // 服务 NanoHTTPD 小读，跨语言调用次数大降。
                    stream.callAttr("read", maxOf(len, 262144))
'''
if s.count(old) != 1:
    print('[63] ERROR: PythonSpider.kt PyProxyInputStream 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: PythonSpider.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v5] PythonSpider.kt 攒块已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

# --- [63v6] 构建红修复：PyObject.hasAttr 不存在 ---
# CI 真实日志 PythonSpider.kt:202 Unresolved reference 'hasAttr'。
# Chaquopy PyObject 的 hasattr 等价方法是 containsKey（Map 接口），
# v4 生成代码误用了 Python 风格 hasAttr。新鲜树 v4 已直接生成
# containsKey，本块只修复 v4/v5 已应用树的旧行；两形皆无或多处
# 出现即部分应用态，exit 1 大声失败。
python3 - "$PY_KT" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
old = 'if (o.hasAttr("read")) return PyProxyInputStream(o)'
new = 'if (o.containsKey("read")) return PyProxyInputStream(o) // [63v6] Chaquopy PyObject 无 hasAttr，containsKey 即 hasattr 等价'
if s.count(old) == 1 and 'containsKey("read")' not in s:
    s = s.replace(old, new)
    print('[63v6] PythonSpider.kt hasAttr->containsKey 已修复')
elif old not in s and s.count('containsKey("read")') == 1:
    print('[63v6] PythonSpider.kt containsKey 已应用，跳过')
else:
    print('[63] ERROR: PythonSpider.kt read 判定旧形 %d 处/新形 %d 处，应为其一恰 1 处' % (s.count(old), s.count('containsKey("read")')), file=sys.stderr)
    sys.exit(1)
if '.hasAttr(' in s:
    print('[63] ERROR: PythonSpider.kt 仍残留 .hasAttr(', file=sys.stderr)
    sys.exit(1)
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF


# --- [63v7] 直播链六件（用户 2026-12-16 定修：有些直播站不能看、
# FongMi 秒放）---
# ①直播 proxy:// 替换（txt/m3u 放行 + 入库 checkReplaceProxy，与点播同口径）
# ②go=live 全头透传（白名单丢 Authorization/X-Token 等自定义头）+
#   主清单 query token 带相对分片 + Set-Cookie 并入传播 + 不二次解码
# ③go=bom 单 GET 带头（原无头双 GET 消耗一次性签名 token）
# ④格式嗅探回落（/live/*.flv|ts 不再误判 HLS；判错双向各重试一次）
# ⑤换台倒计时（单源起播/缓冲不自动跳台；档位 30-55 秒不摆设）
# ⑥默认 UA + 播放 CookieJar（不再吃 okhttp UA；manifest Set-Cookie
#   回带分片，显式 Cookie 种子注入防 jar 覆盖）
# 落 63 末位不新建设号；点播自动换线独立链不动，爬虫链不动。
TXT_SUBSCRIBE="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/util/live/TxtSubscribe.kt"
API_CONFIG="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/api/ApiConfig.kt"
STREAM_PROXY="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/net/StreamProxy.kt"
PROXY_ENTRY="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/api/ProxyEntry.kt"
PLAYER_ENGINE="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/player/engine/PlayerEngine.kt"
OKHTTP_DS="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/player/core/OkHttpDataSource.kt"
LIVE_PLAY="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/ui/LivePlayActivity.kt"
for f in "$TXT_SUBSCRIBE" "$API_CONFIG" "$STREAM_PROXY" "$PROXY_ENTRY" "$PLAYER_ENGINE" "$OKHTTP_DS" "$LIVE_PLAY"; do
  [ -f "$f" ] || die "缺文件：$f"
done

python3 - "$TXT_SUBSCRIBE" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v7]', 'url.startsWith("proxy://")']
if '[63v7]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: TxtSubscribe.kt 已有 [63v7] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v7] TxtSubscribe.kt 已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = '        return !url.isEmpty() && (url.startsWith("http") || url.startsWith("rtp") || url.startsWith("rtsp") || url.startsWith("rtmp"))\n'
new = '        return !url.isEmpty() && (url.startsWith("proxy://") || url.startsWith("http") || url.startsWith("rtp") || url.startsWith("rtsp") || url.startsWith("rtmp")) // [63v7] 直播 proxy:// 频道放行，入库时统一替换\n'
if s.count(old) != 1:
    print('[63] ERROR: TxtSubscribe.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: TxtSubscribe.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v7] TxtSubscribe.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$API_CONFIG" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v7]', 'checkReplaceProxy(splitText[0]', '"30s", "35s"', '30 + KV.get(KVKeys.LIVE_CONNECT_TIMEOUT']
if '[63v7]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: ApiConfig.kt 已有 [63v7] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v7] ApiConfig.kt 已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = '                    sourceUrls.add(splitText[0])\n'
new = "                    sourceUrls.add(DefaultConfig.checkReplaceProxy(splitText[0].trim { it <= ' ' })) // [63v7] 直播频道 proxy:// 与点播同口径替换\n"
if s.count(old) != 1:
    print('[63] ERROR: ApiConfig.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '        val timeoutItems = ArrayList(listOf("5s", "10s", "15s", "20s", "25s", "30s"))\n'
new = '        val timeoutItems = ArrayList(listOf("30s", "35s", "40s", "45s", "50s", "55s")) // [63v7] 超时换源档位 30 秒起，慢源给足时间且档位不摆设\n'
if s.count(old) != 1:
    print('[63] ERROR: ApiConfig.kt 锚点2出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '        get() = (KV.get(KVKeys.LIVE_CONNECT_TIMEOUT, 1) + 1) * 5\n'
new = '        get() = 30 + KV.get(KVKeys.LIVE_CONNECT_TIMEOUT, 1) * 5 // [63v7] 与档位表同步 30-55 秒\n'
if s.count(old) != 1:
    print('[63] ERROR: ApiConfig.kt 锚点3出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: ApiConfig.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v7] ApiConfig.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$STREAM_PROXY" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v7]', 'collectHeaders', 'decodeProxyUrl', 'headerQuery(params, sameHost', 'Set-Cookie', 'seedPlayerCookies']
if '[63v7]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: StreamProxy.kt 已有 [63v7] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v7] StreamProxy.kt 已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = 'import com.github.avbox.osc.util.AppLog\n'
new = 'import com.github.avbox.osc.util.AppLog\nimport com.github.avbox.osc.util.HeaderGuard\n'
if s.count(old) != 1:
    print('[63] ERROR: StreamProxy.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = 'import java.nio.charset.Charset\n'
new = ''
if s.count(old) != 1:
    print('[63] ERROR: StreamProxy.kt 锚点2出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = 'import okhttp3.HttpUrl\n'
new = 'import okhttp3.HttpUrl\nimport okhttp3.HttpUrl.Companion.toHttpUrlOrNull\n'
if s.count(old) != 1:
    print('[63] ERROR: StreamProxy.kt 锚点3出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '            var url = params["url"]\n            val type = params["type"]\n            url = URLDecoder.decode(url, "UTF-8")\n'
new = '            val url = decodeProxyUrl(params["url"]) // [63v7] 不二次解码\n            val type = params["type"]\n'
if s.count(old) != 1:
    print('[63] ERROR: StreamProxy.kt 锚点4出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '                        val respContent = response.body.string()\n                        val finalUrl = response.request.url.toString()\n                        val m3u8Content = processM3u8Content(respContent, finalUrl, params)\n'
new = '                        val respContent = response.body.string()\n                        val finalUrl = response.request.url.toString()\n                        // [63v7] 主清单 Set-Cookie 并入传播参数，分片带 cookie 鉴权\n                        val effectiveParams = params.toMutableMap()\n                        val setCookie = response.headers("Set-Cookie")\n                            .map { it.substringBefore(\';\').trim() }\n                            .filter { it.contains(\'=\') }\n                            .joinToString("; ")\n                        if (setCookie.isNotEmpty() && effectiveParams["cookie"].isNullOrEmpty() && effectiveParams["Cookie"].isNullOrEmpty()) {\n                            effectiveParams["cookie"] = setCookie\n                        }\n                        val m3u8Content = processM3u8Content(respContent, finalUrl, effectiveParams)\n'
if s.count(old) != 1:
    print('[63] ERROR: StreamProxy.kt 锚点5出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '            var url = params["url"]\n            url = URLDecoder.decode(url, "UTF-8")\n\n            val client = requireNotNull(HttpClients.itvClient()) { "itv client not initialized" }\n            val redirectUrl = redirectedUrl(url)\n\n            val request = Request.Builder().url(redirectUrl).build()\n'
new = '            val url = decodeProxyUrl(params["url"]) // [63v7] 不二次解码\n\n            val client = requireNotNull(HttpClients.itvClient()) { "itv client not initialized" }\n            // [63v7] 单 GET 带头，OkHttp 自跟重定向；原无头双 GET\n            // 消耗一次性签名 token、需头源直接 403\n            val request = buildRequest(url, params)\n'
if s.count(old) != 1:
    print('[63] ERROR: StreamProxy.kt 锚点6出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = 'm3u8Content.toByteArray(Charset.defaultCharset())'
new = 'm3u8Content.toByteArray(Charsets.UTF_8)'
if s.count(old) != 1:
    print('[63] ERROR: StreamProxy.kt 锚点7出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '    private fun buildRequest(url: String, params: Map<String, String>): Request {\n        val builder = Request.Builder().url(url)\n        copyHeader(builder, params, "ua", "User-Agent")\n        copyHeader(builder, params, "user-agent", "User-Agent")\n        copyHeader(builder, params, "User-Agent", "User-Agent")\n        copyHeader(builder, params, "referer", "Referer")\n        copyHeader(builder, params, "Referer", "Referer")\n        copyHeader(builder, params, "origin", "Origin")\n        copyHeader(builder, params, "Origin", "Origin")\n        copyHeader(builder, params, "cookie", "Cookie")\n        copyHeader(builder, params, "Cookie", "Cookie")\n        copyHeader(builder, params, "range", "Range")\n        copyHeader(builder, params, "Range", "Range")\n        copyHeader(builder, params, "accept", "Accept")\n        copyHeader(builder, params, "Accept", "Accept")\n        copyHeader(builder, params, "accept-language", "Accept-Language")\n        copyHeader(builder, params, "Accept-Language", "Accept-Language")\n        return builder.build()\n    }\n\n    private fun copyHeader(builder: Request.Builder, params: Map<String, String>?, paramKey: String, headerKey: String) {\n        if (params == null) return\n        val value = params[paramKey]\n        if (value == null || value.length == 0) return\n        builder.header(headerKey, value)\n    }\n'
new = '    // [63v7] go=live 请求头通用转发：保留参数与逐跳头不转发，\n    // 其余（含 Authorization/X-Token 等自定义头）透传上游；\n    // 原白名单只认 7 类头，靠自定义头鉴权的站分片直接 403。\n    private val RESERVED_PARAMS = setOf("go", "type", "url", "do", "sitekey", "ext", "flag", "action", "vodname", "vodindex")\n    private val HOP_HEADERS = setOf("host", "connection", "content-length", "transfer-encoding", "accept-encoding", "te", "trailer", "upgrade", "proxy-authorization", "proxy-connection", "keep-alive")\n    private val REQUEST_ONLY_HEADERS = setOf("range", "accept", "accept-language", "if-range", "if-modified-since", "if-none-match", "cache-control", "pragma")\n    private val SENSITIVE_HEADERS = setOf("authorization", "token", "x-token", "x-api-key", "api-key", "x-auth-token")\n\n    private fun collectHeaders(params: Map<String, String>?, propagate: Boolean): LinkedHashMap<String, Pair<String, String>> {\n        val out = LinkedHashMap<String, Pair<String, String>>()\n        if (params == null) return out\n        fun put(name: String, value: String?) {\n            if (value.isNullOrEmpty()) return\n            val lower = name.lowercase()\n            if (lower in HOP_HEADERS) return\n            if (propagate && lower in REQUEST_ONLY_HEADERS) return\n            if (!name.all { it.isLetterOrDigit() || it == \'-\' }) return\n            if (!HeaderGuard.isSendable(name, value)) return\n            if (!out.containsKey(lower)) out[lower] = name to value\n        }\n        put("User-Agent", listOf(params["ua"], params["user-agent"], params["User-Agent"]).firstOrNull { !it.isNullOrEmpty() })\n        put("Referer", listOf(params["referer"], params["Referer"]).firstOrNull { !it.isNullOrEmpty() })\n        put("Origin", listOf(params["origin"], params["Origin"]).firstOrNull { !it.isNullOrEmpty() })\n        put("Cookie", listOf(params["cookie"], params["Cookie"]).firstOrNull { !it.isNullOrEmpty() })\n        for ((key, value) in params) {\n            val lower = key.lowercase()\n            when {\n                lower.startsWith("h_") -> put(key.substring(2), value)\n                lower in RESERVED_PARAMS || lower in HOP_HEADERS -> Unit\n                lower == "ua" || lower == "user-agent" || lower == "referer" || lower == "origin" || lower == "cookie" -> Unit\n                else -> put(key, value)\n            }\n        }\n        return out\n    }\n\n    // [63v7] NanoHTTPD 已解一层：含 scheme 即明文不再解，防毁签名串\n    // %XX 与 +；无 scheme 才解，兼容双重编码源。\n    @JvmStatic\n    fun decodeProxyUrl(url: String?): String {\n        if (url.isNullOrEmpty()) return ""\n        if (url.contains("://")) return url\n        return try {\n            URLDecoder.decode(url, "UTF-8")\n        } catch (_: Exception) {\n            url\n        }\n    }\n\n    private fun buildRequest(url: String, params: Map<String, String>): Request {\n        // [63v7] 显式 Cookie 种子注入播放 Jar，防 jar 非空时 OkHttp\n        // 用 jar 值替换显式 Cookie 头（种子后覆盖的是并集且显式最新）\n        url.toHttpUrlOrNull()?.let { httpUrl ->\n            HttpClients.seedPlayerCookies(httpUrl, params["cookie"] ?: params["Cookie"])\n        }\n        val builder = Request.Builder().url(url)\n        val headers = collectHeaders(params, propagate = false)\n        for ((_, nameValue) in headers) {\n            try {\n                builder.header(nameValue.first, nameValue.second)\n            } catch (_: IllegalArgumentException) {\n                // [63v7] 单个非法头跳过，不拖垮整请求\n            }\n        }\n        if (!headers.containsKey("user-agent")) {\n            builder.header("User-Agent", HttpClients.DEFAULT_USER_AGENT)\n        }\n        return builder.build()\n    }\n'
if s.count(old) != 1:
    print('[63] ERROR: StreamProxy.kt 锚点8出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '    @JvmStatic\n    fun joinUrl(base: String?, url: String?, type: String, params: Map<String, String>?): String {\n        var b = base\n        var u = url\n        if (b == null) b = ""\n        if (u == null) u = ""\n        try {\n            u = u.trim { it <= \' \' }\n            if (u.startsWith("data:") || u.startsWith("blob:")) return u\n            val baseUri = URI(b.trim { it <= \' \' })\n            val urlUri = URI(u)\n            val proxyUrl = LocalAddress.get() + "proxy?go=live&type=" + type + headerQuery(params) + "&url="\n            if (u.startsWith("http://") || u.startsWith("https://")) {\n                return proxyUrl + URLEncoder.encode(urlUri.toString(), "UTF-8")\n            } else if (u.startsWith("://")) {\n                return proxyUrl + URLEncoder.encode(URI(baseUri.scheme + u).toString(), "UTF-8")\n            } else if (u.startsWith("//")) {\n                return proxyUrl + URLEncoder.encode(URI(baseUri.scheme + ":" + u).toString(), "UTF-8")\n            } else {\n                val resolvedUri = baseUri.resolve(u)\n                return proxyUrl + URLEncoder.encode(resolvedUri.toString(), "UTF-8")\n            }\n        } catch (e: Exception) {\n            AppLog.e("Proxy", e)\n            return fallbackUrl(u, type, params)\n        }\n    }\n'
new = '    @JvmStatic\n    fun joinUrl(base: String?, url: String?, type: String, params: Map<String, String>?): String {\n        var b = base\n        var u = url\n        if (b == null) b = ""\n        if (u == null) u = ""\n        try {\n            u = u.trim { it <= \' \' }\n            if (u.startsWith("data:") || u.startsWith("blob:")) return u\n            val baseUri = URI(b.trim { it <= \' \' })\n            val absolute = u.startsWith("http://") || u.startsWith("https://") || u.startsWith("://") || u.startsWith("//")\n            val resolved = when {\n                u.startsWith("http://") || u.startsWith("https://") -> URI(u)\n                u.startsWith("://") -> URI(baseUri.scheme + u)\n                u.startsWith("//") -> URI(baseUri.scheme + ":" + u)\n                else -> baseUri.resolve(u)\n            }\n            var target = resolved.toString()\n            // [63v7] 主清单 query token 带到无 query 的相对分片/子清单；\n            // 绝对地址是源站写死的完整地址，不乱加\n            if (!absolute && resolved.rawQuery == null && !baseUri.rawQuery.isNullOrEmpty()) {\n                target += "?" + baseUri.rawQuery\n            }\n            val sameHost = baseUri.host != null && baseUri.host.equals(resolved.host, ignoreCase = true)\n            return LocalAddress.get() + "proxy?go=live&type=" + type + headerQuery(params, sameHost) +\n                    "&url=" + URLEncoder.encode(target, "UTF-8")\n        } catch (e: Exception) {\n            AppLog.e("Proxy", e)\n            return fallbackUrl(u, type, params)\n        }\n    }\n'
if s.count(old) != 1:
    print('[63] ERROR: StreamProxy.kt 锚点9出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = 'headerQuery(params) + "&url=" + URLEncoder.encode(url, "UTF-8")'
new = 'headerQuery(params, sameHost = false) + "&url=" + URLEncoder.encode(url, "UTF-8")'
if s.count(old) != 1:
    print('[63] ERROR: StreamProxy.kt 锚点10出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '    @Throws(Exception::class)\n    private fun headerQuery(params: Map<String, String>?): String {\n        val sb = StringBuilder()\n        appendQueryHeader(sb, params, "User-Agent", "ua")\n        appendQueryHeader(sb, params, "user-agent", "ua")\n        appendQueryHeader(sb, params, "Referer", "referer")\n        appendQueryHeader(sb, params, "referer", "referer")\n        appendQueryHeader(sb, params, "Origin", "origin")\n        appendQueryHeader(sb, params, "origin", "origin")\n        appendQueryHeader(sb, params, "Cookie", "cookie")\n        appendQueryHeader(sb, params, "cookie", "cookie")\n        return sb.toString()\n    }\n\n    @Throws(Exception::class)\n    private fun appendQueryHeader(sb: StringBuilder, params: Map<String, String>?, from: String, to: String) {\n        if (params == null) return\n        if (sb.indexOf("&" + to + "=") >= 0) return\n        val value = params[from]\n        if (value == null || value.length == 0) return\n        sb.append("&").append(to).append("=").append(URLEncoder.encode(value, "UTF-8"))\n    }\n'
new = '    // [63v7] 传播头编码：旧四类保持 ua/referer/origin/cookie 兼容\n    // 既有 URL，其余 h_<name>；敏感头仅同 host 传播，防跨 CDN 泄漏\n    @Throws(Exception::class)\n    private fun headerQuery(params: Map<String, String>?, sameHost: Boolean): String {\n        val sb = StringBuilder()\n        for ((lower, nameValue) in collectHeaders(params, propagate = true)) {\n            if (lower in SENSITIVE_HEADERS && !sameHost) continue\n            val key = when (lower) {\n                "user-agent" -> "ua"\n                "referer" -> "referer"\n                "origin" -> "origin"\n                "cookie" -> "cookie"\n                else -> "h_$lower"\n            }\n            sb.append("&").append(key).append("=").append(URLEncoder.encode(nameValue.second, "UTF-8"))\n        }\n        return sb.toString()\n    }\n'
if s.count(old) != 1:
    print('[63] ERROR: StreamProxy.kt 锚点11出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: StreamProxy.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v7] StreamProxy.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$PROXY_ENTRY" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v7]', 'StreamProxy.decodeProxyUrl(url)']
if '[63v7]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: ProxyEntry.kt 已有 [63v7] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v7] ProxyEntry.kt 已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = 'import java.net.URLDecoder\n'
new = ''
if s.count(old) != 1:
    print('[63] ERROR: ProxyEntry.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '            url = URLDecoder.decode(url, "UTF-8")\n'
new = '            url = StreamProxy.decodeProxyUrl(url) // [63v7] 不二次解码，防毁签名串\n'
if s.count(old) != 1:
    print('[63] ERROR: ProxyEntry.kt 锚点2出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: ProxyEntry.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v7] ProxyEntry.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$HTTP_CLIENTS" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v7]', 'DEFAULT_USER_AGENT', 'playerCookieJar', 'seedPlayerCookies', 'builder.cookieJar(playerCookieJar)']
if '[63v7]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: HttpClients.kt 已有 [63v7] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v7] HttpClients.kt 已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = 'import okhttp3.Cache\n'
new = 'import okhttp3.Cache\nimport okhttp3.Cookie\nimport okhttp3.CookieJar\nimport okhttp3.HttpUrl\n'
if s.count(old) != 1:
    print('[63] ERROR: HttpClients.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '    const val DEFAULT_MILLISECONDS = 10000L\n'
new = '    const val DEFAULT_MILLISECONDS = 10000L\n\n    // [63v7] 播放默认 UA：源站没给 UA 时不再发 okhttp/x（直播 CDN\n    // 普遍 403），与 63 spider.py _FONGMI_UA 同串同一面孔。\n    const val DEFAULT_USER_AGENT =\n        "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 " +\n            "(KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"\n\n    // [63v7] 播放 CookieJar：manifest Set-Cookie 回带分片/跳转。\n    // 全局单例内存级（播放层拿不到 siteKey），cookie 按 domain/path\n    // 匹配；by lazy 与播放池同口径，init 重跑不丢已拿到的 cookie。\n    private class PlayerCookieJar : CookieJar {\n        private val lock = Any()\n        private val cookies = LinkedHashMap<String, Cookie>()\n\n        override fun saveFromResponse(url: HttpUrl, cookies: List<Cookie>) {\n            if (cookies.isEmpty()) return\n            synchronized(lock) {\n                val now = System.currentTimeMillis()\n                for (cookie in cookies) {\n                    val key = cookie.domain + "|" + cookie.path + "|" + cookie.name\n                    if (cookie.expiresAt <= now) this.cookies.remove(key)\n                    else this.cookies[key] = cookie\n                }\n                while (this.cookies.size > 512) {\n                    this.cookies.remove(this.cookies.keys.first())\n                }\n            }\n        }\n\n        override fun loadForRequest(url: HttpUrl): List<Cookie> {\n            synchronized(lock) {\n                val now = System.currentTimeMillis()\n                val iterator = cookies.values.iterator()\n                while (iterator.hasNext()) if (iterator.next().expiresAt <= now) iterator.remove()\n                return cookies.values.filter { it.matches(url) }\n            }\n        }\n\n        fun seed(url: HttpUrl, cookieHeader: String) {\n            val parsed = cookieHeader.split(\';\').mapNotNull { pair ->\n                val name = pair.substringBefore(\'=\').trim()\n                val value = pair.substringAfter(\'=\', "").trim()\n                if (name.isEmpty()) null else try {\n                    Cookie.Builder().name(name).value(value)\n                        .hostOnlyDomain(url.host).path("/").build()\n                } catch (e: IllegalArgumentException) {\n                    null\n                }\n            }\n            if (parsed.isNotEmpty()) saveFromResponse(url, parsed)\n        }\n    }\n\n    val playerCookieJar: CookieJar by lazy { PlayerCookieJar() }\n\n    @JvmStatic\n    fun seedPlayerCookies(url: HttpUrl, cookieHeader: String?) {\n        if (cookieHeader.isNullOrBlank()) return\n        (playerCookieJar as PlayerCookieJar).seed(url, cookieHeader)\n    }\n'
if s.count(old) != 1:
    print('[63] ERROR: HttpClients.kt 锚点2出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '        builder.writeTimeout(PLAYER_TIMEOUT_SECONDS, TimeUnit.SECONDS)\n'
new = '        builder.writeTimeout(PLAYER_TIMEOUT_SECONDS, TimeUnit.SECONDS)\n        builder.cookieJar(playerCookieJar) // [63v7] 播放 CookieJar\n'
if s.count(old) != 1:
    print('[63] ERROR: HttpClients.kt 锚点3出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: HttpClients.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v7] HttpClients.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$MEDIA_SOURCES" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v7]', 'progressiveMediaSource', 'PROGRESSIVE_EXTENSIONS', 'isProgressiveFormat', 'playerCookieJar'] # [63v11] 默认 UA 已回退，守卫不再要求 DEFAULT_USER_AGENT
if '[63v7]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: MediaSources.kt 已有 [63v7] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v7] MediaSources.kt 已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = 'import okhttp3.OkHttpClient\n'
new = 'import okhttp3.CookieJar\nimport okhttp3.OkHttpClient\n'
if s.count(old) != 1:
    print('[63] ERROR: MediaSources.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '    fun hlsMediaSource(uri: String, headers: Map<String, String>?): MediaSource =\n        getMediaSource(uri, headers, false, false, C.TYPE_HLS)\n'
new = '    fun hlsMediaSource(uri: String, headers: Map<String, String>?): MediaSource =\n        getMediaSource(uri, headers, false, false, C.TYPE_HLS)\n\n    // [63v7] 反向回落入口：初始误判 HLS 时 PlayerEngine 换 Progressive 重试\n    fun progressiveMediaSource(uri: String, headers: Map<String, String>?): MediaSource =\n        getMediaSource(uri, headers, false, false, C.TYPE_OTHER)\n'
if s.count(old) != 1:
    print('[63] ERROR: MediaSources.kt 锚点2出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '        val httpFactory = OkHttpDataSource.Factory(client ?: HttpClients.itvClient() ?: FallbackClient.INSTANCE)\n        httpFactory.setUserAgent(userAgent)\n'
new = '        val baseClient = client ?: HttpClients.itvClient() ?: FallbackClient.INSTANCE\n        // [63v7] 自定义 client 没装 jar 时派生包装（共享池/Dispatcher，播放池隔离不变）\n        val effectiveClient = if (baseClient.cookieJar == CookieJar.NO_COOKIES) {\n            baseClient.newBuilder().cookieJar(HttpClients.playerCookieJar).build()\n        } else baseClient\n        val httpFactory = OkHttpDataSource.Factory(effectiveClient)\n        httpFactory.setUserAgent(userAgent?.takeIf { it.isNotBlank() } ?: HttpClients.DEFAULT_USER_AGENT)\n'
if s.count(old) != 1:
    print('[63] ERROR: MediaSources.kt 锚点3出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '            val INSTANCE: OkHttpClient = OkHttpClient.Builder()\n                .connectTimeout(30, TimeUnit.SECONDS)\n'
new = '            val INSTANCE: OkHttpClient = OkHttpClient.Builder()\n                .cookieJar(HttpClients.playerCookieJar) // [63v7] 回落 client 同装播放 Jar\n                .connectTimeout(30, TimeUnit.SECONDS)\n'
if s.count(old) != 1:
    print('[63] ERROR: MediaSources.kt 锚点4出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '        @JvmStatic\n        fun inferContentType(fileName: String, headers: Map<String, String>?): Int {\n            val formatType = inferFormatContentType(headers)\n            if (formatType != C.TYPE_OTHER) {\n                return formatType\n            }\n            val name = fileName.lowercase(Locale.getDefault())\n            return when {\n                name.contains(".mpd") || name.contains("type=mpd") || name.contains("type=dash")\n                    || name.contains("format=mpd") || name.contains("format=dash") -> C.TYPE_DASH\n                isHlsUri(name) -> C.TYPE_HLS\n                else -> C.TYPE_OTHER\n            }\n        }\n'
new = '        @JvmStatic\n        fun inferContentType(fileName: String, headers: Map<String, String>?): Int {\n            val formatType = inferFormatContentType(headers)\n            if (formatType != C.TYPE_OTHER) {\n                return formatType\n            }\n            // [63v7] 源站显式声明 Progressive 格式时不再按 URL 猜 HLS/DASH\n            if (isProgressiveFormat(headers)) return C.TYPE_OTHER\n            val path = Uri.parse(fileName).path?.lowercase(Locale.ROOT).orEmpty()\n            val type = extractQueryParam(fileName, "type")?.lowercase(Locale.ROOT)\n            val format = extractQueryParam(fileName, "format")?.lowercase(Locale.ROOT)\n            return when {\n                path.endsWith(".mpd") || type == "mpd" || type == "dash" ||\n                    format == "mpd" || format == "dash" -> C.TYPE_DASH\n                isHlsUri(fileName) -> C.TYPE_HLS\n                else -> C.TYPE_OTHER\n            }\n        }\n\n        // [63v7] 显式 Format 否决：flv/ts 等声明压过 /live/ 猜测\n        private fun isProgressiveFormat(headers: Map<String, String>?): Boolean {\n            val format = headers?.get(HEADER_FORMAT)?.trim()?.lowercase(Locale.ROOT) ?: return false\n            val subtype = format.substringAfterLast(\'/\')\n            return subtype in setOf("flv", "x-flv", "ts", "mp2t", "mp4", "x-matroska", "quicktime", "webm")\n        }\n'
if s.count(old) != 1:
    print('[63] ERROR: MediaSources.kt 锚点5出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '        @JvmStatic\n        fun isHlsUri(uri: String): Boolean {\n            if (isAudioUri(uri)) {\n                return false\n            }\n            if (uri.contains("m3u8") || uri.contains("type=hls") || uri.contains("format=hls")) {\n                return true\n            }\n            val parsedUri: Uri? = Uri.parse(uri)\n            val path = parsedUri?.path ?: return false\n            val lower = path.lowercase(Locale.getDefault())\n            return lower.endsWith("/live.php") || lower.contains("/live/")\n        }\n'
new = '        // [63v7] Progressive 扩展名一票否决：/live/xxx.flv、xxx.ts\n        // 是直播常态，原判定见 /live/ 或全串含 m3u8 就强制 HLS，\n        // flv/ts 必死且无反向回落；query 只认精确 type/format 参数。\n        private val PROGRESSIVE_EXTENSIONS = listOf(\n            ".flv", ".ts", ".mp4", ".m4v", ".mkv", ".mov", ".avi", ".webm", ".wmv", ".mpg", ".mpeg",\n        )\n\n        @JvmStatic\n        fun isHlsUri(uri: String): Boolean {\n            if (isAudioUri(uri)) return false\n            val path = Uri.parse(uri).path?.lowercase(Locale.ROOT) ?: return false\n            if (PROGRESSIVE_EXTENSIONS.any { path.endsWith(it) }) return false\n            if (path.endsWith(".m3u8") || path.endsWith(".m3u") || path.endsWith("/live.php")) return true\n            val type = extractQueryParam(uri, "type")?.lowercase(Locale.ROOT)\n            val format = extractQueryParam(uri, "format")?.lowercase(Locale.ROOT)\n            if (type == "hls" || format == "hls") return true\n            extractQueryParam(uri, "url")?.let { if (isHlsUri(it)) return true }\n            val lastSegment = path.substringAfterLast(\'/\')\n            return path.contains("/live/") && !lastSegment.contains(\'.\')\n        }\n'
if s.count(old) != 1:
    print('[63] ERROR: MediaSources.kt 锚点6出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: MediaSources.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v7] MediaSources.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$PLAYER_ENGINE" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v7]', 'retryAlternateFormat', 'retriedAsProgressive', 'progressiveMediaSource']
if '[63v7]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: PlayerEngine.kt 已有 [63v7] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v7] PlayerEngine.kt 已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = '    private var retriedAsHls = false\n'
new = '    private var retriedAsHls = false\n    private var retriedAsProgressive = false // [63v7] 与 retriedAsHls 对称，防双向乒乓\n'
if s.count(old) != 1:
    print('[63] ERROR: PlayerEngine.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '        retriedAsHls = false\n        retriedAsBdav = false\n'
new = '        retriedAsHls = false\n        retriedAsProgressive = false // [63v7]\n        retriedAsBdav = false\n'
if s.count(old) != 1:
    print('[63] ERROR: PlayerEngine.kt 锚点2出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '        if (retryAsHls(error)) {\n'
new = '        if (retryAlternateFormat(error)) { // [63v7] 双向回落\n'
if s.count(old) != 1:
    print('[63] ERROR: PlayerEngine.kt 锚点3出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '    private fun retryAsHls(error: PlaybackException): Boolean {\n        val exo = internalPlayer ?: return false\n        val path = currentPlayPath ?: return false\n        if (retriedAsHls || !isParsingError(error)) {\n            return false\n        }\n        retriedAsHls = true\n        AppLog.i("echo-Exo retry as HLS: $path")\n        val hlsSource = mediaSources.hlsMediaSource(path, copyHeaders(currentHeaders)) ?: return false\n        mediaSource = hlsSource\n        retryAsHlsListener?.invoke()\n        exo.setMediaSource(hlsSource, startPositionMs)\n        startPositionApplied = true\n        exo.prepare()\n        exo.playWhenReady = true\n        return true\n    }\n'
new = '    // [63v7] 双向格式回落：判 HLS 失败换 Progressive（flv/ts 误判），\n    // 判 Progressive 失败换 HLS（无扩展名 HLS）；每方向只试一次。\n    // 原 retryAsHls 不查初始类型，HLS 误判时同型空转一次后直接报错。\n    private fun retryAlternateFormat(error: PlaybackException): Boolean {\n        val exo = internalPlayer ?: return false\n        val path = currentPlayPath ?: return false\n        if (!isParsingError(error)) return false\n        val initialType = MediaSources.inferContentType(path, currentHeaders)\n        val alternate = when {\n            initialType == C.TYPE_HLS && !retriedAsProgressive -> {\n                retriedAsProgressive = true\n                AppLog.i("echo-Exo retry as Progressive: $path")\n                mediaSources.progressiveMediaSource(path, copyHeaders(currentHeaders))\n            }\n            initialType == C.TYPE_OTHER && !retriedAsHls -> {\n                retriedAsHls = true\n                AppLog.i("echo-Exo retry as HLS: $path")\n                mediaSources.hlsMediaSource(path, copyHeaders(currentHeaders))\n            }\n            else -> return false\n        }\n        mediaSource = alternate\n        retryAsHlsListener?.invoke()\n        exo.setMediaSource(alternate, startPositionMs)\n        startPositionApplied = true\n        exo.prepare()\n        exo.playWhenReady = true\n        return true\n    }\n'
if s.count(old) != 1:
    print('[63] ERROR: PlayerEngine.kt 锚点4出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: PlayerEngine.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v7] PlayerEngine.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$OKHTTP_DS" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v7]', 'seedPlayerCookies', 'builder.header("User-Agent", userAgent)']
if '[63v7]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: OkHttpDataSource.kt 已有 [63v7] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v7] OkHttpDataSource.kt 已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = 'import com.google.common.base.Predicate\n'
new = 'import com.github.avbox.osc.net.HttpClients\nimport com.google.common.base.Predicate\n'
if s.count(old) != 1:
    print('[63] ERROR: OkHttpDataSource.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '        for ((key, value) in headers) {\n            builder.header(key, value)\n        }\n'
new = '        for ((key, value) in headers) {\n            builder.header(key, value)\n        }\n        // [63v7] 显式 Cookie 种子注入播放 Jar，防 jar 覆盖显式头\n        HttpClients.seedPlayerCookies(\n            url,\n            headers.entries.firstOrNull { it.key.equals("Cookie", ignoreCase = true) }?.value,\n        )\n'
if s.count(old) != 1:
    print('[63] ERROR: OkHttpDataSource.kt 锚点2出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '            builder.addHeader("User-Agent", userAgent)\n'
new = '            builder.header("User-Agent", userAgent) // [63v7] header 替换防双 UA 头\n'
if s.count(old) != 1:
    print('[63] ERROR: OkHttpDataSource.kt 锚点3出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: OkHttpDataSource.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v7] OkHttpDataSource.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$LIVE_PLAY" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v7]', '30_000L + KV.get(KVKeys.LIVE_CONNECT_TIMEOUT', 'attempts >=']
if '[63v7]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: LivePlayActivity.kt 已有 [63v7] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v7] LivePlayActivity.kt 已应用，跳过')
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    sys.exit(0)
old = '            PlayState.PREPARING, PlayState.BUFFERING -> {\n                startSourceSwitchCountdown((KV.get(KVKeys.LIVE_CONNECT_TIMEOUT, 1) + 1) * 5000L)\n            }\n'
new = '            PlayState.PREPARING, PlayState.BUFFERING -> {\n                // [63v7] 单源频道起播/缓冲不自动跳台（慢源给足时间，\n                // 只手动切；ERROR 3.5 秒跳台保留）；多源档位 30-55 秒，\n                // 订阅 timeout 覆盖 KV 也压不回 10 秒\n                if ((currentLiveChannelItem?.sourceNum ?: 0) > 1) {\n                    startSourceSwitchCountdown(30_000L + KV.get(KVKeys.LIVE_CONNECT_TIMEOUT, 1) * 5000L)\n                }\n            }\n'
if s.count(old) != 1:
    print('[63] ERROR: LivePlayActivity.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '            if (currentLiveChannelItem?.sourceNum == attempts) {\n'
new = '            if (attempts >= (currentLiveChannelItem?.sourceNum ?: 0)) { // [63v7] >= 防手动切台残留 attempts 越界永不跳台\n'
if s.count(old) != 1:
    print('[63] ERROR: LivePlayActivity.kt 锚点2出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: LivePlayActivity.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v7] LivePlayActivity.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

# --- [63v8] 首页进不去修复：列表/详情超时 30 秒 + 首页看门狗对齐 ---
# 用户 2026-12-16 新包截图：蝴蝶半糖直播源分类/筛选已出、格子占位、
# toast「首页加载失败」直接进不去。定性非 63v7 回归（v7 六件只动
# 直播播放链/ApiConfig.loadLives，不碰首页列表链）：SortLoader 首页
# 63v1/v2 已抬 30 秒，但 ListLoader.categoryContent/homeVideoContent 与
# DetailLoader.detailContent 仍默认 15 秒，py 源连发鉴权+列表多跳易被掐；
# 且 HomeViewModel 看门狗 20 秒 < 首页 30 秒、< 列表 15 秒+重试一次，
# 加载还在跑就把分区打 Error 并弹失败 toast（截图形态正是分类已出、
# 分区占位、toast 失败）。修：JS/Py 列表/详情超时下限同抬 30 秒
# （显式 timeout 更大保留、jar 不动、详情 fallback 探活 6 秒不动）；
# 看门狗 20->40 秒，且 sort 未出或分区请求在途时续命重计时、不误报，
# 真死源由 BoundedCall 超时先落 Error，看门狗不会无限续命。
LIST_LOADER="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/sourcedata/ListLoader.kt"
DETAIL_LOADER="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/sourcedata/DetailLoader.kt"
HOME_VM="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/ui/page/HomeViewModel.kt"
[ -f "$LIST_LOADER" ] || die "缺文件：$LIST_LOADER"
[ -f "$DETAIL_LOADER" ] || die "缺文件：$DETAIL_LOADER"
[ -f "$HOME_VM" ] || die "缺文件：$HOME_VM"

python3 - "$LIST_LOADER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v8]', 'fun spiderTimeoutSeconds', 'spiderTimeoutSeconds(sourceBean) * 1000L, "echo--getList--"', 'spiderTimeoutSeconds(sourceBean) * 1000L, "echo--homeRecList--"']
if '[63v8]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: ListLoader.kt 已有 [63v8] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v8] ListLoader.kt 已应用，跳过')
    sys.exit(0)
old = '    private suspend fun listFromSpider(sourceBean: SourceBean, sortData: MovieSort.SortData, page: Int) {\n'
new = ('    // [63v8] JS/Py 列表连发多跳请求，默认 15 秒不够（FongMi 30 秒）；\n'
       '    // 只抬 JS/Py 下限，显式 timeout 更大保留，jar 不动\n'
       '    private fun spiderTimeoutSeconds(sourceBean: SourceBean): Int {\n'
       '        val api = sourceBean.api ?: ""\n'
       '        return if (api.endsWith(".js") || api.contains(".js?") || api.endsWith(".py") || api.contains(".py?")) {\n'
       '            maxOf(sourceBean.playTimeoutSeconds(), 30)\n'
       '        } else {\n'
       '            sourceBean.playTimeoutSeconds()\n'
       '        }\n'
       '    }\n\n'
       '    private suspend fun listFromSpider(sourceBean: SourceBean, sortData: MovieSort.SortData, page: Int) {\n')
if s.count(old) != 1:
    print('[63] ERROR: ListLoader.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
for tag in ('echo--getList--', 'echo--homeRecList--'):
    old = '}, sourceBean.playTimeoutSeconds() * 1000L, "%s" + sourceBean.key)' % tag
    new = '}, spiderTimeoutSeconds(sourceBean) * 1000L, "%s" + sourceBean.key)' % tag
    if s.count(old) != 1:
        print('[63] ERROR: ListLoader.kt 锚点 %s 出现 %d 次，应为 1' % (tag, s.count(old)), file=sys.stderr)
        sys.exit(1)
    s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: ListLoader.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v8] ListLoader.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$DETAIL_LOADER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v8]', 'fun spiderTimeoutSeconds', 'if (fallback) 6_000L else spiderTimeoutSeconds(sourceBean) * 1000L']
if '[63v8]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: DetailLoader.kt 已有 [63v8] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v8] DetailLoader.kt 已应用，跳过')
    sys.exit(0)
old = '    private suspend fun detailFromSpider(sourceBean: SourceBean, id: String, fallback: Boolean, requestToken: Int?) {\n'
new = ('    // [63v8] JS/Py 详情连发多跳请求，默认 15 秒不够（FongMi 30 秒）；\n'
       '    // 只抬 JS/Py 下限，显式 timeout 更大保留，jar 不动，fallback 探活 6 秒不动\n'
       '    private fun spiderTimeoutSeconds(sourceBean: SourceBean): Int {\n'
       '        val api = sourceBean.api ?: ""\n'
       '        return if (api.endsWith(".js") || api.contains(".js?") || api.endsWith(".py") || api.contains(".py?")) {\n'
       '            maxOf(sourceBean.playTimeoutSeconds(), 30)\n'
       '        } else {\n'
       '            sourceBean.playTimeoutSeconds()\n'
       '        }\n'
       '    }\n\n'
       '    private suspend fun detailFromSpider(sourceBean: SourceBean, id: String, fallback: Boolean, requestToken: Int?) {\n')
if s.count(old) != 1:
    print('[63] ERROR: DetailLoader.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '}, if (fallback) 6_000L else sourceBean.playTimeoutSeconds() * 1000L, "echo--getDetail--" + sourceBean.key)'
new = '}, if (fallback) 6_000L else spiderTimeoutSeconds(sourceBean) * 1000L, "echo--getDetail--" + sourceBean.key)'
if s.count(old) != 1:
    print('[63] ERROR: DetailLoader.kt 锚点2出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: DetailLoader.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v8] DetailLoader.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

python3 - "$HOME_VM" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v8]', 'delay(40_000)', 'loaders.values.any { it.busy }']
if '[63v8]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: HomeViewModel.kt 已有 [63v8] 标记但缺 %r，部分应用态' % missing, file=sys.stderr)
        sys.exit(1)
    print('[63v8] HomeViewModel.kt 已应用，跳过')
    sys.exit(0)
old = ('    private fun onHomeLoadTimeout() {\n'
       '        val recLoading = _rec.value.state == PartitionState.Loading\n')
new = ('    private fun onHomeLoadTimeout() {\n'
       '        // [63v8] sort 还没出（首页超时 30 秒+重试）或分区请求在途\n'
       '        // （列表 30 秒）时续命重计时，不把还在加载的分区打 Error\n'
       '        // 误报「首页加载失败」；真死源 BoundedCall 超时先落 Error，\n'
       '        // busy 随之清零，看门狗不会无限续命\n'
       '        if (!sortsLoaded.value || loaders.values.any { it.busy }) {\n'
       '            armWatchdog()\n'
       '            return\n'
       '        }\n'
       '        val recLoading = _rec.value.state == PartitionState.Loading\n')
if s.count(old) != 1:
    print('[63] ERROR: HomeViewModel.kt 锚点1出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
old = '            delay(20_000)\n            onHomeLoadTimeout()\n'
new = '            delay(40_000) // [63v8] 看门狗对齐首页/列表 30 秒超时，原 20 秒先于加载完成误报\n            onHomeLoadTimeout()\n'
if s.count(old) != 1:
    print('[63] ERROR: HomeViewModel.kt 锚点2出现 %d 次，应为 1' % s.count(old), file=sys.stderr)
    sys.exit(1)
s = s.replace(old, new)
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: HomeViewModel.kt 后验缺 %r' % missing, file=sys.stderr)
    sys.exit(1)
print('[63v8] HomeViewModel.kt 已应用')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
PYEOF

info "done"

# --- [63v9] P1/P2 网络层残留一起修（缓存/代理长度/HLS 降码率不动）---
# 用户 2026-12-16 定 P1P2 一起：封面 client 单例+代理/SSL/UA、Cookie
# 种子串话/轮换、敏感头扩集+模式+cookie 同站、日志脱敏、爬虫三超时
# 对齐 FongMi 30 秒（py 脚本默认 10 秒不动）、直播窗口落后恢复、重缓冲
# 5->2.5 秒、格式回落保进度/暂停+DASH 嵌套代理判定、手动切台清
# attempts、py 插件条件下载保缓存、self.local 进程内缓存。
# 明说不动：播放缓存口径、proxy chunked 无长度、HLS 降码率（FongMi
# 同样不降/无长度）；HTTP 错误重新解析刷 token 无解析器落点未做。
VOD_IMAGES="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/util/VodImages.kt"
HTTP_CLIENTS="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/net/HttpClients.kt"
STREAM_PROXY="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/net/StreamProxy.kt"
REMOTE_SERVER="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/server/RemoteServer.kt"
PLAYER_ENGINE="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/player/engine/PlayerEngine.kt"
MEDIA_SOURCES="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/player/engine/MediaSources.kt"
LIVE_ACTIVITY="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/ui/LivePlayActivity.kt"
for f in "$VOD_IMAGES" "$HTTP_CLIENTS" "$STREAM_PROXY" "$REMOTE_SERVER" "$PLAYER_ENGINE" "$MEDIA_SOURCES" "$LIVE_ACTIVITY" "$PY_APP" "$PY_SPIDER"; do
  [ -f "$f" ] || die "缺文件：$f"
done

python3 - "$VOD_IMAGES" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v9]', 'picClientInstance', 'proxySelectorProvider', 'sslProvider']
if '[63v9]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: VodImages 已有 [63v9] 但缺 %r，部分应用态' % missing, file=sys.stderr); sys.exit(1)
    print('[63] VodImages [63v9] 已应用，跳过'); sys.exit(0)
def rep(old, new):
    global s
    if s.count(old) != 1:
        print('[63] ERROR: VodImages 锚点出现 %d 次，应为 1：%r' % (s.count(old), old[:80]), file=sys.stderr); sys.exit(1)
    s = s.replace(old, new)
rep('import okhttp3.OkHttpClient\n',
    'import okhttp3.OkHttpClient\nimport okhttp3.Authenticator\nimport java.net.ProxySelector\n')
rep('''    @Volatile
    @JvmStatic
    var dnsProvider: (() -> Dns?)? = null
''',
    '''    @Volatile
    @JvmStatic
    var dnsProvider: (() -> Dns?)? = null

    // [63v9] 封面走代理规则/SSL 与爬虫同口径（HttpClients 注入，
    // 避免 util->net 反向依赖初始化环）
    @Volatile
    @JvmStatic
    var proxySelectorProvider: (() -> ProxySelector?)? = null

    @Volatile
    @JvmStatic
    var proxyAuthenticatorProvider: (() -> Authenticator?)? = null

    @Volatile
    @JvmStatic
    var sslProvider: ((OkHttpClient.Builder) -> Unit)? = null

    @Volatile
    private var picClientInstance: OkHttpClient? = null
''')
rep('''    private fun picClient(): OkHttpClient = OkHttpClient.Builder()
        .apply { dnsProvider?.invoke()?.let { dns(it) } }
        .cache(picCache()?.let { Cache(it, PIC_HTTP_CACHE_MB * 1024L * 1024L) })
        .addInterceptor(picHeaderInterceptor)
        .addNetworkInterceptor(picForceCacheInterceptor)
        .connectTimeout(15, TimeUnit.SECONDS)
        .readTimeout(15, TimeUnit.SECONDS)
        .build()
''',
    '''    // [63v9] 单例复用连接池：原每图新建 client 反复 TLS 握手，
    // 且不走代理规则/自签证书、无默认 UA。缓存口径不变。
    private fun picClient(): OkHttpClient {
        picClientInstance?.let { return it }
        synchronized(this) {
            picClientInstance?.let { return it }
            val client = OkHttpClient.Builder()
                .apply {
                    dnsProvider?.invoke()?.let { dns(it) }
                    proxySelectorProvider?.invoke()?.let { proxySelector(it) }
                    proxyAuthenticatorProvider?.invoke()?.let { proxyAuthenticator(it) }
                    try { sslProvider?.invoke(this) } catch (ignored: Throwable) {}
                }
                .cache(picCache()?.let { Cache(it, PIC_HTTP_CACHE_MB * 1024L * 1024L) })
                .addInterceptor(picHeaderInterceptor)
                .addInterceptor(picUaInterceptor)
                .addNetworkInterceptor(picForceCacheInterceptor)
                .connectTimeout(30, TimeUnit.SECONDS)
                .readTimeout(30, TimeUnit.SECONDS)
                .build()
            picClientInstance = client
            return client
        }
    }

    // [63v9] 无 UA 时补浏览器 UA（与 HttpClients.DEFAULT_USER_AGENT 同串）
    private val picUaInterceptor = Interceptor { chain ->
        val request = chain.request()
        if (request.header("User-Agent") != null) {
            chain.proceed(request)
        } else {
            chain.proceed(request.newBuilder()
                .header("User-Agent", "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36")
                .build())
        }
    }
''')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63] VodImages [63v9] 封面单例完成')
PYEOF

python3 - "$HTTP_CLIENTS" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v9]', 'CRAWLER_TIMEOUT_MILLISECONDS', 'lastSeeded', 'VodImages.sslProvider']
if '[63v9]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: HttpClients 已有 [63v9] 但缺 %r，部分应用态' % missing, file=sys.stderr); sys.exit(1)
    print('[63] HttpClients [63v9] 已应用，跳过'); sys.exit(0)
def rep(old, new):
    global s
    if s.count(old) != 1:
        print('[63] ERROR: HttpClients 锚点出现 %d 次，应为 1：%r' % (s.count(old), old[:80]), file=sys.stderr); sys.exit(1)
    s = s.replace(old, new)
rep('    const val DEFAULT_MILLISECONDS = 10000L\n',
    '''    const val DEFAULT_MILLISECONDS = 10000L

    // [63v9] 爬虫 client 三超时对齐 FongMi 30 秒；DEFAULT 仍 10 秒
    // 作 py 脚本单请求默认（FongMi 同口径），不一起抬。
    const val CRAWLER_TIMEOUT_MILLISECONDS = 30000L
''')
rep('''            builder.readTimeout(DEFAULT_MILLISECONDS, TimeUnit.MILLISECONDS)
            builder.writeTimeout(DEFAULT_MILLISECONDS, TimeUnit.MILLISECONDS)
            builder.connectTimeout(DEFAULT_MILLISECONDS, TimeUnit.MILLISECONDS)
''',
    '''            builder.readTimeout(CRAWLER_TIMEOUT_MILLISECONDS, TimeUnit.MILLISECONDS) // [63v9]
            builder.writeTimeout(CRAWLER_TIMEOUT_MILLISECONDS, TimeUnit.MILLISECONDS)
            builder.connectTimeout(CRAWLER_TIMEOUT_MILLISECONDS, TimeUnit.MILLISECONDS)
''')
rep('        VodImages.dnsProvider = { defaultClient?.dns }\n',
    '''        VodImages.dnsProvider = { defaultClient?.dns }
        VodImages.proxySelectorProvider = { proxySelector() } // [63v9]
        VodImages.proxyAuthenticatorProvider = { proxyAuthenticator() }
        VodImages.sslProvider = { builder -> setOkHttpSsl(builder) }
''')
# Cookie 种子：变了才种 + 回环拒种/不载入
rep('''    private class PlayerCookieJar : CookieJar {
        private val lock = Any()
        private val cookies = LinkedHashMap<String, Cookie>()
''',
    '''    private class PlayerCookieJar : CookieJar {
        private val lock = Any()
        private val cookies = LinkedHashMap<String, Cookie>()
        // [63v9] 已种显式值指纹：相同显式值不重种，防每分片旧值
        // 盖回服务端轮换的新 cookie；显式值变（切台）才重种。
        private val lastSeeded = HashMap<String, String>()
''')
rep('''        override fun saveFromResponse(url: HttpUrl, cookies: List<Cookie>) {
            if (cookies.isEmpty()) return
''',
    '''        override fun saveFromResponse(url: HttpUrl, cookies: List<Cookie>) {
            if (cookies.isEmpty()) return
            if (url.host == "127.0.0.1" || url.host == "localhost" || url.host == "::1") return // [63v9] 回环不入 jar
''')
rep('''        override fun loadForRequest(url: HttpUrl): List<Cookie> {
            synchronized(lock) {
''',
    '''        override fun loadForRequest(url: HttpUrl): List<Cookie> {
            if (url.host == "127.0.0.1" || url.host == "localhost" || url.host == "::1") return emptyList() // [63v9] 防串话回声
            synchronized(lock) {
''')
old_seed = '''        fun seed(url: HttpUrl, cookieHeader: String) {
            val parsed = cookieHeader.split(';').mapNotNull { pair ->
                val name = pair.substringBefore('=').trim()
                val value = pair.substringAfter('=', "").trim()
                if (name.isEmpty()) null else try {
                    Cookie.Builder().name(name).value(value)
                        .hostOnlyDomain(url.host).path("/").build()
                } catch (e: IllegalArgumentException) {
                    null
                }
            }
            if (parsed.isNotEmpty()) saveFromResponse(url, parsed)
        }
'''
new_seed = '''        fun seed(url: HttpUrl, cookieHeader: String) {
            if (url.host == "127.0.0.1" || url.host == "localhost" || url.host == "::1") return // [63v9] 代理场景由上游 host 种
            val parsed = ArrayList<Cookie>()
            synchronized(lock) {
                for (pair in cookieHeader.split(';')) {
                    val name = pair.substringBefore('=').trim()
                    val value = pair.substringAfter('=', "").trim()
                    if (name.isEmpty()) continue
                    val seedKey = url.host + "|" + name
                    if (lastSeeded[seedKey] == value) continue // [63v9] 变了才种
                    try {
                        parsed.add(Cookie.Builder().name(name).value(value)
                            .hostOnlyDomain(url.host).path("/").build())
                        lastSeeded[seedKey] = value
                    } catch (e: IllegalArgumentException) {
                    }
                }
            }
            if (parsed.isNotEmpty()) saveFromResponse(url, parsed)
        }
'''
rep(old_seed, new_seed)
rep('''    @JvmStatic
    fun seedPlayerCookies(url: HttpUrl, cookieHeader: String?) {
        if (cookieHeader.isNullOrBlank()) return
''',
    '''    @JvmStatic
    fun seedPlayerCookies(url: HttpUrl, cookieHeader: String?) {
        if (cookieHeader.isNullOrBlank()) return
        if (url.host == "127.0.0.1" || url.host == "localhost" || url.host == "::1") return // [63v9]
''')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63] HttpClients [63v9] 爬虫超时/Cookie/封面注入完成')
PYEOF

python3 - "$STREAM_PROXY" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v9]', 'isSensitiveHeader', 'sameSite']
if '[63v9]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: StreamProxy 已有 [63v9] 但缺 %r，部分应用态' % missing, file=sys.stderr); sys.exit(1)
    print('[63] StreamProxy [63v9] 已应用，跳过'); sys.exit(0)
def rep(old, new):
    global s
    if s.count(old) != 1:
        print('[63] ERROR: StreamProxy 锚点出现 %d 次，应为 1：%r' % (s.count(old), old[:80]), file=sys.stderr); sys.exit(1)
    s = s.replace(old, new)
rep('''                        if (setCookie.isNotEmpty() && effectiveParams["cookie"].isNullOrEmpty() && effectiveParams["Cookie"].isNullOrEmpty()) {
                            effectiveParams["cookie"] = setCookie
                        }
''',
    '''                        // [63v9] Set-Cookie 同名覆盖合并：轮换值进传播
                        // query，跨 host 分片也能拿到新值（原仅无 cookie 时并入）
                        if (setCookie.isNotEmpty()) {
                            val merged = LinkedHashMap<String, String>()
                            fun mergeCookies(raw: String?) {
                                raw?.split(';')?.forEach { pair ->
                                    val n = pair.substringBefore('=').trim()
                                    if (n.isNotEmpty() && pair.contains('=')) merged[n] = pair.trim()
                                }
                            }
                            mergeCookies(effectiveParams["cookie"] ?: effectiveParams["Cookie"])
                            mergeCookies(setCookie)
                            effectiveParams["cookie"] = merged.values.joinToString("; ")
                        }
''')
rep('    private val SENSITIVE_HEADERS = setOf("authorization", "token", "x-token", "x-api-key", "api-key", "x-auth-token")\n',
    '''    // [63v9] 敏感头扩集+模式兜底：原只认 6 名，cookie/x-session/
    // sign 等跨 host 照传。含敏感词的无害头跨 host 被丢，安全侧取舍。
    private val SENSITIVE_HEADERS = setOf(
        "cookie", "authorization", "token", "x-token", "auth-token", "x-auth-token",
        "access-token", "x-access-token", "refresh-token", "id-token",
        "x-api-key", "api-key", "apikey", "x-apikey", "secret", "x-secret",
        "client-secret", "signature", "x-signature", "sign", "x-sign",
        "session", "x-session", "session-id", "x-session-id",
        "x-csrf-token", "x-xsrf-token", "csrf-token", "credential",
        "password", "x-password", "private-key", "bearer", "jwt", "ticket",
    )
    private val SENSITIVE_WORDS = listOf(
        "token", "secret", "signature", "auth", "session", "credential",
        "password", "passwd", "apikey", "api-key", "private-key",
        "csrf", "xsrf", "jwt", "bearer", "cookie",
    )

    private fun isSensitiveHeader(lower: String): Boolean =
        lower in SENSITIVE_HEADERS || SENSITIVE_WORDS.any { it in lower }

    // [63v9] cookie 同站传播（清单 host 种、CDN 子域分片要带）；
    // 末两段域近似，co.uk 类二级后缀可能误判，明说。
    private fun sameSite(baseHost: String?, targetHost: String?): Boolean {
        if (baseHost.isNullOrEmpty() || targetHost.isNullOrEmpty()) return false
        val a = baseHost.lowercase(); val b = targetHost.lowercase()
        if (a == b) return true
        fun registrable(host: String): String {
            val parts = host.split('.')
            return if (parts.size <= 2) host else parts.takeLast(2).joinToString(".")
        }
        return registrable(a) == registrable(b)
    }
''')
rep('''            val sameHost = baseUri.host != null && baseUri.host.equals(resolved.host, ignoreCase = true)
            return LocalAddress.get() + "proxy?go=live&type=" + type + headerQuery(params, sameHost) +
''',
    '''            val sameHost = baseUri.host != null && baseUri.host.equals(resolved.host, ignoreCase = true)
            return LocalAddress.get() + "proxy?go=live&type=" + type + headerQuery(params, sameHost, sameSite(baseUri.host, resolved.host)) + // [63v9]
''')
rep('return LocalAddress.get() + "proxy?go=live&type=" + type + headerQuery(params, sameHost = false) + "&url=" + URLEncoder.encode(url, "UTF-8")',
    'return LocalAddress.get() + "proxy?go=live&type=" + type + headerQuery(params, sameHost = false, sameSite = false) + "&url=" + URLEncoder.encode(url, "UTF-8") // [63v9]')
rep('''    private fun headerQuery(params: Map<String, String>?, sameHost: Boolean): String {
        val sb = StringBuilder()
        for ((lower, nameValue) in collectHeaders(params, propagate = true)) {
            if (lower in SENSITIVE_HEADERS && !sameHost) continue
''',
    '''    private fun headerQuery(params: Map<String, String>?, sameHost: Boolean, sameSite: Boolean): String { // [63v9]
        val sb = StringBuilder()
        for ((lower, nameValue) in collectHeaders(params, propagate = true)) {
            if (isSensitiveHeader(lower) && !sameHost && !(lower == "cookie" && sameSite)) continue
''')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63] StreamProxy [63v9] 敏感头/Set-Cookie 完成')
PYEOF

python3 - "$REMOTE_SERVER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v9]', 'params.keys']
if '[63v9]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: RemoteServer 已有 [63v9] 但缺 %r，部分应用态' % missing, file=sys.stderr); sys.exit(1)
    print('[63] RemoteServer [63v9] 已应用，跳过'); sys.exit(0)
def rep(old, new, count=1):
    global s
    if s.count(old) != count:
        print('[63] ERROR: RemoteServer 锚点出现 %d 次，应为 %d：%r' % (s.count(old), count, old[:80]), file=sys.stderr); sys.exit(1)
    s = s.replace(old, new)
rep('url.orEmpty().takeLast(80)', 'url.orEmpty().substringBefore(\'?\').takeLast(80)', count=2) # [63v9] 日志脱敏
rep('''        val params = HashMap<String, String>(session.headers)
        params.putAll(session.parms)
''',
    '''        val params = HashMap<String, String>(session.headers)
        params.putAll(session.parms)
        // [63v9] go=live 入站 Cookie/Authorization 是 jar 回声，权威值
        // 只认 query；query 没带时剔除，断上一台 cookie 串话环
        if (params.containsKey("go")) {
            if (!session.parms.containsKey("cookie") && !session.parms.containsKey("Cookie")) {
                params.remove("cookie"); params.remove("Cookie")
            }
            if (!session.parms.containsKey("authorization") && !session.parms.containsKey("Authorization")) {
                params.remove("authorization"); params.remove("Authorization")
            }
        }
''')
rep('AppLog.i("echo-proxy-danmu params: " + params.toString())',
    'AppLog.i("echo-proxy-danmu params: " + params.keys.toString()) // [63v9] 只打 key 集')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63] RemoteServer [63v9] 断串话/脱敏完成')
PYEOF

python3 - "$MEDIA_SOURCES" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v9]', 'dashMediaSource', 'isDashUri']
if '[63v9]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: MediaSources 已有 [63v9] 但缺 %r，部分应用态' % missing, file=sys.stderr); sys.exit(1)
    print('[63] MediaSources [63v9] 已应用，跳过'); sys.exit(0)
def rep(old, new):
    global s
    if s.count(old) != 1:
        print('[63] ERROR: MediaSources 锚点出现 %d 次，应为 1：%r' % (s.count(old), old[:80]), file=sys.stderr); sys.exit(1)
    s = s.replace(old, new)
rep('''    fun progressiveMediaSource(uri: String, headers: Map<String, String>?): MediaSource =
        getMediaSource(uri, headers, false, false, C.TYPE_OTHER)
''',
    '''    fun progressiveMediaSource(uri: String, headers: Map<String, String>?): MediaSource =
        getMediaSource(uri, headers, false, false, C.TYPE_OTHER)

    // [63v9] DASH 回落入口：嵌套代理 .mpd 判错时换 DASH 重试
    fun dashMediaSource(uri: String, headers: Map<String, String>?): MediaSource =
        getMediaSource(uri, headers, false, false, C.TYPE_DASH)
''')
rep('''            return when {
                path.endsWith(".mpd") || type == "mpd" || type == "dash" ||
                    format == "mpd" || format == "dash" -> C.TYPE_DASH
''',
    '''            return when {
                path.endsWith(".mpd") || type == "mpd" || type == "dash" ||
                    format == "mpd" || format == "dash" || isDashUri(fileName) -> C.TYPE_DASH // [63v9]
''')
rep('''        fun isHlsUri(uri: String): Boolean {
''',
    '''        // [63v9] 嵌套代理 url 参数递归判 DASH（与 isHlsUri 同口径）
        fun isDashUri(uri: String): Boolean {
            val path = Uri.parse(uri).path?.lowercase(Locale.ROOT) ?: return false
            if (path.endsWith(".mpd")) return true
            val type = extractQueryParam(uri, "type")?.lowercase(Locale.ROOT)
            val format = extractQueryParam(uri, "format")?.lowercase(Locale.ROOT)
            if (type == "mpd" || type == "dash" || format == "mpd" || format == "dash") return true
            extractQueryParam(uri, "url")?.let { if (isDashUri(it)) return true }
            return false
        }

        @JvmStatic
        fun isHlsUri(uri: String): Boolean {
''')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63] MediaSources [63v9] DASH 判定完成')
PYEOF

python3 - "$PLAYER_ENGINE" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v9]', 'ERROR_CODE_BEHIND_LIVE_WINDOW', 'retriedAsDash', '2500']
if '[63v9]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: PlayerEngine 已有 [63v9] 但缺 %r，部分应用态' % missing, file=sys.stderr); sys.exit(1)
    print('[63] PlayerEngine [63v9] 已应用，跳过'); sys.exit(0)
def rep(old, new, count=1):
    global s
    if s.count(old) != count:
        print('[63] ERROR: PlayerEngine 锚点出现 %d 次，应为 %d：%r' % (s.count(old), count, old[:80]), file=sys.stderr); sys.exit(1)
    s = s.replace(old, new)
rep('    private var retriedAsProgressive = false // [63v7] 与 retriedAsHls 对称，防双向乒乓\n',
    '    private var retriedAsProgressive = false // [63v7] 与 retriedAsHls 对称，防双向乒乓\n    private var retriedAsDash = false // [63v9]\n')
rep('        retriedAsProgressive = false // [63v7]\n',
    '        retriedAsProgressive = false // [63v7]\n        retriedAsDash = false // [63v9]\n')
rep('                DefaultLoadControl.DEFAULT_BUFFER_FOR_PLAYBACK_AFTER_REBUFFER_MS,\n',
    '                2500, // [63v9] 重缓冲恢复 5 秒->2.5 秒，弱网少等一半\n')
# 日志脱敏：query 含 cookie/传播头明文
rep('AppLog.i("echo-setDataSource:$path")',
    'AppLog.i("echo-setDataSource:" + path.substringBefore(\'?\')) // [63v9] 脱敏')
rep('AppLog.e("Tvbox-runtime", "echo-Exo player error: $currentPlayPath", error)',
    'AppLog.e("Tvbox-runtime", "echo-Exo player error: " + currentPlayPath?.substringBefore(\'?\'), error) // [63v9]')
rep('AppLog.i("echo-iso-bdav-retry:$path")',
    'AppLog.i("echo-iso-bdav-retry:" + path.substringBefore(\'?\')) // [63v9]')
rep('AppLog.i("echo-Exo retry as Progressive: $path")',
    'AppLog.i("echo-Exo retry as Progressive: " + path.substringBefore(\'?\')) // [63v9]')
rep('AppLog.i("echo-Exo retry as HLS: $path")',
    'AppLog.i("echo-Exo retry as HLS: " + path.substringBefore(\'?\')) // [63v9]')
# 直播窗口落后恢复（FongMi 同口径：seek 默认位 + prepare，不换线）
rep('''        if (retryAsBdav(error)) {
            return
        }
''',
    '''        // [63v9] 直播窗口落后：seek 到直播默认位恢复，不报错换线
        if (error.errorCode == PlaybackException.ERROR_CODE_BEHIND_LIVE_WINDOW) {
            val exo = internalPlayer
            if (exo != null) {
                AppLog.i("echo-Exo behind live window, seek to default")
                exo.seekToDefaultPosition()
                exo.prepare()
                return
            }
        }
        if (retryAsBdav(error)) {
            return
        }
''')
# 格式回落保进度/暂停 + DASH
rep('''            initialType == C.TYPE_OTHER && !retriedAsHls -> {
                retriedAsHls = true
                AppLog.i("echo-Exo retry as HLS: " + path.substringBefore('?')) // [63v9]
                mediaSources.hlsMediaSource(path, copyHeaders(currentHeaders))
            }
''',
    '''            initialType == C.TYPE_DASH && !retriedAsProgressive -> { // [63v9]
                retriedAsProgressive = true
                AppLog.i("echo-Exo retry as Progressive: " + path.substringBefore('?'))
                mediaSources.progressiveMediaSource(path, copyHeaders(currentHeaders))
            }
            initialType == C.TYPE_OTHER && !retriedAsDash && MediaSources.isDashUri(path) -> { // [63v9]
                retriedAsDash = true
                AppLog.i("echo-Exo retry as DASH: " + path.substringBefore('?'))
                mediaSources.dashMediaSource(path, copyHeaders(currentHeaders))
            }
            initialType == C.TYPE_OTHER && !retriedAsHls -> {
                retriedAsHls = true
                AppLog.i("echo-Exo retry as HLS: " + path.substringBefore('?')) // [63v9]
                mediaSources.hlsMediaSource(path, copyHeaders(currentHeaders))
            }
''')
rep('''        mediaSource = alternate
        retryAsHlsListener?.invoke()
        exo.setMediaSource(alternate, startPositionMs)
        startPositionApplied = true
        exo.prepare()
        exo.playWhenReady = true
        return true
''',
    '''        mediaSource = alternate
        retryAsHlsListener?.invoke()
        // [63v9] 保当前进度与暂停态：原回落跳回片头且强制播放
        val resumeMs = if (exo.currentPosition > 0) exo.currentPosition else startPositionMs
        val keepPlaying = exo.playWhenReady
        exo.setMediaSource(alternate, resumeMs)
        startPositionApplied = true
        exo.prepare()
        exo.playWhenReady = keepPlaying
        return true
''')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63] PlayerEngine [63v9] 窗口恢复/重缓冲/回落/脱敏完成')
PYEOF

python3 - "$LIVE_ACTIVITY" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[63v9]' in s:
    print('[63] LivePlayActivity [63v9] 已应用，跳过'); sys.exit(0)
old = '''        if (!changeSource) {
            vm.setPlayingGroupIndex(channelGroupIndex)
'''
new = '''        if (!changeSource) {
            vm.resetSourceSwitchAttempts() // [63v9] 手动切台清 attempts，防首到期直接跳台
            vm.setPlayingGroupIndex(channelGroupIndex)
'''
if s.count(old) != 1:
    print('[63] ERROR: LivePlayActivity 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr); sys.exit(1)
s = s.replace(old, new)
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63] LivePlayActivity [63v9] attempts 清零完成')
PYEOF

python3 - "$PY_APP" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[63v9]' in s:
    print('[63] app.py [63v9] 已应用，跳过'); sys.exit(0)
def rep(old, new):
    global s
    if s.count(old) != 1:
        print('[63] ERROR: app.py 锚点出现 %d 次，应为 1：%r' % (s.count(old), old[:80]), file=sys.stderr); sys.exit(1)
    s = s.replace(old, new)
rep('''def redirectResponse(tUrl, maxRedirects=5):
  # BugReview P3:重定向跟随加次数上限,防循环重定向触发 RecursionError
  rsp = requests.get(tUrl, allow_redirects=False, verify=False, timeout=PLUGIN_DOWNLOAD_TIMEOUT)
  if 'Location' in rsp.headers and maxRedirects > 0:
    return redirectResponse(rsp.headers['Location'], maxRedirects - 1)
  else:
    return rsp

def downloadFile(name,url):
    try:
        rsp = redirectResponse(url)
        with open(name,'wb') as f:
            f.write(rsp.content)
        print(url)
    except:
        print(name + ' =======================================> error')
        print(url)
''',
    '''def redirectResponse(tUrl, maxRedirects=5, headers=None):
  # BugReview P3:重定向跟随加次数上限,防循环重定向触发 RecursionError
  rsp = requests.get(tUrl, allow_redirects=False, verify=False, timeout=PLUGIN_DOWNLOAD_TIMEOUT, headers=headers or {})
  if 'Location' in rsp.headers and maxRedirects > 0:
    return redirectResponse(rsp.headers['Location'], maxRedirects - 1, headers)
  else:
    return rsp

def downloadFile(name,url):
    # [63v9] 条件下载+保缓存：带 ETag/Last-Modified，304 不重下；
    # 失败/非200/空内容不覆盖旧缓存（原无条件下载且错误页也写盘）
    metaName = name + '.meta.json'
    headers = {}
    try:
        with open(metaName, 'r') as f:
            meta = json.load(f)
        if meta.get('etag'):
            headers['If-None-Match'] = meta['etag']
        if meta.get('lastModified'):
            headers['If-Modified-Since'] = meta['lastModified']
    except Exception:
        pass
    try:
        rsp = redirectResponse(url, headers=headers)
        if rsp.status_code == 304 and os.path.exists(name):
            return
        if rsp.status_code != 200 or not rsp.content:
            print(name + ' =======================================> keep cache, status ' + str(rsp.status_code))
            return
        tmpName = name + '.tmp'
        with open(tmpName,'wb') as f:
            f.write(rsp.content)
        os.replace(tmpName, name)
        try:
            with open(metaName, 'w') as f:
                json.dump({'etag': rsp.headers.get('ETag'), 'lastModified': rsp.headers.get('Last-Modified')}, f)
        except Exception:
            pass
        print(url)
    except Exception:
        print(name + ' =======================================> error, keep cache')
        print(url)
''')
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63] app.py [63v9] 插件条件下载完成')
PYEOF

python3 - "$PY_SPIDER" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
if '[63v9] self.local' in s:
    print('[63] spider.py [63v9] 已应用，跳过'); sys.exit(0)
old = '''class _Local:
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
'''
new = '''class _Local:
    """self.local：按站点隔离的小型 JSON 存储，落现有 /cache KV。

    [63v9] self.local 进程内缓存：鉴权频繁读写原每回走 loopback
    HTTP，60 秒 TTL 读穿缓存，set/delete 同步更新，过期回 KV。
    """

    _mem = {}
    _mem_lock = _threading.Lock()

    def __init__(self, spider):
        self._spider = spider

    def _key(self, key):
        site = getattr(self._spider, 'siteKey', None) or type(self._spider).__name__
        return 'local_%s_%s' % (site, key)

    def get(self, key):
        k = self._key(key)
        with _Local._mem_lock:
            hit = _Local._mem.get(k)
            if hit is not None and time.time() - hit[0] < 60:
                return hit[1]
        value = self._spider.getCache(k)
        result = value['v'] if isinstance(value, dict) and 'v' in value else None
        with _Local._mem_lock:
            _Local._mem[k] = (time.time(), result)
        return result

    def set(self, key, value):
        k = self._key(key)
        self._spider.setCache(k, {'v': value})
        with _Local._mem_lock:
            _Local._mem[k] = (time.time(), value)

    def delete(self, key):
        k = self._key(key)
        self._spider.delCache(k)
        with _Local._mem_lock:
            _Local._mem.pop(k, None)
'''
if s.count(old) != 1:
    print('[63] ERROR: spider.py _Local 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr); sys.exit(1)
s = s.replace(old, new)
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63] spider.py [63v9] self.local 缓存完成')
PYEOF

info "[63v9] P1/P2 网络层残留完成"

# --- [63v10] 超时链 P0+P1 一批全修（用户 2026-12-16 定）---
# 审计报告 timeout_chain_audit：外层必须 > 宿主 ≥ 串行前置+单请求×重试。
# 数值口径：spider 宿主下限 30 秒（jar 同，显式大值保留；搜索多源封顶
# 30 秒覆盖显式大值）；搜索外层 40 秒；Http 重试总预算 38 秒（单尝试
# callTimeout 18 秒、最多 2 次）；type4 extend 前置封顶 10 秒；播放解析
# 外层 type3 35 秒起/type4 45 秒；起播切线 35 秒；详情 fallback 宿主
# 6 秒、外层 8 秒；直播列表整调用 30-55 秒；JS 单请求默认恢复 10 秒、
# py 默认 10 秒、插件下载 15 秒。脚本显式 timeout 大于宿主时底层僵尸
# 请求为结构残留（无 deadline 传播），不在本批。
V10_BASE="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc"
SEARCH_LOADER="${V10_BASE}/sourcedata/SearchLoader.kt"
SEARCH_VM="${V10_BASE}/ui/SearchViewModel.kt"
DETAIL_VM="${V10_BASE}/ui/DetailViewModel.kt"
HTTP_KT="${V10_BASE}/util/net/Http.kt"
HTTP_POLICY="${V10_BASE}/util/net/HttpPolicy.kt"
SOURCE_HELPER="${V10_BASE}/sourcedata/SourceHelper.kt"
PLAY_LOADER="${V10_BASE}/sourcedata/PlayLoader.kt"
PLAY_TIMEOUTS="${V10_BASE}/player/PlaybackTimeouts.kt"
PLAY_CONTROLLER="${V10_BASE}/player/PlaybackController.kt"
LIVE_PROXY_LOADER="${V10_BASE}/ui/LiveProxyLoader.kt"
JS_CONNECT="${AVBOX_DIR}/app/src/main/java/com/github/catvod/crawler/js/Connect.kt"
PY_BRIDGE="${AVBOX_DIR}/app/src/python/java/com/undcover/freedom/pyramid/PyNetBridge.kt"
for f in "$SEARCH_LOADER" "$SEARCH_VM" "$DETAIL_VM" "$HTTP_KT" "$HTTP_POLICY" "$SOURCE_HELPER" "$PLAY_LOADER" "$PLAY_TIMEOUTS" "$PLAY_CONTROLLER" "$LIVE_PROXY_LOADER" "$JS_CONNECT" "$PY_BRIDGE" "$SORT_LOADER" "$LIST_LOADER" "$DETAIL_LOADER" "$PY_SPIDER" "$PY_APP"; do
    [ -f "$f" ] || die "缺文件：$f"
done

python3 - "$SEARCH_LOADER" "$SEARCH_VM" "$DETAIL_VM" <<'PYEOF'
import sys
def load(path, tokens):
    s = open(path, encoding='utf-8').read()
    if '[63v10]' in s:
        missing = [t for t in tokens if t not in s]
        if missing:
            print('[63] ERROR: %s 已有 [63v10] 但缺 %r，部分应用态' % (path, missing), file=sys.stderr); sys.exit(1)
        print('[63v10] %s 已应用，跳过' % path); return None
    return s
def rep(s, old, new, path):
    if s.count(old) != 1:
        print('[63] ERROR: %s 锚点出现 %d 次，应为 1: %r' % (path, s.count(old), old[:90]), file=sys.stderr); sys.exit(1)
    return s.replace(old, new)
def save(path, s, tokens):
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: %s 后验缺 %r' % (path, missing), file=sys.stderr); sys.exit(1)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    print('[63v10] %s 已应用' % path)

# SearchLoader：spider 宿主封顶 30 秒，api/type4 整调用封顶 30 秒
path = sys.argv[1]
tokens = ['[63v10]', '"echo--getSearch--"', 'withTimeoutOrNull(30_000L)'] # [63v18] 宿主封顶30/15双形态认账，精确数值由v18块断言
s = load(path, tokens)
if s is not None:
    s = rep(s, 'import com.github.avbox.osc.bean.SourceBean\n',
            'import com.github.avbox.osc.bean.SourceBean\nimport com.github.avbox.osc.util.BoundedCall\n', path)
    s = rep(s, 'import kotlinx.coroutines.withContext\n',
            'import kotlinx.coroutines.withContext\nimport kotlinx.coroutines.withTimeoutOrNull\n', path)
    s = rep(s, 'import java.util.concurrent.ConcurrentHashMap\n',
            'import java.util.concurrent.Callable\nimport java.util.concurrent.ConcurrentHashMap\n', path)
    s = rep(s, """            val search = withContext(Dispatchers.IO) {
                val spider = ApiConfig.get().getCSP(sourceBean)
                SpiderReaper.track(spider) { spider.searchContent(wd, false) }
            }""",
            """            // [63v10] 搜索宿主封顶 30 秒（多源并行，显式大 timeout 同样封顶，
            // 与 FongMi 搜索 30 秒同口径）；外层 40 秒承接
            val search = withContext(Dispatchers.IO) {
                BoundedCall.call(Callable<String> {
                    val spider = ApiConfig.get().getCSP(sourceBean)
                    SpiderReaper.track(spider) { spider.searchContent(wd, false) }
                }, 30_000L, "echo--getSearch--" + sourceBean.key)
            }""", path)
    s = rep(s, """            val body = SourceHelper.siteGet(sourceBean) {
                params("wd", wd)
                if (type == 1) {
                    params("ac", "detail")
                }
            }""",
            """            // [63v10] api 搜索整调用封顶 30 秒，不让重试叠乘罩不住外层
            val body = withTimeoutOrNull(30_000L) {
                SourceHelper.siteGet(sourceBean) {
                    params("wd", wd)
                    if (type == 1) {
                        params("ac", "detail")
                    }
                }
            } ?: run {
                resultParser.postEmptySearchResult(result, sourceBean.key, searchToken)
                return
            }""", path)
    s = rep(s, """        val (extend, queryWd) = withContext(Dispatchers.IO) {
            var queryWd = wd
            try {
                queryWd = URLEncoder.encode(queryWd, "UTF-8")
            } catch (e: UnsupportedEncodingException) {
                AppLog.e("SourceViewModel", e)
            }
            SourceHelper.fixUrlDirect(extendCache, gson, sourceBean.ext) to queryWd
        }

        try {
            val body = SourceHelper.siteGet(sourceBean) {
                params("wd", queryWd)
                params("ac", "detail")
                params("quick", "false")
                if (extend != null && extend.isNotEmpty()) {
                    params("extend", extend)
                }
            }""",
            """        try {
            // [63v10] type4 串行前置+siteGet 整调用封顶 30 秒；extend 拉取
            // 改有界 getFixUrl 10 秒（原 fixUrlDirect 无封顶）
            val body = withTimeoutOrNull(30_000L) {
                val (extend, queryWd) = withContext(Dispatchers.IO) {
                    var queryWd = wd
                    try {
                        queryWd = URLEncoder.encode(queryWd, "UTF-8")
                    } catch (e: UnsupportedEncodingException) {
                        AppLog.e("SourceViewModel", e)
                    }
                    SourceHelper.getFixUrl(extendCache, gson, sourceBean.ext, 10L) to queryWd
                }
                SourceHelper.siteGet(sourceBean) {
                    params("wd", queryWd)
                    params("ac", "detail")
                    params("quick", "false")
                    if (extend != null && extend.isNotEmpty()) {
                        params("extend", extend)
                    }
                }
            } ?: run {
                resultParser.postEmptySearchResult(result, sourceBean.key, searchToken)
                return
            }""", path)
    save(path, s, tokens)

# SearchViewModel：外层 30->40 秒
path = sys.argv[2]
tokens = ['[63v10]', 'SEARCH_TIMEOUT_MS = 40_000L']
s = load(path, tokens)
if s is not None:
    s = rep(s, 'private const val SEARCH_TIMEOUT_MS = 30_000L',
            'private const val SEARCH_TIMEOUT_MS = 40_000L // [63v10] 宿主封顶 30 秒+回帖缓冲，原 30 秒与宿主相等误掐', path)
    save(path, s, tokens)

# DetailViewModel：换源搜索外层 40 秒、fallback 外层 8 秒、fallback 不重试
path = sys.argv[3]
tokens = ['[63v10]', 'DETAIL_FALLBACK_DETAIL_TIMEOUT_MS = 8000L', 'SOURCE_SEARCH_TIMEOUT_MS = 40_000L']
s = load(path, tokens)
if s is not None:
    s = rep(s, 'private const val DETAIL_FALLBACK_DETAIL_TIMEOUT_MS = 6000L',
            'private const val DETAIL_FALLBACK_DETAIL_TIMEOUT_MS = 8000L // [63v10] 宿主探活 6 秒+缓冲，原与宿主相等竞态', path)
    s = rep(s, 'private const val SOURCE_SEARCH_TIMEOUT_MS = 30_000L',
            'private const val SOURCE_SEARCH_TIMEOUT_MS = 40_000L // [63v10] 搜索宿主封顶 30 秒+缓冲', path)
    s = rep(s, """            if (fallbackLoadingCandidate) {
                if (retryDetailOnce("empty-candidate")) return
                fallbackLoadingCandidate = false""",
            """            if (fallbackLoadingCandidate) {
                // [63v10] fallback 候选空结果不再重试：重试走非 fallback
                // 30 秒宿主而外层计时不重置，必在重试中途被砍
                fallbackLoadingCandidate = false""", path)
    save(path, s, tokens)
PYEOF

python3 - "$HTTP_POLICY" "$HTTP_KT" "$SOURCE_HELPER" <<'PYEOF'
import sys
def load(path, tokens):
    s = open(path, encoding='utf-8').read()
    if '[63v10]' in s:
        missing = [t for t in tokens if t not in s]
        if missing:
            print('[63] ERROR: %s 已有 [63v10] 但缺 %r，部分应用态' % (path, missing), file=sys.stderr); sys.exit(1)
        print('[63v10] %s 已应用，跳过' % path); return None
    return s
def rep(s, old, new, path):
    if s.count(old) != 1:
        print('[63] ERROR: %s 锚点出现 %d 次，应为 1: %r' % (path, s.count(old), old[:90]), file=sys.stderr); sys.exit(1)
    return s.replace(old, new)
def save(path, s, tokens):
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: %s 后验缺 %r' % (path, missing), file=sys.stderr); sys.exit(1)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    print('[63v10] %s 已应用' % path)

path = sys.argv[1]
tokens = ['[63v10]', 'MAX_RETRY = 1', 'ATTEMPT_CALL_TIMEOUT_MS', 'TOTAL_TIMEOUT_MS']
s = load(path, tokens)
if s is not None:
    s = rep(s, 'import java.net.SocketTimeoutException\n',
            'import java.io.InterruptedIOException\nimport java.net.SocketTimeoutException\n', path)
    s = rep(s, '    const val MAX_RETRY = 3\n',
            '    // [63v10] 重试总预算：单尝试 callTimeout 18 秒、最多 2 次、总截止\n'
            '    // 38 秒 < 首页看门狗 40 秒；原 4 次×30 秒叠乘罩不住任何外层\n'
            '    const val MAX_RETRY = 1\n'
            '    const val ATTEMPT_CALL_TIMEOUT_MS = 18_000L\n'
            '    const val TOTAL_TIMEOUT_MS = 38_000L\n'
            '    const val ONCE_CALL_TIMEOUT_MS = 30_000L\n', path)
    s = rep(s, '        return retryCount < MAX_RETRY && e is SocketTimeoutException\n',
            '        return retryCount < MAX_RETRY && (e is SocketTimeoutException ||\n'
            '            (e is InterruptedIOException && e.message?.contains("timeout") == true)) // [63v10] callTimeout 超时也算可重试\n', path)
    save(path, s, tokens)

path = sys.argv[2]
tokens = ['[63v10]', 'HttpPolicy.TOTAL_TIMEOUT_MS', 'HttpPolicy.ATTEMPT_CALL_TIMEOUT_MS', 'HttpPolicy.ONCE_CALL_TIMEOUT_MS']
s = load(path, tokens)
if s is not None:
    s = rep(s, 'import kotlinx.coroutines.withContext\n',
            'import kotlinx.coroutines.TimeoutCancellationException\nimport kotlinx.coroutines.withContext\nimport kotlinx.coroutines.withTimeout\n', path)
    s = rep(s, 'import java.io.IOException\n',
            'import java.io.IOException\nimport java.io.InterruptedIOException\n', path)
    s = rep(s, '        } catch (e: SocketTimeoutException) {\n            if (!HttpPolicy.shouldRetry(retryCount, e)) throw e',
            '        } catch (e: InterruptedIOException) { // [63v10] 含 SocketTimeout 与 callTimeout\n            if (!HttpPolicy.shouldRetry(retryCount, e)) throw e', path)
    s = rep(s, 'import okhttp3.Response\n',
            'import okhttp3.Response\n\nimport java.util.concurrent.TimeUnit\n', path)
    s = rep(s, """        return withContext(Dispatchers.IO) {
            val response = if (retry) awaitResponse(request, client, 0) else execute(request, client)
            response.use {
                if (HttpPolicy.shouldFail(it.code)) throw HttpException(it.code)
                read(it)
            }
        }""",
            """        return withContext(Dispatchers.IO) {
            // [63v10] 重试路径总截止 38 秒、单尝试 callTimeout 18 秒；
            // once 路径 callTimeout 30 秒封顶细流。超时转 SocketTimeout
            // 让调用方按失败处理，不冒充协程取消
            val boundedClient = client.newBuilder()
                .callTimeout(
                    if (retry) HttpPolicy.ATTEMPT_CALL_TIMEOUT_MS else HttpPolicy.ONCE_CALL_TIMEOUT_MS,
                    TimeUnit.MILLISECONDS,
                )
                .build()
            try {
                val response = if (retry) {
                    withTimeout(HttpPolicy.TOTAL_TIMEOUT_MS) { awaitResponse(request, boundedClient, 0) }
                } else {
                    execute(request, boundedClient)
                }
                response.use {
                    if (HttpPolicy.shouldFail(it.code)) throw HttpException(it.code)
                    read(it)
                }
            } catch (e: TimeoutCancellationException) {
                throw SocketTimeoutException("http total timeout")
            }
        }""", path)
    save(path, s, tokens)

path = sys.argv[3]
tokens = ['[63v10]', 'retry: Boolean = true', 'Http.once']
s = load(path, tokens)
if s is not None:
    s = rep(s, """    suspend fun siteGet(sourceBean: SourceBean, init: HttpRequest.() -> Unit = {}): String {
        return Http.get(requireNotNull(sourceBean.api) { "source api missing" }) {""",
            """    // [63v10] retry=false 走 Http.once 单发（播放解析用，防重试叠乘）
    suspend fun siteGet(sourceBean: SourceBean, retry: Boolean = true, init: HttpRequest.() -> Unit = {}): String {
        val api = requireNotNull(sourceBean.api) { "source api missing" }
        val requestInit: HttpRequest.() -> Unit = {""", path)
    # 闭合 requestInit 并分支调用：原 lambda 尾部 init() + } + }
    s = rep(s, """            init()
        }
    }

    @JvmStatic
    fun isDoubanSource""",
            """            init()
        }
        return if (retry) Http.get(api, requestInit) else Http.once(api, requestInit)
    }

    @JvmStatic
    fun isDoubanSource""", path)
    save(path, s, tokens)
PYEOF

python3 - "$PLAY_LOADER" "$PLAY_TIMEOUTS" "$PLAY_CONTROLLER" <<'PYEOF'
import sys
def load(path, tokens):
    s = open(path, encoding='utf-8').read()
    if '[63v10]' in s:
        missing = [t for t in tokens if t not in s]
        if missing:
            print('[63] ERROR: %s 已有 [63v10] 但缺 %r，部分应用态' % (path, missing), file=sys.stderr); sys.exit(1)
        print('[63v10] %s 已应用，跳过' % path); return None
    return s
def rep(s, old, new, path):
    if s.count(old) != 1:
        print('[63] ERROR: %s 锚点出现 %d 次，应为 1: %r' % (path, s.count(old), old[:90]), file=sys.stderr); sys.exit(1)
    return s.replace(old, new)
def save(path, s, tokens):
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: %s 后验缺 %r' % (path, missing), file=sys.stderr); sys.exit(1)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    print('[63v10] %s 已应用' % path)

path = sys.argv[1]
tokens = ['[63v10]', 'maxOf(sourceBean.playTimeoutSeconds(), 30) * 1000L', 'minOf(sourceBean.playTimeoutSeconds(), 10)', 'siteGet(sourceBean, retry = false)']
s = load(path, tokens)
if s is not None:
    s = rep(s, '}, sourceBean.playTimeoutSeconds() * 1000L, "echo--getPlay--" + sourceBean.key)',
            '}, maxOf(sourceBean.playTimeoutSeconds(), 30) * 1000L, "echo--getPlay--" + sourceBean.key) // [63v10] 播放解析宿主下限 30 秒', path)
    s = rep(s, 'val extend = SourceHelper.getFixUrl(extendCache, gson, sourceBean.ext, sourceBean.playTimeoutSeconds().toLong())',
            'val extend = SourceHelper.getFixUrl(extendCache, gson, sourceBean.ext, minOf(sourceBean.playTimeoutSeconds(), 10).toLong()) // [63v10] extend 前置封顶 10 秒', path)
    s = rep(s, '                SourceHelper.siteGet(sourceBean) {\n                    params("play", requestUrl)',
            '                SourceHelper.siteGet(sourceBean, retry = false) { // [63v10] 单发 30 秒封顶，串行总账 10+30 < 外层 45\n                    params("play", requestUrl)', path)
    save(path, s, tokens)

path = sys.argv[2]
tokens = ['[63v10]', 'SWITCH_LINE_PLAY_TIMEOUT_MS: Long = 35 * 1000L', 'RESOLVE_SPIDER_TIMEOUT_MS', 'RESOLVE_TYPE4_TIMEOUT_MS']
s = load(path, tokens)
if s is not None:
    s = rep(s, '        val SWITCH_LINE_PLAY_TIMEOUT_MS: Long = 20 * 1000L\n',
            '        val SWITCH_LINE_PLAY_TIMEOUT_MS: Long = 35 * 1000L // [63v10] > 播放单请求 30 秒，原 20 秒先判切线\n', path)
    s = rep(s, '        val RESOLVE_PLAY_URL_TIMEOUT_MS: Long = 15 * 1000L\n',
            '        val RESOLVE_PLAY_URL_TIMEOUT_MS: Long = 15 * 1000L\n\n'
            '        // [63v10] 解析外层分档：spider 宿主 30 秒起、type4 串行 10+30\n'
            '        @JvmField\n'
            '        val RESOLVE_SPIDER_TIMEOUT_MS: Long = 35 * 1000L\n\n'
            '        @JvmField\n'
            '        val RESOLVE_TYPE4_TIMEOUT_MS: Long = 45 * 1000L\n', path)
    save(path, s, tokens)

path = sys.argv[3]
tokens = ['[63v10]', 'RESOLVE_TYPE4_TIMEOUT_MS', 'RESOLVE_SPIDER_TIMEOUT_MS']
s = load(path, tokens)
if s is not None:
    s = rep(s, """    private fun resolvePlayUrlTimeoutMs(): Long {
        val bean = sourceBean() ?: return PlaybackTimeouts.RESOLVE_PLAY_URL_TIMEOUT_MS
        return Math.max(PlaybackTimeouts.RESOLVE_PLAY_URL_TIMEOUT_MS, (bean.playTimeoutSeconds() + 1L) * 1000L)
    }""",
            """    private fun resolvePlayUrlTimeoutMs(): Long {
        val bean = sourceBean() ?: return PlaybackTimeouts.RESOLVE_PLAY_URL_TIMEOUT_MS
        // [63v10] 外层按 type 分档且恒大于宿主：spider 宿主 max(30,显式)、
        // type4 串行 extend 10 + 单发 30、api 同步拼装保持 15 秒
        return when (bean.type) {
            3 -> Math.max(
                PlaybackTimeouts.RESOLVE_SPIDER_TIMEOUT_MS,
                (Math.max(bean.playTimeoutSeconds(), 30) + 5L) * 1000L,
            )
            4 -> PlaybackTimeouts.RESOLVE_TYPE4_TIMEOUT_MS
            else -> PlaybackTimeouts.RESOLVE_PLAY_URL_TIMEOUT_MS
        }
    }""", path)
    save(path, s, tokens)
PYEOF

python3 - "$LIVE_PROXY_LOADER" "$JS_CONNECT" "$PY_BRIDGE" <<'PYEOF'
import sys
def load(path, tokens):
    s = open(path, encoding='utf-8').read()
    if '[63v10]' in s:
        missing = [t for t in tokens if t not in s]
        if missing:
            print('[63] ERROR: %s 已有 [63v10] 但缺 %r，部分应用态' % (path, missing), file=sys.stderr); sys.exit(1)
        print('[63v10] %s 已应用，跳过' % path); return None
    return s
def rep(s, old, new, path):
    if s.count(old) != 1:
        print('[63] ERROR: %s 锚点出现 %d 次，应为 1: %r' % (path, s.count(old), old[:90]), file=sys.stderr); sys.exit(1)
    return s.replace(old, new)
def save(path, s, tokens):
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: %s 后验缺 %r' % (path, missing), file=sys.stderr); sys.exit(1)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    print('[63v10] %s 已应用' % path)

path = sys.argv[1]
tokens = ['[63v10]', 'withTimeoutOrNull(ApiConfig.get().liveConnectTimeoutSeconds * 1000L)']
s = load(path, tokens)
if s is not None:
    s = rep(s, 'import kotlinx.coroutines.withContext\n',
            'import kotlinx.coroutines.withContext\nimport kotlinx.coroutines.withTimeoutOrNull\n', path)
    s = rep(s, '                    val body = Http.get(realUrl)\n',
            '                    // [63v10] txt/jar 直播列表整调用封顶，与 py/js 同档 30-55 秒\n'
            '                    val body = withTimeoutOrNull(ApiConfig.get().liveConnectTimeoutSeconds * 1000L) { Http.get(realUrl) }\n'
            '                    if (body == null) {\n'
            '                        AppLog.e("echo-live-load-fail url=$realUrl err=list-timeout")\n'
            '                        handler.post { host.onEmpty() }\n'
            '                        return@launch\n'
            '                    }\n', path)
    save(path, s, tokens)

for path in sys.argv[2:]:
    tokens = ['[63v10]', 'base.readTimeoutMillis']
    s = load(path, tokens)
    if s is not None:
        s = rep(s, 'if (timeout == HttpClients.DEFAULT_MILLISECONDS && callTimeout <= 0) return base',
                'if (timeout == base.readTimeoutMillis.toLong() && callTimeout <= 0) return base // [63v10] 与 base 实际值比，原哨兵把默认 10 秒放大成爬虫 30 秒', path) \
            if 'callTimeout <=' in s and 'callTimeoutMs' not in s.split('return base')[0][-200:] else s
        if '[63v10]' not in s:
            s = rep(s, 'if (timeout == HttpClients.DEFAULT_MILLISECONDS && callTimeoutMs <= 0) return base',
                    'if (timeout == base.readTimeoutMillis.toLong() && callTimeoutMs <= 0) return base // [63v10] 与 base 实际值比，原哨兵把显式 10 秒放大成爬虫 30 秒', path)
            s = rep(s, '        if (timeout != HttpClients.DEFAULT_MILLISECONDS) {',
                    '        if (timeout != base.readTimeoutMillis.toLong()) { // [63v10]', path)
        else:
            s = rep(s, '            if (timeout != HttpClients.DEFAULT_MILLISECONDS) {',
                    '            if (timeout != base.readTimeoutMillis.toLong()) { // [63v10]', path)
        save(path, s, tokens)
PYEOF

python3 - "$SORT_LOADER" "$LIST_LOADER" "$DETAIL_LOADER" <<'PYEOF'
import sys
def load(path, tokens):
    s = open(path, encoding='utf-8').read()
    if '[63v10]' in s:
        missing = [t for t in tokens if t not in s]
        if missing:
            print('[63] ERROR: %s 已有 [63v10] 但缺 %r，部分应用态' % (path, missing), file=sys.stderr); sys.exit(1)
        print('[63v10] %s 已应用，跳过' % path); return None
    return s
def rep(s, old, new, path):
    if s.count(old) != 1:
        print('[63] ERROR: %s 锚点出现 %d 次，应为 1: %r' % (path, s.count(old), old[:90]), file=sys.stderr); sys.exit(1)
    return s.replace(old, new)
def save(path, s, tokens):
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: %s 后验缺 %r' % (path, missing), file=sys.stderr); sys.exit(1)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    print('[63v10] %s 已应用' % path)

# jar 下限 30 秒：else 分支同抬（保留 v1/v8 守卫 token 与结构）
for path in sys.argv[1:]:
    tokens = ['[63v10]']
    s = load(path, tokens)
    if s is None:
        continue
    s = rep(s, """        } else {
            sourceBean.playTimeoutSeconds()
        }""",
            """        } else {
            maxOf(sourceBean.playTimeoutSeconds(), 30) // [63v10] jar 同下限 30 秒，单请求已 30 秒
        }""", path)
    if 'DetailLoader' in path:
        s = rep(s, 'import kotlinx.coroutines.withContext\n',
                'import kotlinx.coroutines.withContext\nimport kotlinx.coroutines.withTimeoutOrNull\n', path)
        s = rep(s, """            if (fallback) {
                SourceHelper.getFixUrl(extendCache, gson, sourceBean.ext, 6L)
            } else {
                SourceHelper.getFixUrl(extendCache, gson, sourceBean.ext, sourceBean.playTimeoutSeconds().toLong())
            }""",
                """            if (fallback) {
                SourceHelper.getFixUrl(extendCache, gson, sourceBean.ext, 3L) // [63v10] fallback 串行总账封顶 6 秒
            } else {
                SourceHelper.getFixUrl(extendCache, gson, sourceBean.ext, minOf(sourceBean.playTimeoutSeconds(), 10).toLong()) // [63v10] extend 前置封顶 10 秒
            }""", path)
        s = rep(s, """        try {
            val body = SourceHelper.siteGet(sourceBean) {
                params("ac", if (type == 0) "videolist" else "detail")
                params("ids", id)
                if (extend != null && extend.isNotEmpty()) {
                    params("extend", extend)
                }
            }""",
                """        try {
            // [63v10] fallback api 串行总账 6 秒（extend 3 + siteGet 3），
            // 外层 8 秒承接；非 fallback 走 Http 总预算 38 秒
            val siteBody: suspend () -> String = {
                SourceHelper.siteGet(sourceBean) {
                    params("ac", if (type == 0) "videolist" else "detail")
                    params("ids", id)
                    if (extend != null && extend.isNotEmpty()) {
                        params("extend", extend)
                    }
                }
            }
            val body = if (fallback) {
                withTimeoutOrNull(3_000L) { siteBody() } ?: ""
            } else {
                siteBody()
            }""", path)
    else:
        s = rep(s, 'SourceHelper.getFixUrl(extendCache, gson, sourceBean.ext, sourceBean.playTimeoutSeconds().toLong())',
                'SourceHelper.getFixUrl(extendCache, gson, sourceBean.ext, minOf(sourceBean.playTimeoutSeconds(), 10).toLong()) // [63v10] extend 前置封顶 10 秒', path)
    save(path, s, tokens)
PYEOF

python3 - "$PY_SPIDER" "$PY_APP" <<'PYEOF'
import sys
def load(path, tokens):
    s = open(path, encoding='utf-8').read()
    if '[63v10]' in s:
        missing = [t for t in tokens if t not in s]
        if missing:
            print('[63] ERROR: %s 已有 [63v10] 但缺 %r，部分应用态' % (path, missing), file=sys.stderr); sys.exit(1)
        print('[63v10] %s 已应用，跳过' % path); return None
    return s
def rep(s, old, new, path):
    if s.count(old) != 1:
        print('[63] ERROR: %s 锚点出现 %d 次，应为 1: %r' % (path, s.count(old), old[:90]), file=sys.stderr); sys.exit(1)
    return s.replace(old, new)
def save(path, s, tokens):
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: %s 后验缺 %r' % (path, missing), file=sys.stderr); sys.exit(1)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    print('[63v10] %s 已应用' % path)

path = sys.argv[1]
tokens = ['[63v10]', "options.get('timeout') or 10000"]
s = load(path, tokens)
if s is not None:
    # py 单请求默认 15->10 秒：整调用 30 秒够三跳（原两跳吃满）
    for old, new in [
        ('    def fetch(self, url, headers=None, cookies=None, params=None, timeout=15, verify=True, stream=False,',
         '    def fetch(self, url, headers=None, cookies=None, params=None, timeout=10, verify=True, stream=False,  # [63v10] 默认 10 秒'),
        ('    def post(self, url, data=None, headers=None, cookies=None, params=None, json=None, timeout=15, verify=True, stream=False, allow_redirects=True):',
         '    def post(self, url, data=None, headers=None, cookies=None, params=None, json=None, timeout=10, verify=True, stream=False, allow_redirects=True):  # [63v10]'),
        ("timeout_ms = options.get('callTimeout') or options.get('timeout') or 15000",
         "timeout_ms = options.get('callTimeout') or options.get('timeout') or 10000  # [63v10]"),
        ("'timeoutMs': int(options.get('timeout') or 15000),",
         "'timeoutMs': int(options.get('timeout') or 10000),  # [63v10]"),
        ('def _spider_fetch3(self, url, headers=None, cookies=None, params=None, timeout=15,',
         'def _spider_fetch3(self, url, headers=None, cookies=None, params=None, timeout=10,  # [63v10]'),
        ('                  json=None, timeout=15, verify=True, stream=False, allow_redirects=True):',
         '                  json=None, timeout=10, verify=True, stream=False, allow_redirects=True):  # [63v10]'),
    ]:
        s = rep(s, old, new, path)
    save(path, s, tokens)

path = sys.argv[2]
tokens = ['[63v10]', 'PLUGIN_DOWNLOAD_TIMEOUT = 15']
s = load(path, tokens)
if s is not None:
    s = rep(s, 'PLUGIN_DOWNLOAD_TIMEOUT = 20',
            'PLUGIN_DOWNLOAD_TIMEOUT = 15  # [63v10] 首次 init 内下载+一跳请求 < 整调用 30 秒', path)
    save(path, s, tokens)
PYEOF

info "63v10 done"

# --- [63v11] CCTV 直播回归修复（用户 2026-12-16 报以前秒放现在
# 15KB/s 放不出；对照主体原版/FongMi：播放不设默认 UA、无
# CookieJar 式改写、直播清单不改写。63v7 自加的四处偏离官方
# 口径回退，保留 proxy 替换/自定义头/bom 单 GET/倒计时）---
# ①默认浏览器 UA 回退：主体/FongMi 播放无显式 UA 时发 okhttp UA，
#   v7 改 Chrome120 后 CCTV 类 CDN 限速；显式 UA 仍原样发送。
# ②全头透传泄漏 NanoHTTPD 合成头 remote-addr/http-client-ip 等
#   给上游 CDN，加入 denylist 不转发。
# ③主清单 query token 继承相对分片回退（主体不改、FongMi 不
#   改写清单；签名分片被加 query 会毁签名）。
# ④格式判定恢复主体宽口径：全串含 .m3u8/type=m3u8 判 HLS，
#   channelFormat=ts 不再否决 .m3u8 URL（v7 收窄误判 Progressive）。
# ⑤直播窗口 seek 恢复加上限 3 次，超限放行 ERROR 换源，
#   防 v9 无限循环重拉 manifest。
STREAM_PROXY="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/net/StreamProxy.kt"
MEDIA_SOURCES="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/player/engine/MediaSources.kt"
PLAYER_ENGINE="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/player/engine/PlayerEngine.kt"
for f in "$STREAM_PROXY" "$MEDIA_SOURCES" "$PLAYER_ENGINE"; do
  [ -f "$f" ] || die "缺文件：$f"
done

python3 - "$MEDIA_SOURCES" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v11]', 'isHlsUri(fileName)) return C.TYPE_HLS']
if '[63v11]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: MediaSources 已有 [63v11] 但缺 %r，部分应用态' % missing, file=sys.stderr); sys.exit(1)
    print('[63v11] MediaSources 已应用，跳过'); sys.exit(0)
def rep(old, new):
    global s
    if s.count(old) != 1:
        print('[63] ERROR: MediaSources 锚点出现 %d 次，应为 1：%r' % (s.count(old), old[:80]), file=sys.stderr); sys.exit(1)
    s = s.replace(old, new)
# ①默认 UA 回退主体/FongMi 口径：无显式 UA 不设，OkHttp 发默认 UA
rep('        httpFactory.setUserAgent(userAgent?.takeIf { it.isNotBlank() } ?: HttpClients.DEFAULT_USER_AGENT)\n',
    '        // [63v11] 无显式 UA 不设默认浏览器 UA（主体/FongMi 同口径，CCTV 类 CDN 对 Chrome UA 限速）\n        userAgent?.takeIf { it.isNotBlank() }?.let { httpFactory.setUserAgent(it) }\n')
# ④强 HLS 信号先于 Progressive Format 否决
rep('''            // [63v7] 源站显式声明 Progressive 格式时不再按 URL 猜 HLS/DASH
            if (isProgressiveFormat(headers)) return C.TYPE_OTHER
''',
    '''            // [63v11] 强 HLS 信号先行：channelFormat=ts 不否决 .m3u8 URL（主体宽口径）
            if (isHlsUri(fileName)) return C.TYPE_HLS
            // [63v7] 源站显式声明 Progressive 格式时不再按 URL 猜 HLS/DASH
            if (isProgressiveFormat(headers)) return C.TYPE_OTHER
''')
# ④isHlsUri 恢复宽口径：type/format=m3u8、全串含 .m3u8、/live/ 非 Progressive 扩展名
rep('''            if (PROGRESSIVE_EXTENSIONS.any { path.endsWith(it) }) return false
            if (path.endsWith(".m3u8") || path.endsWith(".m3u") || path.endsWith("/live.php")) return true
            val type = extractQueryParam(uri, "type")?.lowercase(Locale.ROOT)
            val format = extractQueryParam(uri, "format")?.lowercase(Locale.ROOT)
            if (type == "hls" || format == "hls") return true
            extractQueryParam(uri, "url")?.let { if (isHlsUri(it)) return true }
            val lastSegment = path.substringAfterLast('/')
            return path.contains("/live/") && !lastSegment.contains('.')
''',
    '''            val type = extractQueryParam(uri, "type")?.lowercase(Locale.ROOT)
            val format = extractQueryParam(uri, "format")?.lowercase(Locale.ROOT)
            if (type == "hls" || type == "m3u8" || format == "hls" || format == "m3u8") return true // [63v11]
            if (uri.lowercase(Locale.ROOT).contains(".m3u8")) return true // [63v11] 主体全串口径
            if (PROGRESSIVE_EXTENSIONS.any { path.endsWith(it) }) return false
            if (path.endsWith(".m3u") || path.endsWith("/live.php")) return true
            extractQueryParam(uri, "url")?.let { if (isHlsUri(it)) return true }
            return path.contains("/live/") // [63v11] /live/*.php 等跳转口判 HLS，flv/ts 已在上方否决
''')
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: MediaSources 后验缺 %r' % missing, file=sys.stderr); sys.exit(1)
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63v11] MediaSources 已应用')
PYEOF

python3 - "$STREAM_PROXY" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v11]', '"remote-addr"', '"http-client-ip"']
if '[63v11]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: StreamProxy 已有 [63v11] 但缺 %r，部分应用态' % missing, file=sys.stderr); sys.exit(1)
    print('[63v11] StreamProxy 已应用，跳过'); sys.exit(0)
def rep(old, new):
    global s
    if s.count(old) != 1:
        print('[63] ERROR: StreamProxy 锚点出现 %d 次，应为 1：%r' % (s.count(old), old[:80]), file=sys.stderr); sys.exit(1)
    s = s.replace(old, new)
# ②NanoHTTPD 合成头/转发头不泄漏上游
rep('    private val HOP_HEADERS = setOf("host", "connection", "content-length", "transfer-encoding", "accept-encoding", "te", "trailer", "upgrade", "proxy-authorization", "proxy-connection", "keep-alive")\n',
    '    private val HOP_HEADERS = setOf("host", "connection", "content-length", "transfer-encoding", "accept-encoding", "te", "trailer", "upgrade", "proxy-authorization", "proxy-connection", "keep-alive", "remote-addr", "http-client-ip", "x-forwarded-for", "x-forwarded-host", "x-forwarded-proto", "x-real-ip", "forwarded") // [63v11] NanoHTTPD 合成头不泄漏上游 CDN\n')
# ①代理链默认 UA 同回退
rep('''        if (!headers.containsKey("user-agent")) {
            builder.header("User-Agent", HttpClients.DEFAULT_USER_AGENT)
        }
''',
    '''        // [63v11] 无显式 UA 不补浏览器 UA（主体/FongMi 口径，防 CDN 限速）
''')
# ③主清单 query 不继承相对分片（主体/FongMi 不改）
rep('''            var target = resolved.toString()
            // [63v7] 主清单 query token 带到无 query 的相对分片/子清单；
            // 绝对地址是源站写死的完整地址，不乱加
            if (!absolute && resolved.rawQuery == null && !baseUri.rawQuery.isNullOrEmpty()) {
                target += "?" + baseUri.rawQuery
            }
''',
    '''            val target = resolved.toString() // [63v11] 主清单 query 不继承分片，防毁签名（主体口径）
''')
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: StreamProxy 后验缺 %r' % missing, file=sys.stderr); sys.exit(1)
if 'DEFAULT_USER_AGENT' in s:
    print('[63] ERROR: StreamProxy 仍残留 DEFAULT_USER_AGENT', file=sys.stderr); sys.exit(1)
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63v11] StreamProxy 已应用')
PYEOF

python3 - "$PLAYER_ENGINE" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
tokens = ['[63v11]', 'behindLiveWindowRetries']
if '[63v11]' in s:
    missing = [t for t in tokens if t not in s]
    if missing:
        print('[63] ERROR: PlayerEngine 已有 [63v11] 但缺 %r，部分应用态' % missing, file=sys.stderr); sys.exit(1)
    print('[63v11] PlayerEngine 已应用，跳过'); sys.exit(0)
def rep(old, new):
    global s
    if s.count(old) != 1:
        print('[63] ERROR: PlayerEngine 锚点出现 %d 次，应为 1：%r' % (s.count(old), old[:80]), file=sys.stderr); sys.exit(1)
    s = s.replace(old, new)
rep('    private var retriedAsDash = false // [63v9]\n',
    '    private var retriedAsDash = false // [63v9]\n    private var behindLiveWindowRetries = 0 // [63v11] 窗口恢复上限，防无限重拉\n')
rep('''        retriedAsDash = false // [63v9]
''',
    '''        retriedAsDash = false // [63v9]
        behindLiveWindowRetries = 0 // [63v11]
''')
rep('''        // [63v9] 直播窗口落后：seek 到直播默认位恢复，不报错换线
        if (error.errorCode == PlaybackException.ERROR_CODE_BEHIND_LIVE_WINDOW) {
            val exo = internalPlayer
            if (exo != null) {
                AppLog.i("echo-Exo behind live window, seek to default")
                exo.seekToDefaultPosition()
                exo.prepare()
                return
            }
        }
''',
    '''        // [63v9][63v11] 直播窗口落后：seek 恢复最多 3 次，超限放行 ERROR 换源
        if (error.errorCode == PlaybackException.ERROR_CODE_BEHIND_LIVE_WINDOW) {
            val exo = internalPlayer
            if (exo != null && behindLiveWindowRetries < 3) {
                behindLiveWindowRetries++
                AppLog.i("echo-Exo behind live window, seek to default")
                exo.seekToDefaultPosition()
                exo.prepare()
                return
            }
        }
''')
missing = [t for t in tokens if t not in s]
if missing:
    print('[63] ERROR: PlayerEngine 后验缺 %r' % missing, file=sys.stderr); sys.exit(1)
open(path, 'w', encoding='utf-8', newline='\n').write(s)
print('[63v11] PlayerEngine 已应用')
PYEOF

info "63v11 done"

# --- [63v12] SubDramaBridge siteGet 位置传参修复（构建红 1072:55）---
# 63v10 给 SourceHelper.siteGet 中间插入 retry: Boolean 参数，49 生成的
# SubDramaBridge 位置调用 siteGet(bean, init) 把 lambda 喂给了 Boolean。
# 改具名参数 init = init；并全树扫描同类位置传参，防再漏。
SUB_DRAMA_BRIDGE="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/ui/SubDramaBridge.kt"
[ -f "$SUB_DRAMA_BRIDGE" ] || die "缺文件：$SUB_DRAMA_BRIDGE（49 步产物，63 在其后运行）"
python3 - "$SUB_DRAMA_BRIDGE" "$AVBOX_DIR" <<'PYEOF'
import os, re, sys
path, avbox = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
old = '                BodyResult(SourceHelper.siteGet(bean, init), DramaError.NONE)\n'
new = '                BodyResult(SourceHelper.siteGet(bean, init = init), DramaError.NONE) // [63v12] retry 参数插入后须具名传 init\n'
if '[63v12]' in s:
    if new not in s or old in s:
        print('[63] ERROR: SubDramaBridge 已有 [63v12] 但形态不对，部分应用态', file=sys.stderr); sys.exit(1)
    print('[63v12] SubDramaBridge 已应用，跳过')
else:
    if s.count(old) != 1:
        print('[63] ERROR: SubDramaBridge 锚点出现 %d 次，应为 1' % s.count(old), file=sys.stderr); sys.exit(1)
    s = s.replace(old, new)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    print('[63v12] SubDramaBridge 已应用')
# 全树同类扫描：siteGet 第二位置参数不是 retry=/init= 具名即报错
bad = []
pat = re.compile(r'\bsiteGet\(\s*[^,()]+,(?!\s*(?:retry|init)\s*=)[^)]*\)')
for root, _dirs, files in os.walk(os.path.join(avbox, 'app', 'src')):
    for fn in files:
        if not fn.endswith('.kt'):
            continue
        p = os.path.join(root, fn)
        for i, line in enumerate(open(p, encoding='utf-8', errors='ignore'), 1):
            if 'fun siteGet(' in line:
                continue
            if pat.search(line):
                bad.append('%s:%d: %s' % (p, i, line.strip()))
if bad:
    print('[63] ERROR: 仍有 siteGet 位置传参未具名:\n' + '\n'.join(bad), file=sys.stderr); sys.exit(1)
print('[63v12] siteGet 全树位置传参扫描清零')
PYEOF

info "63v12 done"

# === 63 v13 (2026-12-16 优化A止血批：配置缓存过期不再阻塞启动) ===
# 过期(>12h)缓存原被排除在现成SWR之外：启动同步等网络拉配置(63v9后
# 爬虫超时30秒量级)，离线也要付完超时才回落旧缓存。改过期缓存也先进
# Ready，现成4秒后台刷新(scheduleConfigRefresh/refreshIfChanged/失败回滚/
# 播放页挂载deferred)自动收敛，与<12h路径同口径。手动重试/切源
# forceFresh仍强制拉新，本地/file源不变。TTL常量无其他消费者一并删。
python3 - <<'PY63V13'
import pathlib, sys
P = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/api/AppBootstrap.kt")
if not P.is_file():
    print("[63v13] missing", P); sys.exit(1)
PAIRS = [
    ("    private const val CONFIG_CACHE_TTL_MS = 12 * 60 * 60 * 1000L\n", "",
     "drop ttl const"),
    ("""        return cache.exists() &&
            System.currentTimeMillis() - cache.lastModified() < CONFIG_CACHE_TTL_MS""",
     """        return cache.exists() // [63v13] 过期缓存也先进，后台刷新收敛，不再同步等网络""",
     "expired cache swr"),
]
for old, new, label in PAIRS:
    t = P.read_text(encoding="utf-8")
    if label == "expired cache swr" and new in t:
        print("[63v13]", label, "already"); continue
    if label == "drop ttl const" and old not in t and "[63v13]" in t:
        print("[63v13]", label, "already"); continue
    n = t.count(old)
    if n != 1:
        print(f"[63v13] {label} anchor count {n} != 1: {old[:70]!r}"); sys.exit(1)
    P.write_text(t.replace(old, new, 1), encoding="utf-8")
    print("[63v13]", label, "ok")
t = P.read_text(encoding="utf-8")
checks = [
    ("ttl清零", "CONFIG_CACHE_TTL_MS" not in t),
    ("过期缓存先进", t.count("return cache.exists() // [63v13]") == 1),
    ("后台刷新保留", "scheduleConfigRefresh" in t and "applyRefreshedConfig" in t),
    ("forceFresh保留", "loadConfig(!forceFresh && useCachedConfig())" in t),
]
failed = [n for n, ok in checks if not ok]
for n, ok in checks:
    print("[63v13] check", n, "ok" if ok else "FAIL")
if failed:
    print("[63v13] FAILED", failed); sys.exit(1)
print("[63v13] all checks ok")
PY63V13

info "63v13 done"
# --- [63v14] B性能批播放/并发：只加实测日志，不改数值（2026-12-16）---
# 核实结论（详见 REPORT_play.md）：起播 bufferForPlayback 走 media3 默认
# （现行文档 1000ms，已低于审计建议 1-1.5s）、min/max=50s×bufferTimes
# （默认3，用户滑杆1-10）且 prioritizeTimeOverSizeThresholds 默认 false，
# 自动字节目标（钳制约13-200MB）本就封顶，审计"无字节上限"不成立；
# 搜索32是用户滑杆默认值（16-64）、分区2与同spider实例并发无线程安全
# 证据、spider缓存三Loader均无上限但受当前订阅源数界定且切配置清空、
# 播放缓存默认关且key=完整URI(含签名query)+全部头。以上数值/上限/规范化
# 全部无真机数据不凭感觉改，本块只加五处日志供装机对照实验定数值：
# ①loadControl真实值（含media3常量实值）②播放缓存命中字节/忽略原因
# ③搜索单源耗时（按py/js/jar/api分型）④搜索排队等待 ⑤分区排队+单分区耗时。
# 不碰：超时链、63v9重缓冲2500、CCTV回退、并发数值、缓存key、开关默认。
V14_BASE="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc"
V14_PLAYER_ENGINE="${V14_BASE}/player/engine/PlayerEngine.kt"
V14_MEDIA_SOURCES="${V14_BASE}/player/engine/MediaSources.kt"
V14_SEARCH_LOADER="${V14_BASE}/sourcedata/SearchLoader.kt"
V14_LIST_LOADER="${V14_BASE}/sourcedata/ListLoader.kt"
V14_SEARCH_VM="${V14_BASE}/ui/SearchViewModel.kt"
V14_HOME_VM="${V14_BASE}/ui/page/HomeViewModel.kt"
for f in "$V14_PLAYER_ENGINE" "$V14_MEDIA_SOURCES" "$V14_SEARCH_LOADER" "$V14_LIST_LOADER" "$V14_SEARCH_VM" "$V14_HOME_VM"; do
    [ -f "$f" ] || die "缺文件：$f"
done

python3 - "$V14_PLAYER_ENGINE" "$V14_MEDIA_SOURCES" "$V14_SEARCH_LOADER" "$V14_LIST_LOADER" "$V14_SEARCH_VM" "$V14_HOME_VM" <<'PY63V14'
import sys

def apply(path, pairs, checks):
    s = open(path, encoding='utf-8').read()
    for old, new, label in pairs:
        if new in s:
            print('[63v14]', path.rsplit('/', 1)[-1], label, 'already')
            continue
        if label == 'search dt log' and 'DiagLog.searchDt(kind,' in s and 'echo-search-dt' in s:
            # [63v17] 双形态：v16 产物门外形与新鲜/二跑门内形都算已应用，
            # v17 块随后统一成门内形；其它部分应用态仍走下面大声失败。
            print('[63v14]', path.rsplit('/', 1)[-1], label, 'already')
            continue
        if '[63v14]' in s:
            # wrapper 签名与旧锚点同形（Search/ListLoader），只认标记会重复注入
            print('[63v14] ERROR: %s 已有 [63v14] 但 %s 形态不对，部分应用态，拒绝重跑'
                  % (path, label), file=sys.stderr)
            sys.exit(1)
        n = s.count(old)
        if n != 1:
            print('[63v14] ERROR: %s %s 锚点出现 %d 次，应为 1: %r'
                  % (path, label, n, old[:90]), file=sys.stderr)
            sys.exit(1)
        s = s.replace(old, new, 1)
        print('[63v14]', path.rsplit('/', 1)[-1], label, 'ok')
    failed = [name for name, ok in checks(s) if not ok]
    for name, ok in checks(s):
        print('[63v14] check', path.rsplit('/', 1)[-1], name, 'ok' if ok else 'FAIL')
    if failed:
        print('[63v14] FAILED', path, failed, file=sys.stderr)
        sys.exit(1)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)

# ① PlayerEngine：loadControl 真实值日志（原日志名 low-memory 无对应分支，误导）
apply(sys.argv[1], [(
    '        AppLog.i("echo-exo-low-memory-load-control")\n',
    '        // [63v14] 缓冲真实值日志：常量实值以装机日志为准，数值本批不改\n'
    '        AppLog.i(\n'
    '            "echo-exo-load-control: times=" + bufferTimes +\n'
    '                " minMs=" + DefaultLoadControl.DEFAULT_MIN_BUFFER_MS * bufferTimes +\n'
    '                " maxMs=" + DefaultLoadControl.DEFAULT_MAX_BUFFER_MS * bufferTimes +\n'
    '                " forPlaybackMs=" + DefaultLoadControl.DEFAULT_BUFFER_FOR_PLAYBACK_MS +\n'
    '                " afterRebufferMs=2500"\n'
    '        )\n',
    'load-control log',
)], lambda s: [
    ('旧误导日志清零', 'echo-exo-low-memory-load-control' not in s),
    ('min/max公式不变', s.count('* bufferTimes,') == 2),
    ('起播走默认不变', 'DefaultLoadControl.DEFAULT_BUFFER_FOR_PLAYBACK_MS,' in s),
    ('63v9重缓冲2500不变', '2500, // [63v9]' in s),
    ('未加字节上限', 'setTargetBufferBytes' not in s and 'setPlayerTargetBufferBytes' not in s),
])

# ② MediaSources：播放缓存命中日志（不记 URL/头，key 规范化等命中数据）
apply(sys.argv[2], [(
    '            .setFlags(CacheDataSource.FLAG_IGNORE_CACHE_ON_ERROR)\n'
    '        if (!useDefaultCacheKey) {\n',
    '            .setFlags(CacheDataSource.FLAG_IGNORE_CACHE_ON_ERROR)\n'
    '        // [63v14] 播放缓存命中日志：累计命中字节+忽略原因，不记URL/头；\n'
    '        // key含签名query与全部头，命中率实测前不剥query、不改key构成\n'
    '        val cacheHitBytes = java.util.concurrent.atomic.AtomicLong(0)\n'
    '        val cacheHitLogged = java.util.concurrent.atomic.AtomicLong(0)\n'
    '        val cacheIgnoredLogged = java.util.concurrent.atomic.AtomicBoolean(false)\n'
    '        factory.setEventListener(object : CacheDataSource.EventListener {\n'
    '            override fun onCacheIgnored(reason: Int) {\n'
    '                if (cacheIgnoredLogged.compareAndSet(false, true)) {\n'
    '                    AppLog.i("echo-play-cache-ignored: reason=" + reason +\n'
    '                        " defaultKey=" + useDefaultCacheKey)\n'
    '                }\n'
    '            }\n'
    '\n'
    '            override fun onCachedBytesRead(cacheSizeBytes: Long, cachedBytesRead: Long) {\n'
    '                val total = cacheHitBytes.addAndGet(cachedBytesRead)\n'
    '                val logged = cacheHitLogged.get()\n'
    '                if ((logged == 0L || total - logged >= 4L * 1024 * 1024) &&\n'
    '                    cacheHitLogged.compareAndSet(logged, total)\n'
    '                ) {\n'
    '                    AppLog.i("echo-play-cache-hit: hitMB=" + total / (1024 * 1024) +\n'
    '                        " cacheMB=" + cacheSizeBytes / (1024 * 1024) +\n'
    '                        " defaultKey=" + useDefaultCacheKey)\n'
    '                }\n'
    '            }\n'
    '        })\n'
    '        if (!useDefaultCacheKey) {\n',
    'cache hit log',
)], lambda s: [
    ('命中监听在位', s.count('echo-play-cache-hit') == 1),
    ('key构成不变', 'factory.setCacheKeyFactory { dataSpec -> dataSpec.uri.toString() + keySuffix }' in s),
    ('忽略缓存标志不变', 'CacheDataSource.FLAG_IGNORE_CACHE_ON_ERROR' in s),
])

# ③ SearchLoader：单源搜索耗时分型日志（py/js/jar/api，定 py 并发上限用）
apply(sys.argv[3], [(
    '    private suspend fun getSearch(sourceKey: String?, wd: String?, searchToken: String?, result: SourceChannel<AbsXml?>) {\n',
    '    // [63v14] 单源搜索耗时日志：分型统计供定py并发上限，数值本批不改\n'
    '    private suspend fun getSearch(sourceKey: String?, wd: String?, searchToken: String?, result: SourceChannel<AbsXml?>) {\n'
    '        searchGate.withPermit { // [63v17] 全局搜索排队门12，满额挂起排队不判空\n'
    '            val startedAt = System.currentTimeMillis()\n'
    '            try {\n'
    '                getSearchTimed(sourceKey, wd, searchToken, result)\n'
    '            } finally {\n'
    '                val bean = ApiConfig.get().getSource(sourceKey)\n'
    '                val api = bean?.api.orEmpty()\n'
    '                val kind = when {\n'
    '                    api.contains(".py") -> "py"\n'
    '                    api.endsWith(".js") || api.contains(".js?") -> "js"\n'
    '                    bean?.type == 3 -> "jar"\n'
    '                    else -> "api" + (bean?.type ?: -1)\n'
    '                }\n'
    '                AppLog.i("echo-search-dt: key=" + sourceKey + " kind=" + kind +\n'
    '                    " dt=" + (System.currentTimeMillis() - startedAt) + "ms")\n'
    '                DiagLog.searchDt(kind, System.currentTimeMillis() - startedAt, sourceKey) // [63v16] 匿名短哈希，不记源名/搜索词\n'
    '            }\n'
    '        }\n'
    '    }\n'
    '\n'
    '    private suspend fun getSearchTimed(sourceKey: String?, wd: String?, searchToken: String?, result: SourceChannel<AbsXml?>) {\n',
    'search dt log',
)], lambda s: [
    ('耗时日志在位', s.count('echo-search-dt') == 1),
    ('宿主封顶30或15唯一', ('30_000L, "echo--getSearch--"' in s) != ('15_000L, "echo--getSearch--"' in s)), # [63v18]
    ('分流不变', 'searchFromSpider(sourceBean, wd, result, searchToken)' in s),
])

# ④ ListLoader：单分区耗时分型日志（定分区并发用，与⑤排队等待配对看）
apply(sys.argv[4], [(
    '    suspend fun getList(sourceKey: String?, sortData: MovieSort.SortData?, page: Int) {\n',
    '    // [63v14] 单分区耗时日志：与分区排队等待配对，定并发数值用\n'
    '    suspend fun getList(sourceKey: String?, sortData: MovieSort.SortData?, page: Int) {\n'
    '        val startedAt = System.currentTimeMillis()\n'
    '        try {\n'
    '            getListTimed(sourceKey, sortData, page)\n'
    '        } finally {\n'
    '            val bean = ApiConfig.get().getSource(sourceKey)\n'
    '            val api = bean?.api.orEmpty()\n'
    '            val kind = when {\n'
    '                api.contains(".py") -> "py"\n'
    '                api.endsWith(".js") || api.contains(".js?") -> "js"\n'
    '                bean?.type == 3 -> "jar"\n'
    '                else -> "api" + (bean?.type ?: -1)\n'
    '            }\n'
    '            AppLog.i("echo--list-dt: sort=" + sortData?.id + " pg=" + page +\n'
    '                " kind=" + kind + " dt=" + (System.currentTimeMillis() - startedAt) + "ms")\n'
    '        }\n'
    '    }\n'
    '\n'
    '    private suspend fun getListTimed(sourceKey: String?, sortData: MovieSort.SortData?, page: Int) {\n',
    'list dt log',
)], lambda s: [
    ('耗时日志在位', s.count('echo--list-dt') == 1),
    ('分流不变', 'listFromSpider(sourceBean, sortData, page)' in s),
])

# ⑤ SearchViewModel：搜索排队等待日志（只记 >=1s，并发数值不改）
apply(sys.argv[5], [(
    '                    async {\n'
    '                        semaphore.withPermit {\n'
    '                            if (myToken != token) return@async\n',
    '                    async {\n'
    '                        val queuedAt = System.currentTimeMillis() // [63v14] 排队等待实测\n'
    '                        semaphore.withPermit {\n'
    '                            val waitMs = System.currentTimeMillis() - queuedAt\n'
    '                            if (waitMs >= 1000) {\n'
    '                                AppLog.i("echo-search-wait: key=" + bean.key + " waitMs=" + waitMs)\n'
    '                            }\n'
    '                            if (myToken != token) return@async\n',
    'search wait log',
)], lambda s: [
    ('等待日志在位', s.count('echo-search-wait') == 1),
    ('并发取用户设置不变', 'Semaphore(semaphorePermits)' in s and 'searchThreads' in s),
    ('63v10外层40秒不变', 'SEARCH_TIMEOUT_MS = 40_000L' in s),
])

# ⑥ HomeViewModel：分区排队等待日志（只记 >=1s，并发2不改）
apply(sys.argv[6], [(
    '        val loader = loaders.getOrPut(current.sort.id.orEmpty()) { PartitionLoader(sourceKey, current.sort) }\n'
    '        scope.launch {\n'
    '            loadSemaphore.withPermit {\n',
    '        val loader = loaders.getOrPut(current.sort.id.orEmpty()) { PartitionLoader(sourceKey, current.sort) }\n'
    '        val queuedAt = System.currentTimeMillis() // [63v14] 分区排队等待实测\n'
    '        scope.launch {\n'
    '            loadSemaphore.withPermit {\n'
    '                val waitMs = System.currentTimeMillis() - queuedAt\n'
    '                if (waitMs >= 1000) {\n'
    '                    AppLog.i("echo--partition-wait: sort=" + current.sort.id + " waitMs=" + waitMs)\n'
    '                }\n',
    'partition wait log',
)], lambda s: [
    ('等待日志在位', s.count('echo--partition-wait') == 1),
    ('分区并发2不变', 'private val loadSemaphore = Semaphore(2)' in s),
    ('63v8看门狗40秒不变', 'delay(40_000)' in s),
])

print('[63v14] all checks ok')
PY63V14

info "63v14 done"

# --- [63v15] 播放 retry 竞态三修 P1-1/P1-2/P1-7（2026-12-16 批次1）---
# P1-1 裸 launch 无票据：onKernelPlayError/handle*Timeout/Overlays.errorWithRetry
#   各起 scope.launch，await（getSavedProgress）期间用户切集/选线/新会话后，
#   旧 retry 仍 updateSelection+play 覆盖新选择、或弹终局错误盖新内容。
#   修：Controller.launchRetry 事件瞬间（launch 前）捕获票据
#   gen+playbackKey+flag+index，await 后与副作用前复核，失效按已处理
#   吞掉（return true/直接 return）不弹终局只记日志；retryJob 单飞
#   （同票据重复事件丢弃、异票据取消旧 job 接管）；取消点=
#   startSession（经 cancelInFlight）/cancelInFlight/onHostDestroy/
#   切集选线入口（playAdjacentEpisode/onPlaybackCompleted/requestParse/
#   prepareUserReplay），不挂 play/updateSelection 防 retry 自取消；
#   Overlays 入口统一走 launchRetry 同票据，删自有 scope。
# P1-2 resetGen 归零：旧会话 gen=1 晚到结果在新会话 gen 再走到 1 时
#   isParseResultCurrent 等值命中复活串播；嗅探/loadFound 起播不带 gen。
#   修：resetGen 改 invalidateGen 单调递增；嗅探 playUrl 带
#   webSniffGeneration、loadFound 队列绑定入队代次（hasFoundUrls/
#   consume 代次不对整队丢弃、起播带 loadFoundGeneration）；
#   startSession 清 loadFound 队列。
# P1-7 tryNextLine 只向后找线 + 耗尽清 tried：当前线靠后时前面没试过
#   的线轮不到；耗尽清 tried 使下一轮错误从头循环试线。
#   修：环形找线（当前线下一条绕回开头、每线最多一次、跳空线）；
#   耗尽/无线路不清 tried，beginSession 补清（新会话才重置）；
#   requestParse 清 tried 保留——用户手动选解析是自救入口，清掉才给
#   新一轮自动换线机会，与自动耗尽不清不矛盾。
# 不动：49 feed 门禁、59 onPlaybackCompleted 头、63v10 超时分档。
V15_BASE="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc"
V15_CONTROLLER="${V15_BASE}/player/PlaybackController.kt"
V15_DELEGATE="${V15_BASE}/player/PlaybackRetryDelegate.kt"
V15_RESOLVER="${V15_BASE}/player/PlayUrlResolver.kt"
V15_ATTEMPT="${V15_BASE}/player/PlaybackAttemptState.kt"
V15_OVERLAYS="${V15_BASE}/ui/player/PlayContainerOverlays.kt"
for f in "$V15_CONTROLLER" "$V15_DELEGATE" "$V15_RESOLVER" "$V15_ATTEMPT" "$V15_OVERLAYS"; do
    [ -f "$f" ] || die "缺文件：$f"
done

python3 - "$V15_CONTROLLER" "$V15_DELEGATE" "$V15_RESOLVER" "$V15_ATTEMPT" "$V15_OVERLAYS" <<'PY63V15'
import sys

def apply(path, pairs, checks):
    s = open(path, encoding='utf-8').read()
    name = path.rsplit('/', 1)[-1]
    present = [new in s for _old, new, _label in pairs]
    if all(present):
        print('[63v15]', name, 'already')
    elif any(present):
        done = [label for (_o, _n, label), p in zip(pairs, present) if p]
        print('[63v15] ERROR: %s 部分应用态，已落地 %r，拒绝静默跳过' % (path, done),
              file=sys.stderr)
        sys.exit(1)
    else:
        for old, new, label in pairs:
            n = s.count(old)
            if n != 1:
                print('[63v15] ERROR: %s %s 锚点出现 %d 次，应为 1: %r'
                      % (path, label, n, old[:90]), file=sys.stderr)
                sys.exit(1)
            s = s.replace(old, new, 1)
            print('[63v15]', name, label, 'ok')
        open(path, 'w', encoding='utf-8', newline='\n').write(s)
    failed = [label for label, ok in checks(s) if not ok]
    for label, ok in checks(s):
        print('[63v15] check', name, label, 'ok' if ok else 'FAIL')
    if failed:
        print('[63v15] FAILED', path, failed, file=sys.stderr)
        sys.exit(1)

# ===== PlaybackController：票据+单飞+取消点+入口统一 =====
apply(sys.argv[1], [
    (
        'import kotlinx.coroutines.SupervisorJob\n'
        'import kotlinx.coroutines.launch\n',
        'import kotlinx.coroutines.SupervisorJob\n'
        'import kotlinx.coroutines.Job\n'
        'import kotlinx.coroutines.launch\n',
        'import Job',
    ),
    (
        '''        cancelInFlight()
        timeouts.cancelPendingCompletionDrop()
        resolver.resetGen()
''',
        '''        cancelInFlight()
        timeouts.cancelPendingCompletionDrop()
        resolver.invalidateGen() // [63v15] 单调递增失效旧代次，禁止归零复活旧票据
        resolver.initParseLoadFound() // [63v15] 新会话清 loadFound 队列，旧嗅探结果不串播
''',
        'startSession invalidateGen+清loadFound',
    ),
    (
        '''    fun prepareUserReplay() {
        resetAutoRetryState()
''',
        '''    fun prepareUserReplay() {
        cancelRetryJob() // [63v15] 用户重播 supersede 在途 retry
        resetAutoRetryState()
''',
        'prepareUserReplay 取消retry',
    ),
    (
        '''    fun onKernelPlayError() {
        rememberErrorHttpStatus()
        if (isPlaybackStarted()) {
            cancelPlayTimeout()
            view?.hideTipOnUiThread()
            if (retryAfterStartedError()) return
            scope.launch {
                if (autoRetry()) return@launch
                stopMusicSessionForFailedPlayback()
                showTerminalError()
            }
            return
        }
        scope.launch {
            if (!autoRetry()) {
                cancelPlayTimeout()
                stopMusicSessionForFailedPlayback()
                showTerminalError()
            }
        }
    }
''',
        '''    fun onKernelPlayError() {
        rememberErrorHttpStatus()
        if (isPlaybackStarted()) {
            cancelPlayTimeout()
            view?.hideTipOnUiThread()
            // [63v15] 已有 retry 在途时不再同步抢跑，走 launchRetry 单飞判定
            if (!isRetryActive() && retryAfterStartedError()) return
            launchRetry("kernelError-started", { isCurrent -> autoRetry(isCurrent) }) {
                stopMusicSessionForFailedPlayback()
                showTerminalError()
            }
            return
        }
        launchRetry("kernelError", { isCurrent -> autoRetry(isCurrent) }) {
            cancelPlayTimeout()
            stopMusicSessionForFailedPlayback()
            showTerminalError()
        }
    }
''',
        'onKernelPlayError 走launchRetry',
    ),
    (
        '''        if (!st.skipEndPending) return
        st = st.consumeSkipEnd()
        val preProgressKey = progressKey()
''',
        '''        if (!st.skipEndPending) return
        cancelRetryJob() // [63v15] 集尾推进 supersede 在途 retry（59 头行不动）
        st = st.consumeSkipEnd()
        val preProgressKey = progressKey()
''',
        'onPlaybackCompleted 取消retry',
    ),
    (
        '''        updateSelection(currentVod.playFlag, nextIndex)
        setUserPickedLine(false)
''',
        '''        cancelRetryJob() // [63v15] 用户切集 supersede 在途 retry
        updateSelection(currentVod.playFlag, nextIndex)
        setUserPickedLine(false)
''',
        'playAdjacentEpisode 取消retry',
    ),
    (
        '''    fun retryAfterStartedError(): Boolean {
        return retry.retryAfterStartedError()
    }

    suspend fun autoRetry(): Boolean {
        return retry.autoRetry()
    }

    suspend fun tryNextLineIfEnabled(): Boolean {
        return retry.tryNextLineIfEnabled()
    }

    suspend fun tryNextLine(): Boolean {
        return retry.tryNextLine()
    }

    fun handleResolvePlayUrlTimeout() {
        scope.launch { retry.handleResolvePlayUrlTimeout() }
    }

    fun handleResolvePlayUrlFailed(err: String) {
        scope.launch { retry.handleResolvePlayUrlFailed(err) }
    }

    fun handleSwitchLinePlayTimeout() {
        scope.launch { retry.handleSwitchLinePlayTimeout() }
    }
''',
        '''    fun retryAfterStartedError(): Boolean {
        return retry.retryAfterStartedError()
    }

    // [63v15] retry 票据：事件瞬间（launch 前）捕获 gen+playbackKey+flag+index；
    // await 后/副作用前复核，失效按已处理吞掉（不弹终局错误）只记日志。
    // retryJob 单飞：同票据重复事件丢弃，异票据（新内容/新代次）取消旧 job 接管。
    // 取消点=startSession（经 cancelInFlight）/cancelInFlight/onHostDestroy/
    // 切集选线入口，不挂 play/updateSelection（retry 自身靠它们推进，挂了自取消）。
    private data class RetryTicket(
        val gen: Int,
        val playbackKey: String?,
        val flag: String?,
        val index: Int,
    )

    private var retryJob: Job? = null

    private var activeRetryTicket: RetryTicket? = null

    private fun captureRetryTicket(): RetryTicket = RetryTicket(
        gen = resolver.currentGen(),
        playbackKey = currentSession?.playbackKey(),
        flag = vod?.playFlag,
        index = vod?.playIndex ?: -1,
    )

    private fun isRetryTicketCurrent(ticket: RetryTicket, reason: String): Boolean {
        val current = captureRetryTicket()
        if (ticket == current) return true
        AppLog.i(
            "echo-retry-stale drop (" + reason + "): ticket gen=" + ticket.gen +
                " flag=" + ticket.flag + " idx=" + ticket.index +
                " now gen=" + current.gen + " flag=" + current.flag + " idx=" + current.index,
        )
        return false
    }

    fun isRetryActive(): Boolean = retryJob?.isActive == true

    fun launchRetry(
        reason: String,
        block: suspend (() -> Boolean) -> Boolean,
        onUnhandled: () -> Unit = {},
    ) {
        val ticket = captureRetryTicket()
        if (retryJob?.isActive == true) {
            if (activeRetryTicket == ticket) {
                AppLog.i("echo-retry-drop single-flight (" + reason + ")")
                return
            }
            AppLog.i("echo-retry-supersede (" + reason + "): cancel stale retry job")
            retryJob?.cancel()
        }
        activeRetryTicket = ticket
        retryJob = scope.launch {
            if (!isRetryTicketCurrent(ticket, reason)) return@launch
            val handled = block { isRetryTicketCurrent(ticket, reason) }
            if (!handled && isRetryTicketCurrent(ticket, reason)) onUnhandled()
        }
    }

    fun cancelRetryJob() {
        if (retryJob?.isActive == true) {
            AppLog.i("echo-retry-cancel: superseded by session/selection change")
        }
        retryJob?.cancel()
        retryJob = null
        activeRetryTicket = null
    }

    suspend fun autoRetry(isCurrent: () -> Boolean): Boolean {
        return retry.autoRetry(isCurrent)
    }

    suspend fun tryNextLineIfEnabled(isCurrent: () -> Boolean): Boolean {
        return retry.tryNextLineIfEnabled(isCurrent)
    }

    suspend fun tryNextLine(isCurrent: () -> Boolean): Boolean {
        return retry.tryNextLine(isCurrent)
    }

    fun handleResolvePlayUrlTimeout() {
        launchRetry("resolveTimeout", { isCurrent ->
            retry.handleResolvePlayUrlTimeout(isCurrent)
            true
        })
    }

    fun handleResolvePlayUrlFailed(err: String) {
        launchRetry("resolveFailed", { isCurrent ->
            retry.handleResolvePlayUrlFailed(err, isCurrent)
            true
        })
    }

    fun handleSwitchLinePlayTimeout() {
        launchRetry("switchLineTimeout", { isCurrent ->
            retry.handleSwitchLinePlayTimeout(isCurrent)
            true
        })
    }
''',
        'launchRetry票据单飞+handle统一',
    ),
    (
        '''    fun requestParse(pb: ParseBean) {
        resetAutoRetryState()
        clearTriedLines()
        doParse(pb)
    }
''',
        '''    fun requestParse(pb: ParseBean) {
        cancelRetryJob() // [63v15] 用户选解析 supersede 在途 retry
        resetAutoRetryState()
        clearTriedLines() // [63v15] 手动选解析=自救，保留清 tried 给新一轮自动换线
        doParse(pb)
    }
''',
        'requestParse 取消retry保留清tried',
    ),
    (
        '''    fun cancelInFlight() {
        cancelPlayTimeout()
''',
        '''    fun cancelInFlight() {
        cancelRetryJob() // [63v15] startSession/离页/切源经此取消在途 retry
        cancelPlayTimeout()
''',
        'cancelInFlight 取消retry',
    ),
    (
        '''    fun onHostDestroy() {
        st = st.clearSessionFlags()
''',
        '''    fun onHostDestroy() {
        cancelRetryJob() // [63v15] 宿主销毁取消在途 retry
        st = st.clearSessionFlags()
''',
        'onHostDestroy 取消retry',
    ),
], lambda s: [
    ('票据四元组在位', 'private data class RetryTicket(' in s
     and 'playbackKey = currentSession?.playbackKey()' in s
     and 'gen = resolver.currentGen()' in s),
    ('单飞+supersede在位', 'echo-retry-drop single-flight' in s
     and 'echo-retry-supersede' in s),
    ('resetGen清零', 'resetGen' not in s),
    ('裸launch retry清零', 'scope.launch { retry.' not in s
     and 'if (autoRetry()) return@launch' not in s),
    ('59头行不动', 'fun onPlaybackCompleted() { // [59v41]' in s),
    ('63v10分档不动', '[63v10]' in s and 'RESOLVE_SPIDER_TIMEOUT_MS' in s
     and 'RESOLVE_TYPE4_TIMEOUT_MS' in s),
    ('49feed门禁不动', 'cancelFeedParseOnLeave' in s and 'feedLeaveSuspended' in s),
    ('取消点齐', s.count('cancelRetryJob() // [63v15]') == 6),
])

# ===== PlaybackRetryDelegate：票据复核+环形找线+耗尽不清tried =====
apply(sys.argv[2], [
    (
        '    private suspend fun retryIsoHttpError(): Boolean {\n',
        '    private suspend fun retryIsoHttpError(isCurrent: () -> Boolean): Boolean { // [63v15]\n',
        'retryIsoHttpError 票据参',
    ),
    (
        '''            AppLog.i("echo-iso-refresh-resolve-exhausted, try next line: " + host.webPlayUrl())
            return tryNextLineIfEnabled()
''',
        '''            AppLog.i("echo-iso-refresh-resolve-exhausted, try next line: " + host.webPlayUrl())
            return tryNextLineIfEnabled(isCurrent)
''',
        'iso耗尽传票据',
    ),
    (
        '''    suspend fun autoRetry(): Boolean {
        if (dropRetryIfCastAborted("autoRetry")) return false
''',
        '''    suspend fun autoRetry(isCurrent: () -> Boolean): Boolean {
        // [63v15] 票据失效=已被新会话/切集选线 supersede，按已处理吞掉不弹终局
        if (!isCurrent()) return true
        if (dropRetryIfCastAborted("autoRetry")) return false
''',
        'autoRetry 入口复核',
    ),
    (
        '''        if (retryWithFreshResolve("autoRetry")) return true
        if (retryIsoHttpError()) return true
''',
        '''        if (retryWithFreshResolve("autoRetry")) return true
        if (retryIsoHttpError(isCurrent)) return true
        if (!isCurrent()) return true // [63v15] await 后复核，副作用前最后一道
''',
        'autoRetry await后复核',
    ),
    (
        '''            AppLog.i("echo-autoRetry current url failed after player switch, try next line")
            return tryNextLineIfEnabled()
        }
        return tryNextLineIfEnabled()
    }
''',
        '''            AppLog.i("echo-autoRetry current url failed after player switch, try next line")
            return tryNextLineIfEnabled(isCurrent)
        }
        return tryNextLineIfEnabled(isCurrent)
    }
''',
        'autoRetry 尾传票据',
    ),
    (
        '''    suspend fun tryNextLineIfEnabled(): Boolean {
        restoreAutoSwitchedPlayer()
        restoreAutoSwitchedDecode()
        if (host.attemptState().allowAutoSwitchLine && (KV.get(KVKeys.AUTO_SWITCH_LINE, KVKeys.AUTO_SWITCH_LINE_DEFAULT) as Boolean)) {
            return tryNextLine()
        }
''',
        '''    suspend fun tryNextLineIfEnabled(isCurrent: () -> Boolean): Boolean {
        if (!isCurrent()) return true // [63v15] 失效不恢复旧播放器/解码配置盖新会话
        restoreAutoSwitchedPlayer()
        restoreAutoSwitchedDecode()
        if (host.attemptState().allowAutoSwitchLine && (KV.get(KVKeys.AUTO_SWITCH_LINE, KVKeys.AUTO_SWITCH_LINE_DEFAULT) as Boolean)) {
            return tryNextLine(isCurrent)
        }
''',
        'tryNextLineIfEnabled 票据',
    ),
    (
        '''    suspend fun tryNextLine(): Boolean {
        val vod = host.vod()
        val seriesMap = vod?.seriesMap
        if (vod == null || seriesMap == null || seriesMap.isEmpty()) {
            host.updateAttemptState { it.linesExhausted() }
            return false
        }
''',
        '''    suspend fun tryNextLine(isCurrent: () -> Boolean): Boolean {
        if (!isCurrent()) return true // [63v15] 票据失效吞掉
        val vod = host.vod()
        val seriesMap = vod?.seriesMap
        if (vod == null || seriesMap == null || seriesMap.isEmpty()) {
            // [63v15] 无线路可试不清 tried（清了下一轮错误又从头循环试线）
            AppLog.i("echo-autoRetry no lines to try")
            return false
        }
''',
        'tryNextLine 入口+无线路不清tried',
    ),
    (
        '''        val lineFlags = EpisodeMatcher.lineFlagsInDisplayOrder(vod)
        val currentLineIndex = EpisodeMatcher.lineFlagIndex(lineFlags, currentFlag)
        val startLineIndex = if (currentLineIndex >= 0) currentLineIndex + 1 else 0
        var nextFlag: String? = null
        var nextIndex = 0
        for (i in startLineIndex until lineFlags.size) {
            val flag = lineFlags[i]
''',
        '''        val lineFlags = EpisodeMatcher.lineFlagsInDisplayOrder(vod)
        val currentLineIndex = EpisodeMatcher.lineFlagIndex(lineFlags, currentFlag)
        var nextFlag: String? = null
        var nextIndex = 0
        // [63v15] 环形找线：当前线下一条起绕回开头，每线最多试一次
        // （tried 集合界定已试，空线路跳过）；旧写法只向后找，
        // 当前线靠后时前面没试过的线永远轮不到。
        for (offset in 1..lineFlags.size) {
            val flag = lineFlags[(currentLineIndex + offset) % lineFlags.size]
''',
        '环形找线',
    ),
    (
        '''        if (nextFlag == null) {
            AppLog.i("echo-autoRetry all lines exhausted")
            host.updateAttemptState { it.linesExhausted() }
            return view != null && view.onLinesExhausted()
        }
''',
        '''        if (nextFlag == null) {
            AppLog.i("echo-autoRetry all lines exhausted")
            // [63v15] 耗尽不清 tried：清了下一轮错误从头循环试线；
            // tried 由 beginSession（新会话）/用户自救入口清。
            if (!isCurrent()) return true
            return view != null && view.onLinesExhausted()
        }
''',
        '耗尽不清tried',
    ),
    (
        '''        val savedProgress = if (preProgressKey.isNullOrEmpty()) 0L else host.getSavedProgress(preProgressKey)
        val preProgress = Math.max(savedProgress, if (view == null) 0L else view.currentPosition())
''',
        '''        val savedProgress = if (preProgressKey.isNullOrEmpty()) 0L else host.getSavedProgress(preProgressKey)
        // [63v15] await 后复核：等待期间切集/选线/新会话则吞掉，
        // 绝不拿旧票据 updateSelection+play 覆盖新选择
        if (!isCurrent()) return true
        val preProgress = Math.max(savedProgress, if (view == null) 0L else view.currentPosition())
''',
        'getSavedProgress后复核',
    ),
    (
        '    suspend fun handleResolvePlayUrlTimeout() {\n',
        '''    suspend fun handleResolvePlayUrlTimeout(isCurrent: () -> Boolean) {
        if (!isCurrent()) return // [63v15] 票据失效吞掉不弹终局
''',
        'handleResolveTimeout 入口复核',
    ),
    (
        '''        if (!tryNextLineIfEnabled()) {
            host.stopMusicSessionForFailedPlayback()
            showErrorTip(PlaybackController.str(R.string.player_get_url_timeout))
        }
''',
        '''        if (!tryNextLineIfEnabled(isCurrent) && isCurrent()) {
            host.stopMusicSessionForFailedPlayback()
            showErrorTip(PlaybackController.str(R.string.player_get_url_timeout))
        }
''',
        'handleResolveTimeout 终局守票据',
    ),
    (
        '    suspend fun handleResolvePlayUrlFailed(err: String) {\n',
        '''    suspend fun handleResolvePlayUrlFailed(err: String, isCurrent: () -> Boolean) {
        if (!isCurrent()) return // [63v15] 票据失效吞掉不弹终局
''',
        'handleResolveFailed 入口复核',
    ),
    (
        '''        if (tryNextLineIfEnabled()) return
        host.cancelPlayTimeout()
''',
        '''        if (tryNextLineIfEnabled(isCurrent)) return
        if (!isCurrent()) return // [63v15] 失效不弹终局
        host.cancelPlayTimeout()
''',
        'handleResolveFailed 终局守票据',
    ),
    (
        '    suspend fun handleSwitchLinePlayTimeout() {\n',
        '''    suspend fun handleSwitchLinePlayTimeout(isCurrent: () -> Boolean) {
        if (!isCurrent()) return // [63v15] 票据失效吞掉不弹终局
''',
        'handleSwitchLineTimeout 入口复核',
    ),
    (
        '''                host.updateAttemptState { it.copy(isoBandwidthSwitchTried = true) }
                if (!tryNextLineIfEnabled()) {
''',
        '''                host.updateAttemptState { it.copy(isoBandwidthSwitchTried = true) }
                if (!tryNextLineIfEnabled(isCurrent) && isCurrent()) {
''',
        'iso带宽终局守票据',
    ),
    (
        '''        if (st.hasAutoSwitchedPlayer) {
            if (!tryNextLineIfEnabled()) {
''',
        '''        if (st.hasAutoSwitchedPlayer) {
            if (!tryNextLineIfEnabled(isCurrent) && isCurrent()) {
''',
        '切播放器后终局守票据',
    ),
    (
        '''        if (!autoRetry()) {
            host.stopMusicSessionForFailedPlayback()
            host.cancelPlayTimeout()
            showErrorTip(PlaybackController.str(R.string.player_play_timeout))
        }
''',
        '''        if (!autoRetry(isCurrent) && isCurrent()) {
            host.stopMusicSessionForFailedPlayback()
            host.cancelPlayTimeout()
            showErrorTip(PlaybackController.str(R.string.player_play_timeout))
        }
''',
        'handleSwitchLineTimeout 尾守票据',
    ),
], lambda s: [
    ('无参retry入口清零', 'fun autoRetry()' not in s
     and 'fun tryNextLine()' not in s
     and 'fun tryNextLineIfEnabled()' not in s
     and 'tryNextLineIfEnabled()' not in s
     and 'autoRetry()' not in s),
    ('耗尽清tried清零', 'linesExhausted()' not in s),
    ('环形在位', '(currentLineIndex + offset) % lineFlags.size' in s
     and 'startLineIndex' not in s),
    ('await复核在位', s.count('if (!isCurrent()) return true') >= 5),
])

# ===== PlayUrlResolver：单调代次+loadFound绑代次+嗅探带gen =====
apply(sys.argv[3], [
    (
        '''    fun resetGen() {
        parseGeneration.set(0)
    }
''',
        '''    // [63v15] 代次只单调递增：旧 resetGen 归零会让旧会话 gen=1 的
    // 晚到解析结果在新会话 gen 再次走到 1 时等值命中复活串播。
    fun invalidateGen(): Int = parseGeneration.incrementAndGet()
''',
        'invalidateGen单调',
    ),
    (
        '''    fun hasFoundUrls(): Boolean = !loadFoundVideoUrls.isEmpty()
''',
        '''    // [63v15] loadFound 队列绑定入队代次：代次已推进的队列是旧会话
    // 嗅探残留，hasFoundUrls 直接判无、consume 整队丢弃，绝不串播。
    fun hasFoundUrls(): Boolean =
        !loadFoundVideoUrls.isEmpty() && loadFoundGeneration == parseGeneration.get()
''',
        'hasFoundUrls绑代次',
    ),
    (
        '''    @Volatile
    private var loadFoundVideoUrls: Queue<String> = ConcurrentLinkedQueue()
''',
        '''    @Volatile
    private var loadFoundVideoUrls: Queue<String> = ConcurrentLinkedQueue()

    @Volatile
    private var loadFoundGeneration: Int = -1 // [63v15] loadFound 入队代次
''',
        'loadFoundGeneration字段',
    ),
    (
        '''    fun initParseLoadFound() {
        loadFoundCount.set(0)
''',
        '''    fun initParseLoadFound() {
        loadFoundGeneration = -1 // [63v15] 清队列同清绑定代次
        loadFoundCount.set(0)
''',
        'initParseLoadFound清代次',
    ),
    (
        '''    fun autoRetryFromLoadFoundVideoUrls() {
        val videoUrl = loadFoundVideoUrls.poll() ?: return
        val header = loadFoundVideoUrlsHeader[videoUrl]
        if (host.view() != null) host.playUrl(videoUrl, header)
    }
''',
        '''    fun autoRetryFromLoadFoundVideoUrls() {
        // [63v15] 带代次起播：队列代次与当前代次不一致即旧残留，整队丢弃
        if (loadFoundGeneration != parseGeneration.get()) {
            AppLog.i(
                "echo-loadFound-stale drop: queueGen=" + loadFoundGeneration +
                    " nowGen=" + parseGeneration.get(),
            )
            initParseLoadFound()
            return
        }
        val videoUrl = loadFoundVideoUrls.poll() ?: return
        val header = loadFoundVideoUrlsHeader[videoUrl]
        if (host.view() != null) host.playUrl(loadFoundGeneration, videoUrl, header)
    }
''',
        'loadFound带gen起播',
    ),
    (
        '''                if (checkVideoFormat(url)) {
                    loadFoundVideoUrls.add(url)
''',
        '''                if (checkVideoFormat(url)) {
                    loadFoundGeneration = webSniffGeneration // [63v15] 入队绑嗅探代次
                    loadFoundVideoUrls.add(url)
''',
        '嗅探入队绑代次',
    ),
    (
        '                        if (host.view() != null) host.playUrl(found, headers)\n',
        '                        if (host.view() != null) host.playUrl(webSniffGeneration, found, headers) // [63v15] 嗅探结果带代次，晚到由 Starter 拦\n',
        '嗅探起播带gen',
    ),
], lambda s: [
    ('归零清零', 'parseGeneration.set(0)' not in s and 'fun resetGen' not in s),
    ('无gen起播清零', 'host.playUrl(found, headers)' not in s
     and 'host.playUrl(videoUrl, header)' not in s),
    ('代次绑定在位', s.count('loadFoundGeneration') >= 5),
])

# ===== PlaybackAttemptState：beginSession 补清 tried =====
apply(sys.argv[4], [
    (
        '''    fun beginSession(): PlaybackAttemptState = copy(
        playbackStarted = false,
''',
        '''    fun beginSession(): PlaybackAttemptState = copy(
        playbackStarted = false,
        triedLineFlags = emptySet(), // [63v15] 新会话清 tried（耗尽不清防循环试线）
''',
        'beginSession清tried',
    ),
], lambda s: [
    ('beginSession清tried在位', s.count('triedLineFlags = emptySet(), // [63v15]') == 1),
    ('49feed旗不动', 'feedLeaveSuspended' in s),
])

# ===== PlayContainerOverlays：统一 launchRetry 同票据 =====
apply(sys.argv[5], [
    (
        '''import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
''',
        '// [63v15] retry 统一走 Controller.launchRetry（票据+单飞），本页不再自起 scope\n',
        '删自有scope import',
    ),
    (
        '    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)\n',
        '    // [63v15] 原自有 scope 已删：errorWithRetry 与 onKernelPlayError 同票据同单飞\n',
        '删自有scope字段',
    ),
    (
        '''    fun errorWithRetry(err: String, finish: Boolean, playbackError: Boolean = false) {
        if (Looper.myLooper() != Looper.getMainLooper()) {
            host.handler?.post { errorWithRetry(err, finish, playbackError) }
            return
        }
        if (host.scheduler.isPlaybackStarted()) {
            host.scheduler.cancelPlayTimeout()
            hideTipOnUiThread()
            if (host.scheduler.retryAfterStartedError()) return
            scope.launch {
                if (host.scheduler.autoRetry()) return@launch
                host.scheduler.stopMusicSessionForFailedPlayback()
                if (!host.isAttached()) return@launch
                val text = terminalErrorText(err, playbackError)
                setTip(text, false, true)
                if (finish) {
                    Toast.makeText(host.context, text, Toast.LENGTH_SHORT).show()
                }
            }
            return
        }
        scope.launch {
            if (!host.scheduler.autoRetry()) {
                host.scheduler.cancelPlayTimeout()
                host.scheduler.stopMusicSessionForFailedPlayback()
                if (!host.isAttached()) return@launch
                val text = terminalErrorText(err, playbackError)
                setTip(text, false, true)
                if (finish) {
                    Toast.makeText(host.context, text, Toast.LENGTH_SHORT).show()
                }
            }
        }
    }
''',
        '''    fun errorWithRetry(err: String, finish: Boolean, playbackError: Boolean = false) {
        if (Looper.myLooper() != Looper.getMainLooper()) {
            host.handler?.post { errorWithRetry(err, finish, playbackError) }
            return
        }
        // [63v15] 统一走 Controller.launchRetry：事件瞬间捕获票据、单飞、
        // 失效吞掉不弹终局；与 onKernelPlayError 不再各起裸 launch 竞态。
        if (host.scheduler.isPlaybackStarted()) {
            host.scheduler.cancelPlayTimeout()
            hideTipOnUiThread()
            if (!host.scheduler.isRetryActive() && host.scheduler.retryAfterStartedError()) return
            host.scheduler.launchRetry(
                "errorWithRetry-started",
                { isCurrent -> host.scheduler.autoRetry(isCurrent) },
            ) {
                host.scheduler.stopMusicSessionForFailedPlayback()
                if (!host.isAttached()) return@launchRetry
                val text = terminalErrorText(err, playbackError)
                setTip(text, false, true)
                if (finish) {
                    Toast.makeText(host.context, text, Toast.LENGTH_SHORT).show()
                }
            }
            return
        }
        host.scheduler.launchRetry(
            "errorWithRetry",
            { isCurrent -> host.scheduler.autoRetry(isCurrent) },
        ) {
            host.scheduler.cancelPlayTimeout()
            host.scheduler.stopMusicSessionForFailedPlayback()
            if (!host.isAttached()) return@launchRetry
            val text = terminalErrorText(err, playbackError)
            setTip(text, false, true)
            if (finish) {
                Toast.makeText(host.context, text, Toast.LENGTH_SHORT).show()
            }
        }
    }
''',
        'errorWithRetry统一launchRetry',
    ),
], lambda s: [
    ('自有scope清零', 'scope.launch' not in s and 'CoroutineScope' not in s),
    ('统一入口在位', s.count('host.scheduler.launchRetry(') == 2),
    ('无参autoRetry清零', 'scheduler.autoRetry()' not in s),
])

print('[63v15] all checks ok')
PY63V15

info "63v15 done"

# --- [63v16] 3b 本地诊断日志回收（2026-12-18，用户选 A：本地环形日志
# + 设置页显式导出）---
# 埋点只读：BoundedCall 拒绝/超时僵尸占用、SearchLoader 单源耗时分档；
# 环形 1000 条/512KB 滚动，汇总聚合独立存不随滚动丢；偏好设置页底部
# 「诊断」组导出/清空，清空真删（内存+待写队列+落盘+聚合）。字段白名单
# 脱敏，不记 URL/密钥/源名/搜索词/tag 原文，源标识不可逆短哈希；导出前
# 代码内敏感串断言命中拒导出。不改池数值 16/32、不碰播放主链、单脚本
# 全包不动 62/59/49/07/build.yml，不新开 Activity/Manifest（FileProvider
# 与 cache exports/ 现成）。DiagLog 直写文件不走 AppLog/Log，release
# 日志剥除不影响；不用 Gson/反射，R8 可达不裁、无需 keep。
V16_BASE="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc"
V16_DIAG="${V16_BASE}/util/DiagLog.kt"
V16_BOUNDED="${V16_BASE}/util/BoundedCall.kt"
V16_SEARCH="${V16_BASE}/sourcedata/SearchLoader.kt"
V16_PREF="${V16_BASE}/ui/page/PreferenceSettingsPage.kt"
for f in "$V16_BOUNDED" "$V16_SEARCH" "$V16_PREF"; do
    [ -f "$f" ] || die "缺文件：$f"
done
[ -d "$(dirname "$V16_DIAG")" ] || die "缺目录：$(dirname "$V16_DIAG")"

python3 - "$V16_DIAG" "$V16_BOUNDED" "$V16_SEARCH" "$V16_PREF" <<'PY63V16'
import os
import sys

DIAG_CONTENT = r"""package com.github.avbox.osc.util

import android.content.Context
import java.io.File
import java.security.MessageDigest
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.ConcurrentLinkedQueue
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicLong

// [63v16] 3b 本地诊断日志回收：只读埋点（BoundedCall 拒绝/僵尸占用、
// SearchLoader 单源耗时分档），本地环形 1000 条/512KB 滚动，汇总计数
// 独立聚合不随滚动丢失；设置页显式导出才外发，清空真删。字段白名单：
// 入口枚举/源类型/许可数/时长/超时档/是否传真取消回调/源匿名短哈希，
// 不记 URL、密钥、源名、搜索词与 tag 原文。直写文件不走 AppLog/Log，
// release 日志剥除不影响；不用 Gson/反射，无需 keep 规则。
object DiagLog {

    data class Stats(val count: Int, val bytes: Long)

    private const val MAX_LINES = 1000
    private const val MAX_BYTES = 512 * 1024
    private const val TRIM_TO_BYTES = 384 * 1024
    private const val LOG_NAME = "diag63.log"
    private const val AGG_NAME = "diag63_agg.txt"

    private val ENTRIES = listOf(
        "search", "detail", "play", "list", "home",
        "sort", "push", "live", "drama", "other",
    )
    private val KINDS = listOf("py", "js", "jar", "api0", "api1", "api4", "apiOther")
    private val ZOMBIE_BOUNDS = longArrayOf(100, 500, 1000, 3000, 5000, 10000, 30000, 60000, 180000)

    private val ring = ConcurrentLinkedQueue<String>()
    private val ringSize = AtomicInteger(0)
    private val ringBytes = AtomicLong(0)
    private val generation = AtomicLong(0)
    private val seq = AtomicLong(0)
    private val initStarted = AtomicBoolean(false)
    private val drainScheduled = AtomicBoolean(false)
    private val pending = ConcurrentLinkedQueue<Pair<Long, String>>()

    private val attempts = Array(ENTRIES.size) { AtomicLong(0) }
    private val rejected = Array(ENTRIES.size) { AtomicLong(0) }
    private val searchBuckets = Array(KINDS.size) { Array(4) { AtomicLong(0) } }
    private val searchTotal = AtomicLong(0)
    private val zombieTotal = AtomicLong(0)
    private val zombieDoneCount = AtomicLong(0)
    private val zombieAbandonPassed = AtomicLong(0)
    private val zombieMaxMs = AtomicLong(0)
    private val zombieHist = Array(ZOMBIE_BOUNDS.size + 1) { AtomicLong(0) }

    private class Zombie(val startMs: Long, val entry: Int)

    private val zombieOpen = ConcurrentHashMap<Long, Zombie>()

    private val writer = Executors.newSingleThreadExecutor { runnable ->
        Thread(runnable, "diag63-writer").apply { isDaemon = true }
    }

    private fun entryOf(tag: String): Int = when {
        tag.startsWith("echo--getSearch--") -> 0
        tag.startsWith("echo--getDetail--") -> 1
        tag.startsWith("echo--getPlay--") -> 2
        tag.startsWith("echo--getList--") -> 3
        tag.startsWith("echo--homeRecList--") -> 4
        tag.startsWith("echo--getSort--") -> 5
        tag.startsWith("echo--push-detail--") -> 6
        tag.startsWith("echo-live") -> 7
        tag.startsWith("drama-") -> 8
        else -> 9
    }

    private fun kindOf(kind: String): Int = when (kind) {
        "py" -> 0
        "js" -> 1
        "jar" -> 2
        "api0" -> 3
        "api1" -> 4
        "api4" -> 5
        else -> 6
    }

    private fun bucketOf(dtMs: Long): Int = when {
        dtMs < 5000 -> 0
        dtMs < 15000 -> 1
        dtMs < 30000 -> 2
        else -> 3
    }

    private fun anonId(sourceKey: String?): String = runCatching {
        val digest = MessageDigest.getInstance("SHA-256")
            .digest((sourceKey ?: "").toByteArray(Charsets.UTF_8))
        digest.take(4).joinToString("") { "%02x".format(it) }
    }.getOrDefault("00000000")

    private fun logFile(context: Context): File = File(context.filesDir, LOG_NAME)

    private fun aggFile(context: Context): File = File(context.filesDir, AGG_NAME)

    // 首次使用时在写线程异步载入旧日志与汇总（热路径不同步读盘）；
    // 载入期间的新记录先入环形，汇总用加法合并；清空后代次变化，
    // 未完成的载入直接放弃，旧数据不复活。
    private fun ensureInit() {
        val context = AppContextHolder.context() ?: return
        if (!initStarted.compareAndSet(false, true)) return
        val gen = generation.get()
        runCatching {
            writer.execute {
                if (generation.get() != gen) return@execute
                runCatching { loadAgg(aggFile(context)) }
                runCatching {
                    val file = logFile(context)
                    if (file.exists()) {
                        file.readLines().takeLast(MAX_LINES).forEach { addRing(it) }
                    }
                }
            }
        }
    }

    private fun addRing(line: String) {
        ring.offer(line)
        ringSize.incrementAndGet()
        ringBytes.addAndGet(line.length + 1L)
        while (ringSize.get() > MAX_LINES) {
            val old = ring.poll() ?: break
            ringSize.decrementAndGet()
            ringBytes.addAndGet(-(old.length + 1L))
        }
    }

    private fun record(line: String) {
        runCatching {
            ensureInit()
            addRing(line)
            pending.offer(generation.get() to line)
            scheduleDrain()
        }
    }

    private fun scheduleDrain() {
        if (!drainScheduled.compareAndSet(false, true)) return
        runCatching {
            writer.execute {
                try {
                    drain()
                } finally {
                    drainScheduled.set(false)
                    if (pending.isNotEmpty()) scheduleDrain()
                }
            }
        }.onFailure { drainScheduled.set(false) }
    }

    private fun drain() {
        val context = AppContextHolder.context() ?: return
        val gen = generation.get()
        val batch = ArrayList<String>()
        while (batch.size < 500) {
            val item = pending.poll() ?: break
            if (item.first == gen) batch.add(item.second)
        }
        if (batch.isEmpty()) return
        runCatching {
            val file = logFile(context)
            file.appendText(batch.joinToString("\n", postfix = "\n"))
            if (file.length() > MAX_BYTES) {
                val lines = file.readLines()
                val keep = ArrayList<String>()
                var bytes = 0L
                for (line in lines.asReversed()) {
                    bytes += line.length + 1L
                    if (bytes > TRIM_TO_BYTES) break
                    keep.add(line)
                }
                file.writeText(keep.asReversed().joinToString("\n", postfix = "\n"))
            }
            aggFile(context).writeText(aggText())
        }
    }

    private fun aggText(): String {
        val sb = StringBuilder()
        for (i in ENTRIES.indices) {
            sb.append("attempts").append(i).append('=').append(attempts[i].get()).append('\n')
            sb.append("rejected").append(i).append('=').append(rejected[i].get()).append('\n')
        }
        for (k in KINDS.indices) {
            for (b in 0 until 4) {
                sb.append("search").append(k).append('_').append(b).append('=')
                    .append(searchBuckets[k][b].get()).append('\n')
            }
        }
        sb.append("searchTotal=").append(searchTotal.get()).append('\n')
        sb.append("zombieTotal=").append(zombieTotal.get()).append('\n')
        sb.append("zombieDone=").append(zombieDoneCount.get()).append('\n')
        sb.append("zombieAbandon=").append(zombieAbandonPassed.get()).append('\n')
        sb.append("zombieMax=").append(zombieMaxMs.get()).append('\n')
        for (i in zombieHist.indices) {
            sb.append("zombieHist").append(i).append('=').append(zombieHist[i].get()).append('\n')
        }
        return sb.toString()
    }

    private fun loadAgg(file: File) {
        if (!file.exists()) return
        for (raw in file.readLines()) {
            val eq = raw.indexOf('=')
            if (eq <= 0) continue
            val key = raw.substring(0, eq)
            val value = raw.substring(eq + 1).toLongOrNull() ?: continue
            runCatching {
                when {
                    key.startsWith("attempts") ->
                        attempts[key.removePrefix("attempts").toInt()].addAndGet(value)
                    key.startsWith("rejected") ->
                        rejected[key.removePrefix("rejected").toInt()].addAndGet(value)
                    key.startsWith("search") && key.contains('_') -> {
                        val parts = key.removePrefix("search").split('_')
                        searchBuckets[parts[0].toInt()][parts[1].toInt()].addAndGet(value)
                    }
                    key == "searchTotal" -> searchTotal.addAndGet(value)
                    key == "zombieTotal" -> zombieTotal.addAndGet(value)
                    key == "zombieDone" -> zombieDoneCount.addAndGet(value)
                    key == "zombieAbandon" -> zombieAbandonPassed.addAndGet(value)
                    key == "zombieMax" -> zombieMaxMs.updateAndGet { maxOf(it, value) }
                    key.startsWith("zombieHist") ->
                        zombieHist[key.removePrefix("zombieHist").toInt()].addAndGet(value)
                }
            }
        }
    }

    // ---- 埋点（只读：失败静默丢弃，不改变调用方任何时机与结果）----

    @JvmStatic
    fun callAttempt(tag: String) {
        runCatching {
            ensureInit()
            attempts[entryOf(tag)].incrementAndGet()
        }
    }

    @JvmStatic
    fun rejected(tag: String, activePermits: Int) {
        runCatching {
            val entry = entryOf(tag)
            rejected[entry].incrementAndGet()
            record(
                "t=" + System.currentTimeMillis() + " type=rejected entry=" +
                    ENTRIES[entry] + " active=" + activePermits,
            )
        }
    }

    @JvmStatic
    fun zombieStart(tag: String, timeoutMs: Long, abandonPassed: Boolean, reason: String): Long =
        runCatching {
            val entry = entryOf(tag)
            val id = seq.incrementAndGet()
            zombieOpen[id] = Zombie(System.currentTimeMillis(), entry)
            zombieTotal.incrementAndGet()
            if (abandonPassed) zombieAbandonPassed.incrementAndGet()
            record(
                "t=" + System.currentTimeMillis() + " type=zombie-start id=" + id +
                    " entry=" + ENTRIES[entry] + " timeout=" + timeoutMs +
                    " abandon=" + (if (abandonPassed) 1 else 0) + " reason=" + reason,
            )
            id
        }.getOrDefault(0L)

    @JvmStatic
    fun zombieDone(id: Long) {
        if (id == 0L) return
        runCatching {
            val zombie = zombieOpen.remove(id) ?: return
            val dur = System.currentTimeMillis() - zombie.startMs
            zombieDoneCount.incrementAndGet()
            zombieMaxMs.updateAndGet { maxOf(it, dur) }
            var bucket = ZOMBIE_BOUNDS.size
            for (i in ZOMBIE_BOUNDS.indices) {
                if (dur < ZOMBIE_BOUNDS[i]) {
                    bucket = i
                    break
                }
            }
            zombieHist[bucket].incrementAndGet()
            record(
                "t=" + System.currentTimeMillis() + " type=zombie-done id=" + id +
                    " entry=" + ENTRIES[zombie.entry] + " dur=" + dur,
            )
        }
    }

    @JvmStatic
    fun searchDt(kind: String, dtMs: Long, sourceKey: String?) {
        runCatching {
            val kindIdx = kindOf(kind)
            val bucket = bucketOf(dtMs)
            searchTotal.incrementAndGet()
            searchBuckets[kindIdx][bucket].incrementAndGet()
            record(
                "t=" + System.currentTimeMillis() + " type=search kind=" + KINDS[kindIdx] +
                    " dt=" + dtMs + " bucket=" + bucket + " anon=" + anonId(sourceKey),
            )
        }
    }

    // ---- 设置页 ----

    @JvmStatic
    fun stats(): Stats {
        ensureInit()
        return Stats(ringSize.get(), ringBytes.get())
    }

    // 清空真删：代次推进使待写队列与未完成载入全部失效，内存环形、
    // 待写队列、落盘文件、汇总聚合一并重置；清后立即导出不复活。
    @JvmStatic
    fun clear() {
        runCatching {
            generation.incrementAndGet()
            ring.clear()
            ringSize.set(0)
            ringBytes.set(0)
            pending.clear()
            zombieOpen.clear()
            attempts.forEach { it.set(0) }
            rejected.forEach { it.set(0) }
            searchBuckets.forEach { row -> row.forEach { it.set(0) } }
            searchTotal.set(0)
            zombieTotal.set(0)
            zombieDoneCount.set(0)
            zombieAbandonPassed.set(0)
            zombieMaxMs.set(0)
            zombieHist.forEach { it.set(0) }
            val context = AppContextHolder.context()
            if (context != null) {
                writer.execute {
                    runCatching { logFile(context).delete() }
                    runCatching { aggFile(context).delete() }
                }
            }
        }
    }

    private fun percentileApprox(p: Double): Long {
        val done = zombieDoneCount.get()
        if (done <= 0) return -1
        val rank = maxOf(1L, kotlin.math.ceil(p * done).toLong())
        var cumulative = 0L
        for (i in zombieHist.indices) {
            cumulative += zombieHist[i].get()
            if (cumulative >= rank) {
                return if (i < ZOMBIE_BOUNDS.size) ZOMBIE_BOUNDS[i] else zombieMaxMs.get()
            }
        }
        return zombieMaxMs.get()
    }

    private fun summaryText(): String {
        val sb = StringBuilder()
        sb.append("HarBox diag63 v1\n")
        sb.append("generated=").append(System.currentTimeMillis()).append('\n')
        sb.append("ringLines=").append(ringSize.get())
            .append(" ringBytes=").append(ringBytes.get()).append('\n')
        for (i in ENTRIES.indices) {
            val att = attempts[i].get()
            val rej = rejected[i].get()
            if (att > 0 || rej > 0) {
                sb.append("entry=").append(ENTRIES[i])
                    .append(" attempts=").append(att)
                    .append(" rejected=").append(rej).append('\n')
            }
        }
        sb.append("searchTotal=").append(searchTotal.get()).append('\n')
        for (k in KINDS.indices) {
            val row = searchBuckets[k]
            if (row.any { it.get() > 0 }) {
                sb.append("kind=").append(KINDS[k])
                    .append(" lt5s=").append(row[0].get())
                    .append(" 5to15s=").append(row[1].get())
                    .append(" 15to30s=").append(row[2].get())
                    .append(" ge30s=").append(row[3].get()).append('\n')
            }
        }
        sb.append("zombieTotal=").append(zombieTotal.get())
            .append(" zombieDone=").append(zombieDoneCount.get())
            .append(" zombieOpen=").append(zombieOpen.size)
            .append(" abandonPassed=").append(zombieAbandonPassed.get()).append('\n')
        sb.append("zombieDurMs medianApprox=").append(percentileApprox(0.5))
            .append(" p90Approx=").append(percentileApprox(0.9))
            .append(" max=").append(zombieMaxMs.get()).append('\n')
        sb.append("zombieHist=")
            .append(zombieHist.joinToString(",") { it.get().toString() }).append('\n')
        sb.append("--- lines ---\n")
        return sb.toString()
    }

    // 显式导出：内存快照生成文本，敏感串断言命中拒绝导出（不假成功），
    // 文件名带时间戳，写 cacheDir/exports/ 走现有 FileProvider 分享。
    @JvmStatic
    fun exportFile(context: Context): File? = runCatching {
        ensureInit()
        val lines = ring.toList().takeLast(MAX_LINES)
            .sortedBy { it.substringAfter("t=").substringBefore(' ').toLongOrNull() ?: 0L }
        val text = summaryText() + lines.joinToString("\n", postfix = if (lines.isEmpty()) "" else "\n")
        val lower = text.lowercase(Locale.ROOT)
        val banned = listOf("http://", "https://", "://", "token", "cookie", "password")
        if (banned.any { lower.contains(it) }) return null
        val dir = File(context.cacheDir, "exports").apply { mkdirs() }
        val stamp = SimpleDateFormat("yyyyMMdd-HHmmss", Locale.ROOT).format(Date())
        File(dir, "diag-$stamp.txt").apply { writeText(text) }
    }.getOrNull()
}
"""

def apply(path, pairs, checks):
    s = open(path, encoding='utf-8').read()
    for old, new, label in pairs:
        if new in s:
            print('[63v16]', path.rsplit('/', 1)[-1], label, 'already')
            continue
        if label == 'search-dt' and 'DiagLog.searchDt(kind,' in s:
            # [63v17] 双形态同 v14：门外形（v16 产物）已应用，v17 统一缩进。
            print('[63v16]', path.rsplit('/', 1)[-1], label, 'already')
            continue
        n = s.count(old)
        if n != 1:
            print('[63v16] ERROR: %s %s 锚点出现 %d 次，应为 1: %r'
                  % (path, label, n, old[:90]), file=sys.stderr)
            sys.exit(1)
        s = s.replace(old, new, 1)
        print('[63v16]', path.rsplit('/', 1)[-1], label, 'ok')
    failed = []
    for name, ok in checks(s):
        print('[63v16] check', path.rsplit('/', 1)[-1], name, 'ok' if ok else 'FAIL')
        if not ok:
            failed.append(name)
    if failed:
        print('[63v16] FAILED', path, failed, file=sys.stderr)
        sys.exit(1)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)

# ① DiagLog.kt 新建（幂等：已存在且逐字一致跳过，不一致大声失败）
diag_path = sys.argv[1]
if os.path.exists(diag_path):
    existing = open(diag_path, encoding='utf-8').read()
    # [63v19] 双形态认账：v19 已把 probe92 段拼进导出/清空，二跑时
    # DiagLog.kt 是 v16 载荷+v19 两处替换形态，与原载荷同样算已应用。
    diag_v19 = DIAG_CONTENT.replace(
        '        val text = summaryText() + lines.joinToString("\\n", postfix = if (lines.isEmpty()) "" else "\\n")\n',
        '        val probe92 = runCatching { context.getSharedPreferences("watch_room_private", Context.MODE_PRIVATE).getString("probe92_log", "").orEmpty() }.getOrDefault("") // [63v19] 59v92 探针环形拼进导出，脱敏只记布尔/时长/版本\n'
        '        val text = summaryText() + lines.joinToString("\\n", postfix = if (lines.isEmpty()) "" else "\\n") +\n'
        '            "--- probe92 ---\\n" + probe92.ifEmpty { "无" } + "\\n"\n',
        1).replace(
        '            val context = AppContextHolder.context()\n'
        '            if (context != null) {\n',
        '            val context = AppContextHolder.context()\n'
        '            if (context != null) {\n'
        '                runCatching { context.getSharedPreferences("watch_room_private", Context.MODE_PRIVATE).edit().remove("probe92_log").apply() } // [63v19] 清空诊断同步删探针环形，保真删口径\n',
        1)
    if existing != DIAG_CONTENT and existing != diag_v19:
        print('[63v16] ERROR: DiagLog.kt 已存在但与载荷不一致，部分应用态，拒绝覆盖',
              file=sys.stderr)
        sys.exit(1)
    print('[63v16] DiagLog.kt already')
else:
    open(diag_path, 'w', encoding='utf-8', newline='\n').write(DIAG_CONTENT)
    print('[63v16] DiagLog.kt created')
diag_s = open(diag_path, encoding='utf-8').read()
for name, ok in [
    ('标记在位', diag_s.count('[63v16]') == 1),
    ('环形上限', 'MAX_LINES = 1000' in diag_s and 'MAX_BYTES = 512 * 1024' in diag_s),
    ('不走日志', 'AppLog' not in diag_s.split('object DiagLog')[1]
     and 'android.util.Log' not in diag_s),
    ('不用Gson反射', 'Gson' not in diag_s.split('object DiagLog')[1]
     and 'Class.forName' not in diag_s),
    ('清空代次', 'generation.incrementAndGet()' in diag_s),
    ('导出断言', '"http://"' in diag_s and 'return null' in diag_s),
]:
    print('[63v16] check DiagLog.kt', name, 'ok' if ok else 'FAIL')
    if not ok:
        print('[63v16] FAILED DiagLog.kt', name, file=sys.stderr)
        sys.exit(1)

# ② BoundedCall 三处埋点（只增记录行，return null 时机与数值不动）
apply(sys.argv[2], [
    (
        'import java.util.concurrent.atomic.AtomicInteger\n',
        'import java.util.concurrent.atomic.AtomicBoolean // [63v16] 诊断僵尸登记\n'
        'import java.util.concurrent.atomic.AtomicInteger\n'
        'import java.util.concurrent.atomic.AtomicLong // [63v16] 诊断僵尸登记\n',
        'import',
    ),
    (
        '        if (!permits.tryAcquire()) {\n'
        '            AppLog.i(tag + "-rejected(global cap " + MAX_WORKERS + ")")\n'
        '            return null\n',
        '        DiagLog.callAttempt(tag) // [63v16] 只读计数，不改判空时机\n'
        '        if (!permits.tryAcquire()) {\n'
        '            AppLog.i(tag + "-rejected(global cap " + MAX_WORKERS + ")")\n'
        '            DiagLog.rejected(tag, MAX_WORKERS - permits.availablePermits()) // [63v16]\n'
        '            return null\n',
        'attempt+rejected',
    ),
    (
        '        val executor = Executors.newSingleThreadExecutor { runnable ->\n',
        '        val diagZombieId = AtomicLong(0) // [63v16] 超时登记与 worker 真结束配对\n'
        '        val diagWorkerDone = AtomicBoolean(false) // [63v16]\n'
        '        val executor = Executors.newSingleThreadExecutor { runnable ->\n',
        'zombie-holder',
    ),
    (
        '                    runCatching { onWorkerDone?.invoke() }\n',
        '                    runCatching { onWorkerDone?.invoke() }\n'
        '                    diagWorkerDone.set(true) // [63v16] worker 真结束回填僵尸占用\n'
        '                    val diagDoneId = diagZombieId.get() // [63v16]\n'
        '                    if (diagDoneId != 0L) DiagLog.zombieDone(diagDoneId) // [63v16]\n',
        'worker-done',
    ),
    (
        '            runCatching { onAbandon?.invoke() } // [49v41] 真取消底层 call\n'
        '            null\n',
        '            runCatching { onAbandon?.invoke() } // [49v41] 真取消底层 call\n'
        '            val diagTimeoutId = DiagLog.zombieStart(tag, timeoutMs, onAbandon != null, "timeout") // [63v16]\n'
        '            diagZombieId.set(diagTimeoutId) // [63v16]\n'
        '            if (diagWorkerDone.get()) DiagLog.zombieDone(diagTimeoutId) // [63v16] 竞态兜底，幂等\n'
        '            null\n',
        'timeout-zombie',
    ),
    (
        '            runCatching { onAbandon?.invoke() }\n'
        '            Thread.currentThread().interrupt()\n',
        '            runCatching { onAbandon?.invoke() }\n'
        '            val diagInterruptId = DiagLog.zombieStart(tag, timeoutMs, onAbandon != null, "interrupt") // [63v16]\n'
        '            diagZombieId.set(diagInterruptId) // [63v16]\n'
        '            if (diagWorkerDone.get()) DiagLog.zombieDone(diagInterruptId) // [63v16]\n'
        '            Thread.currentThread().interrupt()\n',
        'interrupt-zombie',
    ),
], lambda s: [
    ('池数值不动', 'MAX_WORKERS = 16' in s),
    ('判空路径原样', s.count('return null') == 2),
    ('埋点计数', s.count('DiagLog.callAttempt(tag)') == 1
     and s.count('DiagLog.rejected(tag,') == 1
     and s.count('DiagLog.zombieStart(tag,') == 2
     and s.count('DiagLog.zombieDone(') == 3),
    ('标记计数', s.count('[63v16]') == 15),
])

# ③ SearchLoader 耗时分档（复用 63v14 kind/dt，只增一行）
apply(sys.argv[3], [
    (
        'import com.github.avbox.osc.util.BoundedCall\n',
        'import com.github.avbox.osc.util.BoundedCall\n'
        'import com.github.avbox.osc.util.DiagLog // [63v16] 诊断耗时分档\n',
        'import',
    ),
    (
        '                    " dt=" + (System.currentTimeMillis() - startedAt) + "ms")\n',
        '                    " dt=" + (System.currentTimeMillis() - startedAt) + "ms")\n'
        '                DiagLog.searchDt(kind, System.currentTimeMillis() - startedAt, sourceKey) // [63v16] 匿名短哈希，不记源名/搜索词\n',
        'search-dt',
    ),
], lambda s: [
    ('63v14日志保留', 'echo-search-dt' in s),
    ('埋点计数', s.count('DiagLog.searchDt(kind,') == 1),
    ('标记计数', s.count('[63v16]') == 2),
])

# ④ 偏好设置页底部「诊断」组（62v48 产物形态锚点，SettingsGroup/Row
# 现有 token，清空走 AVBoxAlertDialog 不撞 62v22 计数锁）
apply(sys.argv[4], [
    (
        'import com.github.avbox.osc.util.SearchSettingsState\n',
        'import com.github.avbox.osc.util.SearchSettingsState\n'
        'import android.content.Intent // [63v16] 诊断导出分享\n'
        'import android.widget.Toast // [63v16] 诊断导出反馈\n'
        'import androidx.compose.runtime.rememberCoroutineScope // [63v16]\n'
        'import androidx.core.content.FileProvider // [63v16] 现有 FileProvider\n'
        'import com.github.avbox.osc.util.DiagLog // [63v16] 诊断日志\n'
        'import kotlinx.coroutines.Dispatchers // [63v16]\n'
        'import kotlinx.coroutines.launch // [63v16]\n'
        'import kotlinx.coroutines.withContext // [63v16]\n',
        'import',
    ),
    (
        '    var danmuApiDialog by remember { mutableStateOf(false) }\n',
        '    var danmuApiDialog by remember { mutableStateOf(false) }\n'
        '    var diagStats by remember { mutableStateOf(DiagLog.stats()) } // [63v16] 诊断条数/大小\n'
        '    var diagClearDialog by remember { mutableStateOf(false) } // [63v16]\n'
        '    val diagScope = rememberCoroutineScope() // [63v16]\n'
        '    val diagContext = LocalContext.current // [63v16]\n',
        'state',
    ),
    (
        '            Spacer(Modifier.height(64.dp))\n',
        '            Spacer(Modifier.height(12.dp)) // [63v16] 组距同其他组\n'
        '\n'
        '            SettingsGroup(title = "诊断", singleLayer = true) { // [63v16] 3b 诊断日志回收\n'
        '                SettingsCard(SettingsCardPosition.FIRST) {\n'
        '                    SettingsRow(\n'
        '                        title = "导出诊断日志",\n'
        '                        subtitle = "${diagStats.count} 条 · ${diagStats.bytes / 1024} KB（本地保存，点击才导出）",\n'
        '                        leadingIconRes = R.drawable.ic_settings_about,\n'
        '                        onClick = {\n'
        '                            diagScope.launch {\n'
        '                                val diagFile = withContext(Dispatchers.IO) {\n'
        '                                    DiagLog.exportFile(diagContext)\n'
        '                                }\n'
        '                                if (diagFile == null) {\n'
        '                                    Toast.makeText(diagContext, "诊断日志导出失败", Toast.LENGTH_SHORT).show()\n'
        '                                } else {\n'
        '                                    runCatching {\n'
        '                                        val diagUri = FileProvider.getUriForFile(\n'
        '                                            diagContext,\n'
        '                                            diagContext.packageName + ".fileprovider",\n'
        '                                            diagFile,\n'
        '                                        )\n'
        '                                        val diagSend = Intent(Intent.ACTION_SEND).apply {\n'
        '                                            type = "text/plain"\n'
        '                                            putExtra(Intent.EXTRA_STREAM, diagUri)\n'
        '                                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)\n'
        '                                        }\n'
        '                                        diagContext.startActivity(\n'
        '                                            Intent.createChooser(diagSend, "导出诊断日志"),\n'
        '                                        )\n'
        '                                    }.onFailure {\n'
        '                                        Toast.makeText(diagContext, "诊断日志导出失败", Toast.LENGTH_SHORT).show()\n'
        '                                    }\n'
        '                                }\n'
        '                                diagStats = DiagLog.stats()\n'
        '                            }\n'
        '                        },\n'
        '                    )\n'
        '                }\n'
        '                SettingsCard(SettingsCardPosition.LAST) {\n'
        '                    SettingsRow(\n'
        '                        title = "清空诊断日志",\n'
        '                        subtitle = "内存与本地文件一并删除",\n'
        '                        leadingIconRes = R.drawable.ic_delete,\n'
        '                        onClick = { diagClearDialog = true },\n'
        '                    )\n'
        '                }\n'
        '            }\n'
        '\n'
        '            Spacer(Modifier.height(64.dp))\n',
        'diag-group',
    ),
    (
        '    if (danmuApiDialog) {\n',
        '    if (diagClearDialog) { // [63v16] 清空确认走主体实底弹窗\n'
        '        AVBoxAlertDialog(\n'
        '            onDismissRequest = { diagClearDialog = false },\n'
        '            text = { Text("清空全部诊断日志？内存、本地文件与汇总计数一并删除。") },\n'
        '            dismissButton = {\n'
        '                val dismissAnimated = LocalSheetDismiss.current\n'
        '                TextButton(onClick = { dismissAnimated() }) { Text(stringResource(R.string.common_cancel)) }\n'
        '            },\n'
        '            confirmButton = {\n'
        '                val dismissThen = LocalSheetDismissThen.current\n'
        '                TextButton(onClick = {\n'
        '                    dismissThen {\n'
        '                        DiagLog.clear()\n'
        '                        diagStats = DiagLog.stats()\n'
        '                        diagClearDialog = false\n'
        '                    }\n'
        '                }) { Text(stringResource(R.string.common_confirm)) }\n'
        '            },\n'
        '        )\n'
        '    }\n'
        '\n'
        '    if (danmuApiDialog) {\n',
        'clear-dialog',
    ),
], lambda s: [
    ('诊断组在位', s.count('SettingsGroup(title = "诊断"') == 1
     and s.count('"导出诊断日志"') == 2
     and s.count('"清空诊断日志"') == 1),
    ('不用material弹窗', 'androidx.compose.material3.AlertDialog' not in s
     and s.count('AVBoxAlertDialog(') == 2),
    ('无写死颜色', 'Color(0x' not in s and 'Color.White' not in s
     and 'Color.Black' not in s),
    ('标记计数', s.count('[63v16]') == 15),
])

print('[63v16] all checks ok')
PY63V16

info "63v16 done"

# --- [63v17] 3b 方案A：全局搜索排队门 12 + 保留 4（2026-12-18 用户拍板，
# B/C/D 不做、E 超时 30->15 暂缓等复采）---
# 采样实锤：search rejected 77.8%、detail 25%（16 许可被搜索占满瞬间拒
# 静默判空）。修法：SearchLoader companion 级跨轮次/跨实例共享协程
# Semaphore(12) 包住整个单源搜索（主搜索/详情换源/短剧单源同门），满额
# 挂起排队不判空、不 return null；BoundedCall MAX_WORKERS=16 不动，搜索
# 最多占 12，留 4 给详情/播放/解析；SearchViewModel 32 放行不动（排队
# 在门内吸收）。计时 startedAt 移到门内，searchDt 只记真执行不含排队，
# 与 v16 采样口径可比。取消：新搜索 cancelSearch 取消 searchChain，排队
# 中 acquire 真取消、不占许可不泄漏、旧排队不回魂；已在跑的阻塞 worker
# 停不掉（既有口径），门许可持有到 BoundedCall 返回（<=30 秒）才释放，
# 防新轮超发。判空路径变化：搜索被拒判空改为排队真执行；源真无结果/
# 30 秒宿主超时判空不变。外层 40 秒只等回帖，排队超 40 秒的结果晚到仍
# 回帖（同 token 显示、新 token 丢弃），running 可能先变 false，明说。
V17_SEARCH="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/sourcedata/SearchLoader.kt"
[ -f "$V17_SEARCH" ] || die "缺文件：$V17_SEARCH"

python3 - "$V17_SEARCH" <<'PY63V17'
import sys

def apply(path, pairs, checks):
    s = open(path, encoding='utf-8').read()
    for old, new, label in pairs:
        if new in s:
            print('[63v17]', path.rsplit('/', 1)[-1], label, 'already')
            continue
        n = s.count(old)
        if n != 1:
            print('[63v17] ERROR: %s %s 锚点出现 %d 次，应为 1: %r'
                  % (path, label, n, old[:90]), file=sys.stderr)
            sys.exit(1)
        s = s.replace(old, new, 1)
        print('[63v17]', path.rsplit('/', 1)[-1], label, 'ok')
    failed = []
    for name, ok in checks(s):
        print('[63v17] check', path.rsplit('/', 1)[-1], name, 'ok' if ok else 'FAIL')
        if not ok:
            failed.append(name)
    if failed:
        print('[63v17] FAILED', path, failed, file=sys.stderr)
        sys.exit(1)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)

apply(sys.argv[1], [
    (
        'import kotlinx.coroutines.withTimeoutOrNull\n',
        'import kotlinx.coroutines.withTimeoutOrNull\n'
        'import kotlinx.coroutines.sync.Semaphore // [63v17] 全局搜索排队门\n'
        'import kotlinx.coroutines.sync.withPermit // [63v17]\n',
        'gate-imports',
    ),
    (
        '    private val resultParser: SourceResultParser,\n'
        ') {\n',
        '    private val resultParser: SourceResultParser,\n'
        ') {\n'
        '\n'
        '    companion object {\n'
        '        // [63v17] 跨轮次/跨实例共享：主搜索、详情换源、短剧单源同门排队；\n'
        '        // 上限 12，BoundedCall 16 许可留 4 给详情/播放/解析，详情不被挤。\n'
        '        private val searchGate = Semaphore(12)\n'
        '    }\n',
        'gate-decl',
    ),
    (
        '    private suspend fun getSearch(sourceKey: String?, wd: String?, searchToken: String?, result: SourceChannel<AbsXml?>) {\n'
        '        val startedAt = System.currentTimeMillis()\n'
        '        try {\n'
        '            getSearchTimed(sourceKey, wd, searchToken, result)\n'
        '        } finally {\n'
        '            val bean = ApiConfig.get().getSource(sourceKey)\n'
        '            val api = bean?.api.orEmpty()\n'
        '            val kind = when {\n'
        '                api.contains(".py") -> "py"\n'
        '                api.endsWith(".js") || api.contains(".js?") -> "js"\n'
        '                bean?.type == 3 -> "jar"\n'
        '                else -> "api" + (bean?.type ?: -1)\n'
        '            }\n'
        '            AppLog.i("echo-search-dt: key=" + sourceKey + " kind=" + kind +\n'
        '                " dt=" + (System.currentTimeMillis() - startedAt) + "ms")\n'
        '            DiagLog.searchDt(kind, System.currentTimeMillis() - startedAt, sourceKey) // [63v16] 匿名短哈希，不记源名/搜索词\n'
        '        }\n'
        '    }\n',
        '    private suspend fun getSearch(sourceKey: String?, wd: String?, searchToken: String?, result: SourceChannel<AbsXml?>) {\n'
        '        searchGate.withPermit { // [63v17] 全局搜索排队门12，满额挂起排队不判空\n'
        '            val startedAt = System.currentTimeMillis()\n'
        '            try {\n'
        '                getSearchTimed(sourceKey, wd, searchToken, result)\n'
        '            } finally {\n'
        '                val bean = ApiConfig.get().getSource(sourceKey)\n'
        '                val api = bean?.api.orEmpty()\n'
        '                val kind = when {\n'
        '                    api.contains(".py") -> "py"\n'
        '                    api.endsWith(".js") || api.contains(".js?") -> "js"\n'
        '                    bean?.type == 3 -> "jar"\n'
        '                    else -> "api" + (bean?.type ?: -1)\n'
        '                }\n'
        '                AppLog.i("echo-search-dt: key=" + sourceKey + " kind=" + kind +\n'
        '                    " dt=" + (System.currentTimeMillis() - startedAt) + "ms")\n'
        '                DiagLog.searchDt(kind, System.currentTimeMillis() - startedAt, sourceKey) // [63v16] 匿名短哈希，不记源名/搜索词\n'
        '            }\n'
        '        }\n'
        '    }\n',
        'gate-wrap',
    ),
], lambda s: [
    ('排队门12唯一', s.count('Semaphore(12)') == 1 and s.count('searchGate.withPermit') == 1),
    ('标记计数', s.count('[63v17]') == 4),
    ('v16埋点保留', s.count('DiagLog.searchDt(kind,') == 1 and s.count('[63v16]') == 2),
    ('宿主封顶30或15唯一', ('30_000L, "echo--getSearch--"' in s) != ('15_000L, "echo--getSearch--"' in s)), # [63v18]
    ('分流不变', 'searchFromSpider(sourceBean, wd, result, searchToken)' in s
     and 'searchFromApi(sourceBean, wd, result, searchToken)' in s
     and 'searchFromExtendedApi(sourceBean, wd, result, searchToken)' in s),
    ('不新增判空', s.count('postEmptySearchResult') == 6),
])

print('[63v17] all checks ok')
PY63V17

info "63v17 done"

# --- [63v18] E：搜索宿主封顶 30->15 秒（2026-12-18 用户接受代价后单独议）---
# 复采实锤（394 次）：>15s 仅 20 次（5.1%）却占总门时长 1067 秒中 535 秒
# （50%）；15-30s 成功 7 次（1.8%）、>=30s 超时 13 次（3.3%）、固定死源
# 7/7 次 30s。砍到 15 秒推算省约 235 门·秒（535-20*15），代价 15-30s
# 成功源判空（约 1.8%）。只改 spider(type3) BoundedCall 宿主封顶一处数值：
# api/type4 整调用封顶 30 秒不动（无实测数据、不混改，明说残余）；门宽
# 12/保留 4/池 16/SearchViewModel 32 放行不动；外层看门狗 40 秒不动
# （40>15，排队尾部仍可超 40 明说）；详情/播放/列表/首页/直播超时不动。
# 同走 SearchLoader 的详情换源寻找片源、短剧单源搜索同受 15 秒（预期，
# 与 v17 同门同口径）。超时后 BoundedCall 返回 null 按既有路径判空，
# 不新增判空；worker 孤儿占 BoundedCall 许可至真结束（既有口径），
# 门许可在 BoundedCall 返回（<=15 秒）时释放。死源仍占 15 秒，
# 不做黑名单/熔断（本批不做，明说）。
V18_SEARCH="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/sourcedata/SearchLoader.kt"
[ -f "$V18_SEARCH" ] || die "缺文件：$V18_SEARCH"

python3 - "$V18_SEARCH" <<'PY63V18'
import sys

def apply(path, pairs, checks):
    s = open(path, encoding='utf-8').read()
    for old, new, label in pairs:
        if new in s:
            print('[63v18]', path.rsplit('/', 1)[-1], label, 'already')
            continue
        n = s.count(old)
        if n != 1:
            print('[63v18] ERROR: %s %s 锚点出现 %d 次，应为 1: %r'
                  % (path, label, n, old[:90]), file=sys.stderr)
            sys.exit(1)
        s = s.replace(old, new, 1)
        print('[63v18]', path.rsplit('/', 1)[-1], label, 'ok')
    failed = []
    for name, ok in checks(s):
        print('[63v18] check', path.rsplit('/', 1)[-1], name, 'ok' if ok else 'FAIL')
        if not ok:
            failed.append(name)
    if failed:
        print('[63v18] FAILED', path, failed, file=sys.stderr)
        sys.exit(1)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)

apply(sys.argv[1], [
    (
        '            // [63v10] 搜索宿主封顶 30 秒（多源并行，显式大 timeout 同样封顶，\n'
        '            // 与 FongMi 搜索 30 秒同口径）；外层 40 秒承接\n'
        '            val search = withContext(Dispatchers.IO) {\n'
        '                BoundedCall.call(Callable<String> {\n'
        '                    val spider = ApiConfig.get().getCSP(sourceBean)\n'
        '                    SpiderReaper.track(spider) { spider.searchContent(wd, false) }\n'
        '                }, 30_000L, "echo--getSearch--" + sourceBean.key)\n',
        '            // [63v10][63v18] 搜索宿主封顶 15 秒（原 30 秒：复采 >15s 占半数门时长、\n'
        '            // 15-30s 成功仅 1.8%，用户接受判空代价）；外层 40 秒承接不变\n'
        '            val search = withContext(Dispatchers.IO) {\n'
        '                BoundedCall.call(Callable<String> {\n'
        '                    val spider = ApiConfig.get().getCSP(sourceBean)\n'
        '                    SpiderReaper.track(spider) { spider.searchContent(wd, false) }\n'
        '                }, 15_000L, "echo--getSearch--" + sourceBean.key)\n',
        'search-host-15s',
    ),
], lambda s: [
    ('宿主封顶15唯一', s.count('15_000L, "echo--getSearch--"') == 1),
    ('宿主封顶30清零', '30_000L, "echo--getSearch--"' not in s),
    ('标记计数', s.count('[63v18]') == 1),
    ('api/type4封顶30不变', s.count('withTimeoutOrNull(30_000L)') == 2),
    ('排队门12不变', s.count('Semaphore(12)') == 1 and s.count('searchGate.withPermit') == 1 and s.count('[63v17]') == 4),
    ('v16埋点保留', s.count('DiagLog.searchDt(kind,') == 1 and s.count('[63v16]') == 2),
    ('分流不变', 'searchFromSpider(sourceBean, wd, result, searchToken)' in s
     and 'searchFromApi(sourceBean, wd, result, searchToken)' in s
     and 'searchFromExtendedApi(sourceBean, wd, result, searchToken)' in s),
    ('不新增判空', s.count('postEmptySearchResult') == 6),
])

print('[63v18] all checks ok')
PY63V18

info "63v18 done"

# --- [63v19] 59v92 探针并入诊断导出（推前补导出，归属 63）---
# 59v92 probe92 只落 prefs 环形（watch_room_private/probe92_log）+ reminderDiag82
# 诊断串，后者展示 UI 已于 59v90 撤掉，双机验拍一拍 RTT/半屏耗时/绑定状态
# 拿不到证据。DiagLog.kt 与导出组装（exportFile）由 63v16 建、63 在链中排
# 59 之后，59 锚不到导出组装处，故最小接法落 63：exportFile 拼文本时读
# probe92_log 拼「--- probe92 ---」段，拼在敏感串断言之前同受扫描（探针只记
# 布尔/时长/版本，无房码明文/凭证/token/URL）；clear() 同步删 probe92_log
# 保清空真删口径。不新增 UI/弹窗/排版，不改池/门/超时数值。
V19_DIAG="${AVBOX_DIR}/app/src/main/java/com/github/avbox/osc/util/DiagLog.kt"
[ -f "$V19_DIAG" ] || die "缺文件：$V19_DIAG"

python3 - "$V19_DIAG" <<'PY63V19'
import sys

def apply(path, pairs, checks):
    s = open(path, encoding='utf-8').read()
    for old, new, label in pairs:
        if new in s:
            print('[63v19]', path.rsplit('/', 1)[-1], label, 'already')
            continue
        n = s.count(old)
        if n != 1:
            print('[63v19] ERROR: %s %s 锚点出现 %d 次，应为 1: %r'
                  % (path, label, n, old[:90]), file=sys.stderr)
            sys.exit(1)
        s = s.replace(old, new, 1)
        print('[63v19]', path.rsplit('/', 1)[-1], label, 'ok')
    failed = []
    for name, ok in checks(s):
        print('[63v19] check', path.rsplit('/', 1)[-1], name, 'ok' if ok else 'FAIL')
        if not ok:
            failed.append(name)
    if failed:
        print('[63v19] FAILED', path, failed, file=sys.stderr)
        sys.exit(1)
    open(path, 'w', encoding='utf-8', newline='\n').write(s)

apply(sys.argv[1], [
    (
        '        val text = summaryText() + lines.joinToString("\\n", postfix = if (lines.isEmpty()) "" else "\\n")\n',
        '        val probe92 = runCatching { context.getSharedPreferences("watch_room_private", Context.MODE_PRIVATE).getString("probe92_log", "").orEmpty() }.getOrDefault("") // [63v19] 59v92 探针环形拼进导出，脱敏只记布尔/时长/版本\n'
        '        val text = summaryText() + lines.joinToString("\\n", postfix = if (lines.isEmpty()) "" else "\\n") +\n'
        '            "--- probe92 ---\\n" + probe92.ifEmpty { "无" } + "\\n"\n',
        'export-probe92',
    ),
    (
        '            val context = AppContextHolder.context()\n'
        '            if (context != null) {\n',
        '            val context = AppContextHolder.context()\n'
        '            if (context != null) {\n'
        '                runCatching { context.getSharedPreferences("watch_room_private", Context.MODE_PRIVATE).edit().remove("probe92_log").apply() } // [63v19] 清空诊断同步删探针环形，保真删口径\n',
        'clear-probe92',
    ),
], lambda s: [
    ('标记计数', s.count('[63v19]') == 2),
    ('probe92_log读写各一', s.count('"probe92_log"') == 2),
    ('导出段唯一', s.count('--- probe92 ---') == 1),
    ('探针段在敏感扫描前', 0 < s.find('--- probe92 ---') < s.find('val banned')),
    ('导出组装保留', s.count('summaryText() + lines.joinToString') == 1),
    ('清空真删保留', 'logFile(context).delete()' in s and 'aggFile(context).delete()' in s),
])

print('[63v19] all checks ok')
PY63V19

info "63v19 done"
