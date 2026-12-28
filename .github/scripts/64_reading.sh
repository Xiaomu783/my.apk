#!/bin/bash
# [64v1] 阅读区M0空壳ReadingHomeActivity
set -e
python3 << 'PY64V1'
import pathlib, sys
def die(m): print("[64v1] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
man=pathlib.Path("avbox/app/src/main/AndroidManifest.xml")
if not man.exists(): die("缺失 AndroidManifest.xml")
m=man.read_text(encoding="utf-8")
if act.exists() and "[64v1]" in act.read_text(encoding="utf-8") and "ReadingHomeActivity" in m:
    print("[64v1] 已应用，跳过"); sys.exit(0)
if "ReadingHomeActivity" in m: die("部分命中，拒绝写入")
payload='''package com.github.avbox.osc.ui.reading // [64v1]

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier

// [64v1] M0空壳:可进入可返回,内容M1起
class ReadingHomeActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {
                Surface(modifier = Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
                    Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                        Text("小说漫画", color = MaterialTheme.colorScheme.onBackground)
                    }
                }
            }
        }
    }
}
'''
act.parent.mkdir(parents=True, exist_ok=True)
act.write_text(payload,encoding="utf-8",newline="\n")
anchor="</application>"
if m.count(anchor)!=1: die("manifest锚点不符")
m=m.replace(anchor,'        <activity android:name=".ui.reading.ReadingHomeActivity" android:exported="false" />\n    '+anchor,1)
man.write_text(m,encoding="utf-8",newline="\n")
print("[64v1] OK")
PY64V1

# === 64 v2 M1小说单站 [64v2] ===
python3 << 'PY64V2'
import pathlib, sys
def die2(m): print("[64v2] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die2("缺失ReadingHomeActivity,先跑64v1")
cur=act.read_text(encoding="utf-8")
if "[64v2]" in cur and "bqquge.org" in cur:
    print("[64v2] 已应用，跳过"); sys.exit(0)
if "[64v1]" not in cur: die2("前置64v1未应用")
payload='''package com.github.avbox.osc.ui.reading // [64v1][64v2]

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import coil3.compose.AsyncImage
import java.net.URLEncoder
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import okhttp3.OkHttpClient
import okhttp3.Request
import org.jsoup.Jsoup
import java.util.concurrent.TimeUnit

// [64v2] M1小说单站 bqquge.org(原.com已迁移) 首页/搜索/详情目录/正文
private const val BASE64 = "https://www.bqquge.org"
private val http64 = OkHttpClient.Builder()
    .connectTimeout(10, TimeUnit.SECONDS)
    .readTimeout(15, TimeUnit.SECONDS)
    .build()

private data class Book64(val title: String, val author: String, val cover: String, val url: String)
private data class Detail64(val title: String, val author: String, val cover: String, val intro: String, val chapters: List<Pair<String, String>>)

private suspend fun fetch64(url: String): String = withContext(Dispatchers.IO) {
    val req = Request.Builder().url(url)
        .header("User-Agent", "Mozilla/5.0 (Linux; Android 14) Chrome/120 Mobile Safari/537.36")
        .header("Referer", BASE64 + "/")
        .build()
    http64.newCall(req).execute().use { resp ->
        if (!resp.isSuccessful) error("HTTP " + resp.code)
        resp.body?.string() ?: error("空响应")
    }
}

private fun abs64(href: String): String = when {
    href.startsWith("http") -> href
    href.startsWith("/") -> BASE64 + href
    else -> BASE64 + "/" + href
}

private fun parseList64(html: String): List<Book64> {
    val doc = Jsoup.parse(html)
    return doc.select("div.item").mapNotNull { item ->
        val a = item.selectFirst(".itemtxt h3 a") ?: return@mapNotNull null
        val title = a.text().trim()
        if (title.isEmpty()) return@mapNotNull null
        val author = item.select(".itemtxt p a").firstOrNull { it.text().contains("作者") }
            ?.text()?.substringAfter("作者：")?.trim() ?: ""
        val cover = item.selectFirst("img")?.attr("src") ?: ""
        Book64(title, author, cover, abs64(a.attr("href")))
    }.distinctBy { it.url }
}

private fun parseDetail64(html: String): Detail64 {
    val doc = Jsoup.parse(html)
    val title = doc.selectFirst(".booktxt h1")?.text()?.trim() ?: ""
    val author = doc.select(".booktxt p a").firstOrNull { it.text().contains("作者") }
        ?.text()?.substringAfter("作者：")?.trim() ?: ""
    val cover = doc.selectFirst(".bookdetail > img")?.attr("src") ?: ""
    val intro = doc.select(".des p").joinToString("\\n") { it.text().trim() }
    val seen = HashSet<String>()
    val chapters = ArrayList<Pair<String, String>>()
    doc.select(".newest h3 a").forEach { a ->
        val u = abs64(a.attr("href"))
        if (seen.add(u)) chapters.add(a.text().trim() to u)
    }
    val dir = doc.select(".dir li a").map { it.text().trim() to abs64(it.attr("href")) }
        .filter { seen.add(it.second) }
    chapters.addAll(dir.reversed())
    return Detail64(title, author, cover, intro, chapters)
}

private fun parseContent64(html: String): Pair<String, String?> {
    val doc = Jsoup.parse(html)
    val con = doc.selectFirst("div.con") ?: return "" to null
    val h1 = con.selectFirst("h1")?.text()?.trim() ?: ""
    val paras = con.select("p").map { it.text().trim() }
        .filter { it.isNotEmpty() && it != h1 && !h1.endsWith(it.removePrefix("第").trim()) }
    val next = doc.select(".prenext a").firstOrNull { it.text().contains("下一页") }
        ?.attr("href")?.let { abs64(it) }
    return paras.joinToString("\\n\\n") to next
}

class ReadingHomeActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {
                Surface(modifier = Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
                    ReadingRoot64()
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun ReadingRoot64() {
    var screen by remember { mutableStateOf("home") }
    var tab by remember { mutableStateOf(1) }
    var comic by remember { mutableStateOf(false) }
    var books by remember { mutableStateOf<List<Book64>>(emptyList()) }
    var loading by remember { mutableStateOf(true) }
    var error by remember { mutableStateOf<String?>(null) }
    var query by remember { mutableStateOf("") }
    var detail by remember { mutableStateOf<Detail64?>(null) }
    var chapterTitle by remember { mutableStateOf("") }
    var content by remember { mutableStateOf("") }
    var nextPage by remember { mutableStateOf<String?>(null) }
    val scope = rememberCoroutineScope()

    fun loadHome() {
        loading = true; error = null
        scope.launch {
            try { books = parseList64(fetch64(BASE64 + "/")) }
            catch (e: Exception) { error = "加载失败：" + (e.message ?: "网络错误") }
            loading = false
        }
    }
    fun search() {
        if (query.isBlank()) return
        loading = true; error = null; screen = "home"
        scope.launch {
            try {
                val url = BASE64 + "/so/" + URLEncoder.encode(query.trim(), "UTF-8")
                books = parseList64(fetch64(url))
                if (books.isEmpty()) error = "没有搜到，换个书名试试"
            } catch (e: Exception) { error = "搜索失败：" + (e.message ?: "网络错误") }
            loading = false
        }
    }
    fun openBook(book: Book64) {
        loading = true; error = null; screen = "detail"
        scope.launch {
            try { detail = parseDetail64(fetch64(book.url)) }
            catch (e: Exception) { error = "详情加载失败：" + (e.message ?: "网络错误") }
            loading = false
        }
    }
    fun openChapter(title: String, url: String, append: Boolean) {
        loading = true; error = null; screen = "reader"
        if (!append) { chapterTitle = title; content = "" }
        scope.launch {
            try {
                val (text, next) = parseContent64(fetch64(url))
                content = if (append) content + "\\n\\n" + text else text
                nextPage = next
                if (content.isBlank()) error = "正文为空，源站可能改版"
            } catch (e: Exception) { error = "正文加载失败：" + (e.message ?: "网络错误") }
            loading = false
        }
    }

    LaunchedEffect(Unit) { loadHome() }

    Scaffold(
        topBar = {
            TopAppBar(title = {
                Text(when (screen) {
                    "detail" -> detail?.title ?: "详情"
                    "reader" -> chapterTitle
                    else -> "小说漫画"
                }, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }, navigationIcon = {
                if (screen != "home") TextButton(onClick = {
                    screen = if (screen == "reader") "detail" else "home"
                }) { Text("返回") }
            })
        },
        bottomBar = {
            if (screen == "home") Row(modifier = Modifier.fillMaxWidth()) {
                listOf("书架", "发现", "历史").forEachIndexed { i, label ->
                    TextButton(onClick = { tab = i }, modifier = Modifier.weight(1f)) {
                        Text(label, color = if (tab == i) MaterialTheme.colorScheme.primary
                            else MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                }
            }
        }
    ) { pad ->
        Box(modifier = Modifier.fillMaxSize().padding(pad)) {
            when {
                loading -> CircularProgressIndicator(modifier = Modifier.align(Alignment.Center))
                error != null -> Column(modifier = Modifier.align(Alignment.Center).padding(24.dp),
                    horizontalAlignment = Alignment.CenterHorizontally) {
                    Text(error ?: "", color = MaterialTheme.colorScheme.error)
                    Button(onClick = { if (screen == "home") loadHome() else screen = "home" }) { Text("重试") }
                }
                screen == "reader" -> LazyColumn(modifier = Modifier.fillMaxSize().padding(16.dp)) {
                    item { Text(content, style = MaterialTheme.typography.bodyLarge) }
                    if (nextPage != null) item {
                        Button(onClick = { openChapter(chapterTitle, nextPage ?: "", true) },
                            modifier = Modifier.fillMaxWidth().padding(top = 16.dp)) { Text("下一页") }
                    }
                }
                screen == "detail" -> {
                    val d = detail
                    if (d == null) Text("无数据", modifier = Modifier.align(Alignment.Center))
                    else LazyColumn(modifier = Modifier.fillMaxSize().padding(16.dp)) {
                        item {
                            Row {
                                AsyncImage(model = d.cover, contentDescription = d.title,
                                    modifier = Modifier.fillMaxWidth(0.3f).aspectRatio(0.75f),
                                    contentScale = ContentScale.Crop)
                                Column(modifier = Modifier.padding(start = 12.dp)) {
                                    Text(d.title, style = MaterialTheme.typography.titleLarge)
                                    Text(d.author, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }
                            Text(d.intro, modifier = Modifier.padding(vertical = 12.dp))
                            Text("目录（" + d.chapters.size + "章）", style = MaterialTheme.typography.titleMedium)
                        }
                        items(d.chapters) { ch ->
                            Text(ch.first, modifier = Modifier.fillMaxWidth()
                                .clickable { openChapter(ch.first, ch.second, false) }
                                .padding(vertical = 10.dp), maxLines = 1, overflow = TextOverflow.Ellipsis)
                        }
                    }
                }
                tab != 1 -> Text(if (tab == 0) "书架还是空的" else "还没有阅读历史",
                    modifier = Modifier.align(Alignment.Center),
                    color = MaterialTheme.colorScheme.onSurfaceVariant)
                else -> Column(modifier = Modifier.fillMaxSize()) {
                    Row(modifier = Modifier.fillMaxWidth().padding(12.dp),
                        verticalAlignment = Alignment.CenterVertically) {
                        OutlinedTextField(value = query, onValueChange = { query = it },
                            placeholder = { Text("搜书名或作者") }, singleLine = true,
                            modifier = Modifier.weight(1f))
                        Button(onClick = { search() }, modifier = Modifier.padding(start = 8.dp)) { Text("搜索") }
                    }
                    Row(modifier = Modifier.padding(horizontal = 12.dp)) {
                        TextButton(onClick = { comic = false }) {
                            Text("小说", color = if (!comic) MaterialTheme.colorScheme.primary
                                else MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                        TextButton(onClick = { comic = true }) {
                            Text("漫画", color = if (comic) MaterialTheme.colorScheme.primary
                                else MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    }
                    if (comic) Box(modifier = Modifier.fillMaxSize()) {
                        Text("漫画下个版本来", modifier = Modifier.align(Alignment.Center),
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                    } else LazyVerticalGrid(columns = GridCells.Fixed(3),
                        modifier = Modifier.fillMaxSize().padding(12.dp),
                        horizontalArrangement = Arrangement.spacedBy(10.dp),
                        verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        items(books) { book ->
                            Column(modifier = Modifier.clickable { openBook(book) }) {
                                AsyncImage(model = book.cover, contentDescription = book.title,
                                    modifier = Modifier.fillMaxWidth().aspectRatio(0.75f),
                                    contentScale = ContentScale.Crop)
                                Text(book.title, maxLines = 2, overflow = TextOverflow.Ellipsis,
                                    style = MaterialTheme.typography.bodyMedium)
                                Text(book.author, maxLines = 1, overflow = TextOverflow.Ellipsis,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    style = MaterialTheme.typography.bodySmall)
                            }
                        }
                    }
                }
            }
        }
    }
}
'''
for need in ("[64v2]","parseList64","parseDetail64","parseContent64"):
    if need not in payload: die2("载荷缺失 "+need)
if payload.count("{")!=payload.count("}"): die2("括号不平衡")
if any(l.lstrip().startswith("#") for l in payload.splitlines()): die2("Kotlin载荷#行")
act.write_text(payload,encoding="utf-8",newline="\n")
print("[64v2] OK")
PY64V2

# === 64 v3 RW02 dp写死改token/比例 [64v3] ===
python3 << 'PY64V3'
import pathlib, sys
def die3(m): print("[64v3] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die3("缺失ReadingHomeActivity,先跑64v1/v2")
cur=act.read_text(encoding="utf-8")
if "[64v3]" in cur and "ReadingPageSpacing64" in cur:
    print("[64v3] 已应用，跳过"); sys.exit(0)
if "[64v3]" in cur or "ReadingPageSpacing64" in cur: die3("部分命中，拒绝写入")
if "[64v2]" not in cur: die3("前置64v2未应用")
anchor3='private const val BASE64 = "https://www.bqquge.org"'
if cur.count(anchor3)!=1: die3("BASE64锚点不符")
tokens3=anchor3+"""

// [64v3] RW02尺寸token:4dp基准倍数,封面走比例,使用点零dp字面量
private val ReadingBaseSpacing64 = 4.dp
private val ReadingPageSpacing64 = ReadingBaseSpacing64 * 4
private val ReadingContentSpacing64 = ReadingBaseSpacing64 * 3
private val ReadingCompactSpacing64 = ReadingBaseSpacing64 * 2
private val ReadingErrorSpacing64 = ReadingBaseSpacing64 * 6
private val ReadingChapterRowSpacing64 = 10.dp
private val ReadingGridGutter64 = 10.dp
private const val ReadingCoverAspectRatio64 = 0.75f
private const val ReadingDetailCoverWidthFraction64 = 0.3f"""
cur=cur.replace(anchor3,tokens3,1)
pairs3=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3]",1),
 (".padding(24.dp)",".padding(ReadingErrorSpacing64)",1),
 (".padding(16.dp)",".padding(ReadingPageSpacing64)",2),
 (".padding(top = 16.dp)",".padding(top = ReadingPageSpacing64)",1),
 (".padding(start = 12.dp)",".padding(start = ReadingContentSpacing64)",1),
 (".padding(vertical = 12.dp)",".padding(vertical = ReadingContentSpacing64)",1),
 (".padding(vertical = 10.dp)",".padding(vertical = ReadingChapterRowSpacing64)",1),
 (".padding(12.dp)",".padding(ReadingContentSpacing64)",2),
 (".padding(start = 8.dp)",".padding(start = ReadingCompactSpacing64)",1),
 (".padding(horizontal = 12.dp)",".padding(horizontal = ReadingContentSpacing64)",1),
 ("Arrangement.spacedBy(10.dp)","Arrangement.spacedBy(ReadingGridGutter64)",1),
 ("Arrangement.spacedBy(12.dp)","Arrangement.spacedBy(ReadingContentSpacing64)",1),
 (".aspectRatio(0.75f)",".aspectRatio(ReadingCoverAspectRatio64)",2),
 (".fillMaxWidth(0.3f)",".fillMaxWidth(ReadingDetailCoverWidthFraction64)",1),
]
for old3,new3,cnt3 in pairs3:
    if cur.count(old3)!=cnt3: die3("锚点计数不符(%d!=%d): "%(cur.count(old3),cnt3)+old3)
    cur=cur.replace(old3,new3)
import re as re3
if len(re3.findall(r"\d\.dp",cur))!=3: die3("dp字面量应只剩token定义3处,实际%d"%len(re3.findall(r"\d\.dp",cur)))
for need3 in ("[64v3]","ReadingPageSpacing64","ReadingCoverAspectRatio64"):
    if need3 not in cur: die3("产物缺失 "+need3)
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die3("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die3("Kotlin产物#行")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v3] OK")
PY64V3

# === 64 v4 修载荷转义:首行多余单引号+Kotlin字符串内\n被Python展开 [64v4] ===
python3 << 'PY64V4'
import pathlib, sys
def die4(m): print("[64v4] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die4("缺失ReadingHomeActivity,先跑64v1/v2/v3")
cur=act.read_text(encoding="utf-8")
if "[64v5]" in cur:
    print("[64v4] 已被64v5覆盖，跳过"); sys.exit(0)
broken4=[
 ('joinToString("\n") {','joinToString("\\n") {'),
 ('joinToString("\n\n") to next','joinToString("\\n\\n") to next'),
 ('content + "\n\n" + text','content + "\\n\\n" + text'),
]
hits4=sum(cur.count(old4) for old4,_ in broken4)
quote4=cur.startswith("'package ")
if "[64v4]" in cur:
    if hits4==0 and not quote4 and cur.startswith("package ") and cur.count("\\n")==5:
        print("[64v4] 已应用，跳过"); sys.exit(0)
    die4("部分命中，拒绝写入")
if "[64v3]" not in cur: die4("前置64v3未应用")
if not ((hits4==0 and not quote4) or (hits4==3 and quote4)):
    die4("转义坏形计数异常 hits=%d quote=%s"%(hits4,quote4))
if quote4: cur=cur[1:]
for old4,new4 in broken4:
    cur=cur.replace(old4,new4)
oldpkg4="package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3]"
if cur.count(oldpkg4)!=1: die4("包头锚点不符")
cur=cur.replace(oldpkg4,oldpkg4+"[64v4]",1)
if not cur.startswith("package "): die4("产物首行非package")
if sum(cur.count(old4) for old4,_ in broken4)!=0: die4("断行字符串残留")
if cur.count("\\n")!=5: die4("Kotlin换行转义应5处,实际%d"%cur.count("\\n"))
import re as re4
if len(re4.findall(r"\d\.dp",cur))!=3: die4("dp字面量应只剩token定义3处")
for need4 in ("[64v4]","ReadingPageSpacing64","parseContent64"):
    if need4 not in cur: die4("产物缺失 "+need4)
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die4("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die4("Kotlin产物#行")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v4] OK")
PY64V4

# === 64 v5 UI-1+UI-2 A克制大厂风 [64v5] ===
python3 << 'PY64V5'
import base64, pathlib, sys
def die5(m): print("[64v5] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die5("缺失ReadingHomeActivity,先跑64v1-v4")
cur=act.read_text(encoding="utf-8")
if "[64v5]" in cur and "ReadingBgs64" in cur:
    print("[64v5] 已应用，跳过"); sys.exit(0)
if "[64v5]" in cur or "ReadingBgs64" in cur: die5("部分命中，拒绝写入")
if "[64v4]" not in cur: die5("前置64v4未应用")
payload=base64.b64decode("""cGFja2FnZSBjb20uZ2l0aHViLmF2Ym94Lm9zYy51aS5yZWFkaW5nIC8vIFs2NHYxXVs2NHYyXVs2NHYzXVs2NHY0XVs2NHY1XQoK
aW1wb3J0IGFuZHJvaWQuY29udGVudC5Db250ZXh0CmltcG9ydCBhbmRyb2lkLm9zLkJ1bmRsZQppbXBvcnQgYW5kcm9pZHguYWN0
aXZpdHkuQ29tcG9uZW50QWN0aXZpdHkKaW1wb3J0IGFuZHJvaWR4LmFjdGl2aXR5LmNvbXBvc2Uuc2V0Q29udGVudAppbXBvcnQg
YW5kcm9pZHguY29tcG9zZS5mb3VuZGF0aW9uLmJhY2tncm91bmQKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlvbi5j
bGlja2FibGUKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlvbi5sYXlvdXQuQXJyYW5nZW1lbnQKaW1wb3J0IGFuZHJv
aWR4LmNvbXBvc2UuZm91bmRhdGlvbi5sYXlvdXQuQm94CmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLmZvdW5kYXRpb24ubGF5b3V0
LkNvbHVtbgppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5mb3VuZGF0aW9uLmxheW91dC5Sb3cKaW1wb3J0IGFuZHJvaWR4LmNvbXBv
c2UuZm91bmRhdGlvbi5sYXlvdXQuU3BhY2VyCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLmZvdW5kYXRpb24ubGF5b3V0LmFzcGVj
dFJhdGlvCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLmZvdW5kYXRpb24ubGF5b3V0LmZpbGxNYXhIZWlnaHQKaW1wb3J0IGFuZHJv
aWR4LmNvbXBvc2UuZm91bmRhdGlvbi5sYXlvdXQuZmlsbE1heFNpemUKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlv
bi5sYXlvdXQuZmlsbE1heFdpZHRoCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLmZvdW5kYXRpb24ubGF5b3V0LmhlaWdodAppbXBv
cnQgYW5kcm9pZHguY29tcG9zZS5mb3VuZGF0aW9uLmxheW91dC5wYWRkaW5nCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLmZvdW5k
YXRpb24ubGF5b3V0LnNpemUKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlvbi5sYXlvdXQud2lkdGgKaW1wb3J0IGFu
ZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlvbi5sYXp5LkxhenlDb2x1bW4KaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlv
bi5sYXp5LmdyaWQuR3JpZENlbGxzCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLmZvdW5kYXRpb24ubGF6eS5ncmlkLkxhenlWZXJ0
aWNhbEdyaWQKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlvbi5sYXp5LmdyaWQuaXRlbXMKaW1wb3J0IGFuZHJvaWR4
LmNvbXBvc2UuZm91bmRhdGlvbi5sYXp5Lml0ZW1zCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLmZvdW5kYXRpb24ubGF6eS5pdGVt
c0luZGV4ZWQKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UuZm91bmRhdGlvbi5sYXp5LnJlbWVtYmVyTGF6eUxpc3RTdGF0ZQppbXBv
cnQgYW5kcm9pZHguY29tcG9zZS5mb3VuZGF0aW9uLnNoYXBlLkNpcmNsZVNoYXBlCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLmZv
dW5kYXRpb24uc2hhcGUuUm91bmRlZENvcm5lclNoYXBlCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLmZvdW5kYXRpb24udGV4dC5C
YXNpY1RleHRGaWVsZAppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5mb3VuZGF0aW9uLnRleHQuS2V5Ym9hcmRBY3Rpb25zCmltcG9y
dCBhbmRyb2lkeC5jb21wb3NlLmZvdW5kYXRpb24udGV4dC5LZXlib2FyZE9wdGlvbnMKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2Uu
bWF0ZXJpYWwuaWNvbnMuSWNvbnMKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UubWF0ZXJpYWwuaWNvbnMuYXV0b21pcnJvcmVkLmZp
bGxlZC5BcnJvd0JhY2sKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UubWF0ZXJpYWwuaWNvbnMuYXV0b21pcnJvcmVkLmZpbGxlZC5M
aXN0CmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLm1hdGVyaWFsLmljb25zLmZpbGxlZC5Cb29rCmltcG9ydCBhbmRyb2lkeC5jb21w
b3NlLm1hdGVyaWFsLmljb25zLmZpbGxlZC5DbG9zZQppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5tYXRlcmlhbC5pY29ucy5maWxs
ZWQuRXhwbG9yZQppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5tYXRlcmlhbC5pY29ucy5maWxsZWQuSGlzdG9yeQppbXBvcnQgYW5k
cm9pZHguY29tcG9zZS5tYXRlcmlhbC5pY29ucy5maWxsZWQuU2VhcmNoCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLm1hdGVyaWFs
Lmljb25zLmZpbGxlZC5TZXR0aW5ncwppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5tYXRlcmlhbDMuQnV0dG9uCmltcG9ydCBhbmRy
b2lkeC5jb21wb3NlLm1hdGVyaWFsMy5DaXJjdWxhclByb2dyZXNzSW5kaWNhdG9yCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLm1h
dGVyaWFsMy5FeHBlcmltZW50YWxNYXRlcmlhbDNBcGkKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UubWF0ZXJpYWwzLkhvcml6b250
YWxEaXZpZGVyCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLm1hdGVyaWFsMy5JY29uCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLm1h
dGVyaWFsMy5JY29uQnV0dG9uCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLm1hdGVyaWFsMy5NYXRlcmlhbFRoZW1lCmltcG9ydCBh
bmRyb2lkeC5jb21wb3NlLm1hdGVyaWFsMy5OYXZpZ2F0aW9uQmFyCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLm1hdGVyaWFsMy5O
YXZpZ2F0aW9uQmFySXRlbQppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5tYXRlcmlhbDMuU2NhZmZvbGQKaW1wb3J0IGFuZHJvaWR4
LmNvbXBvc2UubWF0ZXJpYWwzLlNsaWRlcgppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5tYXRlcmlhbDMuU3VyZmFjZQppbXBvcnQg
YW5kcm9pZHguY29tcG9zZS5tYXRlcmlhbDMuVGV4dAppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5tYXRlcmlhbDMuVGV4dEJ1dHRv
bgppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5tYXRlcmlhbDMuVG9wQXBwQmFyCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLnJ1bnRp
bWUuQ29tcG9zYWJsZQppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5ydW50aW1lLkxhdW5jaGVkRWZmZWN0CmltcG9ydCBhbmRyb2lk
eC5jb21wb3NlLnJ1bnRpbWUuZ2V0VmFsdWUKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UucnVudGltZS5tdXRhYmxlU3RhdGVPZgpp
bXBvcnQgYW5kcm9pZHguY29tcG9zZS5ydW50aW1lLnJlbWVtYmVyCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLnJ1bnRpbWUucmVt
ZW1iZXJDb3JvdXRpbmVTY29wZQppbXBvcnQgYW5kcm9pZHguY29tcG9zZS5ydW50aW1lLnNldFZhbHVlCmltcG9ydCBhbmRyb2lk
eC5jb21wb3NlLnVpLkFsaWdubWVudAppbXBvcnQgYW5kcm9pZHguY29tcG9zZS51aS5Nb2RpZmllcgppbXBvcnQgYW5kcm9pZHgu
Y29tcG9zZS51aS5kcmF3LmNsaXAKaW1wb3J0IGFuZHJvaWR4LmNvbXBvc2UudWkuZ3JhcGhpY3MuQ29sb3IKaW1wb3J0IGFuZHJv
aWR4LmNvbXBvc2UudWkuZ3JhcGhpY3MuU29saWRDb2xvcgppbXBvcnQgYW5kcm9pZHguY29tcG9zZS51aS5sYXlvdXQuQ29udGVu
dFNjYWxlCmltcG9ydCBhbmRyb2lkeC5jb21wb3NlLnVpLnBsYXRmb3JtLkxvY2FsQ29udGV4dAppbXBvcnQgYW5kcm9pZHguY29t
cG9zZS51aS50ZXh0LlRleHRTdHlsZQppbXBvcnQgYW5kcm9pZHguY29tcG9zZS51aS50ZXh0LmZvbnQuRm9udFdlaWdodAppbXBv
cnQgYW5kcm9pZHguY29tcG9zZS51aS50ZXh0LmlucHV0LkltZUFjdGlvbgppbXBvcnQgYW5kcm9pZHguY29tcG9zZS51aS50ZXh0
LnN0eWxlLlRleHRPdmVyZmxvdwppbXBvcnQgYW5kcm9pZHguY29tcG9zZS51aS51bml0LmRwCmltcG9ydCBhbmRyb2lkeC5jb21w
b3NlLnVpLnVuaXQuc3AKaW1wb3J0IGNvaWwzLmNvbXBvc2UuQXN5bmNJbWFnZQppbXBvcnQgamF2YS5uZXQuVVJMRW5jb2Rlcgpp
bXBvcnQgamF2YS51dGlsLmNvbmN1cnJlbnQuVGltZVVuaXQKaW1wb3J0IGtvdGxpbnguY29yb3V0aW5lcy5EaXNwYXRjaGVycwpp
bXBvcnQga290bGlueC5jb3JvdXRpbmVzLmxhdW5jaAppbXBvcnQga290bGlueC5jb3JvdXRpbmVzLndpdGhDb250ZXh0CmltcG9y
dCBva2h0dHAzLk9rSHR0cENsaWVudAppbXBvcnQgb2todHRwMy5SZXF1ZXN0CmltcG9ydCBvcmcuanNvdXAuSnNvdXAKCi8vIFs2
NHY1XSBVSS0xK1VJLTIgQeWFi+WItuWkp+WOgumjjjrlj5HnjrAv5pCc57SiL+ivpuaDhS/msonmtbjpmIXor7vlmags6Kej5p6Q
5LiN5Y+YCnByaXZhdGUgY29uc3QgdmFsIEJBU0U2NCA9ICJodHRwczovL3d3dy5icXF1Z2Uub3JnIgpwcml2YXRlIHZhbCBodHRw
NjQgPSBPa0h0dHBDbGllbnQuQnVpbGRlcigpCiAgICAuY29ubmVjdFRpbWVvdXQoMTAsIFRpbWVVbml0LlNFQ09ORFMpCiAgICAu
cmVhZFRpbWVvdXQoMTUsIFRpbWVVbml0LlNFQ09ORFMpCiAgICAuYnVpbGQoKQoKLy8gWzY0djNdIFJXMDLlsLrlr7h0b2tlbjo0
ZHDln7rlh4blgI3mlbAs5bCB6Z2i6LWw5q+U5L6LLOS9v+eUqOeCuembtmRw5a2X6Z2i6YePCnByaXZhdGUgdmFsIFJlYWRpbmdC
YXNlU3BhY2luZzY0ID0gNC5kcApwcml2YXRlIHZhbCBSZWFkaW5nUGFnZVNwYWNpbmc2NCA9IFJlYWRpbmdCYXNlU3BhY2luZzY0
ICogNApwcml2YXRlIHZhbCBSZWFkaW5nQ29udGVudFNwYWNpbmc2NCA9IFJlYWRpbmdCYXNlU3BhY2luZzY0ICogMwpwcml2YXRl
IHZhbCBSZWFkaW5nQ29tcGFjdFNwYWNpbmc2NCA9IFJlYWRpbmdCYXNlU3BhY2luZzY0ICogMgpwcml2YXRlIHZhbCBSZWFkaW5n
RXJyb3JTcGFjaW5nNjQgPSBSZWFkaW5nQmFzZVNwYWNpbmc2NCAqIDYKcHJpdmF0ZSB2YWwgUmVhZGluZ0NoYXB0ZXJSb3dTcGFj
aW5nNjQgPSAxMC5kcApwcml2YXRlIHZhbCBSZWFkaW5nR3JpZEd1dHRlcjY0ID0gMTAuZHAKcHJpdmF0ZSBjb25zdCB2YWwgUmVh
ZGluZ0NvdmVyQXNwZWN0UmF0aW82NCA9IDAuNzVmCnByaXZhdGUgY29uc3QgdmFsIFJlYWRpbmdEZXRhaWxDb3ZlcldpZHRoRnJh
Y3Rpb242NCA9IDAuM2YKcHJpdmF0ZSB2YWwgUmVhZGluZ0NvdmVyQ29ybmVyNjQgPSBSZWFkaW5nQmFzZVNwYWNpbmc2NCAqIDMK
cHJpdmF0ZSB2YWwgUmVhZGluZ1RpdGxlQmxvY2s2NCA9IFJlYWRpbmdCYXNlU3BhY2luZzY0ICogMTEKcHJpdmF0ZSB2YWwgUmVh
ZGluZ1RodW1iV2lkdGg2NCA9IFJlYWRpbmdCYXNlU3BhY2luZzY0ICogMTQKcHJpdmF0ZSB2YWwgUmVhZGluZ1JlYWRlck1hcmdp
bldpZGU2NCA9IFJlYWRpbmdCYXNlU3BhY2luZzY0ICogNQpwcml2YXRlIHZhbCBSZWFkaW5nVG91Y2hNaW42NCA9IFJlYWRpbmdC
YXNlU3BhY2luZzY0ICogMTIKCi8vIOmYheivu+iDjOaZr+mihOiuvnRva2Vu57uEKOmbhuS4reWumuS5iSzllK/kuIDpopzoibLk
vovlpJYpOuWQjeensC/lupXoibIv5a2X6ImyLOi3n+maj+S4u+mimOS4um51bGwKcHJpdmF0ZSBkYXRhIGNsYXNzIFJlYWRpbmdC
ZzY0KHZhbCBuYW1lOiBTdHJpbmcsIHZhbCBiZzogQ29sb3I/LCB2YWwgZmc6IENvbG9yPykKcHJpdmF0ZSB2YWwgUmVhZGluZ0Jn
czY0ID0gbGlzdE9mKAogICAgUmVhZGluZ0JnNjQoIui3n+maj+S4u+mimCIsIG51bGwsIG51bGwpLAogICAgUmVhZGluZ0JnNjQo
Iue6uOeZvSIsIENvbG9yKDB4RkZGQUY3RjApLCBDb2xvcigweEZGMkIyQjJCKSksCiAgICBSZWFkaW5nQmc2NCgi57Gz6buEIiwg
Q29sb3IoMHhGRkYzRTlEMiksIENvbG9yKDB4RkYzQTMyMjYpKSwKICAgIFJlYWRpbmdCZzY0KCLmiqTnnLznu78iLCBDb2xvcigw
eEZGRENFOEQ0KSwgQ29sb3IoMHhGRjJFM0IyRSkpLAogICAgUmVhZGluZ0JnNjQoIuWknOWiqCIsIENvbG9yKDB4RkYxNzE5MUMp
LCBDb2xvcigweEZGQzlDREQzKSkKKQoKcHJpdmF0ZSBkYXRhIGNsYXNzIEJvb2s2NCh2YWwgdGl0bGU6IFN0cmluZywgdmFsIGF1
dGhvcjogU3RyaW5nLCB2YWwgY292ZXI6IFN0cmluZywgdmFsIHVybDogU3RyaW5nKQpwcml2YXRlIGRhdGEgY2xhc3MgRGV0YWls
NjQodmFsIHRpdGxlOiBTdHJpbmcsIHZhbCBhdXRob3I6IFN0cmluZywgdmFsIGNvdmVyOiBTdHJpbmcsIHZhbCBpbnRybzogU3Ry
aW5nLCB2YWwgY2hhcHRlcnM6IExpc3Q8UGFpcjxTdHJpbmcsIFN0cmluZz4+KQoKcHJpdmF0ZSBzdXNwZW5kIGZ1biBmZXRjaDY0
KHVybDogU3RyaW5nKTogU3RyaW5nID0gd2l0aENvbnRleHQoRGlzcGF0Y2hlcnMuSU8pIHsKICAgIHZhbCByZXEgPSBSZXF1ZXN0
LkJ1aWxkZXIoKS51cmwodXJsKQogICAgICAgIC5oZWFkZXIoIlVzZXItQWdlbnQiLCAiTW96aWxsYS81LjAgKExpbnV4OyBBbmRy
b2lkIDE0KSBDaHJvbWUvMTIwIE1vYmlsZSBTYWZhcmkvNTM3LjM2IikKICAgICAgICAuaGVhZGVyKCJSZWZlcmVyIiwgQkFTRTY0
ICsgIi8iKQogICAgICAgIC5idWlsZCgpCiAgICBodHRwNjQubmV3Q2FsbChyZXEpLmV4ZWN1dGUoKS51c2UgeyByZXNwIC0+CiAg
ICAgICAgaWYgKCFyZXNwLmlzU3VjY2Vzc2Z1bCkgZXJyb3IoIkhUVFAgIiArIHJlc3AuY29kZSkKICAgICAgICByZXNwLmJvZHk/
LnN0cmluZygpID86IGVycm9yKCLnqbrlk43lupQiKQogICAgfQp9Cgpwcml2YXRlIGZ1biBhYnM2NChocmVmOiBTdHJpbmcpOiBT
dHJpbmcgPSB3aGVuIHsKICAgIGhyZWYuc3RhcnRzV2l0aCgiaHR0cCIpIC0+IGhyZWYKICAgIGhyZWYuc3RhcnRzV2l0aCgiLyIp
IC0+IEJBU0U2NCArIGhyZWYKICAgIGVsc2UgLT4gQkFTRTY0ICsgIi8iICsgaHJlZgp9Cgpwcml2YXRlIGZ1biBwYXJzZUxpc3Q2
NChodG1sOiBTdHJpbmcpOiBMaXN0PEJvb2s2ND4gewogICAgdmFsIGRvYyA9IEpzb3VwLnBhcnNlKGh0bWwpCiAgICByZXR1cm4g
ZG9jLnNlbGVjdCgiZGl2Lml0ZW0iKS5tYXBOb3ROdWxsIHsgaXRlbSAtPgogICAgICAgIHZhbCBhID0gaXRlbS5zZWxlY3RGaXJz
dCgiLml0ZW10eHQgaDMgYSIpID86IHJldHVybkBtYXBOb3ROdWxsIG51bGwKICAgICAgICB2YWwgdGl0bGUgPSBhLnRleHQoKS50
cmltKCkKICAgICAgICBpZiAodGl0bGUuaXNFbXB0eSgpKSByZXR1cm5AbWFwTm90TnVsbCBudWxsCiAgICAgICAgdmFsIGF1dGhv
ciA9IGl0ZW0uc2VsZWN0KCIuaXRlbXR4dCBwIGEiKS5maXJzdE9yTnVsbCB7IGl0LnRleHQoKS5jb250YWlucygi5L2c6ICFIikg
fQogICAgICAgICAgICA/LnRleHQoKT8uc3Vic3RyaW5nQWZ0ZXIoIuS9nOiAhe+8miIpPy50cmltKCkgPzogIiIKICAgICAgICB2
YWwgY292ZXIgPSBpdGVtLnNlbGVjdEZpcnN0KCJpbWciKT8uYXR0cigic3JjIikgPzogIiIKICAgICAgICBCb29rNjQodGl0bGUs
IGF1dGhvciwgY292ZXIsIGFiczY0KGEuYXR0cigiaHJlZiIpKSkKICAgIH0uZGlzdGluY3RCeSB7IGl0LnVybCB9Cn0KCnByaXZh
dGUgZnVuIHBhcnNlRGV0YWlsNjQoaHRtbDogU3RyaW5nKTogRGV0YWlsNjQgewogICAgdmFsIGRvYyA9IEpzb3VwLnBhcnNlKGh0
bWwpCiAgICB2YWwgdGl0bGUgPSBkb2Muc2VsZWN0Rmlyc3QoIi5ib29rdHh0IGgxIik/LnRleHQoKT8udHJpbSgpID86ICIiCiAg
ICB2YWwgYXV0aG9yID0gZG9jLnNlbGVjdCgiLmJvb2t0eHQgcCBhIikuZmlyc3RPck51bGwgeyBpdC50ZXh0KCkuY29udGFpbnMo
IuS9nOiAhSIpIH0KICAgICAgICA/LnRleHQoKT8uc3Vic3RyaW5nQWZ0ZXIoIuS9nOiAhe+8miIpPy50cmltKCkgPzogIiIKICAg
IHZhbCBjb3ZlciA9IGRvYy5zZWxlY3RGaXJzdCgiLmJvb2tkZXRhaWwgPiBpbWciKT8uYXR0cigic3JjIikgPzogIiIKICAgIHZh
bCBpbnRybyA9IGRvYy5zZWxlY3QoIi5kZXMgcCIpLmpvaW5Ub1N0cmluZygiXG4iKSB7IGl0LnRleHQoKS50cmltKCkgfQogICAg
dmFsIHNlZW4gPSBIYXNoU2V0PFN0cmluZz4oKQogICAgdmFsIGNoYXB0ZXJzID0gQXJyYXlMaXN0PFBhaXI8U3RyaW5nLCBTdHJp
bmc+PigpCiAgICBkb2Muc2VsZWN0KCIubmV3ZXN0IGgzIGEiKS5mb3JFYWNoIHsgYSAtPgogICAgICAgIHZhbCB1ID0gYWJzNjQo
YS5hdHRyKCJocmVmIikpCiAgICAgICAgaWYgKHNlZW4uYWRkKHUpKSBjaGFwdGVycy5hZGQoYS50ZXh0KCkudHJpbSgpIHRvIHUp
CiAgICB9CiAgICB2YWwgZGlyID0gZG9jLnNlbGVjdCgiLmRpciBsaSBhIikubWFwIHsgaXQudGV4dCgpLnRyaW0oKSB0byBhYnM2
NChpdC5hdHRyKCJocmVmIikpIH0KICAgICAgICAuZmlsdGVyIHsgc2Vlbi5hZGQoaXQuc2Vjb25kKSB9CiAgICBjaGFwdGVycy5h
ZGRBbGwoZGlyLnJldmVyc2VkKCkpCiAgICByZXR1cm4gRGV0YWlsNjQodGl0bGUsIGF1dGhvciwgY292ZXIsIGludHJvLCBjaGFw
dGVycykKfQoKcHJpdmF0ZSBmdW4gcGFyc2VDb250ZW50NjQoaHRtbDogU3RyaW5nKTogUGFpcjxTdHJpbmcsIFN0cmluZz8+IHsK
ICAgIHZhbCBkb2MgPSBKc291cC5wYXJzZShodG1sKQogICAgdmFsIGNvbiA9IGRvYy5zZWxlY3RGaXJzdCgiZGl2LmNvbiIpID86
IHJldHVybiAiIiB0byBudWxsCiAgICB2YWwgaDEgPSBjb24uc2VsZWN0Rmlyc3QoImgxIik/LnRleHQoKT8udHJpbSgpID86ICIi
CiAgICB2YWwgcGFyYXMgPSBjb24uc2VsZWN0KCJwIikubWFwIHsgaXQudGV4dCgpLnRyaW0oKSB9CiAgICAgICAgLmZpbHRlciB7
IGl0LmlzTm90RW1wdHkoKSAmJiBpdCAhPSBoMSAmJiAhaDEuZW5kc1dpdGgoaXQucmVtb3ZlUHJlZml4KCLnrKwiKS50cmltKCkp
IH0KICAgIHZhbCBuZXh0ID0gZG9jLnNlbGVjdCgiLnByZW5leHQgYSIpLmZpcnN0T3JOdWxsIHsgaXQudGV4dCgpLmNvbnRhaW5z
KCLkuIvkuIDpobUiKSB9CiAgICAgICAgPy5hdHRyKCJocmVmIik/LmxldCB7IGFiczY0KGl0KSB9CiAgICByZXR1cm4gcGFyYXMu
am9pblRvU3RyaW5nKCJcblxuIikgdG8gbmV4dAp9CgpjbGFzcyBSZWFkaW5nSG9tZUFjdGl2aXR5IDogQ29tcG9uZW50QWN0aXZp
dHkoKSB7CiAgICBvdmVycmlkZSBmdW4gb25DcmVhdGUoc2F2ZWRJbnN0YW5jZVN0YXRlOiBCdW5kbGU/KSB7CiAgICAgICAgc3Vw
ZXIub25DcmVhdGUoc2F2ZWRJbnN0YW5jZVN0YXRlKQogICAgICAgIHNldENvbnRlbnQgewogICAgICAgICAgICBNYXRlcmlhbFRo
ZW1lIHsKICAgICAgICAgICAgICAgIFN1cmZhY2UobW9kaWZpZXIgPSBNb2RpZmllci5maWxsTWF4U2l6ZSgpLCBjb2xvciA9IE1h
dGVyaWFsVGhlbWUuY29sb3JTY2hlbWUuYmFja2dyb3VuZCkgewogICAgICAgICAgICAgICAgICAgIFJlYWRpbmdSb290NjQoKQog
ICAgICAgICAgICAgICAgfQogICAgICAgICAgICB9CiAgICAgICAgfQogICAgfQp9CgpAT3B0SW4oRXhwZXJpbWVudGFsTWF0ZXJp
YWwzQXBpOjpjbGFzcykKQENvbXBvc2FibGUKcHJpdmF0ZSBmdW4gUmVhZGluZ1Jvb3Q2NCgpIHsKICAgIHZhbCBjb250ZXh0ID0g
TG9jYWxDb250ZXh0LmN1cnJlbnQKICAgIHZhbCBwcmVmcyA9IHJlbWVtYmVyIHsgY29udGV4dC5nZXRTaGFyZWRQcmVmZXJlbmNl
cygicmVhZGluZzY0IiwgQ29udGV4dC5NT0RFX1BSSVZBVEUpIH0KICAgIHZhciBzY3JlZW4gYnkgcmVtZW1iZXIgeyBtdXRhYmxl
U3RhdGVPZigiaG9tZSIpIH0KICAgIHZhciB0YWIgYnkgcmVtZW1iZXIgeyBtdXRhYmxlU3RhdGVPZigxKSB9CiAgICB2YXIgY29t
aWMgYnkgcmVtZW1iZXIgeyBtdXRhYmxlU3RhdGVPZihmYWxzZSkgfQogICAgdmFyIGJvb2tzIGJ5IHJlbWVtYmVyIHsgbXV0YWJs
ZVN0YXRlT2Y8TGlzdDxCb29rNjQ+PihlbXB0eUxpc3QoKSkgfQogICAgdmFyIGxvYWRpbmcgYnkgcmVtZW1iZXIgeyBtdXRhYmxl
U3RhdGVPZih0cnVlKSB9CiAgICB2YXIgZXJyb3IgYnkgcmVtZW1iZXIgeyBtdXRhYmxlU3RhdGVPZjxTdHJpbmc/PihudWxsKSB9
CiAgICB2YXIgcXVlcnkgYnkgcmVtZW1iZXIgeyBtdXRhYmxlU3RhdGVPZigiIikgfQogICAgdmFyIHNlYXJjaGluZyBieSByZW1l
bWJlciB7IG11dGFibGVTdGF0ZU9mKGZhbHNlKSB9CiAgICB2YXIgZGV0YWlsIGJ5IHJlbWVtYmVyIHsgbXV0YWJsZVN0YXRlT2Y8
RGV0YWlsNjQ/PihudWxsKSB9CiAgICB2YXIgY2hhcHRlcklkeCBieSByZW1lbWJlciB7IG11dGFibGVTdGF0ZU9mKC0xKSB9CiAg
ICB2YXIgY2hhcHRlclRpdGxlIGJ5IHJlbWVtYmVyIHsgbXV0YWJsZVN0YXRlT2YoIiIpIH0KICAgIHZhciBjb250ZW50IGJ5IHJl
bWVtYmVyIHsgbXV0YWJsZVN0YXRlT2YoIiIpIH0KICAgIHZhciBuZXh0UGFnZSBieSByZW1lbWJlciB7IG11dGFibGVTdGF0ZU9m
PFN0cmluZz8+KG51bGwpIH0KICAgIHZhciBpbnRyb09wZW4gYnkgcmVtZW1iZXIgeyBtdXRhYmxlU3RhdGVPZihmYWxzZSkgfQog
ICAgdmFyIGRlc2NPcmRlciBieSByZW1lbWJlciB7IG11dGFibGVTdGF0ZU9mKGZhbHNlKSB9CiAgICB2YXIgYmFyc09uIGJ5IHJl
bWVtYmVyIHsgbXV0YWJsZVN0YXRlT2YoZmFsc2UpIH0KICAgIHZhciB0b2NPbiBieSByZW1lbWJlciB7IG11dGFibGVTdGF0ZU9m
KGZhbHNlKSB9CiAgICB2YXIgc2V0T24gYnkgcmVtZW1iZXIgeyBtdXRhYmxlU3RhdGVPZihmYWxzZSkgfQogICAgdmFyIGZvbnRT
cCBieSByZW1lbWJlciB7IG11dGFibGVTdGF0ZU9mKHByZWZzLmdldEZsb2F0KCJmb250IiwgMThmKSkgfQogICAgdmFyIGxpbmVJ
ZHggYnkgcmVtZW1iZXIgeyBtdXRhYmxlU3RhdGVPZihwcmVmcy5nZXRJbnQoImxpbmUiLCAxKSkgfQogICAgdmFyIGJnSWR4IGJ5
IHJlbWVtYmVyIHsgbXV0YWJsZVN0YXRlT2YocHJlZnMuZ2V0SW50KCJiZyIsIDApKSB9CiAgICB2YXIgd2lkZU1hcmdpbiBieSBy
ZW1lbWJlciB7IG11dGFibGVTdGF0ZU9mKHByZWZzLmdldEJvb2xlYW4oIndpZGUiLCB0cnVlKSkgfQogICAgdmFsIHNjb3BlID0g
cmVtZW1iZXJDb3JvdXRpbmVTY29wZSgpCiAgICB2YWwgZGV0YWlsU3RhdGUgPSByZW1lbWJlckxhenlMaXN0U3RhdGUoKQogICAg
dmFsIHJlYWRlclN0YXRlID0gcmVtZW1iZXJMYXp5TGlzdFN0YXRlKCkKICAgIHZhbCB0b2NTdGF0ZSA9IHJlbWVtYmVyTGF6eUxp
c3RTdGF0ZSgpCgogICAgZnVuIHNhdmVQcmVmcygpIHsKICAgICAgICBwcmVmcy5lZGl0KCkucHV0RmxvYXQoImZvbnQiLCBmb250
U3ApLnB1dEludCgibGluZSIsIGxpbmVJZHgpCiAgICAgICAgICAgIC5wdXRJbnQoImJnIiwgYmdJZHgpLnB1dEJvb2xlYW4oIndp
ZGUiLCB3aWRlTWFyZ2luKS5hcHBseSgpCiAgICB9CiAgICBmdW4gbG9hZEhvbWUoKSB7CiAgICAgICAgbG9hZGluZyA9IHRydWU7
IGVycm9yID0gbnVsbDsgc2VhcmNoaW5nID0gZmFsc2UKICAgICAgICBzY29wZS5sYXVuY2ggewogICAgICAgICAgICB0cnkgeyBi
b29rcyA9IHBhcnNlTGlzdDY0KGZldGNoNjQoQkFTRTY0ICsgIi8iKSkgfQogICAgICAgICAgICBjYXRjaCAoZTogRXhjZXB0aW9u
KSB7IGVycm9yID0gIuWKoOi9veWksei0pe+8miIgKyAoZS5tZXNzYWdlID86ICLnvZHnu5zplJnor68iKSB9CiAgICAgICAgICAg
IGxvYWRpbmcgPSBmYWxzZQogICAgICAgIH0KICAgIH0KICAgIGZ1biBzZWFyY2goKSB7CiAgICAgICAgaWYgKHF1ZXJ5LmlzQmxh
bmsoKSkgcmV0dXJuCiAgICAgICAgbG9hZGluZyA9IHRydWU7IGVycm9yID0gbnVsbDsgc2NyZWVuID0gImhvbWUiOyBzZWFyY2hp
bmcgPSB0cnVlOyBjb21pYyA9IGZhbHNlOyB0YWIgPSAxCiAgICAgICAgc2NvcGUubGF1bmNoIHsKICAgICAgICAgICAgdHJ5IHsK
ICAgICAgICAgICAgICAgIHZhbCB1cmwgPSBCQVNFNjQgKyAiL3NvLyIgKyBVUkxFbmNvZGVyLmVuY29kZShxdWVyeS50cmltKCks
ICJVVEYtOCIpCiAgICAgICAgICAgICAgICBib29rcyA9IHBhcnNlTGlzdDY0KGZldGNoNjQodXJsKSkKICAgICAgICAgICAgICAg
IGlmIChib29rcy5pc0VtcHR5KCkpIGVycm9yID0gIuayoeaQnOWIsOOAiiIgKyBxdWVyeS50cmltKCkgKyAi44CL77yM5o2i5Liq
5Lmm5ZCN6K+V6K+VIgogICAgICAgICAgICB9IGNhdGNoIChlOiBFeGNlcHRpb24pIHsgZXJyb3IgPSAi5pCc57Si5aSx6LSl77ya
IiArIChlLm1lc3NhZ2UgPzogIue9kee7nOmUmeivryIpIH0KICAgICAgICAgICAgbG9hZGluZyA9IGZhbHNlCiAgICAgICAgfQog
ICAgfQogICAgZnVuIG9wZW5Cb29rKGJvb2s6IEJvb2s2NCkgewogICAgICAgIGxvYWRpbmcgPSB0cnVlOyBlcnJvciA9IG51bGw7
IHNjcmVlbiA9ICJkZXRhaWwiOyBpbnRyb09wZW4gPSBmYWxzZTsgZGVzY09yZGVyID0gZmFsc2UKICAgICAgICBzY29wZS5sYXVu
Y2ggewogICAgICAgICAgICB0cnkgeyBkZXRhaWwgPSBwYXJzZURldGFpbDY0KGZldGNoNjQoYm9vay51cmwpKSB9CiAgICAgICAg
ICAgIGNhdGNoIChlOiBFeGNlcHRpb24pIHsgZXJyb3IgPSAi6K+m5oOF5Yqg6L295aSx6LSl77yaIiArIChlLm1lc3NhZ2UgPzog
Iue9kee7nOmUmeivryIpIH0KICAgICAgICAgICAgbG9hZGluZyA9IGZhbHNlCiAgICAgICAgfQogICAgfQogICAgZnVuIG9wZW5D
aGFwdGVyKGlkeDogSW50LCBhcHBlbmQ6IEJvb2xlYW4pIHsKICAgICAgICB2YWwgZCA9IGRldGFpbCA/OiByZXR1cm4KICAgICAg
ICB2YWwgY2ggPSBkLmNoYXB0ZXJzLmdldE9yTnVsbChpZHgpID86IHJldHVybgogICAgICAgIGxvYWRpbmcgPSB0cnVlOyBlcnJv
ciA9IG51bGw7IHNjcmVlbiA9ICJyZWFkZXIiOyB0b2NPbiA9IGZhbHNlOyBiYXJzT24gPSBmYWxzZQogICAgICAgIGlmICghYXBw
ZW5kKSB7IGNoYXB0ZXJJZHggPSBpZHg7IGNoYXB0ZXJUaXRsZSA9IGNoLmZpcnN0OyBjb250ZW50ID0gIiIgfQogICAgICAgIHZh
bCB1cmwgPSBpZiAoYXBwZW5kKSAobmV4dFBhZ2UgPzogcmV0dXJuKSBlbHNlIGNoLnNlY29uZAogICAgICAgIHNjb3BlLmxhdW5j
aCB7CiAgICAgICAgICAgIHRyeSB7CiAgICAgICAgICAgICAgICB2YWwgKHRleHQsIG5leHQpID0gcGFyc2VDb250ZW50NjQoZmV0
Y2g2NCh1cmwpKQogICAgICAgICAgICAgICAgY29udGVudCA9IGlmIChhcHBlbmQpIGNvbnRlbnQgKyAiXG5cbiIgKyB0ZXh0IGVs
c2UgdGV4dAogICAgICAgICAgICAgICAgbmV4dFBhZ2UgPSBuZXh0CiAgICAgICAgICAgICAgICBpZiAoY29udGVudC5pc0JsYW5r
KCkpIGVycm9yID0gIuato+aWh+S4uuepuu+8jOa6kOermeWPr+iDveaUueeJiCIKICAgICAgICAgICAgICAgIGlmICghYXBwZW5k
KSByZWFkZXJTdGF0ZS5zY3JvbGxUb0l0ZW0oMCkKICAgICAgICAgICAgfSBjYXRjaCAoZTogRXhjZXB0aW9uKSB7IGVycm9yID0g
Iuato+aWh+WKoOi9veWksei0pe+8miIgKyAoZS5tZXNzYWdlID86ICLnvZHnu5zplJnor68iKSB9CiAgICAgICAgICAgIGxvYWRp
bmcgPSBmYWxzZQogICAgICAgIH0KICAgIH0KCiAgICBMYXVuY2hlZEVmZmVjdChVbml0KSB7IGxvYWRIb21lKCkgfQogICAgTGF1
bmNoZWRFZmZlY3QodG9jT24pIHsKICAgICAgICBpZiAodG9jT24gJiYgY2hhcHRlcklkeCA+IDApIHRvY1N0YXRlLnNjcm9sbFRv
SXRlbShjaGFwdGVySWR4KQogICAgfQoKICAgIHZhbCBiZyA9IFJlYWRpbmdCZ3M2NFtiZ0lkeC5jb2VyY2VJbigwLCBSZWFkaW5n
QmdzNjQubGFzdEluZGV4KV0KICAgIHZhbCByZWFkZXJCZyA9IGJnLmJnID86IE1hdGVyaWFsVGhlbWUuY29sb3JTY2hlbWUuYmFj
a2dyb3VuZAogICAgdmFsIHJlYWRlckZnID0gYmcuZmcgPzogTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5vbkJhY2tncm91bmQK
ICAgIHZhbCBsaW5lSGVpZ2h0ID0gd2hlbiAobGluZUlkeCkgeyAwIC0+IDEuNWY7IDIgLT4gMi4wZjsgZWxzZSAtPiAxLjc1ZiB9
CiAgICB2YWwgcGFyYXMgPSByZW1lbWJlcihjb250ZW50KSB7IGNvbnRlbnQuc3BsaXQoIlxuXG4iKS5maWx0ZXIgeyBpdC5pc05v
dEJsYW5rKCkgfSB9CiAgICB2YWwgcHJvZ3Jlc3MgPSBpZiAocGFyYXMuaXNFbXB0eSgpKSAwCiAgICAgICAgZWxzZSAoKHJlYWRl
clN0YXRlLmZpcnN0VmlzaWJsZUl0ZW1JbmRleCArIDEpICogMTAwIC8gKHBhcmFzLnNpemUgKyAyKSkuY29lcmNlSW4oMCwgMTAw
KQoKICAgIFNjYWZmb2xkKAogICAgICAgIHRvcEJhciA9IHsKICAgICAgICAgICAgaWYgKHNjcmVlbiAhPSAicmVhZGVyIikgVG9w
QXBwQmFyKHRpdGxlID0gewogICAgICAgICAgICAgICAgVGV4dCh3aGVuIChzY3JlZW4pIHsKICAgICAgICAgICAgICAgICAgICAi
ZGV0YWlsIiAtPiBkZXRhaWw/LnRpdGxlID86ICLor6bmg4UiCiAgICAgICAgICAgICAgICAgICAgZWxzZSAtPiAi5bCP6K+05ryr
55S7IgogICAgICAgICAgICAgICAgfSwgbWF4TGluZXMgPSAxLCBvdmVyZmxvdyA9IFRleHRPdmVyZmxvdy5FbGxpcHNpcykKICAg
ICAgICAgICAgfSwgbmF2aWdhdGlvbkljb24gPSB7CiAgICAgICAgICAgICAgICBpZiAoc2NyZWVuICE9ICJob21lIikgSWNvbkJ1
dHRvbihvbkNsaWNrID0geyBzY3JlZW4gPSAiaG9tZSIgfSkgewogICAgICAgICAgICAgICAgICAgIEljb24oSWNvbnMuQXV0b01p
cnJvcmVkLkZpbGxlZC5BcnJvd0JhY2ssIGNvbnRlbnREZXNjcmlwdGlvbiA9ICLov5Tlm54iKQogICAgICAgICAgICAgICAgfQog
ICAgICAgICAgICB9KQogICAgICAgIH0sCiAgICAgICAgYm90dG9tQmFyID0gewogICAgICAgICAgICBpZiAoc2NyZWVuID09ICJo
b21lIikgTmF2aWdhdGlvbkJhciB7CiAgICAgICAgICAgICAgICB2YWwgdGFicyA9IGxpc3RPZigi5Lmm5p62IiB0byBJY29ucy5G
aWxsZWQuQm9vaywgIuWPkeeOsCIgdG8gSWNvbnMuRmlsbGVkLkV4cGxvcmUsICLljoblj7IiIHRvIEljb25zLkZpbGxlZC5IaXN0
b3J5KQogICAgICAgICAgICAgICAgdGFicy5mb3JFYWNoSW5kZXhlZCB7IGksIChsYWJlbCwgaWNvbikgLT4KICAgICAgICAgICAg
ICAgICAgICBOYXZpZ2F0aW9uQmFySXRlbShzZWxlY3RlZCA9IHRhYiA9PSBpLCBvbkNsaWNrID0geyB0YWIgPSBpIH0sCiAgICAg
ICAgICAgICAgICAgICAgICAgIGljb24gPSB7IEljb24oaWNvbiwgY29udGVudERlc2NyaXB0aW9uID0gbGFiZWwpIH0sCiAgICAg
ICAgICAgICAgICAgICAgICAgIGxhYmVsID0geyBUZXh0KGxhYmVsKSB9KQogICAgICAgICAgICAgICAgfQogICAgICAgICAgICB9
CiAgICAgICAgfQogICAgKSB7IHBhZCAtPgogICAgICAgIEJveChtb2RpZmllciA9IE1vZGlmaWVyLmZpbGxNYXhTaXplKCkucGFk
ZGluZyhwYWQpKSB7CiAgICAgICAgICAgIHdoZW4gewogICAgICAgICAgICAgICAgbG9hZGluZyAmJiBzY3JlZW4gIT0gInJlYWRl
ciIgLT4gTGF6eVZlcnRpY2FsR3JpZChjb2x1bW5zID0gR3JpZENlbGxzLkZpeGVkKDMpLAogICAgICAgICAgICAgICAgICAgIG1v
ZGlmaWVyID0gTW9kaWZpZXIuZmlsbE1heFNpemUoKS5wYWRkaW5nKFJlYWRpbmdQYWdlU3BhY2luZzY0KSwKICAgICAgICAgICAg
ICAgICAgICBob3Jpem9udGFsQXJyYW5nZW1lbnQgPSBBcnJhbmdlbWVudC5zcGFjZWRCeShSZWFkaW5nQ29udGVudFNwYWNpbmc2
NCksCiAgICAgICAgICAgICAgICAgICAgdmVydGljYWxBcnJhbmdlbWVudCA9IEFycmFuZ2VtZW50LnNwYWNlZEJ5KFJlYWRpbmdQ
YWdlU3BhY2luZzY0KSkgewogICAgICAgICAgICAgICAgICAgIGl0ZW1zKDkpIHsKICAgICAgICAgICAgICAgICAgICAgICAgQ29s
dW1uIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgIEJveChtb2RpZmllciA9IE1vZGlmaWVyLmZpbGxNYXhXaWR0aCgpLmFz
cGVjdFJhdGlvKFJlYWRpbmdDb3ZlckFzcGVjdFJhdGlvNjQpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgLmNsaXAo
Um91bmRlZENvcm5lclNoYXBlKFJlYWRpbmdDb3ZlckNvcm5lcjY0KSkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAu
YmFja2dyb3VuZChNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLnN1cmZhY2VDb250YWluZXJIaWdoKSkKICAgICAgICAgICAgICAg
ICAgICAgICAgICAgIFNwYWNlcihtb2RpZmllciA9IE1vZGlmaWVyLmhlaWdodChSZWFkaW5nQ29tcGFjdFNwYWNpbmc2NCkpCiAg
ICAgICAgICAgICAgICAgICAgICAgICAgICBCb3gobW9kaWZpZXIgPSBNb2RpZmllci5maWxsTWF4V2lkdGgoKS5oZWlnaHQoUmVh
ZGluZ0NvbnRlbnRTcGFjaW5nNjQpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgLmJhY2tncm91bmQoTWF0ZXJpYWxU
aGVtZS5jb2xvclNjaGVtZS5zdXJmYWNlQ29udGFpbmVySGlnaCkpCiAgICAgICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAg
ICAgICAgICAgICB9CiAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICBlcnJvciAhPSBudWxsICYmIHNjcmVlbiAhPSAi
cmVhZGVyIiAtPiBDb2x1bW4oCiAgICAgICAgICAgICAgICAgICAgbW9kaWZpZXIgPSBNb2RpZmllci5hbGlnbihBbGlnbm1lbnQu
Q2VudGVyKS5wYWRkaW5nKFJlYWRpbmdFcnJvclNwYWNpbmc2NCksCiAgICAgICAgICAgICAgICAgICAgaG9yaXpvbnRhbEFsaWdu
bWVudCA9IEFsaWdubWVudC5DZW50ZXJIb3Jpem9udGFsbHkpIHsKICAgICAgICAgICAgICAgICAgICBUZXh0KGVycm9yID86ICIi
LCBjb2xvciA9IE1hdGVyaWFsVGhlbWUuY29sb3JTY2hlbWUuZXJyb3IpCiAgICAgICAgICAgICAgICAgICAgU3BhY2VyKG1vZGlm
aWVyID0gTW9kaWZpZXIuaGVpZ2h0KFJlYWRpbmdDb250ZW50U3BhY2luZzY0KSkKICAgICAgICAgICAgICAgICAgICBCdXR0b24o
b25DbGljayA9IHsgaWYgKHNjcmVlbiA9PSAiaG9tZSIpIGxvYWRIb21lKCkgZWxzZSBzY3JlZW4gPSAiaG9tZSIgfSkgeyBUZXh0
KCLph43or5UiKSB9CiAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICBzY3JlZW4gPT0gInJlYWRlciIgLT4gQm94KG1v
ZGlmaWVyID0gTW9kaWZpZXIuZmlsbE1heFNpemUoKS5iYWNrZ3JvdW5kKHJlYWRlckJnKSkgewogICAgICAgICAgICAgICAgICAg
IGlmIChsb2FkaW5nKSBDaXJjdWxhclByb2dyZXNzSW5kaWNhdG9yKG1vZGlmaWVyID0gTW9kaWZpZXIuYWxpZ24oQWxpZ25tZW50
LkNlbnRlcikpCiAgICAgICAgICAgICAgICAgICAgZWxzZSBpZiAoZXJyb3IgIT0gbnVsbCkgQ29sdW1uKG1vZGlmaWVyID0gTW9k
aWZpZXIuYWxpZ24oQWxpZ25tZW50LkNlbnRlcikKICAgICAgICAgICAgICAgICAgICAgICAgLnBhZGRpbmcoUmVhZGluZ0Vycm9y
U3BhY2luZzY0KSwgaG9yaXpvbnRhbEFsaWdubWVudCA9IEFsaWdubWVudC5DZW50ZXJIb3Jpem9udGFsbHkpIHsKICAgICAgICAg
ICAgICAgICAgICAgICAgVGV4dChlcnJvciA/OiAiIiwgY29sb3IgPSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLmVycm9yKQog
ICAgICAgICAgICAgICAgICAgICAgICBCdXR0b24ob25DbGljayA9IHsgc2NyZWVuID0gImRldGFpbCIgfSkgeyBUZXh0KCLlm57n
m67lvZUiKSB9CiAgICAgICAgICAgICAgICAgICAgfSBlbHNlIExhenlDb2x1bW4oc3RhdGUgPSByZWFkZXJTdGF0ZSwgbW9kaWZp
ZXIgPSBNb2RpZmllci5maWxsTWF4U2l6ZSgpCiAgICAgICAgICAgICAgICAgICAgICAgIC5jbGlja2FibGUgeyBiYXJzT24gPSAh
YmFyc09uIH0KICAgICAgICAgICAgICAgICAgICAgICAgLnBhZGRpbmcoaG9yaXpvbnRhbCA9IGlmICh3aWRlTWFyZ2luKSBSZWFk
aW5nUmVhZGVyTWFyZ2luV2lkZTY0IGVsc2UgUmVhZGluZ1BhZ2VTcGFjaW5nNjQpKSB7CiAgICAgICAgICAgICAgICAgICAgICAg
IGl0ZW0gewogICAgICAgICAgICAgICAgICAgICAgICAgICAgVGV4dChjaGFwdGVyVGl0bGUsIGNvbG9yID0gcmVhZGVyRmcsIGZv
bnRXZWlnaHQgPSBGb250V2VpZ2h0LkJvbGQsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgZm9udFNpemUgPSAyMi5z
cCwgbW9kaWZpZXIgPSBNb2RpZmllci5wYWRkaW5nKHZlcnRpY2FsID0gUmVhZGluZ0Vycm9yU3BhY2luZzY0KSkKICAgICAgICAg
ICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICBpdGVtcyhwYXJhcykgeyBwIC0+CiAgICAgICAgICAgICAg
ICAgICAgICAgICAgICBUZXh0KCLjgIDjgIAiICsgcCwgY29sb3IgPSByZWFkZXJGZywgZm9udFNpemUgPSBmb250U3Auc3AsCiAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgbGluZUhlaWdodCA9IChmb250U3AgKiBsaW5lSGVpZ2h0KS5zcCwKICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICBtb2RpZmllciA9IE1vZGlmaWVyLnBhZGRpbmcoYm90dG9tID0gUmVhZGluZ0NvbnRl
bnRTcGFjaW5nNjQpKQogICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgIGl0ZW0gewogICAg
ICAgICAgICAgICAgICAgICAgICAgICAgU3BhY2VyKG1vZGlmaWVyID0gTW9kaWZpZXIuaGVpZ2h0KFJlYWRpbmdQYWdlU3BhY2lu
ZzY0KSkKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmIChuZXh0UGFnZSAhPSBudWxsKSBCdXR0b24ob25DbGljayA9IHsg
b3BlbkNoYXB0ZXIoY2hhcHRlcklkeCwgdHJ1ZSkgfSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBtb2RpZmllciA9
IE1vZGlmaWVyLmZpbGxNYXhXaWR0aCgpKSB7IFRleHQoIue7p+e7reacrOeroCIpIH0KICAgICAgICAgICAgICAgICAgICAgICAg
ICAgIGVsc2UgaWYgKGRldGFpbCAhPSBudWxsICYmIGNoYXB0ZXJJZHggPCAoZGV0YWlsPy5jaGFwdGVycz8uc2l6ZSA/OiAwKSAt
IDEpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgQnV0dG9uKG9uQ2xpY2sgPSB7IG9wZW5DaGFwdGVyKGNoYXB0ZXJJ
ZHggKyAxLCBmYWxzZSkgfSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgbW9kaWZpZXIgPSBNb2RpZmllci5m
aWxsTWF4V2lkdGgoKSkgewogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBUZXh0KCLkuIvkuIDnq6DvvJoiICsg
KGRldGFpbD8uY2hhcHRlcnM/LmdldE9yTnVsbChjaGFwdGVySWR4ICsgMSk/LmZpcnN0ID86ICIiKSkKICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBlbHNlIFRleHQoIuW3suaYr+acgOaWsOeroCIs
IGNvbG9yID0gcmVhZGVyRmcsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgbW9kaWZpZXIgPSBNb2RpZmllci5wYWRk
aW5nKFJlYWRpbmdQYWdlU3BhY2luZzY0KSkKICAgICAgICAgICAgICAgICAgICAgICAgICAgIFNwYWNlcihtb2RpZmllciA9IE1v
ZGlmaWVyLmhlaWdodChSZWFkaW5nRXJyb3JTcGFjaW5nNjQpKQogICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAg
ICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgIGlmIChiYXJzT24pIENvbHVtbihtb2RpZmllciA9IE1vZGlmaWVyLmZpbGxN
YXhTaXplKCkpIHsKICAgICAgICAgICAgICAgICAgICAgICAgU3VyZmFjZShjb2xvciA9IE1hdGVyaWFsVGhlbWUuY29sb3JTY2hl
bWUuc3VyZmFjZUNvbnRhaW5lciwgbW9kaWZpZXIgPSBNb2RpZmllci5maWxsTWF4V2lkdGgoKSkgewogICAgICAgICAgICAgICAg
ICAgICAgICAgICAgUm93KHZlcnRpY2FsQWxpZ25tZW50ID0gQWxpZ25tZW50LkNlbnRlclZlcnRpY2FsbHksCiAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgbW9kaWZpZXIgPSBNb2RpZmllci5wYWRkaW5nKGhvcml6b250YWwgPSBSZWFkaW5nQ29tcGFj
dFNwYWNpbmc2NCkpIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBJY29uQnV0dG9uKG9uQ2xpY2sgPSB7IHNjcmVl
biA9ICJkZXRhaWwiIH0pIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgSWNvbihJY29ucy5BdXRvTWlycm9y
ZWQuRmlsbGVkLkFycm93QmFjaywgY29udGVudERlc2NyaXB0aW9uID0gIui/lOWbnuebruW9lSIpCiAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIENvbHVtbihtb2RpZmllciA9IE1vZGlmaWVy
LndlaWdodCgxZikpIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgVGV4dChkZXRhaWw/LnRpdGxlID86ICIi
LCBtYXhMaW5lcyA9IDEsIG92ZXJmbG93ID0gVGV4dE92ZXJmbG93LkVsbGlwc2lzLAogICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgc3R5bGUgPSBNYXRlcmlhbFRoZW1lLnR5cG9ncmFwaHkudGl0bGVTbWFsbCkKICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgVGV4dChjaGFwdGVyVGl0bGUsIG1heExpbmVzID0gMSwgb3ZlcmZsb3cgPSBUZXh0T3ZlcmZs
b3cuRWxsaXBzaXMsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb2xvciA9IE1hdGVyaWFsVGhlbWUu
Y29sb3JTY2hlbWUub25TdXJmYWNlVmFyaWFudCwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHN0eWxl
ID0gTWF0ZXJpYWxUaGVtZS50eXBvZ3JhcGh5LmJvZHlTbWFsbCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICB9CiAg
ICAgICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAgICAgICAgICAgICAg
ICAgU3BhY2VyKG1vZGlmaWVyID0gTW9kaWZpZXIud2VpZ2h0KDFmKSkKICAgICAgICAgICAgICAgICAgICAgICAgaWYgKHNldE9u
KSBTdXJmYWNlKGNvbG9yID0gTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5zdXJmYWNlQ29udGFpbmVyLAogICAgICAgICAgICAg
ICAgICAgICAgICAgICAgbW9kaWZpZXIgPSBNb2RpZmllci5maWxsTWF4V2lkdGgoKSkgewogICAgICAgICAgICAgICAgICAgICAg
ICAgICAgQ29sdW1uKG1vZGlmaWVyID0gTW9kaWZpZXIucGFkZGluZyhSZWFkaW5nUGFnZVNwYWNpbmc2NCkpIHsKICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICBUZXh0KCLlrZflj7cgIiArIGZvbnRTcC50b0ludCgpLCBzdHlsZSA9IE1hdGVyaWFsVGhl
bWUudHlwb2dyYXBoeS5sYWJlbExhcmdlKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFNsaWRlcih2YWx1ZSA9IGZv
bnRTcCwgb25WYWx1ZUNoYW5nZSA9IHsgZm9udFNwID0gaXQ7IHNhdmVQcmVmcygpIH0sCiAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgIHZhbHVlUmFuZ2UgPSAxNmYuLjI0Ziwgc3RlcHMgPSA3KQogICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgIFJvdyh2ZXJ0aWNhbEFsaWdubWVudCA9IEFsaWdubWVudC5DZW50ZXJWZXJ0aWNhbGx5KSB7CiAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgIFRleHQoIuihjOi3nSIsIHN0eWxlID0gTWF0ZXJpYWxUaGVtZS50eXBvZ3JhcGh5LmxhYmVsTGFy
Z2UpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGxpc3RPZigi57Sn5YeRIiwgIuagh+WHhiIsICLlrr3mnb4i
KS5mb3JFYWNoSW5kZXhlZCB7IGksIHMgLT4KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFRleHRCdXR0
b24ob25DbGljayA9IHsgbGluZUlkeCA9IGk7IHNhdmVQcmVmcygpIH0pIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICBUZXh0KHMsIGNvbG9yID0gaWYgKGxpbmVJZHggPT0gaSkgTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5w
cmltYXJ5CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGVsc2UgTWF0ZXJpYWxUaGVtZS5j
b2xvclNjaGVtZS5vblN1cmZhY2VWYXJpYW50KQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgIFJvdyh2ZXJ0aWNhbEFsaWdubWVudCA9IEFsaWdubWVudC5DZW50ZXJWZXJ0aWNhbGx5
KSB7CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFRleHQoIuiDjOaZryIsIHN0eWxlID0gTWF0ZXJpYWxUaGVt
ZS50eXBvZ3JhcGh5LmxhYmVsTGFyZ2UpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFJlYWRpbmdCZ3M2NC5m
b3JFYWNoSW5kZXhlZCB7IGksIGIgLT4KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFRleHRCdXR0b24o
b25DbGljayA9IHsgYmdJZHggPSBpOyBzYXZlUHJlZnMoKSB9KSB7CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgVGV4dChiLm5hbWUsIGNvbG9yID0gaWYgKGJnSWR4ID09IGkpIE1hdGVyaWFsVGhlbWUuY29sb3JTY2hlbWUucHJp
bWFyeQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBlbHNlIE1hdGVyaWFsVGhlbWUuY29s
b3JTY2hlbWUub25TdXJmYWNlVmFyaWFudCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0KICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICBSb3codmVydGljYWxBbGlnbm1lbnQgPSBBbGlnbm1lbnQuQ2VudGVyVmVydGljYWxseSkg
ewogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBUZXh0KCLovrnot50iLCBzdHlsZSA9IE1hdGVyaWFsVGhlbWUu
dHlwb2dyYXBoeS5sYWJlbExhcmdlKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBUZXh0QnV0dG9uKG9uQ2xp
Y2sgPSB7IHdpZGVNYXJnaW4gPSBmYWxzZTsgc2F2ZVByZWZzKCkgfSkgewogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgVGV4dCgi56qEIiwgY29sb3IgPSBpZiAoIXdpZGVNYXJnaW4pIE1hdGVyaWFsVGhlbWUuY29sb3JTY2hlbWUucHJp
bWFyeQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGVsc2UgTWF0ZXJpYWxUaGVtZS5jb2xvclNj
aGVtZS5vblN1cmZhY2VWYXJpYW50KQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgIFRleHRCdXR0b24ob25DbGljayA9IHsgd2lkZU1hcmdpbiA9IHRydWU7IHNhdmVQcmVmcygp
IH0pIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFRleHQoIuWuvSIsIGNvbG9yID0gaWYgKHdpZGVN
YXJnaW4pIE1hdGVyaWFsVGhlbWUuY29sb3JTY2hlbWUucHJpbWFyeQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgIGVsc2UgTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5vblN1cmZhY2VWYXJpYW50KQogICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAg
ICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgIFN1cmZhY2UoY29sb3Ig
PSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLnN1cmZhY2VDb250YWluZXIsIG1vZGlmaWVyID0gTW9kaWZpZXIuZmlsbE1heFdp
ZHRoKCkpIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgIFJvdyh2ZXJ0aWNhbEFsaWdubWVudCA9IEFsaWdubWVudC5DZW50
ZXJWZXJ0aWNhbGx5LAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIG1vZGlmaWVyID0gTW9kaWZpZXIucGFkZGluZyho
b3Jpem9udGFsID0gUmVhZGluZ0NvbXBhY3RTcGFjaW5nNjQpKSB7CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgSWNv
bkJ1dHRvbihvbkNsaWNrID0geyB0b2NPbiA9IHRydWUgfSkgewogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBJ
Y29uKEljb25zLkF1dG9NaXJyb3JlZC5GaWxsZWQuTGlzdCwgY29udGVudERlc2NyaXB0aW9uID0gIuebruW9lSIpCiAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFRleHRCdXR0b24ob25DbGlj
ayA9IHsgb3BlbkNoYXB0ZXIoY2hhcHRlcklkeCAtIDEsIGZhbHNlKSB9LAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICBlbmFibGVkID0gY2hhcHRlcklkeCA+IDApIHsgVGV4dCgi5LiK5LiA56ugIikgfQogICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgIFRleHQoIuacrOeroCAiICsgcHJvZ3Jlc3MgKyAiJSIsIG1vZGlmaWVyID0gTW9kaWZpZXIud2VpZ2h0KDFmKSwK
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgY29sb3IgPSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLm9uU3Vy
ZmFjZVZhcmlhbnQsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHN0eWxlID0gTWF0ZXJpYWxUaGVtZS50eXBv
Z3JhcGh5LmJvZHlTbWFsbCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBUZXh0QnV0dG9uKG9uQ2xpY2sgPSB7IG9w
ZW5DaGFwdGVyKGNoYXB0ZXJJZHggKyAxLCBmYWxzZSkgfSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgZW5h
YmxlZCA9IGRldGFpbCAhPSBudWxsICYmIGNoYXB0ZXJJZHggPCAoZGV0YWlsPy5jaGFwdGVycz8uc2l6ZSA/OiAwKSAtIDEpIHsg
VGV4dCgi5LiL5LiA56ugIikgfQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIEljb25CdXR0b24ob25DbGljayA9IHsg
c2V0T24gPSAhc2V0T24gfSkgewogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBJY29uKEljb25zLkZpbGxlZC5T
ZXR0aW5ncywgY29udGVudERlc2NyaXB0aW9uID0gIumYheivu+iuvue9riIpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgfQogICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAg
ICAgICAgfQogICAgICAgICAgICAgICAgICAgIGlmICh0b2NPbikgQm94KG1vZGlmaWVyID0gTW9kaWZpZXIuZmlsbE1heFNpemUo
KQogICAgICAgICAgICAgICAgICAgICAgICAuYmFja2dyb3VuZChNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLnNjcmltLmNvcHko
YWxwaGEgPSAwLjRmKSkKICAgICAgICAgICAgICAgICAgICAgICAgLmNsaWNrYWJsZSB7IHRvY09uID0gZmFsc2UgfSkgewogICAg
ICAgICAgICAgICAgICAgICAgICBTdXJmYWNlKGNvbG9yID0gTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5zdXJmYWNlLAogICAg
ICAgICAgICAgICAgICAgICAgICAgICAgbW9kaWZpZXIgPSBNb2RpZmllci5maWxsTWF4SGVpZ2h0KCkuZmlsbE1heFdpZHRoKDAu
OGYpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgLmNsaWNrYWJsZSB7IH0pIHsKICAgICAgICAgICAgICAgICAgICAg
ICAgICAgIENvbHVtbiB7CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgVGV4dCgi55uu5b2VIiwgc3R5bGUgPSBNYXRl
cmlhbFRoZW1lLnR5cG9ncmFwaHkudGl0bGVNZWRpdW0sCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIG1vZGlm
aWVyID0gTW9kaWZpZXIucGFkZGluZyhSZWFkaW5nUGFnZVNwYWNpbmc2NCkpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgTGF6eUNvbHVtbihzdGF0ZSA9IHRvY1N0YXRlLCBtb2RpZmllciA9IE1vZGlmaWVyLmZpbGxNYXhTaXplKCkpIHsKICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgaXRlbXNJbmRleGVkKGRldGFpbD8uY2hhcHRlcnMgPzogZW1wdHlMaXN0KCkp
IHsgaSwgY2ggLT4KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFRleHQoY2guZmlyc3QsIG1heExpbmVz
ID0gMSwgb3ZlcmZsb3cgPSBUZXh0T3ZlcmZsb3cuRWxsaXBzaXMsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgY29sb3IgPSBpZiAoaSA9PSBjaGFwdGVySWR4KSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLnByaW1hcnkKICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgZWxzZSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1l
Lm9uU3VyZmFjZSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBmb250V2VpZ2h0ID0gaWYgKGkg
PT0gY2hhcHRlcklkeCkgRm9udFdlaWdodC5Cb2xkIGVsc2UgRm9udFdlaWdodC5Ob3JtYWwsCiAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgbW9kaWZpZXIgPSBNb2RpZmllci5maWxsTWF4V2lkdGgoKQogICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAuY2xpY2thYmxlIHsgb3BlbkNoYXB0ZXIoaSwgZmFsc2UpIH0KICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgLnBhZGRpbmcoaG9yaXpvbnRhbCA9IFJlYWRpbmdQYWdl
U3BhY2luZzY0LAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgdmVydGljYWwgPSBS
ZWFkaW5nQ29udGVudFNwYWNpbmc2NCkpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAg
IH0KICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICBzY3JlZW4gPT0gImRldGFp
bCIgLT4gewogICAgICAgICAgICAgICAgICAgIHZhbCBkID0gZGV0YWlsCiAgICAgICAgICAgICAgICAgICAgaWYgKGQgPT0gbnVs
bCkgVGV4dCgi5peg5pWw5o2uIiwgbW9kaWZpZXIgPSBNb2RpZmllci5hbGlnbihBbGlnbm1lbnQuQ2VudGVyKSkKICAgICAgICAg
ICAgICAgICAgICBlbHNlIExhenlDb2x1bW4oc3RhdGUgPSBkZXRhaWxTdGF0ZSwgbW9kaWZpZXIgPSBNb2RpZmllci5maWxsTWF4
U2l6ZSgpCiAgICAgICAgICAgICAgICAgICAgICAgIC5wYWRkaW5nKGhvcml6b250YWwgPSBSZWFkaW5nUGFnZVNwYWNpbmc2NCkp
IHsKICAgICAgICAgICAgICAgICAgICAgICAgaXRlbSB7CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBSb3cgewogICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgIEFzeW5jSW1hZ2UobW9kZWwgPSBkLmNvdmVyLCBjb250ZW50RGVzY3JpcHRpb24gPSBk
LnRpdGxlLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBtb2RpZmllciA9IE1vZGlmaWVyLmZpbGxNYXhXaWR0
aChSZWFkaW5nRGV0YWlsQ292ZXJXaWR0aEZyYWN0aW9uNjQpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAuYXNwZWN0UmF0aW8oUmVhZGluZ0NvdmVyQXNwZWN0UmF0aW82NCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgIC5jbGlwKFJvdW5kZWRDb3JuZXJTaGFwZShSZWFkaW5nQ292ZXJDb3JuZXI2NCkpLAogICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICBjb250ZW50U2NhbGUgPSBDb250ZW50U2NhbGUuQ3JvcCkKICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICBDb2x1bW4obW9kaWZpZXIgPSBNb2RpZmllci5wYWRkaW5nKHN0YXJ0ID0gUmVhZGluZ0NvbnRlbnRTcGFjaW5nNjQp
KSB7CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFRleHQoZC50aXRsZSwgc3R5bGUgPSBNYXRlcmlhbFRoZW1l
LnR5cG9ncmFwaHkuaGVhZGxpbmVTbWFsbCwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGZvbnRXZWln
aHQgPSBGb250V2VpZ2h0LkJvbGQpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFNwYWNlcihtb2RpZmllciA9
IE1vZGlmaWVyLmhlaWdodChSZWFkaW5nQ29tcGFjdFNwYWNpbmc2NCkpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgIFRleHQoZC5hdXRob3IsIGNvbG9yID0gTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5vblN1cmZhY2VWYXJpYW50KQogICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBTcGFjZXIobW9kaWZpZXIgPSBNb2RpZmllci5oZWlnaHQoUmVhZGluZ0Nv
bnRlbnRTcGFjaW5nNjQpKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBSb3coaG9yaXpvbnRhbEFycmFuZ2Vt
ZW50ID0gQXJyYW5nZW1lbnQuc3BhY2VkQnkoUmVhZGluZ0NvbXBhY3RTcGFjaW5nNjQpKSB7CiAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICBTdXJmYWNlKHNoYXBlID0gQ2lyY2xlU2hhcGUsCiAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgY29sb3IgPSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLnN1cmZhY2VDb250YWluZXJIaWdoKSB7
CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgVGV4dCgi5YWxICIgKyBkLmNoYXB0ZXJzLnNpemUg
KyAiIOeroCIsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIG1vZGlmaWVyID0gTW9kaWZp
ZXIucGFkZGluZyhob3Jpem9udGFsID0gUmVhZGluZ0NvbnRlbnRTcGFjaW5nNjQsCiAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICB2ZXJ0aWNhbCA9IFJlYWRpbmdCYXNlU3BhY2luZzY0KSwKICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgc3R5bGUgPSBNYXRlcmlhbFRoZW1lLnR5cG9ncmFwaHkubGFiZWxNZWRp
dW0pCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICBTdXJmYWNlKHNoYXBlID0gQ2lyY2xlU2hhcGUsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgY29sb3IgPSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLnN1cmZhY2VDb250YWluZXJIaWdoKSB7CiAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgVGV4dCgiYnFxdWdlLm9yZyIsCiAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgIG1vZGlmaWVyID0gTW9kaWZpZXIucGFkZGluZyhob3Jpem9udGFsID0gUmVhZGlu
Z0NvbnRlbnRTcGFjaW5nNjQsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICB2ZXJ0
aWNhbCA9IFJlYWRpbmdCYXNlU3BhY2luZzY0KSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgc3R5bGUgPSBNYXRlcmlhbFRoZW1lLnR5cG9ncmFwaHkubGFiZWxNZWRpdW0pCiAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBTcGFj
ZXIobW9kaWZpZXIgPSBNb2RpZmllci5oZWlnaHQoUmVhZGluZ1BhZ2VTcGFjaW5nNjQpKQogICAgICAgICAgICAgICAgICAgICAg
ICAgICAgVGV4dChkLmludHJvLCBtYXhMaW5lcyA9IGlmIChpbnRyb09wZW4pIEludC5NQVhfVkFMVUUgZWxzZSAzLAogICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgIG92ZXJmbG93ID0gVGV4dE92ZXJmbG93LkVsbGlwc2lzLAogICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgIGNvbG9yID0gTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5vblN1cmZhY2VWYXJpYW50KQogICAgICAg
ICAgICAgICAgICAgICAgICAgICAgVGV4dEJ1dHRvbihvbkNsaWNrID0geyBpbnRyb09wZW4gPSAhaW50cm9PcGVuIH0pIHsKICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICBUZXh0KGlmIChpbnRyb09wZW4pICLmlLbotbciIGVsc2UgIuWxleW8gCIpCiAg
ICAgICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBCdXR0b24ob25DbGljayA9IHsg
aWYgKGQuY2hhcHRlcnMuaXNOb3RFbXB0eSgpKSBvcGVuQ2hhcHRlcigwLCBmYWxzZSkgfSwKICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICBtb2RpZmllciA9IE1vZGlmaWVyLmZpbGxNYXhXaWR0aCgpKSB7IFRleHQoIuW8gOWni+mYheivuyIpIH0KICAg
ICAgICAgICAgICAgICAgICAgICAgICAgIFNwYWNlcihtb2RpZmllciA9IE1vZGlmaWVyLmhlaWdodChSZWFkaW5nUGFnZVNwYWNp
bmc2NCkpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBSb3codmVydGljYWxBbGlnbm1lbnQgPSBBbGlnbm1lbnQuQ2VudGVy
VmVydGljYWxseSkgewogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIFRleHQoIuebruW9lSDCtyAiICsgZC5jaGFwdGVy
cy5zaXplICsgIueroCIsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHN0eWxlID0gTWF0ZXJpYWxUaGVtZS50
eXBvZ3JhcGh5LnRpdGxlTWVkaXVtLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBtb2RpZmllciA9IE1vZGlm
aWVyLndlaWdodCgxZikpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgVGV4dEJ1dHRvbihvbkNsaWNrID0geyBkZXNj
T3JkZXIgPSAhZGVzY09yZGVyIH0pIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgVGV4dChpZiAoZGVzY09y
ZGVyKSAi5YCS5bqPIiBlbHNlICLmraPluo8iKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICBUZXh0QnV0dG9uKG9uQ2xpY2sgPSB7CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgIHNjb3BlLmxhdW5jaCB7IGRldGFpbFN0YXRlLnNjcm9sbFRvSXRlbShkLmNoYXB0ZXJzLnNpemUpIH0KICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICB9KSB7IFRleHQoIuWIsOacgOaWsOeroCIpIH0KICAgICAgICAgICAgICAgICAgICAgICAgICAg
IH0KICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICB2YWwgc2hvd24gPSBpZiAoZGVzY09y
ZGVyKSBkLmNoYXB0ZXJzLndpdGhJbmRleCgpLnJldmVyc2VkKCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGVsc2UgZC5j
aGFwdGVycy53aXRoSW5kZXgoKS50b0xpc3QoKQogICAgICAgICAgICAgICAgICAgICAgICBpdGVtcyhzaG93bikgeyBpdiAtPgog
ICAgICAgICAgICAgICAgICAgICAgICAgICAgQ29sdW1uIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBUZXh0KGl2
LnZhbHVlLmZpcnN0LCBtYXhMaW5lcyA9IDEsIG92ZXJmbG93ID0gVGV4dE92ZXJmbG93LkVsbGlwc2lzLAogICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICBtb2RpZmllciA9IE1vZGlmaWVyLmZpbGxNYXhXaWR0aCgpLmhlaWdodChSZWFkaW5nVG91
Y2hNaW42NCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIC5jbGlja2FibGUgeyBvcGVuQ2hhcHRlcihp
di5pbmRleCwgZmFsc2UpIH0KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIC5wYWRkaW5nKHZlcnRpY2Fs
ID0gUmVhZGluZ0NvbnRlbnRTcGFjaW5nNjQpKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIEhvcml6b250YWxEaXZp
ZGVyKGNvbG9yID0gTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5vdXRsaW5lVmFyaWFudCkKICAgICAgICAgICAgICAgICAgICAg
ICAgICAgIH0KICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAgICAgICAgIH0K
ICAgICAgICAgICAgICAgIHRhYiAhPSAxIC0+IENvbHVtbihtb2RpZmllciA9IE1vZGlmaWVyLmFsaWduKEFsaWdubWVudC5DZW50
ZXIpLAogICAgICAgICAgICAgICAgICAgIGhvcml6b250YWxBbGlnbm1lbnQgPSBBbGlnbm1lbnQuQ2VudGVySG9yaXpvbnRhbGx5
KSB7CiAgICAgICAgICAgICAgICAgICAgSWNvbihpZiAodGFiID09IDApIEljb25zLkZpbGxlZC5Cb29rIGVsc2UgSWNvbnMuRmls
bGVkLkhpc3RvcnksCiAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRlbnREZXNjcmlwdGlvbiA9IG51bGwsIG1vZGlmaWVyID0g
TW9kaWZpZXIuc2l6ZShSZWFkaW5nVG91Y2hNaW42NCksCiAgICAgICAgICAgICAgICAgICAgICAgIHRpbnQgPSBNYXRlcmlhbFRo
ZW1lLmNvbG9yU2NoZW1lLm9uU3VyZmFjZVZhcmlhbnQpCiAgICAgICAgICAgICAgICAgICAgU3BhY2VyKG1vZGlmaWVyID0gTW9k
aWZpZXIuaGVpZ2h0KFJlYWRpbmdDb250ZW50U3BhY2luZzY0KSkKICAgICAgICAgICAgICAgICAgICBUZXh0KGlmICh0YWIgPT0g
MCkgIuS5puaetui/mOaYr+epuueahCIgZWxzZSAi6L+Y5rKh5pyJ6ZiF6K+75Y6G5Y+yIiwKICAgICAgICAgICAgICAgICAgICAg
ICAgY29sb3IgPSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLm9uU3VyZmFjZVZhcmlhbnQpCiAgICAgICAgICAgICAgICB9CiAg
ICAgICAgICAgICAgICBlbHNlIC0+IENvbHVtbihtb2RpZmllciA9IE1vZGlmaWVyLmZpbGxNYXhTaXplKCkpIHsKICAgICAgICAg
ICAgICAgICAgICBTdXJmYWNlKHNoYXBlID0gQ2lyY2xlU2hhcGUsIGNvbG9yID0gTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5z
dXJmYWNlQ29udGFpbmVySGlnaCwKICAgICAgICAgICAgICAgICAgICAgICAgbW9kaWZpZXIgPSBNb2RpZmllci5maWxsTWF4V2lk
dGgoKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgLnBhZGRpbmcoaG9yaXpvbnRhbCA9IFJlYWRpbmdQYWdlU3BhY2luZzY0
LCB2ZXJ0aWNhbCA9IFJlYWRpbmdDb21wYWN0U3BhY2luZzY0KSkgewogICAgICAgICAgICAgICAgICAgICAgICBSb3codmVydGlj
YWxBbGlnbm1lbnQgPSBBbGlnbm1lbnQuQ2VudGVyVmVydGljYWxseSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgIG1vZGlm
aWVyID0gTW9kaWZpZXIucGFkZGluZyhob3Jpem9udGFsID0gUmVhZGluZ1BhZ2VTcGFjaW5nNjQpKSB7CiAgICAgICAgICAgICAg
ICAgICAgICAgICAgICBJY29uKEljb25zLkZpbGxlZC5TZWFyY2gsIGNvbnRlbnREZXNjcmlwdGlvbiA9ICLmkJzntKIiLAogICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgIHRpbnQgPSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLm9uU3VyZmFjZVZhcmlh
bnQpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBTcGFjZXIobW9kaWZpZXIgPSBNb2RpZmllci53aWR0aChSZWFkaW5nQ29t
cGFjdFNwYWNpbmc2NCkpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBCb3gobW9kaWZpZXIgPSBNb2RpZmllci53ZWlnaHQo
MWYpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgLnBhZGRpbmcodmVydGljYWwgPSBSZWFkaW5nQ29udGVudFNwYWNp
bmc2NCkpIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiAocXVlcnkuaXNFbXB0eSgpKSBUZXh0KCLmkJzkuabl
kI3miJbkvZzogIUiLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb2xvciA9IE1hdGVyaWFsVGhlbWUuY29s
b3JTY2hlbWUub25TdXJmYWNlVmFyaWFudCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBCYXNpY1RleHRGaWVsZCh2
YWx1ZSA9IHF1ZXJ5LCBvblZhbHVlQ2hhbmdlID0geyBxdWVyeSA9IGl0IH0sCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgIHNpbmdsZUxpbmUgPSB0cnVlLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICB0ZXh0U3R5bGUgPSBU
ZXh0U3R5bGUoY29sb3IgPSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLm9uU3VyZmFjZSksCiAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgIGN1cnNvckJydXNoID0gU29saWRDb2xvcihNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLnByaW1hcnkp
LAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBrZXlib2FyZE9wdGlvbnMgPSBLZXlib2FyZE9wdGlvbnMoaW1l
QWN0aW9uID0gSW1lQWN0aW9uLlNlYXJjaCksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGtleWJvYXJkQWN0
aW9ucyA9IEtleWJvYXJkQWN0aW9ucyhvblNlYXJjaCA9IHsgc2VhcmNoKCkgfSksCiAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICAgICAgIG1vZGlmaWVyID0gTW9kaWZpZXIuZmlsbE1heFdpZHRoKCkpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICB9
CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiAocXVlcnkuaXNOb3RFbXB0eSgpKSBJY29uQnV0dG9uKG9uQ2xpY2sgPSB7
IHF1ZXJ5ID0gIiI7IGxvYWRIb21lKCkgfSkgewogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIEljb24oSWNvbnMuRmls
bGVkLkNsb3NlLCBjb250ZW50RGVzY3JpcHRpb24gPSAi5riF6ZmkIikKICAgICAgICAgICAgICAgICAgICAgICAgICAgIH0KICAg
ICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgIH0KICAgICAgICAgICAgICAgICAgICBTdXJmYWNlKHNo
YXBlID0gQ2lyY2xlU2hhcGUsIGNvbG9yID0gTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5zdXJmYWNlQ29udGFpbmVySGlnaCwK
ICAgICAgICAgICAgICAgICAgICAgICAgbW9kaWZpZXIgPSBNb2RpZmllci5wYWRkaW5nKGhvcml6b250YWwgPSBSZWFkaW5nUGFn
ZVNwYWNpbmc2NCkpIHsKICAgICAgICAgICAgICAgICAgICAgICAgUm93KG1vZGlmaWVyID0gTW9kaWZpZXIucGFkZGluZyhSZWFk
aW5nQmFzZVNwYWNpbmc2NCkpIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGxpc3RPZigi5bCP6K+0IiB0byBmYWxzZSwg
Iua8q+eUuyIgdG8gdHJ1ZSkuZm9yRWFjaCB7IChsYWJlbCwgaXNDb21pYykgLT4KICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICBTdXJmYWNlKHNoYXBlID0gQ2lyY2xlU2hhcGUsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGNvbG9y
ID0gaWYgKGNvbWljID09IGlzQ29taWMpIE1hdGVyaWFsVGhlbWUuY29sb3JTY2hlbWUucHJpbWFyeUNvbnRhaW5lcgogICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgZWxzZSBDb2xvci5UcmFuc3BhcmVudCwKICAgICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgbW9kaWZpZXIgPSBNb2RpZmllci5jbGlja2FibGUgeyBjb21pYyA9IGlzQ29taWMgfSkgewogICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBUZXh0KGxhYmVsLCBtb2RpZmllciA9IE1vZGlmaWVyLnBhZGRpbmcoCiAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBob3Jpem9udGFsID0gUmVhZGluZ0Vycm9yU3BhY2luZzY0LCB2
ZXJ0aWNhbCA9IFJlYWRpbmdDb21wYWN0U3BhY2luZzY0KSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
IGNvbG9yID0gaWYgKGNvbWljID09IGlzQ29taWMpIE1hdGVyaWFsVGhlbWUuY29sb3JTY2hlbWUub25QcmltYXJ5Q29udGFpbmVy
CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgZWxzZSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1l
Lm9uU3VyZmFjZVZhcmlhbnQpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAg
ICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAg
IGlmIChjb21pYykgQ29sdW1uKG1vZGlmaWVyID0gTW9kaWZpZXIuZmlsbE1heFNpemUoKSwKICAgICAgICAgICAgICAgICAgICAg
ICAgaG9yaXpvbnRhbEFsaWdubWVudCA9IEFsaWdubWVudC5DZW50ZXJIb3Jpem9udGFsbHksCiAgICAgICAgICAgICAgICAgICAg
ICAgIHZlcnRpY2FsQXJyYW5nZW1lbnQgPSBBcnJhbmdlbWVudC5DZW50ZXIpIHsKICAgICAgICAgICAgICAgICAgICAgICAgSWNv
bihJY29ucy5GaWxsZWQuRXhwbG9yZSwgY29udGVudERlc2NyaXB0aW9uID0gbnVsbCwKICAgICAgICAgICAgICAgICAgICAgICAg
ICAgIG1vZGlmaWVyID0gTW9kaWZpZXIuc2l6ZShSZWFkaW5nVG91Y2hNaW42NCksCiAgICAgICAgICAgICAgICAgICAgICAgICAg
ICB0aW50ID0gTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5vblN1cmZhY2VWYXJpYW50KQogICAgICAgICAgICAgICAgICAgICAg
ICBTcGFjZXIobW9kaWZpZXIgPSBNb2RpZmllci5oZWlnaHQoUmVhZGluZ0NvbnRlbnRTcGFjaW5nNjQpKQogICAgICAgICAgICAg
ICAgICAgICAgICBUZXh0KCLmvKvnlLvkuIvkuKrniYjmnKzmnaUiLCBjb2xvciA9IE1hdGVyaWFsVGhlbWUuY29sb3JTY2hlbWUu
b25TdXJmYWNlVmFyaWFudCkKICAgICAgICAgICAgICAgICAgICAgICAgU3BhY2VyKG1vZGlmaWVyID0gTW9kaWZpZXIuaGVpZ2h0
KFJlYWRpbmdDb250ZW50U3BhY2luZzY0KSkKICAgICAgICAgICAgICAgICAgICAgICAgQnV0dG9uKG9uQ2xpY2sgPSB7IGNvbWlj
ID0gZmFsc2UgfSkgeyBUZXh0KCLlhYjnnIvlsI/or7QiKSB9CiAgICAgICAgICAgICAgICAgICAgfSBlbHNlIGlmIChzZWFyY2hp
bmcpIExhenlDb2x1bW4obW9kaWZpZXIgPSBNb2RpZmllci5maWxsTWF4U2l6ZSgpCiAgICAgICAgICAgICAgICAgICAgICAgIC5w
YWRkaW5nKGhvcml6b250YWwgPSBSZWFkaW5nUGFnZVNwYWNpbmc2NCkpIHsKICAgICAgICAgICAgICAgICAgICAgICAgaXRlbXMo
Ym9va3MpIHsgYm9vayAtPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgUm93KG1vZGlmaWVyID0gTW9kaWZpZXIuZmlsbE1h
eFdpZHRoKCkuY2xpY2thYmxlIHsgb3BlbkJvb2soYm9vaykgfQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIC5wYWRk
aW5nKHZlcnRpY2FsID0gUmVhZGluZ0NvbnRlbnRTcGFjaW5nNjQpKSB7CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
QXN5bmNJbWFnZShtb2RlbCA9IGJvb2suY292ZXIsIGNvbnRlbnREZXNjcmlwdGlvbiA9IGJvb2sudGl0bGUsCiAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgIG1vZGlmaWVyID0gTW9kaWZpZXIud2lkdGgoUmVhZGluZ1RodW1iV2lkdGg2NCkKICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIC5hc3BlY3RSYXRpbyhSZWFkaW5nQ292ZXJBc3BlY3RSYXRpbzY0
KQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgLmNsaXAoUm91bmRlZENvcm5lclNoYXBlKFJlYWRpbmdD
b3ZlckNvcm5lcjY0KSksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGNvbnRlbnRTY2FsZSA9IENvbnRlbnRT
Y2FsZS5Dcm9wKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIENvbHVtbihtb2RpZmllciA9IE1vZGlmaWVyLnBhZGRp
bmcoc3RhcnQgPSBSZWFkaW5nQ29udGVudFNwYWNpbmc2NCkpIHsKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
VGV4dChib29rLnRpdGxlLCBzdHlsZSA9IE1hdGVyaWFsVGhlbWUudHlwb2dyYXBoeS50aXRsZVNtYWxsLAogICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgbWF4TGluZXMgPSAyLCBvdmVyZmxvdyA9IFRleHRPdmVyZmxvdy5FbGxpcHNpcykK
ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgVGV4dChib29rLmF1dGhvciwgY29sb3IgPSBNYXRlcmlhbFRoZW1l
LmNvbG9yU2NoZW1lLm9uU3VyZmFjZVZhcmlhbnQsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBzdHls
ZSA9IE1hdGVyaWFsVGhlbWUudHlwb2dyYXBoeS5ib2R5U21hbGwpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQog
ICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICAgICAgSG9yaXpvbnRhbERpdmlkZXIo
Y29sb3IgPSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLm91dGxpbmVWYXJpYW50KQogICAgICAgICAgICAgICAgICAgICAgICB9
CiAgICAgICAgICAgICAgICAgICAgfSBlbHNlIENvbHVtbihtb2RpZmllciA9IE1vZGlmaWVyLmZpbGxNYXhTaXplKCkpIHsKICAg
ICAgICAgICAgICAgICAgICAgICAgUm93KHZlcnRpY2FsQWxpZ25tZW50ID0gQWxpZ25tZW50LkNlbnRlclZlcnRpY2FsbHksCiAg
ICAgICAgICAgICAgICAgICAgICAgICAgICBtb2RpZmllciA9IE1vZGlmaWVyLmZpbGxNYXhXaWR0aCgpCiAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgLnBhZGRpbmcoaG9yaXpvbnRhbCA9IFJlYWRpbmdQYWdlU3BhY2luZzY0LCB2ZXJ0aWNhbCA9IFJl
YWRpbmdDb250ZW50U3BhY2luZzY0KSkgewogICAgICAgICAgICAgICAgICAgICAgICAgICAgVGV4dCgi54Ot6Zeo5o6o6I2QIiwg
c3R5bGUgPSBNYXRlcmlhbFRoZW1lLnR5cG9ncmFwaHkudGl0bGVNZWRpdW0sCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgZm9udFdlaWdodCA9IEZvbnRXZWlnaHQuQm9sZCwgbW9kaWZpZXIgPSBNb2RpZmllci53ZWlnaHQoMWYpKQogICAgICAgICAg
ICAgICAgICAgICAgICAgICAgVGV4dCgiYnFxdWdlLm9yZyIsIGNvbG9yID0gTWF0ZXJpYWxUaGVtZS5jb2xvclNjaGVtZS5vblN1
cmZhY2VWYXJpYW50LAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHN0eWxlID0gTWF0ZXJpYWxUaGVtZS50eXBvZ3Jh
cGh5LmJvZHlTbWFsbCkKICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICBMYXp5VmVydGlj
YWxHcmlkKGNvbHVtbnMgPSBHcmlkQ2VsbHMuRml4ZWQoMyksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICBtb2RpZmllciA9
IE1vZGlmaWVyLmZpbGxNYXhTaXplKCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAucGFkZGluZyhob3Jpem9udGFs
ID0gUmVhZGluZ1BhZ2VTcGFjaW5nNjQpLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgaG9yaXpvbnRhbEFycmFuZ2VtZW50
ID0gQXJyYW5nZW1lbnQuc3BhY2VkQnkoUmVhZGluZ0NvbnRlbnRTcGFjaW5nNjQpLAogICAgICAgICAgICAgICAgICAgICAgICAg
ICAgdmVydGljYWxBcnJhbmdlbWVudCA9IEFycmFuZ2VtZW50LnNwYWNlZEJ5KFJlYWRpbmdQYWdlU3BhY2luZzY0KSkgewogICAg
ICAgICAgICAgICAgICAgICAgICAgICAgaXRlbXMoYm9va3MpIHsgYm9vayAtPgogICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgIENvbHVtbihtb2RpZmllciA9IE1vZGlmaWVyLmNsaWNrYWJsZSB7IG9wZW5Cb29rKGJvb2spIH0pIHsKICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgQXN5bmNJbWFnZShtb2RlbCA9IGJvb2suY292ZXIsIGNvbnRlbnREZXNjcmlwdGlvbiA9
IGJvb2sudGl0bGUsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBtb2RpZmllciA9IE1vZGlmaWVyLmZp
bGxNYXhXaWR0aCgpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgLmFzcGVjdFJhdGlvKFJlYWRp
bmdDb3ZlckFzcGVjdFJhdGlvNjQpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgLmNsaXAoUm91
bmRlZENvcm5lclNoYXBlKFJlYWRpbmdDb3ZlckNvcm5lcjY0KSksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
ICAgICBjb250ZW50U2NhbGUgPSBDb250ZW50U2NhbGUuQ3JvcCkKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
U3BhY2VyKG1vZGlmaWVyID0gTW9kaWZpZXIuaGVpZ2h0KFJlYWRpbmdDb21wYWN0U3BhY2luZzY0KSkKICAgICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgVGV4dChib29rLnRpdGxlLCBtYXhMaW5lcyA9IDIsIG92ZXJmbG93ID0gVGV4dE92ZXJmbG93
LkVsbGlwc2lzLAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgc3R5bGUgPSBNYXRlcmlhbFRoZW1lLnR5
cG9ncmFwaHkuYm9keU1lZGl1bSwKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIG1vZGlmaWVyID0gTW9k
aWZpZXIuaGVpZ2h0KFJlYWRpbmdUaXRsZUJsb2NrNjQpKQogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBUZXh0
KGJvb2suYXV0aG9yLCBtYXhMaW5lcyA9IDEsIG92ZXJmbG93ID0gVGV4dE92ZXJmbG93LkVsbGlwc2lzLAogICAgICAgICAgICAg
ICAgICAgICAgICAgICAgICAgICAgICAgICAgY29sb3IgPSBNYXRlcmlhbFRoZW1lLmNvbG9yU2NoZW1lLm9uU3VyZmFjZVZhcmlh
bnQsCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBzdHlsZSA9IE1hdGVyaWFsVGhlbWUudHlwb2dyYXBo
eS5ib2R5U21hbGwpCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgICAgICAgICAgICAg
fQogICAgICAgICAgICAgICAgICAgICAgICB9CiAgICAgICAgICAgICAgICAgICAgfQogICAgICAgICAgICAgICAgfQogICAgICAg
ICAgICB9CiAgICAgICAgfQogICAgfQp9Cg==""").decode("utf-8")
for need5 in ("[64v5]","ReadingBgs64","parseList64","parseDetail64","parseContent64","NavigationBar"):
    if need5 not in payload: die5("载荷缺失 "+need5)
if payload.count("{")!=payload.count("}") or payload.count("(")!=payload.count(")"): die5("括号不平衡")
if any(l.lstrip().startswith("#") for l in payload.splitlines()): die5("Kotlin载荷#行")
if not payload.startswith("package "): die5("载荷首行非package")
act.write_text(payload,encoding="utf-8",newline="\n")
print("[64v5] OK")
PY64V5

# === 64 v6 阅读器工具栏自动淡出 [64v6] ===
python3 << 'PY64V6'
import pathlib, sys
def die6(m): print("[64v6] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die6("缺失ReadingHomeActivity,先跑64v1-v5")
cur=act.read_text(encoding="utf-8")
if "[64v6]" in cur and "ReadingBarsAutoHideMs64" in cur:
    print("[64v6] 已应用，跳过"); sys.exit(0)
if "[64v6]" in cur or "ReadingBarsAutoHideMs64" in cur: die6("部分命中，拒绝写入")
if "[64v5]" not in cur: die6("前置64v5未应用")
pairs6=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6]"),
 ("import androidx.compose.foundation.background",
  "import androidx.compose.animation.AnimatedVisibility\nimport androidx.compose.animation.fadeIn\nimport androidx.compose.animation.fadeOut\nimport androidx.compose.foundation.background"),
 ("import kotlinx.coroutines.Dispatchers",
  "import kotlinx.coroutines.Dispatchers\nimport kotlinx.coroutines.delay"),
 ("private val ReadingTouchMin64 = ReadingBaseSpacing64 * 12",
  "private val ReadingTouchMin64 = ReadingBaseSpacing64 * 12\nprivate const val ReadingBarsAutoHideMs64 = 3000L // [64v6] 工具栏显形后自动淡出延时"),
 ('loading = true; error = null; screen = "reader"; tocOn = false; barsOn = false',
  'loading = true; error = null; screen = "reader"; tocOn = false; setOn = false; barsOn = !append // [64v6] 进章先显工具栏再自动淡出,续接本章不打扰'),
 ("""    LaunchedEffect(tocOn) {
        if (tocOn && chapterIdx > 0) tocState.scrollToItem(chapterIdx)
    }""",
  """    LaunchedEffect(tocOn) {
        if (tocOn && chapterIdx > 0) tocState.scrollToItem(chapterIdx)
    }
    // [64v6] 工具栏自动淡出:显形3秒后淡出;目录/设置打开或加载中暂停计时,关闭后重新计时;点正文可再呼出
    LaunchedEffect(barsOn, tocOn, setOn, loading, screen) {
        if (barsOn && !tocOn && !setOn && !loading && screen == "reader") {
            delay(ReadingBarsAutoHideMs64)
            barsOn = false
        }
    }"""),
 ("                    if (barsOn) Column(modifier = Modifier.fillMaxSize()) {",
  "                    AnimatedVisibility(visible = barsOn, enter = fadeIn(), exit = fadeOut(), modifier = Modifier.fillMaxSize()) { Column(modifier = Modifier.fillMaxSize()) { // [64v6] 淡入淡出"),
 ("                    }\n                    if (tocOn) Box(modifier = Modifier.fillMaxSize()",
  "                    }\n                    }\n                    if (tocOn) Box(modifier = Modifier.fillMaxSize()"),
]
for old6,new6 in pairs6:
    if cur.count(old6)!=1: die6("锚点计数不符(%d!=1): "%cur.count(old6)+old6[:70])
    cur=cur.replace(old6,new6,1)
for need6 in ("[64v6]","ReadingBarsAutoHideMs64","AnimatedVisibility","fadeOut","delay(ReadingBarsAutoHideMs64)"):
    if need6 not in cur: die6("产物缺失 "+need6)
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die6("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die6("Kotlin产物#行")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v6] OK")
PY64V6

# === 64 v7 修开始阅读最新章/正文无限加载/首页分类加载更多 [64v7] ===
python3 << 'PY64V7'
import pathlib, re, sys
def die7(m): print("[64v7] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die7("缺失ReadingHomeActivity,先跑64v1-v6")
cur=act.read_text(encoding="utf-8")
if "[64v7]" in cur and "ReadingCats64" in cur:
    print("[64v7] 已应用，跳过"); sys.exit(0)
if "[64v7]" in cur or "ReadingCats64" in cur: die7("部分命中，拒绝写入")
if "[64v6]" not in cur: die7("前置64v6未应用")
pairs7=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7]",1),
 ("import androidx.compose.foundation.lazy.LazyColumn",
  "import androidx.compose.foundation.lazy.LazyColumn\nimport androidx.compose.foundation.lazy.LazyRow",1),
 ("import androidx.compose.foundation.lazy.grid.GridCells",
  "import androidx.compose.foundation.lazy.grid.GridCells\nimport androidx.compose.foundation.lazy.grid.GridItemSpan",1),
 ("import androidx.compose.material3.NavigationBarItem",
  "import androidx.compose.material3.NavigationBarItem\nimport androidx.compose.material3.OutlinedButton",1),
 ("import kotlinx.coroutines.Dispatchers",
  "import kotlinx.coroutines.CancellationException\nimport kotlinx.coroutines.Dispatchers\nimport kotlinx.coroutines.Job",1),
 ("""private const val BASE64 = "https://www.bqquge.org"
private val http64 = OkHttpClient.Builder()
    .connectTimeout(10, TimeUnit.SECONDS)
    .readTimeout(15, TimeUnit.SECONDS)
    .build()""",
  """private const val BASE64 = "https://www.bqquge.org"
// [64v7] 分类表:名称 to 源站路径,2026-12-27逐个实测,轻小是/qing
private val ReadingCats64 = listOf(
    "推荐" to "", "连载" to "/lianzai", "完结" to "/wanjie", "玄幻" to "/xuanhuan",
    "奇幻" to "/qihuan", "武侠" to "/wuxia", "仙侠" to "/xianxia", "都市" to "/dushi",
    "军事" to "/junshi", "历史" to "/lishi", "游戏" to "/youxi", "体育" to "/tiyu",
    "科幻" to "/kehuan", "悬疑" to "/xuanyi", "轻小" to "/qing", "穿越" to "/chuanyue",
    "言情" to "/yanqing"
)
// [64v7] 整调用20秒封顶,正文不再无限加载
private val http64 = OkHttpClient.Builder()
    .connectTimeout(8, TimeUnit.SECONDS)
    .readTimeout(12, TimeUnit.SECONDS)
    .callTimeout(20, TimeUnit.SECONDS)
    .build()""",1),
 ("""    val seen = HashSet<String>()
    val chapters = ArrayList<Pair<String, String>>()
    doc.select(".newest h3 a").forEach { a ->
        val u = abs64(a.attr("href"))
        if (seen.add(u)) chapters.add(a.text().trim() to u)
    }
    val dir = doc.select(".dir li a").map { it.text().trim() to abs64(it.attr("href")) }
        .filter { seen.add(it.second) }
    chapters.addAll(dir.reversed())""",
  """    val seen = HashSet<String>()
    val chapters = ArrayList<Pair<String, String>>()
    // [64v7] 目录源站本身正序,先放目录,最新章只补尾部去重,开始阅读才是第一章
    val dir = doc.select(".dir li a").map { it.text().trim() to abs64(it.attr("href")) }
        .filter { seen.add(it.second) }
    chapters.addAll(dir)
    doc.select(".newest h3 a").forEach { a ->
        val u = abs64(a.attr("href"))
        if (seen.add(u)) chapters.add(a.text().trim() to u)
    }""",1),
 ("""    val con = doc.selectFirst("div.con") ?: return "" to null""",
  """    val con = doc.selectFirst("div.con") ?: doc.selectFirst("#content")
        ?: doc.selectFirst(".content") ?: doc.selectFirst("div#chaptercontent")
        ?: return "" to null""",1),
 ("""    val paras = con.select("p").map { it.text().trim() }
        .filter { it.isNotEmpty() && it != h1 && !h1.endsWith(it.removePrefix("第").trim()) }
    val next = doc.select(".prenext a").firstOrNull { it.text().contains("下一页") }
        ?.attr("href")?.let { abs64(it) }""",
  """    var paras = con.select("p").map { it.text().trim() }
        .filter { it.isNotEmpty() && it != h1 && !h1.endsWith(it.removePrefix("第").trim()) }
    if (paras.isEmpty()) paras = con.wholeText().lines().map { it.trim() }
        .filter { it.isNotEmpty() && it != h1 }
    val next = (doc.select(".prenext a").firstOrNull { it.text().contains("下一页") }
        ?: doc.select("a").firstOrNull { it.text().contains("下一页") })
        ?.attr("href")?.let { abs64(it) }""",1),
 ("    var searching by remember { mutableStateOf(false) }",
  """    var searching by remember { mutableStateOf(false) }
    var catName by remember { mutableStateOf("推荐") }
    var catPath by remember { mutableStateOf("") }
    var catPage by remember { mutableStateOf(0) }
    var hasMore by remember { mutableStateOf(true) }
    var loadingMore by remember { mutableStateOf(false) }
    var moreError by remember { mutableStateOf<String?>(null) }
    var job by remember { mutableStateOf<Job?>(null) }""",1),
 ("""    fun loadHome() {
        loading = true; error = null; searching = false
        scope.launch {
            try { books = parseList64(fetch64(BASE64 + "/")) }
            catch (e: Exception) { error = "加载失败：" + (e.message ?: "网络错误") }
            loading = false
        }
    }""",
  """    fun loadCategory(name: String, path: String) {
        catName = name; catPath = path; catPage = if (path.isEmpty()) 0 else 1
        hasMore = true; loadingMore = false; moreError = null
        loading = true; error = null; searching = false; screen = "home"; comic = false; tab = 1
        job?.cancel()
        job = scope.launch {
            try {
                val url = if (path.isEmpty()) BASE64 + "/" else BASE64 + path
                val list = parseList64(fetch64(url))
                books = list
                if (list.isEmpty()) error = "这个分类暂时没抓到书，换个分类或重试"
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { error = "加载失败：" + (e.message ?: "网络错误") }
            loading = false
        }
    }
    fun loadHome() { loadCategory(catName, catPath) }
    fun loadMore() {
        if (loading || loadingMore || searching || comic || !hasMore) return
        val path = if (catPath.isEmpty()) "/lianzai" else catPath
        val next = catPage + 1
        loadingMore = true; moreError = null
        job = scope.launch {
            try {
                val url = if (next <= 1) BASE64 + path else BASE64 + path + "/" + next
                val list = parseList64(fetch64(url)).filter { b -> books.none { it.url == b.url } }
                if (list.isEmpty()) hasMore = false
                else { books = books + list; catPage = next }
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { moreError = "加载更多失败，点重试" }
            loadingMore = false
        }
    }""",1),
 ("""        loading = true; error = null; screen = "home"; searching = true; comic = false; tab = 1
        scope.launch {""",
  """        loading = true; error = null; screen = "home"; searching = true; comic = false; tab = 1
        job?.cancel()
        job = scope.launch {""",1),
 ("""            } catch (e: Exception) { error = "搜索失败：" + (e.message ?: "网络错误") }""",
  """            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { error = "搜索失败：" + (e.message ?: "网络错误") }""",1),
 ("""        loading = true; error = null; screen = "detail"; introOpen = false; descOrder = false
        scope.launch {""",
  """        loading = true; error = null; screen = "detail"; introOpen = false; descOrder = false
        job?.cancel()
        job = scope.launch {""",1),
 ("""            catch (e: Exception) { error = "详情加载失败：" + (e.message ?: "网络错误") }""",
  """            catch (e: CancellationException) { throw e }
            catch (e: Exception) { error = "详情加载失败：" + (e.message ?: "网络错误") }""",1),
 ("""        val url = if (append) (nextPage ?: return) else ch.second
        scope.launch {""",
  """        val url = if (append) (nextPage ?: return) else ch.second
        job?.cancel()
        job = scope.launch {""",1),
 ("""            } catch (e: Exception) { error = "正文加载失败：" + (e.message ?: "网络错误") }""",
  """            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { error = "正文加载失败：" + (e.message ?: "网络错误") }""",1),
 ("""                if (screen != "home") IconButton(onClick = { screen = "home" }) {""",
  """                if (screen != "home") IconButton(onClick = { job?.cancel(); loading = false; error = null; screen = "home" }) {""",1),
 ("""                    if (loading) CircularProgressIndicator(modifier = Modifier.align(Alignment.Center))
                    else if (error != null) Column(modifier = Modifier.align(Alignment.Center)
                        .padding(ReadingErrorSpacing64), horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(error ?: "", color = MaterialTheme.colorScheme.error)
                        Button(onClick = { screen = "detail" }) { Text("回目录") }
                    } else LazyColumn""",
  """                    if (loading) Column(modifier = Modifier.align(Alignment.Center),
                        horizontalAlignment = Alignment.CenterHorizontally) {
                        CircularProgressIndicator()
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Text("正在加载正文…", color = readerFg)
                        TextButton(onClick = { job?.cancel(); loading = false; error = null; screen = "detail" }) { Text("回目录") }
                    }
                    else if (error != null) Column(modifier = Modifier.align(Alignment.Center)
                        .padding(ReadingErrorSpacing64), horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(error ?: "", color = MaterialTheme.colorScheme.error)
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Row(horizontalArrangement = Arrangement.spacedBy(ReadingContentSpacing64)) {
                            Button(onClick = { openChapter(chapterIdx, content.isNotBlank()) }) { Text("重试") }
                            TextButton(onClick = { job?.cancel(); loading = false; error = null; screen = "detail" }) { Text("回目录") }
                        }
                    } else LazyColumn""",1),
 ("""                                IconButton(onClick = { screen = "detail" }) {""",
  """                                IconButton(onClick = { job?.cancel(); loading = false; error = null; screen = "detail" }) {""",1),
 ("""                            Button(onClick = { if (d.chapters.isNotEmpty()) openChapter(0, false) },
                                modifier = Modifier.fillMaxWidth()) { Text("开始阅读") }""",
  """                            Row(horizontalArrangement = Arrangement.spacedBy(ReadingContentSpacing64)) {
                                Button(onClick = { if (d.chapters.isNotEmpty()) openChapter(0, false) },
                                    modifier = Modifier.weight(1f)) { Text("开始阅读") }
                                OutlinedButton(onClick = { if (d.chapters.isNotEmpty()) openChapter(d.chapters.lastIndex, false) }) { Text("最新章") }
                            }""",1),
 ("""                    if (comic) Column(modifier = Modifier.fillMaxSize(),""",
  """                    if (!comic && !searching) LazyRow(
                        modifier = Modifier.fillMaxWidth()
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingCompactSpacing64),
                        horizontalArrangement = Arrangement.spacedBy(ReadingCompactSpacing64)) {
                        items(ReadingCats64) { (name, path) ->
                            Surface(shape = CircleShape,
                                color = if (catName == name) MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainerHigh,
                                modifier = Modifier.clickable { loadCategory(name, path) }) {
                                Text(name, modifier = Modifier.padding(
                                    horizontal = ReadingContentSpacing64, vertical = ReadingCompactSpacing64),
                                    color = if (catName == name) MaterialTheme.colorScheme.onPrimaryContainer
                                        else MaterialTheme.colorScheme.onSurfaceVariant)
                            }
                        }
                    }
                    if (comic) Column(modifier = Modifier.fillMaxSize(),""",1),
 ("""                            Text("热门推荐", style = MaterialTheme.typography.titleMedium,""",
  """                            Text(if (catName == "推荐") "热门推荐" else catName + "小说", style = MaterialTheme.typography.titleMedium,""",1),
 ("""                            Text("bqquge.org", color = MaterialTheme.colorScheme.onSurfaceVariant,""",
  """                            Text(books.size.toString() + "部 · bqquge.org", color = MaterialTheme.colorScheme.onSurfaceVariant,""",1),
 ("""                                    Text(book.author, maxLines = 1, overflow = TextOverflow.Ellipsis,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                }
                            }
                        }
                    }""",
  """                                    Text(book.author, maxLines = 1, overflow = TextOverflow.Ellipsis,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                }
                            }
                            item(span = { GridItemSpan(3) }) {
                                if (loadingMore) Text("加载中…",
                                    modifier = Modifier.padding(ReadingContentSpacing64),
                                    color = MaterialTheme.colorScheme.onSurfaceVariant)
                                else if (moreError != null) Button(onClick = { loadMore() },
                                    modifier = Modifier.fillMaxWidth()) { Text(moreError ?: "重试") }
                                else if (hasMore) Button(onClick = { loadMore() },
                                    modifier = Modifier.fillMaxWidth()) { Text("加载更多") }
                                else Text("没有更多了",
                                    modifier = Modifier.padding(ReadingContentSpacing64),
                                    color = MaterialTheme.colorScheme.onSurfaceVariant)
                            }
                        }
                    }""",1),
]
for old7,new7,cnt7 in pairs7:
    if cur.count(old7)!=cnt7: die7("锚点计数不符(%d!=%d): "%(cur.count(old7),cnt7)+old7[:70])
    cur=cur.replace(old7,new7)
for need7 in ("[64v7]","ReadingCats64","callTimeout","loadMore","chapters.addAll(dir)","GridItemSpan"):
    if need7 not in cur: die7("产物缺失 "+need7)
if "dir.reversed()" in cur: die7("旧倒序目录残留")
if len(re.findall(r"\d\.dp",cur))!=3: die7("dp字面量应只剩token定义3处,实际%d"%len(re.findall(r"\d\.dp",cur)))
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die7("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die7("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die7("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v7] OK")
PY64V7

# === 64 v8 修loadMore取消卡死加载中/整页重复误判没有更多 [64v8] ===
python3 << 'PY64V8'
import pathlib, re, sys
def die8(m): print("[64v8] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die8("缺失ReadingHomeActivity,先跑64v1-v7")
cur=act.read_text(encoding="utf-8")
if "[64v8]" in cur and "dupMorePages" in cur:
    print("[64v8] 已应用，跳过"); sys.exit(0)
if "[64v8]" in cur or "dupMorePages" in cur: die8("部分命中，拒绝写入")
if "[64v7]" not in cur: die8("前置64v7未应用")
pairs8=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8]",1),
 ("import kotlinx.coroutines.Job",
  "import kotlinx.coroutines.Job\nimport kotlinx.coroutines.ensureActive",1),
 ("    var loadingMore by remember { mutableStateOf(false) }",
  """    var loadingMore by remember { mutableStateOf(false) }
    var dupMorePages by remember { mutableStateOf(0) }""",1),
 ("        hasMore = true; loadingMore = false; moreError = null",
  "        hasMore = true; loadingMore = false; moreError = null; dupMorePages = 0",1),
 ("""    fun loadMore() {
        if (loading || loadingMore || searching || comic || !hasMore) return
        val path = if (catPath.isEmpty()) "/lianzai" else catPath
        val next = catPage + 1
        loadingMore = true; moreError = null
        job = scope.launch {
            try {
                val url = if (next <= 1) BASE64 + path else BASE64 + path + "/" + next
                val list = parseList64(fetch64(url)).filter { b -> books.none { it.url == b.url } }
                if (list.isEmpty()) hasMore = false
                else { books = books + list; catPage = next }
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { moreError = "加载更多失败，点重试" }
            loadingMore = false
        }
    }""",
  """    fun loadMore() {
        if (loading || loadingMore || searching || comic || !hasMore) return
        val path = if (catPath.isEmpty()) "/lianzai" else catPath
        val next = catPage + 1
        loadingMore = true; moreError = null
        val myJob = scope.launch {
            try {
                val url = if (next <= 1) BASE64 + path else BASE64 + path + "/" + next
                val raw = parseList64(fetch64(url))
                ensureActive()
                val list = raw.filter { b -> books.none { it.url == b.url } }
                if (raw.isEmpty()) hasMore = false
                else if (list.isEmpty()) {
                    catPage = next; dupMorePages += 1
                    if (dupMorePages >= 3) hasMore = false
                } else { books = books + list; catPage = next; dupMorePages = 0 }
            } catch (e: CancellationException) {
                if (job === coroutineContext[Job]) loadingMore = false
                throw e
            }
            catch (e: Exception) { moreError = "加载更多失败，点重试" }
            if (job === coroutineContext[Job]) loadingMore = false
        }
        job = myJob
    }""",1),
 ("        job?.cancel()\n        job = scope.launch {",
  "        job?.cancel(); loadingMore = false\n        job = scope.launch {",4),
 ("job?.cancel(); loading = false; error = null;",
  "job?.cancel(); loading = false; loadingMore = false; error = null;",4),
]
for old8,new8,cnt8 in pairs8:
    if cur.count(old8)!=cnt8: die8("锚点计数不符(%d!=%d): "%(cur.count(old8),cnt8)+old8[:70])
    cur=cur.replace(old8,new8)
for need8 in ("[64v8]","dupMorePages","ensureActive()","raw.isEmpty()","job === coroutineContext[Job]"):
    if need8 not in cur: die8("产物缺失 "+need8)
if "if (list.isEmpty()) hasMore = false" in cur: die8("整页重复误判旧逻辑残留")
if cur.count("loadingMore = false")<8: die8("取消复位点不足")
if len(re.findall(r"\d\.dp",cur))!=3: die8("dp字面量应只剩token定义3处,实际%d"%len(re.findall(r"\d\.dp",cur)))
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die8("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die8("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die8("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v8] OK")
PY64V8

# === 64 v9 分类pill显式高度常显+版本判别标记 [64v9] ===
python3 << 'PY64V9'
import pathlib, re, sys
def die9(m): print("[64v9] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die9("缺失ReadingHomeActivity,先跑64v1-v8")
cur=act.read_text(encoding="utf-8")
if "[64v9]" in cur and "ReadingCatsBar64" in cur:
    print("[64v9] 已应用，跳过"); sys.exit(0)
if "[64v9]" in cur or "ReadingCatsBar64" in cur: die9("部分命中，拒绝写入")
if "[64v8]" not in cur: die9("前置64v8未应用")
pairs9=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9]",1),
 ("""                    if (!comic && !searching) LazyRow(
                        modifier = Modifier.fillMaxWidth()
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingCompactSpacing64),""",
  """                    // [64v9] ReadingCatsBar64 分类行常显(搜索态也不藏)+显式高度,防LazyRow在Column里被压没
                    if (!comic) LazyRow(
                        modifier = Modifier.fillMaxWidth().height(ReadingTouchMin64)
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingCompactSpacing64),""",1),
 ("""                            Text(books.size.toString() + "部 · bqquge.org", color = MaterialTheme.colorScheme.onSurfaceVariant,""",
  """                            Text(books.size.toString() + "部 · bqquge.org · v9", color = MaterialTheme.colorScheme.onSurfaceVariant,""",1),
]
for old9,new9,cnt9 in pairs9:
    if cur.count(old9)!=cnt9: die9("锚点计数不符(%d!=%d): "%(cur.count(old9),cnt9)+old9[:70])
    cur=cur.replace(old9,new9)
for need9 in ("[64v9]","ReadingCatsBar64","height(ReadingTouchMin64)","bqquge.org · v9"):
    if need9 not in cur: die9("产物缺失 "+need9)
if "if (!comic && !searching) LazyRow" in cur: die9("旧pill隐藏条件残留")
if len(re.findall(r"\d\.dp",cur))!=3: die9("dp字面量应只剩token定义3处,实际%d"%len(re.findall(r"\d\.dp",cur)))
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die9("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die9("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die9("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v9] OK")
PY64V9

# === 64 v10 分类字全+下滑自动加载+开始阅读第一章 [64v10] ===
python3 << 'PY64V10'
import pathlib, re, sys
def die10(m): print("[64v10] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die10("缺失ReadingHomeActivity,先跑64v1-v9")
cur=act.read_text(encoding="utf-8")
if "[64v10]" in cur and "ReadingAutoLoad64" in cur:
    print("[64v10] 已应用，跳过"); sys.exit(0)
if "[64v10]" in cur or "ReadingAutoLoad64" in cur: die10("部分命中，拒绝写入")
if "[64v9]" not in cur: die10("前置64v9未应用")
pairs10=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10]",1),
 ("import androidx.compose.foundation.lazy.grid.LazyVerticalGrid",
  "import androidx.compose.foundation.lazy.grid.LazyVerticalGrid\nimport androidx.compose.foundation.lazy.grid.rememberLazyGridState",1),
 ("import androidx.compose.runtime.rememberCoroutineScope",
  "import androidx.compose.runtime.rememberCoroutineScope\nimport androidx.compose.runtime.snapshotFlow",1),
 ("""    val seen = HashSet<String>()
    val chapters = ArrayList<Pair<String, String>>()
    // [64v7] 目录源站本身正序,先放目录,最新章只补尾部去重,开始阅读才是第一章
    val dir = doc.select(".dir li a").map { it.text().trim() to abs64(it.attr("href")) }
        .filter { seen.add(it.second) }
    chapters.addAll(dir)
    doc.select(".newest h3 a").forEach { a ->
        val u = abs64(a.attr("href"))
        if (seen.add(u)) chapters.add(a.text().trim() to u)
    }""",
  """    val seen = HashSet<String>()
    val rawChapters = ArrayList<Pair<String, String>>()
    val dir = doc.select(".dir li a").map { it.text().trim() to abs64(it.attr("href")) }
        .filter { seen.add(it.second) }
    rawChapters.addAll(dir)
    doc.select(".newest h3 a").forEach { a ->
        val u = abs64(a.attr("href"))
        if (seen.add(u)) rawChapters.add(a.text().trim() to u)
    }
    // [64v10] ReadingChapterOrder64 按章号升序排目录,源站目录倒序或最新章混在前面时开始阅读也从第一章开始
    val chapterNum = Regex("第\\\\s*(\\\\d+)\\\\s*章")
    var lastNum = 0
    val chapters = rawChapters.map { ch ->
        val n = chapterNum.find(ch.first)?.groupValues?.get(1)?.toIntOrNull()
        if (n != null) lastNum = n
        (n ?: lastNum) to ch
    }.sortedBy { it.first }.map { it.second }""",1),
 ("    val tocState = rememberLazyListState()",
  "    val tocState = rememberLazyListState()\n    val homeGridState = rememberLazyGridState()",1),
 ("""    LaunchedEffect(Unit) { loadHome() }""",
  """    LaunchedEffect(Unit) { loadHome() }
    // [64v10] ReadingAutoLoad64 下滑接近底部自动加载下一页,不再点加载更多按钮
    LaunchedEffect(homeGridState, books.size, hasMore, loadingMore, searching, comic) {
        snapshotFlow { homeGridState.layoutInfo.visibleItemsInfo.lastOrNull()?.index ?: 0 }
            .collect { lastVisible ->
                if (!searching && !comic && hasMore && !loadingMore && books.isNotEmpty() &&
                    lastVisible >= books.size - 6) loadMore()
            }
    }""",1),
 ("""                    if (!comic) LazyRow(
                        modifier = Modifier.fillMaxWidth().height(ReadingTouchMin64)
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingCompactSpacing64),""",
  """                    if (!comic) LazyRow(
                        modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64 * 14)
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingCompactSpacing64),""",1),
 ("""                                Text(name, modifier = Modifier.padding(
                                    horizontal = ReadingContentSpacing64, vertical = ReadingCompactSpacing64),""",
  """                                Text(name, maxLines = 1, softWrap = false,
                                    style = MaterialTheme.typography.labelLarge,
                                    modifier = Modifier.padding(
                                    horizontal = ReadingContentSpacing64, vertical = ReadingCompactSpacing64),""",1),
 ("""                            Text(books.size.toString() + "部 · bqquge.org · v9", color = MaterialTheme.colorScheme.onSurfaceVariant,""",
  """                            Text(books.size.toString() + "部 · bqquge.org · v10", color = MaterialTheme.colorScheme.onSurfaceVariant,""",1),
 ("""                        LazyVerticalGrid(columns = GridCells.Fixed(3),
                            modifier = Modifier.fillMaxSize()
                                .padding(horizontal = ReadingPageSpacing64),""",
  """                        LazyVerticalGrid(columns = GridCells.Fixed(3), state = homeGridState,
                            modifier = Modifier.fillMaxSize()
                                .padding(horizontal = ReadingPageSpacing64),""",1),
 ("""                                else if (hasMore) Button(onClick = { loadMore() },
                                    modifier = Modifier.fillMaxWidth()) { Text("加载更多") }
                                else Text("没有更多了",""",
  """                                else if (!hasMore) Text("没有更多了",""",1),
]
for old10,new10,cnt10 in pairs10:
    if cur.count(old10)!=cnt10: die10("锚点计数不符(%d!=%d): "%(cur.count(old10),cnt10)+old10[:70])
    cur=cur.replace(old10,new10)
for need10 in ("[64v10]","ReadingAutoLoad64","ReadingChapterOrder64","homeGridState","snapshotFlow","softWrap = false","bqquge.org · v10","sortedBy { it.first }"):
    if need10 not in cur: die10("产物缺失 "+need10)
if 'Text("加载更多")' in cur: die10("加载更多按钮残留")
if len(re.findall(r"\d\.dp",cur))!=3: die10("dp字面量应只剩token定义3处,实际%d"%len(re.findall(r"\d\.dp",cur)))
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die10("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die10("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die10("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v10] OK")
PY64V10

# === 64 v11 正文死锁修复 [64v11] ===
python3 << 'PY64V11'
import pathlib, re, sys
def die11(m): print("[64v11] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die11("缺失ReadingHomeActivity,先跑64v1-v10")
cur=act.read_text(encoding="utf-8")
if "[64v13]" in cur:
    print("[64v11] 已被64v13覆盖，跳过"); sys.exit(0)
if "[64v11]" in cur and "ReadingContentDeadlock64" in cur:
    print("[64v11] 已应用，跳过"); sys.exit(0)
if "[64v11]" in cur or "ReadingContentDeadlock64" in cur: die11("部分命中，拒绝写入")
if "[64v10]" not in cur: die11("前置64v10未应用")
pairs11=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11]",1),
 ("""                if (content.isBlank()) error = "正文为空，源站可能改版"
                if (!append) readerState.scrollToItem(0)""",
  """                if (content.isBlank()) error = "正文为空，源站可能改版"
                // [64v11] ReadingContentDeadlock64 加载中正文列表未组合,此处scrollToItem会挂起死锁,loading永不复位;滚动复位改到正文显示后""",1),
 ("""    var barsOn by remember { mutableStateOf(false) }""",
  """    var barsOn by remember { mutableStateOf(false) }
    var readerReset64 by remember { mutableStateOf(false) }""",1),
 ("""        if (!append) { chapterIdx = idx; chapterTitle = ch.first; content = "" }""",
  """        if (!append) { chapterIdx = idx; chapterTitle = ch.first; content = ""; readerReset64 = true }""",1),
 ("""    LaunchedEffect(tocOn) {
        if (tocOn && chapterIdx > 0) tocState.scrollToItem(chapterIdx)
    }""",
  """    LaunchedEffect(tocOn) {
        if (tocOn && chapterIdx > 0) tocState.scrollToItem(chapterIdx)
    }
    // [64v11] 正文显示后回顶部,列表已组合才滚动;只新章置位,续接本章不跳顶
    LaunchedEffect(readerReset64, loading, screen) {
        if (readerReset64 && screen == "reader" && !loading && content.isNotEmpty()) {
            readerState.scrollToItem(0); readerReset64 = false
        }
    }""",1),
 ("""                            Text(books.size.toString() + "部 · bqquge.org · v10", color = MaterialTheme.colorScheme.onSurfaceVariant,""",
  """                            Text(books.size.toString() + "部 · bqquge.org · v11", color = MaterialTheme.colorScheme.onSurfaceVariant,""",1),
]
for old11,new11,cnt11 in pairs11:
    if cur.count(old11)!=cnt11: die11("锚点计数不符(%d!=%d): "%(cur.count(old11),cnt11)+old11[:70])
    cur=cur.replace(old11,new11)
for need11 in ("[64v11]","ReadingContentDeadlock64","bqquge.org · v11","readerReset64 = true","LaunchedEffect(readerReset64, loading, screen)"):
    if need11 not in cur: die11("产物缺失 "+need11)
if "if (!append) readerState.scrollToItem(0)" in cur: die11("死锁旧行残留")
if len(re.findall(r"\d\.dp",cur))!=3: die11("dp字面量应只剩token定义3处,实际%d"%len(re.findall(r"\d\.dp",cur)))
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die11("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die11("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die11("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v11] OK")
PY64V11

# === 64 v12 禁用右划返回 [64v12] ===
python3 << 'PY64V12'
import pathlib, re, sys
def die12(m): print("[64v12] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die12("缺失ReadingHomeActivity,先跑64v1-v11")
cur=act.read_text(encoding="utf-8")
if "[64v12]" in cur and "ReadingNoSwipeBack64" in cur:
    print("[64v12] 已应用，跳过"); sys.exit(0)
if "[64v12]" in cur or "ReadingNoSwipeBack64" in cur: die12("部分命中，拒绝写入")
if "[64v11]" not in cur: die12("前置64v11未应用")
pairs12=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12]",1),
 ("import android.content.Context\nimport android.os.Bundle",
  "import android.content.Context\nimport android.graphics.Rect\nimport android.os.Build\nimport android.os.Bundle",1),
 ("import androidx.activity.ComponentActivity\nimport androidx.activity.compose.setContent",
  "import androidx.activity.ComponentActivity\nimport androidx.activity.compose.BackHandler\nimport androidx.activity.compose.setContent",1),
 ("""        setContent {
            MaterialTheme {
                Surface(modifier = Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
                    ReadingRoot64()
                }
            }
        }
    }
}""",
  """        setContent {
            MaterialTheme {
                Surface(modifier = Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
                    ReadingRoot64()
                }
            }
        }
        disableLeftEdgeBackGesture64()
    }

    // [64v12] ReadingNoSwipeBack64 左边缘全高排除系统返回手势,右划不再直接退出小说页;系统限制每块排除区高至多200dp,故分段拼满全高,布局变化时重算
    private fun disableLeftEdgeBackGesture64() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return
        val decor = window.decorView
        fun applyExclusion() {
            val density = resources.displayMetrics.density
            val edgeWidth = (40 * density).toInt().coerceAtLeast(1)
            val chunkHeight = (200 * density).toInt().coerceAtLeast(1)
            val height = decor.height
            if (height <= 0) return
            val rects = ArrayList<Rect>()
            var top = 0
            while (top < height) {
                val bottom = minOf(top + chunkHeight, height)
                rects.add(Rect(0, top, edgeWidth, bottom))
                top = bottom
            }
            decor.systemGestureExclusionRects = rects
        }
        decor.post { applyExclusion() }
        decor.addOnLayoutChangeListener { _, _, _, _, _, _, _, _, _ -> applyExclusion() }
    }
}""",1),
 ("""    Scaffold(
        topBar = {""",
  """    // [64v12] 系统返回只退一层:目录/设置先关,阅读回详情,详情回首页,搜索回发现,首页才退出;配合左边缘手势排除,右划不再直接退出
    BackHandler(enabled = screen != "home" || searching || tocOn || setOn) {
        when {
            tocOn -> tocOn = false
            setOn -> setOn = false
            screen == "reader" -> {
                job?.cancel(); loading = false; loadingMore = false; error = null; screen = "detail"
            }
            searching -> { query = ""; loadHome() }
            else -> {
                job?.cancel(); loading = false; loadingMore = false; error = null; screen = "home"
            }
        }
    }

    Scaffold(
        topBar = {""",1),
 ("""                            Text(books.size.toString() + "部 · bqquge.org · v11", color = MaterialTheme.colorScheme.onSurfaceVariant,""",
  """                            Text(books.size.toString() + "部 · bqquge.org · v12", color = MaterialTheme.colorScheme.onSurfaceVariant,""",1),
]
for old12,new12,cnt12 in pairs12:
    if cur.count(old12)!=cnt12: die12("锚点计数不符(%d!=%d): "%(cur.count(old12),cnt12)+old12[:70])
    cur=cur.replace(old12,new12)
for need12 in ("[64v12]","ReadingNoSwipeBack64","systemGestureExclusionRects","BackHandler(enabled = screen","bqquge.org · v12","disableLeftEdgeBackGesture64()"):
    if need12 not in cur: die12("产物缺失 "+need12)
if len(re.findall(r"\d\.dp",cur))!=3: die12("dp字面量应只剩token定义3处,实际%d"%len(re.findall(r"\d\.dp",cur)))
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die12("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die12("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die12("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v12] OK")
PY64V12

# === 64 v13 R1连续阅读 [64v13] ===
python3 << 'PY64V13'
import pathlib, re, sys
def die13(m): print("[64v13] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die13("缺失ReadingHomeActivity,先跑64v1-v12")
cur=act.read_text(encoding="utf-8")
if "[64v13]" in cur and "ReadingContinuous64" in cur:
    print("[64v13] 已应用，跳过"); sys.exit(0)
if "[64v13]" in cur or "ReadingContinuous64" in cur: die13("部分命中，拒绝写入")
if "[64v12]" not in cur: die13("前置64v12未应用")
pairs13=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13]",1),
 ("""    var nextPage by remember { mutableStateOf<String?>(null) }""",
  """    var nextPage by remember { mutableStateOf<String?>(null) }
    var currentBookUrl by remember { mutableStateOf("") }
    var savedChapterIdx64 by remember { mutableStateOf(-1) }
    var savedPos64 by remember { mutableStateOf(0) }
    var readerTailError by remember { mutableStateOf<String?>(null) }
    var chapterCache64 by remember { mutableStateOf<Map<Int, String>>(emptyMap()) }
    var appendBaseParas64 by remember { mutableStateOf(0) }""",1),
 ("""    var readerReset64 by remember { mutableStateOf(false) }""",
  """    var readerScrollTarget64 by remember { mutableStateOf(-1) }""",1),
 ("""    fun openBook(book: Book64) {
        loading = true; error = null; screen = "detail"; introOpen = false; descOrder = false""",
  """    fun openBook(book: Book64) {
        currentBookUrl = book.url; chapterCache64 = emptyMap(); content = ""; nextPage = null
        savedChapterIdx64 = prefs.getInt("chapter:" + book.url, -1)
        savedPos64 = prefs.getInt("pos:" + book.url, 0)
        loading = true; error = null; screen = "detail"; introOpen = false; descOrder = false""",1),
 ("""    fun openChapter(idx: Int, append: Boolean) {
        val d = detail ?: return
        val ch = d.chapters.getOrNull(idx) ?: return
        loading = true; error = null; screen = "reader"; tocOn = false; setOn = false; barsOn = !append // [64v6] 进章先显工具栏再自动淡出,续接本章不打扰
        if (!append) { chapterIdx = idx; chapterTitle = ch.first; content = ""; readerReset64 = true }
        val url = if (append) (nextPage ?: return) else ch.second
        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                val (text, next) = parseContent64(fetch64(url))
                content = if (append) content + "\\n\\n" + text else text
                nextPage = next
                if (content.isBlank()) error = "正文为空，源站可能改版"
                // [64v11] ReadingContentDeadlock64 加载中正文列表未组合,此处scrollToItem会挂起死锁,loading永不复位;滚动复位改到正文显示后
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { error = "正文加载失败：" + (e.message ?: "网络错误") }
            loading = false
        }
    }""",
  """    // [64v13] ReadingContinuous64 自动合并本章全部分页,章末下滑自动续下一章,预载下一章,进度持久化续读
    fun openChapter(idx: Int, append: Boolean) {
        val d = detail ?: return
        val ch = d.chapters.getOrNull(idx) ?: return
        loading = true; error = null; readerTailError = null; screen = "reader"
        tocOn = false; setOn = false; barsOn = !append
        if (!append) {
            chapterIdx = idx; chapterTitle = ch.first; content = ""; appendBaseParas64 = 0
            readerScrollTarget64 = if (idx == savedChapterIdx64) savedPos64 else 0
        } else {
            appendBaseParas64 = content.split("\\n\\n").filter { it.isNotBlank() }.size
            chapterIdx = idx; chapterTitle = ch.first
        }
        if (currentBookUrl.isNotEmpty()) {
            savedChapterIdx64 = idx
            prefs.edit().putInt("chapter:" + currentBookUrl, idx).apply()
        }
        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                val cached = chapterCache64[idx]
                if (cached != null) {
                    content = if (append) content + "\\n\\n◆ " + ch.first + "\\n\\n" + cached else cached
                    nextPage = null
                } else {
                    var url: String? = ch.second
                    val visited = HashSet<String>()
                    var first = true
                    var full = ""
                    while (url != null && visited.add(url)) {
                        val (text, next) = parseContent64(fetch64(url))
                        ensureActive()
                        if (text.isNotBlank()) {
                            full = if (full.isEmpty()) text else full + "\\n\\n" + text
                            content = when {
                                append && first -> content + "\\n\\n◆ " + ch.first + "\\n\\n" + text
                                first -> text
                                else -> content + "\\n\\n" + text
                            }
                        }
                        first = false; nextPage = next; url = next
                        if (visited.size >= 30) break
                    }
                    if (full.isBlank()) error = "正文为空，源站可能改版"
                    else chapterCache64 = (chapterCache64 + (idx to full)).entries.takeLast(8)
                        .associate { it.key to it.value }
                }
                loading = false
                val nIdx = idx + 1
                val nCh = d.chapters.getOrNull(nIdx)
                if (nCh != null && chapterCache64[nIdx] == null) {
                    try {
                        var u: String? = nCh.second
                        val seen = HashSet<String>()
                        var pre = ""
                        while (u != null && seen.add(u)) {
                            val (t, nx) = parseContent64(fetch64(u))
                            ensureActive()
                            if (t.isNotBlank()) pre = if (pre.isEmpty()) t else pre + "\\n\\n" + t
                            u = nx
                            if (seen.size >= 30) break
                        }
                        if (pre.isNotBlank()) chapterCache64 = (chapterCache64 + (nIdx to pre))
                            .entries.takeLast(8).associate { it.key to it.value }
                    } catch (e: CancellationException) { throw e }
                    catch (e: Exception) { }
                }
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) {
                if (content.isBlank()) error = "正文加载失败：" + (e.message ?: "网络错误")
                else readerTailError = "本章后续加载失败：" + (e.message ?: "网络错误")
                loading = false
            }
        }
    }
    fun retryReaderTail64() {
        val start = nextPage ?: return
        loading = true; readerTailError = null
        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                var url: String? = start
                val visited = HashSet(readerVisited64)
                if (start in visited) {
                    nextPage = null
                    readerTailError = "分页链异常，下一页指向已加载页面"
                    loading = false
                    return@launch
                }
                while (url != null && visited.add(url)) {
                    val (text, next) = parseContent64(fetch64(url))
                    ensureActive()
                    if (text.isNotBlank()) content = content + "\\n\\n" + text
                    nextPage = next; url = next
                    if (visited.size >= 30) break
                }
                loading = false
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) {
                readerTailError = "本章后续加载失败：" + (e.message ?: "网络错误")
                loading = false
            }
        }
    }""",1),
 ("""    // [64v11] 正文显示后回顶部,列表已组合才滚动;只新章置位,续接本章不跳顶
    LaunchedEffect(readerReset64, loading, screen) {
        if (readerReset64 && screen == "reader" && !loading && content.isNotEmpty()) {
            readerState.scrollToItem(0); readerReset64 = false
        }
    }""",
  """    // [64v13] 整章合并完才滚动到续读位置,content长度入key防漏触发
    LaunchedEffect(readerScrollTarget64, loading, screen, content.length) {
        if (readerScrollTarget64 >= 0 && screen == "reader" && !loading && content.isNotEmpty()) {
            readerState.scrollToItem(readerScrollTarget64); readerScrollTarget64 = -1
        }
    }""",1),
 ("""    val paras = remember(content) { content.split("\\n\\n").filter { it.isNotBlank() } }
    val progress = if (paras.isEmpty()) 0
        else ((readerState.firstVisibleItemIndex + 1) * 100 / (paras.size + 2)).coerceIn(0, 100)""",
  """    val paras = remember(content) { content.split("\\n\\n").filter { it.isNotBlank() } }
    val relPos64 = (readerState.firstVisibleItemIndex - appendBaseParas64).coerceAtLeast(0)
    val chapterParas64 = (paras.size - appendBaseParas64).coerceAtLeast(1)
    val progress = if (paras.isEmpty()) 0
        else ((relPos64 + 1) * 100 / (chapterParas64 + 2)).coerceIn(0, 100)
    val bookProgress64 = if (detail == null || detail!!.chapters.isEmpty() || chapterIdx < 0) 0
        else ((chapterIdx * 100 + progress) / detail!!.chapters.size).coerceIn(0, 100)
    // [64v13] 下滑接近章末自动续下一章,不点按钮
    LaunchedEffect(readerState, paras.size, loading, screen, chapterIdx, readerTailError) {
        snapshotFlow { readerState.layoutInfo.visibleItemsInfo.lastOrNull()?.index ?: 0 }
            .collect { lastVisible ->
                val d = detail
                if (screen == "reader" && !loading && readerTailError == null && d != null &&
                    paras.isNotEmpty() && lastVisible >= paras.size - 2 &&
                    chapterIdx >= 0 && chapterIdx < d.chapters.lastIndex) {
                    openChapter(chapterIdx + 1, true)
                }
            }
    }
    // [64v13] 阅读位置持久化,退出重进续读
    LaunchedEffect(readerState, screen, chapterIdx, currentBookUrl) {
        snapshotFlow { readerState.firstVisibleItemIndex }.collect { pos ->
            if (screen == "reader" && currentBookUrl.isNotEmpty() && chapterIdx >= 0) {
                val rel = (pos - appendBaseParas64).coerceAtLeast(0)
                savedChapterIdx64 = chapterIdx; savedPos64 = rel
                prefs.edit().putInt("chapter:" + currentBookUrl, chapterIdx)
                    .putInt("pos:" + currentBookUrl, rel).apply()
            }
        }
    }""",1),
 ("""                    if (loading) Column(modifier = Modifier.align(Alignment.Center),""",
  """                    if (loading && content.isBlank()) Column(modifier = Modifier.align(Alignment.Center),""",1),
 ("""                    else if (error != null) Column(modifier = Modifier.align(Alignment.Center)""",
  """                    else if (error != null && content.isBlank()) Column(modifier = Modifier.align(Alignment.Center)""",1),
 ("""                            Button(onClick = { openChapter(chapterIdx, content.isNotBlank()) }) { Text("重试") }""",
  """                            Button(onClick = { openChapter(chapterIdx, false) }) { Text("重试") }""",1),
 ("""                        items(paras) { p ->
                            Text("　　" + p, color = readerFg, fontSize = fontSp.sp,
                                lineHeight = (fontSp * lineHeight).sp,
                                modifier = Modifier.padding(bottom = ReadingContentSpacing64))
                        }""",
  """                        items(paras) { p ->
                            if (p.startsWith("◆ ")) Text(p.removePrefix("◆ "), color = readerFg,
                                fontWeight = FontWeight.Bold, fontSize = 22.sp,
                                modifier = Modifier.padding(vertical = ReadingErrorSpacing64))
                            else Text("　　" + p, color = readerFg, fontSize = fontSp.sp,
                                lineHeight = (fontSp * lineHeight).sp,
                                modifier = Modifier.padding(bottom = ReadingContentSpacing64))
                        }""",1),
 ("""                            Spacer(modifier = Modifier.height(ReadingPageSpacing64))
                            if (nextPage != null) Button(onClick = { openChapter(chapterIdx, true) },
                                modifier = Modifier.fillMaxWidth()) { Text("继续本章") }
                            else if (detail != null && chapterIdx < (detail?.chapters?.size ?: 0) - 1)
                                Button(onClick = { openChapter(chapterIdx + 1, false) },
                                    modifier = Modifier.fillMaxWidth()) {
                                    Text("下一章：" + (detail?.chapters?.getOrNull(chapterIdx + 1)?.first ?: ""))
                                }
                            else Text("已是最新章", color = readerFg,
                                modifier = Modifier.padding(ReadingPageSpacing64))""",
  """                            Spacer(modifier = Modifier.height(ReadingPageSpacing64))
                            when {
                                readerTailError != null -> Column(
                                    horizontalAlignment = Alignment.CenterHorizontally) {
                                    Text(readerTailError ?: "", color = MaterialTheme.colorScheme.error)
                                    Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                                    Button(onClick = { retryReaderTail64() }) { Text("重试加载后续") }
                                }
                                loading -> Row(verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(ReadingContentSpacing64)) {
                                    CircularProgressIndicator()
                                    Text("正在加载…", color = readerFg)
                                }
                                detail != null && chapterIdx >= (detail?.chapters?.size ?: 1) - 1 ->
                                    Text("已是最新章", color = readerFg,
                                        modifier = Modifier.padding(ReadingPageSpacing64))
                                else -> Text("继续下滑读下一章", color = readerFg,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                            }""",1),
 ("""                                Text("本章 " + progress + "%", modifier = Modifier.weight(1f),""",
  """                                Text("第" + (chapterIdx + 1) + "/" + (detail?.chapters?.size ?: 0) +
                                    "章 · 本章 " + progress + "% · 全书 " + bookProgress64 + "%",
                                    modifier = Modifier.weight(1f), maxLines = 1,
                                    overflow = TextOverflow.Ellipsis,""",1),
 ("""                                Button(onClick = { if (d.chapters.isNotEmpty()) openChapter(0, false) },
                                    modifier = Modifier.weight(1f)) { Text("开始阅读") }""",
  """                                Button(onClick = {
                                    if (d.chapters.isNotEmpty()) openChapter(
                                        if (savedChapterIdx64 in d.chapters.indices) savedChapterIdx64 else 0, false)
                                }, modifier = Modifier.weight(1f)) {
                                    Text(if (savedChapterIdx64 in d.chapters.indices)
                                        "继续阅读 第" + (savedChapterIdx64 + 1) + "章" else "开始阅读")
                                }""",1),
 ("""                            Text(books.size.toString() + "部 · bqquge.org · v12", color = MaterialTheme.colorScheme.onSurfaceVariant,""",
  """                            Text(books.size.toString() + "部 · bqquge.org · v13", color = MaterialTheme.colorScheme.onSurfaceVariant,""",1),
]
for old13,new13,cnt13 in pairs13:
    if cur.count(old13)!=cnt13: die13("锚点计数不符(%d!=%d): "%(cur.count(old13),cnt13)+old13[:70])
    cur=cur.replace(old13,new13)
for need13 in ("[64v13]","ReadingContinuous64","retryReaderTail64","chapterCache64","bookProgress64","bqquge.org · v13","继续下滑读下一章","继续阅读 第"):
    if need13 not in cur: die13("产物缺失 "+need13)
if "继续本章" in cur: die13("继续本章按钮残留")
if "readerReset64" in cur: die13("readerReset64残留")
if len(re.findall(r"\d\.dp",cur))!=3: die13("dp字面量应只剩token定义3处,实际%d"%len(re.findall(r"\d\.dp",cur)))
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die13("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die13("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die13("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v13] OK")
PY64V13

# === 64 v14 小说页状态栏看不清 [64v14] ===
python3 << 'PY64V14'
import pathlib, re, sys
def die14(m): print("[64v14] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die14("缺失ReadingHomeActivity,先跑64v1-v13")
cur=act.read_text(encoding="utf-8")
if "[64v14]" in cur and "ReadingStatusBar64" in cur:
    print("[64v14] 已应用，跳过"); sys.exit(0)
if "[64v14]" in cur or "ReadingStatusBar64" in cur: die14("部分命中，拒绝写入")
if "[64v13]" not in cur: die14("前置64v13未应用")
pairs14=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13][64v14]",1),
 ("import android.content.Context\nimport android.graphics.Rect",
  "import android.app.Activity\nimport android.content.Context\nimport android.graphics.Rect",1),
 ("import androidx.compose.foundation.layout.height\nimport androidx.compose.foundation.layout.padding",
  "import androidx.compose.foundation.layout.height\nimport androidx.compose.foundation.layout.navigationBarsPadding\nimport androidx.compose.foundation.layout.padding",1),
 ("import androidx.compose.foundation.layout.size\nimport androidx.compose.foundation.layout.width",
  "import androidx.compose.foundation.layout.size\nimport androidx.compose.foundation.layout.statusBarsPadding\nimport androidx.compose.foundation.layout.width",1),
 ("import androidx.compose.runtime.LaunchedEffect\nimport androidx.compose.runtime.getValue",
  "import androidx.compose.runtime.LaunchedEffect\nimport androidx.compose.runtime.SideEffect\nimport androidx.compose.runtime.getValue",1),
 ("import androidx.compose.ui.graphics.Color\nimport androidx.compose.ui.graphics.SolidColor",
  "import androidx.compose.ui.graphics.Color\nimport androidx.compose.ui.graphics.SolidColor\nimport androidx.compose.ui.graphics.luminance",1),
 ("import androidx.compose.ui.platform.LocalContext\nimport androidx.compose.ui.text.TextStyle",
  "import androidx.compose.ui.platform.LocalContext\nimport androidx.compose.ui.platform.LocalView\nimport androidx.compose.ui.text.TextStyle",1),
 ("import androidx.compose.ui.unit.sp\nimport coil3.compose.AsyncImage",
  "import androidx.compose.ui.unit.sp\nimport androidx.core.view.WindowCompat\nimport coil3.compose.AsyncImage\nimport com.github.avbox.osc.ui.theme.AVBoxTheme\nimport com.github.avbox.osc.ui.theme.enableTransparentEdgeToEdge",1),
 ("""        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {""",
  """        super.onCreate(savedInstanceState)
        enableTransparentEdgeToEdge() // [64v14] ReadingStatusBar64 与主体页同口径:透明状态栏,内容底色延伸到栏后
        setContent {
            AVBoxTheme {""",1),
 ("""    val readerFg = bg.fg ?: MaterialTheme.colorScheme.onBackground
""",
  """    val readerFg = bg.fg ?: MaterialTheme.colorScheme.onBackground
    // [64v14] ReadingStatusBar64 状态栏/导航栏图标跟实际底色走:阅读工具栏显形跟surfaceContainer,阅读跟背景预设,其余跟主题背景;浅底深图标,深底浅图标
    val statusBg64 = when {
        screen == "reader" && barsOn -> MaterialTheme.colorScheme.surfaceContainer
        screen == "reader" -> readerBg
        else -> MaterialTheme.colorScheme.background
    }
    val barsView64 = LocalView.current
    SideEffect {
        val activity = barsView64.context as? Activity
        if (activity != null) {
            WindowCompat.getInsetsController(activity.window, barsView64).apply {
                isAppearanceLightStatusBars = statusBg64.luminance() > 0.5f
                isAppearanceLightNavigationBars = statusBg64.luminance() > 0.5f
            }
        }
    }
""",1),
 ("""                    } else LazyColumn(state = readerState, modifier = Modifier.fillMaxSize()
                        .clickable { barsOn = !barsOn }""",
  """                    } else LazyColumn(state = readerState, modifier = Modifier.fillMaxSize()
                        .statusBarsPadding().navigationBarsPadding()
                        .clickable { barsOn = !barsOn }""",1),
 ("""                        Surface(color = MaterialTheme.colorScheme.surfaceContainer, modifier = Modifier.fillMaxWidth()) {
                            Row(verticalAlignment = Alignment.CenterVertically,
                                modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {
                                IconButton(onClick = { job?.cancel(); loading = false; loadingMore = false; error = null; screen = "detail" }) {""",
  """                        Surface(color = MaterialTheme.colorScheme.surfaceContainer, modifier = Modifier.fillMaxWidth()) {
                            Row(verticalAlignment = Alignment.CenterVertically,
                                modifier = Modifier.statusBarsPadding().padding(horizontal = ReadingCompactSpacing64)) {
                                IconButton(onClick = { job?.cancel(); loading = false; loadingMore = false; error = null; screen = "detail" }) {""",1),
 ("""                        Surface(color = MaterialTheme.colorScheme.surfaceContainer, modifier = Modifier.fillMaxWidth()) {
                            Row(verticalAlignment = Alignment.CenterVertically,
                                modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {
                                IconButton(onClick = { tocOn = true }) {""",
  """                        Surface(color = MaterialTheme.colorScheme.surfaceContainer, modifier = Modifier.fillMaxWidth()) {
                            Row(verticalAlignment = Alignment.CenterVertically,
                                modifier = Modifier.navigationBarsPadding().padding(horizontal = ReadingCompactSpacing64)) {
                                IconButton(onClick = { tocOn = true }) {""",1),
 ("""                            Column {
                                Text("目录", style = MaterialTheme.typography.titleMedium,""",
  """                            Column(modifier = Modifier.statusBarsPadding().navigationBarsPadding()) {
                                Text("目录", style = MaterialTheme.typography.titleMedium,""",1),
 ("""                            Text(books.size.toString() + "部 · bqquge.org · v13", color = MaterialTheme.colorScheme.onSurfaceVariant,""",
  """                            Text(books.size.toString() + "部 · bqquge.org · v14", color = MaterialTheme.colorScheme.onSurfaceVariant,""",1),
]
for old14,new14,cnt14 in pairs14:
    if cur.count(old14)!=cnt14: die14("锚点计数不符(%d!=%d): "%(cur.count(old14),cnt14)+old14[:70])
    cur=cur.replace(old14,new14)
for need14 in ("[64v14]","ReadingStatusBar64","AVBoxTheme {","enableTransparentEdgeToEdge()","isAppearanceLightStatusBars = statusBg64.luminance()","statusBarsPadding()","navigationBarsPadding()","bqquge.org · v14"):
    if need14 not in cur: die14("产物缺失 "+need14)
if "            MaterialTheme {" in cur: die14("裸MaterialTheme残留,状态栏图标无人管理")
if len(re.findall(r"\d\.dp",cur))!=3: die14("dp字面量应只剩token定义3处,实际%d"%len(re.findall(r"\d\.dp",cur)))
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die14("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die14("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die14("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v14] OK")
PY64V14

# === 64 v15 修takeLast编译红 [64v15] ===
python3 << 'PY64V15'
import pathlib, re, sys
def die15(m): print("[64v15] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die15("缺失ReadingHomeActivity,先跑64v1-v14")
cur=act.read_text(encoding="utf-8")
if "[64v15]" in cur and "ReadingCacheTrim64" in cur:
    print("[64v15] 已应用，跳过"); sys.exit(0)
if "[64v15]" in cur or "ReadingCacheTrim64" in cur: die15("部分命中，拒绝写入")
if "[64v14]" not in cur: die15("前置64v14未应用")
pairs15=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13][64v14]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13][64v14][64v15]",1),
 ("""                    else chapterCache64 = (chapterCache64 + (idx to full)).entries.takeLast(8)""",
  """                    else chapterCache64 = (chapterCache64 + (idx to full)).entries.toList().takeLast(8) // [64v15] ReadingCacheTrim64 Map.entries是Set无takeLast,先toList再取末8章""",1),
 ("""                            .entries.takeLast(8).associate { it.key to it.value }""",
  """                            .entries.toList().takeLast(8).associate { it.key to it.value }""",1),
 ("""                            Text(books.size.toString() + "部 · bqquge.org · v14", color = MaterialTheme.colorScheme.onSurfaceVariant,""",
  """                            Text(books.size.toString() + "部 · bqquge.org · v15", color = MaterialTheme.colorScheme.onSurfaceVariant,""",1),
]
for old15,new15,cnt15 in pairs15:
    if cur.count(old15)!=cnt15: die15("锚点计数不符(%d!=%d): "%(cur.count(old15),cnt15)+old15[:70])
    cur=cur.replace(old15,new15)
for need15 in ("[64v15]","ReadingCacheTrim64","bqquge.org · v15"):
    if need15 not in cur: die15("产物缺失 "+need15)
if cur.count(".entries.toList().takeLast(8)")!=2: die15("toList().takeLast(8)应2处,实际%d"%cur.count(".entries.toList().takeLast(8)"))
if ".entries.takeLast" in cur: die15("entries.takeLast残留,Set无此方法必编译红")
if len(re.findall(r"\d\.dp",cur))!=3: die15("dp字面量应只剩token定义3处,实际%d"%len(re.findall(r"\d\.dp",cur)))
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die15("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die15("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die15("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v15] OK")
PY64V15

# === 64 v16 修整屏闪灰+纸色顶栏黑带 [64v16] ===
python3 << 'PY64V16'
import pathlib, re, sys
def die16(m): print("[64v16] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die16("缺失ReadingHomeActivity,先跑64v1-v15")
cur=act.read_text(encoding="utf-8")
if "[64v16]" in cur and "ReadingNoRipple64" in cur:
    print("[64v16] 已应用，跳过"); sys.exit(0)
if "[64v16]" in cur or "ReadingNoRipple64" in cur: die16("部分命中，拒绝写入")
if "[64v15]" not in cur: die16("前置64v15未应用")
pairs16=[
 ("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13][64v14][64v15]",
  "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13][64v14][64v15][64v16]",1),
 ("""import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement""",
  """import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement""",1),
 ("import androidx.compose.foundation.layout.navigationBarsPadding\n","",1),
 ("import androidx.compose.foundation.layout.statusBarsPadding\n","",1),
 ("""    val scope = rememberCoroutineScope()
""",
  """    val scope = rememberCoroutineScope()
    val readerTapSource64 = remember { MutableInteractionSource() } // [64v16] ReadingNoRipple64 正文点按关水波纹,整屏不再闪灰
""",1),
 ("""    // [64v14] ReadingStatusBar64 状态栏/导航栏图标跟实际底色走:阅读工具栏显形跟surfaceContainer,阅读跟背景预设,其余跟主题背景;浅底深图标,深底浅图标
    val statusBg64 = when {
        screen == "reader" && barsOn -> MaterialTheme.colorScheme.surfaceContainer
        screen == "reader" -> readerBg
        else -> MaterialTheme.colorScheme.background
    }
""",
  """    // [64v14][64v16] ReadingStatusBar64 阅读页图标恒按阅读底色算,不随工具栏显隐切换,其余跟主题背景
    val statusBg64 = if (screen == "reader") readerBg else MaterialTheme.colorScheme.background
""",1),
 ("""    Scaffold(
        topBar = {""",
  """    Scaffold(
        containerColor = if (screen == "reader") readerBg else MaterialTheme.colorScheme.background, // [64v16] 状态栏带与正文同色
        topBar = {""",1),
 ("""                    } else LazyColumn(state = readerState, modifier = Modifier.fillMaxSize()
                        .statusBarsPadding().navigationBarsPadding()
                        .clickable { barsOn = !barsOn }
""",
  """                    } else LazyColumn(state = readerState, modifier = Modifier.fillMaxSize()
                        .clickable(interactionSource = readerTapSource64, indication = null) { barsOn = !barsOn }
""",1),
 ("""                                modifier = Modifier.statusBarsPadding().padding(horizontal = ReadingCompactSpacing64)) {""",
  """                                modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {""",1),
 ("""                                modifier = Modifier.navigationBarsPadding().padding(horizontal = ReadingCompactSpacing64)) {""",
  """                                modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {""",1),
 ("""                            Column(modifier = Modifier.statusBarsPadding().navigationBarsPadding()) {""",
  """                            Column {""",1),
 ("""                            Text(books.size.toString() + "部 · bqquge.org · v15", color = MaterialTheme.colorScheme.onSurfaceVariant,""",
  """                            Text(books.size.toString() + "部 · bqquge.org · v16", color = MaterialTheme.colorScheme.onSurfaceVariant,""",1),
]
for old16,new16,cnt16 in pairs16:
    if cur.count(old16)!=cnt16: die16("锚点计数不符(%d!=%d): "%(cur.count(old16),cnt16)+old16[:70])
    cur=cur.replace(old16,new16)
for need16 in ("[64v16]","ReadingNoRipple64","ReadingStatusBar64","indication = null","containerColor = if (screen","bqquge.org · v16"):
    if need16 not in cur: die16("产物缺失 "+need16)
if "statusBarsPadding" in cur or "navigationBarsPadding" in cur: die16("双重内边距残留,Scaffold的pad已含系统栏内边距")
if ".clickable { barsOn" in cur: die16("正文整屏水波纹残留")
if "screen == \"reader\" && barsOn" in cur: die16("图标随工具栏切换残留")
if len(re.findall(r"\d\.dp",cur))!=3: die16("dp字面量应只剩token定义3处,实际%d"%len(re.findall(r"\d\.dp",cur)))
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die16("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die16("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die16("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v16] OK")
PY64V16

# === 64 v17 审计小修合并批 [64v17] ===
python3 << 'PY64V17'
import pathlib, re, sys
def die17(m): print("[64v17] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
man=pathlib.Path("avbox/app/src/main/AndroidManifest.xml")
if not act.exists(): die17("缺失ReadingHomeActivity,先跑64v1-v16")
if not man.exists(): die17("缺失AndroidManifest.xml")
cur=act.read_text(encoding="utf-8")
manifest=man.read_text(encoding="utf-8")
act_done="[64v17]" in cur and "ReadingAuditFix64" in cur
man_done='android:name=".ui.reading.ReadingHomeActivity" android:exported="false" android:configChanges=' in manifest
if act_done and man_done:
    print("[64v17] 已应用，跳过"); sys.exit(0)
if "[64v16]" not in cur: die17("前置64v16未应用")
if "[64v17]" in cur and not act_done: die17("部分命中，拒绝写入")
# P1-5 旋转不丢界面:照主体全量口径 orientation|screenSize|keyboardHidden|screenLayout|smallestScreenSize
old_act='<activity android:name=".ui.reading.ReadingHomeActivity" android:exported="false" />'
new_act='<activity android:name=".ui.reading.ReadingHomeActivity" android:exported="false" android:configChanges="orientation|screenSize|keyboardHidden|screenLayout|smallestScreenSize" />'
if not man_done:
    if manifest.count(old_act)!=1: die17("manifest阅读Activity锚点不符")
    manifest=manifest.replace(old_act,new_act,1)
if act_done:
    man.write_text(manifest,encoding="utf-8",newline="\n")
    print("[64v17] 补manifest configChanges OK"); sys.exit(0)

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die17("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:80])
    cur=cur.replace(old,new)

def rep_span(start,end,new):
    global cur
    i=cur.find(start); j=cur.find(end,i+len(start)) if i>=0 else -1
    if i<0 or j<0 or cur.count(start)!=1: die17("区间锚点不符: "+start[:80])
    cur=cur[:i]+new+cur[j:]

rep("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13][64v14][64v15][64v16]",
    "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13][64v14][64v15][64v16][64v17]")
rep("import androidx.compose.foundation.clickable\n",
    "import androidx.compose.foundation.clickable\nimport androidx.compose.foundation.horizontalScroll\n")
rep("import androidx.compose.foundation.layout.width\n",
    "import androidx.compose.foundation.layout.width\nimport androidx.compose.foundation.rememberScrollState\n")
rep("import kotlinx.coroutines.CancellationException\n",
    "import kotlinx.coroutines.CancellationException\nimport kotlinx.coroutines.currentCoroutineContext\n")

# ---- 顶层辅助:中文数字/缓存最近使用/地址补全/拦截识别 ----
rep_span("private fun abs64", "private fun parseList64", r'''private fun abs64(href: String): String {
    val h = href.trim()
    return when {
        h.isEmpty() -> ""
        h.startsWith("http:") || h.startsWith("https:") || h.startsWith("data:") -> h
        h.startsWith("/" + "/") -> "https:" + h // [64v17] 协议相对地址补全
        h.startsWith("/") -> BASE64 + h
        else -> BASE64 + "/" + h.trimStart('/')
    }
}

// [64v17] ReadingAuditFix64 中文数字章号解析:十/百/千/万组合,解析不了返回null保持原序
private fun cnNum64(s: String): Int? {
    val t = s.trim()
    if (t.isEmpty()) return null
    t.toIntOrNull()?.let { return it }
    val digits = mapOf('零' to 0, '〇' to 0, '一' to 1, '二' to 2, '两' to 2, '三' to 3,
        '四' to 4, '五' to 5, '六' to 6, '七' to 7, '八' to 8, '九' to 9)
    val units = mapOf('十' to 10, '百' to 100, '千' to 1000)
    var total = 0
    var section = 0
    var num = 0
    var seen = false
    for (ch in t) {
        when {
            digits.containsKey(ch) -> { num = digits[ch] ?: 0; seen = true }
            units.containsKey(ch) -> {
                section += (if (num == 0) 1 else num) * (units[ch] ?: 1)
                num = 0; seen = true
            }
            ch == '万' -> { section += num; total += section * 10000; section = 0; num = 0; seen = true }
            else -> return null
        }
    }
    return if (seen) total + section + num else null
}

// [64v15][64v17] ReadingCacheTrim64 显式最近使用:写入/命中都移到末尾,上限8,预载不挤掉当前章
private fun cachePut64(cache: Map<Int, String>, idx: Int, text: String, protect: Int): Map<Int, String> {
    val m = LinkedHashMap(cache)
    m.remove(idx); m[idx] = text
    while (m.size > 8) {
        val victim = m.keys.firstOrNull { it != protect && it != idx } ?: break
        m.remove(victim)
    }
    return m
}
private fun cacheTouch64(cache: Map<Int, String>, idx: Int): Map<Int, String> {
    val v = cache[idx] ?: return cache
    val m = LinkedHashMap(cache)
    m.remove(idx); m[idx] = v
    return m
}

''')
# fetch拦截页识别明说
rep(r'''        if (!resp.isSuccessful) error("HTTP " + resp.code)
        resp.body?.string() ?: error("空响应")''',
    r'''        if (!resp.isSuccessful) error("HTTP " + resp.code)
        val body = resp.body?.string() ?: error("空响应")
        // [64v17] 验证码/拦截页识别后明说,不假装没抓到
        if (body.contains("请输入验证码") || body.contains("人机验证") ||
            body.contains("安全验证") || body.contains("访问过于频繁") ||
            body.contains("cf-chl") || body.contains("Just a moment")) {
            error("源站触发验证码/访问拦截，稍后再试")
        }
        body''')
# 作者半角冒号+封面补全(列表/详情各一处同形)
rep(r'''?.text()?.substringAfter("作者：")?.trim() ?: ""''',
    r'''?.text()?.substringAfter("作者")?.trim()?.trimStart(':', '：', ' ')?.trim() ?: ""''',2)
rep(r'''        val cover = item.selectFirst("img")?.attr("src") ?: ""''',
    r'''        val coverImg = item.selectFirst("img")
        val cover = abs64(coverImg?.attr("data-src")?.ifBlank { coverImg.attr("src") } ?: "")''')
rep(r'''    val cover = doc.selectFirst(".bookdetail > img")?.attr("src") ?: ""''',
    r'''    val coverImg = doc.selectFirst(".bookdetail > img")
    val cover = abs64(coverImg?.attr("data-src")?.ifBlank { coverImg.attr("src") } ?: "")''')
# 章号排序:中文数字+卷号优先+序章楔子最前,无章号保持原序
rep_span("    // [64v10] ReadingChapterOrder64", "    return Detail64", r'''    // [64v10][64v17] ReadingChapterOrder64 章号升序:阿拉伯/中文数字,卷号优先,序章楔子最前;全无章号保持源站原序
    val volRe64 = Regex("第\\s*([0-9零〇一二两三四五六七八九十百千万]+)\\s*卷")
    val chRe64 = Regex("第\\s*([0-9零〇一二两三四五六七八九十百千万]+)\\s*章")
    var lastChapter64 = 0
    var anyChapter64 = false
    val keyed64 = rawChapters.mapIndexed { index, ch ->
        val vol = volRe64.find(ch.first)?.groupValues?.get(1)?.let { cnNum64(it) } ?: 1
        val num = chRe64.find(ch.first)?.groupValues?.get(1)?.let { cnNum64(it) }
        if (num != null) { anyChapter64 = true; lastChapter64 = num }
        val chapter = when {
            ch.first.contains("序章") || ch.first.contains("楔子") -> 0
            num != null -> num
            else -> lastChapter64
        }
        Triple(vol, chapter, index) to ch
    }
    val chapters = if (anyChapter64) keyed64
        .sortedWith(compareBy({ it.first.first }, { it.first.second }, { it.first.third }))
        .map { it.second }
    else rawChapters
''')
# 正文解析:段落不误删+下一页严匹配
rep_span("private fun parseContent64", "class ReadingHomeActivity", r'''private fun parseContent64(html: String): Pair<String, String?> {
    val doc = Jsoup.parse(html)
    val con = doc.selectFirst("div.con") ?: doc.selectFirst("#content")
        ?: doc.selectFirst(".content") ?: doc.selectFirst("div#chaptercontent")
        ?: return "" to null
    val h1 = con.selectFirst("h1")?.text()?.trim() ?: ""
    // [64v17] 只去掉与标题完全相同的一段,不误删与标题后缀相同的正常段落
    var paras = con.select("p").map { it.text().trim() }
        .filter { it.isNotEmpty() && it != h1 }
    if (paras.isEmpty()) paras = con.wholeText().lines().map { it.trim() }
        .filter { it.isNotEmpty() && it != h1 }
    // [64v17] 下一页严匹配:文本须以"下一页"开头且后面只跟箭头/空白,不误抓含下一页字样的链接
    val nextRe64 = Regex("^下一页[>»\\s]*$")
    val next = (doc.select(".prenext a").firstOrNull { nextRe64.matches(it.text().trim()) }
        ?: doc.select("a").firstOrNull { nextRe64.matches(it.text().trim()) })
        ?.attr("href")?.trim()?.takeIf { it.isNotEmpty() && !it.startsWith("javascript:") && it != "#" }
        ?.let { abs64(it) }
    return paras.joinToString("\n\n") to next
}

''')

# ---- 状态新增 ----
rep(r'''    var chapterCache64 by remember { mutableStateOf<Map<Int, String>>(emptyMap()) }
''',
    r'''    var chapterCache64 by remember { mutableStateOf<Map<Int, String>>(emptyMap()) }
    var appending64 by remember { mutableStateOf(false) } // [64v17] 续章单飞防重入
    var readerScrolled64 by remember { mutableStateOf(false) } // [64v17] 滚动过才自动续章,短章不连跳
    var readerTruncated64 by remember { mutableStateOf(false) } // [64v17] 分页超限明说截断
    var chapterText64 by remember { mutableStateOf("") } // [64v17] 当前章纯文本,尾部重试成功入缓存用
    var readerVisited64 by remember { mutableStateOf<Set<String>>(emptySet()) } // [64v17] 分页链跨批防环
    var chapterStarts64 by remember { mutableStateOf<List<Pair<Int, Int>>>(emptyList()) } // [64v17] 章节起始段落,持久化按可见章节
    var currentBook64 by remember { mutableStateOf<Book64?>(null) } // [64v17] 详情重试重开本书
    var detailFromSearch64 by remember { mutableStateOf(false) } // [64v17] 返回回来源
''')
rep(r'''    val readerTapSource64 = remember { MutableInteractionSource() } // [64v16] ReadingNoRipple64 正文点按关水波纹,整屏不再闪灰
''',
    r'''    val readerTapSource64 = remember { MutableInteractionSource() } // [64v16] ReadingNoRipple64 正文点按关水波纹,整屏不再闪灰
    val bgRowScroll64 = rememberScrollState() // [64v17] 背景行横滑状态提出条件分支
''')
rep(r'''    var fontSp by remember { mutableStateOf(prefs.getFloat("font", 18f)) }
    var lineIdx by remember { mutableStateOf(prefs.getInt("line", 1)) }
    var bgIdx by remember { mutableStateOf(prefs.getInt("bg", 0)) }''',
    r'''    var fontSp by remember { mutableStateOf(prefs.getFloat("font", 18f).coerceIn(16f, 24f)) }
    var lineIdx by remember { mutableStateOf(prefs.getInt("line", 1).coerceIn(0, 2)) }
    var bgIdx by remember { mutableStateOf(prefs.getInt("bg", 0).coerceIn(0, ReadingBgs64.lastIndex)) }''')
# prefs只保留最近50本
rep(r'''    fun loadCategory(name: String, path: String) {''',
    r'''    // [64v17] 进度只保留最近50本,超限清旧key,当前书不删
    fun pruneProgress64(keepUrl: String) {
        val urls = prefs.all.keys.filter { it.startsWith("chapter:") }
            .map { it.removePrefix("chapter:") }
        if (urls.size <= 50) return
        val sorted = urls.sortedByDescending {
            if (it == keepUrl) Long.MAX_VALUE else prefs.getLong("time:" + it, 0L)
        }
        val ed = prefs.edit()
        sorted.drop(50).forEach {
            ed.remove("chapter:" + it).remove("pos:" + it).remove("time:" + it)
        }
        ed.apply()
    }
    fun loadCategory(name: String, path: String) {''')
# P1-1旧请求不回写 + 切分类滚顶
rep(r'''        loading = true; error = null; searching = false; screen = "home"; comic = false; tab = 1
        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                val url = if (path.isEmpty()) BASE64 + "/" else BASE64 + path
                val list = parseList64(fetch64(url))
                books = list''',
    r'''        loading = true; error = null; searching = false; screen = "home"; comic = false; tab = 1
        homeGridState.requestScrollToItem(0) // [64v17] 切分类重置滚动到顶
        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                val url = if (path.isEmpty()) BASE64 + "/" else BASE64 + path
                val list = parseList64(fetch64(url))
                ensureActive() // [64v17] 旧请求晚返回不回写新页面
                books = list''')
rep(r'''                val url = BASE64 + "/so/" + URLEncoder.encode(query.trim(), "UTF-8")
                books = parseList64(fetch64(url))
                if (books.isEmpty()) error = "没搜到《" + query.trim() + "》，换个书名试试"''',
    r'''                val url = BASE64 + "/so/" + URLEncoder.encode(query.trim(), "UTF-8")
                val list = parseList64(fetch64(url))
                ensureActive() // [64v17] 旧搜索晚返回不回写
                books = list
                if (list.isEmpty()) error = "没搜到《" + query.trim() + "》，换个书名试试"''')
rep(r'''    fun openBook(book: Book64) {
        currentBookUrl = book.url; chapterCache64 = emptyMap(); content = ""; nextPage = null''',
    r'''    fun openBook(book: Book64) {
        currentBookUrl = book.url; currentBook64 = book; detailFromSearch64 = searching
        chapterCache64 = emptyMap(); content = ""; nextPage = null
        chapterStarts64 = emptyList(); chapterText64 = ""; readerTruncated64 = false
        pruneProgress64(book.url)
        detailState.requestScrollToItem(0)''')
rep(r'''            try { detail = parseDetail64(fetch64(book.url)) }''',
    r'''            try {
                val d = parseDetail64(fetch64(book.url))
                ensureActive() // [64v17] 旧详情晚返回不回写
                detail = d
            }''')

# ---- 连续阅读整段重写:单飞/截断明说/缓存最近使用/持久化对齐/尾部重试入缓存预载 ----
rep_span("    // [64v13] ReadingContinuous64", "    LaunchedEffect(Unit)", r'''    // [64v13][64v17] ReadingContinuous64 自动合并分页,章末自动续章,预载下一章;截断明说,缓存最近使用
    suspend fun preloadNext64(fromIdx: Int) {
        val d = detail ?: return
        val nIdx = fromIdx + 1
        val nCh = d.chapters.getOrNull(nIdx) ?: return
        if (chapterCache64[nIdx] != null) return
        try {
            var u: String? = nCh.second
            val seen = HashSet<String>()
            var pre = ""
            while (u != null && seen.add(u)) {
                val (t, nx) = parseContent64(fetch64(u))
                currentCoroutineContext().ensureActive()
                if (t.isNotBlank()) pre = if (pre.isEmpty()) t else pre + "\n\n" + t
                u = nx
                if (seen.size >= 30) break
            }
            // 只缓存完整章,分页截断的半章不入缓存冒充整章;预载不挤掉当前章
            if (u == null && pre.isNotBlank()) {
                chapterCache64 = cachePut64(chapterCache64, nIdx, pre, fromIdx)
            }
        } catch (e: CancellationException) { throw e }
        catch (e: Exception) { }
    }
    fun openChapter(idx: Int, append: Boolean) {
        val d = detail ?: return
        val ch = d.chapters.getOrNull(idx) ?: return
        if (append && appending64) return // [64v17] 续章单飞防重入
        if (append) appending64 = true
        loading = true; error = null; readerTailError = null; readerTruncated64 = false
        screen = "reader"; tocOn = false; setOn = false; barsOn = !append
        readerScrolled64 = false; readerVisited64 = emptySet()
        val targetPos64 = if (!append && idx == savedChapterIdx64) savedPos64 else 0
        if (!append) {
            chapterIdx = idx; chapterTitle = ch.first; content = ""; appendBaseParas64 = 0
            chapterText64 = ""; chapterStarts64 = listOf(idx to 0)
            readerScrollTarget64 = targetPos64
        } else {
            appendBaseParas64 = content.split("\n\n").filter { it.isNotBlank() }.size
            chapterIdx = idx; chapterTitle = ch.first; chapterText64 = ""
            chapterStarts64 = chapterStarts64 + (idx to appendBaseParas64)
        }
        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                val cached = chapterCache64[idx]
                if (cached != null) {
                    chapterCache64 = cacheTouch64(chapterCache64, idx) // 命中刷新最近使用顺序
                    chapterText64 = cached
                    content = if (append) content + "\n\n◆ " + ch.first + "\n\n" + cached else cached
                    nextPage = null
                } else {
                    var url: String? = ch.second
                    val visited = HashSet<String>()
                    var first = true
                    var full = ""
                    while (url != null && visited.add(url)) {
                        val (text, next) = parseContent64(fetch64(url))
                        ensureActive()
                        if (text.isNotBlank()) {
                            full = if (full.isEmpty()) text else full + "\n\n" + text
                            chapterText64 = full
                            content = when {
                                append && first -> content + "\n\n◆ " + ch.first + "\n\n" + text
                                first -> text
                                else -> content + "\n\n" + text
                            }
                        }
                        first = false; nextPage = next; url = next
                        if (visited.size >= 30) break
                    }
                    readerVisited64 = visited
                    if (url != null) readerTruncated64 = true // 超30页或分页链异常,明说截断不静默跳章
                    if (full.isBlank()) error = "正文为空，源站可能改版"
                    else if (url == null) chapterCache64 = cachePut64(chapterCache64, idx, full, idx)
                }
                loading = false
                if (append) appending64 = false
                // [64v17] 加载成功后再写章节;append时可见的还是上一章,不提前写新章
                if (!append && currentBookUrl.isNotEmpty() && error == null) {
                    savedChapterIdx64 = idx; savedPos64 = targetPos64
                    prefs.edit().putInt("chapter:" + currentBookUrl, idx)
                        .putInt("pos:" + currentBookUrl, targetPos64)
                        .putLong("time:" + currentBookUrl, System.currentTimeMillis()).apply()
                    pruneProgress64(currentBookUrl)
                }
                preloadNext64(idx)
            } catch (e: CancellationException) {
                if (append) appending64 = false
                throw e
            }
            catch (e: Exception) {
                if (append) appending64 = false
                if (content.isBlank()) error = "正文加载失败：" + (e.message ?: "网络错误")
                else readerTailError = "本章后续加载失败：" + (e.message ?: "网络错误")
                loading = false
            }
        }
    }
    fun retryReaderTail64() {
        val start = nextPage ?: return
        loading = true; readerTailError = null; readerTruncated64 = false
        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                var url: String? = start
                val visited = HashSet<String>()
                while (url != null && visited.add(url)) {
                    val (text, next) = parseContent64(fetch64(url))
                    ensureActive()
                    if (text.isNotBlank()) {
                        content = content + "\n\n" + text
                        chapterText64 = if (chapterText64.isEmpty()) text
                            else chapterText64 + "\n\n" + text
                    }
                    nextPage = next; url = next
                    if (visited.size >= 30) break
                }
                readerVisited64 = visited
                if (url != null) readerTruncated64 = true
                loading = false
                // [64v17] 尾部补齐成功入缓存并预载下一章;仍截断不入缓存
                if (url == null && chapterText64.isNotBlank() && chapterIdx >= 0) {
                    chapterCache64 = cachePut64(chapterCache64, chapterIdx, chapterText64, chapterIdx)
                    preloadNext64(chapterIdx)
                }
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) {
                readerTailError = "本章后续加载失败：" + (e.message ?: "网络错误")
                loading = false
            }
        }
    }

''')

# ---- 自动加载/定位钳制/短章防连跳/持久化按可见章节 ----
rep(r'''        snapshotFlow { homeGridState.layoutInfo.visibleItemsInfo.lastOrNull()?.index ?: 0 }
            .collect { lastVisible ->
                if (!searching && !comic && hasMore && !loadingMore && books.isNotEmpty() &&
                    lastVisible >= books.size - 6) loadMore()
            }''',
    r'''        snapshotFlow {
            val info = homeGridState.layoutInfo.visibleItemsInfo
            (info.firstOrNull()?.index ?: 0) to (info.lastOrNull()?.index ?: 0)
        }.collect { (firstVisible, lastVisible) ->
            // [64v17] 小列表不自动级联,滚动过才自动加载
            if (!searching && !comic && hasMore && !loadingMore && books.size > 6 &&
                firstVisible > 0 && lastVisible >= books.size - 6) loadMore()
        }''')
rep(r'''    LaunchedEffect(tocOn) {
        if (tocOn && chapterIdx > 0) tocState.scrollToItem(chapterIdx)
    }''',
    r'''    LaunchedEffect(tocOn) {
        val last = (detail?.chapters?.size ?: 1) - 1
        if (tocOn && chapterIdx > 0 && last >= 0) {
            tocState.scrollToItem(chapterIdx.coerceIn(0, last)) // [64v17] 定位钳制合法范围
        }
    }''')
rep(r'''        if (readerScrollTarget64 >= 0 && screen == "reader" && !loading && content.isNotEmpty()) {
            readerState.scrollToItem(readerScrollTarget64); readerScrollTarget64 = -1
        }''',
    r'''        if (readerScrollTarget64 >= 0 && screen == "reader" && !loading && content.isNotEmpty()) {
            // 标题占第0项,段落位置+1;钳制到合法范围防源站改版越界
            val target = (readerScrollTarget64 + 1).coerceIn(0, paras.size + 1)
            readerState.scrollToItem(target); readerScrollTarget64 = -1
        }''')
rep(r'''    val readerFg = bg.fg ?: MaterialTheme.colorScheme.onBackground
''',
    r'''    val readerFg = bg.fg ?: MaterialTheme.colorScheme.onBackground
    // [64v17] 阅读页错误色按背景预设选:预设背景用预设字色保对比度,跟随主题用error token
    val readerError64 = if (bg.fg != null) readerFg else MaterialTheme.colorScheme.error
''')
rep_span("    // [64v13] 下滑接近章末自动续下一章", "    // [64v12] 系统返回只退一层", r'''    // [64v13][64v17] 下滑接近章末自动续下一章;短章/未滚动/续章中不触发,防打开即连跳
    LaunchedEffect(readerState, paras.size, loading, screen, chapterIdx, readerTailError,
        readerTruncated64, appending64) {
        snapshotFlow {
            val info = readerState.layoutInfo.visibleItemsInfo
            (info.firstOrNull()?.index ?: 0) to (info.lastOrNull()?.index ?: 0)
        }.collect { (firstVisible, lastVisible) ->
            if (firstVisible > appendBaseParas64 + 1) readerScrolled64 = true
            val d = detail
            if (screen == "reader" && !loading && !appending64 && readerTailError == null &&
                !readerTruncated64 && d != null && paras.size >= 8 && readerScrolled64 &&
                lastVisible >= paras.size - 2 &&
                chapterIdx >= 0 && chapterIdx < d.chapters.lastIndex) {
                openChapter(chapterIdx + 1, true)
            }
        }
    }
    // [64v13][64v17] 阅读位置持久化:以当前可见章节为准,章节与位置对齐
    LaunchedEffect(readerState, screen, chapterIdx, currentBookUrl, chapterStarts64) {
        snapshotFlow { readerState.firstVisibleItemIndex }.collect { pos ->
            if (screen == "reader" && currentBookUrl.isNotEmpty() && chapterIdx >= 0) {
                val posPara = (pos - 1).coerceAtLeast(0)
                val visible = chapterStarts64.lastOrNull { it.second <= posPara }
                    ?: (chapterIdx to 0)
                val rel = (posPara - visible.second).coerceAtLeast(0)
                savedChapterIdx64 = visible.first; savedPos64 = rel
                prefs.edit().putInt("chapter:" + currentBookUrl, visible.first)
                    .putInt("pos:" + currentBookUrl, rel)
                    .putLong("time:" + currentBookUrl, System.currentTimeMillis()).apply()
            }
        }
    }

''')
# 返回回来源
rep_span("    // [64v12] 系统返回只退一层", "    Scaffold(", r'''    // [64v12][64v17] 系统返回只退一层:目录/设置先关,阅读回详情,详情回来源,搜索回发现,书架历史回发现,首页才退出
    BackHandler(enabled = screen != "home" || searching || tocOn || setOn || tab != 1) {
        when {
            tocOn -> tocOn = false
            setOn -> setOn = false
            screen == "reader" -> {
                job?.cancel(); loading = false; loadingMore = false; error = null; screen = "detail"
            }
            screen == "detail" -> {
                job?.cancel(); loading = false; loadingMore = false; error = null
                screen = "home"; searching = detailFromSearch64
            }
            searching -> { query = ""; loadHome() }
            tab != 1 -> tab = 1
            else -> {
                job?.cancel(); loading = false; loadingMore = false; error = null; screen = "home"
            }
        }
    }

''')
rep(r'''                if (screen != "home") IconButton(onClick = { job?.cancel(); loading = false; loadingMore = false; error = null; screen = "home" }) {''',
    r'''                if (screen != "home") IconButton(onClick = {
                    job?.cancel(); loading = false; loadingMore = false; error = null
                    screen = "home"; searching = detailFromSearch64
                }) {''')
# 错误重试真重试
rep(r'''                    Button(onClick = { if (screen == "home") loadHome() else screen = "home" }) { Text("重试") }''',
    r'''                    Button(onClick = {
                        // [64v17] 重试真重试:详情重开本书,搜索重搜,其余重载分类
                        when {
                            screen == "detail" && currentBook64 != null -> openBook(currentBook64!!)
                            searching -> search()
                            else -> loadHome()
                        }
                    }) { Text("重试") }''')
# 阅读错误色+截断入口+标题随字号
rep(r'''                        Text(error ?: "", color = MaterialTheme.colorScheme.error)
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Row(horizontalArrangement = Arrangement.spacedBy(ReadingContentSpacing64)) {''',
    r'''                        Text(error ?: "", color = readerError64)
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Row(horizontalArrangement = Arrangement.spacedBy(ReadingContentSpacing64)) {''')
rep(r'''                                    Text(readerTailError ?: "", color = MaterialTheme.colorScheme.error)''',
    r'''                                    Text(readerTailError ?: "", color = readerError64)''')
rep(r'''                                loading -> Row(verticalAlignment = Alignment.CenterVertically,''',
    r'''                                readerTruncated64 -> Column(
                                    horizontalAlignment = Alignment.CenterHorizontally) {
                                    Text("本章分页较多，已暂停加载后续", color = readerFg)
                                    Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                                    Button(onClick = { retryReaderTail64() }) { Text("继续加载后续") }
                                }
                                loading -> Row(verticalAlignment = Alignment.CenterVertically,''')
rep("fontSize = 22.sp", "fontSize = (fontSp + 4f).sp", 2)
# 设置面板:字号钳制+背景行横滑
rep(r'''                                Slider(value = fontSp, onValueChange = { fontSp = it; savePrefs() },''',
    r'''                                Slider(value = fontSp.coerceIn(16f, 24f),
                                    onValueChange = { fontSp = it.coerceIn(16f, 24f); savePrefs() },''')
rep(r'''                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("背景", style = MaterialTheme.typography.labelLarge)''',
    r'''                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.horizontalScroll(bgRowScroll64)) {
                                    Text("背景", style = MaterialTheme.typography.labelLarge)''')
# 目录抽屉章行48dp+key
rep(r'''                                    itemsIndexed(detail?.chapters ?: emptyList()) { i, ch ->''',
    r'''                                    itemsIndexed(detail?.chapters ?: emptyList(),
                                        key = { i, ch -> ch.second + ":" + i }) { i, ch ->''')
rep(r'''                                            modifier = Modifier.fillMaxWidth()
                                                .clickable { openChapter(i, false) }
                                                .padding(horizontal = ReadingPageSpacing64,
                                                    vertical = ReadingContentSpacing64))''',
    r'''                                            modifier = Modifier.fillMaxWidth()
                                                .height(ReadingTouchMin64)
                                                .clickable { openChapter(i, false) }
                                                .padding(horizontal = ReadingPageSpacing64,
                                                    vertical = ReadingContentSpacing64))''')

# ---- 详情:空目录明说/封面占位/key/定位钳制 ----
rep(r'''                                AsyncImage(model = d.cover, contentDescription = d.title,
                                    modifier = Modifier.fillMaxWidth(ReadingDetailCoverWidthFraction64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64)),''',
    r'''                                AsyncImage(model = d.cover, contentDescription = d.title,
                                    modifier = Modifier.fillMaxWidth(ReadingDetailCoverWidthFraction64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64))
                                        .background(MaterialTheme.colorScheme.surfaceContainerHigh),''')
rep(r'''                            Row(horizontalArrangement = Arrangement.spacedBy(ReadingContentSpacing64)) {
                                Button(onClick = {
                                    if (d.chapters.isNotEmpty()) openChapter(
                                        if (savedChapterIdx64 in d.chapters.indices) savedChapterIdx64 else 0, false)
                                }, modifier = Modifier.weight(1f)) {
                                    Text(if (savedChapterIdx64 in d.chapters.indices)
                                        "继续阅读 第" + (savedChapterIdx64 + 1) + "章" else "开始阅读")
                                }
                                OutlinedButton(onClick = { if (d.chapters.isNotEmpty()) openChapter(d.chapters.lastIndex, false) }) { Text("最新章") }
                            }''',
    r'''                            if (d.chapters.isEmpty()) {
                                Text("目录为空，源站可能改版或暂无章节",
                                    color = MaterialTheme.colorScheme.error)
                                Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                            }
                            Row(horizontalArrangement = Arrangement.spacedBy(ReadingContentSpacing64)) {
                                Button(onClick = {
                                    if (d.chapters.isNotEmpty()) openChapter(
                                        if (savedChapterIdx64 in d.chapters.indices) savedChapterIdx64 else 0, false)
                                }, enabled = d.chapters.isNotEmpty(),
                                    modifier = Modifier.weight(1f)) {
                                    Text(when {
                                        d.chapters.isEmpty() -> "暂无章节"
                                        savedChapterIdx64 in d.chapters.indices ->
                                            "继续阅读 第" + (savedChapterIdx64 + 1) + "章"
                                        else -> "开始阅读"
                                    })
                                }
                                OutlinedButton(
                                    onClick = { if (d.chapters.isNotEmpty()) openChapter(d.chapters.lastIndex, false) },
                                    enabled = d.chapters.isNotEmpty()) { Text("最新章") }
                            }''')
rep(r'''                                    scope.launch { detailState.scrollToItem(d.chapters.size) }''',
    r'''                                    scope.launch {
                                        detailState.scrollToItem(d.chapters.size.coerceAtLeast(0))
                                    }''')
rep(r'''                        items(shown) { iv ->''',
    r'''                        items(shown, key = { it.value.second + ":" + it.index }) { iv ->''')
# ---- 首页:分段/分类48dp+key,封面占位,骨架key,段落key ----
rep(r'''                    items(9) {''', r'''                    items(9, key = { it }) {''')
rep(r'''                        item {
                            Text(chapterTitle,''',
    r'''                        item(key = "reader-title") {
                            Text(chapterTitle,''')
rep(r'''                        items(paras) { p ->''',
    r'''                        itemsIndexed(paras, key = { index, _ -> index }) { _, p ->''')
rep(r'''                        item {
                            Spacer(modifier = Modifier.height(ReadingPageSpacing64))''',
    r'''                        item(key = "reader-tail") {
                            Spacer(modifier = Modifier.height(ReadingPageSpacing64))''')
rep(r'''                                Surface(shape = CircleShape,
                                    color = if (comic == isComic) MaterialTheme.colorScheme.primaryContainer
                                        else Color.Transparent,
                                    modifier = Modifier.clickable { comic = isComic }) {
                                    Text(label, modifier = Modifier.padding(
                                        horizontal = ReadingErrorSpacing64, vertical = ReadingCompactSpacing64),''',
    r'''                                Surface(shape = CircleShape,
                                    color = if (comic == isComic) MaterialTheme.colorScheme.primaryContainer
                                        else Color.Transparent,
                                    contentAlignment = Alignment.Center,
                                    modifier = Modifier.height(ReadingTouchMin64)
                                        .clickable { comic = isComic }) {
                                    Text(label, modifier = Modifier.padding(
                                        horizontal = ReadingErrorSpacing64),''')
rep(r'''                        modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64 * 14)''',
    r'''                        modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64 * 16)''')
rep(r'''                        items(ReadingCats64) { (name, path) ->''',
    r'''                        items(ReadingCats64, key = { it.first }) { (name, path) ->''')
rep(r'''                            Surface(shape = CircleShape,
                                color = if (catName == name) MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainerHigh,
                                modifier = Modifier.clickable { loadCategory(name, path) }) {
                                Text(name, maxLines = 1, softWrap = false,
                                    style = MaterialTheme.typography.labelLarge,
                                    modifier = Modifier.padding(
                                    horizontal = ReadingContentSpacing64, vertical = ReadingCompactSpacing64),''',
    r'''                            Surface(shape = CircleShape,
                                color = if (catName == name) MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainerHigh,
                                contentAlignment = Alignment.Center,
                                modifier = Modifier.height(ReadingTouchMin64)
                                    .clickable { loadCategory(name, path) }) {
                                Text(name, maxLines = 1, softWrap = false,
                                    style = MaterialTheme.typography.labelLarge,
                                    modifier = Modifier.padding(
                                    horizontal = ReadingContentSpacing64),''')
rep(r'''                        items(books) { book ->
                            Row(modifier = Modifier.fillMaxWidth().clickable { openBook(book) }''',
    r'''                        items(books, key = { it.url }) { book ->
                            Row(modifier = Modifier.fillMaxWidth().clickable { openBook(book) }''')
rep(r'''                                AsyncImage(model = book.cover, contentDescription = book.title,
                                    modifier = Modifier.width(ReadingThumbWidth64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64)),''',
    r'''                                AsyncImage(model = book.cover, contentDescription = book.title,
                                    modifier = Modifier.width(ReadingThumbWidth64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64))
                                        .background(MaterialTheme.colorScheme.surfaceContainerHigh),''')
rep(r'''                            items(books) { book ->''',
    r'''                            items(books, key = { it.url }) { book ->''')
rep(r'''                                    AsyncImage(model = book.cover, contentDescription = book.title,
                                        modifier = Modifier.fillMaxWidth()
                                            .aspectRatio(ReadingCoverAspectRatio64)
                                            .clip(RoundedCornerShape(ReadingCoverCorner64)),''',
    r'''                                    AsyncImage(model = book.cover, contentDescription = book.title,
                                        modifier = Modifier.fillMaxWidth()
                                            .aspectRatio(ReadingCoverAspectRatio64)
                                            .clip(RoundedCornerShape(ReadingCoverCorner64))
                                            .background(MaterialTheme.colorScheme.surfaceContainerHigh),''')
rep(r'''                            Text(books.size.toString() + "部 · bqquge.org · v16", color = MaterialTheme.colorScheme.onSurfaceVariant,''',
    r'''                            Text(books.size.toString() + "部 · bqquge.org · v17", color = MaterialTheme.colorScheme.onSurfaceVariant,''')

for need17 in ("[64v17]","ReadingAuditFix64","cnNum64","cachePut64","cacheTouch64",
               "ReadingChapterOrder64","ReadingContinuous64","ReadingCacheTrim64",
               "appending64","readerTruncated64","pruneProgress64","detailFromSearch64",
               "horizontalScroll","bqquge.org · v17"):
    if need17 not in cur: die17("产物缺失 "+need17)
if ".entries.toList().takeLast(8)" in cur: die17("旧缓存裁剪残留,应走显式最近使用")
if "fontSize = 22.sp" in cur: die17("标题固定字号残留")
if len(re.findall(r"\d\.dp",cur))!=3: die17("dp字面量应只剩token定义3处,实际%d"%len(re.findall(r"\d\.dp",cur)))
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die17("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die17("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die17("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
man.write_text(manifest,encoding="utf-8",newline="\n")
print("[64v17] OK")
PY64V17

# === 64 v18 编译红修复:paras作用域+Surface误带contentAlignment [64v18] ===
python3 << 'PY64V18'
import pathlib, re, sys
def die18(m): print("[64v18] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die18("缺失ReadingHomeActivity,先跑64v1-v17")
cur=act.read_text(encoding="utf-8")
if "[64v18]" in cur and "ReadingCompileFix64" in cur:
    print("[64v18] 已应用，跳过"); sys.exit(0)
if "[64v17]" not in cur: die18("前置64v17未应用")
if "[64v18]" in cur or "ReadingCompileFix64" in cur: die18("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die18("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:80])
    cur=cur.replace(old,new)

rep("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13][64v14][64v15][64v16][64v17]",
    "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13][64v14][64v15][64v16][64v17][64v18]")

# paras定义在使用它的续读LaunchedEffect之前:原定义在688行,effect在655行先用,本地val未声明即引用
rep(r'''    LaunchedEffect(tocOn) {''',
    r'''    // [64v18] ReadingCompileFix64 paras定义提前到使用它的effect之前,原688行定义删除防重复
    val paras = remember(content) { content.split("\n\n").filter { it.isNotBlank() } }
    LaunchedEffect(tocOn) {''')
rep(r'''    val lineHeight = when (lineIdx) { 0 -> 1.5f; 2 -> 2.0f; else -> 1.75f }
    val paras = remember(content) { content.split("\n\n").filter { it.isNotBlank() } }
''',
    r'''    val lineHeight = when (lineIdx) { 0 -> 1.5f; 2 -> 2.0f; else -> 1.75f }
''')

# Surface没有contentAlignment参数(那是Box的):去参数,内包Box居中,视觉不变
rep(r'''                                Surface(shape = CircleShape,
                                    color = if (comic == isComic) MaterialTheme.colorScheme.primaryContainer
                                        else Color.Transparent,
                                    contentAlignment = Alignment.Center,
                                    modifier = Modifier.height(ReadingTouchMin64)
                                        .clickable { comic = isComic }) {
                                    Text(label, modifier = Modifier.padding(
                                        horizontal = ReadingErrorSpacing64),
                                        color = if (comic == isComic) MaterialTheme.colorScheme.onPrimaryContainer
                                            else MaterialTheme.colorScheme.onSurfaceVariant)
                                }''',
    r'''                                Surface(shape = CircleShape,
                                    color = if (comic == isComic) MaterialTheme.colorScheme.primaryContainer
                                        else Color.Transparent,
                                    modifier = Modifier.height(ReadingTouchMin64)
                                        .clickable { comic = isComic }) {
                                    Box(modifier = Modifier.fillMaxHeight(),
                                        contentAlignment = Alignment.Center) {
                                        Text(label, modifier = Modifier.padding(
                                            horizontal = ReadingErrorSpacing64),
                                            color = if (comic == isComic) MaterialTheme.colorScheme.onPrimaryContainer
                                                else MaterialTheme.colorScheme.onSurfaceVariant)
                                    }
                                }''')
rep(r'''                            Surface(shape = CircleShape,
                                color = if (catName == name) MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainerHigh,
                                contentAlignment = Alignment.Center,
                                modifier = Modifier.height(ReadingTouchMin64)
                                    .clickable { loadCategory(name, path) }) {
                                Text(name, maxLines = 1, softWrap = false,
                                    style = MaterialTheme.typography.labelLarge,
                                    modifier = Modifier.padding(
                                    horizontal = ReadingContentSpacing64),
                                    color = if (catName == name) MaterialTheme.colorScheme.onPrimaryContainer
                                        else MaterialTheme.colorScheme.onSurfaceVariant)
                            }''',
    r'''                            Surface(shape = CircleShape,
                                color = if (catName == name) MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainerHigh,
                                modifier = Modifier.height(ReadingTouchMin64)
                                    .clickable { loadCategory(name, path) }) {
                                Box(modifier = Modifier.fillMaxHeight(),
                                    contentAlignment = Alignment.Center) {
                                    Text(name, maxLines = 1, softWrap = false,
                                        style = MaterialTheme.typography.labelLarge,
                                        modifier = Modifier.padding(
                                        horizontal = ReadingContentSpacing64),
                                        color = if (catName == name) MaterialTheme.colorScheme.onPrimaryContainer
                                            else MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }''')

rep(r'''Text(books.size.toString() + "部 · bqquge.org · v17"''',
    r'''Text(books.size.toString() + "部 · bqquge.org · v18"''')

for need18 in ("[64v18]","ReadingCompileFix64","bqquge.org · v18"):
    if need18 not in cur: die18("产物缺失 "+need18)
if cur.count("val paras = remember(content)")!=1: die18("paras定义应只有一处")
if cur.index("val paras = remember(content)") > cur.index("paras.size + 1"): die18("paras定义仍在使用之后")
if cur.count("contentAlignment")!=2: die18("contentAlignment应只剩Box内2处,实际%d"%cur.count("contentAlignment"))
if cur.count("contentAlignment = Alignment.Center")!=2: die18("Box居中应2处")
# Surface参数全扫:contentAlignment不许出现在Surface参数区
for m in re.finditer(r"Surface\s*\(", cur):
    seg=cur[m.start():m.start()+600]
    head=seg.split(") {",1)[0]
    if "contentAlignment" in head: die18("Surface仍带contentAlignment: "+head[:80])
if len(re.findall(r"\d\.dp",cur))!=3: die18("dp字面量应只剩token定义3处")
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die18("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die18("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die18("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v18] OK")
PY64V18

# === 64 v19 阅读页单色:工具栏/设置/目录跟阅读背景,进度不截断,背景行全显,正文不被工具栏压 [64v19] ===
python3 << 'PY64V19'
import pathlib, re, sys
def die19(m): print("[64v19] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die19("缺失ReadingHomeActivity,先跑64v1-v18")
cur=act.read_text(encoding="utf-8")
if "[64v19]" in cur and "ReadingMonoColor64" in cur:
    print("[64v19] 已应用，跳过"); sys.exit(0)
if "[64v18]" not in cur: die19("前置64v18未应用")
if "[64v19]" in cur or "ReadingMonoColor64" in cur: die19("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die19("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:80])
    cur=cur.replace(old,new)

rep("package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13][64v14][64v15][64v16][64v17][64v18]",
    "package com.github.avbox.osc.ui.reading // [64v1][64v2][64v3][64v4][64v5][64v6][64v7][64v8][64v9][64v10][64v11][64v12][64v13][64v14][64v15][64v16][64v17][64v18][64v19]")

# import:PaddingValues(contentPadding/按钮内边距)+SliderDefaults(滑杆跟阅读色);删横滑两 import(背景行改等分全显)
rep("import androidx.compose.foundation.horizontalScroll\n", "")
rep("import androidx.compose.foundation.layout.Arrangement\n",
    "import androidx.compose.foundation.layout.Arrangement\nimport androidx.compose.foundation.layout.PaddingValues\n")
rep("import androidx.compose.foundation.rememberScrollState\n", "")
rep("import androidx.compose.material3.Button\n",
    "import androidx.compose.material3.Button\nimport androidx.compose.material3.ButtonDefaults\n")
rep("import androidx.compose.material3.Slider\n",
    "import androidx.compose.material3.Slider\nimport androidx.compose.material3.SliderDefaults\n")
rep("    val bgRowScroll64 = rememberScrollState() // [64v17] 背景行横滑状态提出条件分支\n", "")

# 派生色单源:次要字fg75%(四预设对比度>=4.76),禁用fg45%,分界线fg14%,选中底fg10%
rep(r'''    val readerError64 = if (bg.fg != null) readerFg else MaterialTheme.colorScheme.error''',
    r'''    val readerError64 = if (bg.fg != null) readerFg else MaterialTheme.colorScheme.error
    // [64v19] ReadingMonoColor64 阅读页单色派生:工具栏/设置/目录全跟readerBg+readerFg,不再两套颜色
    val readerMuted64 = readerFg.copy(alpha = 0.75f)
    val readerDisabled64 = readerFg.copy(alpha = 0.45f)
    val readerLine64 = readerFg.copy(alpha = 0.14f)
    val readerSelBg64 = readerFg.copy(alpha = 0.10f)''')

# 正文恒留工具栏高度内边距:显形不压首行,显隐不跳动(代价收起时上下各留一条同色空带)
rep(r'''                    } else LazyColumn(state = readerState, modifier = Modifier.fillMaxSize()
                        .clickable(interactionSource = readerTapSource64, indication = null) { barsOn = !barsOn }
                        .padding(horizontal = if (wideMargin) ReadingReaderMarginWide64 else ReadingPageSpacing64)) {''',
    r'''                    } else LazyColumn(state = readerState,
                        contentPadding = PaddingValues(
                            top = ReadingTouchMin64 + ReadingCompactSpacing64,
                            bottom = ReadingTouchMin64 + ReadingCompactSpacing64),
                        modifier = Modifier.fillMaxSize()
                        .clickable(interactionSource = readerTapSource64, indication = null) { barsOn = !barsOn }
                        .padding(horizontal = if (wideMargin) ReadingReaderMarginWide64 else ReadingPageSpacing64)) {''')

# 上工具栏跟阅读色+底细线
rep(r'''                        Surface(color = MaterialTheme.colorScheme.surfaceContainer, modifier = Modifier.fillMaxWidth()) {
                            Row(verticalAlignment = Alignment.CenterVertically,
                                modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {
                                IconButton(onClick = { job?.cancel(); loading = false; loadingMore = false; error = null; screen = "detail" }) {
                                    Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "返回目录")
                                }
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(detail?.title ?: "", maxLines = 1, overflow = TextOverflow.Ellipsis,
                                        style = MaterialTheme.typography.titleSmall)
                                    Text(chapterTitle, maxLines = 1, overflow = TextOverflow.Ellipsis,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                }
                            }
                        }''',
    r'''                        Surface(color = readerBg, contentColor = readerFg, modifier = Modifier.fillMaxWidth()) {
                            Column {
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {
                                    IconButton(onClick = { job?.cancel(); loading = false; loadingMore = false; error = null; screen = "detail" }) {
                                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "返回目录",
                                            tint = readerFg)
                                    }
                                    Column(modifier = Modifier.weight(1f)) {
                                        Text(detail?.title ?: "", maxLines = 1, overflow = TextOverflow.Ellipsis,
                                            color = readerFg,
                                            style = MaterialTheme.typography.titleSmall)
                                        Text(chapterTitle, maxLines = 1, overflow = TextOverflow.Ellipsis,
                                            color = readerMuted64,
                                            style = MaterialTheme.typography.bodySmall)
                                    }
                                }
                                HorizontalDivider(color = readerLine64)
                            }
                        }''')

# 设置面板跟阅读色:标签fg,选中fg粗体+pill底,未选muted,滑杆fg
rep(r'''                        if (setOn) Surface(color = MaterialTheme.colorScheme.surfaceContainer,
                            modifier = Modifier.fillMaxWidth()) {
                            Column(modifier = Modifier.padding(ReadingPageSpacing64)) {
                                Text("字号 " + fontSp.toInt(), style = MaterialTheme.typography.labelLarge)
                                Slider(value = fontSp.coerceIn(16f, 24f),
                                    onValueChange = { fontSp = it.coerceIn(16f, 24f); savePrefs() },
                                    valueRange = 16f..24f, steps = 7)
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("行距", style = MaterialTheme.typography.labelLarge)
                                    listOf("紧凑", "标准", "宽松").forEachIndexed { i, s ->
                                        TextButton(onClick = { lineIdx = i; savePrefs() }) {
                                            Text(s, color = if (lineIdx == i) MaterialTheme.colorScheme.primary
                                                else MaterialTheme.colorScheme.onSurfaceVariant)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.horizontalScroll(bgRowScroll64)) {
                                    Text("背景", style = MaterialTheme.typography.labelLarge)
                                    ReadingBgs64.forEachIndexed { i, b ->
                                        TextButton(onClick = { bgIdx = i; savePrefs() }) {
                                            Text(b.name, color = if (bgIdx == i) MaterialTheme.colorScheme.primary
                                                else MaterialTheme.colorScheme.onSurfaceVariant)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("边距", style = MaterialTheme.typography.labelLarge)
                                    TextButton(onClick = { wideMargin = false; savePrefs() }) {
                                        Text("窄", color = if (!wideMargin) MaterialTheme.colorScheme.primary
                                            else MaterialTheme.colorScheme.onSurfaceVariant)
                                    }
                                    TextButton(onClick = { wideMargin = true; savePrefs() }) {
                                        Text("宽", color = if (wideMargin) MaterialTheme.colorScheme.primary
                                            else MaterialTheme.colorScheme.onSurfaceVariant)
                                    }
                                }
                            }
                        }''',
    r'''                        if (setOn) Surface(color = readerBg, contentColor = readerFg,
                            modifier = Modifier.fillMaxWidth()) {
                            Column {
                                HorizontalDivider(color = readerLine64)
                                Column(modifier = Modifier.padding(ReadingPageSpacing64)) {
                                Text("字号 " + fontSp.toInt(), color = readerFg,
                                    style = MaterialTheme.typography.labelLarge)
                                Slider(value = fontSp.coerceIn(16f, 24f),
                                    onValueChange = { fontSp = it.coerceIn(16f, 24f); savePrefs() },
                                    valueRange = 16f..24f, steps = 7,
                                    colors = SliderDefaults.colors(thumbColor = readerFg,
                                        activeTrackColor = readerFg,
                                        inactiveTrackColor = readerLine64,
                                        activeTickColor = readerBg,
                                        inactiveTickColor = readerMuted64))
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("行距", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf("紧凑", "标准", "宽松").forEachIndexed { i, s ->
                                        TextButton(onClick = { lineIdx = i; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (lineIdx == i) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (lineIdx == i) readerFg else readerMuted64,
                                                fontWeight = if (lineIdx == i) FontWeight.Bold
                                                    else FontWeight.Normal)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.fillMaxWidth()) {
                                    Text("背景", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    ReadingBgs64.forEachIndexed { i, b ->
                                        TextButton(onClick = { bgIdx = i; savePrefs() },
                                            contentPadding = PaddingValues(
                                                horizontal = ReadingBaseSpacing64),
                                            modifier = Modifier.weight(1f)
                                                .height(ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (bgIdx == i) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(b.name, maxLines = 1, softWrap = false,
                                                color = if (bgIdx == i) readerFg else readerMuted64,
                                                fontWeight = if (bgIdx == i) FontWeight.Bold
                                                    else FontWeight.Normal,
                                                style = MaterialTheme.typography.labelMedium)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("边距", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    TextButton(onClick = { wideMargin = false; savePrefs() },
                                        modifier = Modifier.height(ReadingTouchMin64)
                                            .clip(CircleShape)
                                            .background(if (!wideMargin) readerSelBg64
                                                else Color.Transparent)) {
                                        Text("窄", color = if (!wideMargin) readerFg else readerMuted64,
                                            fontWeight = if (!wideMargin) FontWeight.Bold
                                                else FontWeight.Normal)
                                    }
                                    TextButton(onClick = { wideMargin = true; savePrefs() },
                                        modifier = Modifier.height(ReadingTouchMin64)
                                            .clip(CircleShape)
                                            .background(if (wideMargin) readerSelBg64
                                                else Color.Transparent)) {
                                        Text("宽", color = if (wideMargin) readerFg else readerMuted64,
                                            fontWeight = if (wideMargin) FontWeight.Bold
                                                else FontWeight.Normal)
                                    }
                                }
                                }
                            }
                        }''')

# 下工具栏跟阅读色+顶细线,进度文案缩短不截断,禁用态fg45%
rep(r'''                        Surface(color = MaterialTheme.colorScheme.surfaceContainer, modifier = Modifier.fillMaxWidth()) {
                            Row(verticalAlignment = Alignment.CenterVertically,
                                modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {
                                IconButton(onClick = { tocOn = true }) {
                                    Icon(Icons.AutoMirrored.Filled.List, contentDescription = "目录")
                                }
                                TextButton(onClick = { openChapter(chapterIdx - 1, false) },
                                    enabled = chapterIdx > 0) { Text("上一章") }
                                Text("第" + (chapterIdx + 1) + "/" + (detail?.chapters?.size ?: 0) +
                                    "章 · 本章 " + progress + "% · 全书 " + bookProgress64 + "%",
                                    modifier = Modifier.weight(1f), maxLines = 1,
                                    overflow = TextOverflow.Ellipsis,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    style = MaterialTheme.typography.bodySmall)
                                TextButton(onClick = { openChapter(chapterIdx + 1, false) },
                                    enabled = detail != null && chapterIdx < (detail?.chapters?.size ?: 0) - 1) { Text("下一章") }
                                IconButton(onClick = { setOn = !setOn }) {
                                    Icon(Icons.Filled.Settings, contentDescription = "阅读设置")
                                }
                            }
                        }''',
    r'''                        Surface(color = readerBg, contentColor = readerFg, modifier = Modifier.fillMaxWidth()) {
                            Column {
                                HorizontalDivider(color = readerLine64)
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {
                                    IconButton(onClick = { tocOn = true }) {
                                        Icon(Icons.AutoMirrored.Filled.List, contentDescription = "目录",
                                            tint = readerFg)
                                    }
                                    TextButton(onClick = { openChapter(chapterIdx - 1, false) },
                                        enabled = chapterIdx > 0,
                                        contentPadding = PaddingValues(
                                            horizontal = ReadingCompactSpacing64)) {
                                        Text("上一章", maxLines = 1, softWrap = false,
                                            color = if (chapterIdx > 0) readerFg else readerDisabled64)
                                    }
                                    Text((chapterIdx + 1).toString() + "/" +
                                        (detail?.chapters?.size ?: 0) + "章 · " + progress + "%",
                                        modifier = Modifier.weight(1f), maxLines = 1, softWrap = false,
                                        color = readerMuted64,
                                        style = MaterialTheme.typography.bodySmall)
                                    TextButton(onClick = { openChapter(chapterIdx + 1, false) },
                                        enabled = detail != null && chapterIdx < (detail?.chapters?.size ?: 0) - 1,
                                        contentPadding = PaddingValues(
                                            horizontal = ReadingCompactSpacing64)) {
                                        Text("下一章", maxLines = 1, softWrap = false,
                                            color = if (detail != null &&
                                                chapterIdx < (detail?.chapters?.size ?: 0) - 1) readerFg
                                                else readerDisabled64)
                                    }
                                    IconButton(onClick = { setOn = !setOn }) {
                                        Icon(Icons.Filled.Settings, contentDescription = "阅读设置",
                                            tint = readerFg)
                                    }
                                }
                            }
                        }''')

# 目录抽屉跟阅读色:标题fg+细线,当前章fg粗体+pill底,其余fg
rep(r'''                        Surface(color = MaterialTheme.colorScheme.surface,
                            modifier = Modifier.fillMaxHeight().fillMaxWidth(0.8f)
                                .clickable { }) {
                            Column {
                                Text("目录", style = MaterialTheme.typography.titleMedium,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                                LazyColumn(state = tocState, modifier = Modifier.fillMaxSize()) {
                                    itemsIndexed(detail?.chapters ?: emptyList(),
                                        key = { i, ch -> ch.second + ":" + i }) { i, ch ->
                                        Text(ch.first, maxLines = 1, overflow = TextOverflow.Ellipsis,
                                            color = if (i == chapterIdx) MaterialTheme.colorScheme.primary
                                                else MaterialTheme.colorScheme.onSurface,
                                            fontWeight = if (i == chapterIdx) FontWeight.Bold else FontWeight.Normal,
                                            modifier = Modifier.fillMaxWidth()
                                                .height(ReadingTouchMin64)
                                                .clickable { openChapter(i, false) }
                                                .padding(horizontal = ReadingPageSpacing64,
                                                    vertical = ReadingContentSpacing64))
                                    }
                                }
                            }
                        }''',
    r'''                        Surface(color = readerBg, contentColor = readerFg,
                            modifier = Modifier.fillMaxHeight().fillMaxWidth(0.8f)
                                .clickable { }) {
                            Column {
                                Text("目录", color = readerFg,
                                    style = MaterialTheme.typography.titleMedium,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                                HorizontalDivider(color = readerLine64)
                                LazyColumn(state = tocState, modifier = Modifier.fillMaxSize()) {
                                    itemsIndexed(detail?.chapters ?: emptyList(),
                                        key = { i, ch -> ch.second + ":" + i }) { i, ch ->
                                        Text(ch.first, maxLines = 1, overflow = TextOverflow.Ellipsis,
                                            color = readerFg,
                                            fontWeight = if (i == chapterIdx) FontWeight.Bold else FontWeight.Normal,
                                            modifier = Modifier.fillMaxWidth()
                                                .height(ReadingTouchMin64)
                                                .background(if (i == chapterIdx) readerSelBg64
                                                    else Color.Transparent)
                                                .clickable { openChapter(i, false) }
                                                .padding(horizontal = ReadingPageSpacing64,
                                                    vertical = ReadingContentSpacing64))
                                    }
                                }
                            }
                        }''')

# 阅读页加载圈/按钮也单色:圈fg,实心钮fg底bg字,回目录fg字
rep("                        CircularProgressIndicator()\n",
    "                        CircularProgressIndicator(color = readerFg)\n", cnt=2)
rep(r'''TextButton(onClick = { job?.cancel(); loading = false; loadingMore = false; error = null; screen = "detail" }) { Text("回目录") }''',
    r'''TextButton(onClick = { job?.cancel(); loading = false; loadingMore = false; error = null; screen = "detail" }) { Text("回目录", color = readerFg) }''', cnt=2)
for _btn in ("重试", "重试加载后续", "继续加载后续"):
    _old = 'Button(onClick = { ' + ("openChapter(chapterIdx, false)" if _btn == "重试" else "retryReaderTail64()") + ' }) { Text("' + _btn + '") }'
    _new = ('Button(onClick = { ' + ("openChapter(chapterIdx, false)" if _btn == "重试" else "retryReaderTail64()") +
            ' }, colors = ButtonDefaults.buttonColors(containerColor = readerFg, contentColor = readerBg)) { Text("' + _btn + '") }')
    rep(_old, _new)

# 进度文案缩短后全书百分比不再显示,删其计算防未用变量
rep(r'''    val bookProgress64 = if (detail == null || detail!!.chapters.isEmpty() || chapterIdx < 0) 0
        else ((chapterIdx * 100 + progress) / detail!!.chapters.size).coerceIn(0, 100)
''', "")

rep(r'''Text(books.size.toString() + "部 · bqquge.org · v18"''',
    r'''Text(books.size.toString() + "部 · bqquge.org · v19"''')

for need19 in ("[64v19]","ReadingMonoColor64","readerMuted64","readerDisabled64",
               "readerLine64","readerSelBg64","SliderDefaults.colors","bqquge.org · v19"):
    if need19 not in cur: die19("产物缺失 "+need19)
# 阅读页工具栏区不许再有主题surface两套颜色(发现/详情页surfaceContainer不在此列,按reader区段查)
_rstart=cur.index('screen == "reader" -> Box')
reader_seg=cur[_rstart:_rstart+cur[_rstart:].index('screen == "detail" ->')]
if "surfaceContainer" in reader_seg: die19("阅读页仍有surfaceContainer两套颜色")
if "colorScheme.surface," in reader_seg: die19("目录抽屉仍主题surface")
if "colorScheme.primary" in reader_seg: die19("阅读页选中态仍主题primary")
if "onSurfaceVariant" in reader_seg: die19("阅读页仍onSurfaceVariant")
if "horizontalScroll" in cur or "bgRowScroll64" in cur: die19("背景行横滑残留")
if cur.count("val paras = remember(content)")!=1: die19("paras定义应只有一处")
if cur.index("val paras = remember(content)") > cur.index("paras.size + 1"): die19("paras定义仍在使用之后")
for m in re.finditer(r"Surface\s*\(", cur):
    seg=cur[m.start():m.start()+600]
    head=seg.split(") {",1)[0]
    if "contentAlignment" in head: die19("Surface仍带contentAlignment: "+head[:80])
if len(re.findall(r"\d\.dp",cur))!=3: die19("dp字面量应只剩token定义3处")
if cur.count("{")!=cur.count("}") or cur.count("(")!=cur.count(")"): die19("括号不平衡")
if any(l.lstrip().startswith("#") for l in cur.splitlines()): die19("Kotlin产物#行")
for l in cur.splitlines():
    if not l.lstrip().startswith("//") and "//" in l and ("}" in l.split("//",1)[1] or ")" in l.split("//",1)[1]): die19("注释吞闭合: "+l[:80])
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v19] OK")
PY64V19

# === 64 v20 书架+历史+更新红点+成人拦截全链路 [64v20] ===
python3 << 'PY64V20'
import pathlib, re, sys
def die20(m): print("[64v20] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die20("缺失ReadingHomeActivity,先跑64v1-v19")
cur=act.read_text(encoding="utf-8")
if "[64v20]" in cur and "ReadingShelfHistory64" in cur:
    print("[64v20] 已应用，跳过"); sys.exit(0)
if "[64v19]" not in cur: die20("前置64v19未应用")
if "[64v20]" in cur or "ReadingShelfHistory64" in cur: die20("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die20("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:80])
    cur=cur.replace(old,new)

rep("[64v18][64v19]", "[64v18][64v19][64v20]")
rep("bqquge.org · v19", "bqquge.org · v20")

# imports
rep("import android.content.Context\n",
    "import android.content.Context\nimport android.content.SharedPreferences\n")
rep("import androidx.compose.material3.Button\n",
    "import androidx.compose.material3.AlertDialog\nimport androidx.compose.material3.Button\n")
rep("import java.net.URLEncoder\n",
    "import java.net.URLEncoder\nimport java.text.SimpleDateFormat\nimport java.util.Calendar\nimport java.util.Date\nimport java.util.Locale\n")
rep("import kotlinx.coroutines.Job\n",
    "import kotlinx.coroutines.Job\nimport kotlinx.coroutines.async\nimport kotlinx.coroutines.awaitAll\n")
rep("import kotlinx.coroutines.launch\n",
    "import kotlinx.coroutines.launch\nimport kotlinx.coroutines.sync.Semaphore\nimport kotlinx.coroutines.sync.withPermit\n")

# 顶层:书架/历史模型+持久化编解码+成人拦截词表与判定+时间格式
rep(r'''private data class Detail64(val title: String, val author: String, val cover: String, val intro: String, val chapters: List<Pair<String, String>>)''',
r'''private data class Detail64(val title: String, val author: String, val cover: String, val intro: String, val chapters: List<Pair<String, String>>)

// [64v20] ReadingShelfHistory64 书架/历史/更新红点/成人拦截
private data class Shelf64(val url: String, val title: String, val author: String, val cover: String,
    val total: Int, val lastRead: Long, val added: Long, val checked: Long, val newChapters: Int)
private data class History64(val url: String, val title: String, val author: String, val cover: String,
    val chapterIdx: Int, val chapterTitle: String, val time: Long)
private data class ShelfCheck64(val url: String, val total: Int, val adult: Boolean, val ok: Boolean)

// 成人拦截多信号:强词直接拦,弱词组合才拦,防误杀正常言情/玄幻
private val AdultStrong64 = listOf(
    "色情", "情色", "淫乱", "淫妻", "淫母", "淫姐", "淫妹", "淫女", "淫荡", "淫水",
    "黄文", "肉文", "高H", "限H", "18禁", "成人小说", "性爱", "做爱", "性交", "口交",
    "肛交", "自慰", "手淫", "乱伦", "强奸", "轮奸", "迷奸", "春药", "催情", "裸聊",
    "援交", "嫖娼", "卖淫", "AV女优", "荡妇", "骚货", "精液", "阴茎", "阴道", "龟头",
    "阴蒂", "调教", "艳情小说", "欲女", "母子乱", "父女乱", "兄妹乱", "姐弟乱")
private val AdultExplicit64 = listOf(
    "性交", "口交", "肛交", "自慰", "手淫", "阴茎", "阴道", "龟头", "阴蒂", "精液",
    "淫水", "做爱", "性爱")
private val AdultWeak64 = listOf(
    "暧昧", "诱惑", "欲望", "激情", "热吻", "缠绵", "同居", "床上", "性感", "美女",
    "校花", "总裁", "宠妻", "娇妻", "少妇", "熟女", "丝袜", "制服", "秘书", "女仆",
    "后宫", "双修", "合欢", "采补", "房中", "春宫", "风月", "香艳", "乳房", "下体")
private fun adultStrongHit64(text: String): Boolean = AdultStrong64.any { text.contains(it) }
private fun adultWeakCount64(text: String): Int = AdultWeak64.count { text.contains(it) }
private fun adultBook64(title: String, author: String): Boolean =
    adultStrongHit64(title) || adultStrongHit64(author) || adultWeakCount64(title) >= 3
private fun adultQuery64(query: String): Boolean =
    adultStrongHit64(query) || adultWeakCount64(query) >= 2
private fun adultChapter64(chapterTitle: String): Boolean =
    adultStrongHit64(chapterTitle) || adultWeakCount64(chapterTitle) >= 3
private fun adultDetail64(d: Detail64): Boolean =
    adultBook64(d.title, d.author) || adultStrongHit64(d.intro) ||
        adultWeakCount64(d.intro) >= 6 || d.chapters.any { adultChapter64(it.first) }
private fun adultContent64(text: String): Boolean =
    AdultExplicit64.count { text.contains(it) } >= 2 ||
        AdultStrong64.count { text.contains(it) } >= 4

private fun cleanField64(s: String): String =
    s.replace("\u0001", " ").replace("\u0002", " ").replace("\n", " ").trim()
private fun encodeShelf64(list: List<Shelf64>): String = list.joinToString("\u0002") { e ->
    listOf(e.url, cleanField64(e.title), cleanField64(e.author), e.cover, e.total.toString(),
        e.lastRead.toString(), e.added.toString(), e.checked.toString(),
        e.newChapters.toString()).joinToString("\u0001")
}
private fun decodeShelf64(raw: String?): List<Shelf64> {
    if (raw.isNullOrEmpty()) return emptyList()
    return try {
        raw.split("\u0002").mapNotNull { rec ->
            val f = rec.split("\u0001")
            if (f.size != 9 || f[0].isEmpty()) null
            else Shelf64(f[0], f[1], f[2], f[3], f[4].toIntOrNull() ?: 0,
                f[5].toLongOrNull() ?: 0L, f[6].toLongOrNull() ?: 0L,
                f[7].toLongOrNull() ?: 0L, f[8].toIntOrNull() ?: 0)
        }.filterNot { adultBook64(it.title, it.author) }
            .sortedWith(compareByDescending<Shelf64> { it.lastRead }.thenByDescending { it.added })
    } catch (e: Exception) { emptyList() }
}
private fun encodeHistory64(list: List<History64>): String = list.joinToString("\u0002") { e ->
    listOf(e.url, cleanField64(e.title), cleanField64(e.author), e.cover,
        e.chapterIdx.toString(), cleanField64(e.chapterTitle),
        e.time.toString()).joinToString("\u0001")
}
private fun decodeHistory64(raw: String?): List<History64> {
    if (raw.isNullOrEmpty()) return emptyList()
    return try {
        raw.split("\u0002").mapNotNull { rec ->
            val f = rec.split("\u0001")
            if (f.size != 7 || f[0].isEmpty()) null
            else History64(f[0], f[1], f[2], f[3], f[4].toIntOrNull() ?: 0, f[5],
                f[6].toLongOrNull() ?: 0L)
        }.filterNot { adultBook64(it.title, it.author) || adultChapter64(it.chapterTitle) }
            .sortedByDescending { it.time }.take(100)
    } catch (e: Exception) { emptyList() }
}
private fun loadShelf64(prefs: SharedPreferences): List<Shelf64> =
    try { decodeShelf64(prefs.getString("shelf64", "")) } catch (e: Exception) { emptyList() }
private fun loadHistory64(prefs: SharedPreferences): List<History64> =
    try { decodeHistory64(prefs.getString("history64", "")) } catch (e: Exception) { emptyList() }
private fun fmtTime64(ts: Long): String {
    if (ts <= 0L) return "未阅读"
    val now = Calendar.getInstance()
    val cal = Calendar.getInstance().apply { timeInMillis = ts }
    val sameDay = now.get(Calendar.YEAR) == cal.get(Calendar.YEAR) &&
        now.get(Calendar.DAY_OF_YEAR) == cal.get(Calendar.DAY_OF_YEAR)
    val fmt = SimpleDateFormat(if (sameDay) "HH:mm" else "MM-dd HH:mm", Locale.CHINA)
    return (if (sameDay) "今天 " else "") + fmt.format(Date(ts))
}''')

# 列表解析全过滤成人书(分类/发现/搜索共用此入口)
rep(r'''        Book64(title, author, cover, abs64(a.attr("href")))
    }.distinctBy { it.url }''',
r'''        Book64(title, author, cover, abs64(a.attr("href")))
    }.distinctBy { it.url }.filterNot { adultBook64(it.title, it.author) } // [64v20] 列表成人拦截''')

# 状态
rep(r'''    var detailFromSearch64 by remember { mutableStateOf(false) } // [64v17] 返回回来源''',
r'''    var detailFromSearch64 by remember { mutableStateOf(false) } // [64v17] 返回回来源
    var shelf64 by remember { mutableStateOf(loadShelf64(prefs)) } // [64v20] 书架,存量成人已过滤
    var history64 by remember { mutableStateOf(loadHistory64(prefs)) } // [64v20] 历史,存量成人已过滤
    var blocked64 by remember { mutableStateOf(false) } // [64v20] 详情成人拦截明说
    var pendingChapter64 by remember { mutableStateOf(-1) } // [64v20] 历史点进直接续读
    var clearHistoryAsk64 by remember { mutableStateOf(false) } // [64v20] 清空历史二次确认
    var shelfChecking64 by remember { mutableStateOf(false) } // [64v20] 更新检查单飞''')

# 书架/历史存取+更新检查函数(插在loadCategory前)
rep(r'''    fun loadCategory(name: String, path: String) {''',
r'''    fun saveShelf64(list: List<Shelf64>) {
        val sorted = list.sortedWith(
            compareByDescending<Shelf64> { it.lastRead }.thenByDescending { it.added })
        shelf64 = sorted
        prefs.edit().putString("shelf64", encodeShelf64(sorted)).apply()
    }
    fun saveHistory64(list: List<History64>) {
        val kept = list.sortedByDescending { it.time }.take(100)
        history64 = kept
        prefs.edit().putString("history64", encodeHistory64(kept)).apply()
    }
    fun toggleShelf64() {
        val d = detail ?: return
        if (shelf64.any { it.url == currentBookUrl }) {
            saveShelf64(shelf64.filterNot { it.url == currentBookUrl })
        } else {
            val now = System.currentTimeMillis()
            saveShelf64(shelf64 + Shelf64(currentBookUrl, d.title, d.author, d.cover,
                d.chapters.size, prefs.getLong("time:" + currentBookUrl, 0L), now, now, 0))
        }
    }
    fun recordHistory64(idx: Int, chTitle: String) {
        val d = detail ?: return
        if (currentBookUrl.isEmpty() || adultBook64(d.title, d.author) ||
            adultChapter64(chTitle)) return
        val now = System.currentTimeMillis()
        saveHistory64(listOf(History64(currentBookUrl, d.title, d.author, d.cover,
            idx, chTitle, now)) + history64.filterNot { it.url == currentBookUrl })
        if (shelf64.any { it.url == currentBookUrl }) {
            saveShelf64(shelf64.map {
                if (it.url == currentBookUrl) it.copy(lastRead = now, total = d.chapters.size)
                else it
            })
        }
    }
    // [64v20] 书架更新检查:同书6小时节流,并发上限3,失败静默不假报,章数变多才标更新
    fun checkShelfUpdates64() {
        if (shelfChecking64) return
        val now = System.currentTimeMillis()
        val due = shelf64.filter { now - it.checked >= 6L * 60L * 60L * 1000L }
        if (due.isEmpty()) return
        shelfChecking64 = true
        scope.launch {
            try {
                val sem = Semaphore(3)
                val results = due.map { entry ->
                    async {
                        sem.withPermit {
                            try {
                                val d = parseDetail64(fetch64(entry.url))
                                ensureActive()
                                if (adultDetail64(d)) ShelfCheck64(entry.url, 0, true, true)
                                else ShelfCheck64(entry.url, d.chapters.size, false, true)
                            } catch (e: CancellationException) { throw e }
                            catch (e: Exception) { ShelfCheck64(entry.url, 0, false, false) }
                        }
                    }
                }.awaitAll()
                ensureActive()
                val byUrl = results.associateBy { it.url }
                val doneAt = System.currentTimeMillis()
                saveShelf64(shelf64.mapNotNull { entry ->
                    val r = byUrl[entry.url] ?: return@mapNotNull entry
                    when {
                        r.adult -> null
                        r.ok -> {
                            val baseline = entry.total - entry.newChapters
                            val fresh = if (baseline > 0) (r.total - baseline).coerceAtLeast(0) else 0
                            entry.copy(total = r.total, checked = doneAt, newChapters = fresh)
                        }
                        else -> entry.copy(checked = doneAt - 5L * 60L * 60L * 1000L)
                    }
                })
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { }
            shelfChecking64 = false
        }
    }
    fun loadCategory(name: String, path: String) {''')

# 进书架触发节流检查;存量清理落盘
rep(r'''    LaunchedEffect(Unit) { loadHome() }''',
r'''    LaunchedEffect(Unit) {
        saveShelf64(shelf64); saveHistory64(history64) // [64v20] 存量成人过滤后落盘清理
        loadHome()
    }
    LaunchedEffect(tab, screen) {
        if (tab == 0 && screen == "home") checkShelfUpdates64()
    }
    LaunchedEffect(detail, pendingChapter64, screen) {
        val d = detail
        if (d != null && pendingChapter64 >= 0 && screen == "detail" && !loading) {
            val target = pendingChapter64.coerceIn(0, (d.chapters.size - 1).coerceAtLeast(0))
            pendingChapter64 = -1
            if (d.chapters.isNotEmpty()) openChapter(target, false)
        }
    }''')

# 搜索词成人直接拦截明说
rep(r'''    fun search() {
        if (query.isBlank()) return''',
r'''    fun search() {
        if (query.isBlank()) return
        if (adultQuery64(query.trim())) {
            books = emptyList(); loading = false; screen = "home"; searching = true
            comic = false; tab = 1; error = "搜索词已被拦截，换个书名试试"
            return
        }''')

# openBook:成人预检+清更新标记+详情拦截
rep(r'''    fun openBook(book: Book64) {
        currentBookUrl = book.url; currentBook64 = book; detailFromSearch64 = searching''',
r'''    fun openBook(book: Book64) {
        currentBookUrl = book.url; currentBook64 = book; detailFromSearch64 = searching
        blocked64 = false
        if (shelf64.any { it.url == book.url && it.newChapters > 0 }) {
            saveShelf64(shelf64.map {
                if (it.url == book.url) it.copy(newChapters = 0) else it
            })
        }
        if (adultBook64(book.title, book.author)) {
            detail = null; loading = false; error = null; blocked64 = true
            pendingChapter64 = -1; screen = "detail"
            return
        }''')
rep(r'''                val d = parseDetail64(fetch64(book.url))
                ensureActive() // [64v17] 旧详情晚返回不回写
                detail = d''',
r'''                val d = parseDetail64(fetch64(book.url))
                ensureActive() // [64v17] 旧详情晚返回不回写
                if (adultDetail64(d)) {
                    detail = null; blocked64 = true; pendingChapter64 = -1
                    saveShelf64(shelf64.filterNot { it.url == book.url })
                    saveHistory64(history64.filterNot { it.url == book.url })
                } else detail = d''')

# openChapter:章名拦截+正文拦截+记历史
rep(r'''    fun openChapter(idx: Int, append: Boolean) {
        val d = detail ?: return
        val ch = d.chapters.getOrNull(idx) ?: return''',
r'''    fun openChapter(idx: Int, append: Boolean) {
        val d = detail ?: return
        val ch = d.chapters.getOrNull(idx) ?: return
        if (adultChapter64(ch.first)) {
            chapterIdx = idx; chapterTitle = ch.first; content = ""; chapterText64 = ""
            loading = false; error = "内容已被拦截"; screen = "reader"
            tocOn = false; setOn = false; barsOn = true
            return
        }''')
rep(r'''                val cached = chapterCache64[idx]
                if (cached != null) {''',
r'''                val cached = chapterCache64[idx]
                if (cached != null && adultContent64(cached)) {
                    chapterCache64 = chapterCache64 - idx
                    content = ""; chapterText64 = ""; error = "内容已被拦截"
                } else if (cached != null) {''')
rep(r'''                        val (text, next) = parseContent64(fetch64(url))
                        ensureActive()''',
r'''                        val (text, next) = parseContent64(fetch64(url))
                        ensureActive()
                        if (adultContent64(text)) error("内容已被拦截")''')
rep(r'''            catch (e: Exception) {
                if (append) appending64 = false
                if (content.isBlank()) error = "正文加载失败：" + (e.message ?: "网络错误")''',
r'''            catch (e: Exception) {
                if (append) appending64 = false
                if (e.message == "内容已被拦截") {
                    content = ""; chapterText64 = ""; error = "内容已被拦截"
                }
                else if (content.isBlank()) error = "正文加载失败：" + (e.message ?: "网络错误")''')
rep(r'''                loading = false
                if (append) appending64 = false
                // [64v17] 加载成功后再写章节;append时可见的还是上一章,不提前写新章''',
r'''                loading = false
                if (append) appending64 = false
                if (error == null && content.isNotBlank()) recordHistory64(idx, ch.first)
                // [64v17] 加载成功后再写章节;append时可见的还是上一章,不提前写新章''')

# 详情页:拦截明说+加入书架开关
rep(r'''                screen == "detail" -> {
                    val d = detail
                    if (d == null) Text("无数据", modifier = Modifier.align(Alignment.Center))''',
r'''                screen == "detail" -> {
                    val d = detail
                    if (blocked64) Column(modifier = Modifier.align(Alignment.Center)
                        .padding(ReadingErrorSpacing64),
                        horizontalAlignment = Alignment.CenterHorizontally) {
                        Text("内容已被拦截", style = MaterialTheme.typography.titleMedium)
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Text("这本书命中成人内容拦截规则，不显示封面和简介",
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Button(onClick = {
                            blocked64 = false; screen = "home"; searching = detailFromSearch64
                        }) { Text("返回") }
                    }
                    else if (d == null) Text("无数据", modifier = Modifier.align(Alignment.Center))''')
rep(r'''                                OutlinedButton(
                                    onClick = { if (d.chapters.isNotEmpty()) openChapter(d.chapters.lastIndex, false) },
                                    enabled = d.chapters.isNotEmpty()) { Text("最新章") }
                            }''',
r'''                                OutlinedButton(
                                    onClick = { if (d.chapters.isNotEmpty()) openChapter(d.chapters.lastIndex, false) },
                                    enabled = d.chapters.isNotEmpty()) { Text("最新章") }
                            }
                            Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                            OutlinedButton(onClick = { toggleShelf64() },
                                modifier = Modifier.fillMaxWidth().height(ReadingTouchMin64)) {
                                Text(if (shelf64.any { it.url == currentBookUrl })
                                    "已在书架 · 点击移出" else "加入书架")
                            }''')

# 书架/历史 tab真列表替换空态
old_tab = r'''                tab != 1 -> Column(modifier = Modifier.align(Alignment.Center),
                    horizontalAlignment = Alignment.CenterHorizontally) {
                    Icon(if (tab == 0) Icons.Filled.Book else Icons.Filled.History,
                        contentDescription = null, modifier = Modifier.size(ReadingTouchMin64),
                        tint = MaterialTheme.colorScheme.onSurfaceVariant)
                    Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                    Text(if (tab == 0) "书架还是空的" else "还没有阅读历史",
                        color = MaterialTheme.colorScheme.onSurfaceVariant)
                }'''
new_tab = r'''                tab == 0 -> Column(modifier = Modifier.fillMaxSize()) {
                    Row(verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier.fillMaxWidth()
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingContentSpacing64)) {
                        Text("书架", style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                        Text(shelf64.size.toString() + "本" +
                            if (shelfChecking64) " · 检查更新中" else "",
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall)
                    }
                    if (shelf64.isEmpty()) Column(modifier = Modifier.fillMaxSize(),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Center) {
                        Icon(Icons.Filled.Book, contentDescription = null,
                            modifier = Modifier.size(ReadingTouchMin64),
                            tint = MaterialTheme.colorScheme.onSurfaceVariant)
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Text("书架还是空的，去发现页挑一本加入",
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                    } else LazyColumn(modifier = Modifier.fillMaxSize()
                        .padding(horizontal = ReadingPageSpacing64)) {
                        items(shelf64, key = { it.url }) { entry ->
                            val readIdx = prefs.getInt("chapter:" + entry.url, -1)
                            Row(verticalAlignment = Alignment.CenterVertically,
                                modifier = Modifier.fillMaxWidth()
                                    .clickable {
                                        openBook(Book64(entry.title, entry.author,
                                            entry.cover, entry.url))
                                    }
                                    .padding(vertical = ReadingContentSpacing64)) {
                                AsyncImage(model = entry.cover, contentDescription = entry.title,
                                    modifier = Modifier.width(ReadingThumbWidth64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64))
                                        .background(MaterialTheme.colorScheme.surfaceContainerHigh),
                                    contentScale = ContentScale.Crop)
                                Column(modifier = Modifier.weight(1f)
                                    .padding(start = ReadingContentSpacing64)) {
                                    Row(verticalAlignment = Alignment.CenterVertically) {
                                        Text(entry.title, maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                            style = MaterialTheme.typography.titleSmall,
                                            modifier = Modifier.weight(1f, fill = false))
                                        if (entry.newChapters > 0) {
                                            Spacer(modifier = Modifier.width(ReadingCompactSpacing64))
                                            Box(modifier = Modifier
                                                .size(ReadingBaseSpacing64 * 2)
                                                .clip(CircleShape)
                                                .background(MaterialTheme.colorScheme.error))
                                            Text(" 更新" + entry.newChapters + "章",
                                                color = MaterialTheme.colorScheme.error,
                                                style = MaterialTheme.typography.bodySmall)
                                        }
                                    }
                                    Text(entry.author, maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                    Text((if (readIdx >= 0) "读到第" + (readIdx + 1) + "章"
                                        else "未开始") + " · 共" + entry.total + "章 · " +
                                        fmtTime64(entry.lastRead),
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                }
                                TextButton(onClick = {
                                    saveShelf64(shelf64.filterNot { it.url == entry.url })
                                }, modifier = Modifier.height(ReadingTouchMin64)) {
                                    Text("移出")
                                }
                            }
                            HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                        }
                    }
                }
                tab == 2 -> Column(modifier = Modifier.fillMaxSize()) {
                    Row(verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier.fillMaxWidth()
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingContentSpacing64)) {
                        Text("历史", style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                        if (history64.isNotEmpty()) TextButton(
                            onClick = { clearHistoryAsk64 = true },
                            modifier = Modifier.height(ReadingTouchMin64)) { Text("清空") }
                    }
                    if (history64.isEmpty()) Column(modifier = Modifier.fillMaxSize(),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Center) {
                        Icon(Icons.Filled.History, contentDescription = null,
                            modifier = Modifier.size(ReadingTouchMin64),
                            tint = MaterialTheme.colorScheme.onSurfaceVariant)
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Text("还没有阅读历史，打开一章就会记在这里",
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                    } else LazyColumn(modifier = Modifier.fillMaxSize()
                        .padding(horizontal = ReadingPageSpacing64)) {
                        items(history64, key = { it.url + ":" + it.time }) { entry ->
                            Row(verticalAlignment = Alignment.CenterVertically,
                                modifier = Modifier.fillMaxWidth()
                                    .clickable {
                                        pendingChapter64 = entry.chapterIdx
                                        openBook(Book64(entry.title, entry.author,
                                            entry.cover, entry.url))
                                    }
                                    .padding(vertical = ReadingContentSpacing64)) {
                                AsyncImage(model = entry.cover, contentDescription = entry.title,
                                    modifier = Modifier.width(ReadingThumbWidth64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64))
                                        .background(MaterialTheme.colorScheme.surfaceContainerHigh),
                                    contentScale = ContentScale.Crop)
                                Column(modifier = Modifier.weight(1f)
                                    .padding(start = ReadingContentSpacing64)) {
                                    Text(entry.title, maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                        style = MaterialTheme.typography.titleSmall)
                                    Text(entry.chapterTitle, maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                    Text(fmtTime64(entry.time),
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                }
                                TextButton(onClick = {
                                    saveHistory64(history64.filterNot { it.url == entry.url })
                                }, modifier = Modifier.height(ReadingTouchMin64)) {
                                    Text("删除")
                                }
                            }
                            HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                        }
                    }
                    if (clearHistoryAsk64) AlertDialog(
                        onDismissRequest = { clearHistoryAsk64 = false },
                        title = { Text("清空阅读历史") },
                        text = { Text("只删历史记录，书架和阅读进度不受影响。确定清空？") },
                        confirmButton = {
                            TextButton(onClick = {
                                saveHistory64(emptyList()); clearHistoryAsk64 = false
                            }) { Text("清空") }
                        },
                        dismissButton = {
                            TextButton(onClick = { clearHistoryAsk64 = false }) { Text("取消") }
                        })
                }'''
rep(old_tab, new_tab)

# 书架tab更新红点
rep(r'''                    NavigationBarItem(selected = tab == i, onClick = { tab = i },
                        icon = { Icon(icon, contentDescription = label) },''',
r'''                    NavigationBarItem(selected = tab == i, onClick = { tab = i },
                        icon = {
                            Box {
                                Icon(icon, contentDescription = label)
                                if (i == 0 && shelf64.any { it.newChapters > 0 }) Box(
                                    modifier = Modifier.align(Alignment.TopEnd)
                                        .size(ReadingBaseSpacing64 * 2).clip(CircleShape)
                                        .background(MaterialTheme.colorScheme.error))
                            }
                        },''')


rep(r'''                    pruneProgress64(currentBookUrl)
                }
                preloadNext64(idx)''',
r'''                    pruneProgress64(currentBookUrl)
                }
                if (error == null) preloadNext64(idx)''')
rep(r'''            if (it == keepUrl) Long.MAX_VALUE else prefs.getLong("time:" + it, 0L)''',
r'''            if (it == keepUrl || shelf64.any { s -> s.url == it }) Long.MAX_VALUE
            else prefs.getLong("time:" + it, 0L)''')

# 断言
for need20 in ("[64v20]","ReadingShelfHistory64","adultBook64","adultDetail64","adultContent64",
               "checkShelfUpdates64","toggleShelf64","recordHistory64","内容已被拦截",
               "已在书架","清空阅读历史","bqquge.org · v20"):
    if need20 not in cur: die20("终态缺失:"+need20)
if cur.count("private data class Shelf64")!=1: die20("Shelf64定义不唯一")
if cur.count("contentAlignment")>2: die20("contentAlignment只许Box内2处")
if re.search(r"(?m)^\s*#", cur): die20("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals)>3: die20("dp字面量超token定义:"+str(dp_literals))
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v20] OK")
PY64V20

# === 64 v21 自检修复:pending残留/append拦截态/详情收窄/词表分级 [64v21] ===
python3 << 'PY64V21'
import pathlib, re, sys
def die21(m): print("[64v21] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die21("缺失ReadingHomeActivity,先跑64v1-v20")
cur=act.read_text(encoding="utf-8")
if "[64v21]" in cur and "ReadingAuditFix21" in cur:
    print("[64v21] 已应用，跳过"); sys.exit(0)
if "[64v20]" not in cur: die21("前置64v20未应用")
if "[64v21]" in cur or "ReadingAuditFix21" in cur: die21("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die21("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:80])
    cur=cur.replace(old,new)

rep("[64v19][64v20]", "[64v19][64v20][64v21]")
rep("bqquge.org · v20", "bqquge.org · v21")

# ---- 词表:归一化(大小写/空格)+繁体同义词+语境词降弱词 ----
rep(r'''private val AdultStrong64 = listOf(''',
r'''// [64v21] ReadingAuditFix21 匹配归一化:小写+去空格,高h/18 禁等变体同拦
private fun normAdult64(text: String): String =
    text.lowercase().replace(Regex("[\\s　]+"), "")
private val AdultStrong64 = listOf(''')
rep(r'''    "黄文", "肉文", "高H", "限H", "18禁", "成人小说", "性爱", "做爱", "性交", "口交",
    "肛交", "自慰", "手淫", "乱伦", "强奸", "轮奸", "迷奸", "春药", "催情", "裸聊",
    "援交", "嫖娼", "卖淫", "AV女优", "荡妇", "骚货", "精液", "阴茎", "阴道", "龟头",
    "阴蒂", "调教", "艳情小说", "欲女", "母子乱", "父女乱", "兄妹乱", "姐弟乱")''',
r'''    "黄文", "肉文", "高H", "限H", "18禁", "成人小说", "性爱", "做爱", "性交", "口交",
    "肛交", "自慰", "手淫", "乱伦", "轮奸", "迷奸", "春药", "催情", "裸聊",
    "援交", "嫖娼", "卖淫", "AV女优", "荡妇", "骚货", "精液", "阴茎", "阴道", "龟头",
    "阴蒂", "艳情小说", "母子乱", "父女乱", "兄妹乱", "姐弟乱",
    "淫亂", "亂倫", "輪姦", "迷姦", "春藥", "賣淫", "蕩婦", "騷貨", "陰莖", "陰道",
    "龜頭", "陰蒂", "艷情小說", "成人小說", "性愛", "做愛", "母子亂", "父女亂",
    "兄妹亂", "姐弟亂", "床戏", "床戲", "成人片", "黄片", "黃片", "里番", "工口", "H漫")''')
rep(r'''    "后宫", "双修", "合欢", "采补", "房中", "春宫", "风月", "香艳", "乳房", "下体")''',
r'''    "后宫", "双修", "合欢", "采补", "房中", "春宫", "风月", "香艳", "乳房", "下体",
    "调教", "欲女", "强奸", "調教", "慾女", "強姦", "透视", "透視", "情欲", "情慾",
    "肉欲", "肉慾", "艳遇", "艷遇", "偷情")''')
rep(r'''private fun adultStrongHit64(text: String): Boolean = AdultStrong64.any { text.contains(it) }
private fun adultWeakCount64(text: String): Int = AdultWeak64.count { text.contains(it) }''',
r'''private val AdultStrongNorm64 = AdultStrong64.map { normAdult64(it) }
private val AdultWeakNorm64 = AdultWeak64.map { normAdult64(it) }
private val AdultExplicitNorm64 = AdultExplicit64.map { normAdult64(it) }
private fun adultStrongHit64(text: String): Boolean {
    val n = normAdult64(text); return AdultStrongNorm64.any { n.contains(it) }
}
private fun adultWeakCount64(text: String): Int {
    val n = normAdult64(text); return AdultWeakNorm64.count { n.contains(it) }
}''')
# 详情收窄:只看书名/作者/简介组合,章名只拦该章,不整书拦
rep(r'''private fun adultDetail64(d: Detail64): Boolean =
    adultBook64(d.title, d.author) || adultStrongHit64(d.intro) ||
        adultWeakCount64(d.intro) >= 6 || d.chapters.any { adultChapter64(it.first) }
private fun adultContent64(text: String): Boolean =
    AdultExplicit64.count { text.contains(it) } >= 2 ||
        AdultStrong64.count { text.contains(it) } >= 4''',
r'''private fun adultDetail64(d: Detail64): Boolean =
    adultBook64(d.title, d.author) || adultWeakCount64(d.intro) >= 6 ||
        (adultStrongHit64(d.intro) && adultWeakCount64(d.intro) >= 3)
private fun adultContent64(text: String): Boolean {
    val n = normAdult64(text)
    return AdultExplicitNorm64.count { n.contains(it) } >= 2 ||
        AdultStrongNorm64.count { n.contains(it) } >= 4
}''')

# ---- 解码去重防撞key;历史不因章名静默删(行内掩码显示) ----
rep(r'''        }.filterNot { adultBook64(it.title, it.author) }
            .sortedWith(compareByDescending<Shelf64> { it.lastRead }.thenByDescending { it.added })''',
r'''        }.filterNot { adultBook64(it.title, it.author) }.distinctBy { it.url }
            .sortedWith(compareByDescending<Shelf64> { it.lastRead }.thenByDescending { it.added })''')
rep(r'''        }.filterNot { adultBook64(it.title, it.author) || adultChapter64(it.chapterTitle) }
            .sortedByDescending { it.time }.take(100)''',
r'''        }.filterNot { adultBook64(it.title, it.author) }
            .sortedByDescending { it.time }.distinctBy { it.url }.take(100)''')

# ---- 状态:pending带书URL+append拦截态 ----
rep(r'''    var pendingChapter64 by remember { mutableStateOf(-1) } // [64v20] 历史点进直接续读''',
r'''    var pendingChapter64 by remember { mutableStateOf(-1) } // [64v20] 历史点进直接续读
    var pendingUrl64 by remember { mutableStateOf("") } // [64v21] pending带书URL校验,防残留跳别书
    var readerBlocked64 by remember { mutableStateOf<String?>(null) } // [64v21] append拦截可见提示态
    var readerBlockedIdx64 by remember { mutableStateOf(-1) } // [64v21] 已拦章防自动续章反复触发''')

# ---- 进度清理:书架保护集不计入50上限 ----
rep(r'''        if (urls.size <= 50) return
        val sorted = urls.sortedByDescending {
            if (it == keepUrl || shelf64.any { s -> s.url == it }) Long.MAX_VALUE
            else prefs.getLong("time:" + it, 0L)
        }
        val ed = prefs.edit()
        sorted.drop(50).forEach {''',
r'''        val protected64 = shelf64.map { it.url }.toSet() + keepUrl
        val others = urls.filterNot { it in protected64 }
            .sortedByDescending { prefs.getLong("time:" + it, 0L) }
        if (others.size <= 50) return
        val ed = prefs.edit()
        others.drop(50).forEach {''')

# ---- 更新检查标志finally复位 ----
rep(r'''            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { }
            shelfChecking64 = false''',
r'''            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { }
            finally { shelfChecking64 = false }''')

# ---- pending清理:切分类/搜索/返回 ----
rep(r'''    fun loadCategory(name: String, path: String) {
        catName = name;''',
r'''    fun loadCategory(name: String, path: String) {
        pendingChapter64 = -1; pendingUrl64 = ""
        catName = name;''')
rep(r'''        if (adultQuery64(query.trim())) {
            books = emptyList(); loading = false; screen = "home"; searching = true''',
r'''        if (adultQuery64(query.trim())) {
            job?.cancel(); loadingMore = false
            pendingChapter64 = -1; pendingUrl64 = ""
            books = emptyList(); loading = false; screen = "home"; searching = true''')
rep(r'''        loading = true; error = null; screen = "home"; searching = true; comic = false; tab = 1
        job?.cancel(); loadingMore = false''',
r'''        pendingChapter64 = -1; pendingUrl64 = ""
        loading = true; error = null; screen = "home"; searching = true; comic = false; tab = 1
        job?.cancel(); loadingMore = false''')

# ---- openBook:入口清pending,拦截取消旧Job且只移书架不删历史,失败清pending ----
rep(r'''    fun openBook(book: Book64) {
        currentBookUrl = book.url; currentBook64 = book; detailFromSearch64 = searching''',
r'''    fun openBook(book: Book64) {
        pendingChapter64 = -1; pendingUrl64 = ""
        currentBookUrl = book.url; currentBook64 = book; detailFromSearch64 = searching''')
rep(r'''        if (adultBook64(book.title, book.author)) {
            detail = null; loading = false; error = null; blocked64 = true
            pendingChapter64 = -1; screen = "detail"
            return
        }''',
r'''        if (adultBook64(book.title, book.author)) {
            job?.cancel(); loadingMore = false
            saveShelf64(shelf64.filterNot { it.url == book.url })
            detail = null; loading = false; error = null; blocked64 = true
            screen = "detail"
            return
        }''')
rep(r'''                if (adultDetail64(d)) {
                    detail = null; blocked64 = true; pendingChapter64 = -1
                    saveShelf64(shelf64.filterNot { it.url == book.url })
                    saveHistory64(history64.filterNot { it.url == book.url })
                } else detail = d''',
r'''                if (adultDetail64(d)) {
                    detail = null; blocked64 = true
                    saveShelf64(shelf64.filterNot { it.url == book.url })
                } else detail = d''')
rep(r'''            catch (e: Exception) { error = "详情加载失败：" + (e.message ?: "网络错误") }''',
r'''            catch (e: Exception) {
                pendingChapter64 = -1; pendingUrl64 = ""
                error = "详情加载失败：" + (e.message ?: "网络错误")
            }''')

# ---- 预载查成人:章名先拦,内容命中不入缓存 ----
rep(r'''        val nCh = d.chapters.getOrNull(nIdx) ?: return
        if (chapterCache64[nIdx] != null) return''',
r'''        val nCh = d.chapters.getOrNull(nIdx) ?: return
        if (adultChapter64(nCh.first)) return
        if (chapterCache64[nIdx] != null) return''')
rep(r'''                val (t, nx) = parseContent64(fetch64(u))
                currentCoroutineContext().ensureActive()''',
r'''                val (t, nx) = parseContent64(fetch64(u))
                currentCoroutineContext().ensureActive()
                if (adultContent64(t)) return''')

# ---- openChapter:append/手动下一章拦截统一态,不推进不清已读 ----
rep(r'''    fun openChapter(idx: Int, append: Boolean) {
        val d = detail ?: return
        val ch = d.chapters.getOrNull(idx) ?: return
        if (adultChapter64(ch.first)) {
            chapterIdx = idx; chapterTitle = ch.first; content = ""; chapterText64 = ""
            loading = false; error = "内容已被拦截"; screen = "reader"
            tocOn = false; setOn = false; barsOn = true
            return
        }
        if (append && appending64) return // [64v17] 续章单飞防重入''',
r'''    fun openChapter(idx: Int, append: Boolean) {
        val d = detail ?: return
        val ch = d.chapters.getOrNull(idx) ?: return
        if (append && appending64) return // [64v17] 续章单飞防重入
        val prevContent64 = content; val prevChapterIdx64 = chapterIdx
        val prevTitle64 = chapterTitle; val prevStarts64 = chapterStarts64
        val prevBase64 = appendBaseParas64; val prevText64 = chapterText64
        if (adultChapter64(ch.first)) {
            job?.cancel(); loading = false; loadingMore = false; appending64 = false
            tocOn = false; setOn = false; screen = "reader"; barsOn = true
            readerBlockedIdx64 = idx; readerScrolled64 = false
            if (prevContent64.isNotBlank()) {
                readerBlocked64 = "下一章内容已被拦截，已停在本章"; error = null
            } else {
                chapterIdx = idx; chapterTitle = ch.first; content = ""; chapterText64 = ""
                error = "内容已被拦截"; readerBlocked64 = null
            }
            return
        }
        readerBlocked64 = null; readerBlockedIdx64 = -1''')
rep(r'''                if (cached != null && adultContent64(cached)) {
                    chapterCache64 = chapterCache64 - idx
                    content = ""; chapterText64 = ""; error = "内容已被拦截"
                } else if (cached != null) {''',
r'''                if (cached != null && adultContent64(cached)) {
                    chapterCache64 = chapterCache64 - idx
                    if (prevContent64.isNotBlank()) {
                        content = prevContent64; chapterIdx = prevChapterIdx64
                        chapterTitle = prevTitle64; chapterStarts64 = prevStarts64
                        appendBaseParas64 = prevBase64; chapterText64 = prevText64
                        readerBlocked64 = "下一章内容已被拦截，已停在本章"
                        readerBlockedIdx64 = idx; readerScrolled64 = false
                        error = null; nextPage = null; readerTruncated64 = false
                    } else { content = ""; chapterText64 = ""; error = "内容已被拦截" }
                } else if (cached != null) {''')
rep(r'''                if (error == null && content.isNotBlank()) recordHistory64(idx, ch.first)''',
r'''                if (error == null && readerBlocked64 == null && content.isNotBlank())
                    recordHistory64(idx, ch.first)''')
rep(r'''                if (!append && currentBookUrl.isNotEmpty() && error == null) {''',
r'''                if (!append && currentBookUrl.isNotEmpty() && error == null &&
                    readerBlocked64 == null) {''')
rep(r'''                if (error == null) preloadNext64(idx)''',
r'''                if (error == null && readerBlocked64 == null) preloadNext64(idx)''')
rep(r'''                if (e.message == "内容已被拦截") {
                    content = ""; chapterText64 = ""; error = "内容已被拦截"
                }''',
r'''                if (e.message == "内容已被拦截") {
                    if (prevContent64.isNotBlank()) {
                        content = prevContent64; chapterIdx = prevChapterIdx64
                        chapterTitle = prevTitle64; chapterStarts64 = prevStarts64
                        appendBaseParas64 = prevBase64; chapterText64 = prevText64
                        readerBlocked64 = "下一章内容已被拦截，已停在本章"
                        readerBlockedIdx64 = idx; readerScrolled64 = false
                        error = null; nextPage = null; readerTruncated64 = false
                    } else { content = ""; chapterText64 = ""; error = "内容已被拦截" }
                }''')

# ---- 尾部重试:visited跨批真防环+每页查成人不入缓存 ----
rep(r'''            try {
                var url: String? = start
                val visited = HashSet<String>()
                while (url != null && visited.add(url)) {
                    val (text, next) = parseContent64(fetch64(url))
                    ensureActive()
                    if (text.isNotBlank()) {
                        content = content + "\n\n" + text
                        chapterText64 = if (chapterText64.isEmpty()) text
                            else chapterText64 + "\n\n" + text
                    }
                    nextPage = next; url = next
                    if (visited.size >= 30) break
                }
                readerVisited64 = visited
                if (url != null) readerTruncated64 = true
                loading = false
                // [64v17] 尾部补齐成功入缓存并预载下一章;仍截断不入缓存
                if (url == null && chapterText64.isNotBlank() && chapterIdx >= 0) {
                    chapterCache64 = cachePut64(chapterCache64, chapterIdx, chapterText64, chapterIdx)
                    preloadNext64(chapterIdx)
                }
            } catch (e: CancellationException) { throw e }''',
r'''            try {
                var url: String? = start
                val visited = HashSet(readerVisited64)
                var blockedTail64 = false
                while (url != null && url !in visited && visited.size < 30) {
                    visited.add(url)
                    val (text, next) = parseContent64(fetch64(url))
                    ensureActive()
                    if (adultContent64(text)) { blockedTail64 = true; break }
                    if (text.isNotBlank()) {
                        content = content + "\n\n" + text
                        chapterText64 = if (chapterText64.isEmpty()) text
                            else chapterText64 + "\n\n" + text
                    }
                    nextPage = next; url = next
                }
                readerVisited64 = visited
                loading = false
                when {
                    blockedTail64 -> {
                        readerBlocked64 = "本章后续内容已被拦截"
                        readerBlockedIdx64 = chapterIdx; readerScrolled64 = false
                        readerTruncated64 = false; nextPage = url
                    }
                    url != null && url in visited -> {
                        readerTailError = "分页链异常，已停止加载后续"
                        readerTruncated64 = false; nextPage = null
                    }
                    url != null -> readerTruncated64 = true
                    chapterText64.isNotBlank() && chapterIdx >= 0 -> {
                        chapterCache64 = cachePut64(chapterCache64, chapterIdx,
                            chapterText64, chapterIdx)
                        preloadNext64(chapterIdx)
                    }
                }
            } catch (e: CancellationException) { throw e }''')

# ---- pending effect带URL校验 ----
rep(r'''    LaunchedEffect(detail, pendingChapter64, screen) {
        val d = detail
        if (d != null && pendingChapter64 >= 0 && screen == "detail" && !loading) {
            val target = pendingChapter64.coerceIn(0, (d.chapters.size - 1).coerceAtLeast(0))
            pendingChapter64 = -1
            if (d.chapters.isNotEmpty()) openChapter(target, false)
        }
    }''',
r'''    LaunchedEffect(detail, pendingChapter64, pendingUrl64, currentBookUrl, screen) {
        val d = detail
        if (d != null && pendingChapter64 >= 0 && pendingUrl64 == currentBookUrl &&
            screen == "detail" && !loading) {
            val target = pendingChapter64.coerceIn(0, (d.chapters.size - 1).coerceAtLeast(0))
            pendingChapter64 = -1; pendingUrl64 = ""
            if (d.chapters.isNotEmpty()) openChapter(target, false)
        }
    }''')

# ---- 自动续章不跳过已拦章 ----
rep(r'''    LaunchedEffect(readerState, paras.size, loading, screen, chapterIdx, readerTailError,
        readerTruncated64, appending64) {''',
r'''    LaunchedEffect(readerState, paras.size, loading, screen, chapterIdx, readerTailError,
        readerTruncated64, appending64, readerBlocked64, readerBlockedIdx64) {''')
rep(r'''            if (screen == "reader" && !loading && !appending64 && readerTailError == null &&
                !readerTruncated64 && d != null && paras.size >= 8 && readerScrolled64 &&''',
r'''            if (screen == "reader" && !loading && !appending64 && readerTailError == null &&
                readerBlocked64 == null && chapterIdx + 1 != readerBlockedIdx64 &&
                !readerTruncated64 && d != null && paras.size >= 8 && readerScrolled64 &&''')

# ---- 返回清pending(BackHandler/顶栏/拦截页返回) ----
rep(r'''            screen == "detail" -> {
                job?.cancel(); loading = false; loadingMore = false; error = null
                screen = "home"; searching = detailFromSearch64
            }''',
r'''            screen == "detail" -> {
                job?.cancel(); loading = false; loadingMore = false; error = null
                pendingChapter64 = -1; pendingUrl64 = ""
                screen = "home"; searching = detailFromSearch64
            }''')
rep(r'''                if (screen != "home") IconButton(onClick = {
                    job?.cancel(); loading = false; loadingMore = false; error = null
                    screen = "home"; searching = detailFromSearch64
                }) {''',
r'''                if (screen != "home") IconButton(onClick = {
                    job?.cancel(); loading = false; loadingMore = false; error = null
                    pendingChapter64 = -1; pendingUrl64 = ""
                    screen = "home"; searching = detailFromSearch64
                }) {''')
rep(r'''                        Text("这本书命中成人内容拦截规则，不显示封面和简介",''',
r'''                        Text("这本书命中成人内容拦截规则，不显示封面和简介；已从书架移除，历史记录保留，可在历史页删除",''')
rep(r'''                        Button(onClick = {
                            blocked64 = false; screen = "home"; searching = detailFromSearch64
                        }) { Text("返回") }''',
r'''                        Button(onClick = {
                            blocked64 = false; pendingChapter64 = -1; pendingUrl64 = ""
                            screen = "home"; searching = detailFromSearch64
                        }) { Text("返回") }''')

# ---- 阅读页拦截横幅+尾部提示 ----
rep(r'''                            when {
                                readerTailError != null -> Column(''',
r'''                            when {
                                readerBlocked64 != null -> Text(readerBlocked64 ?: "",
                                    color = readerError64,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                                readerTailError != null -> Column(''')
rep(r'''                    AnimatedVisibility(visible = barsOn,''',
r'''                    if (readerBlocked64 != null) Surface(color = readerBg,
                        contentColor = readerFg,
                        modifier = Modifier.align(Alignment.BottomCenter).fillMaxWidth()
                            .padding(start = ReadingPageSpacing64, end = ReadingPageSpacing64,
                                bottom = ReadingTouchMin64 + ReadingPageSpacing64)) {
                        Row(verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.padding(horizontal = ReadingContentSpacing64)) {
                            Text(readerBlocked64 ?: "", color = readerError64,
                                modifier = Modifier.weight(1f))
                            TextButton(onClick = { readerBlocked64 = null },
                                modifier = Modifier.height(ReadingTouchMin64)) {
                                Text("知道了", color = readerFg)
                            }
                        }
                    }
                    AnimatedVisibility(visible = barsOn,''')

# ---- 书架行长书名不挤更新标记 ----
rep(r'''                                            modifier = Modifier.weight(1f, fill = false))''',
r'''                                            modifier = Modifier.weight(1f))''')
rep(r'''                                            Text(" 更新" + entry.newChapters + "章",
                                                color = MaterialTheme.colorScheme.error,
                                                style = MaterialTheme.typography.bodySmall)''',
r'''                                            Text(" 更新" + entry.newChapters + "章", maxLines = 1,
                                                softWrap = false,
                                                color = MaterialTheme.colorScheme.error,
                                                style = MaterialTheme.typography.bodySmall)''')

# ---- 历史点击先openBook后置pending;成人章名掩码 ----
rep(r'''                                    .clickable {
                                        pendingChapter64 = entry.chapterIdx
                                        openBook(Book64(entry.title, entry.author,
                                            entry.cover, entry.url))
                                    }''',
r'''                                    .clickable {
                                        openBook(Book64(entry.title, entry.author,
                                            entry.cover, entry.url))
                                        pendingChapter64 = entry.chapterIdx
                                        pendingUrl64 = entry.url
                                    }''')
rep(r'''                                    Text(entry.chapterTitle, maxLines = 1,''',
r'''                                    Text(if (adultChapter64(entry.chapterTitle))
                                        "该章已被拦截" else entry.chapterTitle, maxLines = 1,''')

# 断言
for need21 in ("[64v21]","ReadingAuditFix21","pendingUrl64","readerBlocked64",
               "normAdult64","finally { shelfChecking64 = false }",
               "下一章内容已被拦截，已停在本章","bqquge.org · v21"):
    if need21 not in cur: die21("终态缺失:"+need21)
if "d.chapters.any { adultChapter64" in cur: die21("详情仍整书拦章名")
if cur.count("distinctBy { it.url }")!=3: die21("解码去重计数不符")
if cur.count("contentAlignment")>2: die21("contentAlignment只许Box内2处")
if re.search(r"(?m)^\s*#", cur): die21("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals)>3: die21("dp字面量超token定义:"+str(dp_literals))
if cur.count("{")!=cur.count("}"): die21("括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v21] OK")
PY64V21

# === 64 v22 书更新时间:列表相对时间+详情时间戳,详情/书架/列表显示 [64v22] ===
python3 << 'PY64V22'
import pathlib, re, sys
def die22(m): print("[64v22] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die22("缺失ReadingHomeActivity,先跑64v1-v21")
cur=act.read_text(encoding="utf-8")
if "[64v22]" in cur and "ReadingUpdated64" in cur:
    print("[64v22] 已应用，跳过"); sys.exit(0)
if "[64v21]" not in cur: die22("前置64v21未应用")
if "[64v22]" in cur or "ReadingUpdated64" in cur: die22("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die22("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:80])
    cur=cur.replace(old,new)

rep("[64v20][64v21]", "[64v20][64v21][64v22]")
rep("bqquge.org · v21", "bqquge.org · v22")

# ---- 模型:Book/Detail/Shelf/ShelfCheck 带更新时间(默认空,旧构造点不破) ----
rep(r'''private data class Book64(val title: String, val author: String, val cover: String, val url: String)
private data class Detail64(val title: String, val author: String, val cover: String, val intro: String, val chapters: List<Pair<String, String>>)''',
r'''// [64v22] ReadingUpdated64 书更新时间:列表相对时间(6小时前/昨天/12-25),详情完整时间戳;缺失为空不显假时间
private data class Book64(val title: String, val author: String, val cover: String, val url: String,
    val updated: String = "")
private data class Detail64(val title: String, val author: String, val cover: String, val intro: String,
    val chapters: List<Pair<String, String>>, val updated: String = "")
private fun fmtUpdated64(raw: String): String {
    val s = raw.trim()
    if (s.isEmpty()) return ""
    val date = Regex("""\d{4}-\d{2}-\d{2}""").find(s)?.value
    return "更新 " + (date ?: s)
}''')
rep(r'''private data class Shelf64(val url: String, val title: String, val author: String, val cover: String,
    val total: Int, val lastRead: Long, val added: Long, val checked: Long, val newChapters: Int)''',
r'''private data class Shelf64(val url: String, val title: String, val author: String, val cover: String,
    val total: Int, val lastRead: Long, val added: Long, val checked: Long, val newChapters: Int,
    val updated: String = "")''')
rep(r'''private data class ShelfCheck64(val url: String, val total: Int, val adult: Boolean, val ok: Boolean)''',
r'''private data class ShelfCheck64(val url: String, val total: Int, val adult: Boolean, val ok: Boolean,
    val updated: String = "")''')

# ---- 书架持久化:第10字段更新时间,旧9字段记录兼容读 ----
rep(r'''    listOf(e.url, cleanField64(e.title), cleanField64(e.author), e.cover, e.total.toString(),
        e.lastRead.toString(), e.added.toString(), e.checked.toString(),
        e.newChapters.toString()).joinToString("\u0001")''',
r'''    listOf(e.url, cleanField64(e.title), cleanField64(e.author), e.cover, e.total.toString(),
        e.lastRead.toString(), e.added.toString(), e.checked.toString(),
        e.newChapters.toString(), cleanField64(e.updated)).joinToString("\u0001")''')
rep(r'''            if (f.size != 9 || f[0].isEmpty()) null
            else Shelf64(f[0], f[1], f[2], f[3], f[4].toIntOrNull() ?: 0,
                f[5].toLongOrNull() ?: 0L, f[6].toLongOrNull() ?: 0L,
                f[7].toLongOrNull() ?: 0L, f[8].toIntOrNull() ?: 0)''',
r'''            if ((f.size != 9 && f.size != 10) || f[0].isEmpty()) null
            else Shelf64(f[0], f[1], f[2], f[3], f[4].toIntOrNull() ?: 0,
                f[5].toLongOrNull() ?: 0L, f[6].toLongOrNull() ?: 0L,
                f[7].toLongOrNull() ?: 0L, f[8].toIntOrNull() ?: 0,
                if (f.size == 10) f[9] else "")''')

# ---- 解析:列表取最新章节行相对时间,详情取更新时间戳 ----
rep(r'''        val coverImg = item.selectFirst("img")
        val cover = abs64(coverImg?.attr("data-src")?.ifBlank { coverImg.attr("src") } ?: "")
        Book64(title, author, cover, abs64(a.attr("href")))''',
r'''        val coverImg = item.selectFirst("img")
        val cover = abs64(coverImg?.attr("data-src")?.ifBlank { coverImg.attr("src") } ?: "")
        val updated = item.selectFirst(".itemtxt ul li i")?.text()?.trim() ?: ""
        Book64(title, author, cover, abs64(a.attr("href")), updated)''')
rep(r'''    val intro = doc.select(".des p").joinToString("\n") { it.text().trim() }''',
r'''    val intro = doc.select(".des p").joinToString("\n") { it.text().trim() }
    val updated = doc.select(".booktxt p").firstOrNull { it.text().trim().startsWith("更新") }
        ?.text()?.substringAfter("更新")?.trim()?.trimStart(':', '：', ' ')?.trim() ?: ""''')
rep(r'''    return Detail64(title, author, cover, intro, chapters)''',
r'''    return Detail64(title, author, cover, intro, chapters, updated)''')

# ---- 书架写入/刷新更新时间 ----
rep(r'''            saveShelf64(shelf64 + Shelf64(currentBookUrl, d.title, d.author, d.cover,
                d.chapters.size, prefs.getLong("time:" + currentBookUrl, 0L), now, now, 0))''',
r'''            saveShelf64(shelf64 + Shelf64(currentBookUrl, d.title, d.author, d.cover,
                d.chapters.size, prefs.getLong("time:" + currentBookUrl, 0L), now, now, 0,
                d.updated))''')
rep(r'''                if (it.url == currentBookUrl) it.copy(lastRead = now, total = d.chapters.size)''',
r'''                if (it.url == currentBookUrl) it.copy(lastRead = now, total = d.chapters.size,
                    updated = d.updated.ifBlank { it.updated })''')
rep(r'''                                if (adultDetail64(d)) ShelfCheck64(entry.url, 0, true, true)
                                else ShelfCheck64(entry.url, d.chapters.size, false, true)''',
r'''                                if (adultDetail64(d)) ShelfCheck64(entry.url, 0, true, true)
                                else ShelfCheck64(entry.url, d.chapters.size, false, true,
                                    d.updated)''')
rep(r'''                            entry.copy(total = r.total, checked = doneAt, newChapters = fresh)''',
r'''                            entry.copy(total = r.total, checked = doneAt, newChapters = fresh,
                                updated = r.updated.ifBlank { entry.updated })''')

# ---- 显示:详情作者下/书架副行/搜索行/发现卡,无字段不占位 ----
rep(r'''                                    Text(d.author, color = MaterialTheme.colorScheme.onSurfaceVariant)''',
r'''                                    Text(d.author, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                    if (d.updated.isNotBlank()) Text(fmtUpdated64(d.updated),
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)''')
rep(r'''                                    Text((if (readIdx >= 0) "读到第" + (readIdx + 1) + "章"
                                        else "未开始") + " · 共" + entry.total + "章 · " +
                                        fmtTime64(entry.lastRead),''',
r'''                                    Text((if (readIdx >= 0) "读到第" + (readIdx + 1) + "章"
                                        else "未开始") + " · 共" + entry.total + "章 · " +
                                        fmtTime64(entry.lastRead) +
                                        if (entry.updated.isNotBlank())
                                            " · " + fmtUpdated64(entry.updated) else "",''')
rep(r'''                                    Text(book.author, color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)''',
r'''                                    Text(book.author, color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                    if (book.updated.isNotBlank()) Text(fmtUpdated64(book.updated),
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)''')
rep(r'''                                    Text(book.author, maxLines = 1, overflow = TextOverflow.Ellipsis,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)''',
r'''                                    Text(book.author, maxLines = 1, overflow = TextOverflow.Ellipsis,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                    if (book.updated.isNotBlank()) Text(fmtUpdated64(book.updated),
                                        maxLines = 1, overflow = TextOverflow.Ellipsis,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)''')

# 断言
for need22 in ("[64v22]","ReadingUpdated64","fmtUpdated64","bqquge.org · v22"):
    if need22 not in cur: die22("终态缺失:"+need22)
if cur.count("fmtUpdated64(")!=5: die22("fmtUpdated64定义+四处显示计数不符")
if cur.count("contentAlignment")>2: die22("contentAlignment只许Box内2处")
if re.search(r"(?m)^\s*#", cur): die22("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals)>3: die22("dp字面量超token定义:"+str(dp_literals))
if cur.count("{")!=cur.count("}"): die22("括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v22] OK")
PY64V22

# === 64 v23 状态/类别/字数/最新章名四字段 [64v23] ===
python3 << 'PY64V23'
import pathlib, re, sys
def die23(m): print("[64v23] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die23("缺失ReadingHomeActivity,先跑64v1-v22")
cur=act.read_text(encoding="utf-8")
if "[64v23]" in cur and "ReadingMeta64" in cur:
    print("[64v23] 已应用，跳过"); sys.exit(0)
if "[64v22]" not in cur: die23("前置64v22未应用")
if "[64v23]" in cur or "ReadingMeta64" in cur: die23("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die23("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:80])
    cur=cur.replace(old,new)

rep("[64v20][64v21][64v22]", "[64v20][64v21][64v22][64v23]")
rep("bqquge.org · v22", "bqquge.org · v23")

# ---- 模型:四字段默认空,旧构造点不破;辅助函数 ----
rep(r'''private data class Book64(val title: String, val author: String, val cover: String, val url: String,
    val updated: String = "")''',
r'''// [64v23] ReadingMeta64 状态/类别/字数/最新章名:源站现成字段,缺失为空不显假值
private data class Book64(val title: String, val author: String, val cover: String, val url: String,
    val updated: String = "", val status: String = "", val category: String = "",
    val wordCount: String = "", val latestChapter: String = "")''')
rep(r'''private data class Detail64(val title: String, val author: String, val cover: String, val intro: String,
    val chapters: List<Pair<String, String>>, val updated: String = "")''',
r'''private data class Detail64(val title: String, val author: String, val cover: String, val intro: String,
    val chapters: List<Pair<String, String>>, val updated: String = "",
    val status: String = "", val category: String = "", val wordCount: String = "",
    val latestChapter: String = "")
private fun metaLine64(vararg parts: String): String =
    parts.map { it.trim() }.filter { it.isNotEmpty() }.joinToString(" · ")
private fun safeLatest64(name: String): String = when {
    name.isBlank() -> ""
    adultChapter64(name) -> "该章已被拦截"
    else -> name.trim()
}
private fun isFinished64(status: String): Boolean =
    status.contains("完结") || status.contains("完本")''')
rep(r'''    val total: Int, val lastRead: Long, val added: Long, val checked: Long, val newChapters: Int,
    val updated: String = "")''',
r'''    val total: Int, val lastRead: Long, val added: Long, val checked: Long, val newChapters: Int,
    val updated: String = "", val status: String = "", val category: String = "",
    val wordCount: String = "", val latestChapter: String = "")''')
rep(r'''private data class ShelfCheck64(val url: String, val total: Int, val adult: Boolean, val ok: Boolean,
    val updated: String = "")''',
r'''private data class ShelfCheck64(val url: String, val total: Int, val adult: Boolean, val ok: Boolean,
    val updated: String = "", val status: String = "", val category: String = "",
    val wordCount: String = "", val latestChapter: String = "")''')

# ---- 书架持久化:11-14字段四元数据,旧9/10字段记录兼容读 ----
rep(r'''        e.newChapters.toString(), cleanField64(e.updated)).joinToString("\u0001")''',
r'''        e.newChapters.toString(), cleanField64(e.updated), cleanField64(e.status),
        cleanField64(e.category), cleanField64(e.wordCount),
        cleanField64(e.latestChapter)).joinToString("\u0001")''')
rep(r'''            if ((f.size != 9 && f.size != 10) || f[0].isEmpty()) null''',
r'''            if ((f.size != 9 && f.size != 10 && f.size != 14) || f[0].isEmpty()) null''')
rep(r'''                if (f.size == 10) f[9] else "")''',
r'''                if (f.size >= 10) f[9] else "",
                if (f.size == 14) f[10] else "", if (f.size == 14) f[11] else "",
                if (f.size == 14) f[12] else "", if (f.size == 14) f[13] else "")''')

# ---- 解析:列表span状态/类别+首条li最新章名;详情booktxt字段+newest最新章名 ----
rep(r'''        val updated = item.selectFirst(".itemtxt ul li i")?.text()?.trim() ?: ""
        Book64(title, author, cover, abs64(a.attr("href")), updated)''',
r'''        val updated = item.selectFirst(".itemtxt ul li i")?.text()?.trim() ?: ""
        val spans = item.select(".itemtxt p span").map { it.text().trim() }
        val status = spans.firstOrNull { it.contains("连载") || it.contains("完结") } ?: ""
        val category = spans.firstOrNull { it != status } ?: ""
        val latestChapter = item.selectFirst(".itemtxt ul li a")?.text()?.trim() ?: ""
        Book64(title, author, cover, abs64(a.attr("href")), updated, status, category,
            "", latestChapter)''')
rep(r'''    val updated = doc.select(".booktxt p").firstOrNull { it.text().trim().startsWith("更新") }
        ?.text()?.substringAfter("更新")?.trim()?.trimStart(':', '：', ' ')?.trim() ?: ""''',
r'''    val bookFields = doc.select(".booktxt p").map { it.text().trim() }
    fun field64(label: String): String = bookFields.firstOrNull { it.startsWith(label) }
        ?.substringAfter(label)?.trim()?.trimStart(':', '：', ' ')?.trim() ?: ""
    val updated = field64("更新")
    val status = field64("状态")
    val category = field64("类别")
    val wordCount = field64("字数")
    val latestChapter = doc.selectFirst(".newest h3 a")?.text()?.trim() ?: ""''')
rep(r'''    return Detail64(title, author, cover, intro, chapters, updated)''',
r'''    return Detail64(title, author, cover, intro, chapters, updated, status, category,
        wordCount, latestChapter.ifBlank { chapters.lastOrNull()?.first ?: "" })''')

# ---- 书架写入/阅读刷新/更新检查刷新;完结停检+红点清零 ----
rep(r'''                d.updated))''',
r'''                d.updated, d.status, d.category, d.wordCount, d.latestChapter))''')
rep(r'''                    updated = d.updated.ifBlank { it.updated })''',
r'''                    updated = d.updated.ifBlank { it.updated },
                    status = d.status.ifBlank { it.status },
                    category = d.category.ifBlank { it.category },
                    wordCount = d.wordCount.ifBlank { it.wordCount },
                    latestChapter = d.latestChapter.ifBlank { it.latestChapter },
                    newChapters = if (isFinished64(d.status)) 0 else it.newChapters)''')
rep(r'''        val due = shelf64.filter { now - it.checked >= 6L * 60L * 60L * 1000L }''',
r'''        if (shelf64.any { isFinished64(it.status) && it.newChapters > 0 }) {
            saveShelf64(shelf64.map {
                if (isFinished64(it.status)) it.copy(newChapters = 0) else it
            })
        }
        val due = shelf64.filter { !isFinished64(it.status) &&
            now - it.checked >= 6L * 60L * 60L * 1000L }''')
rep(r'''                                else ShelfCheck64(entry.url, d.chapters.size, false, true,
                                    d.updated)''',
r'''                                else ShelfCheck64(entry.url, d.chapters.size, false, true,
                                    d.updated, d.status, d.category, d.wordCount,
                                    d.latestChapter)''')
rep(r'''                            entry.copy(total = r.total, checked = doneAt, newChapters = fresh,
                                updated = r.updated.ifBlank { entry.updated })''',
r'''                            entry.copy(total = r.total, checked = doneAt,
                                newChapters = if (isFinished64(r.status)) 0 else fresh,
                                updated = r.updated.ifBlank { entry.updated },
                                status = r.status.ifBlank { entry.status },
                                category = r.category.ifBlank { entry.category },
                                wordCount = r.wordCount.ifBlank { entry.wordCount },
                                latestChapter = r.latestChapter.ifBlank { entry.latestChapter })''')

# ---- 显示:详情/书架/搜索/发现,无字段不占位,最新章名过成人掩码 ----
rep(r'''                                    Text(d.author, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                    if (d.updated.isNotBlank()) Text(fmtUpdated64(d.updated),''',
r'''                                    Text(d.author, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                    if (metaLine64(d.status, d.category, d.wordCount).isNotEmpty())
                                        Text(metaLine64(d.status, d.category, d.wordCount),
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                            style = MaterialTheme.typography.bodySmall)
                                    if (d.updated.isNotBlank()) Text(fmtUpdated64(d.updated),''')
rep(r'''                                    if (d.updated.isNotBlank()) Text(fmtUpdated64(d.updated),
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)''',
r'''                                    if (d.updated.isNotBlank()) Text(fmtUpdated64(d.updated),
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                    if (d.latestChapter.isNotBlank())
                                        Text("最新 " + safeLatest64(d.latestChapter), maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                            style = MaterialTheme.typography.bodySmall)''')
rep(r'''                                    Text(entry.author, maxLines = 1,''',
r'''                                    Text(metaLine64(entry.author, entry.status, entry.category,
                                        entry.wordCount), maxLines = 1,''')
rep(r'''                                            " · " + fmtUpdated64(entry.updated) else "",''',
r'''                                            " · " + fmtUpdated64(entry.updated) else "",
                                        maxLines = 1, overflow = TextOverflow.Ellipsis,''')
rep(r'''                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                }
                                TextButton(onClick = {
                                    saveShelf64(shelf64.filterNot { it.url == entry.url })''',
r'''                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                    if (entry.latestChapter.isNotBlank())
                                        Text("最新 " + safeLatest64(entry.latestChapter), maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                            style = MaterialTheme.typography.bodySmall)
                                }
                                TextButton(onClick = {
                                    saveShelf64(shelf64.filterNot { it.url == entry.url })''')
rep(r'''                                    Text(book.author, color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                    if (book.updated.isNotBlank()) Text(fmtUpdated64(book.updated),''',
r'''                                    Text(metaLine64(book.author, book.status, book.category),
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                    if (book.updated.isNotBlank()) Text(fmtUpdated64(book.updated),''')
rep(r'''                                    if (book.updated.isNotBlank()) Text(fmtUpdated64(book.updated),
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                }
                            }
                            HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)''',
r'''                                    if (book.updated.isNotBlank()) Text(fmtUpdated64(book.updated),
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                    if (book.latestChapter.isNotBlank())
                                        Text("最新 " + safeLatest64(book.latestChapter), maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                            style = MaterialTheme.typography.bodySmall)
                                }
                            }
                            HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)''')
rep(r'''                                    Text(book.author, maxLines = 1, overflow = TextOverflow.Ellipsis,''',
r'''                                    Text(metaLine64(book.author, book.status), maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,''')
rep(r'''                                    if (book.updated.isNotBlank()) Text(fmtUpdated64(book.updated),
                                        maxLines = 1, overflow = TextOverflow.Ellipsis,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)''',
r'''                                    if (book.updated.isNotBlank()) Text(fmtUpdated64(book.updated),
                                        maxLines = 1, overflow = TextOverflow.Ellipsis,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                    if (book.latestChapter.isNotBlank())
                                        Text("最新 " + safeLatest64(book.latestChapter), maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                            style = MaterialTheme.typography.bodySmall)''')

# 断言
for need23 in ("[64v23]","ReadingMeta64","safeLatest64","isFinished64","bqquge.org · v23"):
    if need23 not in cur: die23("终态缺失:"+need23)
if cur.count("safeLatest64(")!=5: die23("safeLatest64定义+四处显示计数不符:%d"%cur.count("safeLatest64("))
if cur.count("contentAlignment")>2: die23("contentAlignment只许Box内2处")
if re.search(r"(?m)^\s*#", cur): die23("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals)>3: die23("dp字面量超token定义:"+str(dp_literals))
if cur.count("{")!=cur.count("}"): die23("括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v23] OK")
PY64V23

# === 64 v24 切分类不刷全屏+分段pill矩形阴影:保留旧书单+头部,顶部细进度 [64v24] ===
python3 << 'PY64V24'
import pathlib, re, sys
def die24(m): print("[64v24] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die24("缺失ReadingHomeActivity,先跑64v1-v23")
cur=act.read_text(encoding="utf-8")
if "[64v24]" in cur and "ReadingKeepList64" in cur:
    print("[64v24] 已应用，跳过"); sys.exit(0)
if "[64v23]" not in cur: die24("前置64v23未应用")
if "[64v24]" in cur or "ReadingKeepList64" in cur: die24("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die24("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:80])
    cur=cur.replace(old,new)

rep("[64v20][64v21][64v22][64v23]", "[64v20][64v21][64v22][64v23][64v24]")
rep("bqquge.org · v23", "bqquge.org · v24")
rep("import androidx.compose.material3.IconButton",
    "import androidx.compose.material3.IconButton\nimport androidx.compose.material3.LinearProgressIndicator")

# ---- 状态:首次加载完成标记,骨架只许首次无数据 ----
rep(r'''    var dupMorePages by remember { mutableStateOf(0) }''',
r'''    var homeLoadedOnce64 by remember { mutableStateOf(false) } // [64v24] ReadingKeepList64 首次加载完成标记,骨架只许首次无数据
    var dupMorePages by remember { mutableStateOf(0) }''')

# ---- 分类/搜索成功整表替换并置标记;失败不碰books,旧表保留 ----
rep(r'''                books = list
                if (list.isEmpty()) error = "这个分类暂时没抓到书，换个分类或重试"''',
r'''                books = list; homeLoadedOnce64 = true // [64v24] 成功才整表替换,失败保留旧书单
                if (list.isEmpty()) error = "这个分类暂时没抓到书，换个分类或重试"''')
rep(r'''                books = list
                if (list.isEmpty()) error = "没搜到《" + query.trim() + "》，换个书名试试"''',
r'''                books = list; homeLoadedOnce64 = true // [64v24] 搜索成功才整表替换,失败保留旧结果
                if (list.isEmpty()) error = "没搜到《" + query.trim() + "》，换个书名试试"''')

# ---- 成人搜索词拦截不清空旧表,横幅明说 ----
rep(r'''            books = emptyList(); loading = false; screen = "home"; searching = true''',
r'''            loading = false; screen = "home"; searching = true // [64v24] 拦截保留旧结果,横幅明说''')

# ---- 根分支:骨架只首次无数据(详情加载照旧),error整页只详情 ----
rep(r'''                loading && screen != "reader" -> LazyVerticalGrid(columns = GridCells.Fixed(3),''',
r'''                // [64v24] ReadingKeepList64 骨架只首次无数据;切分类/搜索保留旧书单与全部头部
                loading && (screen == "detail" ||
                    (screen == "home" && books.isEmpty() && !homeLoadedOnce64)) ->
                    LazyVerticalGrid(columns = GridCells.Fixed(3),''')
rep(r'''                error != null && screen != "reader" -> Column(''',
r'''                error != null && screen == "detail" -> Column(''')

# ---- 发现页顶部细进度(恒占位不跳)+错误横幅可重试,旧表在下保留 ----
rep(r'''                else -> Column(modifier = Modifier.fillMaxSize()) {
                    Surface(shape = CircleShape, color = MaterialTheme.colorScheme.surfaceContainerHigh,''',
r'''                else -> Column(modifier = Modifier.fillMaxSize()) {
                    // [64v24] ReadingKeepList64 顶部细进度恒占位,切分类/搜索/加载更多不刷全屏
                    Box(modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64)) {
                        if (loading || loadingMore) LinearProgressIndicator(
                            modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64),
                            color = MaterialTheme.colorScheme.primary,
                            trackColor = MaterialTheme.colorScheme.surfaceContainerHigh)
                    }
                    if (error != null && screen == "home") Row(
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier.fillMaxWidth()
                            .padding(horizontal = ReadingPageSpacing64)) {
                        Text(error ?: "", color = MaterialTheme.colorScheme.error,
                            style = MaterialTheme.typography.bodySmall,
                            modifier = Modifier.weight(1f))
                        TextButton(onClick = { if (searching) search() else loadHome() },
                            modifier = Modifier.height(ReadingTouchMin64)) { Text("重试") }
                    }
                    Surface(shape = CircleShape, color = MaterialTheme.colorScheme.surfaceContainerHigh,''')

# ---- 分段/分类pill矩形阴影:Surface的clickable在modifier外层,水波纹状态层不被胶囊圆角裁剪呈矩形 ----
# 修法:零阴影+clickable前clip(CircleShape)裁状态层;容器同口径clip;同类仅此两处pill(行/抽屉本矩形,按钮内部已裁)
rep(r'''                    Surface(shape = CircleShape, color = MaterialTheme.colorScheme.surfaceContainerHigh,
                        modifier = Modifier.padding(horizontal = ReadingPageSpacing64)) {''',
r'''                    Surface(shape = CircleShape, color = MaterialTheme.colorScheme.surfaceContainerHigh,
                        shadowElevation = ReadingBaseSpacing64 * 0, // [64v24] ReadingKeepList64 分段容器零阴影
                        modifier = Modifier.padding(horizontal = ReadingPageSpacing64)
                            .clip(CircleShape)) {''')
rep(r'''                                Surface(shape = CircleShape,
                                    color = if (comic == isComic) MaterialTheme.colorScheme.primaryContainer
                                        else Color.Transparent,
                                    modifier = Modifier.height(ReadingTouchMin64)
                                        .clickable { comic = isComic }) {''',
r'''                                Surface(shape = CircleShape,
                                    color = if (comic == isComic) MaterialTheme.colorScheme.primaryContainer
                                        else Color.Transparent,
                                    shadowElevation = ReadingBaseSpacing64 * 0,
                                    modifier = Modifier.height(ReadingTouchMin64)
                                        .clip(CircleShape) // [64v24] 状态层裁成胶囊,无矩形阴影
                                        .clickable { comic = isComic }) {''')
rep(r'''                            Surface(shape = CircleShape,
                                color = if (catName == name) MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainerHigh,
                                modifier = Modifier.height(ReadingTouchMin64)
                                    .clickable { loadCategory(name, path) }) {''',
r'''                            Surface(shape = CircleShape,
                                color = if (catName == name) MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainerHigh,
                                shadowElevation = ReadingBaseSpacing64 * 0,
                                modifier = Modifier.height(ReadingTouchMin64)
                                    .clip(CircleShape) // [64v24] 分类pill同口径裁状态层
                                    .clickable { loadCategory(name, path) }) {''')

# 断言
for need24 in ("[64v24]","ReadingKeepList64","homeLoadedOnce64","LinearProgressIndicator",
               "bqquge.org · v24"):
    if need24 not in cur: die24("终态缺失:"+need24)
if 'loading && screen != "reader"' in cur: die24("旧整页骨架分支残留")
if 'error != null && screen != "reader"' in cur: die24("旧整页error分支残留")
if cur.count("homeLoadedOnce64 = true")!=2: die24("成功置标记须分类+搜索两处")
if cur.count("shadowElevation = ReadingBaseSpacing64 * 0")!=3: die24("分段容器/分段pill/分类pill零阴影须3处")
if cur.count(".clip(CircleShape)")!=9: die24("clip胶囊计数不符(原6+容器/两pill)")
if cur.count("contentAlignment")>2: die24("contentAlignment只许Box内2处")
if re.search(r"(?m)^\s*#", cur): die24("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals)>3: die24("dp字面量超token定义:"+str(dp_literals))
if cur.count("{")!=cur.count("}"): die24("括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v24] OK")
PY64V24

# === 64 v25 漫画单站全链:cn.bzmanga包子漫画,分类/搜索/详情/图片阅读器,书架历史同表kind标记 [64v25] ===
python3 << 'PY64V25'
import pathlib, re, sys
def die25(m): print("[64v25] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die25("缺失ReadingHomeActivity,先跑64v1-v24")
cur=act.read_text(encoding="utf-8")
if "[64v25]" in cur and "ReadingComic64" in cur:
    print("[64v25] 已应用，跳过"); sys.exit(0)
if "[64v24]" not in cur: die25("前置64v24未应用")
if "[64v25]" in cur or "ReadingComic64" in cur: die25("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die25("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new)

rep("[64v23][64v24]", "[64v23][64v24][64v25]")
rep("bqquge.org · v24", "bqquge.org · v25")

# ---- 模型kind标记:小说空串,漫画comic;书架历史同表 ----
rep(r'''    val wordCount: String = "", val latestChapter: String = "")
private data class Detail64''',
r'''    val wordCount: String = "", val latestChapter: String = "", val kind: String = "")
private data class Detail64''')
rep(r'''    val status: String = "", val category: String = "", val wordCount: String = "",
    val latestChapter: String = "")
private fun metaLine64''',
r'''    val status: String = "", val category: String = "", val wordCount: String = "",
    val latestChapter: String = "", val kind: String = "")
private fun metaLine64''')
rep(r'''    val updated: String = "", val status: String = "", val category: String = "",
    val wordCount: String = "", val latestChapter: String = "")
private data class History64''',
r'''    val updated: String = "", val status: String = "", val category: String = "",
    val wordCount: String = "", val latestChapter: String = "", val kind: String = "")
private data class History64''')
rep(r'''    val chapterIdx: Int, val chapterTitle: String, val time: Long)''',
r'''    val chapterIdx: Int, val chapterTitle: String, val time: Long, val kind: String = "")''')
# 书架编解码第15字段kind,旧9/10/14兼容
rep(r'''        cleanField64(e.category), cleanField64(e.wordCount),
        cleanField64(e.latestChapter)).joinToString("\u0001")''',
r'''        cleanField64(e.category), cleanField64(e.wordCount),
        cleanField64(e.latestChapter), e.kind).joinToString("\u0001")''')
rep(r'''            if ((f.size != 9 && f.size != 10 && f.size != 14) || f[0].isEmpty()) null''',
r'''            if ((f.size != 9 && f.size != 10 && f.size != 14 && f.size != 15) || f[0].isEmpty()) null''')
rep(r'''                if (f.size == 14) f[10] else "", if (f.size == 14) f[11] else "",
                if (f.size == 14) f[12] else "", if (f.size == 14) f[13] else "")''',
r'''                if (f.size >= 14) f[10] else "", if (f.size >= 14) f[11] else "",
                if (f.size >= 14) f[12] else "", if (f.size >= 14) f[13] else "",
                if (f.size == 15) f[14] else "")''')
# 历史编解码第8字段kind,旧7兼容
rep(r'''        e.chapterIdx.toString(), cleanField64(e.chapterTitle),
        e.time.toString()).joinToString("\u0001")''',
r'''        e.chapterIdx.toString(), cleanField64(e.chapterTitle),
        e.time.toString(), e.kind).joinToString("\u0001")''')
rep(r'''            if (f.size != 7 || f[0].isEmpty()) null
            else History64(f[0], f[1], f[2], f[3], f[4].toIntOrNull() ?: 0, f[5],
                f[6].toLongOrNull() ?: 0L)''',
r'''            if ((f.size != 7 && f.size != 8) || f[0].isEmpty()) null
            else History64(f[0], f[1], f[2], f[3], f[4].toIntOrNull() ?: 0, f[5],
                f[6].toLongOrNull() ?: 0L, if (f.size == 8) f[7] else "")''')

# ---- 漫画站常量+分类表(成人分类后宫整类不进) ----
rep(r'''private const val BASE64 = "https://www.bqquge.org"''',
r'''private const val BASE64 = "https://www.bqquge.org"
// [64v25] ReadingComic64 漫画单站cn.bzmanga包子漫画,2026-12-27五页实测免登录图片直链
private const val COMIC_BASE64 = "https://cn.bzmanga.com"
private val ReadingComicCats64 = listOf(
    "全部" to "/classify", "热血" to "/classify?type=rexie", "玄幻" to "/classify?type=xuanhuan",
    "武侠" to "/classify?type=wuxia", "都市" to "/classify?type=dushi", "恋爱" to "/classify?type=lianai",
    "悬疑" to "/classify?type=xuanyi", "奇幻" to "/classify?type=qihuan", "穿越" to "/classify?type=chuanyue",
    "异能" to "/classify?type=yineng", "古风" to "/classify?type=gufeng", "搞笑" to "/classify?type=gaoxiao",
    "韩漫" to "/classify?region=kr", "完结" to "/classify?state=pub"
)''')

# ---- 漫画解析:列表/详情/章节图,成人拦截同口径 ----
rep(r'''private fun parseContent64(html: String): Pair<String, String?> {''',
r'''// [64v25] ReadingComic64 漫画列表:封面amp-img首图,作者small.tags,类别tabs;成人拦截
private fun parseComicList64(html: String): List<Book64> {
    val doc = Jsoup.parse(html)
    return doc.select("div.comics-card").mapNotNull { item ->
        val a = item.selectFirst("a.comics-card__poster") ?: return@mapNotNull null
        val title = a.attr("title").trim().ifEmpty {
            item.selectFirst(".comics-card__title")?.text()?.trim() ?: "" }
        if (title.isEmpty()) return@mapNotNull null
        val href = a.attr("href").trim()
        val url = if (href.startsWith("http")) href else COMIC_BASE64 + href
        val cover = item.selectFirst("amp-img")?.attr("src")?.trim() ?: ""
        val author = item.selectFirst("small.tags")?.text()?.trim() ?: ""
        val category = item.select(".tabs .tab").joinToString(" ") { it.text().trim() }
        Book64(title, author, cover, url, "", "", category, "", "", "comic")
    }.distinctBy { it.url }.filterNot { adultBook64(it.title, it.author) }
}
// [64v25] 漫画详情:og状态/最新章,desc简介,chapter_slot目录去重升序,更新日期em
private fun parseComicDetail64(html: String, pageUrl: String): Detail64 {
    val doc = Jsoup.parse(html)
    val title = doc.selectFirst(".comics-detail__title")?.text()?.trim()
        ?: doc.selectFirst("meta[property=og:title]")?.attr("content")
            ?.substringBefore("漫画 -")?.trim() ?: ""
    val author = doc.selectFirst(".comics-detail__author")?.text()?.trim() ?: ""
    val cover = doc.selectFirst(".comics-detail__poster amp-img")?.attr("src")?.trim()
        ?: doc.selectFirst("meta[property=og:image]")?.attr("content")?.trim() ?: ""
    val intro = doc.selectFirst(".comics-detail__desc")?.text()?.trim() ?: ""
    val status = doc.selectFirst("meta[property=og:novel:status]")?.attr("content")?.trim() ?: ""
    val latest = doc.selectFirst("meta[property=og:novel:latest_chapter_name]")
        ?.attr("content")?.trim() ?: ""
    val updated = Regex("""(\d{4})年(\d{1,2})月(\d{1,2})日\s*更新""").find(html)
        ?.let { it.groupValues[1] + "-" + it.groupValues[2].padStart(2, '0') +
            "-" + it.groupValues[3].padStart(2, '0') } ?: ""
    val slug = pageUrl.trimEnd('/').substringAfterLast('/')
    val bySlot = LinkedHashMap<Int, String>()
    doc.select("a[href*=chapter_slot=]").forEach { a ->
        val slot = Regex("""chapter_slot=(\d+)""").find(a.attr("href"))
            ?.groupValues?.get(1)?.toIntOrNull() ?: return@forEach
        val name = a.text().trim()
        if (name.isNotEmpty() && name != "收藏" && !bySlot.containsKey(slot)) bySlot[slot] = name
    }
    val chapters = bySlot.entries.sortedBy { it.key }.map { (slot, name) ->
        name to (COMIC_BASE64 + "/comic/chapter/" + slug + "/0_" + slot + ".html")
    }
    return Detail64(title, author, cover, intro, chapters, updated, status, "", "",
        latest, "comic")
}
// [64v25] 章节图片直链:s1.bzcdn/bzcdn系jpg/webp,去重保序,广告图过滤
private fun parseComicImages64(html: String): List<String> {
    val doc = Jsoup.parse(html)
    val seen = HashSet<String>()
    return doc.select("img, amp-img").mapNotNull { img ->
        val src = img.attr("src").trim().ifEmpty { img.attr("data-src").trim() }
        if (src.startsWith("http") && (src.contains("/scomic/") || src.contains("bzcdn")) &&
            seen.add(src)) src else null
    }
}
private fun parseContent64(html: String): Pair<String, String?> {''')

# ---- fetch漫画Referer ----
rep(r'''private fun abs64(href: String): String {''',
r'''// [64v25] 漫画页Referer走漫画站,超时口径同fetch64
private suspend fun fetchComic64(url: String): String = withContext(Dispatchers.IO) {
    val req = Request.Builder().url(url)
        .header("User-Agent", "Mozilla/5.0 (Linux; Android 14) Chrome/120 Mobile Safari/537.36")
        .header("Referer", COMIC_BASE64 + "/")
        .build()
    http64.newCall(req).execute().use { resp ->
        if (!resp.isSuccessful) error("HTTP " + resp.code)
        resp.body?.string() ?: error("空响应")
    }
}
private fun abs64(href: String): String {''')

# ---- 状态:漫画分类/图片/缓存 ----
rep(r'''    var appendBaseParas64 by remember { mutableStateOf(0) }''',
r'''    var appendBaseParas64 by remember { mutableStateOf(0) }
    var comicCatName64 by remember { mutableStateOf("全部") } // [64v25] 漫画分类
    var comicCatPath64 by remember { mutableStateOf("/classify") }
    var comicPage64 by remember { mutableStateOf(1) }
    var comicHasMore64 by remember { mutableStateOf(true) }
    var comicImages64 by remember { mutableStateOf<List<String>>(emptyList()) } // [64v25] 图片阅读器,◆为章分隔
    var comicCache64 by remember { mutableStateOf<Map<Int, List<String>>>(emptyMap()) }
    var comicImgRetry64 by remember { mutableStateOf(0) }''')

# ---- 书架/历史kind透传 ----
rep(r'''            saveShelf64(shelf64 + Shelf64(currentBookUrl, d.title, d.author, d.cover,
                d.chapters.size, prefs.getLong("time:" + currentBookUrl, 0L), now, now, 0,
                d.updated, d.status, d.category, d.wordCount, d.latestChapter))''',
r'''            saveShelf64(shelf64 + Shelf64(currentBookUrl, d.title, d.author, d.cover,
                d.chapters.size, prefs.getLong("time:" + currentBookUrl, 0L), now, now, 0,
                d.updated, d.status, d.category, d.wordCount, d.latestChapter, d.kind))''')
rep(r'''        saveHistory64(listOf(History64(currentBookUrl, d.title, d.author, d.cover,
            idx, chTitle, now)) + history64.filterNot { it.url == currentBookUrl })''',
r'''        saveHistory64(listOf(History64(currentBookUrl, d.title, d.author, d.cover,
            idx, chTitle, now, d.kind)) + history64.filterNot { it.url == currentBookUrl })''')
# 更新检查漫画分流
rep(r'''                                val d = parseDetail64(fetch64(entry.url))''',
r'''                                val d = if (entry.kind == "comic")
                                    parseComicDetail64(fetchComic64(entry.url), entry.url)
                                    else parseDetail64(fetch64(entry.url))''')

# ---- 漫画分类/加载更多/搜索分流 ----
rep(r'''    fun loadHome() { loadCategory(catName, catPath) }''',
r'''    fun loadHome() { if (comic) loadComicCategory(comicCatName64, comicCatPath64)
        else loadCategory(catName, catPath) }
    // [64v25] 漫画分类:保留旧表,成功整表替换,失败横幅
    fun loadComicCategory(name: String, path: String) {
        pendingChapter64 = -1; pendingUrl64 = ""
        comicCatName64 = name; comicCatPath64 = path; comicPage64 = 1
        comicHasMore64 = true; loadingMore = false; moreError = null
        loading = true; error = null; searching = false; screen = "home"; comic = true; tab = 1
        homeGridState.requestScrollToItem(0)
        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                val list = parseComicList64(fetchComic64(COMIC_BASE64 + path))
                ensureActive()
                books = list; homeLoadedOnce64 = true
                if (list.isEmpty()) error = "这个分类暂时没抓到漫画，换个分类或重试"
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { error = "加载失败：" + (e.message ?: "网络错误") }
            loading = false
        }
    }
    fun loadMoreComic() {
        if (loading || loadingMore || searching || !comic || !comicHasMore64) return
        val next = comicPage64 + 1
        loadingMore = true; moreError = null
        val sep = if (comicCatPath64.contains("?")) "&" else "?"
        val myJob = scope.launch {
            try {
                val raw = parseComicList64(fetchComic64(
                    COMIC_BASE64 + comicCatPath64 + sep + "page=" + next))
                ensureActive()
                val list = raw.filter { b -> books.none { it.url == b.url } }
                if (raw.isEmpty() || list.isEmpty()) comicHasMore64 = false
                else { books = books + list; comicPage64 = next }
            } catch (e: CancellationException) {
                if (job === coroutineContext[Job]) loadingMore = false
                throw e
            }
            catch (e: Exception) { moreError = "加载更多失败，点重试" }
            if (job === coroutineContext[Job]) loadingMore = false
        }
        job = myJob
    }''')
# 搜索:漫画态走漫画站,不强制切小说
rep(r'''            loading = false; screen = "home"; searching = true // [64v24] 拦截保留旧结果,横幅明说
            comic = false; tab = 1; error = "搜索词已被拦截，换个书名试试"''',
r'''            loading = false; screen = "home"; searching = true // [64v24] 拦截保留旧结果,横幅明说
            tab = 1; error = "搜索词已被拦截，换个书名试试"''')
rep(r'''        loading = true; error = null; screen = "home"; searching = true; comic = false; tab = 1
        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                val url = BASE64 + "/so/" + URLEncoder.encode(query.trim(), "UTF-8")
                val list = parseList64(fetch64(url))''',
r'''        loading = true; error = null; screen = "home"; searching = true; tab = 1
        job?.cancel(); loadingMore = false
        val comicSearch64 = comic
        job = scope.launch {
            try {
                val list = if (comicSearch64) parseComicList64(fetchComic64(
                    COMIC_BASE64 + "/search?q=" + URLEncoder.encode(query.trim(), "UTF-8")))
                else parseList64(fetch64(
                    BASE64 + "/so/" + URLEncoder.encode(query.trim(), "UTF-8")))''')

# ---- openBook漫画分流 ----
rep(r'''        currentBookUrl = book.url; currentBook64 = book; detailFromSearch64 = searching''',
r'''        currentBookUrl = book.url; currentBook64 = book; detailFromSearch64 = searching
        comic = book.kind == "comic" // [64v25] 书架/历史进漫画同步分段''')
rep(r'''        chapterCache64 = emptyMap(); content = ""; nextPage = null''',
r'''        chapterCache64 = emptyMap(); comicCache64 = emptyMap(); comicImages64 = emptyList()
        content = ""; nextPage = null''')
rep(r'''                val d = parseDetail64(fetch64(book.url))''',
r'''                val d = if (book.kind == "comic")
                    parseComicDetail64(fetchComic64(book.url), book.url)
                    else parseDetail64(fetch64(book.url))''')

# ---- 图片阅读器:openChapter漫画分流,append续章,预载下一章图地址 ----
rep(r'''    fun openChapter(idx: Int, append: Boolean) {
        val d = detail ?: return''',
r'''    // [64v25] 漫画章节:图片列表竖向连续,append续下一章,成人章名拦截同口径
    fun openComicChapter(idx: Int, append: Boolean) {
        val d = detail ?: return
        val ch = d.chapters.getOrNull(idx) ?: return
        if (append && appending64) return
        if (adultChapter64(ch.first)) {
            job?.cancel(); loading = false; appending64 = false
            tocOn = false; setOn = false; screen = "reader"; barsOn = true
            readerBlockedIdx64 = idx; readerScrolled64 = false
            if (comicImages64.isNotEmpty()) {
                readerBlocked64 = "下一章内容已被拦截，已停在本章"; error = null
            } else {
                chapterIdx = idx; chapterTitle = ch.first; error = "内容已被拦截"
                readerBlocked64 = null
            }
            return
        }
        readerBlocked64 = null; readerBlockedIdx64 = -1
        if (append) appending64 = true
        loading = true; error = null; readerTailError = null; readerTruncated64 = false
        screen = "reader"; tocOn = false; setOn = false; barsOn = !append
        readerScrolled64 = false
        val targetPos64 = if (!append && idx == savedChapterIdx64) savedPos64 else 0
        if (!append) {
            chapterIdx = idx; chapterTitle = ch.first; comicImages64 = emptyList()
            content = ""; appendBaseParas64 = 0; chapterStarts64 = listOf(idx to 0)
            readerScrollTarget64 = targetPos64
        } else {
            appendBaseParas64 = comicImages64.size
            chapterIdx = idx; chapterTitle = ch.first
            chapterStarts64 = chapterStarts64 + (idx to appendBaseParas64)
        }
        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                val cached = comicCache64[idx]
                val imgs = cached ?: parseComicImages64(fetchComic64(ch.second))
                ensureActive()
                if (imgs.isEmpty()) error = "本章图片为空，源站可能改版"
                else {
                    if (cached == null) comicCache64 = comicCache64 + (idx to imgs)
                    comicImages64 = if (append)
                        comicImages64 + listOf("◆ " + ch.first) + imgs else imgs
                    content = "comic"
                }
                loading = false
                if (append) appending64 = false
                if (error == null && readerBlocked64 == null && comicImages64.isNotEmpty())
                    recordHistory64(idx, ch.first)
                if (!append && currentBookUrl.isNotEmpty() && error == null) {
                    savedChapterIdx64 = idx; savedPos64 = targetPos64
                    prefs.edit().putInt("chapter:" + currentBookUrl, idx)
                        .putInt("pos:" + currentBookUrl, targetPos64)
                        .putLong("time:" + currentBookUrl, System.currentTimeMillis()).apply()
                    pruneProgress64(currentBookUrl)
                }
                // 预载下一章图片地址入缓存,不挤当前章
                val nCh = d.chapters.getOrNull(idx + 1)
                if (error == null && nCh != null && !adultChapter64(nCh.first) &&
                    comicCache64[idx + 1] == null) {
                    try {
                        val nImgs = parseComicImages64(fetchComic64(nCh.second))
                        currentCoroutineContext().ensureActive()
                        if (nImgs.isNotEmpty()) {
                            val m = LinkedHashMap(comicCache64)
                            m[idx + 1] = nImgs
                            while (m.size > 4) {
                                val victim = m.keys.firstOrNull { it != idx && it != idx + 1 }
                                    ?: break
                                m.remove(victim)
                            }
                            comicCache64 = m
                        }
                    } catch (e: CancellationException) { throw e }
                    catch (e: Exception) { }
                }
            } catch (e: CancellationException) {
                if (append) appending64 = false
                throw e
            }
            catch (e: Exception) {
                if (append) appending64 = false
                if (comicImages64.isEmpty())
                    error = "本章加载失败：" + (e.message ?: "网络错误")
                else readerTailError = "下一章加载失败：" + (e.message ?: "网络错误")
                loading = false
            }
        }
    }
    fun openChapter(idx: Int, append: Boolean) {
        val d = detail ?: return
        if (d.kind == "comic") { openComicChapter(idx, append); return }''')

# ---- effects:首页加载更多漫画分流/续读滚动/自动续章/进度 ----
rep(r'''            if (!searching && !comic && hasMore && !loadingMore && books.size > 6 &&
                firstVisible > 0 && lastVisible >= books.size - 6) loadMore()''',
r'''            if (!searching && books.size > 6 && !loadingMore && firstVisible > 0 &&
                lastVisible >= books.size - 6) {
                if (comic && comicHasMore64) loadMoreComic()
                else if (!comic && hasMore) loadMore()
            }''')
rep(r'''    LaunchedEffect(homeGridState, books.size, hasMore, loadingMore, searching, comic) {''',
r'''    LaunchedEffect(homeGridState, books.size, hasMore, comicHasMore64, loadingMore, searching, comic) {''')
rep(r'''    LaunchedEffect(readerScrollTarget64, loading, screen, content.length) {
        if (readerScrollTarget64 >= 0 && screen == "reader" && !loading && content.isNotEmpty()) {
            // 标题占第0项,段落位置+1;钳制到合法范围防源站改版越界
            val target = (readerScrollTarget64 + 1).coerceIn(0, paras.size + 1)''',
r'''    LaunchedEffect(readerScrollTarget64, loading, screen, content.length, comicImages64.size) {
        if (readerScrollTarget64 >= 0 && screen == "reader" && !loading &&
            (content.isNotEmpty() || comicImages64.isNotEmpty())) {
            // 标题占第0项,段落/图片位置+1;钳制到合法范围防源站改版越界
            val total64 = if (detail?.kind == "comic") comicImages64.size else paras.size
            val target = (readerScrollTarget64 + 1).coerceIn(0, total64 + 1)''')
rep(r'''    val chapterParas64 = (paras.size - appendBaseParas64).coerceAtLeast(1)
    val progress = if (paras.isEmpty()) 0
        else ((relPos64 + 1) * 100 / (chapterParas64 + 2)).coerceIn(0, 100)''',
r'''    val readerTotal64 = if (detail?.kind == "comic") comicImages64.size else paras.size
    val chapterParas64 = (readerTotal64 - appendBaseParas64).coerceAtLeast(1)
    val progress = if (readerTotal64 == 0) 0
        else ((relPos64 + 1) * 100 / (chapterParas64 + 2)).coerceIn(0, 100)''')
rep(r'''    LaunchedEffect(readerState, paras.size, loading, screen, chapterIdx, readerTailError,
        readerTruncated64, appending64, readerBlocked64, readerBlockedIdx64) {''',
r'''    LaunchedEffect(readerState, paras.size, comicImages64.size, loading, screen, chapterIdx,
        readerTailError, readerTruncated64, appending64, readerBlocked64, readerBlockedIdx64) {''')
rep(r'''            if (screen == "reader" && !loading && !appending64 && readerTailError == null &&
                readerBlocked64 == null && chapterIdx + 1 != readerBlockedIdx64 &&
                !readerTruncated64 && d != null && paras.size >= 8 && readerScrolled64 &&
                lastVisible >= paras.size - 2 &&
                chapterIdx >= 0 && chapterIdx < d.chapters.lastIndex) {''',
r'''            val totalItems64 = if (d?.kind == "comic") comicImages64.size else paras.size
            if (screen == "reader" && !loading && !appending64 && readerTailError == null &&
                readerBlocked64 == null && chapterIdx + 1 != readerBlockedIdx64 &&
                !readerTruncated64 && d != null && totalItems64 >= 4 && readerScrolled64 &&
                lastVisible >= totalItems64 - 2 &&
                chapterIdx >= 0 && chapterIdx < d.chapters.lastIndex) {''')

# ---- UI:分段切换真加载,漫画分类pill,占位页删除复用网格 ----
rep(r'''                                        .clickable { comic = isComic }) {''',
r'''                                        .clickable {
                                            if (comic != isComic) {
                                                if (isComic) loadComicCategory(
                                                    comicCatName64, comicCatPath64)
                                                else loadCategory(catName, catPath)
                                            }
                                        }) {''')
rep(r'''                    // [64v9] ReadingCatsBar64 分类行常显(搜索态也不藏)+显式高度,防LazyRow在Column里被压没
                    if (!comic) LazyRow(''',
r'''                    // [64v25] 漫画分类行,成人分类后宫不进pill
                    if (comic) LazyRow(
                        modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64 * 16)
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingCompactSpacing64),
                        horizontalArrangement = Arrangement.spacedBy(ReadingCompactSpacing64)) {
                        items(ReadingComicCats64, key = { it.first }) { (name, path) ->
                            Surface(shape = CircleShape,
                                color = if (comicCatName64 == name && !searching)
                                    MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainerHigh,
                                shadowElevation = ReadingBaseSpacing64 * 0,
                                modifier = Modifier.height(ReadingTouchMin64)
                                    .clip(CircleShape)
                                    .clickable { loadComicCategory(name, path) }) {
                                Box(modifier = Modifier.fillMaxHeight(),
                                    contentAlignment = Alignment.Center) {
                                    Text(name, maxLines = 1, softWrap = false,
                                        style = MaterialTheme.typography.labelLarge,
                                        modifier = Modifier.padding(
                                        horizontal = ReadingContentSpacing64),
                                        color = if (comicCatName64 == name && !searching)
                                            MaterialTheme.colorScheme.onPrimaryContainer
                                            else MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }
                        }
                    }
                    // [64v9] ReadingCatsBar64 分类行常显(搜索态也不藏)+显式高度,防LazyRow在Column里被压没
                    if (!comic) LazyRow(''')
rep(r'''                    if (comic) Column(modifier = Modifier.fillMaxSize(),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Center) {
                        Icon(Icons.Filled.Explore, contentDescription = null,
                            modifier = Modifier.size(ReadingTouchMin64),
                            tint = MaterialTheme.colorScheme.onSurfaceVariant)
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Text("漫画下个版本来", color = MaterialTheme.colorScheme.onSurfaceVariant)
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Button(onClick = { comic = false }) { Text("先看小说") }
                    } else if (searching) LazyColumn(''',
r'''                    if (searching) LazyColumn(''')
rep(r'''                            Text(if (catName == "推荐") "热门推荐" else catName + "小说", style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                            Text(books.size.toString() + "部 · bqquge.org · v25", color = MaterialTheme.colorScheme.onSurfaceVariant,''',
r'''                            Text(if (comic) comicCatName64 + "漫画"
                                else if (catName == "推荐") "热门推荐" else catName + "小说",
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                            Text(books.size.toString() + "部 · " +
                                (if (comic) "cn.bzmanga.com" else "bqquge.org") + " · v25",
                                color = MaterialTheme.colorScheme.onSurfaceVariant,''')
rep(r'''                                else if (moreError != null) Button(onClick = { loadMore() },
                                    modifier = Modifier.fillMaxWidth()) { Text(moreError ?: "重试") }
                                else if (!hasMore) Text("没有更多了",''',
r'''                                else if (moreError != null) Button(onClick = {
                                    if (comic) loadMoreComic() else loadMore() },
                                    modifier = Modifier.fillMaxWidth()) { Text(moreError ?: "重试") }
                                else if (!(if (comic) comicHasMore64 else hasMore)) Text("没有更多了",''')
# 搜索清除回当前分段
rep(r'''                            if (query.isNotEmpty()) IconButton(onClick = { query = ""; loadHome() }) {''',
r'''                            if (query.isNotEmpty()) IconButton(onClick = { query = ""; loadHome() }) {''')
# 详情来源标签按kind
rep(r'''                                            Text("bqquge.org",''',
r'''                                            Text(if (d.kind == "comic") "cn.bzmanga.com" else "bqquge.org",''')
# 书架/历史点击带kind,行内漫画标记
rep(r'''                                        openBook(Book64(entry.title, entry.author,
                                            entry.cover, entry.url))
                                    }
                                    .padding(vertical = ReadingContentSpacing64)) {
                                AsyncImage(model = entry.cover, contentDescription = entry.title,
                                    modifier = Modifier.width(ReadingThumbWidth64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64))
                                        .background(MaterialTheme.colorScheme.surfaceContainerHigh),
                                    contentScale = ContentScale.Crop)
                                Column(modifier = Modifier.weight(1f)
                                    .padding(start = ReadingContentSpacing64)) {
                                    Row(verticalAlignment = Alignment.CenterVertically) {''',
r'''                                        openBook(Book64(entry.title, entry.author,
                                            entry.cover, entry.url, kind = entry.kind))
                                    }
                                    .padding(vertical = ReadingContentSpacing64)) {
                                AsyncImage(model = entry.cover, contentDescription = entry.title,
                                    modifier = Modifier.width(ReadingThumbWidth64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64))
                                        .background(MaterialTheme.colorScheme.surfaceContainerHigh),
                                    contentScale = ContentScale.Crop)
                                Column(modifier = Modifier.weight(1f)
                                    .padding(start = ReadingContentSpacing64)) {
                                    Row(verticalAlignment = Alignment.CenterVertically) {''')
rep(r'''                                    Text(metaLine64(entry.author, entry.status, entry.category,
                                        entry.wordCount), maxLines = 1,''',
r'''                                    Text(metaLine64(entry.author,
                                        if (entry.kind == "comic") "漫画" else "",
                                        entry.status, entry.category,
                                        entry.wordCount), maxLines = 1,''')
rep(r'''                                        openBook(Book64(entry.title, entry.author,
                                            entry.cover, entry.url))
                                        pendingChapter64 = entry.chapterIdx''',
r'''                                        openBook(Book64(entry.title, entry.author,
                                            entry.cover, entry.url, kind = entry.kind))
                                        pendingChapter64 = entry.chapterIdx''')

# ---- 阅读器图片分支:竖向连续图,失败占位底色,点按呼出工具栏同口径 ----
rep(r'''                    if (loading && content.isBlank()) Column(modifier = Modifier.align(Alignment.Center),''',
r'''                    if (loading && content.isBlank() && comicImages64.isEmpty())
                        Column(modifier = Modifier.align(Alignment.Center),''')
rep(r'''                        Text("正在加载正文…", color = readerFg)''',
r'''                        Text(if (detail?.kind == "comic") "正在加载漫画…" else "正在加载正文…",
                            color = readerFg)''')
rep(r'''                    else if (error != null && content.isBlank()) Column(''',
r'''                    else if (error != null && content.isBlank() && comicImages64.isEmpty()) Column(''')
rep(r'''                        itemsIndexed(paras, key = { index, _ -> index }) { _, p ->''',
r'''                        if (detail?.kind == "comic") itemsIndexed(comicImages64,
                            key = { index, _ -> "img" + index + ":" + comicImgRetry64 }) { _, img ->
                            if (img.startsWith("◆ ")) Text(img.removePrefix("◆ "),
                                color = readerFg, fontWeight = FontWeight.Bold,
                                fontSize = (fontSp + 4f).sp,
                                modifier = Modifier.padding(vertical = ReadingErrorSpacing64))
                            else AsyncImage(model = img, contentDescription = chapterTitle,
                                modifier = Modifier.fillMaxWidth()
                                    .background(readerSelBg64),
                                contentScale = ContentScale.FillWidth)
                        }
                        itemsIndexed(paras, key = { index, _ -> index }) { _, p ->''')
# 尾部重试:漫画尾部错误重试下一章
rep(r'''                                    Button(onClick = { retryReaderTail64() }, colors = ButtonDefaults.buttonColors(containerColor = readerFg, contentColor = readerBg)) { Text("重试加载后续") }''',
r'''                                    Button(onClick = {
                                        if (detail?.kind == "comic") openChapter(chapterIdx, true)
                                        else retryReaderTail64() },
                                        colors = ButtonDefaults.buttonColors(containerColor = readerFg, contentColor = readerBg)) { Text("重试加载后续") }''')

# 断言
for need25 in ("[64v25]","ReadingComic64","parseComicList64","parseComicDetail64",
               "parseComicImages64","openComicChapter","cn.bzmanga.com","v25"):
    if need25 not in cur: die25("终态缺失:"+need25)
if "漫画下个版本来" in cur: die25("漫画占位残留")
if "hougong" in cur: die25("成人分类后宫进了pill")
if cur.count("contentAlignment")>3: die25("contentAlignment只许Box内3处")
if re.search(r"(?m)^\s*#", cur): die25("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals)>3: die25("dp字面量超token定义:"+str(dp_literals))
if cur.count("{")!=cur.count("}"): die25("括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v25] OK")
PY64V25

# === 64 v26 漫画字段全拉:推荐/最新上架/地区/状态/全类别,列表最新章,详情类别,作者作品 [64v26] ===
python3 << 'PY64V26'
import pathlib, re, sys
def die26(m): print("[64v26] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die26("缺失ReadingHomeActivity,先跑64v1-v25")
cur=act.read_text(encoding="utf-8")
if "[64v26]" in cur and "ReadingComicMeta64" in cur:
    print("[64v26] 已应用，跳过"); sys.exit(0)
if "[64v25]" not in cur: die26("前置64v25未应用")
if "[64v26]" in cur or "ReadingComicMeta64" in cur: die26("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die26("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new)

rep("[64v24][64v25]", "[64v24][64v25][64v26]")
rep('" · v25"', '" · v26"')

# ---- 分类表全拉:推荐(首页)/最新上架/地区/状态/站内全类别,成人后宫整类不进 ----
rep(r'''private val ReadingComicCats64 = listOf(
    "全部" to "/classify", "热血" to "/classify?type=rexie", "玄幻" to "/classify?type=xuanhuan",
    "武侠" to "/classify?type=wuxia", "都市" to "/classify?type=dushi", "恋爱" to "/classify?type=lianai",
    "悬疑" to "/classify?type=xuanyi", "奇幻" to "/classify?type=qihuan", "穿越" to "/classify?type=chuanyue",
    "异能" to "/classify?type=yineng", "古风" to "/classify?type=gufeng", "搞笑" to "/classify?type=gaoxiao",
    "韩漫" to "/classify?region=kr", "完结" to "/classify?state=pub"
)''',
r'''// [64v26] ReadingComicMeta64 漫画字段全拉:推荐/最新上架/地区/状态/全类别,后宫不进
private val ReadingComicCats64 = listOf(
    "推荐" to "/", "最新上架" to "/list/new", "全部" to "/classify",
    "国漫" to "/classify?region=cn", "日漫" to "/classify?region=jp",
    "韩漫" to "/classify?region=kr", "欧美" to "/classify?region=en",
    "连载中" to "/classify?state=serial", "完结" to "/classify?state=pub",
    "热血" to "/classify?type=rexie", "玄幻" to "/classify?type=xuanhuan",
    "武侠" to "/classify?type=wuxia", "都市" to "/classify?type=dushi",
    "恋爱" to "/classify?type=lianai", "纯爱" to "/classify?type=chunai",
    "悬疑" to "/classify?type=xuanyi", "奇幻" to "/classify?type=qihuan",
    "穿越" to "/classify?type=chuanyue", "异能" to "/classify?type=yineng",
    "古风" to "/classify?type=gufeng", "搞笑" to "/classify?type=gaoxiao",
    "剧情" to "/classify?type=juqing", "科幻" to "/classify?type=kehuan",
    "冒险" to "/classify?type=mouxian", "推理" to "/classify?type=tuili",
    "格斗" to "/classify?type=gedou", "战争" to "/classify?type=zhanzheng",
    "大女主" to "/classify?type=danuzhu", "总裁" to "/classify?type=zongcai",
    "日常" to "/classify?type=richang", "少年" to "/classify?type=shaonian",
    "其它" to "/classify?type=qita"
)
// [64v26] 状态/地区筛选语义:完结/连载/地区pill下卡片状态类别由筛选口径给出,不编造
private fun comicHints64(path: String): Pair<String, String> = when {
    path.contains("state=pub") -> "已完结" to ""
    path.contains("state=serial") -> "连载中" to ""
    path.contains("region=cn") -> "" to "国漫"
    path.contains("region=jp") -> "" to "日漫"
    path.contains("region=kr") -> "" to "韩漫"
    path.contains("region=en") -> "" to "欧美"
    else -> "" to ""
}''')

# ---- 列表解析:首页卡small.tags是更新至最新章,分类/搜索卡是作者,分开拉 ----
rep(r'''// [64v25] ReadingComic64 漫画列表:封面amp-img首图,作者small.tags,类别tabs;成人拦截
private fun parseComicList64(html: String): List<Book64> {
    val doc = Jsoup.parse(html)
    return doc.select("div.comics-card").mapNotNull { item ->
        val a = item.selectFirst("a.comics-card__poster") ?: return@mapNotNull null
        val title = a.attr("title").trim().ifEmpty {
            item.selectFirst(".comics-card__title")?.text()?.trim() ?: "" }
        if (title.isEmpty()) return@mapNotNull null
        val href = a.attr("href").trim()
        val url = if (href.startsWith("http")) href else COMIC_BASE64 + href
        val cover = item.selectFirst("amp-img")?.attr("src")?.trim() ?: ""
        val author = item.selectFirst("small.tags")?.text()?.trim() ?: ""
        val category = item.select(".tabs .tab").joinToString(" ") { it.text().trim() }
        Book64(title, author, cover, url, "", "", category, "", "", "comic")
    }.distinctBy { it.url }.filterNot { adultBook64(it.title, it.author) }
}''',
r'''// [64v25] ReadingComic64 漫画列表:封面amp-img首图,作者small.tags,类别tabs;成人拦截
// [64v26] ReadingComicMeta64 首页推荐卡small.tags为更新至最新章,分类/搜索卡为作者
private fun parseComicList64(html: String, statusHint: String = "",
    categoryHint: String = ""): List<Book64> {
    val doc = Jsoup.parse(html)
    return doc.select("div.comics-card").mapNotNull { item ->
        val a = item.selectFirst("a.comics-card__poster") ?: return@mapNotNull null
        val title = a.attr("title").trim().ifEmpty {
            item.selectFirst(".comics-card__title")?.text()?.trim() ?: "" }
        if (title.isEmpty()) return@mapNotNull null
        val href = a.attr("href").trim()
        val url = if (href.startsWith("http")) href else COMIC_BASE64 + href
        val cover = item.selectFirst("amp-img")?.attr("src")?.trim() ?: ""
        val small = item.selectFirst("small.tags")?.text()?.trim() ?: ""
        val latest = if (small.startsWith("更新至"))
            small.removePrefix("更新至").trim() else ""
        val author = if (latest.isEmpty()) small else ""
        val tabs = item.select(".tabs .tab").map { it.text().trim() }
            .filter { it.isNotEmpty() }
        val category = (if (categoryHint.isNotEmpty() && categoryHint !in tabs)
            listOf(categoryHint) + tabs else tabs).joinToString(" ")
        Book64(title, author, cover, url, "", statusHint, category, "", latest, "comic")
    }.distinctBy { it.url }.filterNot { adultBook64(it.title, it.author) }
}''')

# ---- 详情解析:tag-list地区+类别,状态兜底,最新章兜底目录尾 ----
rep(r'''    val status = doc.selectFirst("meta[property=og:novel:status]")?.attr("content")?.trim() ?: ""''',
r'''    val tags64 = doc.select(".tag-list .tag").map { it.text().trim() }
        .filter { it.isNotEmpty() }
    // [64v26] ReadingComicMeta64 详情类别:tag-list地区+类型,状态tag不混入类别
    val status = (doc.selectFirst("meta[property=og:novel:status]")
        ?.attr("content")?.trim() ?: "").ifBlank {
        tags64.firstOrNull { it.contains("连载") || it.contains("完结") } ?: "" }
    val category = tags64.filterNot {
        it.contains("连载") || it.contains("完结") }.joinToString(" ").ifBlank {
        (doc.selectFirst("meta[property=og:novel:category]")
            ?.attr("content")?.trim() ?: "").replace(",", " ") }''')
rep(r'''    return Detail64(title, author, cover, intro, chapters, updated, status, "", "",
        latest, "comic")''',
r'''    return Detail64(title, author, cover, intro, chapters, updated, status, category, "",
        latest.ifBlank { chapters.lastOrNull()?.first ?: "" }, "comic")''')

# ---- 分类加载:推荐首页无分页不假装更多,hints透传首屏与加载更多 ----
rep(r'''        comicHasMore64 = true; loadingMore = false; moreError = null''',
r'''        comicHasMore64 = path != "/"; loadingMore = false; moreError = null''')
rep(r'''                val list = parseComicList64(fetchComic64(COMIC_BASE64 + path))''',
r'''                val hints64 = comicHints64(path)
                val list = parseComicList64(fetchComic64(COMIC_BASE64 + path),
                    hints64.first, hints64.second)''')
rep(r'''                val raw = parseComicList64(fetchComic64(
                    COMIC_BASE64 + comicCatPath64 + sep + "page=" + next))''',
r'''                val hints64 = comicHints64(comicCatPath64)
                val raw = parseComicList64(fetchComic64(
                    COMIC_BASE64 + comicCatPath64 + sep + "page=" + next),
                    hints64.first, hints64.second)''')

# ---- 发现标题:地区/最新上架不拼漫画后缀 ----
rep(r'''                            Text(if (comic) comicCatName64 + "漫画"''',
r'''                            Text(if (comic) when (comicCatName64) {
                                "最新上架", "国漫", "日漫", "韩漫", "欧美" -> comicCatName64
                                else -> comicCatName64 + "漫画"
                            }''')

# ---- 网格卡:漫画带类别,小说口径不动 ----
rep(r'''                                    Text(metaLine64(book.author, book.status), maxLines = 1,''',
r'''                                    Text(metaLine64(book.author, book.status,
                                        if (book.kind == "comic") book.category else ""),
                                        maxLines = 1,''')

# ---- 详情作者可点:漫画作者名搜索出同作者作品,小说不动 ----
rep(r'''                                    Text(d.author, color = MaterialTheme.colorScheme.onSurfaceVariant)''',
r'''                                    if (d.kind == "comic" && d.author.isNotBlank())
                                        Text(d.author + " ›",
                                            color = MaterialTheme.colorScheme.primary,
                                            modifier = Modifier
                                                .clip(RoundedCornerShape(ReadingCoverCorner64))
                                                .clickable {
                                                    query = d.author; comic = true; search()
                                                }
                                                .padding(vertical = ReadingBaseSpacing64))
                                    else Text(d.author,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant)''')

# 断言
for need26 in ("[64v26]","ReadingComicMeta64","comicHints64","更新至","/list/new",
               "state=serial","region=cn","tag-list","v26"):
    if need26 not in cur: die26("终态缺失:"+need26)
if "hougong" in cur: die26("成人分类后宫进了pill")
if cur.count("safeLatest64(")!=5: die26("safeLatest64定义+四处显示计数不符:%d"%cur.count("safeLatest64("))
if cur.count("contentAlignment")>3: die26("contentAlignment只许Box内3处")
if re.search(r"(?m)^\s*#", cur): die26("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals)>3: die26("dp字面量超token定义:"+str(dp_literals))
if cur.count("{")!=cur.count("}"): die26("括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v26] OK")
PY64V26

# === 64 v27 审计修复:成人遮蔽词表标签+状态机+漫画图占位重试+P2顺手 [64v27] ===
python3 << 'PY64V27'
import pathlib, re, sys
def die27(m): print("[64v27] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die27("缺失ReadingHomeActivity,先跑64v1-v26")
cur=act.read_text(encoding="utf-8")
if "[64v27]" in cur and "ReadingAuditFix27" in cur:
    print("[64v27] 已应用，跳过"); sys.exit(0)
if "[64v26]" not in cur: die27("前置64v26未应用")
if "[64v27]" in cur or "ReadingAuditFix27" in cur: die27("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die27("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new)

rep("[64v25][64v26]", "[64v25][64v26][64v27]")
rep('" · v26"', '" · v27"')

# ---- 成人批:归一化补全角/标点,词表补核心词,强奸升强词 ----
rep(r'''// [64v21] ReadingAuditFix21 匹配归一化:小写+去空格,高h/18 禁等变体同拦
private fun normAdult64(text: String): String =
    text.lowercase().replace(Regex("[\\s　]+"), "")''',
r'''// [64v21] ReadingAuditFix21 匹配归一化:小写+去空格,高h/18 禁等变体同拦
// [64v27] ReadingAuditFix27 归一化补全角转半角+去标点符号,成·人/18＋/Ｒ１８等变体同拦
private fun normAdult64(text: String): String {
    val half = text.map { ch -> when {
        ch in '０'..'９' -> '0' + (ch - '０')
        ch in 'Ａ'..'Ｚ' -> 'A' + (ch - 'Ａ')
        ch in 'ａ'..'ｚ' -> 'a' + (ch - 'ａ')
        ch == '＋' -> '+'
        else -> ch
    } }.joinToString("")
    return half.lowercase().replace(Regex("[^\\p{L}\\p{N}+]+"), "")
}''')
rep(r'''    "兄妹亂", "姐弟亂", "床戏", "床戲", "成人片", "黄片", "黃片", "里番", "工口", "H漫")''',
r'''    "兄妹亂", "姐弟亂", "床戏", "床戲", "成人片", "黄片", "黃片", "里番", "工口", "H漫",
    "成人", "18+", "R18", "限制级", "限制級", "无码", "無碼", "黄漫", "黃漫", "肉漫",
    "本子", "强奸", "強姦")''')
rep(r'''    "调教", "欲女", "强奸", "調教", "慾女", "強姦", "透视", "透視", "情欲", "情慾",''',
r'''    "调教", "欲女", "調教", "慾女", "透视", "透視", "情欲", "情慾",''')

# ---- 成人批:类别/标签参与判定,后宫等成人向标签卡片直接拦;简介强词一票 ----
rep(r'''private val AdultStrongNorm64 = AdultStrong64.map { normAdult64(it) }''',
r'''// [64v27] ReadingAuditFix27 成人向类别/标签:命中整书拦,普通类别(总裁/恋爱等)不误杀
private val AdultCategory64 = listOf(
    "后宫", "後宮", "双修", "雙修", "合欢", "合歡", "采补", "採補", "春宫", "春宮")
private val AdultCategoryNorm64 = AdultCategory64.map { normAdult64(it) }
private val AdultStrongNorm64 = AdultStrong64.map { normAdult64(it) }''')
rep(r'''private fun adultBook64(title: String, author: String): Boolean =
    adultStrongHit64(title) || adultStrongHit64(author) || adultWeakCount64(title) >= 3''',
r'''private fun adultCategory64(category: String): Boolean =
    adultStrongHit64(category) ||
        AdultCategoryNorm64.any { normAdult64(category).contains(it) }
private fun adultBook64(title: String, author: String, category: String = ""): Boolean =
    adultStrongHit64(title) || adultStrongHit64(author) || adultWeakCount64(title) >= 3 ||
        adultCategory64(category)''')
rep(r'''private fun adultDetail64(d: Detail64): Boolean =
    adultBook64(d.title, d.author) || adultWeakCount64(d.intro) >= 6 ||
        (adultStrongHit64(d.intro) && adultWeakCount64(d.intro) >= 3)''',
r'''private fun adultDetail64(d: Detail64): Boolean =
    adultBook64(d.title, d.author, d.category) || adultStrongHit64(d.intro) ||
        adultWeakCount64(d.intro) >= 6''')
# 列表/存量/详情入口类别透传
rep(r'''    }.distinctBy { it.url }.filterNot { adultBook64(it.title, it.author) } // [64v20] 列表成人拦截''',
r'''    }.distinctBy { it.url }.filterNot { adultBook64(it.title, it.author, it.category) } // [64v20] 列表成人拦截''')
rep(r'''    }.distinctBy { it.url }.filterNot { adultBook64(it.title, it.author) }
}
// [64v25] 漫画详情''',
r'''    }.distinctBy { it.url }.filterNot { adultBook64(it.title, it.author, it.category) }
}
// [64v25] 漫画详情''')
rep(r'''        }.filterNot { adultBook64(it.title, it.author) }.distinctBy { it.url }''',
r'''        }.filterNot { adultBook64(it.title, it.author, it.category) }.distinctBy { it.url }''')
rep(r'''        if (currentBookUrl.isEmpty() || adultBook64(d.title, d.author) ||''',
r'''        if (currentBookUrl.isEmpty() || adultBook64(d.title, d.author, d.category) ||''')
rep(r'''        if (adultBook64(book.title, book.author)) {''',
r'''        if (adultBook64(book.title, book.author, book.category)) {''')
rep(r'''                                        openBook(Book64(entry.title, entry.author,
                                            entry.cover, entry.url, kind = entry.kind))
                                    }
                                    .padding(vertical = ReadingContentSpacing64)) {
                                AsyncImage(model = entry.cover, contentDescription = entry.title,
                                    modifier = Modifier.width(ReadingThumbWidth64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64))
                                        .background(MaterialTheme.colorScheme.surfaceContainerHigh),
                                    contentScale = ContentScale.Crop)
                                Column(modifier = Modifier.weight(1f)''',
r'''                                        openBook(Book64(entry.title, entry.author,
                                            entry.cover, entry.url, category = entry.category,
                                            kind = entry.kind))
                                    }
                                    .padding(vertical = ReadingContentSpacing64)) {
                                AsyncImage(model = entry.cover, contentDescription = entry.title,
                                    modifier = Modifier.width(ReadingThumbWidth64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64))
                                        .background(MaterialTheme.colorScheme.surfaceContainerHigh),
                                    contentScale = ContentScale.Crop)
                                Column(modifier = Modifier.weight(1f)''')

# ---- 成人批:目录/TOC/阅读标题/章分隔章名遮蔽,点开仍走拦截明说 ----
rep(r'''                            Text(chapterTitle, color = readerFg, fontWeight = FontWeight.Bold,''',
r'''                            Text(safeLatest64(chapterTitle), color = readerFg, fontWeight = FontWeight.Bold,''')
rep(r'''                                        Text(chapterTitle, maxLines = 1, overflow = TextOverflow.Ellipsis,''',
r'''                                        Text(safeLatest64(chapterTitle), maxLines = 1, overflow = TextOverflow.Ellipsis,''')
rep(r'''                                        Text(ch.first, maxLines = 1, overflow = TextOverflow.Ellipsis,''',
r'''                                        Text(safeLatest64(ch.first), maxLines = 1, overflow = TextOverflow.Ellipsis,''')
rep(r'''                                Text(iv.value.first, maxLines = 1, overflow = TextOverflow.Ellipsis,''',
r'''                                Text(safeLatest64(iv.value.first), maxLines = 1, overflow = TextOverflow.Ellipsis,''')
rep(r'''                            if (img.startsWith("◆ ")) Text(img.removePrefix("◆ "),''',
r'''                            if (img.startsWith("◆ ")) Text(safeLatest64(img.removePrefix("◆ ")),''')
rep(r'''                            if (p.startsWith("◆ ")) Text(p.removePrefix("◆ "), color = readerFg,''',
r'''                            if (p.startsWith("◆ ")) Text(safeLatest64(p.removePrefix("◆ ")), color = readerFg,''')

# ---- P2:分隔符清洗url/cover/kind,书架上限200 ----
rep(r'''    listOf(e.url, cleanField64(e.title), cleanField64(e.author), e.cover, e.total.toString(),''',
r'''    listOf(cleanField64(e.url), cleanField64(e.title), cleanField64(e.author),
        cleanField64(e.cover), e.total.toString(),''')
rep(r'''        cleanField64(e.latestChapter), e.kind).joinToString("\u0001")''',
r'''        cleanField64(e.latestChapter), cleanField64(e.kind)).joinToString("\u0001")''')
rep(r'''    listOf(e.url, cleanField64(e.title), cleanField64(e.author), e.cover,''',
r'''    listOf(cleanField64(e.url), cleanField64(e.title), cleanField64(e.author),
        cleanField64(e.cover),''')
rep(r'''        e.time.toString(), e.kind).joinToString("\u0001")''',
r'''        e.time.toString(), cleanField64(e.kind)).joinToString("\u0001")''')
rep(r'''        val sorted = list.sortedWith(
            compareByDescending<Shelf64> { it.lastRead }.thenByDescending { it.added })''',
r'''        val sorted = list.sortedWith(
            compareByDescending<Shelf64> { it.lastRead }.thenByDescending { it.added })
            .take(200) // [64v27] 书架上限200,超限丢最旧''')

# ---- 状态机:kind书单校验,表与分段不一致不显示不串 ----
rep(r'''    var homeLoadedOnce64 by remember { mutableStateOf(false) } // [64v24] ReadingKeepList64 首次加载完成标记,骨架只许首次无数据''',
r'''    var homeLoadedOnce64 by remember { mutableStateOf(false) } // [64v24] ReadingKeepList64 首次加载完成标记,骨架只许首次无数据
    var booksKind64 by remember { mutableStateOf("") } // [64v27] ReadingAuditFix27 书单kind,小说空串漫画comic,标题与表不一致不显示''')
rep(r'''                books = list; homeLoadedOnce64 = true // [64v24] 成功才整表替换,失败保留旧书单''',
r'''                books = list; booksKind64 = ""; homeLoadedOnce64 = true // [64v24] 成功才整表替换,失败保留旧书单''')
rep(r'''                books = list; homeLoadedOnce64 = true
                if (list.isEmpty()) error = "这个分类暂时没抓到漫画，换个分类或重试"''',
r'''                books = list; booksKind64 = "comic"; homeLoadedOnce64 = true
                if (list.isEmpty()) error = "这个分类暂时没抓到漫画，换个分类或重试"''')
rep(r'''                books = list; homeLoadedOnce64 = true // [64v24] 搜索成功才整表替换,失败保留旧结果''',
r'''                books = list; booksKind64 = if (comicSearch64) "comic" else ""
                homeLoadedOnce64 = true // [64v24] 搜索成功才整表替换,失败保留旧结果''')
rep(r'''    fun loadHome() { if (comic) loadComicCategory(comicCatName64, comicCatPath64)
        else loadCategory(catName, catPath) }''',
r'''    fun loadHome() { if (comic) loadComicCategory(comicCatName64, comicCatPath64)
        else loadCategory(catName, catPath) }
    // [64v27] ReadingAuditFix27 回发现页:书单kind与分段不一致重载,不串表
    fun returnHome64() {
        job?.cancel(); loading = false; loadingMore = false; error = null
        pendingChapter64 = -1; pendingUrl64 = ""
        screen = "home"; searching = detailFromSearch64
        if ((booksKind64 == "comic") != comic) loadHome()
    }''')
rep(r'''        if (loading || loadingMore || searching || !comic || !comicHasMore64) return''',
r'''        if (loading || loadingMore || searching || !comic || !comicHasMore64 ||
            booksKind64 != "comic") return''')
rep(r'''        if (loading || loadingMore || searching || comic || !hasMore) return''',
r'''        if (loading || loadingMore || searching || comic || !hasMore ||
            booksKind64 == "comic") return''')
rep(r'''            screen == "detail" -> {
                job?.cancel(); loading = false; loadingMore = false; error = null
                pendingChapter64 = -1; pendingUrl64 = ""
                screen = "home"; searching = detailFromSearch64
            }''',
r'''            screen == "detail" -> returnHome64()''')
rep(r'''                if (screen != "home") IconButton(onClick = {
                    job?.cancel(); loading = false; loadingMore = false; error = null
                    pendingChapter64 = -1; pendingUrl64 = ""
                    screen = "home"; searching = detailFromSearch64
                }) {''',
r'''                if (screen != "home") IconButton(onClick = { returnHome64() }) {''')
rep(r'''                        Button(onClick = {
                            blocked64 = false; pendingChapter64 = -1; pendingUrl64 = ""
                            screen = "home"; searching = detailFromSearch64
                        }) { Text("返回") }''',
r'''                        Button(onClick = { blocked64 = false; returnHome64() }) { Text("返回") }''')
rep(r'''    Scaffold(
        containerColor''',
r'''    // [64v27] ReadingAuditFix27 发现页只显示与当前分段kind一致的书单
    val shownBooks64 = if ((booksKind64 == "comic") == comic) books else emptyList()
    Scaffold(
        containerColor''')
rep(r'''                        items(books, key = { it.url }) { book ->
                            Row(modifier = Modifier.fillMaxWidth().clickable { openBook(book) }''',
r'''                        items(shownBooks64, key = { it.url }) { book ->
                            Row(modifier = Modifier.fillMaxWidth().clickable { openBook(book) }''')
rep(r'''                            Text(books.size.toString() + "部 · " +''',
r'''                            Text(shownBooks64.size.toString() + "部 · " +''')
rep(r'''                            items(books, key = { it.url }) { book ->
                                Column(modifier = Modifier.clickable { openBook(book) }) {''',
r'''                            items(shownBooks64, key = { it.url }) { book ->
                                Column(modifier = Modifier.clickable { openBook(book) }) {''')
rep(r'''                            item(span = { GridItemSpan(3) }) {
                                if (loadingMore) Text("加载中…",''',
r'''                            item(span = { GridItemSpan(3) }) {
                                if (shownBooks64.isEmpty()) Text(
                                    if (loading) "加载中…" else "暂无内容",
                                    modifier = Modifier.padding(ReadingContentSpacing64),
                                    color = MaterialTheme.colorScheme.onSurfaceVariant)
                                else if (loadingMore) Text("加载中…",''')

# ---- 状态机:pending加loading key,loadMore失败不自动重试 ----
rep(r'''    LaunchedEffect(detail, pendingChapter64, pendingUrl64, currentBookUrl, screen) {''',
r'''    LaunchedEffect(detail, pendingChapter64, pendingUrl64, currentBookUrl, screen, loading) {''')
rep(r'''    LaunchedEffect(homeGridState, books.size, hasMore, comicHasMore64, loadingMore, searching, comic) {''',
r'''    LaunchedEffect(homeGridState, books.size, hasMore, comicHasMore64, loadingMore, searching, comic,
        moreError, booksKind64) {''')
rep(r'''            if (!searching && books.size > 6 && !loadingMore && firstVisible > 0 &&''',
r'''            if (!searching && moreError == null && (booksKind64 == "comic") == comic &&
                books.size > 6 && !loadingMore && firstVisible > 0 &&''')

# ---- 状态机:位置持久化门控,滚动到目标前不写旧位 ----
rep(r'''    LaunchedEffect(readerState, screen, chapterIdx, currentBookUrl, chapterStarts64) {
        snapshotFlow { readerState.firstVisibleItemIndex }.collect { pos ->
            if (screen == "reader" && currentBookUrl.isNotEmpty() && chapterIdx >= 0) {''',
r'''    LaunchedEffect(readerState, screen, chapterIdx, currentBookUrl, chapterStarts64,
        loading, readerScrollTarget64, content.length, comicImages64.size) {
        snapshotFlow { readerState.firstVisibleItemIndex }.collect { pos ->
            // [64v27] ReadingAuditFix27 加载中/待滚动定位时不落盘,防旧位置覆盖新章续读
            if (screen == "reader" && !loading && readerScrollTarget64 < 0 &&
                (content.isNotBlank() || comicImages64.isNotEmpty()) &&
                currentBookUrl.isNotEmpty() && chapterIdx >= 0) {''')

# ---- 状态机:漫画哨兵去掉,空章尾部明说,记录门控 ----
rep(r'''                if (imgs.isEmpty()) error = "本章图片为空，源站可能改版"''',
r'''                if (imgs.isEmpty()) {
                    if (append && comicImages64.isNotEmpty())
                        readerTailError = "下一章图片为空，源站可能改版，可重试或点下一章跳过"
                    else error = "本章图片为空，源站可能改版"
                }''')
rep(r'''                    comicImages64 = if (append)
                        comicImages64 + listOf("◆ " + ch.first) + imgs else imgs
                    content = "comic"''',
r'''                    comicImages64 = if (append)
                        comicImages64 + listOf("◆ " + ch.first) + imgs else imgs
                    content = "" // [64v27] ReadingAuditFix27 去哨兵文字,漫画正文段落恒空''')
rep(r'''                if (error == null && readerBlocked64 == null && comicImages64.isNotEmpty())
                    recordHistory64(idx, ch.first)''',
r'''                if (error == null && readerTailError == null && readerBlocked64 == null &&
                    comicImages64.isNotEmpty()) recordHistory64(idx, ch.first)''')
rep(r'''        readerScrolled64 = false; readerVisited64 = emptySet()''',
r'''        readerScrolled64 = false; readerVisited64 = emptySet(); nextPage = null''')
rep(r'''                    if (full.isBlank()) error = "正文为空，源站可能改版"''',
r'''                    if (full.isBlank()) {
                        if (append && prevContent64.isNotBlank())
                            readerTailError = "下一章正文为空，源站可能改版，可重试或点下一章跳过"
                        else error = "正文为空，源站可能改版"
                    }''')
rep(r'''                if (error == null && readerBlocked64 == null && content.isNotBlank())
                    recordHistory64(idx, ch.first)''',
r'''                if (error == null && readerTailError == null && readerBlocked64 == null &&
                    content.isNotBlank()) recordHistory64(idx, ch.first)''')
rep(r'''                if (error == null && readerBlocked64 == null) preloadNext64(idx)''',
r'''                if (error == null && readerTailError == null && readerBlocked64 == null)
                    preloadNext64(idx)''')

# ---- 状态机:尾部重试死按钮,nextPage为空重开append,超30页按批继续 ----
rep(r'''    fun retryReaderTail64() {
        val start = nextPage ?: return''',
r'''    fun retryReaderTail64() {
        val start = nextPage
        if (start == null) {
            // [64v27] ReadingAuditFix27 append首分页失败/空章无nextPage,重开本章append真重试
            if (chapterIdx >= 0) openChapter(chapterIdx, true)
            return
        }''')
rep(r'''                var blockedTail64 = false
                while (url != null && url !in visited && visited.size < 30) {
                    visited.add(url)''',
r'''                var blockedTail64 = false
                var batch64 = 0 // [64v27] 按批30页,visited只防环不锁死继续加载
                while (url != null && url !in visited && batch64 < 30) {
                    visited.add(url); batch64 += 1''')

# ---- 漫画图片占位比例+失败重试 ----
rep(r'''                            else AsyncImage(model = img, contentDescription = chapterTitle,
                                modifier = Modifier.fillMaxWidth()
                                    .background(readerSelBg64),
                                contentScale = ContentScale.FillWidth)''',
r'''                            else {
                                // [64v27] ReadingAuditFix27 图片占位比例防塌陷,失败点重试递增key重载
                                var imgState64 by remember(img, comicImgRetry64) {
                                    mutableStateOf(0) }
                                Box(modifier = Modifier.fillMaxWidth()
                                    .then(if (imgState64 == 1) Modifier
                                        else Modifier.aspectRatio(ReadingCoverAspectRatio64))
                                    .background(readerSelBg64),
                                    contentAlignment = Alignment.Center) {
                                    AsyncImage(model = img,
                                        contentDescription = safeLatest64(chapterTitle),
                                        modifier = Modifier.fillMaxWidth(),
                                        contentScale = ContentScale.FillWidth,
                                        onSuccess = { imgState64 = 1 },
                                        onError = { imgState64 = 2 })
                                    if (imgState64 == 2) TextButton(
                                        onClick = { comicImgRetry64 += 1 },
                                        modifier = Modifier.height(ReadingTouchMin64)) {
                                        Text("图片加载失败，点重试", color = readerFg)
                                    }
                                }
                            }''')

# ---- P2:作者触控区48dp,简介短不摆设展开按钮 ----
rep(r'''                                    if (d.kind == "comic" && d.author.isNotBlank())
                                        Text(d.author + " ›",
                                            color = MaterialTheme.colorScheme.primary,
                                            modifier = Modifier
                                                .clip(RoundedCornerShape(ReadingCoverCorner64))
                                                .clickable {
                                                    query = d.author; comic = true; search()
                                                }
                                                .padding(vertical = ReadingBaseSpacing64))''',
r'''                                    if (d.kind == "comic" && d.author.isNotBlank())
                                        Box(modifier = Modifier.height(ReadingTouchMin64)
                                            .clip(RoundedCornerShape(ReadingCoverCorner64))
                                            .clickable {
                                                query = d.author; comic = true; search()
                                            },
                                            contentAlignment = Alignment.CenterStart) {
                                            Text(d.author + " ›",
                                                color = MaterialTheme.colorScheme.primary)
                                        }''')
rep(r'''                            TextButton(onClick = { introOpen = !introOpen }) {
                                Text(if (introOpen) "收起" else "展开")
                            }''',
r'''                            if (d.intro.length > 90) TextButton(
                                onClick = { introOpen = !introOpen }) {
                                Text(if (introOpen) "收起" else "展开")
                            }''')

# 断言
for need27 in ("[64v27]","ReadingAuditFix27","adultCategory64","booksKind64",
               "shownBooks64","returnHome64","imgState64","batch64","v27"):
    if need27 not in cur: die27("终态缺失:"+need27)
if 'content = "comic"' in cur: die27("漫画哨兵文字残留")
if "hougong" in cur: die27("成人分类拼音进了pill")
if cur.count("safeLatest64(")!=12: die27("safeLatest64定义+十一处显示计数不符:%d"%cur.count("safeLatest64("))
if cur.count("Text(chapterTitle")!=0 or cur.count("Text(ch.first")!=0 or \
   cur.count("Text(iv.value.first")!=0: die27("章名裸显残留")
if cur.count("contentAlignment")!=5: die27("contentAlignment只许Box内5处")
if re.search(r"(?m)^\s*#", cur): die27("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals)>3: die27("dp字面量超token定义:"+str(dp_literals))
if cur.count("{")!=cur.count("}"): die27("括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v27] OK")
PY64V27

# === 64 v28 编译修复:loadHome/returnHome64移到loadComicCategory定义后,局部函数不可前向引用 [64v28] ===
python3 << 'PY64V28'
import pathlib, re, sys
def die28(m): print("[64v28] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die28("缺失ReadingHomeActivity,先跑64v1-v27")
cur=act.read_text(encoding="utf-8")
if "[64v28]" in cur and "ReadingCompileFix28" in cur:
    print("[64v28] 已应用，跳过"); sys.exit(0)
if "[64v27]" not in cur: die28("前置64v27未应用")
if "[64v28]" in cur or "ReadingCompileFix28" in cur: die28("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die28("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new)

rep("[64v26][64v27]", "[64v26][64v27][64v28]")
rep('" · v27"', '" · v28"')

# 真因:loadHome在loadComicCategory定义之前调用它,Kotlin局部函数不可前向引用
# 修法:loadHome+returnHome64整块移到loadComicCategory之后(loadMoreComic之前),逻辑零改动
block28 = r'''    fun loadHome() { if (comic) loadComicCategory(comicCatName64, comicCatPath64)
        else loadCategory(catName, catPath) }
    // [64v27] ReadingAuditFix27 回发现页:书单kind与分段不一致重载,不串表
    fun returnHome64() {
        job?.cancel(); loading = false; loadingMore = false; error = null
        pendingChapter64 = -1; pendingUrl64 = ""
        screen = "home"; searching = detailFromSearch64
        if ((booksKind64 == "comic") != comic) loadHome()
    }
'''
rep(block28, "")
rep(r'''    fun loadMoreComic() {''',
    "    // [64v28] ReadingCompileFix28 loadHome/returnHome64在loadComicCategory定义后,局部函数不可前向引用\n"
    + block28 + r'''    fun loadMoreComic() {''')

# 断言:定义顺序与计数,同类局部前向引用清零
for need28 in ("[64v28]","ReadingCompileFix28","v28"):
    if need28 not in cur: die28("终态缺失:"+need28)
if cur.count("fun loadHome()")!=1 or cur.count("fun returnHome64()")!=1 or \
   cur.count("fun loadComicCategory(")!=1: die28("函数定义计数不符")
if not (cur.index("fun loadComicCategory(") < cur.index("fun loadHome()")
        < cur.index("fun returnHome64()") < cur.index("fun loadMoreComic()")):
    die28("定义顺序仍前向引用")
lines28 = cur.splitlines()
defs28 = {}
for i28, l28 in enumerate(lines28):
    m28 = re.match(r"^    fun (\w+)\s*\(", l28)
    if m28: defs28.setdefault(m28.group(1), i28)
for name28, def28 in defs28.items():
    for i28, l28 in enumerate(lines28[:def28]):
        if re.search(r"\b"+name28+r"\s*\(", l28) and not l28.lstrip().startswith("//"):
            die28("局部函数前向引用残留:%s 调用行%d 定义行%d"%(name28,i28+1,def28+1))
if re.search(r"(?m)^\s*#", cur): die28("Kotlin产物出现#行")
if cur.count("{")!=cur.count("}"): die28("括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v28] OK")
PY64V28

# === 64 v29 漫画阅读页独立comicReader+三档模式+双击缩放+每部记模式 [64v29] ===
python3 << 'PY64V29'
import pathlib, re, sys
def die29(m): print("[64v29] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die29("缺失ReadingHomeActivity,先跑64v1-v28")
cur=act.read_text(encoding="utf-8")
if "[64v29]" in cur and "ReadingComicReader29" in cur:
    print("[64v29] 已应用，跳过"); sys.exit(0)
if "[64v28]" not in cur: die29("前置64v28未应用")
if "[64v29]" in cur or "ReadingComicReader29" in cur: die29("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die29("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new)

rep("[64v27][64v28]", "[64v27][64v28][64v29]")
rep('" · v28"', '" · v29"')

# 手势/缩放 import
rep("import androidx.compose.foundation.clickable\n",
    "import androidx.compose.foundation.clickable\n"
    "import androidx.compose.foundation.gestures.detectHorizontalDragGestures\n"
    "import androidx.compose.foundation.gestures.detectTapGestures\n"
    "import androidx.compose.foundation.gestures.detectTransformGestures\n")
rep("import androidx.compose.ui.draw.clip\n",
    "import androidx.compose.ui.draw.clip\n"
    "import androidx.compose.ui.graphics.graphicsLayer\n")

# 漫画阅读页独立状态:模式0滚动1左翻2右翻,页码/缩放/拖动/工具栏目录设置全独立
rep("    var comicImgRetry64 by remember { mutableStateOf(0) }\n",
    "    var comicImgRetry64 by remember { mutableStateOf(0) }\n"
    "    // [64v29] ReadingComicReader29 漫画独立阅读页状态,与小说barsOn/tocOn/setOn分开\n"
    "    var comicMode64 by remember { mutableStateOf(0) }\n"
    "    var comicPage64 by remember { mutableStateOf(0) }\n"
    "    var comicScale64 by remember { mutableStateOf(1f) }\n"
    "    var comicPanX64 by remember { mutableStateOf(0f) }\n"
    "    var comicPanY64 by remember { mutableStateOf(0f) }\n"
    "    var comicDragX64 by remember { mutableStateOf(0f) }\n"
    "    var comicScrollZoom64 by remember { mutableStateOf(1f) }\n"
    "    var comicBarsOn64 by remember { mutableStateOf(false) }\n"
    "    var comicTocOn64 by remember { mutableStateOf(false) }\n"
    "    var comicSetOn64 by remember { mutableStateOf(false) }\n"
    "    var comicPendingLast64 by remember { mutableStateOf(false) }\n")
rep("    val homeGridState = rememberLazyGridState()\n",
    "    val homeGridState = rememberLazyGridState()\n"
    "    val comicTocState64 = rememberLazyListState() // [64v29] ReadingComicReader29 漫画目录独立滚动态\n"
    "    val inReader64 = screen == \"reader\" || screen == \"comicReader\" // [64v29] 两阅读页共用状态栏/容器口径\n")

# openComicChapter分流到comicReader,进书套用每部模式,页码=续读图序
rep(r'''        if (adultChapter64(ch.first)) {
            job?.cancel(); loading = false; appending64 = false
            tocOn = false; setOn = false; screen = "reader"; barsOn = true''',
r'''        if (adultChapter64(ch.first)) {
            job?.cancel(); loading = false; appending64 = false
            comicTocOn64 = false; comicSetOn64 = false; comicPendingLast64 = false
            screen = "comicReader"; comicBarsOn64 = true''')
rep(r'''        readerBlocked64 = null; readerBlockedIdx64 = -1
        if (append) appending64 = true
        loading = true; error = null; readerTailError = null; readerTruncated64 = false
        screen = "reader"; tocOn = false; setOn = false; barsOn = !append
        readerScrolled64 = false
        val targetPos64''',
r'''        readerBlocked64 = null; readerBlockedIdx64 = -1
        if (append) appending64 = true
        loading = true; error = null; readerTailError = null; readerTruncated64 = false
        // [64v29] ReadingComicReader29 漫画进独立页,工具栏目录设置独立态
        screen = "comicReader"; comicTocOn64 = false; comicSetOn64 = false
        comicBarsOn64 = !append
        readerScrolled64 = false
        val targetPos64''')
rep(r'''        if (!append) {
            chapterIdx = idx; chapterTitle = ch.first; comicImages64 = emptyList()
            content = ""; appendBaseParas64 = 0; chapterStarts64 = listOf(idx to 0)
            readerScrollTarget64 = targetPos64''',
r'''        if (!append) {
            chapterIdx = idx; chapterTitle = ch.first; comicImages64 = emptyList()
            content = ""; appendBaseParas64 = 0; chapterStarts64 = listOf(idx to 0)
            readerScrollTarget64 = targetPos64
            // [64v29] 每部记模式:按书URL持久化,无记录默认滚动;页码对齐续读图序
            comicMode64 = prefs.getInt("comicMode:" + currentBookUrl, 0).coerceIn(0, 2)
            comicPage64 = targetPos64.coerceAtLeast(0)
            comicScale64 = 1f; comicPanX64 = 0f; comicPanY64 = 0f; comicDragX64 = 0f''')
rep(r'''                    content = "" // [64v27] ReadingAuditFix27 去哨兵文字,漫画正文段落恒空
                }''',
r'''                    content = "" // [64v27] ReadingAuditFix27 去哨兵文字,漫画正文段落恒空
                    // [64v29] 翻页翻回上一章:加载完落到末页,滚动目标同步
                    if (comicPendingLast64) {
                        comicPendingLast64 = false
                        comicPage64 = imgs.lastIndex.coerceAtLeast(0)
                        readerScrollTarget64 = comicPage64
                    }
                }''')

# 模式切换位置不丢+翻页/跨章,插在openChapter之前(只调已定义的openComicChapter,防前向引用)
rep("    fun openChapter(idx: Int, append: Boolean) {\n",
r'''    // [64v29] ReadingComicReader29 模式切换:滚动->翻页裁当前章切片图序对应,翻页->滚动定位同图
    fun setComicMode64(m: Int) {
        if (m == comicMode64) return
        if (m != 0 && comicMode64 == 0) {
            val start64 = chapterStarts64.lastOrNull { it.first == chapterIdx }?.second ?: 0
            val rel64 = (readerState.firstVisibleItemIndex - 1 - start64).coerceAtLeast(0)
            val sep64 = comicImages64.drop(start64).take(rel64)
                .count { it.startsWith("◆ ") }
            val slice64 = comicImages64.drop(start64).filterNot { it.startsWith("◆ ") }
            if (slice64.isNotEmpty()) {
                comicImages64 = slice64; chapterStarts64 = listOf(chapterIdx to 0)
                appendBaseParas64 = 0
            }
            comicPage64 = (rel64 - sep64).coerceIn(0, (slice64.size - 1).coerceAtLeast(0))
        } else if (m == 0 && comicMode64 != 0) {
            readerScrollTarget64 = comicPage64
        }
        comicMode64 = m
        comicScale64 = 1f; comicPanX64 = 0f; comicPanY64 = 0f; comicDragX64 = 0f
        if (currentBookUrl.isNotEmpty())
            prefs.edit().putInt("comicMode:" + currentBookUrl, m).apply()
    }
    // [64v29] 翻页:dir=+1下一页/章末下一章,dir=-1上一页/章首上一章末页
    fun comicTurnPage64(dir: Int) {
        val d = detail ?: return
        val pages64 = comicImages64.count { !it.startsWith("◆ ") }
        comicScale64 = 1f; comicPanX64 = 0f; comicPanY64 = 0f; comicDragX64 = 0f
        when {
            dir > 0 && comicPage64 < pages64 - 1 -> comicPage64 += 1
            dir > 0 && chapterIdx < d.chapters.lastIndex ->
                openComicChapter(chapterIdx + 1, false)
            dir < 0 && comicPage64 > 0 -> comicPage64 -= 1
            dir < 0 && chapterIdx > 0 -> {
                comicPendingLast64 = true; openComicChapter(chapterIdx - 1, false)
            }
        }
    }
    fun openChapter(idx: Int, append: Boolean) {
''')

# 共用effect分流:滚动定位/状态栏/容器/顶栏认两阅读页;续章与位置只滚动模式
rep('readerScrollTarget64 >= 0 && screen == "reader"',
    'readerScrollTarget64 >= 0 && inReader64')
rep(r'''    LaunchedEffect(barsOn, tocOn, setOn, loading, screen) {
        if (barsOn && !tocOn && !setOn && !loading && screen == "reader") {
            delay(ReadingBarsAutoHideMs64)
            barsOn = false
        }
    }''',
r'''    LaunchedEffect(barsOn, tocOn, setOn, loading, screen) {
        if (barsOn && !tocOn && !setOn && !loading && screen == "reader") {
            delay(ReadingBarsAutoHideMs64)
            barsOn = false
        }
    }
    // [64v29] ReadingComicReader29 漫画工具栏独立自动淡出+目录定位+翻页位置落盘
    LaunchedEffect(comicBarsOn64, comicTocOn64, comicSetOn64, loading, screen) {
        if (comicBarsOn64 && !comicTocOn64 && !comicSetOn64 && !loading &&
            screen == "comicReader") {
            delay(ReadingBarsAutoHideMs64)
            comicBarsOn64 = false
        }
    }
    LaunchedEffect(comicTocOn64) {
        val last = (detail?.chapters?.size ?: 1) - 1
        if (comicTocOn64 && chapterIdx > 0 && last >= 0)
            comicTocState64.scrollToItem(chapterIdx.coerceIn(0, last))
    }
    LaunchedEffect(comicPage64, screen, comicMode64, chapterIdx, loading) {
        if (screen == "comicReader" && comicMode64 != 0 && !loading &&
            comicImages64.isNotEmpty() && currentBookUrl.isNotEmpty() && chapterIdx >= 0) {
            savedChapterIdx64 = chapterIdx; savedPos64 = comicPage64
            prefs.edit().putInt("chapter:" + currentBookUrl, chapterIdx)
                .putInt("pos:" + currentBookUrl, comicPage64)
                .putLong("time:" + currentBookUrl, System.currentTimeMillis()).apply()
        }
    }''')
rep('val statusBg64 = if (screen == "reader")',
    'val statusBg64 = if (inReader64)')
rep(r'''            if (screen == "reader" && !loading && !appending64 && readerTailError == null &&''',
r'''            if ((screen == "reader" || (screen == "comicReader" && comicMode64 == 0)) &&
                !loading && !appending64 && readerTailError == null &&''')
rep(r'''            if (screen == "reader" && !loading && readerScrollTarget64 < 0 &&''',
r'''            if ((screen == "reader" || (screen == "comicReader" && comicMode64 == 0)) &&
                !loading && readerScrollTarget64 < 0 &&''')
# 续章effect key带模式,切回滚动能重新评估章末
rep("readerTailError, readerTruncated64, appending64, readerBlocked64, readerBlockedIdx64) {",
    "readerTailError, readerTruncated64, appending64, readerBlocked64, readerBlockedIdx64,\n        comicMode64) {")
rep('containerColor = if (screen == "reader")',
    'containerColor = if (inReader64)')
rep('if (screen != "reader") TopAppBar',
    'if (!inReader64) TopAppBar')

# 返回只退一层:漫画目录/设置先关,漫画页回详情
rep(r'''    BackHandler(enabled = screen != "home" || searching || tocOn || setOn || tab != 1) {
        when {
            tocOn -> tocOn = false
            setOn -> setOn = false
            screen == "reader" -> {''',
r'''    BackHandler(enabled = screen != "home" || searching || tocOn || setOn ||
        comicTocOn64 || comicSetOn64 || tab != 1) {
        when {
            comicTocOn64 -> comicTocOn64 = false
            comicSetOn64 -> comicSetOn64 = false
            tocOn -> tocOn = false
            setOn -> setOn = false
            screen == "reader" || screen == "comicReader" -> {''')

# 小说阅读页删漫画图片块(漫画已独立页,小说列只剩段落)
start29 = cur.find('                        if (detail?.kind == "comic") itemsIndexed(comicImages64,')
end29 = cur.find('                        itemsIndexed(paras,', start29)
if start29 < 0 or end29 < 0: die29("小说页漫画块定位失败")
cur = cur[:start29] + cur[end29:]

# 漫画独立阅读页UI,插在小说reader分支之前
comic_ui29 = r'''                // [64v29] ReadingComicReader29 漫画独立阅读页:滚动/左翻/右翻,双击缩放,独立工具栏目录设置
                screen == "comicReader" -> Box(modifier = Modifier.fillMaxSize()
                    .background(readerBg)) {
                    val comicPages64 = comicImages64.filterNot { it.startsWith("◆ ") }
                    if (loading && comicImages64.isEmpty())
                        Column(modifier = Modifier.align(Alignment.Center),
                            horizontalAlignment = Alignment.CenterHorizontally) {
                            CircularProgressIndicator(color = readerFg)
                            Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                            Text("正在加载漫画…", color = readerFg)
                            TextButton(onClick = { job?.cancel(); loading = false
                                loadingMore = false; error = null; screen = "detail" },
                                modifier = Modifier.height(ReadingTouchMin64)) {
                                Text("回目录", color = readerFg) }
                        }
                    else if (error != null && comicImages64.isEmpty())
                        Column(modifier = Modifier.align(Alignment.Center)
                            .padding(ReadingErrorSpacing64),
                            horizontalAlignment = Alignment.CenterHorizontally) {
                            Text(error ?: "", color = readerError64)
                            Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                            Row(horizontalArrangement =
                                Arrangement.spacedBy(ReadingContentSpacing64)) {
                                Button(onClick = { openComicChapter(chapterIdx, false) },
                                    colors = ButtonDefaults.buttonColors(
                                        containerColor = readerFg, contentColor = readerBg)) {
                                    Text("重试") }
                                TextButton(onClick = { job?.cancel(); loading = false
                                    loadingMore = false; error = null; screen = "detail" },
                                    modifier = Modifier.height(ReadingTouchMin64)) {
                                    Text("回目录", color = readerFg) }
                            }
                        }
                    else if (comicMode64 == 0) LazyColumn(state = readerState,
                        contentPadding = PaddingValues(
                            top = ReadingTouchMin64 + ReadingCompactSpacing64,
                            bottom = ReadingTouchMin64 + ReadingCompactSpacing64),
                        modifier = Modifier.fillMaxSize()
                            .clickable(interactionSource = readerTapSource64,
                                indication = null) { comicBarsOn64 = !comicBarsOn64 }
                            .padding(horizontal = ReadingPageSpacing64)) {
                        item(key = "comic-title") {
                            Text(safeLatest64(chapterTitle), color = readerFg,
                                fontWeight = FontWeight.Bold,
                                fontSize = (fontSp + 4f).sp,
                                modifier = Modifier.padding(vertical = ReadingErrorSpacing64))
                        }
                        itemsIndexed(comicImages64,
                            key = { index, _ -> "img" + index + ":" + comicImgRetry64 }) { _, img ->
                            if (img.startsWith("◆ ")) Text(
                                safeLatest64(img.removePrefix("◆ ")), color = readerFg,
                                fontWeight = FontWeight.Bold,
                                fontSize = (fontSp + 4f).sp,
                                modifier = Modifier.padding(vertical = ReadingErrorSpacing64))
                            else {
                                var imgState64 by remember(img, comicImgRetry64) {
                                    mutableStateOf(0) }
                                // [64v29] 滚动双击整列同倍率缩放(1x/1.8x),设置面板可调档
                                Box(modifier = Modifier.fillMaxWidth()
                                    .then(if (imgState64 == 1) Modifier
                                        else Modifier.aspectRatio(ReadingCoverAspectRatio64))
                                    .background(readerSelBg64)
                                    .pointerInput(Unit) {
                                        detectTapGestures(onDoubleTap = {
                                            comicScrollZoom64 =
                                                if (comicScrollZoom64 > 1f) 1f else 1.8f
                                        })
                                    },
                                    contentAlignment = Alignment.Center) {
                                    AsyncImage(model = img,
                                        contentDescription = safeLatest64(chapterTitle),
                                        modifier = Modifier.fillMaxWidth()
                                            .graphicsLayer(scaleX = comicScrollZoom64,
                                                scaleY = comicScrollZoom64),
                                        contentScale = ContentScale.FillWidth,
                                        onSuccess = { imgState64 = 1 },
                                        onError = { imgState64 = 2 })
                                    if (imgState64 == 2) TextButton(
                                        onClick = { comicImgRetry64 += 1 },
                                        modifier = Modifier.height(ReadingTouchMin64)) {
                                        Text("图片加载失败，点重试", color = readerFg)
                                    }
                                }
                            }
                        }
                        item(key = "comic-tail") {
                            Spacer(modifier = Modifier.height(ReadingPageSpacing64))
                            when {
                                readerBlocked64 != null -> Text(readerBlocked64 ?: "",
                                    color = readerError64,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                                readerTailError != null -> Column(
                                    horizontalAlignment = Alignment.CenterHorizontally) {
                                    Text(readerTailError ?: "", color = readerError64)
                                    Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                                    Button(onClick = { openChapter(chapterIdx, true) },
                                        colors = ButtonDefaults.buttonColors(
                                            containerColor = readerFg,
                                            contentColor = readerBg)) {
                                        Text("重试加载后续") }
                                }
                                loading -> Row(verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement =
                                        Arrangement.spacedBy(ReadingContentSpacing64)) {
                                    CircularProgressIndicator(color = readerFg)
                                    Text("正在加载…", color = readerFg)
                                }
                                detail != null &&
                                    chapterIdx >= (detail?.chapters?.size ?: 1) - 1 ->
                                    Text("已是最新章", color = readerFg,
                                        modifier = Modifier.padding(ReadingPageSpacing64))
                                else -> Text("继续下滑读下一章", color = readerFg,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                            }
                            Spacer(modifier = Modifier.height(ReadingErrorSpacing64))
                        }
                    }
                    else Box(modifier = Modifier.fillMaxSize()
                        // [64v29] 翻页点按:左/右三分区翻页(右翻模式方向互换),中间呼工具栏;双击缩放
                        .pointerInput(comicMode64) {
                            detectTapGestures(
                                onDoubleTap = {
                                    if (comicScale64 > 1f) {
                                        comicScale64 = 1f
                                        comicPanX64 = 0f; comicPanY64 = 0f
                                    } else comicScale64 = 2.5f
                                },
                                onTap = { offset ->
                                    val third64 = size.width / 3f
                                    when {
                                        offset.x < third64 ->
                                            comicTurnPage64(if (comicMode64 == 2) 1 else -1)
                                        offset.x > third64 * 2 ->
                                            comicTurnPage64(if (comicMode64 == 2) -1 else 1)
                                        else -> comicBarsOn64 = !comicBarsOn64
                                    }
                                })
                        }
                        // [64v29] 放大后双指缩放+拖动看细节;未放大横滑翻页跟手
                        .pointerInput(comicMode64, comicScale64 > 1f) {
                            if (comicScale64 > 1f) detectTransformGestures { _, pan, zoom, _ ->
                                comicScale64 = (comicScale64 * zoom).coerceIn(1f, 4f)
                                comicPanX64 += pan.x; comicPanY64 += pan.y
                                if (comicScale64 <= 1f) {
                                    comicPanX64 = 0f; comicPanY64 = 0f
                                }
                            } else detectHorizontalDragGestures(
                                onDragEnd = {
                                    val dir64 = when {
                                        comicDragX64 < -80f ->
                                            if (comicMode64 == 2) -1 else 1
                                        comicDragX64 > 80f ->
                                            if (comicMode64 == 2) 1 else -1
                                        else -> 0
                                    }
                                    comicDragX64 = 0f
                                    if (dir64 != 0) comicTurnPage64(dir64)
                                },
                                onDragCancel = { comicDragX64 = 0f }
                            ) { change, dragAmount ->
                                change.consume(); comicDragX64 += dragAmount
                            }
                        },
                        contentAlignment = Alignment.Center) {
                        val pageImg64 = comicPages64.getOrNull(
                            comicPage64.coerceIn(0, (comicPages64.size - 1).coerceAtLeast(0)))
                        if (pageImg64 != null) {
                            var imgState64 by remember(pageImg64, comicImgRetry64) {
                                mutableStateOf(0) }
                            AsyncImage(model = pageImg64,
                                contentDescription = safeLatest64(chapterTitle),
                                modifier = Modifier.fillMaxSize()
                                    .graphicsLayer(scaleX = comicScale64,
                                        scaleY = comicScale64,
                                        translationX = comicPanX64 + comicDragX64,
                                        translationY = comicPanY64),
                                contentScale = ContentScale.Fit,
                                onSuccess = { imgState64 = 1 },
                                onError = { imgState64 = 2 })
                            if (imgState64 == 2) TextButton(
                                onClick = { comicImgRetry64 += 1 },
                                modifier = Modifier.height(ReadingTouchMin64)) {
                                Text("图片加载失败，点重试", color = readerFg)
                            }
                        }
                        if (!comicBarsOn64 && comicPages64.isNotEmpty()) Text(
                            (comicPage64.coerceIn(0, comicPages64.lastIndex) + 1)
                                .toString() + "/" + comicPages64.size,
                            color = readerMuted64,
                            style = MaterialTheme.typography.bodySmall,
                            modifier = Modifier.align(Alignment.BottomCenter)
                                .padding(bottom = ReadingCompactSpacing64))
                    }
                    if (readerBlocked64 != null) Surface(color = readerBg,
                        contentColor = readerFg,
                        modifier = Modifier.align(Alignment.BottomCenter).fillMaxWidth()
                            .padding(start = ReadingPageSpacing64, end = ReadingPageSpacing64,
                                bottom = ReadingTouchMin64 + ReadingPageSpacing64)) {
                        Row(verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.padding(horizontal = ReadingContentSpacing64)) {
                            Text(readerBlocked64 ?: "", color = readerError64,
                                modifier = Modifier.weight(1f))
                            TextButton(onClick = { readerBlocked64 = null },
                                modifier = Modifier.height(ReadingTouchMin64)) {
                                Text("知道了", color = readerFg)
                            }
                        }
                    }
                    AnimatedVisibility(visible = comicBarsOn64, enter = fadeIn(),
                        exit = fadeOut(), modifier = Modifier.fillMaxSize()) {
                        Column(modifier = Modifier.fillMaxSize()) {
                            Surface(color = readerBg, contentColor = readerFg,
                                modifier = Modifier.fillMaxWidth()) {
                                Column {
                                    Row(verticalAlignment = Alignment.CenterVertically,
                                        modifier = Modifier.padding(
                                            horizontal = ReadingCompactSpacing64)) {
                                        IconButton(onClick = { job?.cancel(); loading = false
                                            loadingMore = false; error = null
                                            screen = "detail" }) {
                                            Icon(Icons.AutoMirrored.Filled.ArrowBack,
                                                contentDescription = "返回目录",
                                                tint = readerFg)
                                        }
                                        Column(modifier = Modifier.weight(1f)) {
                                            Text(detail?.title ?: "", maxLines = 1,
                                                overflow = TextOverflow.Ellipsis,
                                                color = readerFg,
                                                style = MaterialTheme.typography.titleSmall)
                                            Text(safeLatest64(chapterTitle), maxLines = 1,
                                                overflow = TextOverflow.Ellipsis,
                                                color = readerMuted64,
                                                style = MaterialTheme.typography.bodySmall)
                                        }
                                    }
                                    HorizontalDivider(color = readerLine64)
                                }
                            }
                            Spacer(modifier = Modifier.weight(1f))
                            if (comicSetOn64) Surface(color = readerBg,
                                contentColor = readerFg,
                                modifier = Modifier.fillMaxWidth()) {
                                Column {
                                    HorizontalDivider(color = readerLine64)
                                    Column(modifier = Modifier.padding(ReadingPageSpacing64)) {
                                        Row(verticalAlignment = Alignment.CenterVertically) {
                                            Text("阅读模式", color = readerFg,
                                                style = MaterialTheme.typography.labelLarge)
                                            listOf("滚动", "左翻", "右翻")
                                                .forEachIndexed { i, s ->
                                                TextButton(onClick = { setComicMode64(i) },
                                                    modifier = Modifier.height(ReadingTouchMin64)
                                                        .clip(CircleShape)
                                                        .background(if (comicMode64 == i)
                                                            readerSelBg64 else Color.Transparent)) {
                                                    Text(s, color = if (comicMode64 == i)
                                                        readerFg else readerMuted64,
                                                        fontWeight = if (comicMode64 == i)
                                                            FontWeight.Bold else FontWeight.Normal)
                                                }
                                            }
                                        }
                                        Row(verticalAlignment = Alignment.CenterVertically) {
                                            Text("缩放", color = readerFg,
                                                style = MaterialTheme.typography.labelLarge)
                                            listOf(1f to "1x", 1.5f to "1.5x", 2f to "2x")
                                                .forEach { (z, s) ->
                                                TextButton(onClick = {
                                                    if (comicMode64 == 0) comicScrollZoom64 = z
                                                    else {
                                                        comicScale64 = z
                                                        comicPanX64 = 0f; comicPanY64 = 0f
                                                    }
                                                },
                                                    modifier = Modifier.height(ReadingTouchMin64)
                                                        .clip(CircleShape)
                                                        .background(readerSelBg64)) {
                                                    Text(s, color = readerFg)
                                                }
                                            }
                                            Text("双击图片也可缩放", color = readerMuted64,
                                                style = MaterialTheme.typography.bodySmall)
                                        }
                                        Row(verticalAlignment = Alignment.CenterVertically,
                                            modifier = Modifier.fillMaxWidth()) {
                                            Text("背景", color = readerFg,
                                                style = MaterialTheme.typography.labelLarge)
                                            ReadingBgs64.forEachIndexed { i, b ->
                                                TextButton(onClick = { bgIdx = i; savePrefs() },
                                                    contentPadding = PaddingValues(
                                                        horizontal = ReadingBaseSpacing64),
                                                    modifier = Modifier.weight(1f)
                                                        .height(ReadingTouchMin64)
                                                        .clip(CircleShape)
                                                        .background(if (bgIdx == i) readerSelBg64
                                                            else Color.Transparent)) {
                                                    Text(b.name, maxLines = 1, softWrap = false,
                                                        color = if (bgIdx == i) readerFg
                                                            else readerMuted64,
                                                        fontWeight = if (bgIdx == i)
                                                            FontWeight.Bold else FontWeight.Normal,
                                                        style = MaterialTheme.typography.labelMedium)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            Surface(color = readerBg, contentColor = readerFg,
                                modifier = Modifier.fillMaxWidth()) {
                                Column {
                                    HorizontalDivider(color = readerLine64)
                                    Row(verticalAlignment = Alignment.CenterVertically,
                                        modifier = Modifier.padding(
                                            horizontal = ReadingCompactSpacing64)) {
                                        IconButton(onClick = { comicTocOn64 = true }) {
                                            Icon(Icons.AutoMirrored.Filled.List,
                                                contentDescription = "目录", tint = readerFg)
                                        }
                                        TextButton(
                                            onClick = { openComicChapter(chapterIdx - 1, false) },
                                            enabled = chapterIdx > 0,
                                            contentPadding = PaddingValues(
                                                horizontal = ReadingCompactSpacing64)) {
                                            Text("上一章", maxLines = 1, softWrap = false,
                                                color = if (chapterIdx > 0) readerFg
                                                    else readerDisabled64)
                                        }
                                        Text((chapterIdx + 1).toString() + "/" +
                                            (detail?.chapters?.size ?: 0) + "章" +
                                            if (comicMode64 != 0 && comicPages64.isNotEmpty())
                                                " · " + (comicPage64.coerceIn(
                                                    0, comicPages64.lastIndex) + 1) +
                                                    "/" + comicPages64.size + "页"
                                            else "",
                                            modifier = Modifier.weight(1f), maxLines = 1,
                                            softWrap = false, color = readerMuted64,
                                            style = MaterialTheme.typography.bodySmall)
                                        TextButton(
                                            onClick = { openComicChapter(chapterIdx + 1, false) },
                                            enabled = detail != null &&
                                                chapterIdx < (detail?.chapters?.size ?: 0) - 1,
                                            contentPadding = PaddingValues(
                                                horizontal = ReadingCompactSpacing64)) {
                                            Text("下一章", maxLines = 1, softWrap = false,
                                                color = if (detail != null && chapterIdx <
                                                    (detail?.chapters?.size ?: 0) - 1) readerFg
                                                    else readerDisabled64)
                                        }
                                        IconButton(onClick = { comicSetOn64 = !comicSetOn64 }) {
                                            Icon(Icons.Filled.Settings,
                                                contentDescription = "漫画阅读设置",
                                                tint = readerFg)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    if (comicTocOn64) Box(modifier = Modifier.fillMaxSize()
                        .background(MaterialTheme.colorScheme.scrim.copy(alpha = 0.4f))
                        .clickable { comicTocOn64 = false }) {
                        Surface(color = readerBg, contentColor = readerFg,
                            modifier = Modifier.fillMaxHeight().fillMaxWidth(0.8f)
                                .clickable { }) {
                            Column {
                                Text("目录", color = readerFg,
                                    style = MaterialTheme.typography.titleMedium,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                                HorizontalDivider(color = readerLine64)
                                LazyColumn(state = comicTocState64,
                                    modifier = Modifier.fillMaxSize()) {
                                    itemsIndexed(detail?.chapters ?: emptyList(),
                                        key = { i, ch -> ch.second + ":" + i }) { i, ch ->
                                        Text(safeLatest64(ch.first), maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                            color = readerFg,
                                            fontWeight = if (i == chapterIdx)
                                                FontWeight.Bold else FontWeight.Normal,
                                            modifier = Modifier.fillMaxWidth()
                                                .height(ReadingTouchMin64)
                                                .background(if (i == chapterIdx) readerSelBg64
                                                    else Color.Transparent)
                                                .clickable { openComicChapter(i, false) }
                                                .padding(horizontal = ReadingPageSpacing64,
                                                    vertical = ReadingContentSpacing64))
                                    }
                                }
                            }
                        }
                    }
                }
'''
rep('                screen == "reader" -> Box(modifier = Modifier.fillMaxSize().background(readerBg)) {\n',
    comic_ui29 + '                screen == "reader" -> Box(modifier = Modifier.fillMaxSize().background(readerBg)) {\n')

# 断言
for need29 in ("[64v29]","ReadingComicReader29","comicReader","setComicMode64",
               "comicTurnPage64","comicMode:","detectTapGestures","detectTransformGestures",
               "detectHorizontalDragGestures","v29"):
    if need29 not in cur: die29("终态缺失:"+need29)
if 'detail?.kind == "comic") itemsIndexed' in cur: die29("小说页漫画块残留")
if cur.count('screen = "comicReader"') != 2: die29("comicReader分流计数不符")
if cur.count("safeLatest64(") != 16: die29("safeLatest64计数不符:%d"%cur.count("safeLatest64("))
if cur.count("contentAlignment") != 6: die29("contentAlignment计数不符:%d"%cur.count("contentAlignment"))
if re.search(r"(?m)^\s*#", cur): die29("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals) > 3: die29("dp字面量超token定义:"+str(dp_literals))
if cur.count("{") != cur.count("}"): die29("括号不平衡")
if cur.count("(") != cur.count(")"): die29("圆括号不平衡")
# 局部函数前向引用清零(v28同口径)
lines29 = cur.splitlines(); defs29 = {}
for i29, l29 in enumerate(lines29):
    m29 = re.match(r"^    fun (\w+)\s*\(", l29)
    if m29: defs29.setdefault(m29.group(1), i29)
for name29, def29 in defs29.items():
    for i29, l29 in enumerate(lines29[:def29]):
        if re.search(r"\b"+name29+r"\s*\(", l29) and not l29.lstrip().startswith("//"):
            die29("局部函数前向引用:%s 调用行%d 定义行%d"%(name29,i29+1,def29+1))
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v29] OK")
PY64V29

# === 64 v30 小说阅读器一批:亮度/音量键/自动滚动/进度拖动/状态行/常亮/排版/动效/预览卡 [64v30] ===
python3 << 'PY64V30'
import pathlib, re, sys
def die30(m): print("[64v30] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die30("缺失ReadingHomeActivity,先跑64v1-v29")
cur=act.read_text(encoding="utf-8")
if "[64v30]" in cur and "ReadingNovelReader30" in cur:
    print("[64v30] 已应用，跳过"); sys.exit(0)
if "[64v29]" not in cur: die30("前置64v29未应用")
if "[64v30]" in cur or "ReadingNovelReader30" in cur: die30("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die30("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new)

rep("[64v28][64v29]", "[64v28][64v29][64v30]")
rep('" · v29"', '" · v30"')

# import:亮度/电量/音量键/动效/手势/滚动/对齐
rep("import android.content.Context\n",
    "import android.content.Context\n"
    "import android.content.Intent\n"
    "import android.content.IntentFilter\n")
rep("import android.os.Build\n",
    "import android.os.BatteryManager\n"
    "import android.os.Build\n")
rep("import android.os.Bundle\n",
    "import android.os.Bundle\n"
    "import android.view.KeyEvent\n"
    "import android.view.WindowManager\n")
rep("import androidx.compose.animation.fadeOut\n",
    "import androidx.compose.animation.fadeOut\n"
    "import androidx.compose.animation.plus\n"
    "import androidx.compose.animation.slideInVertically\n"
    "import androidx.compose.animation.slideOutVertically\n")
rep("import androidx.compose.foundation.gestures.detectTransformGestures\n",
    "import androidx.compose.foundation.gestures.detectTransformGestures\n"
    "import androidx.compose.foundation.gestures.detectVerticalDragGestures\n"
    "import androidx.compose.foundation.gestures.scrollBy\n")
rep("import androidx.compose.foundation.layout.height\n",
    "import androidx.compose.foundation.layout.height\n"
    "import androidx.compose.foundation.layout.heightIn\n")
rep("import androidx.compose.foundation.lazy.LazyColumn\n",
    "import androidx.compose.foundation.lazy.LazyColumn\n"
    "import androidx.compose.foundation.rememberScrollState\n"
    "import androidx.compose.foundation.verticalScroll\n")
rep("import androidx.compose.runtime.Composable\n",
    "import androidx.compose.runtime.Composable\n"
    "import androidx.compose.runtime.DisposableEffect\n")
rep("import androidx.compose.ui.text.style.TextOverflow\n",
    "import androidx.compose.ui.text.style.TextAlign\n"
    "import androidx.compose.ui.text.style.TextOverflow\n")

# v29遗留重名修复:漫画列表分页变量与阅读页码同名comicPage64,分页改名
rep("    var comicPage64 by remember { mutableStateOf(1) }\n",
    "    var comicListPage64 by remember { mutableStateOf(1) } // [64v30] ReadingNovelReader30 漫画列表分页,与阅读页码comicPage64分开\n")
rep("comicCatName64 = name; comicCatPath64 = path; comicPage64 = 1",
    "comicCatName64 = name; comicCatPath64 = path; comicListPage64 = 1")
rep("        val next = comicPage64 + 1\n",
    "        val next = comicListPage64 + 1\n")
rep("else { books = books + list; comicPage64 = next }",
    "else { books = books + list; comicListPage64 = next }")

# 音量键:Activity转发给阅读页handler,参考Grimoire/Lume规格(Apache-2.0)借法子重写
rep("class ReadingHomeActivity : ComponentActivity() {\n",
    "// [64v30] ReadingNovelReader30 音量键滚屏handler,阅读页注册,非阅读页为null走系统音量\n"
    "private var readingVolumeKey64: ((Int) -> Boolean)? = null\n\n"
    "class ReadingHomeActivity : ComponentActivity() {\n")
rep("    // [64v12] ReadingNoSwipeBack64",
    "    // [64v30] ReadingNovelReader30 音量键:阅读页handler消费才拦截,否则系统音量\n"
    "    override fun onKeyDown(keyCode: Int, event: KeyEvent?): Boolean {\n"
    "        if (keyCode == KeyEvent.KEYCODE_VOLUME_DOWN ||\n"
    "            keyCode == KeyEvent.KEYCODE_VOLUME_UP) {\n"
    "            val dir64 = if (keyCode == KeyEvent.KEYCODE_VOLUME_DOWN) 1 else -1\n"
    "            if (readingVolumeKey64?.invoke(dir64) == true) return true\n"
    "        }\n"
    "        return super.onKeyDown(keyCode, event)\n"
    "    }\n\n"
    "    // [64v12] ReadingNoSwipeBack64")

# 一批状态:亮度(-1跟随系统)/音量键/自动滚动/常亮/段距/缩进/对齐/进度拖动/状态行
rep("    var wideMargin by remember { mutableStateOf(prefs.getBoolean(\"wide\", true)) }\n",
    "    var wideMargin by remember { mutableStateOf(prefs.getBoolean(\"wide\", true)) }\n"
    "    // [64v30] ReadingNovelReader30 小说一批,参考Grimoire/Lume规格(Apache-2.0)借法子重写\n"
    "    var brightness64 by remember { mutableStateOf(prefs.getFloat(\"bright\", -1f)) }\n"
    "    var volumeKey64 by remember { mutableStateOf(prefs.getBoolean(\"volkey\", true)) }\n"
    "    var autoScroll64 by remember { mutableStateOf(prefs.getBoolean(\"autoscroll\", false)) }\n"
    "    var autoSpeed64 by remember { mutableStateOf(prefs.getInt(\"autospd\", 2).coerceIn(1, 5)) }\n"
    "    var keepOn64 by remember { mutableStateOf(prefs.getBoolean(\"keepon\", false)) }\n"
    "    var paraGapIdx64 by remember { mutableStateOf(prefs.getInt(\"paragap\", 1).coerceIn(0, 2)) }\n"
    "    var indent64 by remember { mutableStateOf(prefs.getBoolean(\"indent\", true)) }\n"
    "    var justify64 by remember { mutableStateOf(prefs.getBoolean(\"justify\", false)) }\n"
    "    var dragProgress64 by remember { mutableStateOf(-1f) }\n"
    "    var clock64 by remember { mutableStateOf(\"\") }\n"
    "    var battery64 by remember { mutableStateOf(-1) }\n")
rep("""    fun savePrefs() {
        prefs.edit().putFloat("font", fontSp).putInt("line", lineIdx)
            .putInt("bg", bgIdx).putBoolean("wide", wideMargin).apply()
    }
""",
    """    fun savePrefs() {
        prefs.edit().putFloat("font", fontSp).putInt("line", lineIdx)
            .putInt("bg", bgIdx).putBoolean("wide", wideMargin)
            .putFloat("bright", brightness64).putBoolean("volkey", volumeKey64)
            .putBoolean("autoscroll", autoScroll64).putInt("autospd", autoSpeed64)
            .putBoolean("keepon", keepOn64).putInt("paragap", paraGapIdx64)
            .putBoolean("indent", indent64).putBoolean("justify", justify64).apply()
    }
""")

# 效果:亮度+常亮(退出阅读恢复系统)、状态行时钟电量、自动滚动、音量键注册
rep("    // [64v29] ReadingComicReader29 漫画工具栏独立自动淡出+目录定位+翻页位置落盘\n",
    r'''    // [64v30] ReadingNovelReader30 亮度+常亮:只在阅读页生效,退出恢复系统亮度并清常亮
    LaunchedEffect(screen, brightness64, keepOn64) {
        val activity = context as? Activity
        if (activity != null) {
            val attrs = activity.window.attributes
            attrs.screenBrightness =
                if (inReader64 && brightness64 >= 0f) brightness64.coerceIn(0.05f, 1f)
                else -1f
            activity.window.attributes = attrs
            if (inReader64 && keepOn64)
                activity.window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            else
                activity.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }
    DisposableEffect(Unit) {
        onDispose {
            readingVolumeKey64 = null
            val activity = context as? Activity
            if (activity != null) {
                val attrs = activity.window.attributes
                attrs.screenBrightness = -1f
                activity.window.attributes = attrs
                activity.window.clearFlags(
                    WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            }
        }
    }
    // [64v30] 状态行:时间+电量真实值,阅读页每20秒刷新
    LaunchedEffect(screen) {
        while (inReader64) {
            clock64 = SimpleDateFormat("HH:mm", Locale.CHINA).format(Date())
            val intent64 = context.registerReceiver(null,
                IntentFilter(Intent.ACTION_BATTERY_CHANGED))
            val level64 = intent64?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
            val scale64 = intent64?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
            battery64 = if (level64 >= 0 && scale64 > 0) level64 * 100 / scale64 else -1
            delay(20000L)
        }
    }
    // [64v30] 自动滚动:开关开且工具栏目录设置全关时滚,点正文呼工具栏即暂停,隐藏即继续,章末append不停
    LaunchedEffect(autoScroll64, autoSpeed64, screen, barsOn, tocOn, setOn, loading) {
        while (autoScroll64 && screen == "reader" && !barsOn && !tocOn && !setOn &&
            !loading) {
            readerState.scrollBy(autoSpeed64 * 3f)
            delay(50L)
        }
    }
    // [64v30] 音量键滚一屏:工具栏/目录/设置打开时不滚走系统音量
    SideEffect {
        readingVolumeKey64 = { dir64 ->
            if (volumeKey64 && screen == "reader" && !barsOn && !tocOn && !setOn) {
                scope.launch {
                    val page64 = readerState.layoutInfo.viewportSize.height * 0.9f
                    readerState.scrollBy(dir64 * page64)
                }
                true
            } else false
        }
    }
''' + "    // [64v29] ReadingComicReader29 漫画工具栏独立自动淡出+目录定位+翻页位置落盘\n")

# 排版:段距档/缩进开关/两端对齐
rep("""                            else Text("　　" + p, color = readerFg, fontSize = fontSp.sp,
                                lineHeight = (fontSp * lineHeight).sp,
                                modifier = Modifier.padding(bottom = ReadingContentSpacing64))
""",
    """                            else Text((if (indent64) "　　" else "") + p,
                                color = readerFg, fontSize = fontSp.sp,
                                lineHeight = (fontSp * lineHeight).sp,
                                textAlign = if (justify64) TextAlign.Justify
                                    else TextAlign.Start,
                                modifier = Modifier.padding(bottom = when (paraGapIdx64) {
                                    0 -> ReadingCompactSpacing64
                                    2 -> ReadingErrorSpacing64
                                    else -> ReadingContentSpacing64
                                }))
""")

# 左边缘竖滑调亮度+状态行(工具栏隐藏时底部小字时间电量进度)
rep('                    AnimatedVisibility(visible = barsOn, enter = fadeIn(), exit = fadeOut(), modifier = Modifier.fillMaxSize()) { Column(modifier = Modifier.fillMaxSize()) { // [64v6] 淡入淡出\n',
    r'''                    // [64v30] ReadingNovelReader30 左边缘竖滑调亮度,上滑变亮下滑变暗
                    Box(modifier = Modifier.align(Alignment.CenterStart)
                        .width(ReadingPageSpacing64).fillMaxHeight()
                        .pointerInput(Unit) {
                            detectVerticalDragGestures { change, dragAmount ->
                                change.consume()
                                val base64 = if (brightness64 < 0f) 0.5f
                                    else brightness64
                                brightness64 = (base64 - dragAmount / 800f)
                                    .coerceIn(0.05f, 1f)
                                savePrefs()
                            }
                        })
                    if (!barsOn) Text(
                        clock64 + (if (battery64 >= 0) " · 电量" + battery64 + "%" else "") +
                            " · " + (chapterIdx + 1) + "/" +
                            (detail?.chapters?.size ?: 0) + "章 · " + progress + "%",
                        color = readerMuted64,
                        style = MaterialTheme.typography.bodySmall,
                        modifier = Modifier.align(Alignment.BottomCenter)
                            .padding(bottom = ReadingCompactSpacing64))
''' + '                    AnimatedVisibility(visible = barsOn, enter = slideInVertically { -it / 6 } + fadeIn(), exit = slideOutVertically { -it / 6 } + fadeOut(), modifier = Modifier.fillMaxSize()) { Column(modifier = Modifier.fillMaxSize()) { // [64v30] 工具栏滑入滑出\n')

# 漫画工具栏同口径滑入滑出
rep("                    AnimatedVisibility(visible = comicBarsOn64, enter = fadeIn(),\n                        exit = fadeOut(), modifier = Modifier.fillMaxSize()) {\n",
    "                    AnimatedVisibility(visible = comicBarsOn64,\n"
    "                        enter = slideInVertically { -it / 6 } + fadeIn(),\n"
    "                        exit = slideOutVertically { -it / 6 } + fadeOut(),\n"
    "                        modifier = Modifier.fillMaxSize()) { // [64v30] 漫画工具栏滑入滑出同口径\n")

# 设置面板可滚动+预览卡(样张实时跟字号行距段距缩进对齐背景)
rep("""                                Column(modifier = Modifier.padding(ReadingPageSpacing64)) {
                                Text("字号 " + fontSp.toInt(), color = readerFg,
""",
    r"""                                Column(modifier = Modifier.padding(ReadingPageSpacing64)
                                    .heightIn(max = ReadingTouchMin64 * 9)
                                    .verticalScroll(rememberScrollState())) {
                                // [64v30] ReadingNovelReader30 设置预览卡:样张实时跟排版参数
                                Box(modifier = Modifier.fillMaxWidth()
                                    .clip(RoundedCornerShape(ReadingCoverCorner64))
                                    .background(readerSelBg64)
                                    .padding(ReadingContentSpacing64)) {
                                    Column {
                                        Text((if (indent64) "　　" else "") +
                                            "夜色漫过青石板路，他推开木门，灯火在风里轻轻晃了一下。",
                                            color = readerFg, fontSize = fontSp.sp,
                                            lineHeight = (fontSp * lineHeight).sp,
                                            textAlign = if (justify64) TextAlign.Justify
                                                else TextAlign.Start)
                                        Spacer(modifier = Modifier.height(
                                            when (paraGapIdx64) {
                                                0 -> ReadingCompactSpacing64
                                                2 -> ReadingErrorSpacing64
                                                else -> ReadingContentSpacing64
                                            }))
                                        Text((if (indent64) "　　" else "") +
                                            "远处传来更鼓声，新的一章就从这里开始。",
                                            color = readerFg, fontSize = fontSp.sp,
                                            lineHeight = (fontSp * lineHeight).sp,
                                            textAlign = if (justify64) TextAlign.Justify
                                                else TextAlign.Start)
                                    }
                                }
                                Text("字号 " + fontSp.toInt(), color = readerFg,
""")

# 设置新行:亮度/段距/缩进/对齐/音量键/自动滚动+速度/常亮,插在边距行之后
settings30 = r'''                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("亮度", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    TextButton(onClick = { brightness64 = -1f; savePrefs() },
                                        modifier = Modifier.height(ReadingTouchMin64)
                                            .clip(CircleShape)
                                            .background(if (brightness64 < 0f) readerSelBg64
                                                else Color.Transparent)) {
                                        Text("跟随系统",
                                            color = if (brightness64 < 0f) readerFg
                                                else readerMuted64,
                                            fontWeight = if (brightness64 < 0f)
                                                FontWeight.Bold else FontWeight.Normal)
                                    }
                                    Text("左边缘竖滑也可调", color = readerMuted64,
                                        style = MaterialTheme.typography.bodySmall)
                                }
                                Slider(value = if (brightness64 < 0f) 0.5f
                                        else brightness64.coerceIn(0.05f, 1f),
                                    onValueChange = {
                                        brightness64 = it.coerceIn(0.05f, 1f); savePrefs() },
                                    valueRange = 0.05f..1f,
                                    colors = SliderDefaults.colors(thumbColor = readerFg,
                                        activeTrackColor = readerFg,
                                        inactiveTrackColor = readerLine64,
                                        activeTickColor = readerBg,
                                        inactiveTickColor = readerMuted64))
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("段距", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf("紧凑", "标准", "宽松").forEachIndexed { i, s ->
                                        TextButton(onClick = { paraGapIdx64 = i; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (paraGapIdx64 == i) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (paraGapIdx64 == i) readerFg
                                                else readerMuted64,
                                                fontWeight = if (paraGapIdx64 == i)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("缩进", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf(true to "两字", false to "无").forEach { (v, s) ->
                                        TextButton(onClick = { indent64 = v; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (indent64 == v) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (indent64 == v) readerFg
                                                else readerMuted64,
                                                fontWeight = if (indent64 == v)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                    Text("对齐", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf(false to "左对齐", true to "两端").forEach { (v, s) ->
                                        TextButton(onClick = { justify64 = v; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (justify64 == v) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (justify64 == v) readerFg
                                                else readerMuted64,
                                                fontWeight = if (justify64 == v)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("音量键滚屏", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf(true to "开", false to "关").forEach { (v, s) ->
                                        TextButton(onClick = { volumeKey64 = v; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (volumeKey64 == v) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (volumeKey64 == v) readerFg
                                                else readerMuted64,
                                                fontWeight = if (volumeKey64 == v)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                    Text("屏幕常亮", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf(true to "开", false to "关").forEach { (v, s) ->
                                        TextButton(onClick = { keepOn64 = v; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (keepOn64 == v) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (keepOn64 == v) readerFg
                                                else readerMuted64,
                                                fontWeight = if (keepOn64 == v)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("自动滚动", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf(true to "开", false to "关").forEach { (v, s) ->
                                        TextButton(onClick = { autoScroll64 = v; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (autoScroll64 == v) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (autoScroll64 == v) readerFg
                                                else readerMuted64,
                                                fontWeight = if (autoScroll64 == v)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                    Text("速度", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    (1..5).forEach { sp64 ->
                                        TextButton(onClick = { autoSpeed64 = sp64; savePrefs() },
                                            contentPadding = PaddingValues(
                                                horizontal = ReadingCompactSpacing64),
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (autoSpeed64 == sp64) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(sp64.toString(),
                                                color = if (autoSpeed64 == sp64) readerFg
                                                    else readerMuted64,
                                                fontWeight = if (autoSpeed64 == sp64)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
'''
anchor30 = """                                    TextButton(onClick = { wideMargin = true; savePrefs() },
                                        modifier = Modifier.height(ReadingTouchMin64)
                                            .clip(CircleShape)
                                            .background(if (wideMargin) readerSelBg64
                                                else Color.Transparent)) {
                                        Text("宽", color = if (wideMargin) readerFg else readerMuted64,
                                            fontWeight = if (wideMargin) FontWeight.Bold
                                                else FontWeight.Normal)
                                    }
                                }
"""
rep(anchor30, anchor30 + settings30)

# 进度拖动:底栏上方Slider映射段索引,拖动显百分比,松手跳转
rep("""                        Surface(color = readerBg, contentColor = readerFg, modifier = Modifier.fillMaxWidth()) {
                            Column {
                                HorizontalDivider(color = readerLine64)
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {
                                    IconButton(onClick = { tocOn = true }) {
""",
    r"""                        Surface(color = readerBg, contentColor = readerFg, modifier = Modifier.fillMaxWidth()) {
                            Column {
                                HorizontalDivider(color = readerLine64)
                                // [64v30] ReadingNovelReader30 进度拖动:Slider映射本章段索引,松手跳转
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(
                                        horizontal = ReadingPageSpacing64)) {
                                    Text(((if (dragProgress64 >= 0f) dragProgress64
                                            else progress / 100f) * 100).toInt()
                                            .toString() + "%",
                                        color = readerMuted64,
                                        style = MaterialTheme.typography.bodySmall)
                                    Slider(
                                        value = if (dragProgress64 >= 0f) dragProgress64
                                            else progress / 100f,
                                        onValueChange = { dragProgress64 = it },
                                        onValueChangeFinished = {
                                            val f64 = dragProgress64
                                            dragProgress64 = -1f
                                            if (f64 >= 0f && paras.isNotEmpty()) {
                                                val target64 = appendBaseParas64 +
                                                    (f64 * (chapterParas64 - 1)).toInt()
                                                scope.launch {
                                                    readerState.scrollToItem(
                                                        (target64 + 1).coerceIn(
                                                            0, paras.size + 1))
                                                }
                                            }
                                        },
                                        valueRange = 0f..1f,
                                        modifier = Modifier.weight(1f)
                                            .height(ReadingTouchMin64),
                                        colors = SliderDefaults.colors(thumbColor = readerFg,
                                            activeTrackColor = readerFg,
                                            inactiveTrackColor = readerLine64,
                                            activeTickColor = readerBg,
                                            inactiveTickColor = readerMuted64))
                                }
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {
                                    IconButton(onClick = { tocOn = true }) {
""")

# 断言
for need30 in ("[64v30]","ReadingNovelReader30","brightness64","volumeKey64",
               "autoScroll64","keepOn64","paraGapIdx64","indent64","justify64",
               "dragProgress64","clock64","battery64","slideInVertically",
               "detectVerticalDragGestures","FLAG_KEEP_SCREEN_ON","v30"):
    if need30 not in cur: die30("终态缺失:"+need30)
if cur.count("var comicPage64") != 1: die30("comicPage64声明计数不符")
if cur.count("comicListPage64") != 4: die30("comicListPage64计数不符:%d"%cur.count("comicListPage64"))
if cur.count("safeLatest64(") != 16: die30("safeLatest64计数不符:%d"%cur.count("safeLatest64("))
if cur.count("slideInVertically") != 3: die30("slideInVertically计数不符")
if re.search(r"(?m)^\s*#", cur): die30("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals) > 3: die30("dp字面量超token定义:"+str(dp_literals))
if cur.count("{") != cur.count("}"): die30("括号不平衡")
if cur.count("(") != cur.count(")"): die30("圆括号不平衡")
lines30 = cur.splitlines(); defs30 = {}
for i30, l30 in enumerate(lines30):
    m30 = re.match(r"^    fun (\w+)\s*\(", l30)
    if m30: defs30.setdefault(m30.group(1), i30)
for name30, def30 in defs30.items():
    for i30, l30 in enumerate(lines30[:def30]):
        if re.search(r"\b"+name30+r"\s*\(", l30) and not l30.lstrip().startswith("//"):
            die30("局部函数前向引用:%s 调用行%d 定义行%d"%(name30,i30+1,def30+1))
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v30] OK")
PY64V30

# === 64 v31 审计一批+二批:P0 import/进度可见章/漫画位置/手势设置 [64v31] ===
python3 << 'PY64V31'
import pathlib, re, sys
def die31(m): print("[64v31] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die31("缺失ReadingHomeActivity,先跑64v1-v30")
cur=act.read_text(encoding="utf-8")
if "[64v31]" in cur and "ReadingAuditFix31" in cur:
    print("[64v31] 已应用，跳过"); sys.exit(0)
if "[64v30]" not in cur: die31("前置64v30未应用")
if "[64v31]" in cur or "ReadingAuditFix31" in cur: die31("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die31("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new)

def rep_span(start,end,new):
    global cur
    if cur.count(start)!=1: die31("段首锚点计数不符(%d): "%cur.count(start)+start[:90])
    if cur.count(end)!=1: die31("段尾锚点计数不符(%d): "%cur.count(end)+end[:90])
    i=cur.index(start); j=cur.index(end)
    if j<=i: die31("段锚点顺序错:"+start[:60])
    cur=cur[:i]+new+cur[j:]

rep("[64v29][64v30]", "[64v29][64v30][64v31]")
rep('" · v30"', '" · v31"')

# ① P0 import补齐:pointerInput等
rep("import android.graphics.Rect\n",
    "import android.graphics.Rect\nimport android.provider.Settings\n")
rep("import androidx.compose.foundation.gestures.scrollBy\n",
    "import androidx.compose.foundation.gestures.rememberTransformableState\n"
    "import androidx.compose.foundation.gestures.scrollBy\n"
    "import androidx.compose.foundation.gestures.transformable\n")
rep("import androidx.compose.foundation.layout.width\n",
    "import androidx.compose.foundation.layout.width\n"
    "import androidx.compose.foundation.layout.widthIn\n")
rep("import androidx.compose.ui.graphics.graphicsLayer\n",
    "import androidx.compose.ui.graphics.graphicsLayer\n"
    "import androidx.compose.ui.input.pointer.pointerInput\n"
    "import androidx.compose.ui.layout.onSizeChanged\n"
    "import androidx.compose.ui.unit.IntSize\n")

# ⑨ 音量键handler带repeat标记
rep("private var readingVolumeKey64: ((Int) -> Boolean)? = null",
    "private var readingVolumeKey64: ((Int, Boolean) -> Boolean)? = null // [64v31] ReadingAuditFix31 带长按repeat标记")
rep("            if (readingVolumeKey64?.invoke(dir64) == true) return true",
    "            if (readingVolumeKey64?.invoke(dir64,\n"
    "                    (event?.repeatCount ?: 0) > 0) == true) return true")

# 状态:系统亮度真基值;撤滚动假缩放状态
rep("    var comicScrollZoom64 by remember { mutableStateOf(1f) }\n", "")
rep("    var battery64 by remember { mutableStateOf(-1) }\n",
    "    var battery64 by remember { mutableStateOf(-1) }\n"
    "    var systemBright64 by remember { mutableStateOf(0.5f) } // [64v31] 系统亮度真基值,跟随系统时滑杆/边缘以此为基不跳变\n")
rep("    val comicTocState64 = rememberLazyListState() // [64v29] ReadingComicReader29 漫画目录独立滚动态\n",
    "    val comicTocState64 = rememberLazyListState() // [64v29] ReadingComicReader29 漫画目录独立滚动态\n"
    "    var comicBoxSize64 by remember { mutableStateOf(IntSize.Zero) } // [64v31] 翻页区尺寸,缩放平移边界\n"
    "    // [64v31] 翻页双指缩放:1x可捏合放大,平移钳边界,回1x清平移\n"
    "    val comicTransformState64 = rememberTransformableState { zoomChange, panChange, _ ->\n"
    "        val newScale64 = (comicScale64 * zoomChange).coerceIn(1f, 4f)\n"
    "        comicScale64 = newScale64\n"
    "        if (newScale64 <= 1f) { comicPanX64 = 0f; comicPanY64 = 0f }\n"
    "        else {\n"
    "            val maxX64 = comicBoxSize64.width * (newScale64 - 1f) / 2f\n"
    "            val maxY64 = comicBoxSize64.height * (newScale64 - 1f) / 2f\n"
    "            comicPanX64 = (comicPanX64 + panChange.x).coerceIn(-maxX64, maxX64)\n"
    "            comicPanY64 = (comicPanY64 + panChange.y).coerceIn(-maxY64, maxY64)\n"
    "        }\n"
    "    }\n")

# ④ pendingLast残留:换书清
rep("        pendingChapter64 = -1; pendingUrl64 = \"\"\n        currentBookUrl = book.url;",
    "        pendingChapter64 = -1; pendingUrl64 = \"\"; comicPendingLast64 = false\n"
    "        comicScale64 = 1f; comicPanX64 = 0f; comicPanY64 = 0f; dragProgress64 = -1f\n"
    "        currentBookUrl = book.url;")

# ④ pendingLast入章即捕获清零,失败/返回/换书不残留;页码钳状态;续读落盘钳制
rep("""        readerBlocked64 = null; readerBlockedIdx64 = -1
        if (append) appending64 = true
        loading = true; error = null; readerTailError = null; readerTruncated64 = false
        // [64v29] ReadingComicReader29 漫画进独立页,工具栏目录设置独立态
""",
    """        readerBlocked64 = null; readerBlockedIdx64 = -1
        val pendingLast64 = comicPendingLast64; comicPendingLast64 = false // [64v31] 入章捕获清零
        if (append) appending64 = true
        loading = true; error = null; readerTailError = null; readerTruncated64 = false
        // [64v29] ReadingComicReader29 漫画进独立页,工具栏目录设置独立态
""")
rep("""                    if (comicPendingLast64) {
                        comicPendingLast64 = false
                        comicPage64 = imgs.lastIndex.coerceAtLeast(0)
""",
    """                    if (!append) comicPage64 =
                        comicPage64.coerceIn(0, imgs.lastIndex.coerceAtLeast(0)) // [64v31] 页码钳状态不幻影
                    if (pendingLast64) {
                        comicPage64 = imgs.lastIndex.coerceAtLeast(0)
""")
rep("""                if (!append && currentBookUrl.isNotEmpty() && error == null) {
                    savedChapterIdx64 = idx; savedPos64 = targetPos64
                    prefs.edit().putInt("chapter:\" + currentBookUrl, idx)
                        .putInt("pos:\" + currentBookUrl, targetPos64)
""",
    """                if (!append && currentBookUrl.isNotEmpty() && error == null) {
                    val clampedPos64 = if (imgs.isNotEmpty())
                        targetPos64.coerceIn(0, imgs.lastIndex) else targetPos64
                    savedChapterIdx64 = idx; savedPos64 = clampedPos64
                    prefs.edit().putInt("chapter:\" + currentBookUrl, idx)
                        .putInt("pos:\" + currentBookUrl, clampedPos64)
""")

# ④ 模式切换按可见章切片+append失败/加载中回滚
rep_span("    // [64v29] ReadingComicReader29 模式切换",
         "    // [64v29] 翻页:dir=",
r'''    // [64v31] ReadingAuditFix31 模式切换按可见章切片,append失败/加载中回滚可见章不跳失败章
    fun setComicMode64(m: Int) {
        if (m == comicMode64) return
        comicPendingLast64 = false
        if (m != 0 && comicMode64 == 0) {
            if (loading || appending64 || readerTailError != null) {
                job?.cancel(); loading = false; appending64 = false
                readerTailError = null
            }
            val posPara64 = (readerState.firstVisibleItemIndex - 1).coerceAtLeast(0)
            val visIdx64 = chapterStarts64.indexOfLast { it.second <= posPara64 }
            val visEntry64 = chapterStarts64.getOrNull(visIdx64) ?: (chapterIdx to 0)
            val visSep64 = if (visIdx64 > 0) 1 else 0
            val visNext64 = chapterStarts64.getOrNull(visIdx64 + 1)?.second
                ?: comicImages64.size
            val slice64 = if (visNext64 > visEntry64.second + visSep64)
                comicImages64.subList(visEntry64.second + visSep64, visNext64)
                    .filterNot { it.startsWith("◆ ") } else emptyList()
            if (slice64.isNotEmpty()) {
                comicImages64 = slice64
                chapterIdx = visEntry64.first
                chapterTitle = detail?.chapters?.getOrNull(visEntry64.first)?.first
                    ?: chapterTitle
                chapterStarts64 = listOf(visEntry64.first to 0)
                appendBaseParas64 = 0
                comicPage64 = (posPara64 - visEntry64.second - visSep64)
                    .coerceIn(0, slice64.lastIndex)
            } else comicPage64 = comicPage64.coerceAtLeast(0)
        } else if (m == 0 && comicMode64 != 0) {
            readerScrollTarget64 = comicPage64
        }
        comicMode64 = m
        comicScale64 = 1f; comicPanX64 = 0f; comicPanY64 = 0f; comicDragX64 = 0f
        if (currentBookUrl.isNotEmpty())
            prefs.edit().putInt("comicMode:" + currentBookUrl, m).apply()
    }
''')

# ④ 翻页先钳页码,加载中不翻
rep_span("    // [64v29] 翻页:dir=",
         "    fun openChapter(idx: Int, append: Boolean) {",
r'''    // [64v31] ReadingAuditFix31 翻页先钳页码状态,加载中不翻防pending残留
    fun comicTurnPage64(dir: Int) {
        val d = detail ?: return
        if (loading) return
        val pages64 = comicImages64.count { !it.startsWith("◆ ") }
        if (pages64 <= 0) return
        comicPage64 = comicPage64.coerceIn(0, pages64 - 1)
        comicScale64 = 1f; comicPanX64 = 0f; comicPanY64 = 0f; comicDragX64 = 0f
        when {
            dir > 0 && comicPage64 < pages64 - 1 -> comicPage64 += 1
            dir > 0 && chapterIdx < d.chapters.lastIndex ->
                openComicChapter(chapterIdx + 1, false)
            dir < 0 && comicPage64 > 0 -> comicPage64 -= 1
            dir < 0 && chapterIdx > 0 -> {
                comicPendingLast64 = true; openComicChapter(chapterIdx - 1, false)
            }
        }
    }
''')

# 续读滚动目标钳到末段/末图,不落尾部项
rep("            val target = (readerScrollTarget64 + 1).coerceIn(0, total64 + 1)",
    "            val target = (readerScrollTarget64 + 1).coerceIn(0, total64.coerceAtLeast(0)) // [64v31] 不落尾部")

# ⑤ 进度拖动期间工具栏不淡出
rep("""    LaunchedEffect(barsOn, tocOn, setOn, loading, screen) {
        if (barsOn && !tocOn && !setOn && !loading && screen == "reader") {
""",
    """    LaunchedEffect(barsOn, tocOn, setOn, loading, screen, dragProgress64) {
        if (barsOn && !tocOn && !setOn && !loading && screen == "reader" &&
            dragProgress64 < 0f) { // [64v31] 拖进度不淡出,松手重计时
""")

# ⑩ 系统亮度真基值
rep("    // [64v30] ReadingNovelReader30 亮度+常亮:只在阅读页生效,退出恢复系统亮度并清常亮\n",
    r'''    // [64v31] ReadingAuditFix31 系统亮度真基值,跟随系统时滑杆/边缘以此为基
    LaunchedEffect(screen, setOn, comicSetOn64) {
        if (inReader64) systemBright64 = try {
            (Settings.System.getInt(context.contentResolver,
                Settings.System.SCREEN_BRIGHTNESS) / 255f).coerceIn(0.05f, 1f)
        } catch (e: Exception) { 0.5f }
    }
''' + "    // [64v30] ReadingNovelReader30 亮度+常亮:只在阅读页生效,退出恢复系统亮度并清常亮\n")

# ⑧ 自动滚动触摸暂停+章末不空转
rep_span("    // [64v30] 自动滚动:",
         "    // [64v30] 音量键滚一屏:",
r'''    // [64v31] ReadingAuditFix31 自动滚动:手指滚动中暂停,末章到底停,append期暂停加载完续滚
    LaunchedEffect(autoScroll64, autoSpeed64, screen, barsOn, tocOn, setOn, loading,
        readerTailError, readerBlocked64, chapterIdx) {
        while (autoScroll64 && screen == "reader" && !barsOn && !tocOn && !setOn &&
            !loading && readerTailError == null && readerBlocked64 == null) {
            if (readerState.isScrollInProgress) { delay(100L); continue }
            val moved64 = readerState.scrollBy(autoSpeed64 * 3f)
            val lastVis64 = readerState.layoutInfo.visibleItemsInfo
                .lastOrNull()?.index ?: 0
            if (moved64 == 0f && chapterIdx >= (detail?.chapters?.lastIndex ?: 0) &&
                lastVis64 >= paras.size + 1) break
            delay(if (moved64 == 0f) 500L else 50L)
        }
    }
''')

# ⑨ 音量键repeat忽略+加载期不劫持
rep_span("    // [64v30] 音量键滚一屏:",
         "    // [64v29] ReadingComicReader29 漫画工具栏独立自动淡出",
r'''    // [64v31] ReadingAuditFix31 音量键:长按repeat只消费不连滚,加载期不劫持走系统音量
    SideEffect {
        readingVolumeKey64 = { dir64, repeat64 ->
            if (volumeKey64 && screen == "reader" && !barsOn && !tocOn && !setOn &&
                !loading) {
                if (!repeat64) scope.launch {
                    val page64 = readerState.layoutInfo.viewportSize.height * 0.9f
                    readerState.scrollBy(dir64 * page64)
                }
                true
            } else false
        }
    }
''')

# ④ 翻页位置落盘钳制
rep_span("    LaunchedEffect(comicPage64, screen, comicMode64, chapterIdx, loading) {",
         "\n    val bg = ReadingBgs64",
r'''    LaunchedEffect(comicPage64, screen, comicMode64, chapterIdx, loading) {
        if (screen == "comicReader" && comicMode64 != 0 && !loading &&
            comicImages64.isNotEmpty() && currentBookUrl.isNotEmpty() && chapterIdx >= 0) {
            val pages64 = comicImages64.count { !it.startsWith("◆ ") }
            if (pages64 > 0) {
                val clamped64 = comicPage64.coerceIn(0, pages64 - 1) // [64v31] 越界不落盘
                if (clamped64 != comicPage64) comicPage64 = clamped64
                savedChapterIdx64 = chapterIdx; savedPos64 = clamped64
                prefs.edit().putInt("chapter:" + currentBookUrl, chapterIdx)
                    .putInt("pos:" + currentBookUrl, clamped64)
                    .putLong("time:" + currentBookUrl, System.currentTimeMillis()).apply()
            }
        }
    }
''')

# ②③ 进度按可见章+公式互逆:rel/(count-1),拖动round(f*(count-1))
rep("""    val relPos64 = (readerState.firstVisibleItemIndex - appendBaseParas64).coerceAtLeast(0)
    val readerTotal64 = if (detail?.kind == "comic") comicImages64.size else paras.size
    val chapterParas64 = (readerTotal64 - appendBaseParas64).coerceAtLeast(1)
    val progress = if (readerTotal64 == 0) 0
        else ((relPos64 + 1) * 100 / (chapterParas64 + 2)).coerceIn(0, 100)
""",
    """    // [64v31] ReadingAuditFix31 进度按可见章算,回看上一章不恒0不拽回新章;公式与拖动互逆
    val readerTotal64 = if (detail?.kind == "comic") comicImages64.size else paras.size
    val visiblePosPara64 = (readerState.firstVisibleItemIndex - 1).coerceAtLeast(0)
    val visibleStartIdx64 = chapterStarts64.indexOfLast { it.second <= visiblePosPara64 }
    val visibleEntry64 = chapterStarts64.getOrNull(visibleStartIdx64) ?: (chapterIdx to 0)
    val visibleChapterIdx64 = visibleEntry64.first
    val visibleStart64 = visibleEntry64.second
    val visibleSep64 = if (visibleStartIdx64 > 0) 1 else 0
    val visibleNext64 = chapterStarts64.getOrNull(visibleStartIdx64 + 1)?.second
        ?: readerTotal64
    val visibleCount64 = (visibleNext64 - visibleStart64 - visibleSep64).coerceAtLeast(1)
    val visibleRel64 = (visiblePosPara64 - visibleStart64 - visibleSep64)
        .coerceIn(0, visibleCount64 - 1)
    val progressFraction64 = when {
        readerTotal64 == 0 -> 0f
        visibleCount64 <= 1 -> 1f
        else -> visibleRel64.toFloat() / (visibleCount64 - 1)
    }
    val progress = (progressFraction64 * 100f + 0.5f).toInt().coerceIn(0, 100)
    val visibleTitle64 = detail?.chapters?.getOrNull(visibleChapterIdx64)?.first
        ?: chapterTitle
""")

# ⑫ 漫画短章自动续章:1-3图尾部可见即续,不等滚动门控
rep("""                !readerTruncated64 && d != null && totalItems64 >= 4 && readerScrolled64 &&
""",
    """                !readerTruncated64 && d != null &&
                (totalItems64 >= 4 && readerScrolled64 ||
                    d.kind == "comic" && totalItems64 in 1..3) && // [64v31] 漫画短章自动续章
""")

# ④ 位置持久化分隔符差一+钳章内
rep("""                val posPara = (pos - 1).coerceAtLeast(0)
                val visible = chapterStarts64.lastOrNull { it.second <= posPara }
                    ?: (chapterIdx to 0)
                val rel = (posPara - visible.second).coerceAtLeast(0)
""",
    """                val posPara = (pos - 1).coerceAtLeast(0)
                val visIdx64 = chapterStarts64.indexOfLast { it.second <= posPara }
                val visible = chapterStarts64.getOrNull(visIdx64) ?: (chapterIdx to 0)
                val sep64 = if (visIdx64 > 0) 1 else 0 // [64v31] append分隔符占一位,续读不差一
                val next64 = chapterStarts64.getOrNull(visIdx64 + 1)?.second
                    ?: if (detail?.kind == "comic") comicImages64.size else paras.size
                val rel = (posPara - visible.second - sep64)
                    .coerceIn(0, (next64 - visible.second - sep64 - 1).coerceAtLeast(0))
""")

# 返回清pending/拖动残留
rep("""            screen == "reader" || screen == "comicReader" -> {
                job?.cancel(); loading = false; loadingMore = false; error = null; screen = "detail"
            }
""",
    """            screen == "reader" || screen == "comicReader" -> {
                job?.cancel(); loading = false; loadingMore = false; error = null
                comicPendingLast64 = false; dragProgress64 = -1f; screen = "detail"
            }
""")

# ⑥ 撤滚动假缩放:双击整列放大重叠裁边,明说不缩放
rep_span("                                // [64v29] 滚动双击整列同倍率缩放",
         "                                    if (imgState64 == 2) TextButton(",
r'''                                // [64v31] ReadingAuditFix31 滚动模式撤假缩放,翻页模式双击/双指真缩放
                                Box(modifier = Modifier.fillMaxWidth()
                                    .then(if (imgState64 == 1) Modifier
                                        else Modifier.aspectRatio(ReadingCoverAspectRatio64))
                                    .background(readerSelBg64),
                                    contentAlignment = Alignment.Center) {
                                    AsyncImage(model = img,
                                        contentDescription = safeLatest64(chapterTitle),
                                        modifier = Modifier.fillMaxWidth(),
                                        contentScale = ContentScale.FillWidth,
                                        onSuccess = { imgState64 = 1 },
                                        onError = { imgState64 = 2 })
''')

# ⑦ 翻页手势:双击中心跟手指+双指捏合+平移边界+设置态不误触
rep_span("                    else Box(modifier = Modifier.fillMaxSize()\n                        // [64v29] 翻页点按:",
         "                        contentAlignment = Alignment.Center) {\n                        val pageImg64 = comicPages64.getOrNull(",
r'''                    else Box(modifier = Modifier.fillMaxSize()
                        .onSizeChanged { comicBoxSize64 = it }
                        // [64v31] ReadingAuditFix31 翻页点按分区,双击缩放中心跟手指,设置/目录开时不误触翻页
                        .pointerInput(comicMode64) {
                            detectTapGestures(
                                onDoubleTap = { offset ->
                                    if (comicSetOn64 || comicTocOn64) return@detectTapGestures
                                    if (comicScale64 > 1f) {
                                        comicScale64 = 1f
                                        comicPanX64 = 0f; comicPanY64 = 0f
                                    } else {
                                        val s64 = 2.5f
                                        comicScale64 = s64
                                        val maxX64 = size.width * (s64 - 1f) / 2f
                                        val maxY64 = size.height * (s64 - 1f) / 2f
                                        comicPanX64 = ((offset.x - size.width / 2f) *
                                            (1f - s64)).coerceIn(-maxX64, maxX64)
                                        comicPanY64 = ((offset.y - size.height / 2f) *
                                            (1f - s64)).coerceIn(-maxY64, maxY64)
                                    }
                                },
                                onTap = { offset ->
                                    if (comicSetOn64 || comicTocOn64) return@detectTapGestures
                                    if (comicScale64 > 1f) {
                                        comicBarsOn64 = !comicBarsOn64
                                        return@detectTapGestures
                                    }
                                    val third64 = size.width / 3f
                                    when {
                                        offset.x < third64 ->
                                            comicTurnPage64(if (comicMode64 == 2) 1 else -1)
                                        offset.x > third64 * 2 ->
                                            comicTurnPage64(if (comicMode64 == 2) -1 else 1)
                                        else -> comicBarsOn64 = !comicBarsOn64
                                    }
                                })
                        }
                        // [64v31] 双指捏合放大(1x可起),放大后平移钳边界;未放大横滑翻页
                        .transformable(state = comicTransformState64,
                            canPan = { comicScale64 > 1f },
                            lockRotationOnZoomPan = true)
                        .pointerInput(comicMode64, comicScale64 > 1f) {
                            if (comicScale64 <= 1f) detectHorizontalDragGestures(
                                onDragEnd = {
                                    val dir64 = when {
                                        comicSetOn64 || comicTocOn64 -> 0
                                        comicDragX64 < -80f ->
                                            if (comicMode64 == 2) -1 else 1
                                        comicDragX64 > 80f ->
                                            if (comicMode64 == 2) 1 else -1
                                        else -> 0
                                    }
                                    comicDragX64 = 0f
                                    if (dir64 != 0) comicTurnPage64(dir64)
                                },
                                onDragCancel = { comicDragX64 = 0f }
                            ) { change, dragAmount ->
                                change.consume(); comicDragX64 += dragAmount
                            }
                        },
''')

# ⑥⑪ 漫画设置缩放行:滚动明说不缩放,翻页档位选中态
rep_span("""                                        Row(verticalAlignment = Alignment.CenterVertically) {
                                            Text("缩放", color = readerFg,""",
         """                                        Row(verticalAlignment = Alignment.CenterVertically,
                                            modifier = Modifier.fillMaxWidth()) {
                                            Text("背景", color = readerFg,""",
r'''                                        if (comicMode64 == 0) Text(
                                            "滚动模式不缩放，切到左翻/右翻可双击或双指缩放",
                                            color = readerMuted64,
                                            style = MaterialTheme.typography.bodySmall,
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .padding(vertical = ReadingContentSpacing64))
                                        else Row(verticalAlignment = Alignment.CenterVertically) {
                                            Text("缩放", color = readerFg,
                                                style = MaterialTheme.typography.labelLarge)
                                            listOf(1f to "1x", 1.5f to "1.5x", 2f to "2x")
                                                .forEach { (z, s) ->
                                                TextButton(onClick = {
                                                    comicScale64 = z
                                                    comicPanX64 = 0f; comicPanY64 = 0f
                                                },
                                                    modifier = Modifier.height(ReadingTouchMin64)
                                                        .widthIn(min = ReadingTouchMin64)
                                                        .clip(CircleShape)
                                                        .background(if (comicScale64 == z)
                                                            readerSelBg64 else Color.Transparent)) {
                                                    Text(s, color = if (comicScale64 == z)
                                                        readerFg else readerMuted64,
                                                        fontWeight = if (comicScale64 == z)
                                                            FontWeight.Bold else FontWeight.Normal)
                                                }
                                            }
                                        }
''')

# ② 顶栏/底栏/状态行按可见章
rep("Text(safeLatest64(chapterTitle), maxLines = 1,",
    "Text(safeLatest64(visibleTitle64), maxLines = 1,", cnt=2)
rep("""                                        Text((chapterIdx + 1).toString() + "/" +
                                            (detail?.chapters?.size ?: 0) + "章" +
""",
    """                                        Text((visibleChapterIdx64 + 1).toString() + "/" +
                                            (detail?.chapters?.size ?: 0) + "章" +
""")
rep("""                            " · " + (chapterIdx + 1) + "/" +
""",
    """                            " · " + (visibleChapterIdx64 + 1) + "/" +
""")
rep("""                                    Text((chapterIdx + 1).toString() + "/" +
                                        (detail?.chapters?.size ?: 0) + "章 · " + progress + "%",
""",
    """                                    Text((visibleChapterIdx64 + 1).toString() + "/" +
                                        (detail?.chapters?.size ?: 0) + "章 · " + progress + "%",
""")

# ⑩ 亮度边缘真基值+松手落盘;滑杆真基值+松手落盘;提示行不挤
rep("""                        .pointerInput(Unit) {
                            detectVerticalDragGestures { change, dragAmount ->
                                change.consume()
                                val base64 = if (brightness64 < 0f) 0.5f
                                    else brightness64
                                brightness64 = (base64 - dragAmount / 800f)
                                    .coerceIn(0.05f, 1f)
                                savePrefs()
                            }
                        })
""",
    """                        .pointerInput(Unit) {
                            detectVerticalDragGestures(
                                onDragEnd = { savePrefs() },
                                onDragCancel = { savePrefs() }) { change, dragAmount ->
                                change.consume()
                                val base64 = if (brightness64 < 0f) systemBright64
                                    else brightness64
                                brightness64 = (base64 - dragAmount / 800f)
                                    .coerceIn(0.05f, 1f)
                            }
                        })
""")
rep("""                                    Text("左边缘竖滑也可调", color = readerMuted64,
                                        style = MaterialTheme.typography.bodySmall)
""", "")
rep("""                                Slider(value = if (brightness64 < 0f) 0.5f
                                        else brightness64.coerceIn(0.05f, 1f),
                                    onValueChange = {
                                        brightness64 = it.coerceIn(0.05f, 1f); savePrefs() },
""",
    """                                Slider(value = if (brightness64 < 0f) systemBright64
                                        else brightness64.coerceIn(0.05f, 1f),
                                    onValueChange = {
                                        brightness64 = it.coerceIn(0.05f, 1f) },
                                    onValueChangeFinished = { savePrefs() },
""")

# ⑪ 设置拆行:缩进/对齐分行
rep_span("""                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("缩进", color = readerFg,""",
         """                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("音量键滚屏", color = readerFg,""",
r'''                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("缩进", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf(true to "两字", false to "无").forEach { (v, s) ->
                                        TextButton(onClick = { indent64 = v; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .widthIn(min = ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (indent64 == v) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (indent64 == v) readerFg
                                                else readerMuted64,
                                                fontWeight = if (indent64 == v)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("对齐", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf(false to "左对齐", true to "两端").forEach { (v, s) ->
                                        TextButton(onClick = { justify64 = v; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .widthIn(min = ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (justify64 == v) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (justify64 == v) readerFg
                                                else readerMuted64,
                                                fontWeight = if (justify64 == v)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
''')

# ⑪ 音量键/常亮分行
rep_span("""                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("音量键滚屏", color = readerFg,""",
         """                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("自动滚动", color = readerFg,""",
r'''                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("音量键滚屏", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf(true to "开", false to "关").forEach { (v, s) ->
                                        TextButton(onClick = { volumeKey64 = v; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .widthIn(min = ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (volumeKey64 == v) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (volumeKey64 == v) readerFg
                                                else readerMuted64,
                                                fontWeight = if (volumeKey64 == v)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("屏幕常亮", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf(true to "开", false to "关").forEach { (v, s) ->
                                        TextButton(onClick = { keepOn64 = v; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .widthIn(min = ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (keepOn64 == v) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (keepOn64 == v) readerFg
                                                else readerMuted64,
                                                fontWeight = if (keepOn64 == v)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
''')

# ⑪ 自动滚动/速度分行,速度钮48dp
rep_span("""                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("自动滚动", color = readerFg,""",
         """                                }
                            }
                        }
                        Surface(color = readerBg, contentColor = readerFg, modifier = Modifier.fillMaxWidth()) {
                            Column {
                                HorizontalDivider(color = readerLine64)
                                // [64v30] ReadingNovelReader30 进度拖动""",
r'''                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("自动滚动", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf(true to "开", false to "关").forEach { (v, s) ->
                                        TextButton(onClick = { autoScroll64 = v; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .widthIn(min = ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (autoScroll64 == v) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (autoScroll64 == v) readerFg
                                                else readerMuted64,
                                                fontWeight = if (autoScroll64 == v)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("速度", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    (1..5).forEach { sp64 ->
                                        TextButton(onClick = { autoSpeed64 = sp64; savePrefs() },
                                            contentPadding = PaddingValues(
                                                horizontal = ReadingCompactSpacing64),
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .widthIn(min = ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (autoSpeed64 == sp64) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(sp64.toString(),
                                                color = if (autoSpeed64 == sp64) readerFg
                                                    else readerMuted64,
                                                fontWeight = if (autoSpeed64 == sp64)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
''')

# ②③ 进度拖动按可见章+互逆round
rep_span("                                // [64v30] ReadingNovelReader30 进度拖动:",
         """                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {
                                    IconButton(onClick = { tocOn = true }) {""",
r'''                                // [64v31] ReadingAuditFix31 进度拖动按可见章,round映射与显示互逆
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(
                                        horizontal = ReadingPageSpacing64)) {
                                    Text(((if (dragProgress64 >= 0f) dragProgress64
                                            else progressFraction64) * 100f + 0.5f).toInt()
                                            .toString() + "%",
                                        color = readerMuted64,
                                        style = MaterialTheme.typography.bodySmall)
                                    Slider(
                                        value = if (dragProgress64 >= 0f) dragProgress64
                                            else progressFraction64,
                                        onValueChange = { dragProgress64 = it },
                                        onValueChangeFinished = {
                                            val f64 = dragProgress64
                                            dragProgress64 = -1f
                                            if (f64 >= 0f && paras.isNotEmpty()) {
                                                val target64 = visibleStart64 + visibleSep64 +
                                                    (f64 * (visibleCount64 - 1) + 0.5f).toInt()
                                                scope.launch {
                                                    readerState.scrollToItem(
                                                        (target64 + 1).coerceIn(
                                                            0, paras.size))
                                                }
                                            }
                                        },
                                        valueRange = 0f..1f,
                                        modifier = Modifier.weight(1f)
                                            .height(ReadingTouchMin64),
                                        colors = SliderDefaults.colors(thumbColor = readerFg,
                                            activeTrackColor = readerFg,
                                            inactiveTrackColor = readerLine64,
                                            activeTickColor = readerBg,
                                            inactiveTickColor = readerMuted64))
                                }
''')

# 断言:终态+import全扫(用到符号逐一核import)
for need31 in ("[64v31]","ReadingAuditFix31","visibleChapterIdx64","progressFraction64",
               "pendingLast64","systemBright64","comicTransformState64","v31"):
    if need31 not in cur: die31("终态缺失:"+need31)
if "comicScrollZoom64" in cur: die31("滚动假缩放残留")
import_map31 = {
 "pointerInput":"androidx.compose.ui.input.pointer.pointerInput",
 "detectTapGestures":"androidx.compose.foundation.gestures.detectTapGestures",
 "detectHorizontalDragGestures":"androidx.compose.foundation.gestures.detectHorizontalDragGestures",
 "detectVerticalDragGestures":"androidx.compose.foundation.gestures.detectVerticalDragGestures",
 "detectTransformGestures":"androidx.compose.foundation.gestures.detectTransformGestures",
 "transformable":"androidx.compose.foundation.gestures.transformable",
 "rememberTransformableState":"androidx.compose.foundation.gestures.rememberTransformableState",
 "scrollBy":"androidx.compose.foundation.gestures.scrollBy",
 "onSizeChanged":"androidx.compose.ui.layout.onSizeChanged",
 "IntSize":"androidx.compose.ui.unit.IntSize",
 "widthIn":"androidx.compose.foundation.layout.widthIn",
 "heightIn":"androidx.compose.foundation.layout.heightIn",
 "AnimatedVisibility":"androidx.compose.animation.AnimatedVisibility",
 "fadeIn":"androidx.compose.animation.fadeIn",
 "fadeOut":"androidx.compose.animation.fadeOut",
 "slideInVertically":"androidx.compose.animation.slideInVertically",
 "slideOutVertically":"androidx.compose.animation.slideOutVertically",
 "LazyColumn":"androidx.compose.foundation.lazy.LazyColumn",
 "LazyRow":"androidx.compose.foundation.lazy.LazyRow",
 "LazyVerticalGrid":"androidx.compose.foundation.lazy.grid.LazyVerticalGrid",
 "GridCells":"androidx.compose.foundation.lazy.grid.GridCells",
 "GridItemSpan":"androidx.compose.foundation.lazy.grid.GridItemSpan",
 "rememberLazyListState":"androidx.compose.foundation.lazy.rememberLazyListState",
 "rememberLazyGridState":"androidx.compose.foundation.lazy.grid.rememberLazyGridState",
 "itemsIndexed":"androidx.compose.foundation.lazy.itemsIndexed",
 "rememberScrollState":"androidx.compose.foundation.rememberScrollState",
 "verticalScroll":"androidx.compose.foundation.verticalScroll",
 "clickable":"androidx.compose.foundation.clickable",
 "background":"androidx.compose.foundation.background",
 "MutableInteractionSource":"androidx.compose.foundation.interaction.MutableInteractionSource",
 "Arrangement":"androidx.compose.foundation.layout.Arrangement",
 "PaddingValues":"androidx.compose.foundation.layout.PaddingValues",
 "aspectRatio":"androidx.compose.foundation.layout.aspectRatio",
 "fillMaxHeight":"androidx.compose.foundation.layout.fillMaxHeight",
 "fillMaxSize":"androidx.compose.foundation.layout.fillMaxSize",
 "fillMaxWidth":"androidx.compose.foundation.layout.fillMaxWidth",
 "CircleShape":"androidx.compose.foundation.shape.CircleShape",
 "RoundedCornerShape":"androidx.compose.foundation.shape.RoundedCornerShape",
 "BasicTextField":"androidx.compose.foundation.text.BasicTextField",
 "KeyboardActions":"androidx.compose.foundation.text.KeyboardActions",
 "KeyboardOptions":"androidx.compose.foundation.text.KeyboardOptions",
 "AlertDialog":"androidx.compose.material3.AlertDialog",
 "ButtonDefaults":"androidx.compose.material3.ButtonDefaults",
 "CircularProgressIndicator":"androidx.compose.material3.CircularProgressIndicator",
 "ExperimentalMaterial3Api":"androidx.compose.material3.ExperimentalMaterial3Api",
 "HorizontalDivider":"androidx.compose.material3.HorizontalDivider",
 "IconButton":"androidx.compose.material3.IconButton",
 "LinearProgressIndicator":"androidx.compose.material3.LinearProgressIndicator",
 "MaterialTheme":"androidx.compose.material3.MaterialTheme",
 "NavigationBar":"androidx.compose.material3.NavigationBar",
 "NavigationBarItem":"androidx.compose.material3.NavigationBarItem",
 "OutlinedButton":"androidx.compose.material3.OutlinedButton",
 "Scaffold":"androidx.compose.material3.Scaffold",
 "Slider":"androidx.compose.material3.Slider",
 "SliderDefaults":"androidx.compose.material3.SliderDefaults",
 "Surface":"androidx.compose.material3.Surface",
 "TextButton":"androidx.compose.material3.TextButton",
 "TopAppBar":"androidx.compose.material3.TopAppBar",
 "DisposableEffect":"androidx.compose.runtime.DisposableEffect",
 "LaunchedEffect":"androidx.compose.runtime.LaunchedEffect",
 "SideEffect":"androidx.compose.runtime.SideEffect",
 "mutableStateOf":"androidx.compose.runtime.mutableStateOf",
 "remember":"androidx.compose.runtime.remember",
 "rememberCoroutineScope":"androidx.compose.runtime.rememberCoroutineScope",
 "snapshotFlow":"androidx.compose.runtime.snapshotFlow",
 "Alignment":"androidx.compose.ui.Alignment",
 "Modifier":"androidx.compose.ui.Modifier",
 "clip":"androidx.compose.ui.draw.clip",
 "graphicsLayer":"androidx.compose.ui.graphics.graphicsLayer",
 "Color":"androidx.compose.ui.graphics.Color",
 "SolidColor":"androidx.compose.ui.graphics.SolidColor",
 "luminance":"androidx.compose.ui.graphics.luminance",
 "ContentScale":"androidx.compose.ui.layout.ContentScale",
 "LocalContext":"androidx.compose.ui.platform.LocalContext",
 "LocalView":"androidx.compose.ui.platform.LocalView",
 "TextStyle":"androidx.compose.ui.text.TextStyle",
 "FontWeight":"androidx.compose.ui.text.font.FontWeight",
 "ImeAction":"androidx.compose.ui.text.input.ImeAction",
 "TextAlign":"androidx.compose.ui.text.style.TextAlign",
 "TextOverflow":"androidx.compose.ui.text.style.TextOverflow",
 "WindowCompat":"androidx.core.view.WindowCompat",
 "AsyncImage":"coil3.compose.AsyncImage",
 "BackHandler":"androidx.activity.compose.BackHandler",
 "setContent":"androidx.activity.compose.setContent",
 "ComponentActivity":"androidx.activity.ComponentActivity",
 "KeyEvent":"android.view.KeyEvent",
 "WindowManager":"android.view.WindowManager",
 "BatteryManager":"android.os.BatteryManager",
 "Settings":"android.provider.Settings",
}
for sym31, path31 in import_map31.items():
    if re.search(r"\b"+sym31+r"\b", cur) and ("import "+path31+"\n") not in cur:
        die31("import缺失:%s -> %s"%(sym31,path31))
if cur.count("safeLatest64(") != 16: die31("safeLatest64计数不符:%d"%cur.count("safeLatest64("))
if re.search(r"(?m)^\s*#", cur): die31("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals) > 3: die31("dp字面量超token定义:"+str(dp_literals))
if cur.count("{") != cur.count("}"): die31("括号不平衡")
if cur.count("(") != cur.count(")"): die31("圆括号不平衡")
lines31 = cur.splitlines(); defs31 = {}
for i31, l31 in enumerate(lines31):
    m31 = re.match(r"^    fun (\w+)\s*\(", l31)
    if m31: defs31.setdefault(m31.group(1), i31)
for name31, def31 in defs31.items():
    for i31, l31 in enumerate(lines31[:def31]):
        if re.search(r"\b"+name31+r"\s*\(", l31) and not l31.lstrip().startswith("//"):
            die31("局部函数前向引用:%s 调用行%d 定义行%d"%(name31,i31+1,def31+1))
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v31] OK")
PY64V31

# === 64 v32 编译修复:删无效import animation.plus(成员运算符无需import)+import白名单 [64v32] ===
python3 << 'PY64V32'
import pathlib, re, sys
def die32(m): print("[64v32] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die32("缺失ReadingHomeActivity,先跑64v1-v31")
cur=act.read_text(encoding="utf-8")
if "[64v32]" in cur and "ReadingCompileFix32" in cur:
    print("[64v32] 已应用，跳过"); sys.exit(0)
if "[64v31]" not in cur: die32("前置64v31未应用")
if "[64v32]" in cur or "ReadingCompileFix32" in cur: die32("部分命中，拒绝写入")

def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die32("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new)

rep("[64v30][64v31]", "[64v30][64v31][64v32]")
rep('" · v31"', '" · v32"')

# 真因:EnterTransition/ExitTransition.plus是成员operator fun,官方示例slideInVertically{}+fadeIn()不import plus;
# androidx.compose.animation.plus顶层符号不存在(v30误加),删之,+写法不变
rep("import androidx.compose.animation.plus\n", "")
rep("import androidx.compose.animation.AnimatedVisibility\n",
    "// [64v32] ReadingCompileFix32 plus为Enter/ExitTransition成员运算符,勿import animation.plus\n"
    "import androidx.compose.animation.AnimatedVisibility\n")

# 断言:import白名单(147条逐条核官方包名)+黑名单+无重复
import_whitelist32 = {
 "android.app.Activity",
 "android.content.Context",
 "android.content.Intent",
 "android.content.IntentFilter",
 "android.content.SharedPreferences",
 "android.graphics.Rect",
 "android.provider.Settings",
 "android.os.BatteryManager",
 "android.os.Build",
 "android.os.Bundle",
 "android.view.KeyEvent",
 "android.view.WindowManager",
 "androidx.activity.ComponentActivity",
 "androidx.activity.compose.BackHandler",
 "androidx.activity.compose.setContent",
 "androidx.compose.animation.AnimatedVisibility",
 "androidx.compose.animation.fadeIn",
 "androidx.compose.animation.fadeOut",
 "androidx.compose.animation.slideInVertically",
 "androidx.compose.animation.slideOutVertically",
 "androidx.compose.foundation.background",
 "androidx.compose.foundation.clickable",
 "androidx.compose.foundation.gestures.detectHorizontalDragGestures",
 "androidx.compose.foundation.gestures.detectTapGestures",
 "androidx.compose.foundation.gestures.detectTransformGestures",
 "androidx.compose.foundation.gestures.detectVerticalDragGestures",
 "androidx.compose.foundation.gestures.rememberTransformableState",
 "androidx.compose.foundation.gestures.scrollBy",
 "androidx.compose.foundation.gestures.transformable",
 "androidx.compose.foundation.interaction.MutableInteractionSource",
 "androidx.compose.foundation.layout.Arrangement",
 "androidx.compose.foundation.layout.PaddingValues",
 "androidx.compose.foundation.layout.Box",
 "androidx.compose.foundation.layout.Column",
 "androidx.compose.foundation.layout.Row",
 "androidx.compose.foundation.layout.Spacer",
 "androidx.compose.foundation.layout.aspectRatio",
 "androidx.compose.foundation.layout.fillMaxHeight",
 "androidx.compose.foundation.layout.fillMaxSize",
 "androidx.compose.foundation.layout.fillMaxWidth",
 "androidx.compose.foundation.layout.height",
 "androidx.compose.foundation.layout.heightIn",
 "androidx.compose.foundation.layout.padding",
 "androidx.compose.foundation.layout.size",
 "androidx.compose.foundation.layout.width",
 "androidx.compose.foundation.layout.widthIn",
 "androidx.compose.foundation.lazy.LazyColumn",
 "androidx.compose.foundation.rememberScrollState",
 "androidx.compose.foundation.verticalScroll",
 "androidx.compose.foundation.lazy.LazyRow",
 "androidx.compose.foundation.lazy.grid.GridCells",
 "androidx.compose.foundation.lazy.grid.GridItemSpan",
 "androidx.compose.foundation.lazy.grid.LazyVerticalGrid",
 "androidx.compose.foundation.lazy.grid.rememberLazyGridState",
 "androidx.compose.foundation.lazy.grid.items",
 "androidx.compose.foundation.lazy.items",
 "androidx.compose.foundation.lazy.itemsIndexed",
 "androidx.compose.foundation.lazy.rememberLazyListState",
 "androidx.compose.foundation.shape.CircleShape",
 "androidx.compose.foundation.shape.RoundedCornerShape",
 "androidx.compose.foundation.text.BasicTextField",
 "androidx.compose.foundation.text.KeyboardActions",
 "androidx.compose.foundation.text.KeyboardOptions",
 "androidx.compose.material.icons.Icons",
 "androidx.compose.material.icons.automirrored.filled.ArrowBack",
 "androidx.compose.material.icons.automirrored.filled.List",
 "androidx.compose.material.icons.filled.Book",
 "androidx.compose.material.icons.filled.Close",
 "androidx.compose.material.icons.filled.Explore",
 "androidx.compose.material.icons.filled.History",
 "androidx.compose.material.icons.filled.Search",
 "androidx.compose.material.icons.filled.Settings",
 "androidx.compose.material3.AlertDialog",
 "androidx.compose.material3.Button",
 "androidx.compose.material3.ButtonDefaults",
 "androidx.compose.material3.CircularProgressIndicator",
 "androidx.compose.material3.ExperimentalMaterial3Api",
 "androidx.compose.material3.HorizontalDivider",
 "androidx.compose.material3.Icon",
 "androidx.compose.material3.IconButton",
 "androidx.compose.material3.LinearProgressIndicator",
 "androidx.compose.material3.MaterialTheme",
 "androidx.compose.material3.NavigationBar",
 "androidx.compose.material3.NavigationBarItem",
 "androidx.compose.material3.OutlinedButton",
 "androidx.compose.material3.Scaffold",
 "androidx.compose.material3.Slider",
 "androidx.compose.material3.SliderDefaults",
 "androidx.compose.material3.Surface",
 "androidx.compose.material3.Text",
 "androidx.compose.material3.TextButton",
 "androidx.compose.material3.TopAppBar",
 "androidx.compose.runtime.Composable",
 "androidx.compose.runtime.DisposableEffect",
 "androidx.compose.runtime.LaunchedEffect",
 "androidx.compose.runtime.SideEffect",
 "androidx.compose.runtime.getValue",
 "androidx.compose.runtime.mutableStateOf",
 "androidx.compose.runtime.remember",
 "androidx.compose.runtime.rememberCoroutineScope",
 "androidx.compose.runtime.snapshotFlow",
 "androidx.compose.runtime.setValue",
 "androidx.compose.ui.Alignment",
 "androidx.compose.ui.Modifier",
 "androidx.compose.ui.draw.clip",
 "androidx.compose.ui.graphics.graphicsLayer",
 "androidx.compose.ui.input.pointer.pointerInput",
 "androidx.compose.ui.layout.onSizeChanged",
 "androidx.compose.ui.unit.IntSize",
 "androidx.compose.ui.graphics.Color",
 "androidx.compose.ui.graphics.SolidColor",
 "androidx.compose.ui.graphics.luminance",
 "androidx.compose.ui.layout.ContentScale",
 "androidx.compose.ui.platform.LocalContext",
 "androidx.compose.ui.platform.LocalView",
 "androidx.compose.ui.text.TextStyle",
 "androidx.compose.ui.text.font.FontWeight",
 "androidx.compose.ui.text.input.ImeAction",
 "androidx.compose.ui.text.style.TextAlign",
 "androidx.compose.ui.text.style.TextOverflow",
 "androidx.compose.ui.unit.dp",
 "androidx.compose.ui.unit.sp",
 "androidx.core.view.WindowCompat",
 "coil3.compose.AsyncImage",
 "com.github.avbox.osc.ui.theme.AVBoxTheme",
 "com.github.avbox.osc.ui.theme.enableTransparentEdgeToEdge",
 "java.net.URLEncoder",
 "java.text.SimpleDateFormat",
 "java.util.Calendar",
 "java.util.Date",
 "java.util.Locale",
 "java.util.concurrent.TimeUnit",
 "kotlinx.coroutines.CancellationException",
 "kotlinx.coroutines.currentCoroutineContext",
 "kotlinx.coroutines.Dispatchers",
 "kotlinx.coroutines.Job",
 "kotlinx.coroutines.async",
 "kotlinx.coroutines.awaitAll",
 "kotlinx.coroutines.ensureActive",
 "kotlinx.coroutines.delay",
 "kotlinx.coroutines.launch",
 "kotlinx.coroutines.sync.Semaphore",
 "kotlinx.coroutines.sync.withPermit",
 "kotlinx.coroutines.withContext",
 "okhttp3.OkHttpClient",
 "okhttp3.Request",
 "org.jsoup.Jsoup",
}
import_blacklist32 = {"androidx.compose.animation.plus"}
found32 = re.findall(r"(?m)^import (\S+)$", cur)
if len(found32) != len(set(found32)): die32("import重复:"+str([x for x in set(found32) if found32.count(x)>1]))
bad32 = [x for x in found32 if x in import_blacklist32]
if bad32: die32("import黑名单命中:"+str(bad32))
unknown32 = [x for x in found32 if x not in import_whitelist32]
if unknown32: die32("import不在白名单(先核官方包名再加):"+str(unknown32))
missing32 = [x for x in import_whitelist32 if x not in found32]
if missing32: die32("import白名单缺失:"+str(missing32))
for need32 in ("[64v32]","ReadingCompileFix32","slideInVertically { -it / 6 } + fadeIn()","v32"):
    if need32 not in cur: die32("终态缺失:"+need32)
if cur.count("{") != cur.count("}"): die32("括号不平衡")
if cur.count("(") != cur.count(")"): die32("圆括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v32] OK")
PY64V32

# === 64 v33 小说二批分页书签搜索字体+漫画音量键裁白边 [64v33] ===
python3 << 'PY64V33'
import pathlib, sys, re
def die33(m): print("[64v33] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die33("缺失ReadingHomeActivity,先跑64v1-v32")
cur=act.read_text(encoding="utf-8")
if "[64v33]" in cur and "ReadingNovelBatch33" in cur:
    print("[64v33] 已应用，跳过"); sys.exit(0)
if "[64v32]" not in cur: die33("前置64v32未应用")
if "[64v33]" in cur or "ReadingNovelBatch33" in cur: die33("部分命中，拒绝写入")
def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die33("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new,cnt)

rep("[64v31][64v32]", "[64v31][64v32][64v33]")
rep('" · v32"', '" · v33"')
# imports(官方包名:Compose ui.text/ui.unit/ui.platform/material3,Coil3 request/size/transform)
rep("import android.app.Activity\n",
    "import android.app.Activity\nimport android.graphics.Bitmap\n")
rep("import androidx.compose.material3.OutlinedButton\n",
    "import androidx.compose.material3.OutlinedButton\nimport androidx.compose.material3.OutlinedTextField\n")
rep("import androidx.compose.ui.platform.LocalContext\n",
    "import androidx.compose.ui.platform.LocalConfiguration\nimport androidx.compose.ui.platform.LocalContext\nimport androidx.compose.ui.platform.LocalDensity\n")
rep("import androidx.compose.ui.text.TextStyle\n",
    "import androidx.compose.ui.text.TextMeasurer\nimport androidx.compose.ui.text.TextStyle\nimport androidx.compose.ui.text.rememberTextMeasurer\n")
rep("import androidx.compose.ui.text.font.FontWeight\n",
    "import androidx.compose.ui.text.font.FontFamily\nimport androidx.compose.ui.text.font.FontWeight\n")
rep("import androidx.compose.ui.unit.IntSize\n",
    "import androidx.compose.ui.unit.Constraints\nimport androidx.compose.ui.unit.IntSize\n")
rep("import coil3.compose.AsyncImage\n",
    "import coil3.compose.AsyncImage\nimport coil3.request.ImageRequest\nimport coil3.request.transformations\nimport coil3.size.Size\nimport coil3.transform.Transformation\n")

# 顶层:分页段/书签/搜索命中/逐行填页/裁白边
rep("// [64v30] ReadingNovelReader30 音量键滚屏handler,阅读页注册,非阅读页为null走系统音量\n",
r'''// [64v33] ReadingNovelBatch33 小说二批:分页逐行填页/书签/书内搜索/字体,漫画音量键翻页/裁白边
private data class NovelPageSeg64(val para: Int, val text: String, val title: Boolean)
private data class NovelBookmark64(val chapter: Int, val para: Int, val title: String,
    val snippet: String, val time: Long)
private data class NovelSearchHit64(val chapter: Int, val para: Int, val title: String,
    val snippet: String)
// [64v33] 书签持久化:章|段|章名|摘录|时间,字段清洗分隔符,损坏行跳过
private fun encodeBookmarks64(list: List<NovelBookmark64>): String =
    list.joinToString("\n") { b ->
        listOf(b.chapter.toString(), b.para.toString(),
            b.title.replace("|", " ").replace("\n", " "),
            b.snippet.replace("|", " ").replace("\n", " "),
            b.time.toString()).joinToString("|")
    }
private fun decodeBookmarks64(raw: String?): List<NovelBookmark64> =
    raw.orEmpty().lines().mapNotNull { line ->
        val f = line.split("|")
        if (f.size != 5) null else try {
            NovelBookmark64(f[0].toInt(), f[1].toInt(), f[2], f[3], f[4].toLong())
        } catch (e: Exception) { null }
    }.filter { it.chapter >= 0 && it.para >= 0 }
// [64v33] 分页逐行测量填页:TextMeasurer实测每行高,段落可跨页拆分,章分隔标题大字
private fun paginateNovel64(paras: List<String>, measurer: TextMeasurer,
    widthPx: Int, heightPx: Int, fontSp: Float, lineHeightMult: Float,
    paraGapPx: Int, indent: Boolean, justify: Boolean,
    fontFamily: FontFamily): List<List<NovelPageSeg64>> {
    if (paras.isEmpty() || widthPx <= 0 || heightPx <= 0) return emptyList()
    val pages = ArrayList<List<NovelPageSeg64>>()
    var page = ArrayList<NovelPageSeg64>()
    var used = 0
    fun flush() { if (page.isNotEmpty()) { pages.add(page); page = ArrayList() }; used = 0 }
    paras.forEachIndexed { idx, raw ->
        val isTitle = raw.startsWith("◆ ")
        val body = if (isTitle) raw.removePrefix("◆ ") else raw
        val text = if (!isTitle && indent) "　　" + body else body
        val style = TextStyle(fontSize = (if (isTitle) fontSp + 4f else fontSp).sp,
            lineHeight = ((if (isTitle) fontSp + 4f else fontSp) * lineHeightMult).sp,
            fontWeight = if (isTitle) FontWeight.Bold else FontWeight.Normal,
            fontFamily = fontFamily,
            textAlign = if (justify && !isTitle) TextAlign.Justify else TextAlign.Start)
        val layout = measurer.measure(text, style,
            constraints = Constraints(maxWidth = widthPx))
        var line = 0
        while (line < layout.lineCount) {
            val lineH = layout.getLineBottom(line) - layout.getLineTop(line)
            val gap = if (line == layout.lineCount - 1) paraGapPx else 0
            if (used > 0 && used + lineH + gap > heightPx) flush()
            val startLine = line
            var segH = 0
            while (line < layout.lineCount) {
                val h = layout.getLineBottom(line) - layout.getLineTop(line)
                val g = if (line == layout.lineCount - 1) paraGapPx else 0
                if (used + segH + h + g > heightPx && line > startLine) break
                segH += h + g; line += 1
                if (used + segH >= heightPx) break
            }
            if (line == startLine) line += 1
            val segText = text.substring(layout.getLineStart(startLine),
                layout.getLineEnd(line - 1)).trimEnd()
            if (segText.isNotBlank()) page.add(NovelPageSeg64(idx, segText, isTitle))
            used += segH
            if (used >= heightPx) flush()
        }
    }
    flush()
    return pages
}
// [64v33] 漫画裁白边:Coil Transformation扫四边非白边界,异常/裁太狠回原图
private class ComicCropWhite64 : Transformation() {
    override val cacheKey: String = "reading64-crop-white-v33"
    override suspend fun transform(input: Bitmap, size: Size): Bitmap {
        return try {
            val w = input.width; val h = input.height
            if (w < 16 || h < 16) return input
            val stepX = (w / 200).coerceAtLeast(1)
            val stepY = (h / 200).coerceAtLeast(1)
            fun nonWhite(px: Int): Boolean {
                val r = (px shr 16) and 0xFF; val g = (px shr 8) and 0xFF
                val b = px and 0xFF; val a = (px ushr 24) and 0xFF
                return a > 16 && (r < 242 || g < 242 || b < 242)
            }
            var left = w; var right = -1; var top = h; var bottom = -1
            var y = 0
            while (y < h) {
                var x = 0
                while (x < w) {
                    if (nonWhite(input.getPixel(x, y))) {
                        if (x < left) left = x
                        if (x > right) right = x
                        if (y < top) top = y
                        if (y > bottom) bottom = y
                    }
                    x += stepX
                }
                y += stepY
            }
            if (right < 0 || bottom < 0) return input
            left = (left - stepX).coerceAtLeast(0); top = (top - stepY).coerceAtLeast(0)
            right = (right + stepX).coerceAtMost(w - 1)
            bottom = (bottom + stepY).coerceAtMost(h - 1)
            val cw = right - left + 1; val ch = bottom - top + 1
            if (cw < w / 3 || ch < h / 3) return input
            if (cw >= w - 2 && ch >= h - 2) return input
            Bitmap.createBitmap(input, left, top, cw, ch)
        } catch (e: Exception) { input }
    }
}
private fun comicImageModel64(context: Context, url: String, crop: Boolean): Any =
    if (!crop) url else ImageRequest.Builder(context).data(url)
        .transformations(ComicCropWhite64()).build()

// [64v30] ReadingNovelReader30 音量键滚屏handler,阅读页注册,非阅读页为null走系统音量
''')

# 状态
rep("    var justify64 by remember { mutableStateOf(prefs.getBoolean(\"justify\", false)) }\n",
    "    var justify64 by remember { mutableStateOf(prefs.getBoolean(\"justify\", false)) }\n"
    "    // [64v33] ReadingNovelBatch33 分页/字体/书签/搜索/裁白边状态\n"
    "    var novelPaged64 by remember { mutableStateOf(prefs.getBoolean(\"novelpaged\", false)) }\n"
    "    var novelPage64 by remember { mutableStateOf(0) }\n"
    "    var novelPendingPara64 by remember { mutableStateOf(-1) }\n"
    "    var novelPendingLast64 by remember { mutableStateOf(false) }\n"
    "    var novelDragX64 by remember { mutableStateOf(0f) }\n"
    "    var fontIdx64 by remember { mutableStateOf(prefs.getInt(\"fontfamily\", 0).coerceIn(0, 2)) }\n"
    "    var bookmarks64 by remember { mutableStateOf<List<NovelBookmark64>>(emptyList()) }\n"
    "    var bookmarkOn64 by remember { mutableStateOf(false) }\n"
    "    var novelSearchOn64 by remember { mutableStateOf(false) }\n"
    "    var novelSearchQuery64 by remember { mutableStateOf(\"\") }\n"
    "    var novelSearchHits64 by remember { mutableStateOf<List<NovelSearchHit64>>(emptyList()) }\n"
    "    var novelSearchMsg64 by remember { mutableStateOf(\"\") }\n"
    "    var comicCrop64 by remember { mutableStateOf(prefs.getBoolean(\"comiccrop\", false)) }\n")
rep(".putBoolean(\"indent\", indent64).putBoolean(\"justify\", justify64).apply()",
    ".putBoolean(\"indent\", indent64).putBoolean(\"justify\", justify64)\n"
    "            .putBoolean(\"novelpaged\", novelPaged64).putInt(\"fontfamily\", fontIdx64)\n"
    "            .putBoolean(\"comiccrop\", comicCrop64).apply()")

# openChapter记录待定位段(分页续读/书签搜索跳段)
rep("        val targetPos64 = if (!append && idx == savedChapterIdx64) savedPos64 else 0\n"
    "        if (!append) {\n"
    "            chapterIdx = idx; chapterTitle = ch.first; content = \"\"; appendBaseParas64 = 0\n",
    "        val targetPos64 = if (!append && idx == savedChapterIdx64) savedPos64 else 0\n"
    "        if (!append) {\n"
    "            novelPendingPara64 = targetPos64; novelPage64 = 0 // [64v33] 分页加载完落续读段所在页\n"
    "            chapterIdx = idx; chapterTitle = ch.first; content = \"\"; appendBaseParas64 = 0\n")

# 书签/搜索/跳转函数(openChapter之后,防局部前向引用)
rep("\n    LaunchedEffect(Unit) {\n        saveShelf64(shelf64); saveHistory64(history64)",
r'''
    // [64v33] ReadingNovelBatch33 书签存取/书内搜索(缓存章+当前章+章名)/跳章段
    fun saveBookmarks64(list: List<NovelBookmark64>) {
        bookmarks64 = list.sortedByDescending { it.time }.take(200)
        if (currentBookUrl.isNotEmpty()) prefs.edit()
            .putString("bookmarks:" + currentBookUrl, encodeBookmarks64(bookmarks64)).apply()
    }
    fun jumpNovel64(chapter: Int, para: Int) {
        bookmarkOn64 = false; novelSearchOn64 = false
        val entry64 = chapterStarts64.lastOrNull { it.first == chapter }
        if (entry64 != null && content.isNotBlank()) {
            val sep64 = if (chapterStarts64.indexOf(entry64) > 0) 1 else 0
            val global64 = entry64.second + sep64 + para.coerceAtLeast(0)
            if (novelPaged64) novelPendingPara64 = global64
            else readerScrollTarget64 = global64
            barsOn = false
        } else {
            savedChapterIdx64 = chapter; savedPos64 = para.coerceAtLeast(0)
            openChapter(chapter, false)
        }
    }
    fun runNovelSearch64() {
        val q64 = novelSearchQuery64.trim()
        novelSearchHits64 = emptyList()
        if (q64.isEmpty()) { novelSearchMsg64 = "输入关键词搜索已缓存章节与章名"; return }
        if (adultQuery64(q64)) { novelSearchMsg64 = "搜索词已被拦截"; return }
        val d = detail ?: return
        val hits64 = ArrayList<NovelSearchHit64>()
        fun scan64(chapter: Int, title: String, paras64: List<String>) {
            if (adultChapter64(title)) return
            paras64.forEachIndexed { pi, p ->
                if (hits64.size >= 100) return
                val at64 = p.indexOf(q64)
                if (at64 >= 0) hits64.add(NovelSearchHit64(chapter, pi,
                    safeLatest64(title),
                    p.substring((at64 - 18).coerceAtLeast(0),
                        (at64 + q64.length + 30).coerceAtMost(p.length))))
            }
        }
        val loadedChapters64 = chapterStarts64.map { it.first }.toSet()
        chapterStarts64.forEachIndexed { i, entry64 ->
            val sep64 = if (i > 0) 1 else 0
            val end64 = chapterStarts64.getOrNull(i + 1)?.second
                ?: content.split("\n\n").filter { it.isNotBlank() }.size
            val slice64 = content.split("\n\n").filter { it.isNotBlank() }
                .drop(entry64.second + sep64).take((end64 - entry64.second - sep64)
                    .coerceAtLeast(0))
            scan64(entry64.first,
                d.chapters.getOrNull(entry64.first)?.first ?: "", slice64)
        }
        chapterCache64.entries.sortedBy { it.key }.forEach { (idx64, text64) ->
            if (idx64 !in loadedChapters64) scan64(idx64,
                d.chapters.getOrNull(idx64)?.first ?: "",
                text64.split("\n\n").filter { it.isNotBlank() })
        }
        d.chapters.forEachIndexed { i, ch ->
            if (hits64.size < 100 && ch.first.contains(q64) && !adultChapter64(ch.first))
                hits64.add(NovelSearchHit64(i, 0, safeLatest64(ch.first), "章名命中"))
        }
        novelSearchHits64 = hits64
        novelSearchMsg64 = if (hits64.isEmpty())
            "已缓存章节与章名无命中；全书抓取搜索未做，未缓存章节搜不到"
            else "命中 " + hits64.size + " 处（已缓存章节+章名，全书抓取未做）"
    }

    LaunchedEffect(Unit) {
        saveShelf64(shelf64); saveHistory64(history64)''')

# 分页计算(paras之后)+待定位/位置落盘/书签加载
rep("    val paras = remember(content) { content.split(\"\\n\\n\").filter { it.isNotBlank() } }\n",
r'''    val paras = remember(content) { content.split("\n\n").filter { it.isNotBlank() } }
    // [64v33] ReadingNovelBatch33 分页计算:屏幕尺寸估算页宽高,排版参数变重排
    val novelFontFamily64 = when (fontIdx64) {
        1 -> FontFamily.Serif; 2 -> FontFamily.SansSerif; else -> FontFamily.Default
    }
    val novelMeasurer64 = rememberTextMeasurer()
    val novelDensity64 = LocalDensity.current
    val novelConfig64 = LocalConfiguration.current
    val novelLineMult64 = when (lineIdx) { 0 -> 1.5f; 2 -> 2.0f; else -> 1.75f }
    val novelPages64 = remember(paras, fontSp, lineIdx, paraGapIdx64, indent64,
        justify64, fontIdx64, wideMargin, novelConfig64.screenWidthDp,
        novelConfig64.screenHeightDp) {
        val marginDp64 = if (wideMargin) 20 else 16
        val widthPx64 = ((novelConfig64.screenWidthDp - marginDp64 * 2) *
            novelDensity64.density).toInt().coerceAtLeast(1)
        val heightPx64 = ((novelConfig64.screenHeightDp - 184) *
            novelDensity64.density).toInt().coerceAtLeast(1)
        val gapPx64 = (when (paraGapIdx64) { 0 -> 8; 2 -> 24; else -> 12 } *
            novelDensity64.density).toInt()
        paginateNovel64(paras, novelMeasurer64, widthPx64, heightPx64, fontSp,
            novelLineMult64, gapPx64, indent64, justify64, novelFontFamily64)
    }
    val novelPageFirstPara64 = novelPages64
        .getOrNull(novelPage64.coerceIn(0, (novelPages64.size - 1).coerceAtLeast(0)))
        ?.firstOrNull()?.para ?: 0
    // [64v33] 分页待定位:整章加载完落续读/书签/搜索段所在页;翻回上一章落末页
    LaunchedEffect(novelPages64, loading, novelPendingPara64, novelPendingLast64, screen) {
        if (screen == "reader" && novelPaged64 && !loading && novelPages64.isNotEmpty()) {
            when {
                novelPendingLast64 -> {
                    novelPage64 = novelPages64.lastIndex; novelPendingLast64 = false
                }
                novelPendingPara64 >= 0 -> {
                    val at64 = novelPages64.indexOfLast { page64 ->
                        (page64.firstOrNull()?.para ?: 0) <= novelPendingPara64 }
                    novelPage64 = at64.coerceAtLeast(0); novelPendingPara64 = -1
                }
                else -> novelPage64 = novelPage64
                    .coerceIn(0, novelPages64.lastIndex.coerceAtLeast(0))
            }
        }
    }
    // [64v33] 分页位置落盘:按页首段映射可见章与章内段
    LaunchedEffect(novelPage64, novelPages64, screen, novelPaged64, loading) {
        if (screen == "reader" && novelPaged64 && !loading &&
            novelPages64.isNotEmpty() && currentBookUrl.isNotEmpty() && chapterIdx >= 0) {
            val posPara64 = novelPageFirstPara64
            val visIdx64 = chapterStarts64.indexOfLast { it.second <= posPara64 }
            val visible64 = chapterStarts64.getOrNull(visIdx64) ?: (chapterIdx to 0)
            val sep64 = if (visIdx64 > 0) 1 else 0
            val rel64 = (posPara64 - visible64.second - sep64).coerceAtLeast(0)
            savedChapterIdx64 = visible64.first; savedPos64 = rel64
            prefs.edit().putInt("chapter:" + currentBookUrl, visible64.first)
                .putInt("pos:" + currentBookUrl, rel64)
                .putLong("time:" + currentBookUrl, System.currentTimeMillis()).apply()
        }
    }
    // [64v33] 换书加载书签,清搜索结果
    LaunchedEffect(currentBookUrl) {
        bookmarks64 = decodeBookmarks64(prefs.getString("bookmarks:" + currentBookUrl, ""))
        novelSearchHits64 = emptyList(); novelSearchMsg64 = ""
    }
    // [64v33] 小说翻页:页内翻/章末下一章/章首上一章末页;模式切换位置对应
    fun novelTurnPage64(dir: Int) {
        val d = detail ?: return
        if (loading || novelPages64.isEmpty()) return
        novelPage64 = novelPage64.coerceIn(0, novelPages64.lastIndex)
        when {
            dir > 0 && novelPage64 < novelPages64.lastIndex -> novelPage64 += 1
            dir > 0 && chapterIdx < d.chapters.lastIndex ->
                openChapter(chapterIdx + 1, false)
            dir < 0 && novelPage64 > 0 -> novelPage64 -= 1
            dir < 0 && chapterIdx > 0 -> {
                novelPendingLast64 = true; openChapter(chapterIdx - 1, false)
            }
        }
    }
    fun setNovelPaged64(paged: Boolean) {
        if (paged == novelPaged64) return
        if (paged) {
            val posPara64 = (readerState.firstVisibleItemIndex - 1).coerceAtLeast(0)
            novelPendingPara64 = posPara64
        } else {
            readerScrollTarget64 = novelPageFirstPara64
        }
        novelPaged64 = paged; savePrefs()
    }
''')

# 自动滚动/续章/位置持久化:分页时停用滚动口径
rep("        while (autoScroll64 && screen == \"reader\" && !barsOn && !tocOn && !setOn &&\n",
    "        while (autoScroll64 && !novelPaged64 && screen == \"reader\" && !barsOn && !tocOn && !setOn &&\n")
rep("            if ((screen == \"reader\" || (screen == \"comicReader\" && comicMode64 == 0)) &&\n"
    "                !loading && !appending64 && readerTailError == null &&",
    "            if (((screen == \"reader\" && !novelPaged64) ||\n"
    "                (screen == \"comicReader\" && comicMode64 == 0)) &&\n"
    "                !loading && !appending64 && readerTailError == null &&")
rep("            if ((screen == \"reader\" || (screen == \"comicReader\" && comicMode64 == 0)) &&\n"
    "                !loading && readerScrollTarget64 < 0 &&",
    "            if (((screen == \"reader\" && !novelPaged64) ||\n"
    "                (screen == \"comicReader\" && comicMode64 == 0)) &&\n"
    "                !loading && readerScrollTarget64 < 0 &&")

# 音量键:小说分页翻页/漫画翻页模式翻页,滚动口径不变
rep(r'''        readingVolumeKey64 = { dir64, repeat64 ->
            if (volumeKey64 && screen == "reader" && !barsOn && !tocOn && !setOn &&
                !loading) {
                if (!repeat64) scope.launch {
                    val page64 = readerState.layoutInfo.viewportSize.height * 0.9f
                    readerState.scrollBy(dir64 * page64)
                }
                true
            } else false
        }''',
r'''        readingVolumeKey64 = { dir64, repeat64 ->
            // [64v33] 音量键:小说分页/漫画翻页模式翻页,滚动模式滚屏;长按只消费,加载不劫持
            when {
                !volumeKey64 || loading || repeat64 &&
                    !(screen == "reader" || screen == "comicReader") -> false
                screen == "reader" && novelPaged64 && !barsOn && !tocOn && !setOn &&
                    !bookmarkOn64 && !novelSearchOn64 -> {
                    if (!repeat64) novelTurnPage64(dir64); true
                }
                screen == "comicReader" && comicMode64 != 0 && !comicBarsOn64 &&
                    !comicTocOn64 && !comicSetOn64 -> {
                    if (!repeat64) comicTurnPage64(dir64); true
                }
                screen == "reader" && !barsOn && !tocOn && !setOn -> {
                    if (!repeat64) scope.launch {
                        val page64 = readerState.layoutInfo.viewportSize.height * 0.9f
                        readerState.scrollBy(dir64 * page64)
                    }
                    true
                }
                else -> false
            }
        }''')

# 可见位置/进度:分页按页首段与页码
rep("    val visiblePosPara64 = (readerState.firstVisibleItemIndex - 1).coerceAtLeast(0)\n",
    "    val visiblePosPara64 = if (screen == \"reader\" && novelPaged64) novelPageFirstPara64\n"
    "        else (readerState.firstVisibleItemIndex - 1).coerceAtLeast(0)\n")
rep(r'''    val progressFraction64 = when {
        readerTotal64 == 0 -> 0f''',
r'''    val progressFraction64 = when {
        screen == "reader" && novelPaged64 && novelPages64.size > 1 ->
            novelPage64.coerceIn(0, novelPages64.lastIndex).toFloat() /
                novelPages64.lastIndex
        readerTotal64 == 0 -> 0f''')

# 返回层级:书签/搜索面板先关
rep("    BackHandler(enabled = screen != \"home\" || searching || tocOn || setOn ||\n"
    "        comicTocOn64 || comicSetOn64 || tab != 1) {\n"
    "        when {\n",
    "    BackHandler(enabled = screen != \"home\" || searching || tocOn || setOn ||\n"
    "        comicTocOn64 || comicSetOn64 || bookmarkOn64 || novelSearchOn64 || tab != 1) {\n"
    "        when {\n"
    "            bookmarkOn64 -> bookmarkOn64 = false\n"
    "            novelSearchOn64 -> novelSearchOn64 = false\n")

# 漫画图片裁白边模型(滚动+翻页)
rep("                                    AsyncImage(model = img,\n",
    "                                    AsyncImage(model = comicImageModel64(context, img, comicCrop64),\n")
rep("                            AsyncImage(model = pageImg64,\n",
    "                            AsyncImage(model = comicImageModel64(context, pageImg64, comicCrop64),\n")
# 漫画设置裁白边开关
rep("                                        if (comicMode64 == 0) Text(\n",
r'''                                        Row(verticalAlignment = Alignment.CenterVertically) {
                                            Text("裁白边", color = readerFg,
                                                style = MaterialTheme.typography.labelLarge)
                                            listOf(true to "开", false to "关").forEach { (v, s) ->
                                                TextButton(onClick = { comicCrop64 = v; savePrefs() },
                                                    modifier = Modifier.height(ReadingTouchMin64)
                                                        .widthIn(min = ReadingTouchMin64)
                                                        .clip(CircleShape)
                                                        .background(if (comicCrop64 == v) readerSelBg64
                                                            else Color.Transparent)) {
                                                    Text(s, color = if (comicCrop64 == v) readerFg
                                                        else readerMuted64,
                                                        fontWeight = if (comicCrop64 == v)
                                                            FontWeight.Bold else FontWeight.Normal)
                                                }
                                            }
                                        }
                                        if (comicMode64 == 0) Text(
''')

# 小说分页渲染分支(滚动LazyColumn之前)
rep(r'''                    } else LazyColumn(state = readerState,
                        contentPadding = PaddingValues(
                            top = ReadingTouchMin64 + ReadingCompactSpacing64,
                            bottom = ReadingTouchMin64 + ReadingCompactSpacing64),
                        modifier = Modifier.fillMaxSize()
                        .clickable(interactionSource = readerTapSource64, indication = null) { barsOn = !barsOn }''',
r'''                    } else if (novelPaged64) Box(modifier = Modifier.fillMaxSize()
                        // [64v33] 分页点按分区:左右翻页中间呼工具栏;横滑翻页
                        .pointerInput(novelPages64.size) {
                            detectTapGestures(onTap = { offset ->
                                if (tocOn || setOn || bookmarkOn64 || novelSearchOn64)
                                    return@detectTapGestures
                                val third64 = size.width / 3f
                                when {
                                    offset.x < third64 -> novelTurnPage64(-1)
                                    offset.x > third64 * 2 -> novelTurnPage64(1)
                                    else -> barsOn = !barsOn
                                }
                            })
                        }
                        .pointerInput(novelPages64.size) {
                            detectHorizontalDragGestures(
                                onDragEnd = {
                                    val dir64 = when {
                                        tocOn || setOn || bookmarkOn64 ||
                                            novelSearchOn64 -> 0
                                        novelDragX64 < -80f -> 1
                                        novelDragX64 > 80f -> -1
                                        else -> 0
                                    }
                                    novelDragX64 = 0f
                                    if (dir64 != 0) novelTurnPage64(dir64)
                                },
                                onDragCancel = { novelDragX64 = 0f }
                            ) { change, dragAmount ->
                                change.consume(); novelDragX64 += dragAmount
                            }
                        }) {
                        val pageSegs64 = novelPages64.getOrNull(
                            novelPage64.coerceIn(0,
                                (novelPages64.size - 1).coerceAtLeast(0)))
                            ?: emptyList()
                        Column(modifier = Modifier.fillMaxSize()
                            .padding(top = ReadingTouchMin64 + ReadingCompactSpacing64,
                                bottom = ReadingTouchMin64 + ReadingCompactSpacing64,
                                start = if (wideMargin) ReadingReaderMarginWide64
                                    else ReadingPageSpacing64,
                                end = if (wideMargin) ReadingReaderMarginWide64
                                    else ReadingPageSpacing64)) {
                            if (novelPage64 == 0) Text(safeLatest64(chapterTitle),
                                color = readerFg, fontWeight = FontWeight.Bold,
                                fontFamily = novelFontFamily64,
                                fontSize = (fontSp + 4f).sp,
                                modifier = Modifier.padding(
                                    vertical = ReadingErrorSpacing64))
                            pageSegs64.forEach { seg64 ->
                                Text(if (seg64.title) safeLatest64(seg64.text)
                                        else seg64.text,
                                    color = readerFg,
                                    fontFamily = novelFontFamily64,
                                    fontWeight = if (seg64.title) FontWeight.Bold
                                        else FontWeight.Normal,
                                    fontSize = (if (seg64.title) fontSp + 4f
                                        else fontSp).sp,
                                    lineHeight = ((if (seg64.title) fontSp + 4f
                                        else fontSp) * novelLineMult64).sp,
                                    textAlign = if (justify64 && !seg64.title)
                                        TextAlign.Justify else TextAlign.Start,
                                    modifier = Modifier.padding(bottom =
                                        when (paraGapIdx64) {
                                            0 -> ReadingCompactSpacing64
                                            2 -> ReadingErrorSpacing64
                                            else -> ReadingContentSpacing64
                                        }))
                            }
                        }
                        if (!barsOn && novelPages64.isNotEmpty()) Text(
                            (novelPage64.coerceIn(0, novelPages64.lastIndex) + 1)
                                .toString() + "/" + novelPages64.size + "页",
                            color = readerMuted64,
                            style = MaterialTheme.typography.bodySmall,
                            modifier = Modifier.align(Alignment.BottomEnd)
                                .padding(end = ReadingPageSpacing64,
                                    bottom = ReadingCompactSpacing64))
                    } else LazyColumn(state = readerState,
                        contentPadding = PaddingValues(
                            top = ReadingTouchMin64 + ReadingCompactSpacing64,
                            bottom = ReadingTouchMin64 + ReadingCompactSpacing64),
                        modifier = Modifier.fillMaxSize()
                        .clickable(interactionSource = readerTapSource64, indication = null) { barsOn = !barsOn }''')

# 字体应用:滚动正文+预览卡
rep("                            else Text((if (indent64) \"　　\" else \"\") + p,\n"
    "                                color = readerFg, fontSize = fontSp.sp,\n",
    "                            else Text((if (indent64) \"　　\" else \"\") + p,\n"
    "                                color = readerFg, fontSize = fontSp.sp,\n"
    "                                fontFamily = novelFontFamily64,\n", cnt=1)
# 预览卡两处同形,批量替换
old_preview = "                                            color = readerFg, fontSize = fontSp.sp,\n"
if cur.count(old_preview) != 2: die33("预览卡锚点计数不符:%d"%cur.count(old_preview))
cur = cur.replace(old_preview,
    "                                            color = readerFg, fontSize = fontSp.sp,\n"
    "                                            fontFamily = novelFontFamily64,\n")

# 设置:阅读模式+字体行(速度行之前)
rep(r'''                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("速度", color = readerFg,''',
r'''                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("阅读模式", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf(false to "滚动", true to "分页").forEach { (v, s) ->
                                        TextButton(onClick = { setNovelPaged64(v) },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .widthIn(min = ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (novelPaged64 == v) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (novelPaged64 == v) readerFg
                                                else readerMuted64,
                                                fontWeight = if (novelPaged64 == v)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("字体", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf("系统", "衬线", "无衬线")
                                        .forEachIndexed { i, s ->
                                        TextButton(onClick = { fontIdx64 = i; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .widthIn(min = ReadingTouchMin64)
                                                .clip(CircleShape)
                                                .background(if (fontIdx64 == i) readerSelBg64
                                                    else Color.Transparent)) {
                                            Text(s, color = if (fontIdx64 == i) readerFg
                                                else readerMuted64,
                                                fontWeight = if (fontIdx64 == i)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("速度", color = readerFg,''')

# 底栏加书签/搜索入口(设置钮之前)
rep(r'''                                    IconButton(onClick = { setOn = !setOn }) {
                                        Icon(Icons.Filled.Settings, contentDescription = "阅读设置",''',
r'''                                    TextButton(onClick = { bookmarkOn64 = true },
                                        contentPadding = PaddingValues(
                                            horizontal = ReadingCompactSpacing64),
                                        modifier = Modifier.height(ReadingTouchMin64)) {
                                        Text("书签", maxLines = 1, softWrap = false,
                                            color = readerFg)
                                    }
                                    TextButton(onClick = { novelSearchOn64 = true },
                                        contentPadding = PaddingValues(
                                            horizontal = ReadingCompactSpacing64),
                                        modifier = Modifier.height(ReadingTouchMin64)) {
                                        Text("搜索", maxLines = 1, softWrap = false,
                                            color = readerFg)
                                    }
                                    IconButton(onClick = { setOn = !setOn }) {
                                        Icon(Icons.Filled.Settings, contentDescription = "阅读设置",''')

# 书签/搜索面板(目录抽屉之后)
rep(r'''                }
                screen == "detail" -> {
                    val d = detail
                    if (blocked64)''',
r'''                    if (bookmarkOn64) Box(modifier = Modifier.fillMaxSize()
                        .background(MaterialTheme.colorScheme.scrim.copy(alpha = 0.4f))
                        .clickable { bookmarkOn64 = false }) {
                        Surface(color = readerBg, contentColor = readerFg,
                            modifier = Modifier.fillMaxHeight().fillMaxWidth(0.85f)
                                .clickable { }) {
                            Column {
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(
                                        horizontal = ReadingPageSpacing64)) {
                                    Text("书签", color = readerFg,
                                        style = MaterialTheme.typography.titleMedium,
                                        modifier = Modifier.weight(1f))
                                    TextButton(onClick = {
                                        val snippet64 = paras.getOrNull(
                                            visibleStart64 + visibleSep64 + visibleRel64)
                                            ?.take(60) ?: ""
                                        saveBookmarks64(bookmarks64 +
                                            NovelBookmark64(visibleChapterIdx64,
                                                visibleRel64,
                                                safeLatest64(visibleTitle64), snippet64,
                                                System.currentTimeMillis()))
                                    }, modifier = Modifier.height(ReadingTouchMin64)) {
                                        Text("添加当前", color = readerFg)
                                    }
                                }
                                HorizontalDivider(color = readerLine64)
                                if (bookmarks64.isEmpty()) Text("暂无书签",
                                    color = readerMuted64,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                                LazyColumn(modifier = Modifier.fillMaxSize()) {
                                    itemsIndexed(bookmarks64,
                                        key = { i, b -> b.time.toString() + ":" + i }) { _, b ->
                                        Row(verticalAlignment = Alignment.CenterVertically,
                                            modifier = Modifier.fillMaxWidth()
                                                .heightIn(min = ReadingTouchMin64)
                                                .clickable { jumpNovel64(b.chapter, b.para) }
                                                .padding(horizontal = ReadingPageSpacing64,
                                                    vertical = ReadingCompactSpacing64)) {
                                            Column(modifier = Modifier.weight(1f)) {
                                                Text(safeLatest64(b.title), maxLines = 1,
                                                    overflow = TextOverflow.Ellipsis,
                                                    color = readerFg)
                                                Text(b.snippet, maxLines = 2,
                                                    overflow = TextOverflow.Ellipsis,
                                                    color = readerMuted64,
                                                    style = MaterialTheme.typography.bodySmall)
                                            }
                                            TextButton(onClick = {
                                                saveBookmarks64(bookmarks64 - b)
                                            }, modifier = Modifier.height(ReadingTouchMin64)) {
                                                Text("删除", color = readerFg)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    if (novelSearchOn64) Box(modifier = Modifier.fillMaxSize()
                        .background(MaterialTheme.colorScheme.scrim.copy(alpha = 0.4f))
                        .clickable { novelSearchOn64 = false }) {
                        Surface(color = readerBg, contentColor = readerFg,
                            modifier = Modifier.fillMaxHeight().fillMaxWidth(0.85f)
                                .clickable { }) {
                            Column {
                                Text("书内搜索", color = readerFg,
                                    style = MaterialTheme.typography.titleMedium,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(
                                        horizontal = ReadingPageSpacing64)) {
                                    OutlinedTextField(value = novelSearchQuery64,
                                        onValueChange = { novelSearchQuery64 = it },
                                        singleLine = true,
                                        modifier = Modifier.weight(1f))
                                    TextButton(onClick = { runNovelSearch64() },
                                        modifier = Modifier.height(ReadingTouchMin64)) {
                                        Text("搜索", color = readerFg)
                                    }
                                }
                                if (novelSearchMsg64.isNotEmpty()) Text(novelSearchMsg64,
                                    color = readerMuted64,
                                    style = MaterialTheme.typography.bodySmall,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                                HorizontalDivider(color = readerLine64)
                                LazyColumn(modifier = Modifier.fillMaxSize()) {
                                    itemsIndexed(novelSearchHits64,
                                        key = { i, h -> h.chapter.toString() + ":" +
                                            h.para + ":" + i }) { _, h ->
                                        Column(modifier = Modifier.fillMaxWidth()
                                            .heightIn(min = ReadingTouchMin64)
                                            .clickable { jumpNovel64(h.chapter, h.para) }
                                            .padding(horizontal = ReadingPageSpacing64,
                                                vertical = ReadingCompactSpacing64)) {
                                            Text(safeLatest64(h.title), maxLines = 1,
                                                overflow = TextOverflow.Ellipsis,
                                                color = readerFg)
                                            Text(h.snippet, maxLines = 2,
                                                overflow = TextOverflow.Ellipsis,
                                                color = readerMuted64,
                                                style = MaterialTheme.typography.bodySmall)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                screen == "detail" -> {
                    val d = detail
                    if (blocked64)''')


# 进度拖动分页落页码
rep(r'''                                            if (f64 >= 0f && paras.isNotEmpty()) {
                                                val target64 = visibleStart64 + visibleSep64 +
                                                    (f64 * (visibleCount64 - 1) + 0.5f).toInt()
                                                scope.launch {
                                                    readerState.scrollToItem(
                                                        (target64 + 1).coerceIn(
                                                            0, paras.size))
                                                }
                                            }''',
r'''                                            if (f64 >= 0f && novelPaged64 &&
                                                novelPages64.isNotEmpty()) {
                                                // [64v33] 分页拖进度落页码,不滚LazyColumn
                                                novelPage64 = (f64 *
                                                    novelPages64.lastIndex + 0.5f).toInt()
                                                    .coerceIn(0, novelPages64.lastIndex)
                                            } else if (f64 >= 0f && paras.isNotEmpty()) {
                                                val target64 = visibleStart64 + visibleSep64 +
                                                    (f64 * (visibleCount64 - 1) + 0.5f).toInt()
                                                scope.launch {
                                                    readerState.scrollToItem(
                                                        (target64 + 1).coerceIn(
                                                            0, paras.size))
                                                }
                                            }''')

# 终态断言:import白名单更新+计数+括号
import_whitelist33 = {
 "android.app.Activity","android.content.Context","android.content.Intent",
 "android.content.IntentFilter","android.content.SharedPreferences","android.graphics.Bitmap",
 "android.graphics.Rect","android.provider.Settings","android.os.BatteryManager",
 "android.os.Build","android.os.Bundle","android.view.KeyEvent","android.view.WindowManager",
 "androidx.activity.ComponentActivity","androidx.activity.compose.BackHandler",
 "androidx.activity.compose.setContent","androidx.compose.animation.AnimatedVisibility",
 "androidx.compose.animation.fadeIn","androidx.compose.animation.fadeOut",
 "androidx.compose.animation.slideInVertically","androidx.compose.animation.slideOutVertically",
 "androidx.compose.foundation.background","androidx.compose.foundation.clickable",
 "androidx.compose.foundation.gestures.detectHorizontalDragGestures",
 "androidx.compose.foundation.gestures.detectTapGestures",
 "androidx.compose.foundation.gestures.detectTransformGestures",
 "androidx.compose.foundation.gestures.detectVerticalDragGestures",
 "androidx.compose.foundation.gestures.rememberTransformableState",
 "androidx.compose.foundation.gestures.scrollBy",
 "androidx.compose.foundation.gestures.transformable",
 "androidx.compose.foundation.interaction.MutableInteractionSource",
 "androidx.compose.foundation.layout.Arrangement","androidx.compose.foundation.layout.PaddingValues",
 "androidx.compose.foundation.layout.Box","androidx.compose.foundation.layout.Column",
 "androidx.compose.foundation.layout.Row","androidx.compose.foundation.layout.Spacer",
 "androidx.compose.foundation.layout.aspectRatio","androidx.compose.foundation.layout.fillMaxHeight",
 "androidx.compose.foundation.layout.fillMaxSize","androidx.compose.foundation.layout.fillMaxWidth",
 "androidx.compose.foundation.layout.height","androidx.compose.foundation.layout.heightIn",
 "androidx.compose.foundation.layout.padding","androidx.compose.foundation.layout.size",
 "androidx.compose.foundation.layout.width","androidx.compose.foundation.layout.widthIn",
 "androidx.compose.foundation.lazy.LazyColumn","androidx.compose.foundation.rememberScrollState",
 "androidx.compose.foundation.verticalScroll","androidx.compose.foundation.lazy.LazyRow",
 "androidx.compose.foundation.lazy.grid.GridCells","androidx.compose.foundation.lazy.grid.GridItemSpan",
 "androidx.compose.foundation.lazy.grid.LazyVerticalGrid",
 "androidx.compose.foundation.lazy.grid.rememberLazyGridState",
 "androidx.compose.foundation.lazy.grid.items","androidx.compose.foundation.lazy.items",
 "androidx.compose.foundation.lazy.itemsIndexed",
 "androidx.compose.foundation.lazy.rememberLazyListState",
 "androidx.compose.foundation.shape.CircleShape",
 "androidx.compose.foundation.shape.RoundedCornerShape",
 "androidx.compose.foundation.text.BasicTextField",
 "androidx.compose.foundation.text.KeyboardActions",
 "androidx.compose.foundation.text.KeyboardOptions","androidx.compose.material.icons.Icons",
 "androidx.compose.material.icons.automirrored.filled.ArrowBack",
 "androidx.compose.material.icons.automirrored.filled.List",
 "androidx.compose.material.icons.filled.Book","androidx.compose.material.icons.filled.Close",
 "androidx.compose.material.icons.filled.Explore","androidx.compose.material.icons.filled.History",
 "androidx.compose.material.icons.filled.Search","androidx.compose.material.icons.filled.Settings",
 "androidx.compose.material3.AlertDialog","androidx.compose.material3.Button",
 "androidx.compose.material3.ButtonDefaults","androidx.compose.material3.CircularProgressIndicator",
 "androidx.compose.material3.ExperimentalMaterial3Api",
 "androidx.compose.material3.HorizontalDivider","androidx.compose.material3.Icon",
 "androidx.compose.material3.IconButton","androidx.compose.material3.LinearProgressIndicator",
 "androidx.compose.material3.MaterialTheme","androidx.compose.material3.NavigationBar",
 "androidx.compose.material3.NavigationBarItem","androidx.compose.material3.OutlinedButton",
 "androidx.compose.material3.OutlinedTextField","androidx.compose.material3.Scaffold",
 "androidx.compose.material3.Slider","androidx.compose.material3.SliderDefaults",
 "androidx.compose.material3.Surface","androidx.compose.material3.Text",
 "androidx.compose.material3.TextButton","androidx.compose.material3.TopAppBar",
 "androidx.compose.runtime.Composable","androidx.compose.runtime.DisposableEffect",
 "androidx.compose.runtime.LaunchedEffect","androidx.compose.runtime.SideEffect",
 "androidx.compose.runtime.getValue","androidx.compose.runtime.mutableStateOf",
 "androidx.compose.runtime.remember","androidx.compose.runtime.rememberCoroutineScope",
 "androidx.compose.runtime.snapshotFlow","androidx.compose.runtime.setValue",
 "androidx.compose.ui.Alignment","androidx.compose.ui.Modifier",
 "androidx.compose.ui.draw.clip","androidx.compose.ui.graphics.graphicsLayer",
 "androidx.compose.ui.input.pointer.pointerInput","androidx.compose.ui.layout.onSizeChanged",
 "androidx.compose.ui.unit.Constraints","androidx.compose.ui.unit.IntSize",
 "androidx.compose.ui.graphics.Color","androidx.compose.ui.graphics.SolidColor",
 "androidx.compose.ui.graphics.luminance","androidx.compose.ui.layout.ContentScale",
 "androidx.compose.ui.platform.LocalConfiguration","androidx.compose.ui.platform.LocalContext",
 "androidx.compose.ui.platform.LocalDensity","androidx.compose.ui.platform.LocalView",
 "androidx.compose.ui.text.TextMeasurer","androidx.compose.ui.text.TextStyle",
 "androidx.compose.ui.text.rememberTextMeasurer",
 "androidx.compose.ui.text.font.FontFamily","androidx.compose.ui.text.font.FontWeight",
 "androidx.compose.ui.text.input.ImeAction","androidx.compose.ui.text.style.TextAlign",
 "androidx.compose.ui.text.style.TextOverflow","androidx.compose.ui.unit.dp",
 "androidx.compose.ui.unit.sp","androidx.core.view.WindowCompat","coil3.compose.AsyncImage",
 "coil3.request.ImageRequest","coil3.request.transformations","coil3.size.Size",
 "coil3.transform.Transformation","com.github.avbox.osc.ui.theme.AVBoxTheme",
 "com.github.avbox.osc.ui.theme.enableTransparentEdgeToEdge","java.net.URLEncoder",
 "java.text.SimpleDateFormat","java.util.Calendar","java.util.Date","java.util.Locale",
 "java.util.concurrent.TimeUnit","kotlinx.coroutines.CancellationException",
 "kotlinx.coroutines.currentCoroutineContext","kotlinx.coroutines.Dispatchers",
 "kotlinx.coroutines.Job","kotlinx.coroutines.async","kotlinx.coroutines.awaitAll",
 "kotlinx.coroutines.ensureActive","kotlinx.coroutines.delay","kotlinx.coroutines.launch",
 "kotlinx.coroutines.sync.Semaphore","kotlinx.coroutines.sync.withPermit",
 "kotlinx.coroutines.withContext","okhttp3.OkHttpClient","okhttp3.Request","org.jsoup.Jsoup",
}
found33 = re.findall(r"(?m)^import (\S+)$", cur)
if len(found33) != len(set(found33)): die33("import重复")
unknown33 = [x for x in found33 if x not in import_whitelist33]
if unknown33: die33("import不在白名单(先核官方包名再加):"+str(unknown33))
missing33 = [x for x in import_whitelist33 if x not in found33]
if missing33: die33("import白名单缺失:"+str(missing33))
for need33 in ("[64v33]","ReadingNovelBatch33","paginateNovel64","rememberTextMeasurer",
    "encodeBookmarks64","runNovelSearch64","ComicCropWhite64","comicTurnPage64(dir64)",
    "novelTurnPage64","fontIdx64","v33"):
    if need33 not in cur: die33("终态缺失:"+need33)
if re.search(r"(?m)^\s*#", cur): die33("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals) > 3: die33("dp字面量超token定义:"+str(dp_literals))
if cur.count("{") != cur.count("}"): die33("括号不平衡")
if cur.count("(") != cur.count(")"): die33("圆括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v33] OK")
PY64V33

# === 64 v34 编译修复分页行高Float转Int [64v34] ===
python3 << 'PY64V34'
import pathlib, sys, re
def die34(m): print("[64v34] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die34("缺失ReadingHomeActivity,先跑64v1-v33")
cur=act.read_text(encoding="utf-8")
if "[64v34]" in cur and "ReadingCompileFix34" in cur:
    print("[64v34] 已应用，跳过"); sys.exit(0)
if "[64v33]" not in cur: die34("前置64v33未应用")
if "[64v34]" in cur or "ReadingCompileFix34" in cur: die34("部分命中，拒绝写入")
def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die34("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new,cnt)

rep("[64v32][64v33]", "[64v32][64v33][64v34]")
rep('" · v33"', '" · v34"')
# ceil官方包名 kotlin.math.ceil
rep("import java.util.concurrent.TimeUnit\n",
    "import java.util.concurrent.TimeUnit\nimport kotlin.math.ceil\n")
# 真因:getLineBottom/getLineTop返回Float,used/segH/paraGapPx为Int,混算赋值/plus/compareTo歧义
rep("    var used = 0\n",
    "    var used: Int = 0 // [64v34] ReadingCompileFix34 行高Float ceil转Int,used显式Int\n")
rep("            val lineH = layout.getLineBottom(line) - layout.getLineTop(line)\n",
    "            val lineH: Int = ceil(layout.getLineBottom(line) - layout.getLineTop(line)).toInt()\n")
rep("            var segH = 0\n",
    "            var segH: Int = 0\n")
rep("                val h = layout.getLineBottom(line) - layout.getLineTop(line)\n",
    "                val h: Int = ceil(layout.getLineBottom(line) - layout.getLineTop(line)).toInt()\n")
# 终态断言:裸Float行高清零,ceil转Int恰两处,import恰一处
if cur.count("ceil(layout.getLineBottom(line) - layout.getLineTop(line)).toInt()") != 2:
    die34("ceil行高计数不符")
if re.search(r"val (?:lineH|h) = layout\.getLineBottom", cur): die34("裸Float行高残留")
if cur.count("import kotlin.math.ceil") != 1: die34("ceil import计数不符")
for need34 in ("[64v34]","ReadingCompileFix34","var used: Int = 0","var segH: Int = 0","v34"):
    if need34 not in cur: die34("终态缺失:"+need34)
if re.search(r"(?m)^\s*#", cur): die34("Kotlin产物出现#行")
if cur.count("{") != cur.count("}"): die34("括号不平衡")
if cur.count("(") != cur.count(")"): die34("圆括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v34] OK")
PY64V34

# === 64 v35 划线选字 [64v35] ===
python3 << 'PY64V35'
import pathlib, sys, re
def die35(m): print("[64v35] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die35("缺失ReadingHomeActivity,先跑64v1-v34")
cur=act.read_text(encoding="utf-8")
if "[64v35]" in cur and "ReadingHighlight35" in cur:
    print("[64v35] 已应用，跳过"); sys.exit(0)
if "[64v34]" not in cur: die35("前置64v34未应用")
if "[64v35]" in cur or "ReadingHighlight35" in cur: die35("部分命中，拒绝写入")
def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die35("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new,cnt)

rep("[64v33][64v34]\n", "[64v33][64v34][64v35]\n")
rep('" · v34"', '" · v35"')
rep("import androidx.compose.foundation.text.BasicTextField\n",
    "import androidx.compose.foundation.text.BasicTextField\nimport androidx.compose.foundation.text.selection.SelectionContainer\n")

# 顶层:划线模型+编解码(章|段|起|止|章名|摘录|时间),损坏行跳过
rep("// [64v30] ReadingNovelReader30 音量键滚屏handler",
r'''// [64v35] ReadingHighlight35 划线:整段粒度保存章段偏移摘录,长按选字复制走SelectionContainer
private data class NovelHighlight64(val chapter: Int, val para: Int, val start: Int,
    val end: Int, val title: String, val snippet: String, val time: Long)
private fun encodeHighlights64(list: List<NovelHighlight64>): String =
    list.joinToString("\n") { h ->
        listOf(h.chapter.toString(), h.para.toString(), h.start.toString(),
            h.end.toString(),
            h.title.replace("|", " ").replace("\n", " "),
            h.snippet.replace("|", " ").replace("\n", " "),
            h.time.toString()).joinToString("|")
    }
private fun decodeHighlights64(raw: String?): List<NovelHighlight64> =
    raw.orEmpty().lines().mapNotNull { line ->
        val f = line.split("|")
        if (f.size != 7) null else try {
            NovelHighlight64(f[0].toInt(), f[1].toInt(), f[2].toInt(), f[3].toInt(),
                f[4], f[5], f[6].toLong())
        } catch (e: Exception) { null }
    }.filter { it.chapter >= 0 && it.para >= 0 && it.start >= 0 && it.end >= it.start }

// [64v30] ReadingNovelReader30 音量键滚屏handler''')

# 状态
rep("    var bookmarkOn64 by remember { mutableStateOf(false) }\n",
    "    var bookmarkOn64 by remember { mutableStateOf(false) }\n"
    "    var highlights64 by remember { mutableStateOf<List<NovelHighlight64>>(emptyList()) } // [64v35] ReadingHighlight35\n"
    "    var highlightOn64 by remember { mutableStateOf(false) }\n"
    "    var highlightMsg64 by remember { mutableStateOf(\"\") }\n")

# 存取+添加(被拦章不保存),跳章关面板
rep("    fun jumpNovel64(chapter: Int, para: Int) {\n        bookmarkOn64 = false; novelSearchOn64 = false\n",
r'''    // [64v35] ReadingHighlight35 划线存取:按书存prefs上限200,被拦章不保存
    fun saveHighlights64(list: List<NovelHighlight64>) {
        highlights64 = list.sortedByDescending { it.time }.take(200)
        if (currentBookUrl.isNotEmpty()) prefs.edit()
            .putString("highlights:" + currentBookUrl,
                encodeHighlights64(highlights64)).apply()
    }
    fun addHighlight64(globalPara64: Int) {
        val d = detail ?: return
        val text64 = content.split("\n\n").filter { it.isNotBlank() }
            .getOrNull(globalPara64) ?: return
        if (text64.startsWith("◆ ")) return
        val entryIdx64 = chapterStarts64.indexOfLast { it.second <= globalPara64 }
        val entry64 = chapterStarts64.getOrNull(entryIdx64) ?: (chapterIdx to 0)
        val sep64 = if (entryIdx64 > 0) 1 else 0
        val rel64 = (globalPara64 - entry64.second - sep64).coerceAtLeast(0)
        val title64 = d.chapters.getOrNull(entry64.first)?.first ?: chapterTitle
        if (adultChapter64(title64) || readerBlocked64 != null) {
            highlightMsg64 = "该章已被拦截，不保存划线"; highlightOn64 = true; return
        }
        if (highlights64.any { it.chapter == entry64.first && it.para == rel64 }) {
            highlightMsg64 = "这一段已经划过了"; highlightOn64 = true; return
        }
        saveHighlights64(highlights64 + NovelHighlight64(entry64.first, rel64, 0,
            text64.length, safeLatest64(title64), text64.take(120),
            System.currentTimeMillis()))
        highlightMsg64 = "已划线，长按正文可选字复制"
    }
    fun jumpNovel64(chapter: Int, para: Int) {
        bookmarkOn64 = false; novelSearchOn64 = false; highlightOn64 = false
''')

# 换书加载划线
rep('        bookmarks64 = decodeBookmarks64(prefs.getString("bookmarks:" + currentBookUrl, ""))\n',
    '        bookmarks64 = decodeBookmarks64(prefs.getString("bookmarks:" + currentBookUrl, ""))\n'
    '        highlights64 = decodeHighlights64(prefs.getString("highlights:" + currentBookUrl, "")) // [64v35]\n')

# 工具栏淡出:划线面板开不淡出
rep("    LaunchedEffect(barsOn, tocOn, setOn, loading, screen, dragProgress64) {\n        if (barsOn && !tocOn && !setOn && !loading && screen == \"reader\" &&\n",
    "    LaunchedEffect(barsOn, tocOn, setOn, loading, screen, dragProgress64, highlightOn64) {\n        if (barsOn && !tocOn && !setOn && !highlightOn64 && !loading && screen == \"reader\" &&\n")

# 返回层级
rep("        comicTocOn64 || comicSetOn64 || bookmarkOn64 || novelSearchOn64 || tab != 1) {\n",
    "        comicTocOn64 || comicSetOn64 || bookmarkOn64 || novelSearchOn64 || highlightOn64 || tab != 1) {\n")
rep("            bookmarkOn64 -> bookmarkOn64 = false\n",
    "            highlightOn64 -> highlightOn64 = false\n            bookmarkOn64 -> bookmarkOn64 = false\n")

# 分页点按/横滑守卫加划线面板
rep("                                if (tocOn || setOn || bookmarkOn64 || novelSearchOn64)\n",
    "                                if (tocOn || setOn || bookmarkOn64 || novelSearchOn64 || highlightOn64)\n")
rep("                                        tocOn || setOn || bookmarkOn64 ||\n                                            novelSearchOn64 -> 0\n",
    "                                        tocOn || setOn || bookmarkOn64 || highlightOn64 ||\n                                            novelSearchOn64 -> 0\n")

# 分页正文:可选字+划线底色+长按划整段
rep(r'''                            pageSegs64.forEach { seg64 ->
                                Text(if (seg64.title) safeLatest64(seg64.text)
                                        else seg64.text,''',
r'''                            pageSegs64.forEach { seg64 ->
                                val segEntryIdx64 = chapterStarts64
                                    .indexOfLast { it.second <= seg64.para }
                                val segEntry64 = chapterStarts64
                                    .getOrNull(segEntryIdx64) ?: (chapterIdx to 0)
                                val segRel64 = (seg64.para - segEntry64.second -
                                    if (segEntryIdx64 > 0) 1 else 0).coerceAtLeast(0)
                                val segHl64 = !seg64.title && highlights64.any {
                                    it.chapter == segEntry64.first && it.para == segRel64 }
                                SelectionContainer {
                                Text(if (seg64.title) safeLatest64(seg64.text)
                                        else seg64.text,''')
rep(r'''                                    modifier = Modifier.padding(bottom =
                                        when (paraGapIdx64) {
                                            0 -> ReadingCompactSpacing64
                                            2 -> ReadingErrorSpacing64
                                            else -> ReadingContentSpacing64
                                        }))
                            }''',
r'''                                    modifier = Modifier
                                        .background(if (segHl64)
                                            readerFg.copy(alpha = 0.18f)
                                            else Color.Transparent)
                                        .pointerInput(seg64.para) {
                                            detectTapGestures(onLongPress = {
                                                if (!seg64.title)
                                                    addHighlight64(seg64.para) })
                                        }
                                        .padding(bottom =
                                        when (paraGapIdx64) {
                                            0 -> ReadingCompactSpacing64
                                            2 -> ReadingErrorSpacing64
                                            else -> ReadingContentSpacing64
                                        }))
                                }
                            }''')

# 滚动正文:可选字+划线底色+长按划整段
rep("                        itemsIndexed(paras, key = { index, _ -> index }) { _, p ->\n",
    "                        itemsIndexed(paras, key = { index, _ -> index }) { paraIdx64, p ->\n")
rep(r'''                            else Text((if (indent64) "　　" else "") + p,
                                color = readerFg, fontSize = fontSp.sp,
                                fontFamily = novelFontFamily64,
                                lineHeight = (fontSp * lineHeight).sp,
                                textAlign = if (justify64) TextAlign.Justify
                                    else TextAlign.Start,
                                modifier = Modifier.padding(bottom = when (paraGapIdx64) {
                                    0 -> ReadingCompactSpacing64
                                    2 -> ReadingErrorSpacing64
                                    else -> ReadingContentSpacing64
                                }))''',
r'''                            else {
                                val paraEntryIdx64 = chapterStarts64
                                    .indexOfLast { it.second <= paraIdx64 }
                                val paraEntry64 = chapterStarts64
                                    .getOrNull(paraEntryIdx64) ?: (chapterIdx to 0)
                                val paraRel64 = (paraIdx64 - paraEntry64.second -
                                    if (paraEntryIdx64 > 0) 1 else 0).coerceAtLeast(0)
                                val paraHl64 = highlights64.any {
                                    it.chapter == paraEntry64.first &&
                                        it.para == paraRel64 }
                                SelectionContainer {
                                Text((if (indent64) "　　" else "") + p,
                                color = readerFg, fontSize = fontSp.sp,
                                fontFamily = novelFontFamily64,
                                lineHeight = (fontSp * lineHeight).sp,
                                textAlign = if (justify64) TextAlign.Justify
                                    else TextAlign.Start,
                                modifier = Modifier
                                    .background(if (paraHl64)
                                        readerFg.copy(alpha = 0.18f)
                                        else Color.Transparent)
                                    .pointerInput(paraIdx64) {
                                        detectTapGestures(onLongPress = {
                                            addHighlight64(paraIdx64) })
                                    }
                                    .padding(bottom = when (paraGapIdx64) {
                                    0 -> ReadingCompactSpacing64
                                    2 -> ReadingErrorSpacing64
                                    else -> ReadingContentSpacing64
                                }))
                                }
                            }''')

# 底栏划线入口(书签与搜索之间)
rep(r'''                                    TextButton(onClick = { novelSearchOn64 = true },''',
r'''                                    TextButton(onClick = { highlightOn64 = true },
                                        contentPadding = PaddingValues(
                                            horizontal = ReadingCompactSpacing64),
                                        modifier = Modifier.height(ReadingTouchMin64)) {
                                        Text("划线", maxLines = 1, softWrap = false,
                                            color = readerFg)
                                    }
                                    TextButton(onClick = { novelSearchOn64 = true },''')

# 划线面板(搜索面板前插入)
rep("                    if (novelSearchOn64) Box(modifier = Modifier.fillMaxSize()\n",
r'''                    if (highlightOn64) Box(modifier = Modifier.fillMaxSize()
                        .background(MaterialTheme.colorScheme.scrim.copy(alpha = 0.4f))
                        .clickable { highlightOn64 = false }) {
                        Surface(color = readerBg, contentColor = readerFg,
                            modifier = Modifier.fillMaxHeight().fillMaxWidth(0.85f)
                                .clickable { }) {
                            Column {
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(
                                        horizontal = ReadingPageSpacing64)) {
                                    Text("划线", color = readerFg,
                                        style = MaterialTheme.typography.titleMedium,
                                        modifier = Modifier.weight(1f))
                                    TextButton(onClick = {
                                        addHighlight64(visibleStart64 +
                                            visibleSep64 + visibleRel64)
                                    }, modifier = Modifier.height(ReadingTouchMin64)) {
                                        Text("划当前段", color = readerFg)
                                    }
                                }
                                Text("长按段落划整段；长按正文可选字复制",
                                    color = readerMuted64,
                                    style = MaterialTheme.typography.bodySmall,
                                    modifier = Modifier.padding(
                                        horizontal = ReadingPageSpacing64))
                                if (highlightMsg64.isNotEmpty()) Text(highlightMsg64,
                                    color = readerMuted64,
                                    style = MaterialTheme.typography.bodySmall,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                                HorizontalDivider(color = readerLine64)
                                if (highlights64.isEmpty()) Text("暂无划线",
                                    color = readerMuted64,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                                LazyColumn(modifier = Modifier.fillMaxSize()) {
                                    itemsIndexed(highlights64,
                                        key = { i, h -> h.time.toString() + ":" + i }) { _, h ->
                                        Row(verticalAlignment = Alignment.CenterVertically,
                                            modifier = Modifier.fillMaxWidth()
                                                .heightIn(min = ReadingTouchMin64)
                                                .clickable { jumpNovel64(h.chapter, h.para) }
                                                .padding(horizontal = ReadingPageSpacing64,
                                                    vertical = ReadingCompactSpacing64)) {
                                            Column(modifier = Modifier.weight(1f)) {
                                                Text(safeLatest64(h.title), maxLines = 1,
                                                    overflow = TextOverflow.Ellipsis,
                                                    color = readerFg)
                                                Text(if (adultChapter64(h.title))
                                                        "该章已被拦截" else h.snippet,
                                                    maxLines = 2,
                                                    overflow = TextOverflow.Ellipsis,
                                                    color = readerMuted64,
                                                    style = MaterialTheme.typography.bodySmall)
                                            }
                                            TextButton(onClick = {
                                                saveHighlights64(highlights64 - h)
                                            }, modifier = Modifier.height(ReadingTouchMin64)) {
                                                Text("删除", color = readerFg)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    if (novelSearchOn64) Box(modifier = Modifier.fillMaxSize()
''')

# 终态断言
for need35 in ("[64v35]","ReadingHighlight35","NovelHighlight64","encodeHighlights64",
    "decodeHighlights64","addHighlight64","SelectionContainer","highlightOn64","v35"):
    if need35 not in cur: die35("终态缺失:"+need35)
if "TextToSpeech" in cur or "听书" in cur: die35("TTS残留")
if cur.count("import androidx.compose.foundation.text.selection.SelectionContainer") != 1:
    die35("SelectionContainer import计数不符")
if re.search(r"(?m)^\s*#", cur): die35("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals) > 3: die35("dp字面量超token定义:"+str(dp_literals))
if cur.count("{") != cur.count("}"): die35("括号不平衡")
if cur.count("(") != cur.count(")"): die35("圆括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v35] OK")
PY64V35

# === 64 v36 LibriVox在线听书最小验证 [64v36] ===
python3 << 'PY64V36'
import pathlib, sys, re
def die36(m): print("[64v36] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die36("缺失ReadingHomeActivity,先跑64v1-v35")
cur=act.read_text(encoding="utf-8")
if "[64v36]" in cur and "ReadingAudio36" in cur:
    print("[64v36] 已应用，跳过"); sys.exit(0)
if "[64v35]" not in cur: die36("前置64v35未应用")
if "[64v36]" in cur or "ReadingAudio36" in cur: die36("部分命中，拒绝写入")
def rep(old,new,cnt=1):
    global cur
    if cur.count(old)!=cnt: die36("锚点计数不符(%d!=%d): "%(cur.count(old),cnt)+old[:90])
    cur=cur.replace(old,new,cnt)

rep("[64v34][64v35]\n", "[64v34][64v35][64v36]\n")
rep('" · v35"', '" · v36"')
rep("import androidx.compose.foundation.text.selection.SelectionContainer\n",
    "import androidx.compose.foundation.text.selection.SelectionContainer\n"
    "import androidx.lifecycle.Lifecycle\n"
    "import androidx.lifecycle.LifecycleEventObserver\n"
    "import androidx.lifecycle.compose.LocalLifecycleOwner\n"
    "import androidx.media3.common.MediaItem\n"
    "import androidx.media3.common.PlaybackException\n"
    "import androidx.media3.common.Player\n"
    "import androidx.media3.exoplayer.ExoPlayer\n"
    "import kotlinx.coroutines.coroutineScope\n"
    "import org.json.JSONObject\n")

rep("// [64v35] ReadingHighlight35 划线:整段粒度保存章段偏移摘录,长按选字复制走SelectionContainer",
r'''// [64v36] ReadingAudio36 在线听书:来源可替换独立模块,LibriVox为首个验证来源(中文书目不足,非最终书库)
private data class AudioChapter64(val title: String, val url: String, val seconds: Long)
private data class AudioBook64(val id: String, val title: String, val author: String,
    val desc: String, val cover: String, val total: String, val chapters: List<AudioChapter64>)
private interface AudioBookSource64 {
    suspend fun list(): Pair<List<AudioBook64>, Int>
    suspend fun detail(id: String): AudioBook64
}
private object LibriVoxSource64 : AudioBookSource64 {
    // 中文书目初始清单,2026-12-28全量扫目录实测28本;接口无语言筛选,刷新入口重拉每本详情
    val seedIds64 = listOf("6123","9414","6026","14135","1952","1800","15726","6224",
        "441","584","1266","2018","6886","871","6940","2070","2073","14648","15343",
        "20249","2291","2135","5140","5613","5659","6044","13410","13982")
    private fun getJson64(url: String): JSONObject {
        val req = Request.Builder().url(url)
            .header("User-Agent", "HarBox/64v36 (LibriVox audiobook)").build()
        http64.newCall(req).execute().use { resp ->
            if (!resp.isSuccessful) throw Exception("HTTP " + resp.code)
            return JSONObject(resp.body?.string() ?: throw Exception("空响应"))
        }
    }
    private fun parseBook64(o: JSONObject, withChapters: Boolean): AudioBook64 {
        val authors = o.optJSONArray("authors")
        val author = if (authors != null && authors.length() > 0) {
            val a = authors.optJSONObject(0)
            ((a?.optString("first_name") ?: "") + " " +
                (a?.optString("last_name") ?: "")).trim()
        } else ""
        val secs = o.optJSONArray("sections")
        val chapters = if (withChapters && secs != null) (0 until secs.length()).mapNotNull { i ->
            val s = secs.optJSONObject(i) ?: return@mapNotNull null
            val u = s.optString("listen_url")
            if (u.isBlank()) null else AudioChapter64(
                s.optString("title").ifBlank { "第" + (i + 1) + "章" }, u,
                s.optString("playtime").toLongOrNull() ?: 0L)
        } else emptyList()
        return AudioBook64(o.optString("id"), o.optString("title"), author,
            o.optString("description").replace(Regex("<[^>]+>"), "").trim(),
            o.optString("coverart_thumbnail"), o.optString("totaltime"), chapters)
    }
    override suspend fun list(): Pair<List<AudioBook64>, Int> = coroutineScope {
        val sem = Semaphore(4)
        val results = seedIds64.map { id -> async(Dispatchers.IO) {
            sem.withPermit { try {
                val books = getJson64("https://librivox.org/api/feed/audiobooks/?id=" + id +
                    "&format=json&coverart=1").optJSONArray("books")
                books?.optJSONObject(0)?.let { parseBook64(it, false) }
            } catch (e: Exception) { null } }
        } }.awaitAll()
        Pair(results.filterNotNull(), results.count { it == null })
    }
    override suspend fun detail(id: String): AudioBook64 = withContext(Dispatchers.IO) {
        val books = getJson64("https://librivox.org/api/feed/audiobooks/?id=" + id +
            "&format=json&extended=1&coverart=1").optJSONArray("books")
        val o = books?.optJSONObject(0) ?: throw Exception("书目不存在")
        val book = parseBook64(o, true)
        if (book.chapters.isEmpty()) throw Exception("该书暂无可播章节")
        book
    }
}
private fun fmtAudioTime64(ms: Long): String {
    val s = (ms / 1000).coerceAtLeast(0)
    return if (s >= 3600) "%d:%02d:%02d".format(s / 3600, s % 3600 / 60, s % 60)
        else "%d:%02d".format(s / 60, s % 60)
}

// [64v35] ReadingHighlight35 划线:整段粒度保存章段偏移摘录,长按选字复制走SelectionContainer''')

rep("    var highlightMsg64 by remember { mutableStateOf(\"\") }\n",
    "    var highlightMsg64 by remember { mutableStateOf(\"\") }\n"
    "    var audioOn64 by remember { mutableStateOf(false) } // [64v36] ReadingAudio36 听书分段\n"
    "    var audioBooks64 by remember { mutableStateOf<List<AudioBook64>>(emptyList()) }\n"
    "    var audioLoading64 by remember { mutableStateOf(false) }\n"
    "    var audioError64 by remember { mutableStateOf<String?>(null) }\n"
    "    var audioFailCount64 by remember { mutableStateOf(0) }\n"
    "    var audioDetail64 by remember { mutableStateOf<AudioBook64?>(null) }\n"
    "    var audioChapter64 by remember { mutableStateOf(-1) }\n"
    "    var audioPlaying64 by remember { mutableStateOf(false) }\n"
    "    var audioPos64 by remember { mutableStateOf(0L) }\n"
    "    var audioDur64 by remember { mutableStateOf(0L) }\n"
    "    var audioPlayer64 by remember { mutableStateOf<ExoPlayer?>(null) }\n"
    "    var audioPendingSeek64 by remember { mutableStateOf(-1L) }\n"
    "    var audioFinished64 by remember { mutableStateOf(false) }\n")

rep("    // [64v27] ReadingAuditFix27 回发现页",
r'''    // [64v36] ReadingAudio36 听书函数:生命周期离开详情/切分段/退出即保存并释放,不做后台播放
    fun saveAudioProgress64() {
        val book = audioDetail64 ?: return
        val p = audioPlayer64 ?: return
        if (audioChapter64 < 0) return
        prefs.edit().putInt("audioChapter:" + book.id, audioChapter64)
            .putLong("audioPos:" + book.id, p.currentPosition.coerceAtLeast(0)).apply()
    }
    fun stopAudio64() {
        saveAudioProgress64()
        audioPlayer64?.let { it.pause(); it.release() }
        audioPlayer64 = null; audioPlaying64 = false; audioPendingSeek64 = -1L
    }
    fun loadAudioList64() {
        if (audioLoading64) return
        audioLoading64 = true; audioError64 = null
        scope.launch {
            try {
                val (list, fails) = LibriVoxSource64.list()
                audioBooks64 = list; audioFailCount64 = fails
                if (list.isEmpty()) audioError64 = "书目加载失败，检查网络后重试"
            } catch (e: Exception) {
                if (audioBooks64.isEmpty()) audioError64 = "书目加载失败：" + (e.message ?: "网络错误")
            }
            audioLoading64 = false
        }
    }
    fun playAudioChapter64(index: Int, seekMs: Long) {
        val book = audioDetail64 ?: return
        val chapter = book.chapters.getOrNull(index) ?: return
        saveAudioProgress64()
        audioChapter64 = index; audioFinished64 = false; audioError64 = null
        audioPos64 = seekMs.coerceAtLeast(0); audioDur64 = chapter.seconds * 1000
        val player = audioPlayer64 ?: ExoPlayer.Builder(context).build().also { created ->
            created.addListener(object : Player.Listener {
                override fun onPlaybackStateChanged(state: Int) {
                    if (state == Player.STATE_READY) {
                        val dur = created.duration
                        if (dur > 0) audioDur64 = dur
                        val pending = audioPendingSeek64
                        if (pending >= 0) {
                            audioPendingSeek64 = -1L
                            if (dur <= 0 || pending < dur - 3000) created.seekTo(pending)
                            else audioPos64 = 0L
                        }
                    } else if (state == Player.STATE_ENDED) {
                        val b = audioDetail64
                        if (b != null && audioChapter64 in 0 until b.chapters.lastIndex) {
                            playAudioChapter64(audioChapter64 + 1, 0L)
                        } else {
                            audioPlaying64 = false; audioFinished64 = true
                            if (b != null) prefs.edit()
                                .putInt("audioChapter:" + b.id, 0)
                                .putLong("audioPos:" + b.id, 0L).apply()
                        }
                    }
                }
                override fun onIsPlayingChanged(isPlaying: Boolean) {
                    audioPlaying64 = isPlaying
                    if (!isPlaying) saveAudioProgress64()
                }
                override fun onPlayerError(error: PlaybackException) {
                    audioPlaying64 = false
                    audioError64 = "播放失败：" + (error.message ?: "音频地址不可达")
                }
            })
            audioPlayer64 = created
        }
        audioPendingSeek64 = seekMs.coerceAtLeast(0)
        player.setMediaItem(MediaItem.fromUri(chapter.url))
        player.prepare(); player.play()
    }
    fun openAudioBook64(book: AudioBook64) {
        stopAudio64(); audioDetail64 = null; audioChapter64 = -1
        audioError64 = null; audioLoading64 = true; screen = "audioDetail"
        scope.launch {
            try {
                val full = LibriVoxSource64.detail(book.id)
                audioDetail64 = full
                val savedCh = prefs.getInt("audioChapter:" + full.id, 0)
                audioChapter64 = savedCh.coerceIn(0, full.chapters.lastIndex)
                audioPos64 = prefs.getLong("audioPos:" + full.id, 0L).coerceAtLeast(0)
                audioDur64 = full.chapters[audioChapter64].seconds * 1000
                if (audioDur64 > 0 && audioPos64 >= audioDur64 - 3000) audioPos64 = 0L
            } catch (e: Exception) {
                audioError64 = "详情加载失败：" + (e.message ?: "网络错误")
            }
            audioLoading64 = false
        }
    }
    // [64v27] ReadingAuditFix27 回发现页''')

rep("    fun returnHome64() {\n        job?.cancel();",
    "    fun returnHome64() {\n        stopAudio64() // [64v36] 离开详情停播释放\n        job?.cancel();")

rep("    DisposableEffect(Unit) {\n        onDispose {\n            readingVolumeKey64 = null",
r'''    val lifecycleOwner64 = LocalLifecycleOwner.current // [64v36] ReadingAudio36
    DisposableEffect(lifecycleOwner64) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_PAUSE) {
                saveAudioProgress64(); audioPlayer64?.pause()
            }
        }
        lifecycleOwner64.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner64.lifecycle.removeObserver(observer) }
    }
    DisposableEffect(Unit) {
        onDispose {
            stopAudio64() // [64v36] 退出阅读页释放播放器
            readingVolumeKey64 = null''')

rep("    // [64v30] 状态行:时间+电量真实值,阅读页每20秒刷新",
r'''    LaunchedEffect(audioPlaying64) { // [64v36] ReadingAudio36 播放位置与定期保存
        var tick = 0
        while (audioPlaying64) {
            audioPlayer64?.let { p ->
                audioPos64 = p.currentPosition.coerceAtLeast(0)
                if (p.duration > 0) audioDur64 = p.duration
            }
            tick++; if (tick % 5 == 0) saveAudioProgress64()
            delay(1000L)
        }
    }
    // [64v30] 状态行:时间+电量真实值,阅读页每20秒刷新''')

rep('            screen == "detail" -> returnHome64()',
    '            screen == "audioDetail" -> { stopAudio64(); screen = "home" } // [64v36]\n'
    '            screen == "detail" -> returnHome64()')

rep('                    "detail" -> detail?.title ?: "详情"',
    '                    "detail" -> detail?.title ?: "详情"\n'
    '                    "audioDetail" -> audioDetail64?.title ?: "听书" // [64v36]')

rep('                // [64v29] ReadingComicReader29 漫画独立阅读页',
r'''                screen == "audioDetail" -> Column(modifier = Modifier.fillMaxSize()
                    .padding(horizontal = ReadingPageSpacing64)) { // [64v36] ReadingAudio36
                    val book64 = audioDetail64
                    if (audioLoading64 && book64 == null) {
                        Spacer(modifier = Modifier.height(ReadingErrorSpacing64))
                        CircularProgressIndicator()
                        Text("正在加载章节…", color = MaterialTheme.colorScheme.onSurfaceVariant)
                    } else if (book64 == null) {
                        Spacer(modifier = Modifier.height(ReadingErrorSpacing64))
                        Text(audioError64 ?: "详情加载失败",
                            color = MaterialTheme.colorScheme.error)
                        Button(onClick = { screen = "home" }) { Text("回书目") }
                    } else {
                        Row(modifier = Modifier.padding(vertical = ReadingContentSpacing64)) {
                            if (book64.cover.isNotBlank()) AsyncImage(model = book64.cover,
                                contentDescription = book64.title,
                                modifier = Modifier.width(ReadingThumbWidth64)
                                    .aspectRatio(ReadingCoverAspectRatio64)
                                    .clip(RoundedCornerShape(ReadingCoverCorner64))
                                    .background(MaterialTheme.colorScheme.surfaceContainerHigh),
                                contentScale = ContentScale.Crop)
                            Column(modifier = Modifier.padding(start = ReadingContentSpacing64)) {
                                Text(book64.title, style = MaterialTheme.typography.titleMedium)
                                if (book64.author.isNotBlank()) Text(book64.author,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    style = MaterialTheme.typography.bodySmall)
                                Text(book64.chapters.size.toString() + "章 · " + book64.total +
                                    " · LibriVox 公版录音",
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    style = MaterialTheme.typography.bodySmall)
                                if (audioChapter64 >= 0) Text(
                                    "上次听到第" + (audioChapter64 + 1) + "章 " +
                                        fmtAudioTime64(audioPos64),
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    style = MaterialTheme.typography.bodySmall)
                            }
                        }
                        if (book64.desc.isNotBlank()) Text(book64.desc, maxLines = 4,
                            overflow = TextOverflow.Ellipsis,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall)
                        if (audioError64 != null) Text(audioError64 ?: "",
                            color = MaterialTheme.colorScheme.error,
                            style = MaterialTheme.typography.bodySmall)
                        if (audioFinished64) Text("已播完最后一章，再点播放从头听",
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall)
                        Slider(value = if (audioDur64 > 0)
                                (audioPos64.toFloat() / audioDur64).coerceIn(0f, 1f) else 0f,
                            onValueChange = { frac ->
                                if (audioDur64 > 0) audioPos64 = (frac * audioDur64).toLong()
                            },
                            onValueChangeFinished = {
                                val target = audioPos64
                                if (audioPlayer64 != null && audioChapter64 >= 0)
                                    audioPlayer64?.seekTo(target)
                                else if (audioChapter64 >= 0)
                                    playAudioChapter64(audioChapter64, target)
                                saveAudioProgress64()
                            },
                            modifier = Modifier.fillMaxWidth())
                        Row(verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.fillMaxWidth()) {
                            Text(fmtAudioTime64(audioPos64) + " / " +
                                fmtAudioTime64(audioDur64),
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                modifier = Modifier.weight(1f))
                            TextButton(onClick = {
                                if (audioChapter64 > 0)
                                    playAudioChapter64(audioChapter64 - 1, 0L)
                            }, enabled = audioChapter64 > 0,
                                modifier = Modifier.height(ReadingTouchMin64)) {
                                Text("上一章") }
                            Button(onClick = {
                                val p = audioPlayer64
                                when {
                                    audioFinished64 -> playAudioChapter64(0, 0L)
                                    p != null && audioPlaying64 -> p.pause()
                                    p != null && audioChapter64 >= 0 -> p.play()
                                    audioChapter64 >= 0 ->
                                        playAudioChapter64(audioChapter64, audioPos64)
                                }
                            }, modifier = Modifier.height(ReadingTouchMin64)) {
                                Text(if (audioPlaying64) "暂停" else "播放") }
                            TextButton(onClick = {
                                if (audioChapter64 in 0 until book64.chapters.lastIndex)
                                    playAudioChapter64(audioChapter64 + 1, 0L)
                            }, enabled = audioChapter64 in 0 until book64.chapters.lastIndex,
                                modifier = Modifier.height(ReadingTouchMin64)) {
                                Text("下一章") }
                        }
                        Text("离开本页即暂停并保存进度，本版不支持后台播放",
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall)
                        LazyColumn(modifier = Modifier.fillMaxSize()) {
                            itemsIndexed(book64.chapters,
                                key = { i, c -> i.toString() + c.url }) { i, c ->
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.fillMaxWidth()
                                        .heightIn(min = ReadingTouchMin64)
                                        .clickable { playAudioChapter64(i, 0L) }
                                        .padding(vertical = ReadingCompactSpacing64)) {
                                    Text((i + 1).toString() + ". " + c.title,
                                        maxLines = 1, overflow = TextOverflow.Ellipsis,
                                        color = if (i == audioChapter64)
                                            MaterialTheme.colorScheme.primary
                                            else MaterialTheme.colorScheme.onSurface,
                                        modifier = Modifier.weight(1f))
                                    Text(fmtAudioTime64(c.seconds * 1000),
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.bodySmall)
                                }
                                HorizontalDivider(
                                    color = MaterialTheme.colorScheme.outlineVariant)
                            }
                        }
                    }
                }
                // [64v29] ReadingComicReader29 漫画独立阅读页''')

rep('listOf("小说" to false, "漫画" to true).forEach { (label, isComic) ->',
    'listOf("小说" to false, "漫画" to true, "听书" to null).forEach { (label, isComic) -> // [64v36]')
rep("color = if (comic == isComic) MaterialTheme.colorScheme.primaryContainer",
    "color = if ((isComic == null && audioOn64) || (isComic != null && !audioOn64 && comic == isComic)) MaterialTheme.colorScheme.primaryContainer // [64v36]")
rep(r'''                                        .clickable {
                                            if (comic != isComic) {
                                                if (isComic) loadComicCategory(
                                                    comicCatName64, comicCatPath64)
                                                else loadCategory(catName, catPath)
                                            }
                                        }) {''',
r'''                                        .clickable { // [64v36] 切分段停播释放
                                            if (isComic == null) {
                                                if (!audioOn64) { audioOn64 = true
                                                    if (audioBooks64.isEmpty()) loadAudioList64() }
                                            } else {
                                                if (audioOn64) { stopAudio64(); audioOn64 = false }
                                                if (comic != isComic) {
                                                    if (isComic) loadComicCategory(
                                                        comicCatName64, comicCatPath64)
                                                    else loadCategory(catName, catPath)
                                                }
                                            }
                                        }) {''')
rep("color = if (comic == isComic) MaterialTheme.colorScheme.onPrimaryContainer",
    "color = if ((isComic == null && audioOn64) || (isComic != null && !audioOn64 && comic == isComic)) MaterialTheme.colorScheme.onPrimaryContainer // [64v36]")

rep("if (comic) LazyRow(", "if (comic && !audioOn64) LazyRow( // [64v36]")
rep("if (!comic) LazyRow(", "if (!comic && !audioOn64) LazyRow( // [64v36]")
rep("if (searching) LazyColumn(", "if (searching && !audioOn64) LazyColumn(") # [64v36] 注释不进产物防吞modifier
rep("} else Column(modifier = Modifier.fillMaxSize()) {",
r'''} else if (audioOn64) Column(modifier = Modifier.fillMaxSize()) { // [64v36] ReadingAudio36 书目
                        Row(verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.fillMaxWidth()
                                .padding(horizontal = ReadingPageSpacing64,
                                    vertical = ReadingContentSpacing64)) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text("中文有声书 · LibriVox",
                                    style = MaterialTheme.typography.titleMedium,
                                    fontWeight = FontWeight.Bold)
                                Text("公版真人朗读，中文书目较少，验证用来源 · v36",
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    style = MaterialTheme.typography.bodySmall)
                            }
                            TextButton(onClick = { loadAudioList64() },
                                enabled = !audioLoading64,
                                modifier = Modifier.height(ReadingTouchMin64)) {
                                Text(if (audioLoading64) "刷新中" else "刷新") }
                        }
                        if (audioFailCount64 > 0) Text(
                            audioFailCount64.toString() + " 本加载失败，其余可正常听，点刷新重试",
                            color = MaterialTheme.colorScheme.error,
                            style = MaterialTheme.typography.bodySmall,
                            modifier = Modifier.padding(horizontal = ReadingPageSpacing64))
                        if (audioLoading64 && audioBooks64.isEmpty()) Column(
                            modifier = Modifier.fillMaxSize(),
                            horizontalAlignment = Alignment.CenterHorizontally) {
                            Spacer(modifier = Modifier.height(ReadingErrorSpacing64))
                            CircularProgressIndicator()
                            Text("正在加载中文书目…",
                                color = MaterialTheme.colorScheme.onSurfaceVariant)
                        } else if (audioBooks64.isEmpty()) Column(
                            modifier = Modifier.fillMaxSize(),
                            horizontalAlignment = Alignment.CenterHorizontally) {
                            Spacer(modifier = Modifier.height(ReadingErrorSpacing64))
                            Text(audioError64 ?: "暂无书目",
                                color = MaterialTheme.colorScheme.error)
                            Button(onClick = { loadAudioList64() }) { Text("重试") }
                        } else LazyColumn(modifier = Modifier.fillMaxSize()
                            .padding(horizontal = ReadingPageSpacing64)) {
                            items(audioBooks64, key = { it.id }) { book ->
                                Row(modifier = Modifier.fillMaxWidth()
                                    .clickable { openAudioBook64(book) }
                                    .padding(vertical = ReadingContentSpacing64)) {
                                    if (book.cover.isNotBlank()) AsyncImage(model = book.cover,
                                        contentDescription = book.title,
                                        modifier = Modifier.width(ReadingThumbWidth64)
                                            .aspectRatio(ReadingCoverAspectRatio64)
                                            .clip(RoundedCornerShape(ReadingCoverCorner64))
                                            .background(
                                                MaterialTheme.colorScheme.surfaceContainerHigh),
                                        contentScale = ContentScale.Crop)
                                    Column(modifier = Modifier.padding(
                                        start = ReadingContentSpacing64)) {
                                        Text(book.title,
                                            style = MaterialTheme.typography.titleSmall,
                                            maxLines = 2, overflow = TextOverflow.Ellipsis)
                                        Text(listOf(book.author, book.total)
                                            .filter { it.isNotBlank() }.joinToString(" · "),
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                            style = MaterialTheme.typography.bodySmall)
                                    }
                                }
                                HorizontalDivider(
                                    color = MaterialTheme.colorScheme.outlineVariant)
                            }
                        }
                    } else Column(modifier = Modifier.fillMaxSize()) {''')

for need36 in ("[64v36]","ReadingAudio36","AudioBookSource64","LibriVoxSource64",
    "playAudioChapter64","stopAudio64","audioDetail","v36"):
    if need36 not in cur: die36("终态缺失:"+need36)
if "TextToSpeech" in cur: die36("TTS残留")
imports36=[l for l in cur.splitlines() if l.startswith("import ")]
if len(imports36)!=len(set(imports36)): die36("import重复:"+str([x for x in imports36 if imports36.count(x)>1]))
if re.search(r"(?m)^\s*#", cur): die36("Kotlin产物出现#行")
dp_literals = re.findall(r"\b\d+(?:\.\d+)?\.dp\b", cur)
if len(dp_literals) > 3: die36("dp字面量超token定义:"+str(dp_literals))
if cur.count("{") != cur.count("}"): die36("括号不平衡")
if cur.count("(") != cur.count(")"): die36("圆括号不平衡")
act.write_text(cur,encoding="utf-8",newline="\n")
print("[64v36] OK")
PY64V36

# ---- 64v37 撤听书入口:分段恢复小说|漫画,听书代码休眠保留(用户2026-12-28定听书停掉) ----
python3 - << 'PYEOF37'
import pathlib, sys
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v37]" in s:
    print("[64v37] 已应用，跳过"); sys.exit(0)
def die37(m):
    print("[64v37] FAIL:", m); sys.exit(1)
def rep37(old, new):
    global s
    if s.count(old) != 1: die37("锚点数!=1: " + old[:60] + " count=" + str(s.count(old)))
    s = s.replace(old, new)
rep37('listOf("小说" to false, "漫画" to true, "听书" to null).forEach { (label, isComic) -> // [64v36]',
      'listOf("小说" to false, "漫画" to true).forEach { (label, isComic) -> // [64v36][64v37] 撤听书入口')
rep37("[64v35][64v36]", "[64v35][64v36][64v37]")
# 终态自检:听书分段项不存在,audioOn恒false入口(初值false且无置true的UI路径)
if '"听书" to null' in s: die37("听书分段残留")
if s.count("audioOn64 = true") != 1: die37("audioOn置true路径数异常")
cur = s
imports37 = [l for l in cur.splitlines() if l.startswith("import ")]
if len(imports37) != len(set(imports37)): die37("import重复")
p.write_text(s)
print("[64v37] OK")
PYEOF37

# ---- 64v38 切章不弹控制栏:保持切章前显隐(用户2026-12-28报切章控制栏弹出) ----
python3 - << 'PYEOF38'
import pathlib, sys
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v38]" in s:
    print("[64v38] 已应用，跳过"); sys.exit(0)
def die38(m):
    print("[64v38] FAIL:", m); sys.exit(1)
def rep38(old, new):
    global s
    if s.count(old) != 1: die38("锚点数!=1: " + old[:60] + " count=" + str(s.count(old)))
    s = s.replace(old, new)
rep38('screen = "reader"; tocOn = false; setOn = false; barsOn = !append',
      'screen = "reader"; tocOn = false; setOn = false // [64v38] 切章保持控制栏显隐,不强制弹出')
rep38("[64v35][64v36][64v37]", "[64v35][64v36][64v37][64v38]")
if "barsOn = !append" in s: die38("切章弹栏残留")
imports38 = [l for l in s.splitlines() if l.startswith("import ")]
if len(imports38) != len(set(imports38)): die38("import重复")
p.write_text(s)
print("[64v38] OK")
PYEOF38


# ---- 64v39 竞态+真断+整链时限:旧请求失败不回写/Call随取消真断/正文45秒书架120秒封顶 ----
python3 - << 'PYEOF39'
import pathlib, sys
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v39]" in s:
    print("[64v39] 已应用，跳过"); sys.exit(0)
def die39(m):
    print("[64v39] FAIL:", m); sys.exit(1)
def rep39(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die39("锚点数!=" + str(cnt) + ": " + old[:70] + " count=" + str(s.count(old)))
    s = s.replace(old, new)
# import
rep39("import kotlinx.coroutines.ensureActive\n",
      "import kotlinx.coroutines.ensureActive\nimport kotlinx.coroutines.isActive // [64v39]\nimport kotlinx.coroutines.withTimeoutOrNull // [64v39]\n")
# 1) fetch真断:Call随协程取消cancel,deadline剩余时间压单请求timeout
rep39('''private suspend fun fetch64(url: String): String = withContext(Dispatchers.IO) {
    val req = Request.Builder().url(url)
        .header("User-Agent", "Mozilla/5.0 (Linux; Android 14) Chrome/120 Mobile Safari/537.36")
        .header("Referer", BASE64 + "/")
        .build()
    http64.newCall(req).execute().use { resp ->''',
'''private suspend fun fetch64(url: String): String = withContext(Dispatchers.IO) {
    val req = Request.Builder().url(url)
        .header("User-Agent", "Mozilla/5.0 (Linux; Android 14) Chrome/120 Mobile Safari/537.36")
        .header("Referer", BASE64 + "/")
        .build()
    val call64 = http64.newCall(req) // [64v39] ReadingRace39 取消真断Call不占线
    currentCoroutineContext()[Job]?.invokeOnCompletion {
        if (it is CancellationException) call64.cancel()
    }
    call64.execute().use { resp ->''')
rep39('''private suspend fun fetchComic64(url: String): String = withContext(Dispatchers.IO) {
    val req = Request.Builder().url(url)
        .header("User-Agent", "Mozilla/5.0 (Linux; Android 14) Chrome/120 Mobile Safari/537.36")
        .header("Referer", COMIC_BASE64 + "/")
        .build()
    http64.newCall(req).execute().use { resp ->''',
'''private suspend fun fetchComic64(url: String): String = withContext(Dispatchers.IO) {
    val req = Request.Builder().url(url)
        .header("User-Agent", "Mozilla/5.0 (Linux; Android 14) Chrome/120 Mobile Safari/537.36")
        .header("Referer", COMIC_BASE64 + "/")
        .build()
    val call64 = http64.newCall(req) // [64v39] ReadingRace39 取消真断Call不占线
    currentCoroutineContext()[Job]?.invokeOnCompletion {
        if (it is CancellationException) call64.cancel()
    }
    call64.execute().use { resp ->''')
# 2) catch回写守卫:isActive才写error/loading,旧请求失败不回写新页面
rep39('catch (e: Exception) { error = "加载失败：" + (e.message ?: "网络错误") }\n            loading = false',
      'catch (e: Exception) { if (isActive) error = "加载失败：" + (e.message ?: "网络错误") } // [64v39]\n            if (isActive) loading = false', 2)
rep39('catch (e: Exception) { error = "搜索失败：" + (e.message ?: "网络错误") }\n            loading = false',
      'catch (e: Exception) { if (isActive) error = "搜索失败：" + (e.message ?: "网络错误") } // [64v39]\n            if (isActive) loading = false')
rep39('''            catch (e: Exception) {
                pendingChapter64 = -1; pendingUrl64 = ""
                error = "详情加载失败：" + (e.message ?: "网络错误")
            }
            loading = false''',
'''            catch (e: Exception) { // [64v39] 旧详情失败不回写
                if (isActive) {
                    pendingChapter64 = -1; pendingUrl64 = ""
                    error = "详情加载失败：" + (e.message ?: "网络错误")
                }
            }
            if (isActive) loading = false''')
rep39('catch (e: Exception) { moreError = "加载更多失败，点重试" }',
      'catch (e: Exception) { if (job === coroutineContext[Job]) moreError = "加载更多失败，点重试" } // [64v39]', 2)
# append单飞标记只本job清(成功/取消/失败六处同口径)
rep39("if (append) appending64 = false",
      "if (append && job === coroutineContext[Job]) appending64 = false // [64v39]", 6)
# 漫画章catch守卫
rep39('''            catch (e: Exception) {
                if (append && job === coroutineContext[Job]) appending64 = false // [64v39]
                if (comicImages64.isEmpty())
                    error = "本章加载失败：" + (e.message ?: "网络错误")
                else readerTailError = "下一章加载失败：" + (e.message ?: "网络错误")
                loading = false
            }''',
'''            catch (e: Exception) { // [64v39] 旧漫画章失败不回写
                if (append && job === coroutineContext[Job]) appending64 = false
                if (isActive) {
                    if (comicImages64.isEmpty())
                        error = "本章加载失败：" + (e.message ?: "网络错误")
                    else readerTailError = "下一章加载失败：" + (e.message ?: "网络错误")
                    loading = false
                }
            }''')
# 小说章catch守卫(成人拦截恢复旧章也只本job)
rep39('''            catch (e: Exception) {
                if (append && job === coroutineContext[Job]) appending64 = false // [64v39]
                if (e.message == "内容已被拦截") {''',
'''            catch (e: Exception) { // [64v39] 旧章失败不回写/不恢复旧章顶新章
                if (append && job === coroutineContext[Job]) appending64 = false
                if (!isActive) return@launch
                if (e.message == "内容已被拦截") {''')
rep39('''            } catch (e: CancellationException) { throw e }
            catch (e: Exception) {
                readerTailError = "本章后续加载失败：" + (e.message ?: "网络错误")
                loading = false
            }''',
'''            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { // [64v39] 旧重试失败不回写
                if (isActive) {
                    readerTailError = "本章后续加载失败：" + (e.message ?: "网络错误")
                    loading = false
                }
            }''')
# 3) 整链deadline:正文分页45秒/重试45秒/预载20秒,超时明说
rep39('''                    var url: String? = ch.second
                    val visited = HashSet<String>()
                    var first = true
                    var full = ""
                    while (url != null && visited.add(url)) {''',
'''                    var url: String? = ch.second
                    val visited = HashSet<String>()
                    var first = true
                    var full = ""
                    val deadline39 = System.currentTimeMillis() + 45000L // [64v39] 整章45秒封顶
                    while (url != null && visited.add(url)) {
                        if (System.currentTimeMillis() > deadline39)
                            error("正文加载超时（45秒），已停在已加载部分，可点重试继续")''')
rep39('''                var batch64 = 0 // [64v27] 按批30页,visited只防环不锁死继续加载
                while (url != null && url !in visited && batch64 < 30) {''',
'''                var batch64 = 0 // [64v27] 按批30页,visited只防环不锁死继续加载
                val deadline39 = System.currentTimeMillis() + 45000L // [64v39] 重试整链45秒封顶
                while (url != null && url !in visited && batch64 < 30) {
                    if (System.currentTimeMillis() > deadline39)
                        error("后续加载超时（45秒），已停在已加载部分，可点重试继续")''')
rep39('''            var u: String? = nCh.second
            val seen = HashSet<String>()
            var pre = ""
            while (u != null && seen.add(u)) {''',
'''            var u: String? = nCh.second
            val seen = HashSet<String>()
            var pre = ""
            val deadline39 = System.currentTimeMillis() + 20000L // [64v39] 预载20秒封顶不拖当前章
            while (u != null && seen.add(u)) {
                if (System.currentTimeMillis() > deadline39) return''')
# 书架更新检查整批120秒封顶,超时明说且不写半成品
rep39("                }.awaitAll()",
      "                }.let { withTimeoutOrNull(120000L) { it.awaitAll() } } // [64v39] 整批120秒封顶")
rep39('''                ensureActive()
                val byUrl = results.associateBy { it.url }''',
'''                ensureActive()
                if (results == null) { // [64v39] 超时明说,不写半成品检查结果
                    error = "书架更新检查超时（120秒），已停止，下次打开再查"
                    return@launch
                }
                val byUrl = results.associateBy { it.url }''')
rep39("[64v36][64v37][64v38]", "[64v36][64v37][64v38][64v39]")
# 终态自检
for must in ["call64.cancel()", "isActive) error", "deadline39", "withTimeoutOrNull(120000L)"]:
    if must not in s: die39("终态缺失: " + must)
if s.count("call64.cancel()") != 2: die39("真断Call处数!=2")
imports39 = [l for l in s.splitlines() if l.startswith("import ")]
if len(imports39) != len(set(imports39)): die39("import重复")
p.write_text(s)
print("[64v39] OK")
PYEOF39


# ---- 64v40 性能修复:解析移后台/分页仅分页模式后台算/进度derivedStateOf/落盘节流/累积截断 ----
python3 - << 'PYEOF40'
import pathlib, sys, re
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v40]" in s:
    print("[64v40] 已应用，跳过"); sys.exit(0)
def die40(m):
    print("[64v40] FAIL:", m); sys.exit(1)
def rep40(old, new):
    global s
    if s.count(old) != 1: die40("锚点数!=1: " + old[:70] + " count=" + str(s.count(old)))
    s = s.replace(old, new)

# import: derivedStateOf/produceState/collectLatest
rep40("import androidx.compose.runtime.DisposableEffect\n",
      "import androidx.compose.runtime.DisposableEffect\nimport androidx.compose.runtime.derivedStateOf\nimport androidx.compose.runtime.produceState\n")
rep40("import kotlinx.coroutines.ensureActive\n",
      "import kotlinx.coroutines.ensureActive\nimport kotlinx.coroutines.flow.collectLatest\n")

# 1) parse后台包装:定义后插入suspend包装,调用点全量改名(定义行private fun不匹配)
rep40("private fun parseList64(html: String): List<Book64> {",
      "// [64v40] 解析移Dispatchers.Default,主线程只收结果\n"
      "private suspend fun parseListBg64(html: String): List<Book64> =\n"
      "    withContext(Dispatchers.Default) { parseList64(html) }\n"
      "private suspend fun parseDetailBg64(html: String): Detail64 =\n"
      "    withContext(Dispatchers.Default) { parseDetail64(html) }\n"
      "private suspend fun parseComicListBg64(html: String, statusHint: String = \"\",\n"
      "    categoryHint: String = \"\"): List<Book64> =\n"
      "    withContext(Dispatchers.Default) { parseComicList64(html, statusHint, categoryHint) }\n"
      "private suspend fun parseComicDetailBg64(html: String, pageUrl: String): Detail64 =\n"
      "    withContext(Dispatchers.Default) { parseComicDetail64(html, pageUrl) }\n"
      "private suspend fun parseComicImagesBg64(html: String): List<String> =\n"
      "    withContext(Dispatchers.Default) { parseComicImages64(html) }\n"
      "private suspend fun parseContentBg64(html: String): Pair<String, String?> =\n"
      "    withContext(Dispatchers.Default) { parseContent64(html) }\n"
      "private fun parseList64(html: String): List<Book64> {")
for name in ["parseComicList64", "parseComicDetail64", "parseComicImages64",
             "parseList64", "parseDetail64", "parseContent64"]:
    bg = name.replace("64", "Bg64")
    # 只替换调用点:行首非private fun,且不在包装定义内(withContext行含原名需排除)
    lines = s.split("\n"); out = []
    for ln in lines:
        if name + "(" in ln and "private fun " + name not in ln \
                and "withContext(Dispatchers.Default) { " + name not in ln \
                and "private suspend fun " + bg not in ln:
            ln = ln.replace(name + "(", bg + "(")
        out.append(ln)
    s = "\n".join(out)
if re.search(r"(?<!Bg)parse(List|Detail|Content|ComicList|ComicDetail|ComicImages)64\(", s.replace(
        "withContext(Dispatchers.Default) { parse", "withContext(Dispatchers.Default) { BGparse")):
    # 定义行与包装内调用除外后仍有裸调用即失败
    bad = [l for l in s.split("\n") if re.search(
        r"parse(List|Detail|Content|ComicList|ComicDetail|ComicImages)64\(", l)
        and "private fun parse" not in l and "withContext" not in l]
    if bad: die40("parse裸调用残留: " + bad[0][:80])

# 2) 分页仅分页模式+后台:remember同步测量改produceState
rep40("""    val novelPages64 = remember(paras, fontSp, lineIdx, paraGapIdx64, indent64,
        justify64, fontIdx64, wideMargin, novelConfig64.screenWidthDp,
        novelConfig64.screenHeightDp) {
        val marginDp64 = if (wideMargin) 20 else 16
        val widthPx64 = ((novelConfig64.screenWidthDp - marginDp64 * 2) *
            novelDensity64.density).toInt().coerceAtLeast(1)
        val heightPx64 = ((novelConfig64.screenHeightDp - 184) *
            novelDensity64.density).toInt().coerceAtLeast(1)
        val gapPx64 = (when (paraGapIdx64) { 0 -> 8; 2 -> 24; else -> 12 } *
            novelDensity64.density).toInt()
        paginateNovel64(paras, novelMeasurer64, widthPx64, heightPx64, fontSp,
            novelLineMult64, gapPx64, indent64, justify64, novelFontFamily64)
    }""",
"""    // [64v40] 分页仅分页模式计算且移后台,滚动模式零测量;算完前空表,定位effect等非空
    val novelPages64 by produceState<List<List<NovelPageSeg64>>>(
        emptyList(), paras, fontSp, lineIdx, paraGapIdx64, indent64,
        justify64, fontIdx64, wideMargin, novelConfig64.screenWidthDp,
        novelConfig64.screenHeightDp, novelPaged64) {
        if (!novelPaged64) { value = emptyList(); return@produceState }
        val marginDp64 = if (wideMargin) 20 else 16
        val widthPx64 = ((novelConfig64.screenWidthDp - marginDp64 * 2) *
            novelDensity64.density).toInt().coerceAtLeast(1)
        val heightPx64 = ((novelConfig64.screenHeightDp - 184) *
            novelDensity64.density).toInt().coerceAtLeast(1)
        val gapPx64 = (when (paraGapIdx64) { 0 -> 8; 2 -> 24; else -> 12 } *
            novelDensity64.density).toInt()
        value = withContext(Dispatchers.Default) {
            paginateNovel64(paras, novelMeasurer64, widthPx64, heightPx64, fontSp,
                novelLineMult64, gapPx64, indent64, justify64, novelFontFamily64)
        }
    }""")

# 3) 滚动进度derivedStateOf隔离
rep40("""    val visiblePosPara64 = if (screen == "reader" && novelPaged64) novelPageFirstPara64
        else (readerState.firstVisibleItemIndex - 1).coerceAtLeast(0)""",
"""    // [64v40] 滚动位置derivedStateOf隔离,同值不触发下游重组
    val scrollPosPara64 by remember(readerState) {
        derivedStateOf { (readerState.firstVisibleItemIndex - 1).coerceAtLeast(0) }
    }
    val visiblePosPara64 = if (screen == "reader" && novelPaged64) novelPageFirstPara64
        else scrollPosPara64""")

# 4) 落盘节流:collectLatest+500ms合并,末次位置不丢
rep40("        snapshotFlow { readerState.firstVisibleItemIndex }.collect { pos ->",
      "        snapshotFlow { readerState.firstVisibleItemIndex }.collectLatest { pos ->\n"
      "            delay(500L) // [64v40] 落盘节流:滚动中只保留末次,停稳500ms才写")

# 5) 累积截断:append前content超12万字丢最早章,同步chapterStarts并定位到截断后末尾
rep40("""        } else {
            appendBaseParas64 = content.split("\\n\\n").filter { it.isNotBlank() }.size""",
"""        } else {
            // [64v40] 累积上限:超12万字丢最早章防无限膨胀,chapterStarts同步平移
            while (content.length > 120000 && chapterStarts64.size > 2) {
                val dropParas64 = chapterStarts64[1].second
                if (dropParas64 <= 0) break
                val keptParas64 = content.split("\\n\\n").filter { it.isNotBlank() }
                    .drop(dropParas64)
                if (keptParas64.isEmpty()) break
                content = keptParas64.joinToString("\\n\\n")
                chapterStarts64 = chapterStarts64.drop(1)
                    .map { it.first to (it.second - dropParas64).coerceAtLeast(0) }
                readerScrollTarget64 = (keptParas64.size - 1).coerceAtLeast(0)
            }
            appendBaseParas64 = content.split("\\n\\n").filter { it.isNotBlank() }.size""")

rep40("[64v37][64v38][64v39]", "[64v37][64v38][64v39][64v40]")
imports40 = [l for l in s.splitlines() if l.startswith("import ")]
if len(imports40) != len(set(imports40)): die40("import重复")
for must in ["parseListBg64", "produceState", "derivedStateOf", "collectLatest",
             "120000"]:
    if must not in s: die40("终态缺失: " + must)
p.write_text(s)
print("[64v40] OK")
PYEOF40


# ---- 64v41 手势解耦:长按只给选字/双击划整段/段落点按不切工具栏/淡出期底栏不可点(审计批3) ----
python3 - << 'PYEOF41'
import pathlib, sys
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v41]" in s:
    print("[64v41] 已应用，跳过"); sys.exit(0)
def die41(m):
    print("[64v41] FAIL:", m); sys.exit(1)
def rep41(old, new):
    global s
    if s.count(old) != 1: die41("锚点数!=1: " + old[:70] + " count=" + str(s.count(old)))
    s = s.replace(old, new)
# 1) 分页模式:长按划线改双击,长按独占选字
rep41("""                                            detectTapGestures(onLongPress = {
                                                if (!seg64.title)
                                                    addHighlight64(seg64.para) })""",
      """                                            detectTapGestures(onDoubleTap = {
                                                if (!seg64.title)
                                                    addHighlight64(seg64.para) }) // [64v41] 双击划整段,长按只给选字""")
# 2) 滚动模式:双击划线+段落点按消费,点正文不切工具栏(空白/标题/尾部才切),选字取消不误弹
rep41("""                                        detectTapGestures(onLongPress = {
                                            addHighlight64(paraIdx64) })""",
      """                                        detectTapGestures(onTap = { },
                                            onDoubleTap = {
                                                addHighlight64(paraIdx64) }) // [64v41] 双击划整段,点段落不切工具栏""")
# 3) 文案同步
rep41('Text("长按段落划整段；长按正文可选字复制",',
      'Text("双击段落划整段；长按正文可选字复制", // [64v41]')
rep41('highlightMsg64 = "已划线，长按正文可选字复制"',
      'highlightMsg64 = "已划线，双击段落可再划" // [64v41]')
# 4) 工具栏淡出动画期拦截指针,barsOn=false时顶/底栏不可点
rep41("AnimatedVisibility(visible = barsOn, enter = slideInVertically { -it / 6 } + fadeIn(), exit = slideOutVertically { -it / 6 } + fadeOut(), modifier = Modifier.fillMaxSize()) { Column(modifier = Modifier.fillMaxSize()) { // [64v30] 工具栏滑入滑出",
      "AnimatedVisibility(visible = barsOn, enter = slideInVertically { -it / 6 } + fadeIn(), exit = slideOutVertically { -it / 6 } + fadeOut(), modifier = Modifier.fillMaxSize().pointerInput(barsOn) { if (!barsOn) awaitPointerEventScope { while (true) { awaitPointerEvent().changes.forEach { it.consume() } } } }) { Column(modifier = Modifier.fillMaxSize()) { // [64v30][64v41] 淡出期拦截指针防误触")
# 5) 版本标记(包行尾部,避开v39/v40可能改的行;若v39/v40已加标记,锚点以实际为准)
rep41("[64v38][64v39][64v40]", "[64v38][64v39][64v40][64v41]")
# 终态自检
if "detectTapGestures(onLongPress" in s: die41("长按划线残留")
if s.count("onDoubleTap") < 2: die41("双击划线未齐")
if "长按段落划整段" in s: die41("旧文案残留")
imports41 = [l for l in s.splitlines() if l.startswith("import ")]
if len(imports41) != len(set(imports41)): die41("import重复")
p.write_text(s)
print("[64v41] OK")
PYEOF41


# ---- 64v42 成人漏检收紧+漫画图限尺寸防OOM+搜索路径编码+P2顺带(审计2026-12-28第四批) ----
# 标注:成人词表/阈值=成人线;distinctBy=key防崩;prefs安全读=防崩;路径编码=搜索;漫画size=防OOM
# 注:图片内容本身无检查能力,不假装图审;响应体上限/编码嗅探在fetch内,归v39不在本块
python3 - << 'PYEOF42'
import pathlib, sys, re
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v42]" in s:
    print("[64v42] 已应用，跳过"); sys.exit(0)
def die42(m):
    print("[64v42] FAIL:", m); sys.exit(1)
def rep42(old, new):
    global s
    if s.count(old) != 1: die42("锚点数!=1: " + old[:60] + " count=" + str(s.count(old)))
    s = s.replace(old, new)

# 1) 成人词表补英文+拼音常见词(强词表尾追加)
rep42('"本子", "强奸", "強姦")',
      '"本子", "强奸", "強姦",\n'
      '    "porn", "hentai", "nsfw", "erotic", "adult", "xxx",\n'
      '    "seqing", "qingse", "yinyu", "huangse", "xingai", "zuoai", "luanlun",\n'
      '    "qiangjian", "luoliao", "yuepao", "rouyu", "yinhui") // [64v42] 成人线:英文/拼音词')
# 显性词表补英文,正文判定阈值收紧:显性>=1或强词>=3(原2/4)
rep42('"淫水", "做爱", "性爱")',
      '"淫水", "做爱", "性爱", "porn", "hentai", "nsfw", "erotic", "xingjiao") // [64v42] 成人线')
rep42("return AdultExplicitNorm64.count { n.contains(it) } >= 2 ||\n        AdultStrongNorm64.count { n.contains(it) } >= 4",
      "return AdultExplicitNorm64.count { n.contains(it) } >= 1 ||\n        AdultStrongNorm64.count { n.contains(it) } >= 3 // [64v42] 成人线:正文阈值收紧")
rep42("adultWeakCount64(d.intro) >= 6",
      "adultWeakCount64(d.intro) >= 4 // [64v42] 成人线:简介弱词阈值收紧")

# 2) 列表key重复去重:shownBooks单点distinctBy,网格/列表两处key同源
rep42("val shownBooks64 = if ((booksKind64 == \"comic\") == comic) books else emptyList()",
      "val shownBooks64 = if ((booksKind64 == \"comic\") == comic)\n"
      "        books.distinctBy { it.url } else emptyList() // [64v42] key防崩:同URL去重")

# 3) prefs安全读取helper(类型损坏回默认值,不首帧崩),全文件调用点切换
rep42("private fun loadShelf64(prefs: SharedPreferences): List<Shelf64> =",
      "// [64v42] 防崩:prefs类型损坏/旧版同key异型时回默认值\n"
      "private fun prefFloat42(p: SharedPreferences, k: String, d: Float): Float =\n"
      "    try { p.getFloat(k, d) } catch (e: Exception) { d }\n"
      "private fun prefInt42(p: SharedPreferences, k: String, d: Int): Int =\n"
      "    try { p.getInt(k, d) } catch (e: Exception) { d }\n"
      "private fun prefBool42(p: SharedPreferences, k: String, d: Boolean): Boolean =\n"
      "    try { p.getBoolean(k, d) } catch (e: Exception) { d }\n"
      "private fun prefLong42(p: SharedPreferences, k: String, d: Long): Long =\n"
      "    try { p.getLong(k, d) } catch (e: Exception) { d }\n"
      "private fun prefStr42(p: SharedPreferences, k: String, d: String): String? =\n"
      "    try { p.getString(k, d) } catch (e: Exception) { d }\n"
      "private fun loadShelf64(prefs: SharedPreferences): List<Shelf64> =")
for old42, new42 in [("prefs.getFloat(", "prefFloat42(prefs, "),
                     ("prefs.getInt(", "prefInt42(prefs, "),
                     ("prefs.getBoolean(", "prefBool42(prefs, "),
                     ("prefs.getLong(", "prefLong42(prefs, "),
                     ("prefs.getString(", "prefStr42(prefs, ")]:
    if s.count(old42) == 0: die42("prefs调用点缺失: " + old42)
    s = s.replace(old42, new42)

# 4) 搜索词路径段编码:空格%20而非+(表单编码塞路径段多数站不认);漫画query串保持原样
rep42("private fun loadShelf64(prefs: SharedPreferences): List<Shelf64> =",
      "// [64v42] 搜索:路径段编码,空格%20/斜杠%2F\n"
      "private fun pathEncode42(q: String): String =\n"
      "    URLEncoder.encode(q, \"UTF-8\").replace(\"+\", \"%20\")\n"
      "private fun loadShelf64(prefs: SharedPreferences): List<Shelf64> =")
rep42('BASE64 + "/so/" + URLEncoder.encode(query.trim(), "UTF-8")',
      'BASE64 + "/so/" + pathEncode42(query.trim())')

# 5) 漫画图片尺寸上限防OOM:宽1080高4096封顶解码,裁白边同请求;长条图放大略糊换不崩
rep42("import coil3.size.Size",
      "import coil3.size.Precision\nimport coil3.size.Size // [64v42] 防OOM")
rep42("private fun comicImageModel64(context: Context, url: String, crop: Boolean): Any =\n"
      "    if (!crop) url else ImageRequest.Builder(context).data(url)\n"
      "        .transformations(ComicCropWhite64()).build()",
      "private fun comicImageModel64(context: Context, url: String, crop: Boolean): Any =\n"
      "    ImageRequest.Builder(context).data(url).size(1080, 4096)\n"
      "        .precision(Precision.INEXACT) // [64v42] 防OOM:漫画图解码尺寸封顶\n"
      "        .apply { if (crop) transformations(ComicCropWhite64()) }.build()")

# 包名行版本标记:接在现有最高版本后(兼容v39-v41先行)
lines42 = s.split("\n")
if "[64v42]" not in lines42[0]:
    lines42[0] = re.sub(r"(\[64v\d+\])(?![^\n]*\[64v\d+\])", r"\1[64v42]", lines42[0], count=1)
    if "[64v42]" not in lines42[0]: die42("包名行标记失败")
    s = "\n".join(lines42)

# 终态自检
for must42 in ["porn", "hentai", "distinctBy { it.url }", "prefFloat42(prefs,",
               "pathEncode42(query.trim())", "Precision.INEXACT", "size(1080, 4096)"]:
    if must42 not in s: die42("终态缺失: " + must42)
if "prefs.getFloat(" in s or "prefs.getInt(" in s: die42("prefs裸读残留")
imports42 = [l for l in s.splitlines() if l.startswith("import ")]
if len(imports42) != len(set(imports42)): die42("import重复")
if s.count("{") != s.count("}"): die42("括号不平衡")
if s.count("(") != s.count(")"): die42("圆括号不平衡")
if re.search(r"(?m)^\s*#", s): die42("Kotlin产物出现#行")
p.write_text(s)
print("[64v42] OK")
PYEOF42

# ---- 64v43 网络补:响应体8MB上限+GBK编码嗅探(审计P1-9/10,归网络批) ----
python3 - << 'PYEOF43'
import pathlib, sys
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v43]" in s:
    print("[64v43] 已应用，跳过"); sys.exit(0)
def die43(m):
    print("[64v43] FAIL:", m); sys.exit(1)
def rep43(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die43("锚点数!=" + str(cnt) + ": " + old[:60] + " count=" + str(s.count(old)))
    s = s.replace(old, new)
# helper:8MB上限+charset嗅探(响应头优先,meta gbk回落)
rep43("private suspend fun fetch64(url: String): String = withContext(Dispatchers.IO) {",
"""// [64v43] ReadingNet43 响应体上限防OOM+GBK嗅探防乱码(乱码会让成人词表失效)
private fun decodeBody43(resp: okhttp3.Response): String {
    val b = resp.body ?: error("空响应")
    if (b.contentLength() > 8_000_000L) error("源站页面过大，已拦截")
    val bytes = b.bytes()
    if (bytes.size > 8_000_000) error("源站页面过大，已拦截")
    val cs = b.contentType()?.charset()?.name()?.lowercase() ?: ""
    if (cs.contains("gbk") || cs.contains("gb2312") || cs.contains("gb18030"))
        return String(bytes, charset("GB18030"))
    val utf = String(bytes, Charsets.UTF_8)
    val head = utf.take(2048).lowercase()
    if ((head.contains("charset=gbk") || head.contains("charset=gb2312") ||
            head.contains("charset=gb18030")) && utf.count { it == '�' } > 8)
        return String(bytes, charset("GB18030"))
    return utf
}
private suspend fun fetch64(url: String): String = withContext(Dispatchers.IO) {""")
rep43('val body = resp.body?.string() ?: error("空响应")', 'val body = decodeBody43(resp) // [64v43]')
rep43('resp.body?.string() ?: error("空响应")', 'decodeBody43(resp) // [64v43]')
rep43("[64v40][64v41][64v42]", "[64v40][64v41][64v42][64v43]")
if s.count("resp.body?.string()") != 1: die43("裸string残留(听书休眠1处除外)")
imports43 = [l for l in s.splitlines() if l.startswith("import ")]
if len(imports43) != len(set(imports43)): die43("import重复")
p.write_text(s)
print("[64v43] OK")
PYEOF43

# ---- 64v44 修图一二三:恢复点正文呼工具栏/正文底部留白/漫画加载明示/页眉版本 ----
python3 - << 'PYEOF44'
import pathlib, sys
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v44]" in s:
    print("[64v44] 已应用，跳过"); sys.exit(0)
def die44(m):
    print("[64v44] FAIL:", m); sys.exit(1)
def rep44(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die44("锚点数!=" + str(cnt) + ": " + old[:60] + " count=" + str(s.count(old)))
    s = s.replace(old, new)
# 1 点正文恢复呼工具栏(双击划线/长按选字保留)
rep44("detectTapGestures(onTap = { },",
      "detectTapGestures(onTap = { barsOn = !barsOn }, // [64v44] 点正文呼工具栏")
# 2 正文底部留白加高,工具栏(进度+按钮约110dp)不盖字
rep44("""                        contentPadding = PaddingValues(
                            top = ReadingTouchMin64 + ReadingCompactSpacing64,
                            bottom = ReadingTouchMin64 + ReadingCompactSpacing64),""",
"""                        contentPadding = PaddingValues(
                            top = ReadingTouchMin64 + ReadingCompactSpacing64,
                            bottom = ReadingTouchMin64 * 3), // [64v44] 底部留白防工具栏盖字""", cnt=2)
# 3 漫画图片加载中明示(原只有灰块)
rep44("""                                    if (imgState64 == 2) TextButton(""",
"""                                    if (imgState64 == 0) Text("图片加载中…", color = readerFg) // [64v44]
                                    if (imgState64 == 2) TextButton(""")
# 4 列表加载中明示超时口径
rep44('if (loading) "加载中…" else "暂无内容",',
      'if (loading) "加载中…（超过20秒会自动报错，可重试）" else "暂无内容", // [64v44]')
# 5 页眉版本跟上
rep44('(if (comic) "cn.bzmanga.com" else "bqquge.org") + " · v36",',
      '(if (comic) "cn.bzmanga.com" else "bqquge.org") + " · v44", // [64v44]')
rep44("[64v41][64v42][64v43]", "[64v41][64v42][64v43][64v44]")
imports44 = [l for l in s.splitlines() if l.startswith("import ")]
if len(imports44) != len(set(imports44)): die44("import重复")
p.write_text(s)
print("[64v44] OK")
PYEOF44


# ---- 64v45 UI发现页大厂化:继续阅读卡+榜单行(效果图mockup2,颜色全token) ----
python3 - << 'PYEOF45'
import pathlib, sys
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v45]" in s:
    print("[64v45] 已应用，跳过"); sys.exit(0)
def die45(m):
    print("[64v45] FAIL:", m); sys.exit(1)
def rep45(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die45("锚点数!=" + str(cnt) + ": " + old[:60] + " count=" + str(s.count(old)))
    s = s.replace(old, new)
# 榜单封面token:56宽圆角6
rep45("private val ReadingThumbWidth64 = ReadingBaseSpacing64 * 14",
      "private val ReadingThumbWidth64 = ReadingBaseSpacing64 * 14\nprivate val ReadingRankCoverCorner64 = ReadingBaseSpacing64 + ReadingCompactSpacing64 / 4 // [64v45] 榜单封面圆角6")
# 网格状态改列表状态(自动加载effect同API)
rep45("val homeGridState = rememberLazyGridState()",
      "val homeGridState = rememberLazyListState() // [64v45] 发现页榜单行列表")
# 网格段整体替换为继续阅读卡+榜单行
start45 = s.find("                        LazyVerticalGrid(columns = GridCells.Fixed(3), state = homeGridState,")
if start45 < 0: die45("网格段起点未找到")
endmark45 = "\n                        }\n                    }\n                }"
end45 = s.find(endmark45, start45)
if end45 < 0: die45("网格段终点未找到")
new45 = '''                        LazyColumn(state = homeGridState, modifier = Modifier.fillMaxSize() // [64v45] 榜单行
                            .padding(horizontal = ReadingPageSpacing64)) {
                            if (history64.isNotEmpty()) item(key = "continue45") {
                                val last45 = history64.first()
                                val total45 = shelf64.firstOrNull { it.url == last45.url }?.total ?: 0
                                Surface(shape = RoundedCornerShape(ReadingPageSpacing64),
                                    color = MaterialTheme.colorScheme.primaryContainer,
                                    modifier = Modifier.fillMaxWidth()
                                        .padding(vertical = ReadingCompactSpacing64)
                                        .clickable {
                                            openBook(Book64(last45.title, last45.author,
                                                last45.cover, last45.url, kind = last45.kind))
                                            pendingChapter64 = last45.chapterIdx
                                            pendingUrl64 = last45.url
                                        }) {
                                    Row(verticalAlignment = Alignment.CenterVertically,
                                        modifier = Modifier.padding(ReadingPageSpacing64)) {
                                        AsyncImage(model = last45.cover,
                                            contentDescription = last45.title,
                                            modifier = Modifier.width(ReadingThumbWidth64)
                                                .aspectRatio(ReadingCoverAspectRatio64)
                                                .clip(RoundedCornerShape(ReadingRankCoverCorner64))
                                                .background(MaterialTheme.colorScheme.surfaceContainerHigh),
                                            contentScale = ContentScale.Crop)
                                        Column(modifier = Modifier.weight(1f)
                                            .padding(start = ReadingContentSpacing64)) {
                                            Text("继续阅读", style = MaterialTheme.typography.labelMedium,
                                                color = MaterialTheme.colorScheme.onPrimaryContainer)
                                            Text(last45.title, maxLines = 1,
                                                overflow = TextOverflow.Ellipsis,
                                                style = MaterialTheme.typography.titleMedium,
                                                fontWeight = FontWeight.Bold,
                                                color = MaterialTheme.colorScheme.onPrimaryContainer)
                                            Text(if (adultChapter64(last45.chapterTitle))
                                                "该章已被拦截" else last45.chapterTitle,
                                                maxLines = 1, overflow = TextOverflow.Ellipsis,
                                                style = MaterialTheme.typography.bodySmall,
                                                color = MaterialTheme.colorScheme.onPrimaryContainer)
                                            if (total45 > 0) {
                                                Spacer(modifier = Modifier.height(ReadingCompactSpacing64))
                                                LinearProgressIndicator(
                                                    progress = { ((last45.chapterIdx + 1).toFloat() /
                                                        total45).coerceIn(0f, 1f) },
                                                    modifier = Modifier.fillMaxWidth(),
                                                    color = MaterialTheme.colorScheme.primary,
                                                    trackColor = MaterialTheme.colorScheme.surfaceContainerHigh)
                                                Text("已读 " + (last45.chapterIdx + 1) + "/" + total45 + " 章",
                                                    style = MaterialTheme.typography.bodySmall,
                                                    color = MaterialTheme.colorScheme.onPrimaryContainer)
                                            }
                                        }
                                        Text("›", style = MaterialTheme.typography.titleLarge,
                                            color = MaterialTheme.colorScheme.onPrimaryContainer)
                                    }
                                }
                            }
                            itemsIndexed(shownBooks64, key = { _, it -> it.url }) { rank45, book ->
                                Row(modifier = Modifier.fillMaxWidth()
                                    .clickable { openBook(book) }
                                    .padding(vertical = ReadingContentSpacing64)) {
                                    Text((rank45 + 1).toString(),
                                        style = MaterialTheme.typography.titleLarge,
                                        fontWeight = FontWeight.Bold,
                                        color = if (rank45 < 3) MaterialTheme.colorScheme.error
                                            else MaterialTheme.colorScheme.onSurfaceVariant,
                                        modifier = Modifier.width(ReadingErrorSpacing64))
                                    AsyncImage(model = book.cover, contentDescription = book.title,
                                        modifier = Modifier.width(ReadingThumbWidth64)
                                            .aspectRatio(ReadingCoverAspectRatio64)
                                            .clip(RoundedCornerShape(ReadingRankCoverCorner64))
                                            .background(MaterialTheme.colorScheme.surfaceContainerHigh),
                                        contentScale = ContentScale.Crop)
                                    Column(modifier = Modifier.weight(1f)
                                        .padding(start = ReadingContentSpacing64)) {
                                        Text(book.title, maxLines = 2,
                                            overflow = TextOverflow.Ellipsis,
                                            style = MaterialTheme.typography.titleMedium,
                                            fontWeight = FontWeight.Bold)
                                        Text(metaLine64(book.author, book.status,
                                            if (book.updated.isNotBlank())
                                                fmtUpdated64(book.updated) else ""),
                                            maxLines = 1, overflow = TextOverflow.Ellipsis,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                            style = MaterialTheme.typography.bodySmall)
                                        if (book.latestChapter.isNotBlank())
                                            Text("最新 " + safeLatest64(book.latestChapter),
                                                maxLines = 1, overflow = TextOverflow.Ellipsis,
                                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                                style = MaterialTheme.typography.bodySmall)
                                        Row(horizontalArrangement =
                                            Arrangement.spacedBy(ReadingCompactSpacing64),
                                            modifier = Modifier.padding(top = ReadingCompactSpacing64)) {
                                            listOf(book.category, book.status)
                                                .filter { it.isNotBlank() }.distinct()
                                                .forEach { tag45 ->
                                                    Surface(shape = RoundedCornerShape(ReadingCompactSpacing64),
                                                        color = MaterialTheme.colorScheme.surfaceContainerHigh) {
                                                        Text(tag45,
                                                            style = MaterialTheme.typography.labelSmall,
                                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                                            modifier = Modifier.padding(
                                                                horizontal = ReadingCompactSpacing64,
                                                                vertical = ReadingBaseSpacing64))
                                                    }
                                                }
                                        }
                                    }
                                }
                                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                            }
                            item(key = "home-tail45") {
                                if (shownBooks64.isEmpty()) Text(
                                    if (loading) "加载中…（超过20秒会自动报错，可重试）" else "暂无内容",
                                    modifier = Modifier.padding(ReadingContentSpacing64),
                                    color = MaterialTheme.colorScheme.onSurfaceVariant)
                                else if (loadingMore) Text("加载中…",
                                    modifier = Modifier.padding(ReadingContentSpacing64),
                                    color = MaterialTheme.colorScheme.onSurfaceVariant)
                                else if (moreError != null) Button(onClick = {
                                    if (comic) loadMoreComic() else loadMore() },
                                    modifier = Modifier.fillMaxWidth()) { Text(moreError ?: "重试") }
                                else if (!(if (comic) comicHasMore64 else hasMore)) Text("没有更多了",
                                    modifier = Modifier.padding(ReadingContentSpacing64),
                                    color = MaterialTheme.colorScheme.onSurfaceVariant)
                            }'''
s = s[:start45] + new45 + s[end45:]
rep45("[64v42][64v43][64v44]", "[64v42][64v43][64v44][64v45]")
if "GridCells.Fixed(3), state = homeGridState" in s: die45("发现网格残留")
if "continue45" not in s or "rank45" not in s: die45("继续卡/榜单缺失")
imports45 = [l for l in s.splitlines() if l.startswith("import ")]
if len(imports45) != len(set(imports45)): die45("import重复")
p.write_text(s)
print("[64v45] OK")
PYEOF45


# ---- 64v46 UI详情页大厂化:沉浸头图/双按钮/目录标记(评分无源不显) ----
python3 - << 'PYEOF46'
import pathlib, sys, re
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v46]" in s:
    print("[64v46] 已应用，跳过"); sys.exit(0)
def die46(m):
    print("[64v46] FAIL:", m); sys.exit(1)
def rep46(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die46("锚点数!=" + str(cnt) + ": " + old[:70] + " count=" + str(s.count(old)))
    s = s.replace(old, new)
# Brush import(渐变头图)
if "import androidx.compose.ui.graphics.Brush" not in s:
    rep46("import androidx.compose.ui.graphics.Color",
          "import androidx.compose.ui.graphics.Brush // [64v46]\nimport androidx.compose.ui.graphics.Color")
# 头图:全幅primaryContainer渐变+大封面阴影+书名20粗
rep46("""                    else LazyColumn(state = detailState, modifier = Modifier.fillMaxSize()
                        .padding(horizontal = ReadingPageSpacing64)) {
                        item {
                            Row {
                                AsyncImage(model = d.cover, contentDescription = d.title,
                                    modifier = Modifier.fillMaxWidth(ReadingDetailCoverWidthFraction64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64))
                                        .background(MaterialTheme.colorScheme.surfaceContainerHigh),
                                    contentScale = ContentScale.Crop)""",
"""                    else LazyColumn(state = detailState, modifier = Modifier.fillMaxSize()) { // [64v46] 头图全幅
                        item {
                            Box(modifier = Modifier.fillMaxWidth()
                                .background(Brush.verticalGradient(listOf(
                                    MaterialTheme.colorScheme.primaryContainer,
                                    MaterialTheme.colorScheme.surface)))
                                .padding(horizontal = ReadingPageSpacing64,
                                    vertical = ReadingErrorSpacing64)) {
                            Row {
                                Surface(shape = RoundedCornerShape(ReadingCompactSpacing64),
                                    shadowElevation = ReadingCompactSpacing64,
                                    modifier = Modifier.fillMaxWidth(ReadingDetailCoverWidthFraction64)) {
                                AsyncImage(model = d.cover, contentDescription = d.title,
                                    modifier = Modifier.fillMaxWidth()
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCompactSpacing64))
                                        .background(MaterialTheme.colorScheme.surfaceContainerHigh),
                                    contentScale = ContentScale.Crop)
                                } // [64v46] 大封面阴影""")
# 书名20粗:headlineSmall约24,改titleLarge+Bold保持层级,元信息onPrimaryContainer
rep46("""                                    Text(d.title, style = MaterialTheme.typography.headlineSmall,
                                        fontWeight = FontWeight.Bold)""",
"""                                    Text(d.title, style = MaterialTheme.typography.titleLarge, // [64v46]
                                        fontWeight = FontWeight.Bold,
                                        color = MaterialTheme.colorScheme.onPrimaryContainer)""")
# 头图Box闭合:在Spacer(ReadingPageSpacing64)+简介前补闭合并给简介加横向padding
rep46("""                            Spacer(modifier = Modifier.height(ReadingPageSpacing64))
                            Text(d.intro, maxLines = if (introOpen) Int.MAX_VALUE else 3,""",
"""                            } // [64v46] 头图区结束
                            Spacer(modifier = Modifier.height(ReadingPageSpacing64))
                            Text(d.intro, maxLines = if (introOpen) Int.MAX_VALUE else 3, // [64v46] 简介三行折叠
                                modifier = Modifier.padding(horizontal = ReadingPageSpacing64),""")
# 双按钮:加入书架次级+继续阅读主按钮同排,最新章入口目录行已有
rep46("""                            Row(horizontalArrangement = Arrangement.spacedBy(ReadingContentSpacing64)) {
                                Button(onClick = {
                                    if (d.chapters.isNotEmpty()) openChapter(
                                        if (savedChapterIdx64 in d.chapters.indices) savedChapterIdx64 else 0, false)
                                }, enabled = d.chapters.isNotEmpty(),
                                    modifier = Modifier.weight(1f)) {""",
"""                            Row(horizontalArrangement = Arrangement.spacedBy(ReadingContentSpacing64), // [64v46] 双按钮
                                modifier = Modifier.padding(horizontal = ReadingPageSpacing64)) {
                                OutlinedButton(onClick = { toggleShelf64() },
                                    modifier = Modifier.weight(1f).height(ReadingTouchMin64)) {
                                    Text(if (shelf64.any { it.url == currentBookUrl })
                                        "已在书架" else "加入书架")
                                }
                                Button(onClick = {
                                    if (d.chapters.isNotEmpty()) openChapter(
                                        if (savedChapterIdx64 in d.chapters.indices) savedChapterIdx64 else 0, false)
                                }, enabled = d.chapters.isNotEmpty(),
                                    modifier = Modifier.weight(1.6f).height(ReadingTouchMin64)) {""")
# 删旧最新章按钮+旧整宽书架按钮
rep46("""                                OutlinedButton(
                                    onClick = { if (d.chapters.isNotEmpty()) openChapter(d.chapters.lastIndex, false) },
                                    enabled = d.chapters.isNotEmpty()) { Text("最新章") }
                            }
                            Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                            OutlinedButton(onClick = { toggleShelf64() },
                                modifier = Modifier.fillMaxWidth().height(ReadingTouchMin64)) {
                                Text(if (shelf64.any { it.url == currentBookUrl })
                                    "已在书架 · 点击移出" else "加入书架")
                            }""",
"""                            } // [64v46] 双按钮结束""")
# 目录标题行横向padding
rep46("""                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text("目录 · " + d.chapters.size + "章",""",
"""                            Row(verticalAlignment = Alignment.CenterVertically, // [64v46]
                                modifier = Modifier.padding(horizontal = ReadingPageSpacing64)) {
                                Text("目录 · " + d.chapters.size + "章",""")
# 目录行:已读/读到这里标记+横向padding
rep46("""                        items(shown, key = { it.value.second + ":" + it.index }) { iv ->
                            Column {
                                Text(safeLatest64(iv.value.first), maxLines = 1, overflow = TextOverflow.Ellipsis,
                                    modifier = Modifier.fillMaxWidth().height(ReadingTouchMin64)
                                        .clickable { openChapter(iv.index, false) }
                                        .padding(vertical = ReadingContentSpacing64))
                                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                            }
                        }""",
"""                        items(shown, key = { it.value.second + ":" + it.index }) { iv ->
                            Column(modifier = Modifier.padding(horizontal = ReadingPageSpacing64)) { // [64v46]
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.fillMaxWidth().height(ReadingTouchMin64)
                                        .clickable { openChapter(iv.index, false) }) {
                                    Text(safeLatest64(iv.value.first), maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                        fontWeight = if (iv.index == savedChapterIdx64)
                                            FontWeight.Bold else FontWeight.Normal,
                                        color = if (iv.index < savedChapterIdx64)
                                            MaterialTheme.colorScheme.onSurfaceVariant
                                        else MaterialTheme.colorScheme.onSurface,
                                        modifier = Modifier.weight(1f))
                                    if (iv.index == savedChapterIdx64) Text("读到这里", // [64v46]
                                        color = MaterialTheme.colorScheme.primary,
                                        style = MaterialTheme.typography.labelMedium)
                                    else if (iv.index < savedChapterIdx64) Text("已读", // [64v46]
                                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        style = MaterialTheme.typography.labelMedium)
                                }
                                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                            }
                        }""")
# 版本标记接最高版
s2 = re.sub(r"(\[64v4[0-9]\])(?!\s*\[64v)", r"\1[64v46]", s, count=1)
if s2 == s: die46("版本标记锚点未命中")
s = s2
if "已在书架 · 点击移出" in s: die46("旧书架按钮残留")
imports46 = [l for l in s.splitlines() if l.startswith("import ")]
if len(imports46) != len(set(imports46)): die46("import重复")
for a, b in [("(", ")"), ("{", "}"), ("[", "]")]:
    if s.count(a) != s.count(b): die46("括号不平衡 " + a)
p.write_text(s)
print("[64v46] OK")
PYEOF46


# ---- 64v47 UI阅读底栏大厂化:进度行+图标五键,漫画同步 ----
python3 - << 'PYEOF47'
import pathlib, sys, re
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v47]" in s:
    print("[64v47] 已应用，跳过"); sys.exit(0)
def die47(m):
    print("[64v47] FAIL:", m); sys.exit(1)
def rep47(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die47("锚点数!=" + str(cnt) + ": " + old[:60] + " count=" + str(s.count(old)))
    s = s.replace(old, new)
# 图标import(划线Edit/书签Bookmark)
rep47("import androidx.compose.material.icons.filled.Book\n",
      "import androidx.compose.material.icons.filled.Book\nimport androidx.compose.material.icons.filled.Bookmark // [64v47]\nimport androidx.compose.material.icons.filled.Edit // [64v47]\n")
# 小说底栏整段替换:Surface(readerBg)进度区到tocOn抽屉前
end47 = s.find("                    if (tocOn) Box(")
start47 = s.rfind("                        Surface(color = readerBg, contentColor = readerFg, modifier = Modifier.fillMaxWidth()) {", 0, end47)
if start47 < 0 or end47 < 0: die47("小说底栏区间未找到")
# 区间尾部含AnimatedVisibility闭合两行,保留最后两行闭合
seg47 = s[start47:end47]
tail47 = "                    }\n                    }\n"
if not seg47.endswith(tail47): die47("小说底栏尾部形态不符:" + repr(seg47[-80:]))
s = s[:start47] + '\n                        Surface(color = readerBg, contentColor = readerFg, modifier = Modifier.fillMaxWidth()) {\n                            Column {\n                                HorizontalDivider(color = readerLine64)\n                                // [64v47] ReadingBar47 进度行:上一章|轨道|下一章\n                                Row(verticalAlignment = Alignment.CenterVertically,\n                                    modifier = Modifier.padding(\n                                        horizontal = ReadingCompactSpacing64)) {\n                                    TextButton(onClick = { openChapter(chapterIdx - 1, false) },\n                                        enabled = chapterIdx > 0,\n                                        contentPadding = PaddingValues(\n                                            horizontal = ReadingCompactSpacing64)) {\n                                        Text("上一章", maxLines = 1, softWrap = false,\n                                            color = if (chapterIdx > 0) readerFg else readerDisabled64)\n                                    }\n                                    Slider(\n                                        value = if (dragProgress64 >= 0f) dragProgress64\n                                            else progressFraction64,\n                                        onValueChange = { dragProgress64 = it },\n                                        onValueChangeFinished = {\n                                            val f64 = dragProgress64\n                                            dragProgress64 = -1f\n                                            if (f64 >= 0f && novelPaged64 &&\n                                                novelPages64.isNotEmpty()) {\n                                                novelPage64 = (f64 *\n                                                    novelPages64.lastIndex + 0.5f).toInt()\n                                                    .coerceIn(0, novelPages64.lastIndex)\n                                            } else if (f64 >= 0f && paras.isNotEmpty()) {\n                                                val target64 = visibleStart64 + visibleSep64 +\n                                                    (f64 * (visibleCount64 - 1) + 0.5f).toInt()\n                                                scope.launch {\n                                                    readerState.scrollToItem(\n                                                        (target64 + 1).coerceIn(\n                                                            0, paras.size))\n                                                }\n                                            }\n                                        },\n                                        valueRange = 0f..1f,\n                                        modifier = Modifier.weight(1f)\n                                            .height(ReadingTouchMin64),\n                                        colors = SliderDefaults.colors(thumbColor = readerFg,\n                                            activeTrackColor = readerFg,\n                                            inactiveTrackColor = readerLine64,\n                                            activeTickColor = readerBg,\n                                            inactiveTickColor = readerMuted64))\n                                    TextButton(onClick = { openChapter(chapterIdx + 1, false) },\n                                        enabled = detail != null && chapterIdx < (detail?.chapters?.size ?: 0) - 1,\n                                        contentPadding = PaddingValues(\n                                            horizontal = ReadingCompactSpacing64)) {\n                                        Text("下一章", maxLines = 1, softWrap = false,\n                                            color = if (detail != null &&\n                                                chapterIdx < (detail?.chapters?.size ?: 0) - 1) readerFg\n                                                else readerDisabled64)\n                                    }\n                                }\n                                Text(safeLatest64(chapterTitle) + " · " + progress + "% · " +\n                                    (visibleChapterIdx64 + 1).toString() + "/" +\n                                    (detail?.chapters?.size ?: 0) + "章",\n                                    maxLines = 1, overflow = TextOverflow.Ellipsis,\n                                    color = readerMuted64,\n                                    style = MaterialTheme.typography.bodySmall,\n                                    modifier = Modifier.align(Alignment.CenterHorizontally)\n                                        .padding(horizontal = ReadingPageSpacing64))\n                                // [64v47] 图标五键:目录/设置/划线/书签/搜索\n                                Row(modifier = Modifier.fillMaxWidth()\n                                    .padding(horizontal = ReadingCompactSpacing64,\n                                        vertical = ReadingCompactSpacing64)) {\n                                    listOf(\n                                        Triple(Icons.AutoMirrored.Filled.List, "目录") { tocOn = true },\n                                        Triple(Icons.Filled.Settings, "设置") { setOn = !setOn },\n                                        Triple(Icons.Filled.Edit, "划线") { highlightOn64 = true },\n                                        Triple(Icons.Filled.Bookmark, "书签") { bookmarkOn64 = true },\n                                        Triple(Icons.Filled.Search, "搜索") { novelSearchOn64 = true }\n                                    ).forEach { (icon47, label47, act47) ->\n                                        Column(horizontalAlignment = Alignment.CenterHorizontally,\n                                            modifier = Modifier.weight(1f)\n                                                .height(ReadingTouchMin64 + ReadingCompactSpacing64)\n                                                .clip(RoundedCornerShape(ReadingContentSpacing64))\n                                                .clickable { act47() }\n                                                .padding(vertical = ReadingCompactSpacing64)) {\n                                            Icon(icon47, contentDescription = label47,\n                                                tint = readerFg)\n                                            Text(label47, color = readerMuted64,\n                                                style = MaterialTheme.typography.labelSmall)\n                                        }\n                                    }\n                                }\n                            }\n                        }\n'.strip("\n") + "\n" + tail47 + s[end47:]
# 漫画底栏整段替换
end47 = s.find("                    if (comicTocOn64) Box(")
start47 = s.rfind("                            Surface(color = readerBg, contentColor = readerFg,", 0, end47)
if start47 < 0 or end47 < 0: die47("漫画底栏区间未找到")
seg47 = s[start47:end47]
tail47 = "                        }\n                    }\n"
if not seg47.endswith(tail47): die47("漫画底栏尾部形态不符:" + repr(seg47[-80:]))
s = s[:start47] + '\n                            Surface(color = readerBg, contentColor = readerFg,\n                                modifier = Modifier.fillMaxWidth()) {\n                                Column {\n                                    HorizontalDivider(color = readerLine64)\n                                    // [64v47] ReadingBar47 漫画进度行同口径\n                                    Row(verticalAlignment = Alignment.CenterVertically,\n                                        modifier = Modifier.padding(\n                                            horizontal = ReadingCompactSpacing64)) {\n                                        TextButton(\n                                            onClick = { openComicChapter(chapterIdx - 1, false) },\n                                            enabled = chapterIdx > 0,\n                                            contentPadding = PaddingValues(\n                                                horizontal = ReadingCompactSpacing64)) {\n                                            Text("上一章", maxLines = 1, softWrap = false,\n                                                color = if (chapterIdx > 0) readerFg\n                                                    else readerDisabled64)\n                                        }\n                                        Text((visibleChapterIdx64 + 1).toString() + "/" +\n                                            (detail?.chapters?.size ?: 0) + "章" +\n                                            if (comicMode64 != 0 && comicPages64.isNotEmpty())\n                                                " · " + (comicPage64.coerceIn(\n                                                    0, comicPages64.lastIndex) + 1) +\n                                                    "/" + comicPages64.size + "页"\n                                            else "",\n                                            modifier = Modifier.weight(1f), maxLines = 1,\n                                            softWrap = false, color = readerMuted64,\n                                            style = MaterialTheme.typography.bodySmall)\n                                        TextButton(\n                                            onClick = { openComicChapter(chapterIdx + 1, false) },\n                                            enabled = detail != null &&\n                                                chapterIdx < (detail?.chapters?.size ?: 0) - 1,\n                                            contentPadding = PaddingValues(\n                                                horizontal = ReadingCompactSpacing64)) {\n                                            Text("下一章", maxLines = 1, softWrap = false,\n                                                color = if (detail != null && chapterIdx <\n                                                    (detail?.chapters?.size ?: 0) - 1) readerFg\n                                                    else readerDisabled64)\n                                        }\n                                    }\n                                    Text(safeLatest64(chapterTitle), maxLines = 1,\n                                        overflow = TextOverflow.Ellipsis,\n                                        color = readerMuted64,\n                                        style = MaterialTheme.typography.bodySmall,\n                                        modifier = Modifier.align(Alignment.CenterHorizontally)\n                                            .padding(horizontal = ReadingPageSpacing64))\n                                    Row(modifier = Modifier.fillMaxWidth()\n                                        .padding(horizontal = ReadingCompactSpacing64,\n                                            vertical = ReadingCompactSpacing64)) {\n                                        listOf(\n                                            Triple(Icons.AutoMirrored.Filled.List, "目录") { comicTocOn64 = true },\n                                            Triple(Icons.Filled.Settings, "设置") { comicSetOn64 = !comicSetOn64 }\n                                        ).forEach { (icon47, label47, act47) ->\n                                            Column(horizontalAlignment = Alignment.CenterHorizontally,\n                                                modifier = Modifier.weight(1f)\n                                                    .height(ReadingTouchMin64 + ReadingCompactSpacing64)\n                                                    .clip(RoundedCornerShape(ReadingContentSpacing64))\n                                                    .clickable { act47() }\n                                                    .padding(vertical = ReadingCompactSpacing64)) {\n                                                Icon(icon47, contentDescription = label47,\n                                                    tint = readerFg)\n                                                Text(label47, color = readerMuted64,\n                                                    style = MaterialTheme.typography.labelSmall)\n                                            }\n                                        }\n                                    }\n                                }\n                            }\n'.strip("\n") + "\n" + tail47 + s[end47:]
s2 = re.sub(r"(package com\.github\.avbox\.osc\.ui\.reading // (?:\[64v\d+\])+)\n",
            lambda m: m.group(1) + "[64v47]\n", s, count=1)
if s2 == s: die47("包行标记未找到")
s = s2
if s.count("ReadingBar47") != 2: die47("底栏标记数异常")
imports47 = [l for l in s.splitlines() if l.startswith("import ")]
if len(imports47) != len(set(imports47)): die47("import重复")
if "Color(0x" in s.split("ReadingBar47")[1][:4000]: die47("底栏硬编码颜色")
p.write_text(s)
print("[64v47] OK")
PYEOF47


# ---- 64v48 UI二三级页大厂化:书架/历史/目录抽屉/设置分组/书签划线搜索卡/漫画设置(只样式) ----
python3 - << 'PYEOF48'
import pathlib, sys, re
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text()
if "[64v48]" in s:
    print("[64v48] 已应用，跳过"); sys.exit(0)
def die48(m):
    print("[64v48] FAIL:", m); sys.exit(1)
def rep48(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die48("锚点数!=" + str(cnt) + ": " + old[:60] + " count=" + str(s.count(old)))
    s = s.replace(old, new)
# token:行高56/卡圆角16/小封面圆角8
rep48("private val ReadingTouchMin64 = ReadingBaseSpacing64 * 12",
"""private val ReadingTouchMin64 = ReadingBaseSpacing64 * 12
private val ReadingRowMin64 = ReadingTouchMin64 + ReadingCompactSpacing64 // [64v48] 二级行高56
private val ReadingCardCorner64 = ReadingPageSpacing64 // [64v48] 卡片圆角16
private val ReadingCoverCornerSmall64 = ReadingCompactSpacing64 // [64v48] 列表封面圆角8""")
# 书架/历史页标题放大
rep48('Text("书架", style = MaterialTheme.typography.titleMedium,',
      'Text("书架", style = MaterialTheme.typography.titleLarge, // [64v48]')
rep48('Text("历史", style = MaterialTheme.typography.titleMedium,',
      'Text("历史", style = MaterialTheme.typography.titleLarge, // [64v48]')
# 书架/历史封面圆角8(两处同形)
rep48("""                                AsyncImage(model = entry.cover, contentDescription = entry.title,
                                    modifier = Modifier.width(ReadingThumbWidth64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCorner64))""",
"""                                AsyncImage(model = entry.cover, contentDescription = entry.title,
                                    modifier = Modifier.width(ReadingThumbWidth64)
                                        .aspectRatio(ReadingCoverAspectRatio64)
                                        .clip(RoundedCornerShape(ReadingCoverCornerSmall64)) // [64v48]""", cnt=2)
# 书架书名15粗(bodyLarge+Bold)+行高
rep48("""                                        Text(entry.title, maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                            style = MaterialTheme.typography.titleSmall,
                                            modifier = Modifier.weight(1f))""",
"""                                        Text(entry.title, maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                            fontWeight = FontWeight.Bold, // [64v48] 书名粗
                                            style = MaterialTheme.typography.bodyLarge,
                                            modifier = Modifier.weight(1f))""")
# 书架进度条(真实readIdx/total,total为0不显)
rep48("""                                    if (entry.latestChapter.isNotBlank())
                                        Text("最新 " + safeLatest64(entry.latestChapter), maxLines = 1,""",
"""                                    if (entry.total > 0 && readIdx >= 0) // [64v48] 阅读进度条
                                        LinearProgressIndicator(
                                            progress = { ((readIdx + 1).toFloat() /
                                                entry.total).coerceIn(0f, 1f) },
                                            color = MaterialTheme.colorScheme.primary,
                                            trackColor = MaterialTheme.colorScheme.surfaceContainerHigh,
                                            modifier = Modifier.fillMaxWidth()
                                                .padding(top = ReadingCompactSpacing64))
                                    if (entry.latestChapter.isNotBlank())
                                        Text("最新 " + safeLatest64(entry.latestChapter), maxLines = 1,""")
# 历史书名粗
rep48("""                                    Text(entry.title, maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                        style = MaterialTheme.typography.titleSmall)""",
"""                                    Text(entry.title, maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                        fontWeight = FontWeight.Bold, // [64v48]
                                        style = MaterialTheme.typography.bodyLarge)""")
# 目录抽屉行高56+当前章左色条(小说/漫画两处,clickable不同)
rep48("""                                            modifier = Modifier.fillMaxWidth()
                                                .height(ReadingTouchMin64)
                                                .background(if (i == chapterIdx) readerSelBg64
                                                    else Color.Transparent)
                                                .clickable { openComicChapter(i, false) }""",
"""                                            modifier = Modifier.fillMaxWidth()
                                                .height(ReadingRowMin64) // [64v48] 目录行56
                                                .background(if (i == chapterIdx) readerSelBg64
                                                    else Color.Transparent)
                                                .clickable { openComicChapter(i, false) }""")
rep48("""                                            modifier = Modifier.fillMaxWidth()
                                                .height(ReadingTouchMin64)
                                                .background(if (i == chapterIdx) readerSelBg64
                                                    else Color.Transparent)
                                                .clickable { openChapter(i, false) }""",
"""                                            modifier = Modifier.fillMaxWidth()
                                                .height(ReadingRowMin64) // [64v48] 目录行56
                                                .background(if (i == chapterIdx) readerSelBg64
                                                    else Color.Transparent)
                                                .clickable { openChapter(i, false) }""")
# 设置面板分组标题:排版/显示/阅读(锚点为各组首行标签)
rep48('Text("字号 " + fontSp.toInt(), color = readerFg,',
"""Text("排版", color = readerMuted64, // [64v48] 设置分组
                                    style = MaterialTheme.typography.labelMedium,
                                    modifier = Modifier.padding(top = ReadingContentSpacing64))
                                Text("字号 " + fontSp.toInt(), color = readerFg,""")
rep48("""                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.fillMaxWidth()) {
                                    Text("背景", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    ReadingBgs64.forEachIndexed { i, b ->""",
"""                                Text("显示", color = readerMuted64, // [64v48] 设置分组
                                    style = MaterialTheme.typography.labelMedium,
                                    modifier = Modifier.padding(top = ReadingContentSpacing64))
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.fillMaxWidth()) {
                                    Text("背景", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    ReadingBgs64.forEachIndexed { i, b ->""", cnt=1)
rep48("""                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("音量键滚屏", color = readerFg,""",
"""                                Text("阅读", color = readerMuted64, // [64v48] 设置分组
                                    style = MaterialTheme.typography.labelMedium,
                                    modifier = Modifier.padding(top = ReadingContentSpacing64))
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("音量键滚屏", color = readerFg,""")
# 漫画设置分组标题
rep48("""                                    Column(modifier = Modifier.padding(ReadingPageSpacing64)) {
                                        Row(verticalAlignment = Alignment.CenterVertically) {
                                            Text("阅读模式", color = readerFg,""",
"""                                    Column(modifier = Modifier.padding(ReadingPageSpacing64)) {
                                        Text("漫画阅读", color = readerMuted64, // [64v48] 设置分组
                                            style = MaterialTheme.typography.labelMedium)
                                        Row(verticalAlignment = Alignment.CenterVertically) {
                                            Text("阅读模式", color = readerFg,""")
# 书签/划线/书内搜索:列表卡片化(间距+圆角底),三处LazyColumn加contentPadding/spacedBy
rep48("""                                LazyColumn(modifier = Modifier.fillMaxSize()) {
                                    itemsIndexed(bookmarks64,""",
"""                                LazyColumn(modifier = Modifier.fillMaxSize(), // [64v48] 卡片列表
                                    contentPadding = PaddingValues(ReadingPageSpacing64),
                                    verticalArrangement = Arrangement.spacedBy(ReadingCompactSpacing64)) {
                                    itemsIndexed(bookmarks64,""")
rep48("""                                LazyColumn(modifier = Modifier.fillMaxSize()) {
                                    itemsIndexed(highlights64,""",
"""                                LazyColumn(modifier = Modifier.fillMaxSize(), // [64v48] 卡片列表
                                    contentPadding = PaddingValues(ReadingPageSpacing64),
                                    verticalArrangement = Arrangement.spacedBy(ReadingCompactSpacing64)) {
                                    itemsIndexed(highlights64,""")
rep48("""                                LazyColumn(modifier = Modifier.fillMaxSize()) {
                                    itemsIndexed(novelSearchHits64,""",
"""                                LazyColumn(modifier = Modifier.fillMaxSize(), // [64v48] 卡片列表
                                    contentPadding = PaddingValues(ReadingPageSpacing64),
                                    verticalArrangement = Arrangement.spacedBy(ReadingCompactSpacing64)) {
                                    itemsIndexed(novelSearchHits64,""")
# 卡片行底:书签/划线Row+搜索Column,圆角16+sel底(行尾注释在闭合后)
rep48("""                                        Row(verticalAlignment = Alignment.CenterVertically,
                                            modifier = Modifier.fillMaxWidth()
                                                .heightIn(min = ReadingTouchMin64)
                                                .clickable { jumpNovel64(b.chapter, b.para) }
                                                .padding(horizontal = ReadingPageSpacing64,
                                                    vertical = ReadingCompactSpacing64)) {""",
"""                                        Row(verticalAlignment = Alignment.CenterVertically,
                                            modifier = Modifier.fillMaxWidth()
                                                .heightIn(min = ReadingRowMin64)
                                                .clip(RoundedCornerShape(ReadingCardCorner64)) // [64v48]
                                                .background(readerSelBg64)
                                                .clickable { jumpNovel64(b.chapter, b.para) }
                                                .padding(horizontal = ReadingPageSpacing64,
                                                    vertical = ReadingContentSpacing64)) {""")
rep48("""                                        Row(verticalAlignment = Alignment.CenterVertically,
                                            modifier = Modifier.fillMaxWidth()
                                                .heightIn(min = ReadingTouchMin64)
                                                .clickable { jumpNovel64(h.chapter, h.para) }
                                                .padding(horizontal = ReadingPageSpacing64,
                                                    vertical = ReadingCompactSpacing64)) {""",
"""                                        Row(verticalAlignment = Alignment.CenterVertically,
                                            modifier = Modifier.fillMaxWidth()
                                                .heightIn(min = ReadingRowMin64)
                                                .clip(RoundedCornerShape(ReadingCardCorner64)) // [64v48]
                                                .background(readerSelBg64)
                                                .clickable { jumpNovel64(h.chapter, h.para) }
                                                .padding(horizontal = ReadingPageSpacing64,
                                                    vertical = ReadingContentSpacing64)) {""")
rep48("""                                        Column(modifier = Modifier.fillMaxWidth()
                                            .heightIn(min = ReadingTouchMin64)
                                            .clickable { jumpNovel64(h.chapter, h.para) }
                                            .padding(horizontal = ReadingPageSpacing64,
                                                vertical = ReadingCompactSpacing64)) {""",
"""                                        Column(modifier = Modifier.fillMaxWidth()
                                            .heightIn(min = ReadingRowMin64)
                                            .clip(RoundedCornerShape(ReadingCardCorner64)) // [64v48]
                                            .background(readerSelBg64)
                                            .clickable { jumpNovel64(h.chapter, h.para) }
                                            .padding(horizontal = ReadingPageSpacing64,
                                                vertical = ReadingContentSpacing64)) {""")
# 卡片标题粗:书签/划线/搜索三处title行
rep48("""                                                Text(safeLatest64(b.title), maxLines = 1,
                                                    overflow = TextOverflow.Ellipsis,
                                                    color = readerFg)""",
"""                                                Text(safeLatest64(b.title), maxLines = 1,
                                                    overflow = TextOverflow.Ellipsis,
                                                    fontWeight = FontWeight.Bold, // [64v48]
                                                    color = readerFg)""")
rep48("""                                                Text(safeLatest64(h.title), maxLines = 1,
                                                    overflow = TextOverflow.Ellipsis,
                                                    color = readerFg)""",
"""                                                Text(safeLatest64(h.title), maxLines = 1,
                                                    overflow = TextOverflow.Ellipsis,
                                                    fontWeight = FontWeight.Bold, // [64v48]
                                                    color = readerFg)""")
rep48("""                                            Text(safeLatest64(h.title), maxLines = 1,
                                                overflow = TextOverflow.Ellipsis,
                                                color = readerFg)""",
"""                                            Text(safeLatest64(h.title), maxLines = 1,
                                                overflow = TextOverflow.Ellipsis,
                                                fontWeight = FontWeight.Bold, // [64v48]
                                                color = readerFg)""")
# 版本标记接包行最高版
s2 = re.sub(r"(package com\.github\.avbox\.osc\.ui\.reading // (?:\[64v\d+\])+)\n",
            lambda m: m.group(1) + "[64v48]\n", s, count=1)
if s2 == s: die48("包行标记未找到")
s = s2
# 终态自检
for k in ["ReadingRowMin64", "ReadingCardCorner64", "阅读进度条", "设置分组", "卡片列表"]:
    if k not in s: die48("缺失 " + k)
if s.count("卡片列表") != 3: die48("卡片列表数异常")
if s.count("目录行56") != 2: die48("目录行数异常")
imports48 = [l for l in s.splitlines() if l.startswith("import ")]
if len(imports48) != len(set(imports48)): die48("import重复")
for a, b in [("(", ")"), ("{", "}"), ("[", "]")]:
    if s.count(a) != s.count(b): die48("括号不平衡 " + a)
if re.search(r"(?m)^\s*#", s): die48("Kotlin产物#行残留")
s = s.replace("· v44", "· v48") # [64v48] 页眉版本跟上
p.write_text(s)
print("[64v48] OK")
PYEOF48

# ---- 64v49 阅读器三层区分:设置悬浮卡左右留边+小胶囊选项+圆手柄滑杆+底栏阴影(单色口径readerBg同色系) ----
python3 << 'PY64V49'
import pathlib, re, sys
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text(encoding="utf-8")
if "[64v49]" in s:
    print("[64v49] 已应用，跳过"); sys.exit(0)
def die(m):
    print("[64v49] FAIL:", m); sys.exit(1)
def rep(old, new, cnt=1):
    global s
    if s.count(old) != cnt:
        die("锚点次数 %d != %d : %s" % (s.count(old), cnt, old[:70]))
    s = s.replace(old, new)

# token + import
rep("import androidx.compose.foundation.layout.Arrangement",
    "import androidx.compose.foundation.BorderStroke // [64v49]\nimport androidx.compose.foundation.border // [64v49]\nimport androidx.compose.foundation.layout.Arrangement")
rep("private val ReadingCoverCornerSmall64 = ReadingCompactSpacing64 // [64v48] 列表封面圆角8",
    "private val ReadingCoverCornerSmall64 = ReadingCompactSpacing64 // [64v48] 列表封面圆角8\n"
    "private val ReadingChipHeight64 = ReadingBaseSpacing64 * 9 // [64v49] 选项小胶囊高36\n"
    "private val ReadingPanelCorner64 = ReadingBaseSpacing64 * 6 // [64v49] 设置悬浮卡圆角24\n"
    "private val ReadingPanelElevation64 = ReadingBaseSpacing64 * 3 // [64v49] 设置卡阴影12\n"
    "private val ReadingThumbSize64 = ReadingBaseSpacing64 * 5 // [64v49] 滑杆圆手柄20")

# 选项行变换:只在两处设置面板切片内
def chips(seg, name):
    n0 = seg.count(".clip(CircleShape)")
    if n0 == 0:
        die(name + " 无选项圆裁切")
    seg = seg.replace(".height(ReadingTouchMin64)", ".height(ReadingChipHeight64)")
    seg = seg.replace(".widthIn(min = ReadingTouchMin64)", ".widthIn(min = ReadingChipHeight64 * 2)")
    seg = seg.replace(".clip(CircleShape)",
        ".clip(RoundedCornerShape(ReadingChipHeight64 / 2))\n"
        + " " * 48 + ".border(ReadingBaseSpacing64 / 4, readerLine64,\n"
        + " " * 52 + "RoundedCornerShape(ReadingChipHeight64 / 2))")
    seg = seg.replace(") readerSelBg64", ") readerFg")
    seg = seg.replace("readerSelBg64 else", "readerFg else")
    seg = re.sub(r"color = if \(([^()]*(?:\([^()]*\))?[^()]*)\) readerFg",
                 r"color = if (\1) readerBg", seg)
    seg = re.sub(r"color = if \(([^()]*)\)\s*\n(\s*)readerFg",
                 r"color = if (\1)\n\2readerBg", seg)
    if ".clip(CircleShape)" in seg:
        die(name + " 圆裁切残留")
    print("[64v49]", name, "选项胶囊化", n0, "处")
    return seg

# 漫画设置切片
a = s.index("if (comicSetOn64) Surface(color = readerBg,")
b = s.index("// [64v47] ReadingBar47 漫画进度行同口径")
seg = chips(s[a:b], "漫画设置")
s = s[:a] + seg + s[b:]
# 小说设置切片
a = s.index("if (setOn) Surface(color = readerBg, contentColor = readerFg,")
b = s.index("// [64v47] ReadingBar47 进度行")
seg = chips(s[a:b], "小说设置")
s = s[:a] + seg + s[b:]

# 设置悬浮卡:漫画
rep("""                            if (comicSetOn64) Surface(color = readerBg,
                                contentColor = readerFg,
                                modifier = Modifier.fillMaxWidth()) {
                                Column {
                                    HorizontalDivider(color = readerLine64)
                                    Column(modifier = Modifier.padding(ReadingPageSpacing64)) {""",
    """                            if (comicSetOn64) Surface(color = readerBg,
                                contentColor = readerFg,
                                shape = RoundedCornerShape(ReadingPanelCorner64),
                                shadowElevation = ReadingPanelElevation64,
                                border = BorderStroke(ReadingBaseSpacing64 / 4, readerLine64),
                                modifier = Modifier.fillMaxWidth()
                                    .padding(horizontal = ReadingPageSpacing64)
                                    .padding(bottom = ReadingContentSpacing64)) { // [64v49] 设置悬浮卡左右留边
                                Column {
                                    Box(modifier = Modifier.align(Alignment.CenterHorizontally)
                                        .padding(top = ReadingCompactSpacing64)
                                        .width(ReadingTouchMin64)
                                        .height(ReadingBaseSpacing64)
                                        .clip(RoundedCornerShape(ReadingBaseSpacing64 / 2))
                                        .background(readerLine64)) // [64v49] 拖动条
                                    Column(modifier = Modifier.padding(ReadingPageSpacing64)
                                        .heightIn(max = ReadingTouchMin64 * 7)
                                        .verticalScroll(rememberScrollState())) {""")
# 设置悬浮卡:小说
rep("""                        if (setOn) Surface(color = readerBg, contentColor = readerFg,
                            modifier = Modifier.fillMaxWidth()) {
                            Column {
                                HorizontalDivider(color = readerLine64)""",
    """                        if (setOn) Surface(color = readerBg, contentColor = readerFg,
                            shape = RoundedCornerShape(ReadingPanelCorner64),
                            shadowElevation = ReadingPanelElevation64,
                            border = BorderStroke(ReadingBaseSpacing64 / 4, readerLine64),
                            modifier = Modifier.fillMaxWidth()
                                .padding(horizontal = ReadingPageSpacing64)
                                .padding(bottom = ReadingContentSpacing64)) { // [64v49] 设置悬浮卡左右留边
                            Column {
                                Box(modifier = Modifier.align(Alignment.CenterHorizontally)
                                    .padding(top = ReadingCompactSpacing64)
                                    .width(ReadingTouchMin64)
                                    .height(ReadingBaseSpacing64)
                                    .clip(RoundedCornerShape(ReadingBaseSpacing64 / 2))
                                    .background(readerLine64)) // [64v49] 拖动条""")

# scrim:设置打开正文罩,点罩关闭(在工具栏层之下)
rep("                    AnimatedVisibility(visible = comicBarsOn64,",
    """                    if (comicSetOn64) Box(modifier = Modifier.fillMaxSize()
                        .background(MaterialTheme.colorScheme.scrim.copy(alpha = 0.35f))
                        .clickable { comicSetOn64 = false }) // [64v49] 设置罩点关
                    AnimatedVisibility(visible = comicBarsOn64,""")
rep("                    AnimatedVisibility(visible = barsOn, enter = slideInVertically",
    """                    if (setOn) Box(modifier = Modifier.fillMaxSize()
                        .background(MaterialTheme.colorScheme.scrim.copy(alpha = 0.35f))
                        .clickable { setOn = false }) // [64v49] 设置罩点关
                    AnimatedVisibility(visible = barsOn, enter = slideInVertically""")

# 滑杆圆手柄:字号/亮度/进度三处,thumb 参数插 colors 前
thumb = ("thumb = { Box(modifier = Modifier.size(ReadingThumbSize64) // [64v49] 圆手柄\n"
         "                                        .clip(CircleShape).background(readerFg)\n"
         "                                        .border(ReadingBaseSpacing64 / 4, readerBg, CircleShape)) },\n"
         "                                    ")
n = s.count("colors = SliderDefaults.colors(thumbColor = readerFg,")
if n != 3:
    die("滑杆 colors 次数 %d != 3" % n)
s = s.replace("colors = SliderDefaults.colors(thumbColor = readerFg,",
              thumb + "colors = SliderDefaults.colors(thumbColor = readerFg,")

# 底栏阴影:小说+漫画两处进度行上方 Surface
rep("""                            Surface(color = readerBg, contentColor = readerFg,
                                modifier = Modifier.fillMaxWidth()) {
                                Column {
                                    HorizontalDivider(color = readerLine64)
                                    // [64v47] ReadingBar47 漫画进度行同口径""",
    """                            Surface(color = readerBg, contentColor = readerFg,
                                shadowElevation = ReadingPanelElevation64,
                                modifier = Modifier.fillMaxWidth()) { // [64v49] 底栏阴影分层
                                Column {
                                    HorizontalDivider(color = readerLine64)
                                    // [64v47] ReadingBar47 漫画进度行同口径""")
rep("""                        Surface(color = readerBg, contentColor = readerFg, modifier = Modifier.fillMaxWidth()) {
                            Column {
                                HorizontalDivider(color = readerLine64)
                                // [64v47] ReadingBar47 进度行""",
    """                        Surface(color = readerBg, contentColor = readerFg,
                            shadowElevation = ReadingPanelElevation64,
                            modifier = Modifier.fillMaxWidth()) { // [64v49] 底栏阴影分层
                            Column {
                                HorizontalDivider(color = readerLine64)
                                // [64v47] ReadingBar47 进度行""")

# 页眉与包行双标记
rep('+ " · v48", // [64v44]', '+ " · v49", // [64v44][64v49]')
s2 = re.sub(r"(\[64v48\])(?!\s*\[64v)", r"\1[64v49]", s, count=1)
if s2 == s:
    die("包行标记未加")
s = s2
p.write_text(s, encoding="utf-8", newline="\n")
print("[64v49] OK")
PY64V49

# ---- 64v50 手势区分:单击只弹收工具栏/左右滑分页切页滚动无动作/双击划线缩放长按选字保留/移动超24dp算滑动 ----
python3 << 'PY64V50'
import pathlib, re, sys
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = p.read_text(encoding="utf-8")
if "[64v50]" in s:
    print("[64v50] 已应用，跳过"); sys.exit(0)
def die(m):
    print("[64v50] FAIL:", m); sys.exit(1)
def rep(old, new, cnt=1):
    global s
    if s.count(old) != cnt:
        die("锚点次数 %d != %d : %s" % (s.count(old), cnt, old[:70]))
    s = s.replace(old, new)

# import + token + 只观察不消费的单击判定(Initial pass,移动超24dp/长按超400ms/多指即取消,不抢滚动与选字)
rep("import androidx.compose.ui.input.pointer.pointerInput",
    "import androidx.compose.ui.input.pointer.PointerEventPass // [64v50]\n"
    "import androidx.compose.ui.input.pointer.PointerInputScope // [64v50]\n"
    "import androidx.compose.ui.input.pointer.pointerInput")
rep("private val ReadingThumbSize64 = ReadingBaseSpacing64 * 5 // [64v49] 滑杆圆手柄20",
    "private val ReadingThumbSize64 = ReadingBaseSpacing64 * 5 // [64v49] 滑杆圆手柄20\n"
    "private val ReadingGestureSlop64 = ReadingBaseSpacing64 * 6 // [64v50] 移动超24dp算滑动\n"
    "// [64v50] 滚动模式单击判定:只观察不消费,滑动/长按选字/多指自动取消,松手前不弹栏\n"
    "private suspend fun PointerInputScope.observeTap64(onTap: () -> Unit) {\n"
    "    val slopPx64 = ReadingGestureSlop64.toPx()\n"
    "    awaitPointerEventScope {\n"
    "        while (true) {\n"
    "            val downEv64 = awaitPointerEvent(PointerEventPass.Initial)\n"
    "            val down64 = downEv64.changes.firstOrNull { it.pressed && !it.previousPressed }\n"
    "                ?: continue\n"
    "            var ok64 = downEv64.changes.size == 1\n"
    "            var done64 = false\n"
    "            while (!done64) {\n"
    "                val ev64 = awaitPointerEvent(PointerEventPass.Initial)\n"
    "                val ch64 = ev64.changes.firstOrNull { it.id == down64.id }\n"
    "                if (ev64.changes.size > 1) ok64 = false\n"
    "                if (ch64 == null || !ch64.pressed) {\n"
    "                    if (ok64 && ch64 != null &&\n"
    "                        ch64.uptimeMillis - down64.uptimeMillis <= 400L) onTap()\n"
    "                    done64 = true\n"
    "                } else if ((ch64.position - down64.position).getDistance() > slopPx64) {\n"
    "                    ok64 = false\n"
    "                }\n"
    "            }\n"
    "        }\n"
    "    }\n"
    "}")

# 小说分页:撤点按分区,单击任意处只弹收工具栏
rep("""                        // [64v33] 分页点按分区:左右翻页中间呼工具栏;横滑翻页
                        .pointerInput(novelPages64.size) {
                            detectTapGestures(onTap = { offset ->
                                if (tocOn || setOn || bookmarkOn64 || novelSearchOn64 || highlightOn64)
                                    return@detectTapGestures
                                val third64 = size.width / 3f
                                when {
                                    offset.x < third64 -> novelTurnPage64(-1)
                                    offset.x > third64 * 2 -> novelTurnPage64(1)
                                    else -> barsOn = !barsOn
                                }
                            })
                        }""",
    """                        // [64v33][64v50] 单击只弹收工具栏不翻页;左右滑切页
                        .pointerInput(novelPages64.size) {
                            detectTapGestures(onTap = {
                                if (tocOn || setOn || bookmarkOn64 || novelSearchOn64 || highlightOn64)
                                    return@detectTapGestures
                                barsOn = !barsOn
                            })
                        }""")

# 小说分页横滑:阈值24dp,起滑清零,翻页不弹栏(原逻辑无弹栏,保持)
rep("""                            detectHorizontalDragGestures(
                                onDragEnd = {
                                    val dir64 = when {
                                        tocOn || setOn || bookmarkOn64 || highlightOn64 ||
                                            novelSearchOn64 -> 0
                                        novelDragX64 < -80f -> 1
                                        novelDragX64 > 80f -> -1
                                        else -> 0
                                    }""",
    """                            detectHorizontalDragGestures(
                                onDragStart = { novelDragX64 = 0f }, // [64v50]
                                onDragEnd = {
                                    val slop50 = ReadingGestureSlop64.toPx() // [64v50] 超24dp切页
                                    val dir64 = when {
                                        tocOn || setOn || bookmarkOn64 || highlightOn64 ||
                                            novelSearchOn64 -> 0
                                        novelDragX64 < -slop50 -> 1
                                        novelDragX64 > slop50 -> -1
                                        else -> 0
                                    }""")

# 小说滚动:撤整屏clickable双源,改只观察单击;段落只留双击划线
rep("""                        modifier = Modifier.fillMaxSize()
                        .clickable(interactionSource = readerTapSource64, indication = null) { barsOn = !barsOn }
                        .padding(horizontal = if (wideMargin) ReadingReaderMarginWide64 else ReadingPageSpacing64)) {""",
    """                        modifier = Modifier.fillMaxSize()
                        .pointerInput(Unit) { observeTap64 { barsOn = !barsOn } } // [64v50] 单击弹收栏,滑动只滚
                        .padding(horizontal = if (wideMargin) ReadingReaderMarginWide64 else ReadingPageSpacing64)) {""")
rep("""                                    .pointerInput(paraIdx64) {
                                        detectTapGestures(onTap = { barsOn = !barsOn }, // [64v44] 点正文呼工具栏
                                            onDoubleTap = {
                                                addHighlight64(paraIdx64) }) // [64v41] 双击划整段,点段落不切工具栏
                                    }""",
    """                                    .pointerInput(paraIdx64) {
                                        detectTapGestures(onDoubleTap = { // [64v41][64v50] 双击划整段,单击归整屏判定
                                                addHighlight64(paraIdx64) })
                                    }""")

# 漫画分页:撤点按分区,单击只弹收栏,双击缩放保留
rep("""                                onTap = { offset ->
                                    if (comicSetOn64 || comicTocOn64) return@detectTapGestures
                                    if (comicScale64 > 1f) {
                                        comicBarsOn64 = !comicBarsOn64
                                        return@detectTapGestures
                                    }
                                    val third64 = size.width / 3f
                                    when {
                                        offset.x < third64 ->
                                            comicTurnPage64(if (comicMode64 == 2) 1 else -1)
                                        offset.x > third64 * 2 ->
                                            comicTurnPage64(if (comicMode64 == 2) -1 else 1)
                                        else -> comicBarsOn64 = !comicBarsOn64
                                    }
                                })""",
    """                                onTap = { // [64v50] 单击只弹收工具栏不翻页
                                    if (comicSetOn64 || comicTocOn64) return@detectTapGestures
                                    comicBarsOn64 = !comicBarsOn64
                                })""")

# 漫画分页横滑:阈值24dp,起滑清零
rep("""                            if (comicScale64 <= 1f) detectHorizontalDragGestures(
                                onDragEnd = {
                                    val dir64 = when {
                                        comicSetOn64 || comicTocOn64 -> 0
                                        comicDragX64 < -80f ->
                                            if (comicMode64 == 2) -1 else 1
                                        comicDragX64 > 80f ->
                                            if (comicMode64 == 2) 1 else -1
                                        else -> 0
                                    }""",
    """                            if (comicScale64 <= 1f) detectHorizontalDragGestures(
                                onDragStart = { comicDragX64 = 0f }, // [64v50]
                                onDragEnd = {
                                    val slop50 = ReadingGestureSlop64.toPx() // [64v50] 超24dp切页
                                    val dir64 = when {
                                        comicSetOn64 || comicTocOn64 -> 0
                                        comicDragX64 < -slop50 ->
                                            if (comicMode64 == 2) -1 else 1
                                        comicDragX64 > slop50 ->
                                            if (comicMode64 == 2) 1 else -1
                                        else -> 0
                                    }""")

# 漫画滚动:撤clickable,改只观察单击,左右滑无动作只上下滚
rep("""                        modifier = Modifier.fillMaxSize()
                            .clickable(interactionSource = readerTapSource64,
                                indication = null) { comicBarsOn64 = !comicBarsOn64 }
                            .padding(horizontal = ReadingPageSpacing64)) {""",
    """                        modifier = Modifier.fillMaxSize()
                            .pointerInput(Unit) { // [64v50] 单击弹收栏,滑动只滚
                                observeTap64 { comicBarsOn64 = !comicBarsOn64 } }
                            .padding(horizontal = ReadingPageSpacing64)) {""")

# 页眉与包行双标记
rep('+ " · v49", // [64v44][64v49]', '+ " · v50", // [64v44][64v49][64v50]')
s2 = re.sub(r"(\[64v49\])(?!\s*\[64v)", r"\1[64v50]", s, count=1)
if s2 == s:
    die("包行标记未加")
s = s2
p.write_text(s, encoding="utf-8", newline="\n")
print("[64v50] OK")
PY64V50

# ---- 64v51 书架/历史四列网格+小说漫画分段:格内只海报书名进度,移出删除长按菜单 ----
python3 << 'PY64V51'
import pathlib, sys
def die51(m): print("[64v51] FAIL: " + m, file=sys.stderr); sys.exit(1)
act = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die51("缺失ReadingHomeActivity")
s = act.read_text(encoding="utf-8")
if "[64v51]" in s:
    print("[64v51] 已应用，跳过"); sys.exit(0)
def rep51(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die51("锚点计数 " + str(s.count(old)) + " != " + str(cnt) + " : " + old[:60])
    s = s.replace(old, new, cnt)

rep51("import androidx.compose.foundation.clickable",
      "import androidx.compose.foundation.clickable\nimport androidx.compose.foundation.ExperimentalFoundationApi // [64v51]\nimport androidx.compose.foundation.combinedClickable // [64v51]")
rep51("import androidx.compose.material3.CircularProgressIndicator",
      "import androidx.compose.material3.CircularProgressIndicator\nimport androidx.compose.material3.DropdownMenu // [64v51]\nimport androidx.compose.material3.DropdownMenuItem // [64v51]")
rep51("@OptIn(ExperimentalMaterial3Api::class)",
      "@OptIn(ExperimentalMaterial3Api::class, ExperimentalFoundationApi::class) // [64v51]")
rep51('    var clearHistoryAsk64 by remember { mutableStateOf(false) } // [64v20] 清空历史二次确认',
      '    var clearHistoryAsk64 by remember { mutableStateOf(false) } // [64v20] 清空历史二次确认\n'
      '    var shelfComic64 by remember { mutableStateOf(false) } // [64v51] 书架小说漫画分段\n'
      '    var historyComic64 by remember { mutableStateOf(false) } // [64v51] 历史小说漫画分段')

start51 = s.find("                tab == 0 -> Column(modifier = Modifier.fillMaxSize()) {")
end51 = s.find("                else -> Column(modifier = Modifier.fillMaxSize()) {")
if start51 < 0 or end51 < 0 or end51 <= start51: die51("书架历史段定位失败")
old51 = s[start51:end51]
for need51 in ["tab == 2 -> Column", "saveShelf64(shelf64.filterNot", "saveHistory64(history64.filterNot",
               "clearHistoryAsk64", "entry.newChapters"]:
    if need51 not in old51: die51("旧段缺 " + need51)

new51 = '''                tab == 0 -> Column(modifier = Modifier.fillMaxSize()) { // [64v51] 书架四列网格
                    val shelfShown51 = shelf64.filter { (it.kind == "comic") == shelfComic64 }
                    Row(verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier.fillMaxWidth()
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingContentSpacing64)) {
                        Text("书架", style = MaterialTheme.typography.titleLarge,
                            fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                        Text(shelfShown51.size.toString() + "本" +
                            if (shelfChecking64) " · 检查更新中" else "",
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall)
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(ReadingCompactSpacing64),
                        modifier = Modifier.padding(horizontal = ReadingPageSpacing64)) {
                        listOf(false to "小说", true to "漫画").forEach { (isComic51, label51) ->
                            val cnt51 = shelf64.count { (it.kind == "comic") == isComic51 }
                            val sel51 = shelfComic64 == isComic51
                            Text(label51 + " " + cnt51, maxLines = 1, softWrap = false,
                                color = if (sel51) MaterialTheme.colorScheme.onPrimary
                                    else MaterialTheme.colorScheme.onSurfaceVariant,
                                style = MaterialTheme.typography.labelLarge,
                                modifier = Modifier.clip(RoundedCornerShape(ReadingCardCorner64))
                                    .background(if (sel51) MaterialTheme.colorScheme.primary
                                        else MaterialTheme.colorScheme.surfaceContainerHigh)
                                    .clickable { shelfComic64 = isComic51 }
                                    .padding(horizontal = ReadingPageSpacing64,
                                        vertical = ReadingCompactSpacing64))
                        }
                    }
                    Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                    if (shelfShown51.isEmpty()) Column(modifier = Modifier.fillMaxSize(),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Center) {
                        Icon(Icons.Filled.Book, contentDescription = null,
                            modifier = Modifier.size(ReadingTouchMin64),
                            tint = MaterialTheme.colorScheme.onSurfaceVariant)
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Text(if (shelfComic64) "漫画书架还是空的，去发现页挑一本加入"
                            else "小说书架还是空的，去发现页挑一本加入",
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                    } else LazyColumn(modifier = Modifier.fillMaxSize()
                        .padding(horizontal = ReadingPageSpacing64),
                        verticalArrangement = Arrangement.spacedBy(ReadingPageSpacing64),
                        contentPadding = PaddingValues(bottom = ReadingPageSpacing64)) {
                        items(shelfShown51.chunked(4), key = { it.first().url }) { row51 ->
                            Row(horizontalArrangement =
                                Arrangement.spacedBy(ReadingContentSpacing64)) {
                                row51.forEach { entry ->
                                    val readIdx = prefInt42(prefs, "chapter:" + entry.url, -1)
                                    var menu51 by remember(entry.url) { mutableStateOf(false) }
                                    Column(modifier = Modifier.weight(1f)
                                        .combinedClickable(
                                            onClick = {
                                                openBook(Book64(entry.title, entry.author,
                                                    entry.cover, entry.url,
                                                    category = entry.category,
                                                    kind = entry.kind))
                                            },
                                            onLongClick = { menu51 = true })) {
                                        Box {
                                            AsyncImage(model = entry.cover,
                                                contentDescription = entry.title,
                                                modifier = Modifier.fillMaxWidth()
                                                    .aspectRatio(ReadingCoverAspectRatio64)
                                                    .clip(RoundedCornerShape(
                                                        ReadingCoverCornerSmall64))
                                                    .background(MaterialTheme.colorScheme
                                                        .surfaceContainerHigh),
                                                contentScale = ContentScale.Crop)
                                            if (entry.newChapters > 0) Box(
                                                modifier = Modifier.align(Alignment.TopEnd)
                                                    .padding(ReadingCompactSpacing64)
                                                    .size(ReadingBaseSpacing64 * 2)
                                                    .clip(CircleShape)
                                                    .background(MaterialTheme.colorScheme.error))
                                        }
                                        Spacer(modifier = Modifier
                                            .height(ReadingCompactSpacing64))
                                        Text(entry.title, maxLines = 2,
                                            overflow = TextOverflow.Ellipsis,
                                            fontWeight = FontWeight.Bold,
                                            style = MaterialTheme.typography.bodyMedium)
                                        if (entry.total > 0 && readIdx >= 0) {
                                            val frac51 = ((readIdx + 1).toFloat() /
                                                entry.total).coerceIn(0f, 1f)
                                            LinearProgressIndicator(progress = { frac51 },
                                                color = MaterialTheme.colorScheme.primary,
                                                trackColor = MaterialTheme.colorScheme
                                                    .surfaceContainerHigh,
                                                modifier = Modifier.fillMaxWidth()
                                                    .padding(top = ReadingCompactSpacing64))
                                            Text((frac51 * 100).toInt().toString() + "% · 第" +
                                                (readIdx + 1) + "/" + entry.total + "章",
                                                maxLines = 1, overflow = TextOverflow.Ellipsis,
                                                color = MaterialTheme.colorScheme
                                                    .onSurfaceVariant,
                                                style = MaterialTheme.typography.bodySmall)
                                        } else Text(if (readIdx >= 0)
                                            "读到第" + (readIdx + 1) + "章" else "未开始",
                                            maxLines = 1, overflow = TextOverflow.Ellipsis,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                            style = MaterialTheme.typography.bodySmall)
                                        DropdownMenu(expanded = menu51,
                                            onDismissRequest = { menu51 = false }) {
                                            DropdownMenuItem(text = { Text("查看详情") },
                                                onClick = {
                                                    menu51 = false
                                                    openBook(Book64(entry.title, entry.author,
                                                        entry.cover, entry.url,
                                                        category = entry.category,
                                                        kind = entry.kind))
                                                })
                                            DropdownMenuItem(text = { Text("移出书架") },
                                                onClick = {
                                                    menu51 = false
                                                    saveShelf64(shelf64.filterNot {
                                                        it.url == entry.url })
                                                })
                                        }
                                    }
                                }
                                repeat(4 - row51.size) {
                                    Spacer(modifier = Modifier.weight(1f))
                                }
                            }
                        }
                    }
                }
                tab == 2 -> Column(modifier = Modifier.fillMaxSize()) { // [64v51] 历史四列网格
                    val historyShown51 = history64.filter {
                        (it.kind == "comic") == historyComic64 }
                    Row(verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier.fillMaxWidth()
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingContentSpacing64)) {
                        Text("历史", style = MaterialTheme.typography.titleLarge,
                            fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                        if (history64.isNotEmpty()) TextButton(
                            onClick = { clearHistoryAsk64 = true },
                            modifier = Modifier.height(ReadingTouchMin64)) { Text("清空") }
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(ReadingCompactSpacing64),
                        modifier = Modifier.padding(horizontal = ReadingPageSpacing64)) {
                        listOf(false to "小说", true to "漫画").forEach { (isComic51, label51) ->
                            val cnt51 = history64.count { (it.kind == "comic") == isComic51 }
                            val sel51 = historyComic64 == isComic51
                            Text(label51 + " " + cnt51, maxLines = 1, softWrap = false,
                                color = if (sel51) MaterialTheme.colorScheme.onPrimary
                                    else MaterialTheme.colorScheme.onSurfaceVariant,
                                style = MaterialTheme.typography.labelLarge,
                                modifier = Modifier.clip(RoundedCornerShape(ReadingCardCorner64))
                                    .background(if (sel51) MaterialTheme.colorScheme.primary
                                        else MaterialTheme.colorScheme.surfaceContainerHigh)
                                    .clickable { historyComic64 = isComic51 }
                                    .padding(horizontal = ReadingPageSpacing64,
                                        vertical = ReadingCompactSpacing64))
                        }
                    }
                    Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                    if (historyShown51.isEmpty()) Column(modifier = Modifier.fillMaxSize(),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Center) {
                        Icon(Icons.Filled.History, contentDescription = null,
                            modifier = Modifier.size(ReadingTouchMin64),
                            tint = MaterialTheme.colorScheme.onSurfaceVariant)
                        Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                        Text(if (historyComic64) "还没有漫画阅读历史，打开一章就会记在这里"
                            else "还没有小说阅读历史，打开一章就会记在这里",
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                    } else LazyColumn(modifier = Modifier.fillMaxSize()
                        .padding(horizontal = ReadingPageSpacing64),
                        verticalArrangement = Arrangement.spacedBy(ReadingPageSpacing64),
                        contentPadding = PaddingValues(bottom = ReadingPageSpacing64)) {
                        items(historyShown51.chunked(4),
                            key = { it.first().url + ":" + it.first().time }) { row51 ->
                            Row(horizontalArrangement =
                                Arrangement.spacedBy(ReadingContentSpacing64)) {
                                row51.forEach { entry ->
                                    var menu51 by remember(entry.url) { mutableStateOf(false) }
                                    Column(modifier = Modifier.weight(1f)
                                        .combinedClickable(
                                            onClick = {
                                                openBook(Book64(entry.title, entry.author,
                                                    entry.cover, entry.url, kind = entry.kind))
                                                pendingChapter64 = entry.chapterIdx
                                                pendingUrl64 = entry.url
                                            },
                                            onLongClick = { menu51 = true })) {
                                        AsyncImage(model = entry.cover,
                                            contentDescription = entry.title,
                                            modifier = Modifier.fillMaxWidth()
                                                .aspectRatio(ReadingCoverAspectRatio64)
                                                .clip(RoundedCornerShape(
                                                    ReadingCoverCornerSmall64))
                                                .background(MaterialTheme.colorScheme
                                                    .surfaceContainerHigh),
                                            contentScale = ContentScale.Crop)
                                        Spacer(modifier = Modifier
                                            .height(ReadingCompactSpacing64))
                                        Text(entry.title, maxLines = 2,
                                            overflow = TextOverflow.Ellipsis,
                                            fontWeight = FontWeight.Bold,
                                            style = MaterialTheme.typography.bodyMedium)
                                        Text(if (adultChapter64(entry.chapterTitle))
                                            "该章已被拦截" else entry.chapterTitle,
                                            maxLines = 1, overflow = TextOverflow.Ellipsis,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                            style = MaterialTheme.typography.bodySmall)
                                        Text(fmtTime64(entry.time), maxLines = 1,
                                            overflow = TextOverflow.Ellipsis,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                            style = MaterialTheme.typography.bodySmall)
                                        DropdownMenu(expanded = menu51,
                                            onDismissRequest = { menu51 = false }) {
                                            DropdownMenuItem(text = { Text("查看详情") },
                                                onClick = {
                                                    menu51 = false
                                                    openBook(Book64(entry.title, entry.author,
                                                        entry.cover, entry.url,
                                                        kind = entry.kind))
                                                })
                                            DropdownMenuItem(text = { Text("删除记录") },
                                                onClick = {
                                                    menu51 = false
                                                    saveHistory64(history64.filterNot {
                                                        it.url == entry.url })
                                                })
                                        }
                                    }
                                }
                                repeat(4 - row51.size) {
                                    Spacer(modifier = Modifier.weight(1f))
                                }
                            }
                        }
                    }
                    if (clearHistoryAsk64) AlertDialog(
                        onDismissRequest = { clearHistoryAsk64 = false },
                        title = { Text("清空阅读历史") },
                        text = { Text("只删历史记录，书架和阅读进度不受影响。确定清空？") },
                        confirmButton = {
                            TextButton(onClick = {
                                saveHistory64(emptyList()); clearHistoryAsk64 = false
                            }) { Text("清空") }
                        },
                        dismissButton = {
                            TextButton(onClick = { clearHistoryAsk64 = false }) { Text("取消") }
                        })
                }
'''
s = s[:start51] + new51 + s[end51:]
rep51('" · v50", // [64v44][64v49][64v50]', '" · v51", // [64v44][64v49][64v50][64v51]')
rep51("[64v49][64v50]\n", "[64v49][64v50][64v51]\n")
act.write_text(s, encoding="utf-8", newline="\n")
print("[64v51] OK")
PY64V51

# ---- 64v52 发现页头部收紧:去小说漫画大标题,小说漫画分段挪顶栏标题位高减1/3 ----
python3 << 'PY64V52'
import pathlib, sys
def die(m): print("[64v52] FAIL:", m, file=sys.stderr); sys.exit(1)
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not p.exists(): die("缺失ReadingHomeActivity")
s = p.read_text(encoding="utf-8")
if "[64v52]" in s:
    print("[64v52] 已应用，跳过"); sys.exit(0)
def rep(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die("锚点计数 %d != %d: %s" % (s.count(old), cnt, old[:70]))
    s = s.replace(old, new, cnt)

# 1) 摘出发现页小说|漫画分段整块(搜索框下),准备挪到顶栏标题位
seg_start = "                    Surface(shape = CircleShape, color = MaterialTheme.colorScheme.surfaceContainerHigh,\n                        shadowElevation = ReadingBaseSpacing64 * 0, // [64v24] ReadingKeepList64 分段容器零阴影"
seg_end = "                    // [64v25] 漫画分类行"
if s.count(seg_start) != 1: die("分段块头锚点计数不符")
if s.count(seg_end) != 1: die("分段块尾锚点计数不符")
i = s.index(seg_start); j = s.index(seg_end)
seg = s[i:j].rstrip("\n")
s = s[:i] + s[j:]
# 高度减三分之一:按钮48->32,长度(横向padding)不变;外层横向padding去掉对齐标题位
if seg.count("modifier = Modifier.height(ReadingTouchMin64)") != 1: die("分段按钮高度锚点计数不符")
seg = seg.replace("modifier = Modifier.height(ReadingTouchMin64)",
                  "modifier = Modifier.height(ReadingTouchMin64 * 2 / 3) // [64v52] 分段高减1/3")
if seg.count("modifier = Modifier.padding(horizontal = ReadingPageSpacing64)") != 1: die("分段外层padding锚点计数不符")
seg = seg.replace("modifier = Modifier.padding(horizontal = ReadingPageSpacing64)",
                  "modifier = Modifier // [64v52] 分段挪顶栏标题位")
seg = seg.replace("[64v36][64v37] 撤听书入口", "[64v36][64v37][64v52] 撤听书入口,分段在顶栏")
# 缩进对齐顶栏title lambda(原20空格 -> 16空格)
seg = "\n".join((ln[4:] if ln.startswith("                    ") else ln) for ln in seg.split("\n"))

# 2) 顶栏:发现页标题位放分段,书架/历史不显顶栏(自有标题保留),详情/听书标题返回不动
old_top = """            if (!inReader64) TopAppBar(title = {
                Text(when (screen) {
                    "detail" -> detail?.title ?: "详情"
                    "audioDetail" -> audioDetail64?.title ?: "听书" // [64v36]
                    else -> "小说漫画"
                }, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }, navigationIcon = {"""
new_top = """            if (!inReader64 && !(screen == "home" && tab != 1)) TopAppBar(title = { // [64v52] 去大标题,书架历史自有标题
                if (screen == "home") {
""" + seg + """
                } else Text(when (screen) {
                    "detail" -> detail?.title ?: "详情"
                    else -> audioDetail64?.title ?: "听书" // [64v36]
                }, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }, navigationIcon = {"""
rep(old_top, new_top)

# 3) 页眉版本 v51->v52 保留双标记
rep('" · v51", // [64v44][64v49][64v50][64v51]', '" · v52", // [64v44][64v49][64v50][64v51][64v52]')
rep("[64v50][64v51]\n", "[64v50][64v51][64v52]\n")
p.write_text(s, encoding="utf-8", newline="\n")
print("[64v52] OK")
PY64V52

# ---- 64v53 分类chip改小胶囊32与分段同高,书架历史分段同口径 ----
python3 << 'PY64V53'
import pathlib, sys
def die(m): print("[64v53] FAIL:", m, file=sys.stderr); sys.exit(1)
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not p.exists(): die("缺失ReadingHomeActivity")
s = p.read_text(encoding="utf-8")
if "[64v53]" in s:
    print("[64v53] 已应用，跳过"); sys.exit(0)
def rep(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die("锚点计数 %d != %d: %s" % (s.count(old), cnt, old[:70]))
    s = s.replace(old, new, cnt)

# 1) 新token:分类小胶囊高32与v52分段同高
rep("private val ReadingGestureSlop64 = ReadingBaseSpacing64 * 6 // [64v50] 移动超24dp算滑动",
    "private val ReadingGestureSlop64 = ReadingBaseSpacing64 * 6 // [64v50] 移动超24dp算滑动\nprivate val ReadingCatChipHeight64 = ReadingBaseSpacing64 * 8 // [64v53] 分类小胶囊高32")

# 2) 漫画分类行:行高64->48,chip48->32,字号labelLarge->bodyMedium,未选底surfaceContainer
rep("""                    if (comic && !audioOn64) LazyRow( // [64v36]
                        modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64 * 16)""",
    """                    if (comic && !audioOn64) LazyRow( // [64v36][64v53] 分类行收紧
                        modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64 * 12)""")
rep("""                                color = if (comicCatName64 == name && !searching)
                                    MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainerHigh,
                                shadowElevation = ReadingBaseSpacing64 * 0,
                                modifier = Modifier.height(ReadingTouchMin64)""",
    """                                color = if (comicCatName64 == name && !searching)
                                    MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainer,
                                shadowElevation = ReadingBaseSpacing64 * 0,
                                modifier = Modifier.height(ReadingCatChipHeight64) // [64v53] 小胶囊32""")
rep("""                                    Text(name, maxLines = 1, softWrap = false,
                                        style = MaterialTheme.typography.labelLarge,
                                        modifier = Modifier.padding(
                                        horizontal = ReadingContentSpacing64),
                                        color = if (comicCatName64 == name && !searching)""",
    """                                    Text(name, maxLines = 1, softWrap = false,
                                        style = MaterialTheme.typography.bodyMedium,
                                        modifier = Modifier.padding(
                                        horizontal = ReadingContentSpacing64),
                                        color = if (comicCatName64 == name && !searching)""")

# 3) 小说分类行同口径
rep("""                    if (!comic && !audioOn64) LazyRow( // [64v36]
                        modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64 * 16)""",
    """                    if (!comic && !audioOn64) LazyRow( // [64v36][64v53] 分类行收紧
                        modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64 * 12)""")
rep("""                                color = if (catName == name) MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainerHigh,
                                shadowElevation = ReadingBaseSpacing64 * 0,
                                modifier = Modifier.height(ReadingTouchMin64)
                                    .clip(CircleShape) // [64v24] 分类pill同口径裁状态层""",
    """                                color = if (catName == name) MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainer,
                                shadowElevation = ReadingBaseSpacing64 * 0,
                                modifier = Modifier.height(ReadingCatChipHeight64) // [64v53] 小胶囊32
                                    .clip(CircleShape) // [64v24] 分类pill同口径裁状态层""")
rep("""                                    Text(name, maxLines = 1, softWrap = false,
                                        style = MaterialTheme.typography.labelLarge,
                                        modifier = Modifier.padding(
                                        horizontal = ReadingContentSpacing64),
                                        color = if (catName == name)""",
    """                                    Text(name, maxLines = 1, softWrap = false,
                                        style = MaterialTheme.typography.bodyMedium,
                                        modifier = Modifier.padding(
                                        horizontal = ReadingContentSpacing64),
                                        color = if (catName == name)""")

# 4) 书架/历史分段chip同口径:约36->32(bodyMedium+纵padding6),未选底surfaceContainer
for src in ("shelf64", "history64"):
    rep("""                            val cnt51 = %s.count { (it.kind == "comic") == isComic51 }""" % src,
        """                            val cnt51 = %s.count { (it.kind == "comic") == isComic51 } // [64v53] 分段小胶囊""" % src)
rep("""                                style = MaterialTheme.typography.labelLarge,
                                modifier = Modifier.clip(RoundedCornerShape(ReadingCardCorner64))
                                    .background(if (sel51) MaterialTheme.colorScheme.primary
                                        else MaterialTheme.colorScheme.surfaceContainerHigh)
                                    .clickable { shelfComic64 = isComic51 }
                                    .padding(horizontal = ReadingPageSpacing64,
                                        vertical = ReadingCompactSpacing64))""",
    """                                style = MaterialTheme.typography.bodyMedium,
                                modifier = Modifier.clip(RoundedCornerShape(ReadingCardCorner64))
                                    .background(if (sel51) MaterialTheme.colorScheme.primary
                                        else MaterialTheme.colorScheme.surfaceContainer)
                                    .clickable { shelfComic64 = isComic51 }
                                    .padding(horizontal = ReadingPageSpacing64,
                                        vertical = ReadingBaseSpacing64 * 3 / 2))""")
rep("""                                style = MaterialTheme.typography.labelLarge,
                                modifier = Modifier.clip(RoundedCornerShape(ReadingCardCorner64))
                                    .background(if (sel51) MaterialTheme.colorScheme.primary
                                        else MaterialTheme.colorScheme.surfaceContainerHigh)
                                    .clickable { historyComic64 = isComic51 }
                                    .padding(horizontal = ReadingPageSpacing64,
                                        vertical = ReadingCompactSpacing64))""",
    """                                style = MaterialTheme.typography.bodyMedium,
                                modifier = Modifier.clip(RoundedCornerShape(ReadingCardCorner64))
                                    .background(if (sel51) MaterialTheme.colorScheme.primary
                                        else MaterialTheme.colorScheme.surfaceContainer)
                                    .clickable { historyComic64 = isComic51 }
                                    .padding(horizontal = ReadingPageSpacing64,
                                        vertical = ReadingBaseSpacing64 * 3 / 2))""")

# 5) 页眉版本 v52->v53 保留双标记
rep('" · v52", // [64v44][64v49][64v50][64v51][64v52]',
    '" · v53", // [64v44][64v49][64v50][64v51][64v52][64v53]')
rep("[64v51][64v52]\n", "[64v51][64v52][64v53]\n")
p.write_text(s, encoding="utf-8", newline="\n")
print("[64v53] OK")
PY64V53

# ---- 64v54 批1真伤人修复:预载身份/流式上限/裁剪分隔/分页实测/漫画窗口单图重试/点按消费/成人残留/搜索清旧 ----
python3 << 'PY64V54'
import pathlib, sys
def die(m): print("[64v54] FAIL:", m, file=sys.stderr); sys.exit(1)
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not p.exists(): die("缺失ReadingHomeActivity")
s = p.read_text(encoding="utf-8")
if "[64v54]" in s:
    print("[64v54] 已应用，跳过"); sys.exit(0)
def rep(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die("锚点计数 %d != %d: %s" % (s.count(old), cnt, old[:70]))
    s = s.replace(old, new, cnt)

# 0) import key:单图重试局部重建
rep("import androidx.compose.runtime.getValue",
    "import androidx.compose.runtime.getValue\nimport androidx.compose.runtime.key // [64v54] 单图重试局部重建")

# 6) observeTap64查消费:Final pass看子组件消费,slop用系统touchSlop不写死24dp
rep("""private suspend fun PointerInputScope.observeTap64(onTap: () -> Unit) {
    val slopPx64 = ReadingGestureSlop64.toPx()
    awaitPointerEventScope {
        while (true) {
            val downEv64 = awaitPointerEvent(PointerEventPass.Initial)
            val down64 = downEv64.changes.firstOrNull { it.pressed && !it.previousPressed }
                ?: continue
            var ok64 = downEv64.changes.size == 1
            var done64 = false
            while (!done64) {
                val ev64 = awaitPointerEvent(PointerEventPass.Initial)
                val ch64 = ev64.changes.firstOrNull { it.id == down64.id }
                if (ev64.changes.size > 1) ok64 = false
                if (ch64 == null || !ch64.pressed) {
                    if (ok64 && ch64 != null &&
                        ch64.uptimeMillis - down64.uptimeMillis <= 400L) onTap()
                    done64 = true
                } else if ((ch64.position - down64.position).getDistance() > slopPx64) {
                    ok64 = false
                }
            }
        }
    }
}""",
"""private suspend fun PointerInputScope.observeTap64(onTap: () -> Unit) { // [64v54] 查消费防点按钮误弹栏
    val slopPx64 = viewConfiguration.touchSlop
    awaitPointerEventScope {
        while (true) {
            val downEv64 = awaitPointerEvent(PointerEventPass.Final)
            val down64 = downEv64.changes.firstOrNull { it.pressed && !it.previousPressed }
                ?: continue
            var ok64 = downEv64.changes.size == 1 && !down64.isConsumed
            var done64 = false
            while (!done64) {
                val ev64 = awaitPointerEvent(PointerEventPass.Final)
                val ch64 = ev64.changes.firstOrNull { it.id == down64.id }
                if (ev64.changes.size > 1) ok64 = false
                if (ch64 != null && ch64.pressed && ch64.isConsumed) ok64 = false // 按下中被滚动/选字消费不算点按,up消费不查防误杀正文单击
                if (ch64 == null || !ch64.pressed) {
                    if (ok64 && ch64 != null &&
                        ch64.uptimeMillis - down64.uptimeMillis <= 400L) onTap()
                    done64 = true
                } else if ((ch64.position - down64.position).getDistance() > slopPx64) {
                    ok64 = false
                }
            }
        }
    }
}""")

# 7) 成人残留助手:被拦书封面不显,摘录命中强词/正文判定不显原文(只收紧)
rep("""        AdultStrongNorm64.count { n.contains(it) } >= 3 // [64v42] 成人线:正文阈值收紧
}""",
"""        AdultStrongNorm64.count { n.contains(it) } >= 3 // [64v42] 成人线:正文阈值收紧
}
// [64v54] 成人残留收紧:被拦书不显封面,书签/划线/搜索摘录不显原文
private fun safeCover64(title: String, author: String, category: String, cover: String): String =
    if (adultBook64(title, author, category)) "" else cover
private fun safeSnippet64(title: String, snippet: String): String =
    if (adultChapter64(title) || adultStrongHit64(snippet) ||
        adultContent64(snippet)) "该章已被拦截" else snippet""")

# 2) 响应体流式上限:边读边计数超8MB abort,不全量读入后查;GBK嗅探口径不变
rep("""private fun decodeBody43(resp: okhttp3.Response): String {
    val b = resp.body ?: error("空响应")
    if (b.contentLength() > 8_000_000L) error("源站页面过大，已拦截")
    val bytes = b.bytes()
    if (bytes.size > 8_000_000) error("源站页面过大，已拦截")""",
"""private fun decodeBody43(resp: okhttp3.Response): String { // [64v54] 流式上限防OOM
    val b = resp.body ?: error("空响应")
    if (b.contentLength() > 8_000_000L) error("源站页面过大，已拦截")
    val out54 = java.io.ByteArrayOutputStream()
    b.byteStream().use { input54 ->
        val buf54 = ByteArray(8192)
        var total54 = 0
        while (true) {
            val n54 = input54.read(buf54)
            if (n54 < 0) break
            total54 += n54
            if (total54 > 8_000_000) error("源站页面过大，已拦截")
            out54.write(buf54, 0, n54)
        }
    }
    val bytes = out54.toByteArray()""")

# 4a) 分页:首页面高单独传(扣标题),每段gap都计数(UI每段都有padding底)
rep("""    paraGapPx: Int, indent: Boolean, justify: Boolean,
    fontFamily: FontFamily): List<List<NovelPageSeg64>> {""",
"""    paraGapPx: Int, indent: Boolean, justify: Boolean,
    fontFamily: FontFamily, firstHeightPx: Int = heightPx): List<List<NovelPageSeg64>> { // [64v54]""")
rep("""    fun flush() { if (page.isNotEmpty()) { pages.add(page); page = ArrayList() }; used = 0 }""",
"""    fun flush() { if (page.isNotEmpty()) { pages.add(page); page = ArrayList() }; used = 0 }
    fun pageHeight54(): Int = if (pages.isEmpty()) firstHeightPx else heightPx // [64v54] 首面扣标题""")
rep("""            val lineH: Int = ceil(layout.getLineBottom(line) - layout.getLineTop(line)).toInt()
            val gap = if (line == layout.lineCount - 1) paraGapPx else 0
            if (used > 0 && used + lineH + gap > heightPx) flush()""",
"""            val lineH: Int = ceil(layout.getLineBottom(line) - layout.getLineTop(line)).toInt()
            if (used > 0 && used + lineH + paraGapPx > pageHeight54()) flush() // [64v54]""")
rep("""                val h: Int = ceil(layout.getLineBottom(line) - layout.getLineTop(line)).toInt()
                val g = if (line == layout.lineCount - 1) paraGapPx else 0
                if (used + segH + h + g > heightPx && line > startLine) break
                segH += h + g; line += 1
                if (used + segH >= heightPx) break""",
"""                val h: Int = ceil(layout.getLineBottom(line) - layout.getLineTop(line)).toInt()
                if (used + segH + h + paraGapPx > pageHeight54() && line > startLine) break
                segH += h; line += 1
                if (used + segH + paraGapPx >= pageHeight54()) break""")
rep("""            if (segText.isNotBlank()) page.add(NovelPageSeg64(idx, segText, isTitle))
            used += segH
            if (used >= heightPx) flush()""",
"""            if (segText.isNotBlank()) page.add(NovelPageSeg64(idx, segText, isTitle))
            used += segH + paraGapPx // [64v54] 每段底padding都占高
            if (used >= pageHeight54()) flush()""")

# 1/5/8) 状态:缓存书籍身份/单图重试表/搜索拦截态/分页实测尺寸
rep("""    var searching by remember { mutableStateOf(false) }""",
"""    var searching by remember { mutableStateOf(false) }
    var searchBlocked64 by remember { mutableStateOf(false) } // [64v54] 搜索拦截态,重试不死循环""")
rep("""    var chapterCache64 by remember { mutableStateOf<Map<Int, String>>(emptyMap()) }""",
"""    var chapterCache64 by remember { mutableStateOf<Map<Int, String>>(emptyMap()) }
    var chapterCacheBook64 by remember { mutableStateOf("") } // [64v54] 章节缓存书籍身份""")
rep("""    var comicCache64 by remember { mutableStateOf<Map<Int, List<String>>>(emptyMap()) }
    var comicImgRetry64 by remember { mutableStateOf(0) }""",
"""    var comicCache64 by remember { mutableStateOf<Map<Int, List<String>>>(emptyMap()) }
    var comicCacheBook64 by remember { mutableStateOf("") } // [64v54] 漫画缓存书籍身份
    var comicImgRetryMap64 by remember { mutableStateOf<Map<String, Int>>(emptyMap()) } // [64v54] 单图重试""")
rep("""    var novelDragX64 by remember { mutableStateOf(0f) }""",
"""    var novelDragX64 by remember { mutableStateOf(0f) }
    var novelPageBox64 by remember { mutableStateOf(IntSize.Zero) } // [64v54] 分页实测容器尺寸""")

# 8) 切分类清搜索拦截态
rep("""        loading = true; error = null; searching = false; screen = "home"; comic = false; tab = 1""",
"""        loading = true; error = null; searching = false; searchBlocked64 = false // [64v54]
        screen = "home"; comic = false; tab = 1""")
rep("""        loading = true; error = null; searching = false; screen = "home"; comic = true; tab = 1""",
"""        loading = true; error = null; searching = false; searchBlocked64 = false // [64v54]
        screen = "home"; comic = true; tab = 1""")

# 8) 搜索:快照词,拦截/失败清旧结果不冒充
rep("""    fun search() {
        if (query.isBlank()) return
        if (adultQuery64(query.trim())) {
            job?.cancel(); loadingMore = false
            pendingChapter64 = -1; pendingUrl64 = ""
            loading = false; screen = "home"; searching = true // [64v24] 拦截保留旧结果,横幅明说
            tab = 1; error = "搜索词已被拦截，换个书名试试"
            return
        }
        pendingChapter64 = -1; pendingUrl64 = ""
        loading = true; error = null; screen = "home"; searching = true; tab = 1
        job?.cancel(); loadingMore = false
        val comicSearch64 = comic
        job = scope.launch {
            try {
                val list = if (comicSearch64) parseComicListBg64(fetchComic64(
                    COMIC_BASE64 + "/search?q=" + URLEncoder.encode(query.trim(), "UTF-8")))
                else parseListBg64(fetch64(
                    BASE64 + "/so/" + pathEncode42(query.trim())))
                ensureActive() // [64v17] 旧搜索晚返回不回写
                books = list; booksKind64 = if (comicSearch64) "comic" else ""
                homeLoadedOnce64 = true // [64v24] 搜索成功才整表替换,失败保留旧结果
                if (list.isEmpty()) error = "没搜到《" + query.trim() + "》，换个书名试试"
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { if (isActive) error = "搜索失败：" + (e.message ?: "网络错误") } // [64v39]
            if (isActive) loading = false
        }
    }""",
"""    fun search() { // [64v54] 拦截/失败清旧结果,快照搜索词
        val q54 = query.trim()
        if (q54.isEmpty()) return
        if (adultQuery64(q54)) {
            job?.cancel(); loadingMore = false
            pendingChapter64 = -1; pendingUrl64 = ""
            books = emptyList(); booksKind64 = if (comic) "comic" else ""
            loading = false; screen = "home"; searching = true
            tab = 1; searchBlocked64 = true
            error = "搜索词已被拦截，换个书名试试"
            return
        }
        searchBlocked64 = false
        pendingChapter64 = -1; pendingUrl64 = ""
        loading = true; error = null; screen = "home"; searching = true; tab = 1
        job?.cancel(); loadingMore = false
        val comicSearch64 = comic
        job = scope.launch {
            try {
                val list = if (comicSearch64) parseComicListBg64(fetchComic64(
                    COMIC_BASE64 + "/search?q=" + URLEncoder.encode(q54, "UTF-8")))
                else parseListBg64(fetch64(
                    BASE64 + "/so/" + pathEncode42(q54)))
                ensureActive() // [64v17] 旧搜索晚返回不回写
                books = list; booksKind64 = if (comicSearch64) "comic" else ""
                homeLoadedOnce64 = true
                if (list.isEmpty()) error = "没搜到《" + q54 + "》，换个书名试试"
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { // [64v54] 失败清旧结果不冒充当前搜索
                if (isActive) {
                    books = emptyList()
                    booksKind64 = if (comicSearch64) "comic" else ""
                    error = "搜索失败：" + (e.message ?: "网络错误")
                }
            }
            if (isActive) loading = false
        }
    }""")

# 1) openBook:被拦也清缓存,正常清缓存并登记身份
rep("""            detail = null; loading = false; error = null; blocked64 = true
            screen = "detail"
            return""",
"""            detail = null; loading = false; error = null; blocked64 = true
            chapterCache64 = emptyMap(); comicCache64 = emptyMap() // [64v54]
            chapterCacheBook64 = ""; comicCacheBook64 = ""
            screen = "detail"
            return""")
rep("""        chapterCache64 = emptyMap(); comicCache64 = emptyMap(); comicImages64 = emptyList()""",
"""        chapterCache64 = emptyMap(); comicCache64 = emptyMap(); comicImages64 = emptyList()
        chapterCacheBook64 = book.url; comicCacheBook64 = book.url // [64v54] 缓存身份登记""")

# 1) 预载:捕获书籍身份,切书旧预载不写新书,命中先验身份
rep("""    suspend fun preloadNext64(fromIdx: Int) {
        val d = detail ?: return
        val nIdx = fromIdx + 1
        val nCh = d.chapters.getOrNull(nIdx) ?: return
        if (adultChapter64(nCh.first)) return
        if (chapterCache64[nIdx] != null) return
        try {
            var u: String? = nCh.second
            val seen = HashSet<String>()
            var pre = ""
            val deadline39 = System.currentTimeMillis() + 20000L // [64v39] 预载20秒封顶不拖当前章
            while (u != null && seen.add(u)) {
                if (System.currentTimeMillis() > deadline39) return
                val (t, nx) = parseContentBg64(fetch64(u))
                currentCoroutineContext().ensureActive()
                if (adultContent64(t)) return
                if (t.isNotBlank()) pre = if (pre.isEmpty()) t else pre + "\\n\\n" + t
                u = nx
                if (seen.size >= 30) break
            }
            // 只缓存完整章,分页截断的半章不入缓存冒充整章;预载不挤掉当前章
            if (u == null && pre.isNotBlank()) {
                chapterCache64 = cachePut64(chapterCache64, nIdx, pre, fromIdx)
            }
        } catch (e: CancellationException) { throw e }
        catch (e: Exception) { }
    }""",
"""    suspend fun preloadNext64(fromIdx: Int) { // [64v54] 预载带书籍身份校验
        val d = detail ?: return
        val owner54 = currentBookUrl
        if (owner54.isEmpty() || chapterCacheBook64 != owner54) return
        val nIdx = fromIdx + 1
        val nCh = d.chapters.getOrNull(nIdx) ?: return
        if (adultChapter64(nCh.first)) return
        if (chapterCache64[nIdx] != null) return
        try {
            var u: String? = nCh.second
            val seen = HashSet<String>()
            var pre = ""
            val deadline39 = System.currentTimeMillis() + 20000L // [64v39] 预载20秒封顶不拖当前章
            while (u != null && seen.add(u)) {
                if (System.currentTimeMillis() > deadline39) return
                if (currentBookUrl != owner54 || detail !== d) return
                val (t, nx) = parseContentBg64(fetch64(u))
                currentCoroutineContext().ensureActive()
                if (currentBookUrl != owner54 || detail !== d ||
                    chapterCacheBook64 != owner54) return
                if (adultContent64(t)) return
                if (t.isNotBlank()) pre = if (pre.isEmpty()) t else pre + "\\n\\n" + t
                u = nx
                if (seen.size >= 30) break
            }
            // 只缓存完整章;切书后旧预载绝不写进新书缓存
            if (u == null && pre.isNotBlank() && currentBookUrl == owner54 &&
                detail === d && chapterCacheBook64 == owner54) {
                chapterCache64 = cachePut64(chapterCache64, nIdx, pre, fromIdx)
            }
        } catch (e: CancellationException) { throw e }
        catch (e: Exception) { }
    }""")

# 5) 漫画append窗口上限240:丢最早章连分隔一起,起始/滚动同步平移
rep("""        } else {
            appendBaseParas64 = comicImages64.size
            chapterIdx = idx; chapterTitle = ch.first
            chapterStarts64 = chapterStarts64 + (idx to appendBaseParas64)
        }""",
"""        } else {
            // [64v54] 漫画连续窗口上限240项,超限丢最早章防无限膨胀
            var dropped54 = 0
            while (comicImages64.size > 240 && chapterStarts64.size > 2) {
                val drop54 = chapterStarts64[1].second
                if (drop54 <= 0 || drop54 >= comicImages64.size) break
                val sep54 = if (comicImages64.getOrNull(drop54)
                    ?.startsWith("◆ ") == true) 1 else 0
                val cut54 = drop54 + sep54
                comicImages64 = comicImages64.drop(cut54)
                chapterStarts64 = chapterStarts64.drop(1)
                    .map { it.first to (it.second - cut54).coerceAtLeast(0) }
                dropped54 += cut54
            }
            if (dropped54 > 0) readerState.requestScrollToItem(
                (readerState.firstVisibleItemIndex - dropped54).coerceAtLeast(0))
            appendBaseParas64 = comicImages64.size
            chapterIdx = idx; chapterTitle = ch.first
            chapterStarts64 = chapterStarts64 + (idx to appendBaseParas64)
        }""")

# 1) 漫画缓存命中/写入验身份, stale整表清掉不合并
rep("""                val cached = comicCache64[idx]""",
"""                val cached = if (comicCacheBook64 == currentBookUrl &&
                    currentBookUrl.isNotEmpty()) comicCache64[idx] else null // [64v54]""")
rep("""                    if (cached == null) comicCache64 = comicCache64 + (idx to imgs)""",
"""                    if (cached == null) { // [64v54] 身份不符先清stale再写
                        if (comicCacheBook64 != currentBookUrl) {
                            comicCache64 = emptyMap(); comicCacheBook64 = currentBookUrl
                        }
                        comicCache64 = comicCache64 + (idx to imgs)
                    }""")
rep("""                // 预载下一章图片地址入缓存,不挤当前章
                val nCh = d.chapters.getOrNull(idx + 1)
                if (error == null && nCh != null && !adultChapter64(nCh.first) &&
                    comicCache64[idx + 1] == null) {
                    try {
                        val nImgs = parseComicImagesBg64(fetchComic64(nCh.second))
                        currentCoroutineContext().ensureActive()
                        if (nImgs.isNotEmpty()) {""",
"""                // 预载下一章图片地址入缓存,不挤当前章;切书旧预载不写新书 [64v54]
                val owner54 = currentBookUrl
                val nCh = d.chapters.getOrNull(idx + 1)
                if (error == null && nCh != null && !adultChapter64(nCh.first) &&
                    owner54.isNotEmpty() && comicCacheBook64 == owner54 &&
                    comicCache64[idx + 1] == null) {
                    try {
                        val nImgs = parseComicImagesBg64(fetchComic64(nCh.second))
                        currentCoroutineContext().ensureActive()
                        if (nImgs.isNotEmpty() && currentBookUrl == owner54 &&
                            detail === d && comicCacheBook64 == owner54) {""")

# 3) 小说裁剪:连分隔段一起丢,首段无分隔与sep口径对齐,滚动平移不强制滚末尾
rep("""        } else {
            // [64v40] 累积上限:超12万字丢最早章防无限膨胀,chapterStarts同步平移
            while (content.length > 120000 && chapterStarts64.size > 2) {
                val dropParas64 = chapterStarts64[1].second
                if (dropParas64 <= 0) break
                val keptParas64 = content.split("\\n\\n").filter { it.isNotBlank() }
                    .drop(dropParas64)
                if (keptParas64.isEmpty()) break
                content = keptParas64.joinToString("\\n\\n")
                chapterStarts64 = chapterStarts64.drop(1)
                    .map { it.first to (it.second - dropParas64).coerceAtLeast(0) }
                readerScrollTarget64 = (keptParas64.size - 1).coerceAtLeast(0)
            }
            appendBaseParas64 = content.split("\\n\\n").filter { it.isNotBlank() }.size
            chapterIdx = idx; chapterTitle = ch.first; chapterText64 = ""
            chapterStarts64 = chapterStarts64 + (idx to appendBaseParas64)
        }""",
"""        } else {
            // [64v40][64v54] 超12万字丢最早章;分隔段一起丢防首段错位一段
            var dropped54 = 0
            while (content.length > 120000 && chapterStarts64.size > 2) {
                val dropParas64 = chapterStarts64[1].second
                if (dropParas64 <= 0) break
                val allParas54 = content.split("\\n\\n").filter { it.isNotBlank() }
                if (dropParas64 >= allParas54.size) break
                val sep54 = if (allParas54.getOrNull(dropParas64)
                    ?.startsWith("◆ ") == true) 1 else 0
                val cut54 = dropParas64 + sep54
                val keptParas64 = allParas54.drop(cut54)
                if (keptParas64.isEmpty()) break
                content = keptParas64.joinToString("\\n\\n")
                chapterStarts64 = chapterStarts64.drop(1)
                    .map { it.first to (it.second - cut54).coerceAtLeast(0) }
                dropped54 += cut54
            }
            if (dropped54 > 0) readerState.requestScrollToItem(
                (readerState.firstVisibleItemIndex - dropped54).coerceAtLeast(0))
            appendBaseParas64 = content.split("\\n\\n").filter { it.isNotBlank() }.size
            chapterIdx = idx; chapterTitle = ch.first; chapterText64 = ""
            chapterStarts64 = chapterStarts64 + (idx to appendBaseParas64)
        }""")

# 1) 小说缓存命中/写入验身份
rep("""        val prevContent64 = content; val prevChapterIdx64 = chapterIdx""",
"""        val owner54 = currentBookUrl // [64v54] 本章书籍身份
        val prevContent64 = content; val prevChapterIdx64 = chapterIdx""")
rep("""                val cached = chapterCache64[idx]""",
"""                val cached = if (chapterCacheBook64 == owner54 &&
                    owner54.isNotEmpty()) chapterCache64[idx] else null // [64v54]""")
rep("""                    else if (url == null) chapterCache64 = cachePut64(chapterCache64, idx, full, idx)""",
"""                    else if (url == null && currentBookUrl == owner54 &&
                        owner54.isNotEmpty()) { // [64v54] 切书不写错书缓存
                        if (chapterCacheBook64 != owner54) {
                            chapterCache64 = emptyMap(); chapterCacheBook64 = owner54
                        }
                        chapterCache64 = cachePut64(chapterCache64, idx, full, idx)
                    }""")
rep("""    fun retryReaderTail64() {
        val start = nextPage""",
"""    fun retryReaderTail64() {
        val owner54 = currentBookUrl // [64v54]
        val start = nextPage""")
rep("""                    chapterText64.isNotBlank() && chapterIdx >= 0 -> {
                        chapterCache64 = cachePut64(chapterCache64, chapterIdx,
                            chapterText64, chapterIdx)
                        preloadNext64(chapterIdx)
                    }""",
"""                    chapterText64.isNotBlank() && chapterIdx >= 0 &&
                        currentBookUrl == owner54 && owner54.isNotEmpty() -> {
                        if (chapterCacheBook64 != owner54) {
                            chapterCache64 = emptyMap(); chapterCacheBook64 = owner54
                        }
                        chapterCache64 = cachePut64(chapterCache64, chapterIdx,
                            chapterText64, chapterIdx)
                        preloadNext64(chapterIdx)
                    }""")
rep("""        chapterCache64.entries.sortedBy { it.key }.forEach { (idx64, text64) ->""",
"""        (if (chapterCacheBook64 == currentBookUrl) chapterCache64
            else emptyMap()).entries.sortedBy { it.key }
            .forEach { (idx64, text64) -> // [64v54] 书内搜索不扫别书缓存""")

# 4b) 分页实测容器高宽+fontScale+标题实测,不再写死184
rep("""    val novelPages64 by produceState<List<List<NovelPageSeg64>>>(
        emptyList(), paras, fontSp, lineIdx, paraGapIdx64, indent64,
        justify64, fontIdx64, wideMargin, novelConfig64.screenWidthDp,
        novelConfig64.screenHeightDp, novelPaged64) {
        if (!novelPaged64) { value = emptyList(); return@produceState }
        val marginDp64 = if (wideMargin) 20 else 16
        val widthPx64 = ((novelConfig64.screenWidthDp - marginDp64 * 2) *
            novelDensity64.density).toInt().coerceAtLeast(1)
        val heightPx64 = ((novelConfig64.screenHeightDp - 184) *
            novelDensity64.density).toInt().coerceAtLeast(1)
        val gapPx64 = (when (paraGapIdx64) { 0 -> 8; 2 -> 24; else -> 12 } *
            novelDensity64.density).toInt()
        value = withContext(Dispatchers.Default) {
            paginateNovel64(paras, novelMeasurer64, widthPx64, heightPx64, fontSp,
                novelLineMult64, gapPx64, indent64, justify64, novelFontFamily64)
        }
    }""",
"""    val novelPages64 by produceState<List<List<NovelPageSeg64>>>(
        emptyList(), paras, fontSp, lineIdx, paraGapIdx64, indent64,
        justify64, fontIdx64, wideMargin, novelConfig64.screenWidthDp,
        novelConfig64.screenHeightDp, novelPaged64, novelPageBox64,
        novelDensity64.fontScale, chapterTitle) { // [64v54] 实测尺寸重排
        if (!novelPaged64) { value = emptyList(); return@produceState }
        val marginDp64 = if (wideMargin) 20 else 16
        val widthPx64 = if (novelPageBox64.width > 0)
            (novelPageBox64.width -
                (marginDp64 * 2 * novelDensity64.density).toInt()).coerceAtLeast(1)
            else ((novelConfig64.screenWidthDp - marginDp64 * 2) *
                novelDensity64.density).toInt().coerceAtLeast(1)
        val heightPx64 = if (novelPageBox64.height > 0)
            (novelPageBox64.height - with(novelDensity64) {
                ((ReadingTouchMin64 + ReadingCompactSpacing64) * 2).roundToPx() } -
                with(novelDensity64) {
                    (fontSp * novelLineMult64).sp.roundToPx() }).coerceAtLeast(1)
            else ((novelConfig64.screenHeightDp - 184) *
                novelDensity64.density).toInt().coerceAtLeast(1)
        val gapPx64 = (when (paraGapIdx64) { 0 -> 8; 2 -> 24; else -> 12 } *
            novelDensity64.density).toInt()
        val titleH54 = novelMeasurer64.measure(
            safeLatest64(chapterTitle).ifBlank { " " },
            TextStyle(fontSize = (fontSp + 4f).sp,
                lineHeight = ((fontSp + 4f) * novelLineMult64).sp,
                fontWeight = FontWeight.Bold, fontFamily = novelFontFamily64),
            constraints = Constraints(maxWidth = widthPx64)).size.height +
            with(novelDensity64) { (ReadingErrorSpacing64 * 2).roundToPx() }
        val firstHeight54 = (heightPx64 - titleH54).coerceAtLeast(
            with(novelDensity64) {
                (fontSp * novelLineMult64 * 2).sp.roundToPx() })
        value = withContext(Dispatchers.Default) {
            paginateNovel64(paras, novelMeasurer64, widthPx64, heightPx64, fontSp,
                novelLineMult64, gapPx64, indent64, justify64, novelFontFamily64,
                firstHeight54)
        }
    }""")
rep("""                    } else if (novelPaged64) Box(modifier = Modifier.fillMaxSize()
                        // [64v33][64v50] 单击只弹收工具栏不翻页;左右滑切页""",
"""                    } else if (novelPaged64) Box(modifier = Modifier.fillMaxSize()
                        .onSizeChanged { novelPageBox64 = it } // [64v54] 分页实测容器
                        // [64v33][64v50] 单击只弹收工具栏不翻页;左右滑切页""")

# 7) 发现/书架/历史/继续阅读成人过滤+封面守卫
rep("""    val shownBooks64 = if ((booksKind64 == "comic") == comic)
        books.distinctBy { it.url } else emptyList() // [64v42] key防崩:同URL去重""",
"""    val shownBooks64 = if ((booksKind64 == "comic") == comic)
        books.distinctBy { it.url }
            .filterNot { adultBook64(it.title, it.author, it.category) }
        else emptyList() // [64v42][64v54] 去重+被拦书不显封面""")
rep("""                    val shelfShown51 = shelf64.filter { (it.kind == "comic") == shelfComic64 }""",
"""                    val shelfShown51 = shelf64.filter { (it.kind == "comic") == shelfComic64 }
                        .filterNot { adultBook64(it.title, it.author, it.category) } // [64v54]""")
rep("""                    val historyShown51 = history64.filter {
                        (it.kind == "comic") == historyComic64 }""",
"""                    val historyShown51 = history64.filter {
                        (it.kind == "comic") == historyComic64 }
                        .filterNot { adultBook64(it.title, it.author) } // [64v54]""")
rep("""                                            AsyncImage(model = entry.cover,""",
"""                                            AsyncImage(model = safeCover64(entry.title,
                                                entry.author, entry.category, entry.cover), // [64v54]""")
rep("""                                        AsyncImage(model = entry.cover,""",
"""                                        AsyncImage(model = safeCover64(entry.title,
                                            entry.author, "", entry.cover), // [64v54]""")
rep("""                            if (history64.isNotEmpty()) item(key = "continue45") {
                                val last45 = history64.first()""",
"""                            if (history64.any { !adultBook64(it.title, it.author) })
                                item(key = "continue45") { // [64v54] 继续阅读跳过被拦书
                                val last45 = history64.first {
                                    !adultBook64(it.title, it.author) }""")
rep("""                                        AsyncImage(model = last45.cover,""",
"""                                        AsyncImage(model = safeCover64(last45.title,
                                            last45.author, "", last45.cover), // [64v54]""")
rep("""                            Row(modifier = Modifier.fillMaxWidth().clickable { openBook(book) }
                                .padding(vertical = ReadingContentSpacing64)) {
                                AsyncImage(model = book.cover, contentDescription = book.title,""",
"""                            Row(modifier = Modifier.fillMaxWidth().clickable { openBook(book) }
                                .padding(vertical = ReadingContentSpacing64)) {
                                AsyncImage(model = safeCover64(book.title, book.author,
                                    book.category, book.cover),
                                    contentDescription = book.title, // [64v54]""")
rep("""                                    modifier = Modifier.width(ReadingErrorSpacing64))
                                    AsyncImage(model = book.cover, contentDescription = book.title,""",
"""                                    modifier = Modifier.width(ReadingErrorSpacing64))
                                    AsyncImage(model = safeCover64(book.title, book.author,
                                        book.category, book.cover),
                                        contentDescription = book.title, // [64v54]""")

# 7) 书签/划线/搜索摘录不显原文
rep("""                                                Text(b.snippet, maxLines = 2,""",
"""                                                Text(safeSnippet64(b.title, b.snippet),
                                                    maxLines = 2, // [64v54]""")
rep("""                                                Text(if (adultChapter64(h.title))
                                                        "该章已被拦截" else h.snippet,""",
"""                                                Text(safeSnippet64(h.title, h.snippet), // [64v54]""")
rep("""                                            Text(h.snippet, maxLines = 2,""",
"""                                            Text(safeSnippet64(h.title, h.snippet),
                                                maxLines = 2, // [64v54]""")

# 5) 漫画单图重试:key稳定,重试只刷该图(滚动+翻页)
rep("""                        itemsIndexed(comicImages64,
                            key = { index, _ -> "img" + index + ":" + comicImgRetry64 }) { _, img ->""",
"""                        itemsIndexed(comicImages64,
                            key = { index, img -> "img" + index + ":" + img }) { _, img -> // [64v54]""")
rep("""                                var imgState64 by remember(img, comicImgRetry64) {
                                    mutableStateOf(0) }""",
"""                                val retry54 = comicImgRetryMap64[img] ?: 0
                                var imgState64 by remember(img, retry54) {
                                    mutableStateOf(0) }""")
rep("""                                    AsyncImage(model = comicImageModel64(context, img, comicCrop64),
                                        contentDescription = safeLatest64(chapterTitle),
                                        modifier = Modifier.fillMaxWidth(),
                                        contentScale = ContentScale.FillWidth,
                                        onSuccess = { imgState64 = 1 },
                                        onError = { imgState64 = 2 })""",
"""                                    key(retry54) { // [64v54] 只重建该图
                                        AsyncImage(model = comicImageModel64(context, img, comicCrop64),
                                            contentDescription = safeLatest64(chapterTitle),
                                            modifier = Modifier.fillMaxWidth(),
                                            contentScale = ContentScale.FillWidth,
                                            onSuccess = { imgState64 = 1 },
                                            onError = { imgState64 = 2 })
                                    }""")
rep("""                                    if (imgState64 == 2) TextButton(
                                        onClick = { comicImgRetry64 += 1 },""",
"""                                    if (imgState64 == 2) TextButton(
                                        onClick = { comicImgRetryMap64 =
                                            comicImgRetryMap64 + (img to retry54 + 1) },""")
rep("""                            var imgState64 by remember(pageImg64, comicImgRetry64) {
                                mutableStateOf(0) }
                            AsyncImage(model = comicImageModel64(context, pageImg64, comicCrop64),
                                contentDescription = safeLatest64(chapterTitle),
                                modifier = Modifier.fillMaxSize()
                                    .graphicsLayer(scaleX = comicScale64,
                                        scaleY = comicScale64,
                                        translationX = comicPanX64 + comicDragX64,
                                        translationY = comicPanY64),
                                contentScale = ContentScale.Fit,
                                onSuccess = { imgState64 = 1 },
                                onError = { imgState64 = 2 })
                            if (imgState64 == 2) TextButton(
                                onClick = { comicImgRetry64 += 1 },""",
"""                            val retry54 = comicImgRetryMap64[pageImg64] ?: 0
                            var imgState64 by remember(pageImg64, retry54) {
                                mutableStateOf(0) }
                            key(retry54) { // [64v54] 只重建该图
                                AsyncImage(model = comicImageModel64(context, pageImg64, comicCrop64),
                                    contentDescription = safeLatest64(chapterTitle),
                                    modifier = Modifier.fillMaxSize()
                                        .graphicsLayer(scaleX = comicScale64,
                                            scaleY = comicScale64,
                                            translationX = comicPanX64 + comicDragX64,
                                            translationY = comicPanY64),
                                    contentScale = ContentScale.Fit,
                                    onSuccess = { imgState64 = 1 },
                                    onError = { imgState64 = 2 })
                            }
                            if (imgState64 == 2) TextButton(
                                onClick = { comicImgRetryMap64 =
                                    comicImgRetryMap64 + (pageImg64 to retry54 + 1) },""")

# 8) 搜索拦截重试改清除返回,空结果明示状态
rep("""                        TextButton(onClick = { if (searching) search() else loadHome() },
                            modifier = Modifier.height(ReadingTouchMin64)) { Text("重试") }""",
"""                        TextButton(onClick = { // [64v54] 拦截词不重试死循环
                            if (searchBlocked64) {
                                query = ""; searchBlocked64 = false; loadHome()
                            } else if (searching) search() else loadHome()
                        }, modifier = Modifier.height(ReadingTouchMin64)) {
                            Text(if (searchBlocked64) "清除并返回" else "重试") }""")
rep("""                    if (searching && !audioOn64) LazyColumn(modifier = Modifier.fillMaxSize()
                        .padding(horizontal = ReadingPageSpacing64)) {
                        items(shownBooks64, key = { it.url }) { book ->""",
"""                    if (searching && !audioOn64) LazyColumn(modifier = Modifier.fillMaxSize()
                        .padding(horizontal = ReadingPageSpacing64)) {
                        if (shownBooks64.isEmpty() && !loading)
                            item(key = "search-empty54") { // [64v54] 空态明示不冒充旧结果
                                Text(error ?: "暂无搜索结果，换个书名试试",
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    modifier = Modifier.padding(ReadingPageSpacing64))
                            }
                        items(shownBooks64, key = { it.url }) { book ->""")

# 页眉版本 v53->v54 保留双标记
rep('" · v53", // [64v44][64v49][64v50][64v51][64v52][64v53]',
    '" · v54", // [64v44][64v49][64v50][64v51][64v52][64v53][64v54]')
rep("[64v53]\n", "[64v53][64v54]\n")
p.write_text(s, encoding="utf-8", newline="\n")
print("[64v54] OK")
PY64V54

# ---- 64v55 批2假封顶修复:书架120s真取消/预载20s整链钳制/检查结果页面书籍身份/听书真断上限job ----
python3 << 'PY64V55'
import pathlib, sys
def die(m): print("[64v55] FAIL:", m, file=sys.stderr); sys.exit(1)
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not p.exists(): die("缺失ReadingHomeActivity")
s = p.read_text(encoding="utf-8")
if "[64v55]" in s:
    print("[64v55] 已应用，跳过"); sys.exit(0)
def rep(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die("锚点计数 %d != %d: %s" % (s.count(old), cnt, old[:70]))
    s = s.replace(old, new, cnt)

# 0) 状态:书架/听书job句柄+身份令牌
rep(r"""    var shelfChecking64 by remember { mutableStateOf(false) } // [64v20] 更新检查单飞""",
r"""    var shelfChecking64 by remember { mutableStateOf(false) } // [64v20] 更新检查单飞
    var shelfCheckJob64 by remember { mutableStateOf<Job?>(null) } // [64v55] 书架检查job句柄防叠加
    var shelfCheckToken64 by remember { mutableStateOf<Any?>(null) } // [64v55] 检查身份令牌""")

# 0b) 听书job状态
rep(r"""    var audioFinished64 by remember { mutableStateOf(false) }""",
r"""    var audioFinished64 by remember { mutableStateOf(false) }
    var audioJob64 by remember { mutableStateOf<Job?>(null) } // [64v55] 听书请求job防旧回写
    var audioJobToken64 by remember { mutableStateOf<Any?>(null) } // [64v55] 听书身份令牌""")

# 1+3) 书架120s真取消整批async/Call+单飞不叠加+结果/错误页面书籍身份校验
rep(r"""    // [64v20] 书架更新检查:同书6小时节流,并发上限3,失败静默不假报,章数变多才标更新
    fun checkShelfUpdates64() {
        if (shelfChecking64) return
        val now = System.currentTimeMillis()
        if (shelf64.any { isFinished64(it.status) && it.newChapters > 0 }) {
            saveShelf64(shelf64.map {
                if (isFinished64(it.status)) it.copy(newChapters = 0) else it
            })
        }
        val due = shelf64.filter { !isFinished64(it.status) &&
            now - it.checked >= 6L * 60L * 60L * 1000L }
        if (due.isEmpty()) return
        shelfChecking64 = true
        scope.launch {
            try {
                val sem = Semaphore(3)
                val results = due.map { entry ->
                    async {
                        sem.withPermit {
                            try {
                                val d = if (entry.kind == "comic")
                                    parseComicDetailBg64(fetchComic64(entry.url), entry.url)
                                    else parseDetailBg64(fetch64(entry.url))
                                ensureActive()
                                if (adultDetail64(d)) ShelfCheck64(entry.url, 0, true, true)
                                else ShelfCheck64(entry.url, d.chapters.size, false, true,
                                    d.updated, d.status, d.category, d.wordCount,
                                    d.latestChapter)
                            } catch (e: CancellationException) { throw e }
                            catch (e: Exception) { ShelfCheck64(entry.url, 0, false, false) }
                        }
                    }
                }.let { withTimeoutOrNull(120000L) { it.awaitAll() } } // [64v39] 整批120秒封顶
                ensureActive()
                if (results == null) { // [64v39] 超时明说,不写半成品检查结果
                    error = "书架更新检查超时（120秒），已停止，下次打开再查"
                    return@launch
                }
                val byUrl = results.associateBy { it.url }
                val doneAt = System.currentTimeMillis()
                saveShelf64(shelf64.mapNotNull { entry ->
                    val r = byUrl[entry.url] ?: return@mapNotNull entry
                    when {
                        r.adult -> null
                        r.ok -> {
                            val baseline = entry.total - entry.newChapters
                            val fresh = if (baseline > 0) (r.total - baseline).coerceAtLeast(0) else 0
                            entry.copy(total = r.total, checked = doneAt,
                                newChapters = if (isFinished64(r.status)) 0 else fresh,
                                updated = r.updated.ifBlank { entry.updated },
                                status = r.status.ifBlank { entry.status },
                                category = r.category.ifBlank { entry.category },
                                wordCount = r.wordCount.ifBlank { entry.wordCount },
                                latestChapter = r.latestChapter.ifBlank { entry.latestChapter })
                        }
                        else -> entry.copy(checked = doneAt - 5L * 60L * 60L * 1000L)
                    }
                })
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { }
            finally { shelfChecking64 = false }
        }
    }""",
r"""    // [64v20][64v55] 书架更新检查:同书6小时节流,并发上限3,失败静默不假报,章数变多才标更新
    fun checkShelfUpdates64() {
        if (shelfChecking64 || shelfCheckJob64?.isActive == true) return // [64v55] 单飞不叠加
        val now = System.currentTimeMillis()
        if (shelf64.any { isFinished64(it.status) && it.newChapters > 0 }) {
            saveShelf64(shelf64.map {
                if (isFinished64(it.status)) it.copy(newChapters = 0) else it
            })
        }
        val due = shelf64.filter { !isFinished64(it.status) &&
            now - it.checked >= 6L * 60L * 60L * 1000L }
        if (due.isEmpty()) return
        val ownerScreen55 = screen // [64v55] 发起页身份,错误只回写发起页不污染当前页
        val ownerTab55 = tab
        val dueChecked55 = due.associate { it.url to it.checked } // [64v55] 书籍身份+版本快照
        shelfChecking64 = true
        val token55 = Any(); shelfCheckToken64 = token55
        shelfCheckJob64 = scope.launch {
            try {
                val sem = Semaphore(3)
                // [64v55] async建在withTimeout内的coroutineScope里:超时取消整批子协程、
                // fetch64/fetchComic64的invokeOnCompletion随之真断Call;withTimeout等取消
                // 真完成才返回,finally清状态时请求已真停,不报假停止不留僵尸
                val results = withTimeoutOrNull(120000L) {
                    coroutineScope {
                        due.map { entry ->
                            async {
                                sem.withPermit {
                                    try {
                                        val d = if (entry.kind == "comic")
                                            parseComicDetailBg64(fetchComic64(entry.url), entry.url)
                                            else parseDetailBg64(fetch64(entry.url))
                                        ensureActive()
                                        if (adultDetail64(d)) ShelfCheck64(entry.url, 0, true, true)
                                        else ShelfCheck64(entry.url, d.chapters.size, false, true,
                                            d.updated, d.status, d.category, d.wordCount,
                                            d.latestChapter)
                                    } catch (e: CancellationException) { throw e }
                                    catch (e: Exception) { ShelfCheck64(entry.url, 0, false, false) }
                                }
                            }
                        }.awaitAll()
                    }
                }
                ensureActive()
                if (results == null) { // [64v55] 超时已真取消整批,不写半成品
                    if (screen == ownerScreen55 && tab == ownerTab55)
                        error = "书架更新检查超时（120秒），已停止，下次打开再查"
                    return@launch
                }
                val byUrl = results.associateBy { it.url }
                val doneAt = System.currentTimeMillis()
                saveShelf64(shelf64.mapNotNull { entry ->
                    val r = byUrl[entry.url] ?: return@mapNotNull entry
                    // [64v55] 检查期间被移除重加/checked已变的书不回写旧结果
                    if (dueChecked55[entry.url] != entry.checked) return@mapNotNull entry
                    when {
                        r.adult -> null
                        r.ok -> {
                            val baseline = entry.total - entry.newChapters
                            val fresh = if (baseline > 0) (r.total - baseline).coerceAtLeast(0) else 0
                            entry.copy(total = r.total, checked = doneAt,
                                newChapters = if (isFinished64(r.status)) 0 else fresh,
                                updated = r.updated.ifBlank { entry.updated },
                                status = r.status.ifBlank { entry.status },
                                category = r.category.ifBlank { entry.category },
                                wordCount = r.wordCount.ifBlank { entry.wordCount },
                                latestChapter = r.latestChapter.ifBlank { entry.latestChapter })
                        }
                        else -> entry.copy(checked = doneAt - 5L * 60L * 60L * 1000L)
                    }
                })
            } catch (e: CancellationException) { throw e }
            catch (e: Exception) { }
            finally {
                if (shelfCheckToken64 === token55) { // [64v55] 只清自己,状态报真实
                    shelfCheckToken64 = null; shelfCheckJob64 = null
                    shelfChecking64 = false
                }
            }
        }
    }""")

# 2) 预载20s整链封顶:单页抓取解析钳进剩余时长,超时真断Call
rep(r"""            val deadline39 = System.currentTimeMillis() + 20000L // [64v39] 预载20秒封顶不拖当前章
            while (u != null && seen.add(u)) {
                if (System.currentTimeMillis() > deadline39) return
                if (currentBookUrl != owner54 || detail !== d) return
                val (t, nx) = parseContentBg64(fetch64(u))
                currentCoroutineContext().ensureActive()
                if (currentBookUrl != owner54 || detail !== d ||
                    chapterCacheBook64 != owner54) return
                if (adultContent64(t)) return
                if (t.isNotBlank()) pre = if (pre.isEmpty()) t else pre + "\n\n" + t
                u = nx
                if (seen.size >= 30) break
            }""",
r"""            val deadline55 = System.currentTimeMillis() + 20000L // [64v55] 预载整链20秒真封顶
            while (u != null && seen.add(u)) {
                val remain55 = deadline55 - System.currentTimeMillis()
                if (remain55 <= 0L) return
                if (currentBookUrl != owner54 || detail !== d) return
                val pageUrl55 = u
                // [64v55] 单页抓取+解析钳进剩余时长:超时取消子协程真断Call,整链不超20秒
                // 超时链:单请求connect8s/read12s/callTimeout20s,剩余<20s时以剩余为准
                val page55 = withTimeoutOrNull(remain55) {
                    parseContentBg64(fetch64(pageUrl55))
                } ?: return
                val (t, nx) = page55
                currentCoroutineContext().ensureActive()
                if (currentBookUrl != owner54 || detail !== d ||
                    chapterCacheBook64 != owner54) return
                if (adultContent64(t)) return
                if (t.isNotBlank()) pre = if (pre.isEmpty()) t else pre + "\n\n" + t
                u = nx
                if (seen.size >= 30) break
            }
""")

# 4a) 听书getJson真断Call+8MB流式上限(入口已撤不恢复)
rep(r"""    private fun getJson64(url: String): JSONObject {
        val req = Request.Builder().url(url)
            .header("User-Agent", "HarBox/64v36 (LibriVox audiobook)").build()
        http64.newCall(req).execute().use { resp ->
            if (!resp.isSuccessful) throw Exception("HTTP " + resp.code)
            return JSONObject(resp.body?.string() ?: throw Exception("空响应"))
        }
    }""",
r"""    private suspend fun getJson64(url: String): JSONObject =
        withContext(Dispatchers.IO) { // [64v55] 听书fetch真断Call+响应体上限
            val req = Request.Builder().url(url)
                .header("User-Agent", "HarBox/64v36 (LibriVox audiobook)").build()
            val call55 = http64.newCall(req)
            currentCoroutineContext()[Job]?.invokeOnCompletion {
                if (it is CancellationException) call55.cancel() // [64v55] 取消真断
            }
            call55.execute().use { resp ->
                if (!resp.isSuccessful) throw Exception("HTTP " + resp.code)
                val b55 = resp.body ?: throw Exception("空响应")
                if (b55.contentLength() > 8_000_000L)
                    throw Exception("听书数据过大，已拦截")
                val out55 = java.io.ByteArrayOutputStream()
                b55.byteStream().use { input55 ->
                    val buf55 = ByteArray(8192)
                    var total55 = 0
                    while (true) {
                        val n55 = input55.read(buf55)
                        if (n55 < 0) break
                        total55 += n55
                        if (total55 > 8_000_000) // [64v55] 边读边计数超限即断
                            throw Exception("听书数据过大，已拦截")
                        out55.write(buf55, 0, n55)
                    }
                }
                JSONObject(String(out55.toByteArray(), Charsets.UTF_8))
            }
        }""")

# 4b) 听书列表整链60s封顶+不吞CancellationException
rep(r"""    override suspend fun list(): Pair<List<AudioBook64>, Int> = coroutineScope {
        val sem = Semaphore(4)
        val results = seedIds64.map { id -> async(Dispatchers.IO) {
            sem.withPermit { try {
                val books = getJson64("https://librivox.org/api/feed/audiobooks/?id=" + id +
                    "&format=json&coverart=1").optJSONArray("books")
                books?.optJSONObject(0)?.let { parseBook64(it, false) }
            } catch (e: Exception) { null } }
        } }.awaitAll()
        Pair(results.filterNotNull(), results.count { it == null })
    }""",
r"""    override suspend fun list(): Pair<List<AudioBook64>, Int> = coroutineScope {
        // [64v55] 整链60秒封顶:28本并发4单请求callTimeout20s最坏约140s,超时真取消未完成
        val sem = Semaphore(4)
        val deferreds55 = seedIds64.map { id -> async(Dispatchers.IO) {
            sem.withPermit { try {
                val books = getJson64("https://librivox.org/api/feed/audiobooks/?id=" + id +
                    "&format=json&coverart=1").optJSONArray("books")
                books?.optJSONObject(0)?.let { parseBook64(it, false) }
            } catch (e: CancellationException) { throw e } // [64v55] 不吞取消
            catch (e: Exception) { null } }
        } }
        val all55 = withTimeoutOrNull(60000L) { deferreds55.awaitAll() }
        val results = if (all55 != null) all55 else {
            deferreds55.forEach { it.cancel() } // [64v55] 超时真取消,join等Call真断
            deferreds55.forEach { it.join() }
            deferreds55.map { d55 ->
                if (d55.isCompleted && !d55.isCancelled)
                    try { d55.await() } catch (e: CancellationException) { throw e }
                    catch (e: Exception) { null }
                else null
            }
        }
        Pair(results.filterNotNull(), results.count { it == null })
    }""")

# 4c) stopAudio真取消听书job
rep(r"""    fun stopAudio64() {
        saveAudioProgress64()
        audioPlayer64?.let { it.pause(); it.release() }
        audioPlayer64 = null; audioPlaying64 = false; audioPendingSeek64 = -1L
    }""",
r"""    fun stopAudio64() {
        saveAudioProgress64()
        audioJob64?.cancel() // [64v55] 离开/切分段真取消听书请求,不留旧回写
        audioJob64 = null; audioJobToken64 = null; audioLoading64 = false
        audioPlayer64?.let { it.pause(); it.release() }
        audioPlayer64 = null; audioPlaying64 = false; audioPendingSeek64 = -1L
    }""")

# 4d) 听书列表job管理防旧回写+不吞取消
rep(r"""    fun loadAudioList64() {
        if (audioLoading64) return
        audioLoading64 = true; audioError64 = null
        scope.launch {
            try {
                val (list, fails) = LibriVoxSource64.list()
                audioBooks64 = list; audioFailCount64 = fails
                if (list.isEmpty()) audioError64 = "书目加载失败，检查网络后重试"
            } catch (e: Exception) {
                if (audioBooks64.isEmpty()) audioError64 = "书目加载失败：" + (e.message ?: "网络错误")
            }
            audioLoading64 = false
        }
    }""",
r"""    fun loadAudioList64() {
        if (audioLoading64 || audioJob64?.isActive == true) return // [64v55] 单飞
        audioLoading64 = true; audioError64 = null
        val token55 = Any(); audioJobToken64 = token55 // [64v55] job身份防旧回写
        audioJob64 = scope.launch {
            try {
                val (list, fails) = LibriVoxSource64.list()
                if (audioJobToken64 !== token55 || !isActive) return@launch
                audioBooks64 = list; audioFailCount64 = fails
                if (list.isEmpty()) audioError64 = "书目加载失败，检查网络后重试"
            } catch (e: CancellationException) { throw e } // [64v55] 不吞取消
            catch (e: Exception) {
                if (audioJobToken64 === token55 && audioBooks64.isEmpty())
                    audioError64 = "书目加载失败：" + (e.message ?: "网络错误")
            } finally {
                if (audioJobToken64 === token55) { // [64v55] 只清自己
                    audioJobToken64 = null; audioJob64 = null; audioLoading64 = false
                }
            }
        }
    }""")

# 4e) 听书详情job管理+页面书籍身份+不吞取消
rep(r"""    fun openAudioBook64(book: AudioBook64) {
        stopAudio64(); audioDetail64 = null; audioChapter64 = -1
        audioError64 = null; audioLoading64 = true; screen = "audioDetail"
        scope.launch {
            try {
                val full = LibriVoxSource64.detail(book.id)
                audioDetail64 = full
                val savedCh = prefInt42(prefs, "audioChapter:" + full.id, 0)
                audioChapter64 = savedCh.coerceIn(0, full.chapters.lastIndex)
                audioPos64 = prefLong42(prefs, "audioPos:" + full.id, 0L).coerceAtLeast(0)
                audioDur64 = full.chapters[audioChapter64].seconds * 1000
                if (audioDur64 > 0 && audioPos64 >= audioDur64 - 3000) audioPos64 = 0L
            } catch (e: Exception) {
                audioError64 = "详情加载失败：" + (e.message ?: "网络错误")
            }
            audioLoading64 = false
        }
    }""",
r"""    fun openAudioBook64(book: AudioBook64) {
        stopAudio64(); audioDetail64 = null; audioChapter64 = -1
        audioError64 = null; audioLoading64 = true; screen = "audioDetail"
        val token55 = Any(); audioJobToken64 = token55 // [64v55] job身份防旧回写
        val reqId55 = book.id // [64v55] 书籍身份快照
        audioJob64 = scope.launch {
            try {
                val full = LibriVoxSource64.detail(reqId55)
                if (audioJobToken64 !== token55 || !isActive ||
                    screen != "audioDetail") return@launch // [64v55] 旧请求不回写新页
                audioDetail64 = full
                val savedCh = prefInt42(prefs, "audioChapter:" + full.id, 0)
                audioChapter64 = savedCh.coerceIn(0, full.chapters.lastIndex)
                audioPos64 = prefLong42(prefs, "audioPos:" + full.id, 0L).coerceAtLeast(0)
                audioDur64 = full.chapters[audioChapter64].seconds * 1000
                if (audioDur64 > 0 && audioPos64 >= audioDur64 - 3000) audioPos64 = 0L
            } catch (e: CancellationException) { throw e } // [64v55] 不吞取消
            catch (e: Exception) {
                if (audioJobToken64 === token55 && screen == "audioDetail")
                    audioError64 = "详情加载失败：" + (e.message ?: "网络错误")
            } finally {
                if (audioJobToken64 === token55) { // [64v55] 只清自己
                    audioJobToken64 = null; audioJob64 = null; audioLoading64 = false
                }
            }
        }
    }""")

# 页眉版本 v54->v55 保留双标记
rep('" · v54", // [64v44][64v49][64v50][64v51][64v52][64v53][64v54]',
    '" · v55", // [64v44][64v49][64v50][64v51][64v52][64v53][64v54][64v55]')

# 包头标记
rep("[64v53][64v54]\n", "[64v53][64v54][64v55]\n")
p.write_text(s, encoding="utf-8", newline="\n")
print("[64v55] OK")
PY64V55

# ---- 64v56 批3成人+性能:正文整章弱词重复计数/书内搜索划线append移后台/双击不闪栏/漫画捏合互斥/分页同源快照 ----
python3 << 'PY64V56'
import pathlib, sys
def die(m): print("[64v56] FAIL:", m, file=sys.stderr); sys.exit(1)
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not p.exists(): die("缺失ReadingHomeActivity")
s = p.read_text(encoding="utf-8")
if "[64v56]" in s:
    print("[64v56] 已应用，跳过"); sys.exit(0)
def rep(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die("锚点计数 %d != %d: %s" % (s.count(old), cnt, old[:70]))
    s = s.replace(old, new, cnt)

# 0) 状态:搜索job/令牌,漫画捏合时刻,分页单击时刻
rep(r"""    var novelSearchMsg64 by remember { mutableStateOf("") }""",
r"""    var novelSearchMsg64 by remember { mutableStateOf("") }
    var novelSearchJob64 by remember { mutableStateOf<Job?>(null) } // [64v56] 书内搜索job可取消
    var novelSearchToken64 by remember { mutableStateOf<Any?>(null) } // [64v56] 搜索身份防旧回写
    var comicPinchAt64 by remember { mutableStateOf(0L) } // [64v56] 最近捏合时刻,翻页互斥
    var lastBarToggleAt64 by remember { mutableStateOf(0L) } // [64v56] 分页单击时刻防双击闪栏""")

# 0b) 分页快照/append裁剪结果类型
rep(r"""private data class NovelPageSeg64(val para: Int, val text: String, val title: Boolean)""",
r"""private data class NovelPageSeg64(val para: Int, val text: String, val title: Boolean)
// [64v56] 页表与段表/章表/书籍同源快照,重算期旧页表不与新章表混用
private data class NovelPagesSnap64(val pages: List<List<NovelPageSeg64>>,
    val paras: List<String>, val starts: List<Pair<Int, Int>>, val bookUrl: String)
private data class AppendTrim56(val content: String,
    val starts: List<Pair<Int, Int>>, val base: Int, val cut: Int) // [64v56]""")

# 1) 成人正文:弱词参与+同词重复计数(每词封顶3防通用词误杀)+组合阈值,只收紧
rep(r"""private fun adultContent64(text: String): Boolean {
    val n = normAdult64(text)
    return AdultExplicitNorm64.count { n.contains(it) } >= 1 ||
        AdultStrongNorm64.count { n.contains(it) } >= 3 // [64v42] 成人线:正文阈值收紧
}""",
r"""// [64v56] 词频计数:同词重复计分但每词封顶,防"成年人"等通用强词重复误杀正常章
private fun adultOcc64(n: String, words: List<String>, cap: Int): Pair<Int, Int> {
    var kinds56 = 0; var score56 = 0
    for (w56 in words) {
        if (w56.isEmpty()) continue
        var at56 = n.indexOf(w56); var c56 = 0
        while (at56 >= 0 && c56 < cap) {
            c56++; at56 = n.indexOf(w56, at56 + w56.length)
        }
        if (c56 > 0) { kinds56++; score56 += c56 }
    }
    return kinds56 to score56
}
private fun adultContent64(text: String): Boolean {
    val n = normAdult64(text)
    if (AdultExplicitNorm64.any { n.contains(it) }) return true // [64v42] 露骨词1个即拦不变
    val (strongKinds56, strongScore56) = adultOcc64(n, AdultStrongNorm64, 3)
    if (strongKinds56 >= 3 || strongScore56 >= 5) return true // [64v56] 强词3种不变/重复累计5分新拦
    val (weakKinds56, weakScore56) = adultOcc64(n, AdultWeakNorm64, 3)
    // [64v56] 弱词参与:强2+弱9/强1+弱21(至少8种)/纯弱36(至少14种)才拦,总裁言情弱词群不误杀
    return (strongScore56 >= 2 && weakScore56 >= 9) ||
        (strongScore56 >= 1 && weakScore56 >= 21 && weakKinds56 >= 8) ||
        (weakScore56 >= 36 && weakKinds56 >= 14)
}""")

# 1b) 预载整章合并判定(防拆页绕过),判定移后台
rep(r"""                if (adultContent64(t)) return
                if (t.isNotBlank()) pre = if (pre.isEmpty()) t else pre + "\n\n" + t""",
r"""                val merged56 = if (t.isBlank()) pre // [64v56] 整章合并判定防拆页绕过
                    else if (pre.isEmpty()) t else pre + "\n\n" + t
                if (withContext(Dispatchers.Default) {
                        adultContent64(merged56) }) return
                pre = merged56""")

# 1c) 缓存整章判定移后台
rep(r"""                if (cached != null && adultContent64(cached)) {""",
r"""                if (cached != null && withContext(Dispatchers.Default) {
                        adultContent64(cached) }) { // [64v56] 整章判定后台算""")

# 1d) 正文逐页改整章合并判定,判定通过前不显示新页
rep(r"""                        val (text, next) = parseContentBg64(fetch64(url))
                        ensureActive()
                        if (adultContent64(text)) error("内容已被拦截")
                        if (text.isNotBlank()) {
                            full = if (full.isEmpty()) text else full + "\n\n" + text""",
r"""                        val (text, next) = parseContentBg64(fetch64(url))
                        ensureActive()
                        val merged56 = if (text.isBlank()) full // [64v56] 整章合并判定防拆页
                            else if (full.isEmpty()) text else full + "\n\n" + text
                        if (withContext(Dispatchers.Default) {
                                adultContent64(merged56) }) error("内容已被拦截")
                        if (text.isNotBlank()) {
                            full = merged56""")

# 1e) 尾部重试整章合并判定,被拦页不追加
rep(r"""                    val (text, next) = parseContentBg64(fetch64(url))
                    ensureActive()
                    if (adultContent64(text)) { blockedTail64 = true; break }
                    if (text.isNotBlank()) {
                        content = content + "\n\n" + text
                        chapterText64 = if (chapterText64.isEmpty()) text
                            else chapterText64 + "\n\n" + text
                    }""",
r"""                    val (text, next) = parseContentBg64(fetch64(url))
                    ensureActive()
                    val merged56 = if (text.isBlank()) chapterText64 // [64v56] 整章合并
                        else if (chapterText64.isEmpty()) text
                        else chapterText64 + "\n\n" + text
                    if (withContext(Dispatchers.Default) {
                            adultContent64(merged56) }) {
                        blockedTail64 = true; break
                    }
                    if (text.isNotBlank()) {
                        content = content + "\n\n" + text
                        chapterText64 = merged56
                    }""")

# 2) append裁剪移后台:同步只登记章身份,split/join在job内Default算
rep(r"""        } else {
            // [64v40][64v54] 超12万字丢最早章;分隔段一起丢防首段错位一段
            var dropped54 = 0
            while (content.length > 120000 && chapterStarts64.size > 2) {
                val dropParas64 = chapterStarts64[1].second
                if (dropParas64 <= 0) break
                val allParas54 = content.split("\n\n").filter { it.isNotBlank() }
                if (dropParas64 >= allParas54.size) break
                val sep54 = if (allParas54.getOrNull(dropParas64)
                    ?.startsWith("◆ ") == true) 1 else 0
                val cut54 = dropParas64 + sep54
                val keptParas64 = allParas54.drop(cut54)
                if (keptParas64.isEmpty()) break
                content = keptParas64.joinToString("\n\n")
                chapterStarts64 = chapterStarts64.drop(1)
                    .map { it.first to (it.second - cut54).coerceAtLeast(0) }
                dropped54 += cut54
            }
            if (dropped54 > 0) readerState.requestScrollToItem(
                (readerState.firstVisibleItemIndex - dropped54).coerceAtLeast(0))
            appendBaseParas64 = content.split("\n\n").filter { it.isNotBlank() }.size
            chapterIdx = idx; chapterTitle = ch.first; chapterText64 = ""
            chapterStarts64 = chapterStarts64 + (idx to appendBaseParas64)
        }""",
r"""        } else {
            // [64v56] append裁剪移后台:同步只登记章身份,split/join在job内Default算完应用
            chapterIdx = idx; chapterTitle = ch.first; chapterText64 = ""
        }""")

rep(r"""        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                val cached = if (chapterCacheBook64 == owner54 &&""",
r"""        job?.cancel(); loadingMore = false
        job = scope.launch {
            try {
                if (append) { // [64v56] 超12万字丢最早章(分隔段一起丢),后台单次split
                    val trim56 = withContext(Dispatchers.Default) {
                        val all56 = prevContent64.split("\n\n")
                            .filter { it.isNotBlank() }
                        var starts56 = prevStarts64; var cut56 = 0
                        var remain56 = prevContent64.length
                        while (remain56 > 120000 && starts56.size > 2) {
                            val drop56 = starts56[1].second
                            if (drop56 <= 0 || drop56 >= all56.size - cut56) break
                            val sep56 = if (all56.getOrNull(cut56 + drop56)
                                ?.startsWith("◆ ") == true) 1 else 0
                            val thisCut56 = drop56 + sep56
                            if (all56.size - cut56 - thisCut56 <= 0) break
                            remain56 -= all56.subList(cut56, cut56 + thisCut56)
                                .sumOf { it.length + 2 }
                            cut56 += thisCut56
                            starts56 = starts56.drop(1).map {
                                it.first to (it.second - thisCut56).coerceAtLeast(0) }
                        }
                        val base56 = all56.size - cut56
                        AppendTrim56(
                            if (cut56 > 0) all56.drop(cut56).joinToString("\n\n")
                                else prevContent64,
                            starts56 + (idx to base56), base56, cut56)
                    }
                    ensureActive()
                    content = trim56.content; chapterStarts64 = trim56.starts
                    appendBaseParas64 = trim56.base
                    if (trim56.cut > 0) readerState.requestScrollToItem(
                        (readerState.firstVisibleItemIndex - trim56.cut)
                            .coerceAtLeast(0))
                }
                val cached = if (chapterCacheBook64 == owner54 &&""")

# 2b) 双击划线split移后台+内容身份校验
rep(r"""    fun addHighlight64(globalPara64: Int) {
        val d = detail ?: return
        val text64 = content.split("\n\n").filter { it.isNotBlank() }
            .getOrNull(globalPara64) ?: return
        if (text64.startsWith("◆ ")) return
        val entryIdx64 = chapterStarts64.indexOfLast { it.second <= globalPara64 }
        val entry64 = chapterStarts64.getOrNull(entryIdx64) ?: (chapterIdx to 0)
        val sep64 = if (entryIdx64 > 0) 1 else 0
        val rel64 = (globalPara64 - entry64.second - sep64).coerceAtLeast(0)
        val title64 = d.chapters.getOrNull(entry64.first)?.first ?: chapterTitle
        if (adultChapter64(title64) || readerBlocked64 != null) {
            highlightMsg64 = "该章已被拦截，不保存划线"; highlightOn64 = true; return
        }
        if (highlights64.any { it.chapter == entry64.first && it.para == rel64 }) {
            highlightMsg64 = "这一段已经划过了"; highlightOn64 = true; return
        }
        saveHighlights64(highlights64 + NovelHighlight64(entry64.first, rel64, 0,
            text64.length, safeLatest64(title64), text64.take(120),
            System.currentTimeMillis()))
        highlightMsg64 = "已划线，双击段落可再划" // [64v41]
    }""",
r"""    fun addHighlight64(globalPara64: Int) {
        val d = detail ?: return
        val content56 = content; val starts56 = chapterStarts64 // [64v56] 身份快照
        val book56 = currentBookUrl; val chapter56 = chapterIdx
        val titleNow56 = chapterTitle
        scope.launch { // [64v56] split全文移后台,主线程不卡
            val text64 = withContext(Dispatchers.Default) {
                content56.split("\n\n").filter { it.isNotBlank() }
                    .getOrNull(globalPara64) } ?: return@launch
            if (currentBookUrl != book56 || content !== content56 ||
                chapterStarts64 !== starts56) return@launch // [64v56] 内容已变不落错段
            if (text64.startsWith("◆ ")) return@launch
            val entryIdx64 = starts56.indexOfLast { it.second <= globalPara64 }
            val entry64 = starts56.getOrNull(entryIdx64) ?: (chapter56 to 0)
            val sep64 = if (entryIdx64 > 0) 1 else 0
            val rel64 = (globalPara64 - entry64.second - sep64).coerceAtLeast(0)
            val title64 = d.chapters.getOrNull(entry64.first)?.first ?: titleNow56
            if (adultChapter64(title64) || readerBlocked64 != null) {
                highlightMsg64 = "该章已被拦截，不保存划线"
                highlightOn64 = true; return@launch
            }
            if (highlights64.any { it.chapter == entry64.first && it.para == rel64 }) {
                highlightMsg64 = "这一段已经划过了"; highlightOn64 = true; return@launch
            }
            saveHighlights64(highlights64 + NovelHighlight64(entry64.first, rel64, 0,
                text64.length, safeLatest64(title64), text64.take(120),
                System.currentTimeMillis()))
            highlightMsg64 = "已划线，双击段落可再划" // [64v41]
        }
    }""")

# 2c) 书内搜索移后台+取消/竞态守卫+content单次split
rep(r"""    fun runNovelSearch64() {
        val q64 = novelSearchQuery64.trim()
        novelSearchHits64 = emptyList()
        if (q64.isEmpty()) { novelSearchMsg64 = "输入关键词搜索已缓存章节与章名"; return }
        if (adultQuery64(q64)) { novelSearchMsg64 = "搜索词已被拦截"; return }
        val d = detail ?: return
        val hits64 = ArrayList<NovelSearchHit64>()
        fun scan64(chapter: Int, title: String, paras64: List<String>) {
            if (adultChapter64(title)) return
            paras64.forEachIndexed { pi, p ->
                if (hits64.size >= 100) return
                val at64 = p.indexOf(q64)
                if (at64 >= 0) hits64.add(NovelSearchHit64(chapter, pi,
                    safeLatest64(title),
                    p.substring((at64 - 18).coerceAtLeast(0),
                        (at64 + q64.length + 30).coerceAtMost(p.length))))
            }
        }
        val loadedChapters64 = chapterStarts64.map { it.first }.toSet()
        chapterStarts64.forEachIndexed { i, entry64 ->
            val sep64 = if (i > 0) 1 else 0
            val end64 = chapterStarts64.getOrNull(i + 1)?.second
                ?: content.split("\n\n").filter { it.isNotBlank() }.size
            val slice64 = content.split("\n\n").filter { it.isNotBlank() }
                .drop(entry64.second + sep64).take((end64 - entry64.second - sep64)
                    .coerceAtLeast(0))
            scan64(entry64.first,
                d.chapters.getOrNull(entry64.first)?.first ?: "", slice64)
        }
        (if (chapterCacheBook64 == currentBookUrl) chapterCache64
            else emptyMap()).entries.sortedBy { it.key }
            .forEach { (idx64, text64) -> // [64v54] 书内搜索不扫别书缓存
            if (idx64 !in loadedChapters64) scan64(idx64,
                d.chapters.getOrNull(idx64)?.first ?: "",
                text64.split("\n\n").filter { it.isNotBlank() })
        }
        d.chapters.forEachIndexed { i, ch ->
            if (hits64.size < 100 && ch.first.contains(q64) && !adultChapter64(ch.first))
                hits64.add(NovelSearchHit64(i, 0, safeLatest64(ch.first), "章名命中"))
        }
        novelSearchHits64 = hits64
        novelSearchMsg64 = if (hits64.isEmpty())
            "已缓存章节与章名无命中；全书抓取搜索未做，未缓存章节搜不到"
            else "命中 " + hits64.size + " 处（已缓存章节+章名，全书抓取未做）"
    }""",
r"""    fun runNovelSearch64() {
        val q64 = novelSearchQuery64.trim()
        novelSearchJob64?.cancel() // [64v56] 新搜索取消旧搜索
        novelSearchToken64 = null; novelSearchHits64 = emptyList()
        if (q64.isEmpty()) { novelSearchMsg64 = "输入关键词搜索已缓存章节与章名"; return }
        if (adultQuery64(q64)) { novelSearchMsg64 = "搜索词已被拦截"; return }
        val d = detail ?: return
        val book56 = currentBookUrl; val content56 = content // [64v56] 输入快照
        val starts56 = chapterStarts64; val chapters56 = d.chapters
        val cache56 = if (chapterCacheBook64 == book56) chapterCache64
            else emptyMap()
        val token56 = Any(); novelSearchToken64 = token56
        novelSearchMsg64 = "搜索中…"
        novelSearchJob64 = scope.launch {
            try {
                val hits64 = withContext(Dispatchers.Default) { // [64v56] 后台扫描
                    val found56 = ArrayList<NovelSearchHit64>()
                    fun scan64(chapter: Int, title: String, paras64: List<String>) {
                        if (adultChapter64(title)) return
                        paras64.forEachIndexed { pi, p ->
                            if (found56.size >= 100) return
                            val at64 = p.indexOf(q64)
                            if (at64 >= 0) found56.add(NovelSearchHit64(chapter, pi,
                                safeLatest64(title),
                                p.substring((at64 - 18).coerceAtLeast(0),
                                    (at64 + q64.length + 30).coerceAtMost(p.length))))
                        }
                    }
                    val allParas56 = content56.split("\n\n") // [64v56] 全文只split一次
                        .filter { it.isNotBlank() }
                    val loaded56 = starts56.map { it.first }.toSet()
                    starts56.forEachIndexed { i, entry64 ->
                        currentCoroutineContext().ensureActive()
                        val sep64 = if (i > 0) 1 else 0
                        val end64 = starts56.getOrNull(i + 1)?.second
                            ?: allParas56.size
                        val slice64 = allParas56
                            .drop(entry64.second + sep64)
                            .take((end64 - entry64.second - sep64)
                                .coerceAtLeast(0))
                        scan64(entry64.first,
                            chapters56.getOrNull(entry64.first)?.first ?: "", slice64)
                    }
                    cache56.entries.sortedBy { it.key }
                        .forEach { (idx64, text64) -> // [64v54] 不扫别书缓存
                            currentCoroutineContext().ensureActive()
                            if (idx64 !in loaded56) scan64(idx64,
                                chapters56.getOrNull(idx64)?.first ?: "",
                                text64.split("\n\n").filter { it.isNotBlank() })
                        }
                    chapters56.forEachIndexed { i, ch ->
                        if (found56.size < 100 && ch.first.contains(q64) &&
                            !adultChapter64(ch.first))
                            found56.add(NovelSearchHit64(i, 0,
                                safeLatest64(ch.first), "章名命中"))
                    }
                    found56
                }
                if (novelSearchToken64 !== token56 || currentBookUrl != book56 ||
                    novelSearchQuery64.trim() != q64) return@launch // [64v56] 旧结果不回写
                novelSearchHits64 = hits64
                novelSearchMsg64 = if (hits64.isEmpty())
                    "已缓存章节与章名无命中；全书抓取搜索未做，未缓存章节搜不到"
                    else "命中 " + hits64.size + " 处（已缓存章节+章名，全书抓取未做）"
            } catch (e: CancellationException) { throw e }
            finally {
                if (novelSearchToken64 === token56) {
                    novelSearchToken64 = null; novelSearchJob64 = null
                }
            }
        }
    }""")

# 2d) 换书取消搜索
rep(r"""        novelSearchHits64 = emptyList(); novelSearchMsg64 = ""
    }""",
r"""        novelSearchJob64?.cancel() // [64v56] 换书取消旧搜索
        novelSearchToken64 = null
        novelSearchHits64 = emptyList(); novelSearchMsg64 = ""
    }""")

# 3) 滚动模式双击不闪栏:400ms内近距离第二击不重复弹收,单击零延迟
rep(r"""private suspend fun PointerInputScope.observeTap64(onTap: () -> Unit) { // [64v54] 查消费防点按钮误弹栏
    val slopPx64 = viewConfiguration.touchSlop""",
r"""private suspend fun PointerInputScope.observeTap64(onTap: () -> Unit) { // [64v54] 查消费防点按钮误弹栏
    val slopPx64 = viewConfiguration.touchSlop
    var lastTapAt56 = 0L; var lastTapX56 = -9999f; var lastTapY56 = -9999f // [64v56]""")
rep(r"""                if (ch64 == null || !ch64.pressed) {
                    if (ok64 && ch64 != null &&
                        ch64.uptimeMillis - down64.uptimeMillis <= 400L) onTap()
                    done64 = true""",
r"""                if (ch64 == null || !ch64.pressed) {
                    if (ok64 && ch64 != null &&
                        ch64.uptimeMillis - down64.uptimeMillis <= 400L) {
                        // [64v56] 双击第二击不重复弹收工具栏,单击不延迟
                        val dx56 = ch64.position.x - lastTapX56
                        val dy56 = ch64.position.y - lastTapY56
                        val double56 = ch64.uptimeMillis - lastTapAt56 <= 400L &&
                            dx56 * dx56 + dy56 * dy56 <=
                                (slopPx64 * 6f) * (slopPx64 * 6f)
                        if (!double56) onTap()
                        lastTapAt56 = ch64.uptimeMillis
                        lastTapX56 = ch64.position.x; lastTapY56 = ch64.position.y
                    }
                    done64 = true""")

# 3b) 分页模式双击不闪栏:400ms内第二击不重复弹收
rep(r"""                            detectTapGestures(onTap = {
                                if (tocOn || setOn || bookmarkOn64 || novelSearchOn64 || highlightOn64)
                                    return@detectTapGestures
                                barsOn = !barsOn
                            })""",
r"""                            detectTapGestures(onTap = {
                                if (tocOn || setOn || bookmarkOn64 || novelSearchOn64 || highlightOn64)
                                    return@detectTapGestures
                                val now56 = System.currentTimeMillis() // [64v56]
                                if (now56 - lastBarToggleAt64 > 400L) barsOn = !barsOn
                                lastBarToggleAt64 = now56 // [64v56] 双击第二击不闪栏
                            })""")

# 4) 漫画捏合互斥:捏合时刻登记,放大/捏合后350ms内不翻页不弹栏
rep(r"""    val comicTransformState64 = rememberTransformableState { zoomChange, panChange, _ ->
        val newScale64 = (comicScale64 * zoomChange).coerceIn(1f, 4f)""",
r"""    val comicTransformState64 = rememberTransformableState { zoomChange, panChange, _ ->
        if (zoomChange != 1f) comicPinchAt64 = System.currentTimeMillis() // [64v56] 捏合登记
        val newScale64 = (comicScale64 * zoomChange).coerceIn(1f, 4f)""")
rep(r"""                                onDoubleTap = { offset ->
                                    if (comicSetOn64 || comicTocOn64) return@detectTapGestures""",
r"""                                onDoubleTap = { offset ->
                                    if (comicSetOn64 || comicTocOn64) return@detectTapGestures
                                    if (System.currentTimeMillis() - comicPinchAt64 <
                                        350L) return@detectTapGestures // [64v56] 捏合后不误触""")
rep(r"""                                onTap = { // [64v50] 单击只弹收工具栏不翻页
                                    if (comicSetOn64 || comicTocOn64) return@detectTapGestures
                                    comicBarsOn64 = !comicBarsOn64
                                })""",
r"""                                onTap = { // [64v50] 单击只弹收工具栏不翻页
                                    if (comicSetOn64 || comicTocOn64) return@detectTapGestures
                                    if (System.currentTimeMillis() - comicPinchAt64 <
                                        350L) return@detectTapGestures // [64v56] 捏合后不误触
                                    comicBarsOn64 = !comicBarsOn64
                                })""")
rep(r"""                                    val dir64 = when {
                                        comicSetOn64 || comicTocOn64 -> 0""",
r"""                                    val dir64 = when {
                                        comicSetOn64 || comicTocOn64 -> 0
                                        comicScale64 > 1.01f -> 0 // [64v56] 放大不翻页
                                        System.currentTimeMillis() - comicPinchAt64 <
                                            350L -> 0 // [64v56] 捏合后不误翻""")
rep(r"""                            ) { change, dragAmount ->
                                change.consume(); comicDragX64 += dragAmount
                            }""",
r"""                            ) { change, dragAmount ->
                                change.consume()
                                // [64v56] 放大/捏合中横滑不积翻页位移
                                if (comicScale64 > 1.01f ||
                                    System.currentTimeMillis() - comicPinchAt64 < 350L)
                                    comicDragX64 = 0f
                                else comicDragX64 += dragAmount
                            }""")

# 5) 分页同源快照:重算期旧页表作废,落盘校验章身份
rep(r"""    // [64v40] 分页仅分页模式计算且移后台,滚动模式零测量;算完前空表,定位effect等非空
    val novelPages64 by produceState<List<List<NovelPageSeg64>>>(
        emptyList(), paras, fontSp, lineIdx, paraGapIdx64, indent64,
        justify64, fontIdx64, wideMargin, novelConfig64.screenWidthDp,
        novelConfig64.screenHeightDp, novelPaged64, novelPageBox64,
        novelDensity64.fontScale, chapterTitle) { // [64v54] 实测尺寸重排
        if (!novelPaged64) { value = emptyList(); return@produceState }""",
r"""    // [64v40] 分页仅分页模式计算且移后台,滚动模式零测量;算完前空表,定位effect等非空
    // [64v56] 页表带段表/章表/书籍快照,任一变化旧页表立即作废防混用落错章
    val novelPagesSnap64 by produceState<NovelPagesSnap64?>(
        null, paras, chapterStarts64, currentBookUrl, fontSp, lineIdx,
        paraGapIdx64, indent64, justify64, fontIdx64, wideMargin,
        novelConfig64.screenWidthDp, novelConfig64.screenHeightDp,
        novelPaged64, novelPageBox64, novelDensity64.fontScale,
        chapterTitle) { // [64v54] 实测尺寸重排
        if (!novelPaged64) { value = null; return@produceState }
        val paras56 = paras; val starts56 = chapterStarts64
        val book56 = currentBookUrl // [64v56] 同源快照""")
rep(r"""        value = withContext(Dispatchers.Default) {
            paginateNovel64(paras, novelMeasurer64, widthPx64, heightPx64, fontSp,
                novelLineMult64, gapPx64, indent64, justify64, novelFontFamily64,
                firstHeight54)
        }
    }""",
r"""        val pages56 = withContext(Dispatchers.Default) {
            paginateNovel64(paras56, novelMeasurer64, widthPx64, heightPx64, fontSp,
                novelLineMult64, gapPx64, indent64, justify64, novelFontFamily64,
                firstHeight54)
        }
        value = NovelPagesSnap64(pages56, paras56, starts56, book56) // [64v56]
    }
    val novelPages64 = novelPagesSnap64?.takeIf { // [64v56] 快照不一致旧页表作废
        it.paras === paras && it.starts == chapterStarts64 &&
            it.bookUrl == currentBookUrl }?.pages ?: emptyList()""")
rep(r"""    // [64v33] 分页位置落盘:按页首段映射可见章与章内段
    LaunchedEffect(novelPage64, novelPages64, screen, novelPaged64, loading) {
        if (screen == "reader" && novelPaged64 && !loading &&
            novelPages64.isNotEmpty() && currentBookUrl.isNotEmpty() && chapterIdx >= 0) {
            val posPara64 = novelPageFirstPara64
            val visIdx64 = chapterStarts64.indexOfLast { it.second <= posPara64 }
            val visible64 = chapterStarts64.getOrNull(visIdx64) ?: (chapterIdx to 0)
            val sep64 = if (visIdx64 > 0) 1 else 0
            val rel64 = (posPara64 - visible64.second - sep64).coerceAtLeast(0)
            savedChapterIdx64 = visible64.first; savedPos64 = rel64
            prefs.edit().putInt("chapter:" + currentBookUrl, visible64.first)
                .putInt("pos:" + currentBookUrl, rel64)
                .putLong("time:" + currentBookUrl, System.currentTimeMillis()).apply()
        }
    }""",
r"""    // [64v33] 分页位置落盘:按页首段映射可见章与章内段
    LaunchedEffect(novelPage64, novelPages64, novelPagesSnap64, screen,
        novelPaged64, loading) { // [64v56] 落盘校验同源快照章身份
        if (screen != "reader" || !novelPaged64 || loading ||
            novelPages64.isEmpty() || chapterIdx < 0) return@LaunchedEffect
        val snap56 = novelPagesSnap64 ?: return@LaunchedEffect
        if (snap56.paras !== paras || snap56.starts != chapterStarts64 ||
            snap56.bookUrl != currentBookUrl || snap56.bookUrl.isEmpty())
            return@LaunchedEffect // [64v56] 重算期不落盘防写错章
        val posPara64 = novelPageFirstPara64
        if (posPara64 !in snap56.paras.indices) return@LaunchedEffect
        val visIdx64 = snap56.starts.indexOfLast { it.second <= posPara64 }
        val visible64 = snap56.starts.getOrNull(visIdx64)
            ?: return@LaunchedEffect // [64v56] 章身份必须来自同一快照
        val sep64 = if (visIdx64 > 0) 1 else 0
        val rel64 = (posPara64 - visible64.second - sep64).coerceAtLeast(0)
        savedChapterIdx64 = visible64.first; savedPos64 = rel64
        prefs.edit().putInt("chapter:" + snap56.bookUrl, visible64.first)
            .putInt("pos:" + snap56.bookUrl, rel64)
            .putLong("time:" + snap56.bookUrl, System.currentTimeMillis()).apply()
    }""")

# 页眉版本 v55->v56 保留双标记
rep('" · v55", // [64v44][64v49][64v50][64v51][64v52][64v53][64v54][64v55]',
    '" · v56", // [64v44][64v49][64v50][64v51][64v52][64v53][64v54][64v55][64v56]')

# 包头标记
rep("[64v54][64v55]\n", "[64v54][64v55][64v56]\n")
p.write_text(s, encoding="utf-8", newline="\n")
print("[64v56] OK")
PY64V56

# ---- 64v57 批4 UI/P2:触摸热区48视觉不变/设置卡矮屏限高速度横滑/拖动条真拖关闭/移出删除确认/继续卡分kind钳进度/目录滚对端网格key封面占位/无障碍语义/P2小修 ----
python3 << 'PY64V57'
import pathlib, sys, re
def die(m): print("[64v57] FAIL:", m, file=sys.stderr); sys.exit(1)
p = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not p.exists(): die("缺失ReadingHomeActivity")
s = p.read_text(encoding="utf-8")
if "[64v57]" in s:
    print("[64v57] 已应用，跳过"); sys.exit(0)
def rep(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die("锚点计数 %d != %d: %s" % (s.count(old), cnt, old[:70]))
    s = s.replace(old, new, cnt)

# 0) import:横滑/内缩背景/语义/封面占位色
rep("import androidx.compose.foundation.verticalScroll\n",
    "import androidx.compose.foundation.verticalScroll\n"
    "import androidx.compose.foundation.horizontalScroll // [64v57] 速度行窄屏横滑\n")
rep("import androidx.compose.ui.draw.clip\n",
    "import androidx.compose.ui.draw.clip\n"
    "import androidx.compose.ui.draw.drawBehind // [64v57] 热区48视觉内缩\n"
    "import androidx.compose.ui.graphics.painter.ColorPainter // [64v57] 封面失败占位\n"
    "import androidx.compose.ui.semantics.LiveRegionMode // [64v57]\n"
    "import androidx.compose.ui.semantics.contentDescription // [64v57]\n"
    "import androidx.compose.ui.semantics.liveRegion // [64v57]\n"
    "import androidx.compose.ui.semantics.selected // [64v57]\n"
    "import androidx.compose.ui.semantics.semantics // [64v57]\n"
    "import androidx.compose.ui.semantics.stateDescription // [64v57]\n")

# 0b) 内缩背景:布局48热区,背景只画中间visual高,视觉不撑
rep('private val ReadingCatChipHeight64 = ReadingBaseSpacing64 * 8 // [64v53] 分类小胶囊高32\n',
    'private val ReadingCatChipHeight64 = ReadingBaseSpacing64 * 8 // [64v53] 分类小胶囊高32\n'
    '// [64v57] 热区扩到48但视觉保持visual高:背景/边框内缩绘制,点击面为全高\n'
    'private fun Modifier.chipTouch57(fill: Color, line: Color,\n'
    '    visual: androidx.compose.ui.unit.Dp): Modifier = drawBehind {\n'
    '    val h57 = visual.toPx().coerceAtMost(size.height)\n'
    '    val top57 = (size.height - h57) / 2f\n'
    '    drawRoundRect(color = fill,\n'
    '        topLeft = androidx.compose.ui.geometry.Offset(0f, top57),\n'
    '        size = androidx.compose.ui.geometry.Size(size.width, h57),\n'
    '        cornerRadius = androidx.compose.ui.geometry.CornerRadius(h57 / 2f))\n'
    '    if (line != Color.Transparent) drawRoundRect(color = line,\n'
    '        topLeft = androidx.compose.ui.geometry.Offset(0f, top57),\n'
    '        size = androidx.compose.ui.geometry.Size(size.width, h57),\n'
    '        cornerRadius = androidx.compose.ui.geometry.CornerRadius(h57 / 2f),\n'
    '        style = androidx.compose.ui.graphics.drawscope.Stroke(\n'
    '            (ReadingBaseSpacing64 / 4).toPx()))\n'
    '}\n')

# 0c) 确认状态:详情移出/网格移出/历史删除
rep('    var clearHistoryAsk64 by remember { mutableStateOf(false) } // [64v20] 清空历史二次确认\n',
    '    var clearHistoryAsk64 by remember { mutableStateOf(false) } // [64v20] 清空历史二次确认\n'
    '    var detailRemoveAsk57 by remember { mutableStateOf(false) } // [64v57] 详情移出确认\n'
    '    var shelfRemoveAsk57 by remember { mutableStateOf<Pair<String, String>?>(null) } // [64v57] url to 书名\n'
    '    var historyDeleteAsk57 by remember { mutableStateOf<Pair<String, String>?>(null) } // [64v57] url to 书名\n')

# 0d) 三确认弹窗(全局层,书架/历史/详情共用)
rep('    Scaffold(\n        containerColor',
    '    // [64v57] 移出/删除先确认,防误触丢书架与历史\n'
    '    if (detailRemoveAsk57) AlertDialog(\n'
    '        onDismissRequest = { detailRemoveAsk57 = false },\n'
    '        title = { Text("移出书架") },\n'
    '        text = { Text("确定把《" + (detail?.title ?: "") + "》移出书架？阅读进度不受影响。") },\n'
    '        confirmButton = { TextButton(onClick = {\n'
    '            detailRemoveAsk57 = false; toggleShelf64()\n'
    '        }) { Text("移出") } },\n'
    '        dismissButton = { TextButton(onClick = { detailRemoveAsk57 = false }) {\n'
    '            Text("取消") } })\n'
    '    shelfRemoveAsk57?.let { ask57 -> AlertDialog(\n'
    '        onDismissRequest = { shelfRemoveAsk57 = null },\n'
    '        title = { Text("移出书架") },\n'
    '        text = { Text("确定把《" + ask57.second + "》移出书架？阅读进度不受影响。") },\n'
    '        confirmButton = { TextButton(onClick = {\n'
    '            saveShelf64(shelf64.filterNot { it.url == ask57.first })\n'
    '            shelfRemoveAsk57 = null\n'
    '        }) { Text("移出") } },\n'
    '        dismissButton = { TextButton(onClick = { shelfRemoveAsk57 = null }) {\n'
    '            Text("取消") } }) }\n'
    '    historyDeleteAsk57?.let { ask57 -> AlertDialog(\n'
    '        onDismissRequest = { historyDeleteAsk57 = null },\n'
    '        title = { Text("删除记录") },\n'
    '        text = { Text("确定删除《" + ask57.second + "》的阅读记录？书架和阅读进度不受影响。") },\n'
    '        confirmButton = { TextButton(onClick = {\n'
    '            saveHistory64(history64.filterNot { it.url == ask57.first })\n'
    '            historyDeleteAsk57 = null\n'
    '        }) { Text("删除") } },\n'
    '        dismissButton = { TextButton(onClick = { historyDeleteAsk57 = null }) {\n'
    '            Text("取消") } }) }\n'
    '    Scaffold(\n        containerColor')

# 1) 顶栏分段:外层48热区,内层32视觉,选中语义
rep(r"""                            Surface(shape = CircleShape,
                                color = if ((isComic == null && audioOn64) || (isComic != null && !audioOn64 && comic == isComic)) MaterialTheme.colorScheme.primaryContainer // [64v36]
                                    else Color.Transparent,
                                shadowElevation = ReadingBaseSpacing64 * 0,
                                modifier = Modifier.height(ReadingTouchMin64 * 2 / 3) // [64v52] 分段高减1/3
                                    .clip(CircleShape) // [64v24] 状态层裁成胶囊,无矩形阴影
                                    .clickable { // [64v36] 切分段停播释放""",
r"""                            Box(modifier = Modifier.height(ReadingTouchMin64) // [64v57] 热区48
                                .clip(CircleShape)
                                .semantics(mergeDescendants = true) { selected = (isComic == null && audioOn64) ||
                                    (isComic != null && !audioOn64 && comic == isComic) }
                                .clickable { // [64v36] 切分段停播释放""")
# 分段点击lambda收尾:补内层Surface(32视觉)与闭合
rep(r"""                                            }
                                        }
                                    }) {
                                Box(modifier = Modifier.fillMaxHeight(),
                                    contentAlignment = Alignment.Center) {
                                    Text(label, modifier = Modifier.padding(
                                        horizontal = ReadingErrorSpacing64),
                                        color = if ((isComic == null && audioOn64) || (isComic != null && !audioOn64 && comic == isComic)) MaterialTheme.colorScheme.onPrimaryContainer // [64v36]
                                            else MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }
                        }""",
r"""                                            }
                                        }
                                    }, contentAlignment = Alignment.Center) {
                                Surface(shape = CircleShape, // [64v57] 视觉仍32
                                    color = if ((isComic == null && audioOn64) || (isComic != null && !audioOn64 && comic == isComic)) MaterialTheme.colorScheme.primaryContainer
                                        else Color.Transparent,
                                    shadowElevation = ReadingBaseSpacing64 * 0,
                                    modifier = Modifier.height(ReadingTouchMin64 * 2 / 3)) {
                                Box(modifier = Modifier.fillMaxHeight(),
                                    contentAlignment = Alignment.Center) {
                                    Text(label, modifier = Modifier.padding(
                                        horizontal = ReadingErrorSpacing64),
                                        color = if ((isComic == null && audioOn64) || (isComic != null && !audioOn64 && comic == isComic)) MaterialTheme.colorScheme.onPrimaryContainer // [64v36]
                                            else MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                                }
                            }
                        }""")

# 1b) 底栏:图标不重复读标签,红点给语义
rep(r"""                            Box {
                                Icon(icon, contentDescription = label)
                                if (i == 0 && shelf64.any { it.newChapters > 0 }) Box(
                                    modifier = Modifier.align(Alignment.TopEnd)
                                        .size(ReadingBaseSpacing64 * 2).clip(CircleShape)
                                        .background(MaterialTheme.colorScheme.error))""",
r"""                            Box {
                                Icon(icon, contentDescription = null) // [64v57] 标签只读一遍
                                if (i == 0 && shelf64.any { it.newChapters > 0 }) Box(
                                    modifier = Modifier.align(Alignment.TopEnd)
                                        .size(ReadingBaseSpacing64 * 2).clip(CircleShape)
                                        .background(MaterialTheme.colorScheme.error)
                                        .semantics { contentDescription = "书架有更新" })""")

# 2) 设置选项18处:36视觉扩48热区+选中语义(正则批量,计数断言)
chip_pat57 = re.compile(
    r'\.height\(ReadingChipHeight64\)'
    r'(\s*\.widthIn\(min = ReadingChipHeight64 \* 2\))?'
    r'\s*\.clip\(RoundedCornerShape\(ReadingChipHeight64 / 2\)\)'
    r'\s*\.border\(ReadingBaseSpacing64 / 4, readerLine64,'
    r'\s*RoundedCornerShape\(ReadingChipHeight64 / 2\)\)'
    r'\s*\.background\(if \((.*?)\)\s*readerFg\s*else Color\.Transparent\)', re.S)
chip_hits57 = chip_pat57.findall(s)
if len(chip_hits57) != 18: die("设置胶囊计数 %d != 18" % len(chip_hits57))
def chip_sub57(m):
    return ('.height(ReadingTouchMin64)' + (m.group(1) or '') +
        '.clip(RoundedCornerShape(ReadingChipHeight64 / 2))'
        '.chipTouch57(if (' + m.group(2) + ') readerFg else Color.Transparent,'
        ' readerLine64, ReadingChipHeight64)'
        '.semantics(mergeDescendants = true) { selected = (' + m.group(2) + ') } /* [64v57] 热区48视觉36 */')
s = chip_pat57.sub(chip_sub57, s)

# 3) 设置卡矮屏限高:漫画max min(336,屏高50%),小说min(432,屏高55%),内层已可滚动
rep('.heightIn(max = ReadingTouchMin64 * 7)',
    '.heightIn(max = minOf(ReadingTouchMin64 * 7, // [64v57] 横屏矮屏限高防溢出\n'
    '                                            (LocalConfiguration.current.screenHeightDp * 0.5f).dp))')
rep('.heightIn(max = ReadingTouchMin64 * 9)',
    '.heightIn(max = minOf(ReadingTouchMin64 * 9, // [64v57] 横屏矮屏限高防溢出\n'
    '                                            (LocalConfiguration.current.screenHeightDp * 0.55f).dp))')

# 3b) 拖动条真拖:48高拖拽带,下滑超阈值关面板(漫画/小说各一)
handle_old57 = r"""                                    Box(modifier = Modifier.align(Alignment.CenterHorizontally)
                                        .padding(top = ReadingCompactSpacing64)
                                        .width(ReadingTouchMin64)
                                        .height(ReadingBaseSpacing64)
                                        .clip(RoundedCornerShape(ReadingBaseSpacing64 / 2))
                                        .background(readerLine64)) // [64v49] 拖动条"""
handle_new57 = r"""                                    Box(modifier = Modifier.fillMaxWidth() // [64v57] 拖动条真拖下滑关闭
                                        .height(ReadingTouchMin64)
                                        .semantics { contentDescription = "下滑关闭设置" }
                                        .pointerInput(Unit) {
                                            var dragY57 = 0f
                                            detectVerticalDragGestures(
                                                onDragStart = { dragY57 = 0f },
                                                onDragEnd = { if (dragY57 > 80f) CLOSE57 },
                                                onDragCancel = { dragY57 = 0f }
                                            ) { change, dragAmount ->
                                                change.consume(); dragY57 += dragAmount
                                            }
                                        }, contentAlignment = Alignment.Center) {
                                        Box(modifier = Modifier.width(ReadingTouchMin64)
                                            .height(ReadingBaseSpacing64)
                                            .clip(RoundedCornerShape(ReadingBaseSpacing64 / 2))
                                            .background(readerLine64))
                                    }"""
# 漫画面板缩进深一层,小说面板浅一层,分别替换
rep(handle_old57, handle_new57.replace("CLOSE57", "comicSetOn64 = false"))
handle_old_novel57 = "\n".join(
    line[4:] if line.startswith("    ") else line
    for line in handle_old57.split("\n"))
handle_new_novel57 = "\n".join(
    line[4:] if line.startswith("    ") else line
    for line in handle_new57.split("\n"))
rep(handle_old_novel57, handle_new_novel57.replace("CLOSE57", "setOn = false"))

# 3c) 速度行窄屏横滑不挤
rep(r"""                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("速度", color = readerFg,""",
r"""                                Row(verticalAlignment = Alignment.CenterVertically, // [64v57] 窄屏横滑
                                    modifier = Modifier.fillMaxWidth()
                                        .horizontalScroll(rememberScrollState())) {
                                    Text("速度", color = readerFg,""")

# 4) 详情已在书架再点先确认;目录到最新章按正倒序滚对端;被拦章不可点明示
rep('OutlinedButton(onClick = { toggleShelf64() },',
    'OutlinedButton(onClick = { // [64v57] 已在书架移出先确认\n'
    '                                        if (shelf64.any { it.url == currentBookUrl })\n'
    '                                            detailRemoveAsk57 = true else toggleShelf64() },')
rep(r"""                                TextButton(onClick = {
                                    scope.launch {
                                        detailState.scrollToItem(d.chapters.size.coerceAtLeast(0))
                                    }
                                }) { Text("到最新章") }""",
r"""                                TextButton(onClick = {
                                    scope.launch { // [64v57] 倒序最新章在目录首行,正序在末行
                                        detailState.scrollToItem(
                                            if (descOrder) 1 else d.chapters.size)
                                    }
                                }) { Text("到最新章") }""")
rep(r"""                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.fillMaxWidth().height(ReadingTouchMin64)
                                        .clickable { openChapter(iv.index, false) }) {""",
r"""                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.fillMaxWidth().height(ReadingTouchMin64)
                                        .clickable(enabled = !adultChapter64(iv.value.first)) {
                                            openChapter(iv.index, false) }) { // [64v57] 被拦章不可点""")
rep(r"""                                    if (iv.index == savedChapterIdx64) Text("读到这里", // [64v46]""",
r"""                                    if (adultChapter64(iv.value.first)) Text("已拦截", // [64v57]
                                        color = MaterialTheme.colorScheme.error,
                                        style = MaterialTheme.typography.labelMedium)
                                    else if (iv.index == savedChapterIdx64) Text("读到这里", // [64v46]""")
# 详情元信息单行省略防行数失控
rep(r"""                                    else Text(d.author,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant)""",
r"""                                    else Text(d.author, maxLines = 1, // [64v57]
                                        overflow = TextOverflow.Ellipsis,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant)""")
rep(r"""                                        Text(metaLine64(d.status, d.category, d.wordCount),
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,""",
r"""                                        Text(metaLine64(d.status, d.category, d.wordCount),
                                            maxLines = 1, overflow = TextOverflow.Ellipsis, // [64v57]
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,""")

# 5) 书架/历史分段:48热区32视觉+选中语义(两处)
for click57 in ("shelfComic64 = isComic51", "historyComic64 = isComic51"):
    rep(r"""                                modifier = Modifier.clip(RoundedCornerShape(ReadingCardCorner64))
                                    .background(if (sel51) MaterialTheme.colorScheme.primary
                                        else MaterialTheme.colorScheme.surfaceContainer)
                                    .clickable { CLICK57 }
                                    .padding(horizontal = ReadingPageSpacing64,
                                        vertical = ReadingBaseSpacing64 * 3 / 2))""".replace("CLICK57", click57),
r"""                                modifier = Modifier.height(ReadingTouchMin64) // [64v57] 热区48视觉32
                                    .chipTouch57(if (sel51) MaterialTheme.colorScheme.primary
                                        else MaterialTheme.colorScheme.surfaceContainer,
                                        Color.Transparent, ReadingCatChipHeight64)
                                    .clip(RoundedCornerShape(ReadingCardCorner64))
                                    .semantics(mergeDescendants = true) { selected = sel51 }
                                    .clickable { CLICK57 }
                                    .padding(horizontal = ReadingPageSpacing64,
                                        vertical = ReadingBaseSpacing64 * 7 / 2))""".replace("CLICK57", click57))

# 5b) 网格行key按行位稳定+长按标签+菜单移出/删除走确认+进度文案钳制
rep('items(shelfShown51.chunked(4), key = { it.first().url }) { row51 ->',
    'itemsIndexed(shelfShown51.chunked(4), // [64v57] 行key按行位,增删不整行重建\n'
    '                            key = { i57, _ -> "shelf-row57-" + i57 }) { _, row51 ->')
rep(r"""                        items(historyShown51.chunked(4),
                            key = { it.first().url + ":" + it.first().time }) { row51 ->""",
r"""                        itemsIndexed(historyShown51.chunked(4), // [64v57] 行key按行位
                            key = { i57, _ -> "history-row57-" + i57 }) { _, row51 ->""")
rep('onLongClick = { menu51 = true }))', 'onLongClickLabel = "更多操作", // [64v57] 长按语义\n'
    '                                            onLongClick = { menu51 = true }))', cnt=2)
rep(r"""                                            DropdownMenuItem(text = { Text("移出书架") },
                                                onClick = {
                                                    menu51 = false
                                                    saveShelf64(shelf64.filterNot {
                                                        it.url == entry.url })
                                                })""",
r"""                                            DropdownMenuItem(text = { Text("移出书架") },
                                                onClick = { // [64v57] 先确认
                                                    menu51 = false
                                                    shelfRemoveAsk57 = entry.url to entry.title
                                                })""")
rep(r"""                                            DropdownMenuItem(text = { Text("删除记录") },
                                                onClick = {
                                                    menu51 = false
                                                    saveHistory64(history64.filterNot {
                                                        it.url == entry.url })
                                                })""",
r"""                                            DropdownMenuItem(text = { Text("删除记录") },
                                                onClick = { // [64v57] 先确认
                                                    menu51 = false
                                                    historyDeleteAsk57 = entry.url to entry.title
                                                })""")
rep(r"""                                            Text((frac51 * 100).toInt().toString() + "% · 第" +
                                                (readIdx + 1) + "/" + entry.total + "章",""",
r"""                                            Text((frac51 * 100).toInt().toString() + "% · 第" +
                                                (readIdx + 1).coerceAtMost(entry.total) + // [64v57] 进度钳制
                                                "/" + entry.total + "章",""")
# 空态给去发现入口
rep(r"""                        Text(if (shelfComic64) "漫画书架还是空的，去发现页挑一本加入"
                            else "小说书架还是空的，去发现页挑一本加入",
                            color = MaterialTheme.colorScheme.onSurfaceVariant)""",
r"""                        Text(if (shelfComic64) "漫画书架还是空的，去发现页挑一本加入"
                            else "小说书架还是空的，去发现页挑一本加入",
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                        TextButton(onClick = { tab = 1 }, // [64v57] 空态入口
                            modifier = Modifier.height(ReadingTouchMin64)) { Text("去发现") }""")
rep(r"""                        Text(if (historyComic64) "还没有漫画阅读历史，打开一章就会记在这里"
                            else "还没有小说阅读历史，打开一章就会记在这里",
                            color = MaterialTheme.colorScheme.onSurfaceVariant)""",
r"""                        Text(if (historyComic64) "还没有漫画阅读历史，打开一章就会记在这里"
                            else "还没有小说阅读历史，打开一章就会记在这里",
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                        TextButton(onClick = { tab = 1 }, // [64v57] 空态入口
                            modifier = Modifier.height(ReadingTouchMin64)) { Text("去发现") }""")

# 6) 分类pill:48热区32视觉+选中语义,行高56居中;小说搜索态不高亮
rep(r"""                    if (comic && !audioOn64) LazyRow( // [64v36][64v53] 分类行收紧
                        modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64 * 12)
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingCompactSpacing64),""",
r"""                    if (comic && !audioOn64) LazyRow( // [64v36][64v53][64v57] 热区48
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier.fillMaxWidth()
                            .height(ReadingTouchMin64 + ReadingCompactSpacing64)
                            .padding(horizontal = ReadingPageSpacing64),""")
rep(r"""                    if (!comic && !audioOn64) LazyRow( // [64v36][64v53] 分类行收紧
                        modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64 * 12)
                            .padding(horizontal = ReadingPageSpacing64, vertical = ReadingCompactSpacing64),""",
r"""                    if (!comic && !audioOn64) LazyRow( // [64v36][64v53][64v57] 热区48
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier.fillMaxWidth()
                            .height(ReadingTouchMin64 + ReadingCompactSpacing64)
                            .padding(horizontal = ReadingPageSpacing64),""")
rep(r"""                            Surface(shape = CircleShape,
                                color = if (comicCatName64 == name && !searching)
                                    MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainer,
                                shadowElevation = ReadingBaseSpacing64 * 0,
                                modifier = Modifier.height(ReadingCatChipHeight64) // [64v53] 小胶囊32
                                    .clip(CircleShape)
                                    .clickable { loadComicCategory(name, path) }) {
                                Box(modifier = Modifier.fillMaxHeight(),
                                    contentAlignment = Alignment.Center) {""",
r"""                            Box(modifier = Modifier.height(ReadingTouchMin64) // [64v57] 热区48
                                .clip(CircleShape)
                                .semantics(mergeDescendants = true) { selected = comicCatName64 == name && !searching }
                                .clickable { loadComicCategory(name, path) },
                                contentAlignment = Alignment.Center) {
                            Surface(shape = CircleShape, // [64v57] 视觉32
                                color = if (comicCatName64 == name && !searching)
                                    MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainer,
                                shadowElevation = ReadingBaseSpacing64 * 0,
                                modifier = Modifier.height(ReadingCatChipHeight64)) {
                                Box(modifier = Modifier.fillMaxHeight(),
                                    contentAlignment = Alignment.Center) {""")
rep(r"""                                        color = if (comicCatName64 == name && !searching)
                                            MaterialTheme.colorScheme.onPrimaryContainer
                                            else MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }
                        }
                    }""",
r"""                                        color = if (comicCatName64 == name && !searching)
                                            MaterialTheme.colorScheme.onPrimaryContainer
                                            else MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }
                            }
                        }
                    }""")
rep(r"""                            Surface(shape = CircleShape,
                                color = if (catName == name) MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainer,
                                shadowElevation = ReadingBaseSpacing64 * 0,
                                modifier = Modifier.height(ReadingCatChipHeight64) // [64v53] 小胶囊32
                                    .clip(CircleShape) // [64v24] 分类pill同口径裁状态层
                                    .clickable { loadCategory(name, path) }) {
                                Box(modifier = Modifier.fillMaxHeight(),
                                    contentAlignment = Alignment.Center) {""",
r"""                            Box(modifier = Modifier.height(ReadingTouchMin64) // [64v57] 热区48
                                .clip(CircleShape)
                                .semantics(mergeDescendants = true) { selected = catName == name && !searching }
                                .clickable { loadCategory(name, path) },
                                contentAlignment = Alignment.Center) {
                            Surface(shape = CircleShape, // [64v57] 视觉32,搜索态不高亮
                                color = if (catName == name && !searching) MaterialTheme.colorScheme.primaryContainer
                                    else MaterialTheme.colorScheme.surfaceContainer,
                                shadowElevation = ReadingBaseSpacing64 * 0,
                                modifier = Modifier.height(ReadingCatChipHeight64)) {
                                Box(modifier = Modifier.fillMaxHeight(),
                                    contentAlignment = Alignment.Center) {""")
rep(r"""                                        color = if (catName == name) MaterialTheme.colorScheme.onPrimaryContainer
                                            else MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }
                        }
                    }""",
r"""                                        color = if (catName == name && !searching) MaterialTheme.colorScheme.onPrimaryContainer
                                            else MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }
                            }
                        }
                    }""")

# 6b) 搜索:可见搜索键+输入框语义,图标不重复读
rep(r"""                            Icon(Icons.Filled.Search, contentDescription = "搜索",
                                tint = MaterialTheme.colorScheme.onSurfaceVariant)""",
r"""                            IconButton(onClick = { search() }) { // [64v57] 可见搜索键
                                Icon(Icons.Filled.Search, contentDescription = "搜索",
                                    tint = MaterialTheme.colorScheme.onSurfaceVariant)
                            }""")
rep('modifier = Modifier.fillMaxWidth())\n                            }\n                            if (query.isNotEmpty())',
    'modifier = Modifier.fillMaxWidth() // [64v57] 输入框语义\n'
    '                                        .semantics { contentDescription = "搜书名或作者" })\n'
    '                            }\n                            if (query.isNotEmpty())')

# 7) 继续卡按当前分段kind+进度钳制+涟漪裁圆角
rep(r"""                            if (history64.any { !adultBook64(it.title, it.author) })
                                item(key = "continue45") { // [64v54] 继续阅读跳过被拦书
                                val last45 = history64.first {
                                    !adultBook64(it.title, it.author) }""",
r"""                            if (history64.any { (it.kind == "comic") == comic && // [64v57] 分kind
                                    !adultBook64(it.title, it.author) })
                                item(key = "continue45") { // [64v54] 继续阅读跳过被拦书
                                val last45 = history64.first {
                                    (it.kind == "comic") == comic &&
                                        !adultBook64(it.title, it.author) }""")
rep(r"""                                    modifier = Modifier.fillMaxWidth()
                                        .padding(vertical = ReadingCompactSpacing64)
                                        .clickable {""",
r"""                                    modifier = Modifier.fillMaxWidth()
                                        .padding(vertical = ReadingCompactSpacing64)
                                        .clip(RoundedCornerShape(ReadingPageSpacing64)) // [64v57] 涟漪不出圆角
                                        .clickable {""")
rep(r"""                                                Text("已读 " + (last45.chapterIdx + 1) + "/" + total45 + " 章",""",
r"""                                                Text("已读 " + (last45.chapterIdx + 1) // [64v57] 进度钳制
                                                    .coerceIn(1, total45) + "/" + total45 + " 章",""")

# 8) 封面失败占位:8处封面图error色块(背景同色+标题语义已在)
rep('contentScale = ContentScale.Crop)',
    'error = ColorPainter(MaterialTheme.colorScheme.surfaceContainerHigh), // [64v57] 封面失败占位\n'
    '                                        contentScale = ContentScale.Crop)', cnt=8)

# 9) 无障碍:阅读底栏图标不重复读,滑杆标签,拦截提示liveRegion
rep('Icon(icon47, contentDescription = label47,',
    'Icon(icon47, contentDescription = null, // [64v57] 标签只读一遍', cnt=2)
rep(r"""                                Slider(value = fontSp.coerceIn(16f, 24f),""",
r"""                                Slider(value = fontSp.coerceIn(16f, 24f),
                                    modifier = Modifier.semantics { // [64v57]
                                        contentDescription = "字号" },""")
rep(r"""                                Slider(value = if (brightness64 < 0f) systemBright64""",
r"""                                Slider(modifier = Modifier.semantics { // [64v57]
                                        contentDescription = "亮度" },
                                    value = if (brightness64 < 0f) systemBright64""")
rep(r"""                                        modifier = Modifier.weight(1f)
                                            .height(ReadingTouchMin64),""",
r"""                                        modifier = Modifier.weight(1f)
                                            .height(ReadingTouchMin64)
                                            .semantics { contentDescription = "阅读进度" }, // [64v57]""")
rep(r"""                            Text(readerBlocked64 ?: "", color = readerError64,
                                modifier = Modifier.weight(1f))""",
r"""                            Text(readerBlocked64 ?: "", color = readerError64,
                                modifier = Modifier.weight(1f).semantics { // [64v57]
                                    liveRegion = LiveRegionMode.Polite })""", cnt=2)

# 10) P2小修:书签/划线/搜索key去序号,榜单序号宽
rep('key = { i, b -> b.time.toString() + ":" + i }) { _, b ->',
    'key = { _, b -> b.chapter.toString() + ":" + b.para + ":" + b.time }) { _, b -> // [64v57]')
rep('key = { i, h -> h.time.toString() + ":" + i }) { _, h ->',
    'key = { _, h -> h.chapter.toString() + ":" + h.para + ":" + h.time }) { _, h -> // [64v57]')
rep(r"""                                        key = { i, h -> h.chapter.toString() + ":" +
                                            h.para + ":" + i }) { _, h ->""",
r"""                                        key = { _, h -> h.chapter.toString() + ":" +
                                            h.para }) { _, h -> // [64v57] key去序号""")
rep('modifier = Modifier.width(ReadingErrorSpacing64))',
    'modifier = Modifier.width(ReadingBaseSpacing64 * 10)) // [64v57] 三位数序号不挤')

# 页眉版本 v56->v57 保留双标记
rep('" · v56", // [64v44][64v49][64v50][64v51][64v52][64v53][64v54][64v55][64v56]',
    '" · v57", // [64v44][64v49][64v50][64v51][64v52][64v53][64v54][64v55][64v56][64v57]')
rep("[64v55][64v56]\n", "[64v55][64v56][64v57]\n")
p.write_text(s, encoding="utf-8", newline="\n")
print("[64v57] OK")
PY64V57
# ---- 64v58 修构建红:Slider无thumb参数,自研圆手柄滑杆三处共用 ----
python3 << 'PY64V58'
import pathlib, re, sys
def die58(m): print("[64v58] FAIL: " + m, file=sys.stderr); sys.exit(1)
act = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die58("缺失ReadingHomeActivity")
s = act.read_text(encoding="utf-8")
if "[64v58]" in s:
    print("[64v58] 已应用，跳过"); sys.exit(0)
def rep58(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die58("锚点计数 " + str(s.count(old)) + " != " + str(cnt) + " : " + old[:60])
    s = s.replace(old, new, cnt)
# import 补三行
rep58("import androidx.compose.ui.semantics.semantics // [64v57]",
      "import androidx.compose.ui.semantics.semantics // [64v57]\n"
      "import androidx.compose.ui.semantics.ProgressBarRangeInfo // [64v58]\n"
      "import androidx.compose.ui.semantics.progressBarRangeInfo // [64v58]\n"
      "import androidx.compose.ui.semantics.setProgress // [64v58]\n"
      "import androidx.compose.ui.unit.IntOffset // [64v58]")
# 自研滑杆 composable 插在手柄 token 后
slider58 = '''
// [64v58] 自研圆手柄滑杆:本仓Material3 Slider无thumb参数,不依赖版本API
@Composable
private fun ReadingSlider64(value: Float, onValueChange: (Float) -> Unit,
    valueRange: ClosedFloatingPointRange<Float>, steps: Int = 0,
    onValueChangeFinished: (() -> Unit)? = null,
    fg58: Color, bg58: Color, line58: Color, label58: String,
    modifier: Modifier = Modifier) {
    val change58 = androidx.compose.runtime.rememberUpdatedState(onValueChange)
    val finish58 = androidx.compose.runtime.rememberUpdatedState(onValueChangeFinished)
    var width58 by remember { mutableStateOf(0) }
    val density58 = LocalDensity.current
    val thumbPx58 = with(density58) { ReadingThumbSize64.toPx() }
    fun emit58(raw58: Float) {
        var v58 = raw58.coerceIn(valueRange.start, valueRange.endInclusive)
        if (steps > 0) {
            val inc58 = (valueRange.endInclusive - valueRange.start) / (steps + 1)
            v58 = valueRange.start +
                (kotlin.math.round((v58 - valueRange.start) / inc58) * inc58)
            v58 = v58.coerceIn(valueRange.start, valueRange.endInclusive)
        }
        change58.value(v58)
    }
    fun fromX58(x58: Float) {
        if (width58 <= thumbPx58) return
        val frac58 = ((x58 - thumbPx58 / 2f) / (width58 - thumbPx58)).coerceIn(0f, 1f)
        emit58(valueRange.start + frac58 * (valueRange.endInclusive - valueRange.start))
    }
    val fracNow58 = if (valueRange.endInclusive > valueRange.start)
        ((value - valueRange.start) /
            (valueRange.endInclusive - valueRange.start)).coerceIn(0f, 1f) else 0f
    Box(modifier = modifier.fillMaxWidth().height(ReadingTouchMin64)
        .onSizeChanged { width58 = it.width }
        .semantics {
            contentDescription = label58
            progressBarRangeInfo = ProgressBarRangeInfo(value, valueRange, steps)
            setProgress { target58 -> emit58(target58); finish58.value?.invoke(); true }
        }
        .pointerInput(valueRange, steps) {
            detectTapGestures { off58 -> fromX58(off58.x); finish58.value?.invoke() }
        }
        .pointerInput(valueRange, steps) {
            detectHorizontalDragGestures(
                onDragStart = { off58 -> fromX58(off58.x) },
                onDragEnd = { finish58.value?.invoke() },
                onDragCancel = { finish58.value?.invoke() }) { changeDrag58, _ ->
                changeDrag58.consume(); fromX58(changeDrag58.position.x)
            }
        }, contentAlignment = Alignment.CenterStart) {
        Box(modifier = Modifier.fillMaxWidth()
            .height(ReadingBaseSpacing64).clip(CircleShape).background(line58))
        if (fracNow58 > 0f) Box(modifier = Modifier.fillMaxWidth(fracNow58)
            .height(ReadingBaseSpacing64).clip(CircleShape).background(fg58))
        Box(modifier = Modifier
            .offset { IntOffset(
                (fracNow58 * (width58 - thumbPx58).coerceAtLeast(0f)).toInt(), 0) }
            .size(ReadingThumbSize64).clip(CircleShape).background(fg58)
            .border(ReadingBaseSpacing64 / 4, bg58, CircleShape))
    }
}
'''
rep58("private val ReadingThumbSize64 = ReadingBaseSpacing64 * 5 // [64v49] 滑杆圆手柄20",
      "private val ReadingThumbSize64 = ReadingBaseSpacing64 * 5 // [64v49] 滑杆圆手柄20" + slider58)
# 三处 Slider 改自研:字号/亮度/进度
rep58("Slider(value = fontSp.coerceIn(16f, 24f),",
      "ReadingSlider64(label58 = \"字号\", fg58 = readerFg, bg58 = readerBg, " +
      "line58 = readerLine64, value = fontSp.coerceIn(16f, 24f), // [64v58]")
rep58("Slider(modifier = Modifier.semantics { // [64v57]\n                                        contentDescription = \"亮度\" },",
      "ReadingSlider64(label58 = \"亮度\", fg58 = readerFg, bg58 = readerBg, " +
      "line58 = readerLine64, // [64v58]")
rep58("Slider(\n                                        value = if (dragProgress64 >= 0f) dragProgress64",
      "ReadingSlider64(label58 = \"阅读进度\", fg58 = readerFg, bg58 = readerBg, " +
      "line58 = readerLine64, // [64v58]\n" +
      "                                        value = if (dragProgress64 >= 0f) dragProgress64")
# 删三处 thumb 参数
thumb58 = re.compile(r"\n[ ]*thumb = \{ Box\(modifier = Modifier\.size\(ReadingThumbSize64\)[^\n]*\n[^\n]*\n[^\n]*\) \},")
s, n58 = thumb58.subn("", s)
if n58 != 3: die58("thumb删除计数 " + str(n58) + " != 3")
# 删三处 colors 参数
colors58 = re.compile(r",( //[^\n]*)?\n[ ]*colors = SliderDefaults\.colors\(thumbColor = readerFg,\n[^\n]*\n[^\n]*\n[^\n]*\n[^\n]*\)\)")
s, n58 = colors58.subn(")", s)
if n58 != 3: die58("colors删除计数 " + str(n58) + " != 3")
# 字号处旧 semantics modifier 与 label 重复,保留无害;进度处同
if "thumb = {" in s: die58("thumb残留")
if s.count("ReadingSlider64(") != 4: die58("自研滑杆引用计数不符")
rep58("· v57\"", "· v58\"")
s2 = re.sub(r"(\[64v57\])(?!\s*\[64v)", r"\1[64v58]", s, count=1)
if s2 == s: die58("包行双标记未加")
s = s2
act.write_text(s, encoding="utf-8", newline="\n")
print("[64v58] OK")
PY64V58

# ---- 64v59 修构建红:Modifier.offset未import(v58自研滑杆手柄定位) ----
python3 << 'PY64V59'
import pathlib, re, sys
def die59(m): print("[64v59] FAIL: " + m, file=sys.stderr); sys.exit(1)
act = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die59("缺失ReadingHomeActivity")
s = act.read_text(encoding="utf-8")
if "[64v59]" in s:
    print("[64v59] 已应用，跳过"); sys.exit(0)
def rep59(old, new, cnt=1):
    global s
    if s.count(old) != cnt: die59("锚点计数 " + str(s.count(old)) + " != " + str(cnt) + ": " + old[:60])
    s = s.replace(old, new, cnt)
# 真因:330行 .offset { IntOffset(...) } 扩展函数在 foundation.layout,IntOffset已import唯独offset漏
if ".offset { IntOffset(" not in s: die59("offset用法不存在,基线不符")
if "import androidx.compose.foundation.layout.offset" in s: die59("offset已import,基线不符")
rep59("import androidx.compose.foundation.layout.heightIn",
      "import androidx.compose.foundation.layout.heightIn\nimport androidx.compose.foundation.layout.offset // [64v59] 修构建红offset未import")
rep59("· v58\"", "· v59\"")
s2 = re.sub(r"(\[64v58\])(?!\s*\[64v)", r"\1[64v59]", s, count=1)
if s2 == s: die59("包行双标记未加")
s = s2
act.write_text(s, encoding="utf-8", newline="\n")
print("[64v59] OK")
PY64V59

# ---- 64v60 阅读单击弹收修复+上下遮挡:撤淡出层全屏消费/Initial观察/分页高扣状态行 ----
python3 << 'PY64V60'
import pathlib, sys
def die60(m): print("[64v60] FAIL: "+m, file=sys.stderr); sys.exit(1)
p60=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not p60.exists(): die60("缺失ReadingHomeActivity")
s=p60.read_text(encoding="utf-8")
if "[64v60]" in s:
    print("[64v60] 已应用，跳过"); sys.exit(0)
def rep60(old,new,cnt=1):
    global s
    if s.count(old)!=cnt: die60("锚点计数"+str(s.count(old))+"!="+str(cnt)+": "+old[:70])
    s=s.replace(old,new)
# 1 真因:淡出层AnimatedVisibility modifier全屏pointerInput在barsOn=false时消费全部事件,正文永远收不到单击
rep60("modifier = Modifier.fillMaxSize().pointerInput(barsOn) { if (!barsOn) awaitPointerEventScope { while (true) { awaitPointerEvent().changes.forEach { it.consume() } } } })",
      "modifier = Modifier.fillMaxSize()) // [64v60] 撤淡出层全屏消费,单击直达正文")
# 2 observeTap改Initial观察不查消费:按钮区不在正文命中路径,滑动靠位移取消,选字靠时长取消
rep60("val downEv64 = awaitPointerEvent(PointerEventPass.Final)",
      "val downEv64 = awaitPointerEvent(PointerEventPass.Initial) // [64v60] Initial先于子组件消费")
rep60("var ok64 = downEv64.changes.size == 1 && !down64.isConsumed",
      "var ok64 = downEv64.changes.size == 1 // [64v60] 不查消费防误杀正文单击")
rep60("val ev64 = awaitPointerEvent(PointerEventPass.Final)",
      "val ev64 = awaitPointerEvent(PointerEventPass.Initial) // [64v60]")
rep60("                if (ch64 != null && ch64.pressed && ch64.isConsumed) ok64 = false // 按下中被滚动/选字消费不算点按,up消费不查防误杀正文单击\n",
      "")
# 3 小说分页单击改observeTap:段落双击探测器不再抢单击
rep60("""                        .pointerInput(novelPages64.size) {
                            detectTapGestures(onTap = {
                                if (tocOn || setOn || bookmarkOn64 || novelSearchOn64 || highlightOn64)
                                    return@detectTapGestures
                                val now56 = System.currentTimeMillis() // [64v56]
                                if (now56 - lastBarToggleAt64 > 400L) barsOn = !barsOn
                                lastBarToggleAt64 = now56 // [64v56] 双击第二击不闪栏
                            })
                        }""",
"""                        .pointerInput(novelPages64.size) { // [64v60] 分页单击观察不消费,双击划线保留
                            observeTap64 {
                                if (!tocOn && !setOn && !bookmarkOn64 &&
                                    !novelSearchOn64 && !highlightOn64) barsOn = !barsOn
                            }
                        }""")
# 4 分页高:上下padding加大(顶64底80含状态行),计算同步扣+多扣一行防末行裁切
rep60("""                            .padding(top = ReadingTouchMin64 + ReadingCompactSpacing64,
                                bottom = ReadingTouchMin64 + ReadingCompactSpacing64,""",
"""                            .padding(top = ReadingTouchMin64 + ReadingPageSpacing64,
                                bottom = ReadingTouchMin64 + ReadingPageSpacing64 * 2, // [64v60] 底留状态行位末行不切""")
rep60("""                ((ReadingTouchMin64 + ReadingCompactSpacing64) * 2).roundToPx() } -
                with(novelDensity64) {
                    (fontSp * novelLineMult64).sp.roundToPx() }).coerceAtLeast(1)""",
"""                ((ReadingTouchMin64 + ReadingPageSpacing64) +
                    (ReadingTouchMin64 + ReadingPageSpacing64 * 2)).roundToPx() } -
                with(novelDensity64) { // [64v60] 多扣一行防字体padding溢出裁末行
                    (fontSp * novelLineMult64 * 2).sp.roundToPx() }).coerceAtLeast(1)""")
# 5 滚动模式上下padding同口径(小说+漫画两处)
rep60("top = ReadingTouchMin64 + ReadingCompactSpacing64,",
      "top = ReadingTouchMin64 + ReadingPageSpacing64, // [64v60] 顶安全边距", cnt=2)
# 页眉+包行双标记
import re
s2=re.sub(r"· v59", "· v60", s, count=1)
if s2==s: die60("页眉锚点未命中")
s=s2
s2=re.sub(r"(\[64v59\])(?!\s*\[64v)", r"\1[64v60]", s, count=1)
if s2==s: die60("包行标记锚点未命中")
s=s2
p60.write_text(s,encoding="utf-8",newline="\n")
print("[64v60] OK")
PY64V60

# ---- 64v61 阅读页全屏:沉浸系统栏联动工具栏/顶8底状态行28/分页高精确扣/滚动漫画同口径 ----
python3 << 'PY64V61'
import pathlib, sys
def die61(m): print("[64v61] FAIL: "+m, file=sys.stderr); sys.exit(1)
p61=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not p61.exists(): die61("缺失ReadingHomeActivity")
s=p61.read_text(encoding="utf-8")
if "[64v61]" in s:
    print("[64v61] 已应用，跳过"); sys.exit(0)
def rep61(old,new,cnt=1):
    global s
    if s.count(old)!=cnt: die61("锚点计数"+str(s.count(old))+"!="+str(cnt)+": "+old[:70])
    s=s.replace(old,new)
# 1 import:WindowInsets+系统栏控制器
rep61("import androidx.compose.foundation.layout.PaddingValues\n",
      "import androidx.compose.foundation.layout.PaddingValues\nimport androidx.compose.foundation.layout.WindowInsets // [64v61] 阅读全屏零insets\n")
rep61("import androidx.core.view.WindowCompat\n",
      "import androidx.core.view.WindowCompat\nimport androidx.core.view.WindowInsetsCompat // [64v61] 沉浸隐藏系统栏\nimport androidx.core.view.WindowInsetsControllerCompat // [64v61]\n")
# 2 token:顶小安全边距8/底部状态行一行28(bodySmall行高+底pad8+间隙)
rep61("private val ReadingThumbSize64 = ReadingBaseSpacing64 * 5 // [64v49] 滑杆圆手柄20\n",
      "private val ReadingThumbSize64 = ReadingBaseSpacing64 * 5 // [64v49] 滑杆圆手柄20\nprivate val ReadingReaderTop64 = ReadingBaseSpacing64 * 2 // [64v61] 全屏顶小安全边距8\nprivate val ReadingStatusRow64 = ReadingBaseSpacing64 * 7 // [64v61] 底部只留时间电量状态行28\n")
# 3 沉浸:阅读页工具栏隐时藏状态栏+导航栏,弹栏/离页恢复;边缘滑临时唤出
rep61("""            WindowCompat.getInsetsController(activity.window, barsView64).apply {
                isAppearanceLightStatusBars = statusBg64.luminance() > 0.5f
                isAppearanceLightNavigationBars = statusBg64.luminance() > 0.5f
            }""",
"""            WindowCompat.getInsetsController(activity.window, barsView64).apply {
                isAppearanceLightStatusBars = statusBg64.luminance() > 0.5f
                isAppearanceLightNavigationBars = statusBg64.luminance() > 0.5f
                systemBarsBehavior = // [64v61] 边缘滑临时唤出系统栏
                    WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
                val readerBars61 = (screen == "reader" && barsOn) ||
                    (screen == "comicReader" && comicBarsOn64) // [64v61] 与工具栏联动
                if (inReader64 && !readerBars61) hide(
                    WindowInsetsCompat.Type.statusBars() or
                        WindowInsetsCompat.Type.navigationBars()) // [64v61] 全屏藏系统栏
                else show(WindowInsetsCompat.Type.statusBars() or
                    WindowInsetsCompat.Type.navigationBars()) // [64v61] 弹栏/离页恢复
            }""")
# 4 Scaffold阅读页零insets占位,正文真占满;非阅读页原口径
rep61("        containerColor = if (inReader64) readerBg else MaterialTheme.colorScheme.background, // [64v16] 状态栏带与正文同色\n",
      "        containerColor = if (inReader64) readerBg else MaterialTheme.colorScheme.background, // [64v16] 状态栏带与正文同色\n        contentWindowInsets = if (inReader64) WindowInsets(0, 0, 0, 0) // [64v61] 阅读全屏不占系统栏位\n            else androidx.compose.material3.ScaffoldDefaults.contentWindowInsets,\n")
# 5 小说分页:顶64->8底80->28状态行
rep61("""                            .padding(top = ReadingTouchMin64 + ReadingPageSpacing64,
                                bottom = ReadingTouchMin64 + ReadingPageSpacing64 * 2, // [64v60] 底留状态行位末行不切""",
"""                            .padding(top = ReadingReaderTop64, // [64v61] 全屏顶8
                                bottom = ReadingStatusRow64, // [64v61] 底只留状态行28""")
# 6 分页高精确扣顶8+底28,字体溢出保险由2行收半行不浪费
rep61("""                ((ReadingTouchMin64 + ReadingPageSpacing64) +
                    (ReadingTouchMin64 + ReadingPageSpacing64 * 2)).roundToPx() } -
                with(novelDensity64) { // [64v60] 多扣一行防字体padding溢出裁末行
                    (fontSp * novelLineMult64 * 2).sp.roundToPx() }).coerceAtLeast(1)""",
"""                (ReadingReaderTop64 + ReadingStatusRow64).roundToPx() } - // [64v61] 精确扣顶8底28
                with(novelDensity64) { // [64v61] 半行保险防字体padding溢出裁末行
                    (fontSp * novelLineMult64 * 0.5f).sp.roundToPx() }).coerceAtLeast(1)""")
rep61("else ((novelConfig64.screenHeightDp - 184) *",
      "else ((novelConfig64.screenHeightDp - 36) * // [64v61] 兜底扣顶8底28\n")
# 7 滚动模式小说+漫画:顶64->8底144->28状态行
rep61("top = ReadingTouchMin64 + ReadingPageSpacing64, // [64v60] 顶安全边距",
      "top = ReadingReaderTop64, // [64v61] 全屏顶8", cnt=2)
rep61("bottom = ReadingTouchMin64 * 3), // [64v44] 底部留白防工具栏盖字",
      "bottom = ReadingStatusRow64), // [64v61] 底只留状态行28,工具栏overlay不占位", cnt=2)
# 页眉+包行双标记
import re
s2=re.sub(r"· v60", "· v61", s, count=1)
if s2==s: die61("页眉锚点未命中")
s=s2
s2=re.sub(r"(\[64v60\])(?!\s*\[64v)", r"\1[64v61]", s, count=1)
if s2==s: die61("包行标记锚点未命中")
s=s2
p61.write_text(s,encoding="utf-8",newline="\n")
print("[64v61] OK")
PY64V61

# ---- 64v62 去书架右上角数量,分段按钮数量保留(历史右上角为清空无数量) ----
python3 << 'PY64V62'
import pathlib, sys, re
def die62(m): print("[64v62] FAIL:", m, file=sys.stderr); sys.exit(1)
p62=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not p62.exists(): die62("缺失ReadingHomeActivity")
s=p62.read_text(encoding="utf-8")
if "[64v62]" in s:
    print("[64v62] 已应用，跳过"); sys.exit(0)
def rep62(old,new,cnt=1):
    global s
    if s.count(old)!=cnt: die62("锚点次数%d!=%d: %s"%(s.count(old),cnt,old[:60]))
    s=s.replace(old,new)
rep62('''                        Text(shelfShown51.size.toString() + "本" +
                            if (shelfChecking64) " · 检查更新中" else "",
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall)''',
'''                        if (shelfChecking64) Text("检查更新中", // [64v62] 去右上角数量只留检查状态
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall)''')
s2=re.sub(r"· v61", "· v62", s, count=1)
if s2==s: die62("页眉锚点未命中")
s=s2
s2=re.sub(r"(\[64v61\])(?!\s*\[64v)", r"\1[64v62]", s, count=1)
if s2==s: die62("包行标记锚点未命中")
s=s2
p62.write_text(s,encoding="utf-8",newline="\n")
print("[64v62] OK")
PY64V62

# ---- 64v63 分段黑底容器缩矮:容器56->40贴合按钮32+上下4,发现顶栏64->48,书架历史分段行48->40 ----
python3 << 'PY64V63'
import pathlib, sys, re
def die63(m): print("[64v63] FAIL:", m, file=sys.stderr); sys.exit(1)
p63=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not p63.exists(): die63("缺失ReadingHomeActivity")
s=p63.read_text(encoding="utf-8")
if "[64v63]" in s:
    print("[64v63] 已应用，跳过"); sys.exit(0)
def rep63(old,new,cnt=1):
    global s
    if s.count(old)!=cnt: die63("锚点次数%d!=%d: %s"%(s.count(old),cnt,old[:70]))
    s=s.replace(old,new)
# token:容器40=按钮32+上下各4
rep63("private val ReadingCatChipHeight64 = ReadingBaseSpacing64 * 8 // [64v53] 分类小胶囊高32",
"private val ReadingCatChipHeight64 = ReadingBaseSpacing64 * 8 // [64v53] 分类小胶囊高32\nprivate val ReadingSegBox63 = ReadingBaseSpacing64 * 10 // [64v63] 分段容器高40=按钮32+上下4")
rep63("import androidx.compose.foundation.layout.offset // [64v59] 修构建红offset未import",
"import androidx.compose.foundation.layout.offset // [64v59] 修构建红offset未import\nimport androidx.compose.foundation.layout.statusBarsPadding // [64v63] 发现顶栏收矮")
# 发现顶栏:TopAppBar(64)换自有48高行,分段容器居左
rep63('''            if (!inReader64 && !(screen == "home" && tab != 1)) TopAppBar(title = { // [64v52] 去大标题,书架历史自有标题
                if (screen == "home") {''',
'''            if (!inReader64 && screen == "home" && tab == 1) Box( // [64v63] 发现顶栏收矮48,不再TopAppBar64
                modifier = Modifier.fillMaxWidth().statusBarsPadding()
                    .height(ReadingTouchMin64)
                    .padding(horizontal = ReadingPageSpacing64),
                contentAlignment = Alignment.CenterStart) {
                if (screen == "home") {''')
# 容器贴合:Row只横padding,按钮热区48->40,容器=40
rep63("                    Row(modifier = Modifier.padding(ReadingBaseSpacing64)) {",
"                    Row(modifier = Modifier.padding(horizontal = ReadingBaseSpacing64)) { // [64v63] 容器只横padding")
rep63('''                        listOf("小说" to false, "漫画" to true).forEach { (label, isComic) -> // [64v36][64v37][64v52] 撤听书入口,分段在顶栏
                            Box(modifier = Modifier.height(ReadingTouchMin64) // [64v57] 热区48''',
'''                        listOf("小说" to false, "漫画" to true).forEach { (label, isComic) -> // [64v36][64v37][64v52] 撤听书入口,分段在顶栏
                            Box(modifier = Modifier.height(ReadingSegBox63) // [64v63] 热区40容器40''')
# 关闭Box,详情/听书仍TopAppBar
rep63('''                } else Text(when (screen) {
                    "detail" -> detail?.title ?: "详情"
                    else -> audioDetail64?.title ?: "听书" // [64v36]
                }, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }, navigationIcon = {
                if (screen != "home") IconButton(onClick = { returnHome64() }) {
                    Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "返回")
                }
            })''',
'''                }
            } else if (!inReader64 && !(screen == "home" && tab != 1)) TopAppBar(title = { // [64v63] 详情听书顶栏不变
                Text(when (screen) {
                    "detail" -> detail?.title ?: "详情"
                    else -> audioDetail64?.title ?: "听书" // [64v36]
                }, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }, navigationIcon = {
                IconButton(onClick = { returnHome64() }) {
                    Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "返回")
                }
            })''')
# 书架/历史分段行48->40,视觉32不变
rep63("                                modifier = Modifier.height(ReadingTouchMin64) // [64v57] 热区48视觉32",
"                                modifier = Modifier.height(ReadingSegBox63) // [64v63] 行40视觉32",cnt=2)
rep63("                                        vertical = ReadingBaseSpacing64 * 7 / 2))",
"                                        vertical = ReadingBaseSpacing64 * 5 / 2)) // [64v63] 上下10凑40",cnt=2)
s2=re.sub(r"· v62", "· v63", s, count=1)
if s2==s: die63("页眉锚点未命中")
s=s2
s2=re.sub(r"(\[64v62\])(?!\s*\[64v)", r"\1[64v63]", s, count=1)
if s2==s: die63("包行标记锚点未命中")
s=s2
p63.write_text(s,encoding="utf-8",newline="\n")
print("[64v63] OK")
PY64V63

# ---- 64v64 发现页右上角配置入口:齿轮与分段对齐,源站/检查更新/清缓存/成人说明 ----
python3 << 'PY64V64'
import pathlib, sys, re
act = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = act.read_text(encoding="utf-8")
if "[64v64]" in s:
    print("[64v64] 已应用，跳过"); sys.exit(0)
def rep(old, new):
    global s
    assert s.count(old) == 1, "[64v64] FAIL anchor count %d: %s" % (s.count(old), old[:60])
    s = s.replace(old, new, 1)
rep('    var shelfChecking64 by remember { mutableStateOf(false) } // [64v20] 更新检查单飞',
    '    var shelfChecking64 by remember { mutableStateOf(false) } // [64v20] 更新检查单飞\n'
    '    var configOn64 by remember { mutableStateOf(false) } // [64v64] 配置面板\n'
    '    var configMsg64 by remember { mutableStateOf("") } // [64v64] 配置操作真实结果')
old_gear = "                }\n                }\n            } else if (!inReader64 && !(screen == \"home\" && tab != 1)) TopAppBar"
new_gear = ("                }\n"
    "                IconButton(onClick = { configOn64 = true; configMsg64 = \"\" }, // [64v64] 配置入口与分段对齐\n"
    "                    modifier = Modifier.align(Alignment.CenterEnd)\n"
    "                        .size(ReadingSegBox63)) {\n"
    "                    Icon(Icons.Filled.Settings, contentDescription = \"配置\",\n"
    "                        tint = MaterialTheme.colorScheme.onSurfaceVariant)\n"
    "                }\n"
    "                }\n"
    "            } else if (!inReader64 && !(screen == \"home\" && tab != 1)) TopAppBar")
rep(old_gear, new_gear)
panel = """    if (configOn64) androidx.compose.ui.window.Dialog( // [64v64] 配置面板弹窗层
        onDismissRequest = { configOn64 = false }) {
        Box(modifier = Modifier.fillMaxSize()) {
        Box(modifier = Modifier.fillMaxSize()
            .background(MaterialTheme.colorScheme.scrim.copy(alpha = 0.35f))
            .clickable { configOn64 = false })
        Surface(color = MaterialTheme.colorScheme.surfaceContainerHigh,
            contentColor = MaterialTheme.colorScheme.onSurface,
            shape = RoundedCornerShape(ReadingPanelCorner64),
            shadowElevation = ReadingPanelElevation64,
            modifier = Modifier.align(Alignment.BottomCenter).fillMaxWidth()
                .padding(horizontal = ReadingPageSpacing64)
                .padding(bottom = ReadingContentSpacing64)
                .clickable { }) {
            Column(modifier = Modifier.padding(ReadingPageSpacing64)) {
                Text("配置", style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold)
                Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                // [64v64] 源站列表结构,后加自定义源往列表加行
                listOf(
                    Triple("小说源", BASE64.removePrefix("https://"), true),
                    Triple("漫画源", COMIC_BASE64.removePrefix("https://"), true)
                ).forEach { (name64, addr64, cur64) ->
                    Row(verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier.fillMaxWidth()
                            .padding(vertical = ReadingCompactSpacing64)) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(name64, style = MaterialTheme.typography.bodyMedium,
                                fontWeight = FontWeight.Bold)
                            Text(addr64, style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                        if (cur64) Text("当前使用",
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.primary)
                    }
                }
                Row(verticalAlignment = Alignment.CenterVertically,
                    modifier = Modifier.fillMaxWidth()
                        .padding(vertical = ReadingCompactSpacing64)) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text("自定义源", style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                        Text("后续开放", style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                    Text("未开放", style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
                Text("成人拦截  已开启（强词直接拦、弱词组合拦）",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant)
                Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                Row(horizontalArrangement = Arrangement.spacedBy(ReadingContentSpacing64)) {
                    Button(onClick = {
                        if (shelfChecking64) configMsg64 = "正在检查更新"
                        else {
                            val due64 = shelf64.count { !isFinished64(it.status) &&
                                System.currentTimeMillis() - it.checked >=
                                6L * 60L * 60L * 1000L }
                            if (due64 == 0) configMsg64 =
                                if (shelf64.isEmpty()) "书架为空，无可检查"
                                else "6小时内已检查，无需重复"
                            else { configMsg64 = "正在检查" + due64 + "本"
                                checkShelfUpdates64() }
                        }
                    }, modifier = Modifier.weight(1f)) {
                        Text(if (shelfChecking64) "检查中" else "检查书架更新")
                    }
                    OutlinedButton(onClick = {
                        val n64 = chapterCache64.size + comicCache64.size
                        chapterCache64 = emptyMap(); chapterCacheBook64 = ""
                        comicCache64 = emptyMap(); comicCacheBook64 = ""
                        configMsg64 = "已清阅读缓存" + n64 + "章"
                    }, modifier = Modifier.weight(1f)) { Text("清理阅读缓存") }
                }
                if (configMsg64.isNotEmpty()) Text(configMsg64,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.padding(top = ReadingCompactSpacing64))
            }
        }
    }
    }
    Scaffold("""
rep('    Scaffold(\n        containerColor = if (inReader64) readerBg',
    panel + '\n        containerColor = if (inReader64) readerBg')
assert s.count('· v63') == 1
s = s.replace('· v63', '· v64', 1)
s2 = re.sub(r"(\[64v63\])(?!\s*\[64v)", r"\1[64v64]", s, count=1)
assert s2 != s
act.write_text(s2, encoding="utf-8", newline="\n")
print("[64v64] OK")
PY64V64

# ---- 64v65 翻页动效ABC自选:无/滑动/覆盖/仿真,跟手拖动,小说漫画分页共用 ----
python3 << 'PY64V65'
import pathlib, sys
act = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = act.read_text(encoding="utf-8")
if "[64v65]" in s:
    print("[64v65] 已应用，跳过"); sys.exit(0)
def rep65(old, new, cnt=1):
    global s
    if s.count(old) != cnt:
        print("[64v65] FAIL 锚点次数", s.count(old), old[:60]); sys.exit(1)
    s = s.replace(old, new, cnt)
# imports
rep65("import androidx.compose.runtime.rememberCoroutineScope",
 "import androidx.compose.runtime.rememberCoroutineScope\nimport androidx.compose.animation.core.Animatable // [64v65]\nimport androidx.compose.animation.core.tween // [64v65]")
# state + prefs
rep65('var novelDragX64 by remember { mutableStateOf(0f) }',
 'var novelDragX64 by remember { mutableStateOf(0f) }\n    var turnStyle64 by remember { mutableStateOf(prefInt42(prefs, "turnstyle", 1).coerceIn(0, 3)) } // [64v65] 0无1滑动2覆盖3仿真默认滑动\n    val turnOff64 = remember { Animatable(0f) } // [64v65] 翻页位移\n    var turnBusy64 by remember { mutableStateOf(false) } // [64v65] 动画中防连点')
rep65('.putBoolean("comiccrop", comicCrop64).apply()',
 '.putBoolean("comiccrop", comicCrop64).putInt("turnstyle", turnStyle64).apply() // [64v65]')
# animate helper before novelTurnPage64
rep65("    // [64v33] 小说翻页:页内翻/章末下一章/章首上一章末页;模式切换位置对应",
 """    // [64v65] 翻页动效:滑动整页位移/覆盖新页盖入带影/仿真rotationY弯曲近似(非真卷页)
    fun animateTurn65(dir: Int, comic: Boolean) {
        if (turnBusy64) return
        if (turnStyle64 == 0) {
            if (comic) comicTurnPage64(dir) else novelTurnPage64(dir); return
        }
        turnBusy64 = true
        scope.launch {
            val w65 = 900f
            try {
                turnOff64.animateTo(-dir * w65, tween(180)) // [64v65] 旧页滑出
                if (comic) comicTurnPage64(dir) else novelTurnPage64(dir)
                turnOff64.snapTo(dir * w65) // [64v65] 新页从方向侧入
                turnOff64.animateTo(0f, tween(220))
            } finally { turnOff64.snapTo(0f); turnBusy64 = false }
        }
    }
    // [64v33] 小说翻页:页内翻/章末下一章/章首上一章末页;模式切换位置对应""")
# drag end + volume key route through animate
rep65("if (dir64 != 0) novelTurnPage64(dir64)",
 "if (dir64 != 0) animateTurn65(dir64, false) // [64v65]")
rep65("if (dir64 != 0) comicTurnPage64(dir64)",
 "if (dir64 != 0) animateTurn65(dir64, true) // [64v65]")
rep65("if (!repeat64) novelTurnPage64(dir64); true",
 "if (!repeat64) animateTurn65(dir64, false); true // [64v65] 音量键同动效")
rep65("if (!repeat64) comicTurnPage64(dir64); true",
 "if (!repeat64) animateTurn65(dir64, true); true // [64v65] 音量键同动效")
# novel page graphicsLayer on Column
rep65("""                        Column(modifier = Modifier.fillMaxSize()
                            .padding(top = ReadingReaderTop64, // [64v61] 全屏顶8""",
 """                        Column(modifier = Modifier.fillMaxSize()
                            .graphicsLayer { // [64v65] 跟手+动效位移,仿真弯曲近似
                                val off65 = novelDragX64 + turnOff64.value
                                translationX = if (turnStyle64 == 0) 0f else off65
                                if (turnStyle64 == 3) {
                                    rotationY = (off65 / 900f * 32f).coerceIn(-32f, 32f)
                                    cameraDistance = 18f * density
                                    shadowElevation = kotlin.math.abs(off65) / 40f
                                } else if (turnStyle64 == 2) {
                                    shadowElevation = kotlin.math.abs(off65) / 30f // [64v65] 覆盖边缘影
                                }
                            }
                            .padding(top = ReadingReaderTop64, // [64v61] 全屏顶8""")
# comic image translation add turnOff + rotation
rep65("""                                        .graphicsLayer(scaleX = comicScale64,
                                            scaleY = comicScale64,
                                            translationX = comicPanX64 + comicDragX64,
                                            translationY = comicPanY64),""",
 """                                        .graphicsLayer(scaleX = comicScale64,
                                            scaleY = comicScale64,
                                            translationX = comicPanX64 + comicDragX64 +
                                                if (turnStyle64 == 0) 0f else turnOff64.value, // [64v65]
                                            translationY = comicPanY64,
                                            rotationY = if (turnStyle64 == 3)
                                                ((comicDragX64 + turnOff64.value) / 900f * 32f)
                                                    .coerceIn(-32f, 32f) else 0f), // [64v65] 仿真近似""")
# settings rows: novel after 阅读模式 row block anchor font row; comic after 裁白边 anchor hint
row65 = """
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.fillMaxWidth()
                                        .horizontalScroll(rememberScrollState())) { // [64v65] 翻页动效自选
                                    Text("翻页动效", color = readerFg,
                                        style = MaterialTheme.typography.labelLarge)
                                    listOf("无", "滑动", "覆盖", "仿真")
                                        .forEachIndexed { i, s65 ->
                                        TextButton(onClick = { turnStyle64 = i; savePrefs() },
                                            modifier = Modifier.height(ReadingTouchMin64)
                                                .widthIn(min = ReadingChipHeight64 * 2).clip(RoundedCornerShape(ReadingChipHeight64 / 2)).chipTouch57(if (turnStyle64 == i) readerFg else Color.Transparent, readerLine64, ReadingChipHeight64).semantics(mergeDescendants = true) { selected = (turnStyle64 == i) }) {
                                            Text(s65, color = if (turnStyle64 == i) readerBg
                                                else readerMuted64,
                                                fontWeight = if (turnStyle64 == i)
                                                    FontWeight.Bold else FontWeight.Normal)
                                        }
                                    }
                                }
                                Text("滚动模式不适用翻页动效", color = readerMuted64,
                                    style = MaterialTheme.typography.bodySmall) // [64v65]
"""
rep65('                                Row(verticalAlignment = Alignment.CenterVertically) {\n                                    Text("字体", color = readerFg,',
 row65 + '                                Row(verticalAlignment = Alignment.CenterVertically) {\n                                    Text("字体", color = readerFg,')
rep65('                                        if (comicMode64 == 0) Text(',
 row65 + '                                        if (comicMode64 == 0) Text(')
# header version
import re
s2 = re.sub(r"· v64", "· v65", s, count=1)
if s2 == s: print("[64v65] FAIL 页眉"); sys.exit(1)
s = s2
s2 = re.sub(r"(\[64v64\])(?!\s*\[64v)", r"\1[64v65]", s, count=1)
if s2 == s: print("[64v65] FAIL 包行"); sys.exit(1)
s = s2
act.write_text(s, encoding="utf-8", newline="\n")
print("[64v65] OK")
PY64V65

# ---- 64v66 设置卡大厂排版:标签定宽64/选项等分格/分组分割/滑杆数值右对齐,小说漫画同口径只排版 ----
python3 << 'PY64V66'
import pathlib, sys, re
act = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = act.read_text(encoding="utf-8")
if "[64v66]" in s:
    print("[64v66] 已应用，跳过"); sys.exit(0)
def rep66(old, new, cnt=1):
    global s
    if s.count(old) != cnt:
        print("[64v66] FAIL 锚点次数", s.count(old), old[:70]); sys.exit(1)
    s = s.replace(old, new, cnt)
# tokens: 标签定宽64, 组间留白16
rep66("private val ReadingStatusRow64 = ReadingBaseSpacing64 * 7 // [64v61] 底部只留时间电量状态行28",
 "private val ReadingStatusRow64 = ReadingBaseSpacing64 * 7 // [64v61] 底部只留时间电量状态行28\nprivate val ReadingSetLabel64 = ReadingBaseSpacing64 * 16 // [64v66] 设置标签定宽64\nprivate val ReadingSetGroupGap64 = ReadingBaseSpacing64 * 4 // [64v66] 设置组间留白16")

SHORT66 = {"音量键滚屏": "音量键", "屏幕常亮": "常亮", "自动滚动": "自动滚",
           "阅读模式": "模式", "翻页动效": "翻页"}
def panel66(seg, name):
    orig = seg
    # 1) 标签定宽64左对齐,长标签短称完整显示
    def lab66(m):
        t = SHORT66.get(m.group(1), m.group(1))
        return ('Text("' + t + '", color = readerFg, maxLines = 1, softWrap = false,\n'
                + m.group(2) + 'style = MaterialTheme.typography.labelLarge,\n'
                + m.group(2) + 'modifier = Modifier.width(ReadingSetLabel64)) // [64v66] 标签定宽64')
    seg, n = re.subn(r'Text\("([^"]+)", color = readerFg,\n(\s*)style = MaterialTheme\.typography\.labelLarge\)', lab66, seg)
    print("[64v66]", name, "标签", n)
    if n < 4: print("[64v66] FAIL 标签过少", name, n); sys.exit(1)
    # 2) 行统一:整宽+选项间隔8(视觉行距=热区48-胶囊36=12)
    seg = seg.replace("Row(verticalAlignment = Alignment.CenterVertically) {",
        "Row(verticalAlignment = Alignment.CenterVertically, // [64v66] 设置行统一\n"
        "                                    modifier = Modifier.fillMaxWidth(),\n"
        "                                    horizontalArrangement = Arrangement.spacedBy(ReadingCompactSpacing64)) {")
    seg = re.sub(r"Row\(verticalAlignment = Alignment\.CenterVertically,\s*\n\s*modifier = Modifier\.fillMaxWidth\(\)\s*\n\s*\.horizontalScroll\(rememberScrollState\(\)\)\) \{[^\n]*",
        "Row(verticalAlignment = Alignment.CenterVertically, // [64v66] 等分格不横滑\n"
        "                                    modifier = Modifier.fillMaxWidth(),\n"
        "                                    horizontalArrangement = Arrangement.spacedBy(ReadingCompactSpacing64)) {", seg)
    seg = re.sub(r"Row\(verticalAlignment = Alignment\.CenterVertically,\s*\n\s*modifier = Modifier\.fillMaxWidth\(\)\) \{",
        "Row(verticalAlignment = Alignment.CenterVertically, // [64v66] 设置行统一\n"
        "                                    modifier = Modifier.fillMaxWidth(),\n"
        "                                    horizontalArrangement = Arrangement.spacedBy(ReadingCompactSpacing64)) {", seg)
    # 3) 选项等分格:去最小宽,加weight;已有weight(背景)不重复
    seg = seg.replace(".widthIn(min = ReadingChipHeight64 * 2)", "")
    seg, n = re.subn(r"modifier = Modifier\.height\(ReadingTouchMin64\)",
                     "modifier = Modifier.weight(1f).height(ReadingTouchMin64)", seg)
    print("[64v66]", name, "等分格", n)
    # 4) 选项内边距收小防截断:删旧contentPadding,统一加
    seg = re.sub(r"contentPadding = PaddingValues\(\s*\n?\s*horizontal = Reading(?:Base|Compact)Spacing64\),\s*\n\s*", "", seg)
    seg = seg.replace("TextButton(onClick = {",
        "TextButton(contentPadding = PaddingValues(horizontal = ReadingBaseSpacing64), onClick = { // [64v66] 胶囊内边距4防截断\n"
        "                                            ")
    # 5) 背景名短称+字号14
    seg = seg.replace("Text(b.name, maxLines = 1, softWrap = false,",
        "Text(if (b.name == \"跟随主题\") \"跟随\" else b.name, maxLines = 1, softWrap = false, // [64v66] 短称完整显示")
    seg = seg.replace("style = MaterialTheme.typography.labelMedium)\n                                                }\n                                            }\n                                        }\n                                    }\n                                }",
        "style = MaterialTheme.typography.labelLarge)\n                                                }\n                                            }\n                                        }\n                                    }\n                                }")
    if seg == orig:
        print("[64v66] FAIL 面板未改", name); sys.exit(1)
    return seg

# 漫画面板切片
c0 = s.find("if (comicSetOn64) Surface(")
c1 = s.find("Surface(color = readerBg, contentColor = readerFg,\n                                shadowElevation", c0)
if c0 < 0 or c1 < 0: print("[64v66] FAIL 漫画面板切片"); sys.exit(1)
s = s[:c0] + panel66(s[c0:c1], "漫画") + s[c1:]
# 小说面板切片
n0 = s.find("if (setOn) Surface(")
n1 = s.find("Surface(color = readerBg, contentColor = readerFg,\n                            shadowElevation", n0)
if n0 < 0 or n1 < 0: print("[64v66] FAIL 小说面板切片"); sys.exit(1)
s = s[:n0] + panel66(s[n0:n1], "小说") + s[n1:]

# 亮度单按钮不拉满:恢复定宽靠右
rep66("TextButton(contentPadding = PaddingValues(horizontal = ReadingBaseSpacing64), onClick = { // [64v66] 胶囊内边距4防截断\n"
      "                                             brightness64 = -1f; savePrefs() },\n"
      "                                        modifier = Modifier.weight(1f).height(ReadingTouchMin64)",
      "Spacer(modifier = Modifier.weight(1f)) // [64v66] 亮度跟随靠右不定宽拉满\n"
      "                                    TextButton(contentPadding = PaddingValues(horizontal = ReadingContentSpacing64), onClick = { brightness64 = -1f; savePrefs() },\n"
      "                                        modifier = Modifier.height(ReadingTouchMin64)")

# 分组标题:组间留白16+底距8,显示/阅读前加分割线
for g in ["排版", "显示", "阅读"]:
    rep66('Text("' + g + '", color = readerMuted64, // [64v48] 设置分组\n'
          '                                    style = MaterialTheme.typography.labelMedium,\n'
          '                                    modifier = Modifier.padding(top = ReadingContentSpacing64))',
          ('HorizontalDivider(color = readerLine64, // [64v66] 组间分割线\n'
           '                                    modifier = Modifier.padding(top = ReadingSetGroupGap64))\n'
           '                                ' if g != "排版" else '') +
          'Text("' + g + '", color = readerMuted64, // [64v48][64v66] 设置分组\n'
          '                                    style = MaterialTheme.typography.labelMedium,\n'
          '                                    modifier = Modifier.padding(top = ReadingSetGroupGap64,\n'
          '                                        bottom = ReadingCompactSpacing64))')
rep66('Text("漫画阅读", color = readerMuted64, // [64v48] 设置分组\n'
      '                                            style = MaterialTheme.typography.labelMedium)',
      'Text("漫画阅读", color = readerMuted64, // [64v48][64v66] 设置分组\n'
      '                                            style = MaterialTheme.typography.labelMedium,\n'
      '                                            modifier = Modifier.padding(bottom = ReadingCompactSpacing64))')

# 滑杆行:字号标签+数值右对齐
rep66('Text("字号 " + fontSp.toInt(), color = readerFg,\n'
      '                                    style = MaterialTheme.typography.labelLarge)',
      'Row(verticalAlignment = Alignment.CenterVertically, // [64v66] 滑杆标签数值右对齐\n'
      '                                    modifier = Modifier.fillMaxWidth()) {\n'
      '                                    Text("字号", color = readerFg, maxLines = 1,\n'
      '                                        style = MaterialTheme.typography.labelLarge,\n'
      '                                        modifier = Modifier.width(ReadingSetLabel64))\n'
      '                                    Spacer(modifier = Modifier.weight(1f))\n'
      '                                    Text(fontSp.toInt().toString(), color = readerMuted64,\n'
      '                                        style = MaterialTheme.typography.labelLarge)\n'
      '                                }')
# 亮度数值:滑杆上方右对齐百分比/跟随
rep66('ReadingSlider64(label58 = "亮度"',
      'Row(verticalAlignment = Alignment.CenterVertically, // [64v66] 亮度数值右对齐\n'
      '                                    modifier = Modifier.fillMaxWidth()) {\n'
      '                                    Spacer(modifier = Modifier.weight(1f))\n'
      '                                    Text(if (brightness64 < 0f) "跟随系统"\n'
      '                                        else (brightness64 * 100).toInt().toString() + "%",\n'
      '                                        color = readerMuted64,\n'
      '                                        style = MaterialTheme.typography.labelLarge)\n'
      '                                }\n'
      '                                ReadingSlider64(label58 = "亮度"')

# 面板内滚底部留白不切行:两面板滚动列底加Spacer(锚速度行/漫画背景行后闭合)
rep66("                                }\n                                }\n                            }\n                        }\n                        Surface(color = readerBg, contentColor = readerFg,\n                            shadowElevation",
      "                                }\n                                Spacer(modifier = Modifier.height(ReadingContentSpacing64)) // [64v66] 底部不切行\n                                }\n                            }\n                        }\n                        Surface(color = readerBg, contentColor = readerFg,\n                            shadowElevation")
# 小说背景字号14(漫画已由面板变换命中)
s2, n66 = re.subn(r"(Text\(if \(b\.name == \"跟随主题\"\).{0,600}?style = MaterialTheme\.typography\.)labelMedium", r"\1labelLarge", s, flags=re.S)
# 上式跨段风险:只允许紧邻背景文本的style,计数须1(漫画已是labelLarge)
if n66 != 1: print("[64v66] FAIL 背景字号", n66); sys.exit(1)
s = s2
# 漫画面板底部留白不切行
rep66("                                        }\n                                    }\n                                }\n                            }\n                            Surface(color = readerBg, contentColor = readerFg,\n                                shadowElevation",
      "                                        }\n                                    Spacer(modifier = Modifier.height(ReadingContentSpacing64)) // [64v66] 底部不切行\n                                    }\n                                }\n                            }\n                            Surface(color = readerBg, contentColor = readerFg,\n                                shadowElevation")
# 速度行去横滑(等分格weight与横滑冲突)
rep66("Row(verticalAlignment = Alignment.CenterVertically, // [64v57] 窄屏横滑\n"
      "                                    modifier = Modifier.fillMaxWidth()\n"
      "                                        .horizontalScroll(rememberScrollState())) {",
      "Row(verticalAlignment = Alignment.CenterVertically, // [64v57][64v66] 速度等分格不横滑\n"
      "                                    modifier = Modifier.fillMaxWidth(),\n"
      "                                    horizontalArrangement = Arrangement.spacedBy(ReadingCompactSpacing64)) {")
# 页眉版本
s2 = re.sub(r"· v65", "· v66", s, count=1)
if s2 == s: print("[64v66] FAIL 页眉"); sys.exit(1)
s = s2
s2 = re.sub(r"(\[64v65\])(?!\s*\[64v)", r"\1[64v66]", s, count=1)
if s2 == s: print("[64v66] FAIL 包行"); sys.exit(1)
s = s2
act.write_text(s, encoding="utf-8", newline="\n")
print("[64v66] OK")
PY64V66

# ---- 64v67 书柜书架:搬compose-lab(MIT)Bookshelf感观,橡木层板/书立层板/书后阴影/暖光背板,书架历史同柜 ----
python3 << 'PY64V67'
import pathlib, sys
act = pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
s = act.read_text(encoding="utf-8")
if "[64v67]" in s:
    print("[64v67] 已应用，跳过"); sys.exit(0)
def rep67(old, new):
    global s
    if s.count(old) != 1:
        print("[64v67] FAIL 锚点次数", s.count(old), old[:70]); sys.exit(1)
    s = s.replace(old, new, 1)

# 封面投影import
rep67("import androidx.compose.ui.draw.clip\n",
      "import androidx.compose.ui.draw.clip\nimport androidx.compose.ui.draw.shadow // [64v67] 书柜封面投影\n")

# 书柜材质色(固定暖木色属材质例外:深浅主题同柜,柜内文字奶油色保对比)+柜体/层板/空柜组件
rep67("private val ReadingSetGroupGap64 = ReadingBaseSpacing64 * 4 // [64v66] 设置组间留白16\n",
"""private val ReadingSetGroupGap64 = ReadingBaseSpacing64 * 4 // [64v66] 设置组间留白16
// [64v67] 书柜材质色例外:橡木/背板为实物材质,深浅主题同柜;柜内文字奶油色对深背板保对比
private val ReadingShelfWood67 = Color(0xFF6B4E33)
private val ReadingShelfWoodDark67 = Color(0xFF4E3823)
private val ReadingShelfWoodLight67 = Color(0xFF8A6844)
private val ReadingShelfBack67 = Color(0xFF2E2117)
private val ReadingShelfBackTop67 = Color(0xFF3A2A1C)
private val ReadingShelfCream67 = Color(0xFFF5EEE2)
private val ReadingShelfMuted67 = Color(0xFFC9B79C)
private val ReadingShelfAmber67 = Color(0xFFD9B26A)
private val ReadingShelfTrack67 = Color(0xFF5A4A38)
private val ReadingShelfFrame67 = ReadingBaseSpacing64 * 3 // [64v67] 柜框板厚12
private val ReadingShelfCorner67 = ReadingBaseSpacing64 * 3 // [64v67] 柜体圆角12
private val ReadingShelfPlankFace67 = ReadingBaseSpacing64 * 5 / 2 // [64v67] 层板前脸10

// [64v67] 整柜木框:顶/底板横贯,侧板纵贯,内里暖光背板渐变
@Composable
private fun ReadingShelfFrame67(modifier: Modifier = Modifier,
    content: @Composable () -> Unit) {
    Column(modifier = modifier.clip(RoundedCornerShape(ReadingShelfCorner67))
        .background(ReadingShelfWoodDark67)) {
        Box(modifier = Modifier.fillMaxWidth().height(ReadingShelfFrame67)
            .background(Brush.verticalGradient(listOf(
                ReadingShelfWoodLight67, ReadingShelfWood67))))
        Row(modifier = Modifier.weight(1f)) {
            Box(modifier = Modifier.width(ReadingShelfFrame67).fillMaxHeight()
                .background(Brush.horizontalGradient(listOf(
                    ReadingShelfWoodDark67, ReadingShelfWood67))))
            Box(modifier = Modifier.weight(1f).fillMaxHeight()
                .background(Brush.verticalGradient(listOf(
                    ReadingShelfBackTop67, ReadingShelfBack67)))) { content() }
            Box(modifier = Modifier.width(ReadingShelfFrame67).fillMaxHeight()
                .background(Brush.horizontalGradient(listOf(
                    ReadingShelfWood67, ReadingShelfWoodDark67))))
        }
        Box(modifier = Modifier.fillMaxWidth().height(ReadingShelfFrame67)
            .background(Brush.verticalGradient(listOf(
                ReadingShelfWood67, ReadingShelfWoodDark67))))
    }
}

// [64v67] 层板:顶光面+前脸+下阴影,横贯柜内宽随排走
@Composable
private fun ReadingShelfPlank67() {
    Column(modifier = Modifier.fillMaxWidth()) {
        Box(modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64)
            .background(ReadingShelfWoodLight67))
        Box(modifier = Modifier.fillMaxWidth().height(ReadingShelfPlankFace67)
            .background(Brush.verticalGradient(listOf(
                ReadingShelfWood67, ReadingShelfWoodDark67))))
        Box(modifier = Modifier.fillMaxWidth().height(ReadingBaseSpacing64)
            .background(Color.Black.copy(alpha = 0.45f)))
    }
}

// [64v67] 空柜:两层空层板+提示+去发现,不是空白页
@Composable
private fun ReadingShelfEmpty67(text67: String, onGo67: () -> Unit,
    icon67: @Composable () -> Unit) {
    ReadingShelfFrame67(modifier = Modifier.fillMaxSize()
        .padding(horizontal = ReadingPageSpacing64,
            bottom = ReadingPageSpacing64)) {
        Column(modifier = Modifier.fillMaxSize()) {
            Column(modifier = Modifier.weight(1f).fillMaxWidth()
                .padding(horizontal = ReadingPageSpacing64),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center) {
                icon67()
                Spacer(modifier = Modifier.height(ReadingContentSpacing64))
                Text(text67, color = ReadingShelfMuted67,
                    textAlign = TextAlign.Center)
                TextButton(onClick = onGo67,
                    colors = ButtonDefaults.textButtonColors(
                        contentColor = ReadingShelfAmber67),
                    modifier = Modifier.height(ReadingTouchMin64)) {
                    Text("去发现")
                }
            }
            ReadingShelfPlank67()
            Spacer(modifier = Modifier.weight(1f))
            ReadingShelfPlank67()
            Spacer(modifier = Modifier.height(ReadingPageSpacing64))
        }
    }
}
""")

# 书架段:空态+网格整段换书柜(封面行立层板,书名进度层板下),数据/点击/长按/红点不变
a67 = s.find("                    if (shelfShown51.isEmpty())")
b67 = s.find("                tab == 2 ->")
if a67 < 0 or b67 < 0 or b67 <= a67: print("[64v67] FAIL 书架切片"); sys.exit(1)
old67 = s[a67:b67]
if "shelf-row57" not in old67 or old67.count("combinedClickable") != 1:
    print("[64v67] FAIL 书架旧段核对"); sys.exit(1)
shelf67 = '''                    if (shelfShown51.isEmpty()) ReadingShelfEmpty67( // [64v67] 空柜
                        if (shelfComic64) "漫画书架还是空的，去发现页挑一本加入"
                        else "小说书架还是空的，去发现页挑一本加入",
                        onGo67 = { tab = 1 }) {
                        Icon(Icons.Filled.Book, contentDescription = null,
                            modifier = Modifier.size(ReadingTouchMin64),
                            tint = ReadingShelfMuted67)
                    } else ReadingShelfFrame67(modifier = Modifier.fillMaxSize() // [64v67] 书柜
                        .padding(horizontal = ReadingPageSpacing64,
                            bottom = ReadingPageSpacing64)) {
                        LazyColumn(modifier = Modifier.fillMaxSize(),
                            verticalArrangement = Arrangement
                                .spacedBy(ReadingPageSpacing64),
                            contentPadding = PaddingValues(
                                top = ReadingContentSpacing64,
                                bottom = ReadingPageSpacing64)) {
                            itemsIndexed(shelfShown51.chunked(4), // [64v57] 行key按行位
                                key = { i57, _ -> "shelf-row57-" + i57 }) { _, row51 ->
                                Column {
                                    Row(horizontalArrangement = Arrangement
                                        .spacedBy(ReadingContentSpacing64),
                                        verticalAlignment = Alignment.Bottom,
                                        modifier = Modifier.padding(
                                            horizontal = ReadingContentSpacing64)) {
                                        row51.forEach { entry ->
                                            var menu51 by remember(entry.url) {
                                                mutableStateOf(false) }
                                            Box(modifier = Modifier.weight(1f)
                                                .combinedClickable(
                                                    onClick = {
                                                        openBook(Book64(entry.title,
                                                            entry.author, entry.cover,
                                                            entry.url,
                                                            category = entry.category,
                                                            kind = entry.kind))
                                                    },
                                                    onLongClickLabel = "更多操作",
                                                    onLongClick = { menu51 = true })) {
                                                AsyncImage(model = safeCover64(
                                                    entry.title, entry.author,
                                                    entry.category, entry.cover),
                                                    contentDescription = entry.title,
                                                    modifier = Modifier.fillMaxWidth()
                                                        .aspectRatio(
                                                            ReadingCoverAspectRatio64)
                                                        .shadow(ReadingCompactSpacing64,
                                                            RoundedCornerShape(
                                                                topStart =
                                                                    ReadingCoverCornerSmall64,
                                                                topEnd =
                                                                    ReadingCoverCornerSmall64,
                                                                bottomEnd =
                                                                    ReadingBaseSpacing64 / 2,
                                                                bottomStart =
                                                                    ReadingBaseSpacing64 / 2))
                                                        .clip(RoundedCornerShape(
                                                            topStart =
                                                                ReadingCoverCornerSmall64,
                                                            topEnd =
                                                                ReadingCoverCornerSmall64,
                                                            bottomEnd =
                                                                ReadingBaseSpacing64 / 2,
                                                            bottomStart =
                                                                ReadingBaseSpacing64 / 2))
                                                        .background(MaterialTheme
                                                            .colorScheme
                                                            .surfaceContainerHigh),
                                                    error = ColorPainter(MaterialTheme
                                                        .colorScheme
                                                        .surfaceContainerHigh),
                                                    contentScale = ContentScale.Crop)
                                                Box(modifier = Modifier
                                                    .align(Alignment.CenterStart)
                                                    .width(ReadingCompactSpacing64)
                                                    .fillMaxHeight()
                                                    .background(Brush
                                                        .horizontalGradient(listOf(
                                                            Color.Black.copy(
                                                                alpha = 0.38f),
                                                            Color.Transparent))))
                                                if (entry.newChapters > 0) Box(
                                                    modifier = Modifier
                                                        .align(Alignment.TopEnd)
                                                        .padding(
                                                            ReadingCompactSpacing64)
                                                        .size(ReadingBaseSpacing64 * 2)
                                                        .clip(CircleShape)
                                                        .background(MaterialTheme
                                                            .colorScheme.error))
                                                DropdownMenu(expanded = menu51,
                                                    onDismissRequest = {
                                                        menu51 = false }) {
                                                    DropdownMenuItem(
                                                        text = { Text("查看详情") },
                                                        onClick = {
                                                            menu51 = false
                                                            openBook(Book64(
                                                                entry.title,
                                                                entry.author,
                                                                entry.cover, entry.url,
                                                                category =
                                                                    entry.category,
                                                                kind = entry.kind))
                                                        })
                                                    DropdownMenuItem(
                                                        text = { Text("移出书架") },
                                                        onClick = {
                                                            menu51 = false
                                                            shelfRemoveAsk57 =
                                                                entry.url to entry.title
                                                        })
                                                }
                                            }
                                        }
                                        repeat(4 - row51.size) {
                                            Spacer(modifier = Modifier.weight(1f))
                                        }
                                    }
                                    ReadingShelfPlank67() // [64v67] 书立层板
                                    Row(horizontalArrangement = Arrangement
                                        .spacedBy(ReadingContentSpacing64),
                                        verticalAlignment = Alignment.Top,
                                        modifier = Modifier.padding(
                                            horizontal = ReadingContentSpacing64,
                                            top = ReadingCompactSpacing64)) {
                                        row51.forEach { entry ->
                                            val readIdx = prefInt42(prefs,
                                                "chapter:" + entry.url, -1)
                                            var menu67 by remember(entry.url + "#label") {
                                                mutableStateOf(false) }
                                            Column(modifier = Modifier.weight(1f)
                                                .combinedClickable(
                                                    onClick = {
                                                        openBook(Book64(entry.title,
                                                            entry.author, entry.cover,
                                                            entry.url,
                                                            category = entry.category,
                                                            kind = entry.kind))
                                                    },
                                                    onLongClickLabel = "更多操作",
                                                    onLongClick = { menu67 = true })) {
                                                Text(entry.title, maxLines = 2,
                                                    overflow = TextOverflow.Ellipsis,
                                                    fontWeight = FontWeight.Bold,
                                                    color = ReadingShelfCream67,
                                                    style = MaterialTheme.typography
                                                        .bodyMedium)
                                                if (entry.total > 0 && readIdx >= 0) {
                                                    val frac51 = ((readIdx + 1)
                                                        .toFloat() / entry.total)
                                                        .coerceIn(0f, 1f)
                                                    LinearProgressIndicator(
                                                        progress = { frac51 },
                                                        color = ReadingShelfAmber67,
                                                        trackColor =
                                                            ReadingShelfTrack67,
                                                        modifier = Modifier
                                                            .fillMaxWidth()
                                                            .padding(top =
                                                                ReadingCompactSpacing64))
                                                    Text((frac51 * 100).toInt()
                                                        .toString() + "% · 第" +
                                                        (readIdx + 1)
                                                            .coerceAtMost(entry.total) +
                                                        "/" + entry.total + "章",
                                                        maxLines = 1,
                                                        overflow =
                                                            TextOverflow.Ellipsis,
                                                        color = ReadingShelfMuted67,
                                                        style = MaterialTheme
                                                            .typography.bodySmall)
                                                } else Text(if (readIdx >= 0)
                                                    "读到第" + (readIdx + 1) + "章"
                                                    else "未开始",
                                                    maxLines = 1,
                                                    overflow = TextOverflow.Ellipsis,
                                                    color = ReadingShelfMuted67,
                                                    style = MaterialTheme.typography
                                                        .bodySmall)
                                                DropdownMenu(expanded = menu67,
                                                    onDismissRequest = {
                                                        menu67 = false }) {
                                                    DropdownMenuItem(
                                                        text = { Text("查看详情") },
                                                        onClick = {
                                                            menu67 = false
                                                            openBook(Book64(
                                                                entry.title,
                                                                entry.author,
                                                                entry.cover, entry.url,
                                                                category =
                                                                    entry.category,
                                                                kind = entry.kind))
                                                        })
                                                    DropdownMenuItem(
                                                        text = { Text("移出书架") },
                                                        onClick = {
                                                            menu67 = false
                                                            shelfRemoveAsk57 =
                                                                entry.url to entry.title
                                                        })
                                                }
                                            }
                                        }
                                        repeat(4 - row51.size) {
                                            Spacer(modifier = Modifier.weight(1f))
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
'''
s = s[:a67] + shelf67 + s[b67:]

# 历史段:同书柜一致(封面行立层板,章名时间层板下),点击续读/长按删除不变
a67 = s.find("                    if (historyShown51.isEmpty())")
b67 = s.find("                    if (clearHistoryAsk64)")
if a67 < 0 or b67 < 0 or b67 <= a67: print("[64v67] FAIL 历史切片"); sys.exit(1)
old67 = s[a67:b67]
if "history-row57" not in old67 or old67.count("combinedClickable") != 1:
    print("[64v67] FAIL 历史旧段核对"); sys.exit(1)
hist67 = '''                    if (historyShown51.isEmpty()) ReadingShelfEmpty67( // [64v67] 空柜
                        if (historyComic64) "还没有漫画阅读历史，打开一章就会记在这里"
                        else "还没有小说阅读历史，打开一章就会记在这里",
                        onGo67 = { tab = 1 }) {
                        Icon(Icons.Filled.History, contentDescription = null,
                            modifier = Modifier.size(ReadingTouchMin64),
                            tint = ReadingShelfMuted67)
                    } else ReadingShelfFrame67(modifier = Modifier.fillMaxSize() // [64v67] 书柜
                        .padding(horizontal = ReadingPageSpacing64,
                            bottom = ReadingPageSpacing64)) {
                        LazyColumn(modifier = Modifier.fillMaxSize(),
                            verticalArrangement = Arrangement
                                .spacedBy(ReadingPageSpacing64),
                            contentPadding = PaddingValues(
                                top = ReadingContentSpacing64,
                                bottom = ReadingPageSpacing64)) {
                            itemsIndexed(historyShown51.chunked(4), // [64v57] 行key按行位
                                key = { i57, _ -> "history-row57-" + i57 }) { _, row51 ->
                                Column {
                                    Row(horizontalArrangement = Arrangement
                                        .spacedBy(ReadingContentSpacing64),
                                        verticalAlignment = Alignment.Bottom,
                                        modifier = Modifier.padding(
                                            horizontal = ReadingContentSpacing64)) {
                                        row51.forEach { entry ->
                                            var menu51 by remember(entry.url) {
                                                mutableStateOf(false) }
                                            Box(modifier = Modifier.weight(1f)
                                                .combinedClickable(
                                                    onClick = {
                                                        openBook(Book64(entry.title,
                                                            entry.author, entry.cover,
                                                            entry.url,
                                                            kind = entry.kind))
                                                        pendingChapter64 =
                                                            entry.chapterIdx
                                                        pendingUrl64 = entry.url
                                                    },
                                                    onLongClickLabel = "更多操作",
                                                    onLongClick = { menu51 = true })) {
                                                AsyncImage(model = safeCover64(
                                                    entry.title, entry.author, "",
                                                    entry.cover),
                                                    contentDescription = entry.title,
                                                    modifier = Modifier.fillMaxWidth()
                                                        .aspectRatio(
                                                            ReadingCoverAspectRatio64)
                                                        .shadow(ReadingCompactSpacing64,
                                                            RoundedCornerShape(
                                                                topStart =
                                                                    ReadingCoverCornerSmall64,
                                                                topEnd =
                                                                    ReadingCoverCornerSmall64,
                                                                bottomEnd =
                                                                    ReadingBaseSpacing64 / 2,
                                                                bottomStart =
                                                                    ReadingBaseSpacing64 / 2))
                                                        .clip(RoundedCornerShape(
                                                            topStart =
                                                                ReadingCoverCornerSmall64,
                                                            topEnd =
                                                                ReadingCoverCornerSmall64,
                                                            bottomEnd =
                                                                ReadingBaseSpacing64 / 2,
                                                            bottomStart =
                                                                ReadingBaseSpacing64 / 2))
                                                        .background(MaterialTheme
                                                            .colorScheme
                                                            .surfaceContainerHigh),
                                                    error = ColorPainter(MaterialTheme
                                                        .colorScheme
                                                        .surfaceContainerHigh),
                                                    contentScale = ContentScale.Crop)
                                                Box(modifier = Modifier
                                                    .align(Alignment.CenterStart)
                                                    .width(ReadingCompactSpacing64)
                                                    .fillMaxHeight()
                                                    .background(Brush
                                                        .horizontalGradient(listOf(
                                                            Color.Black.copy(
                                                                alpha = 0.38f),
                                                            Color.Transparent))))
                                                DropdownMenu(expanded = menu51,
                                                    onDismissRequest = {
                                                        menu51 = false }) {
                                                    DropdownMenuItem(
                                                        text = { Text("查看详情") },
                                                        onClick = {
                                                            menu51 = false
                                                            openBook(Book64(
                                                                entry.title,
                                                                entry.author,
                                                                entry.cover, entry.url,
                                                                kind = entry.kind))
                                                        })
                                                    DropdownMenuItem(
                                                        text = { Text("删除记录") },
                                                        onClick = {
                                                            menu51 = false
                                                            historyDeleteAsk57 =
                                                                entry.url to entry.title
                                                        })
                                                }
                                            }
                                        }
                                        repeat(4 - row51.size) {
                                            Spacer(modifier = Modifier.weight(1f))
                                        }
                                    }
                                    ReadingShelfPlank67() // [64v67] 书立层板
                                    Row(horizontalArrangement = Arrangement
                                        .spacedBy(ReadingContentSpacing64),
                                        verticalAlignment = Alignment.Top,
                                        modifier = Modifier.padding(
                                            horizontal = ReadingContentSpacing64,
                                            top = ReadingCompactSpacing64)) {
                                        row51.forEach { entry ->
                                            var menu67 by remember(entry.url + "#label") {
                                                mutableStateOf(false) }
                                            Column(modifier = Modifier.weight(1f)
                                                .combinedClickable(
                                                    onClick = {
                                                        openBook(Book64(entry.title,
                                                            entry.author, entry.cover,
                                                            entry.url,
                                                            kind = entry.kind))
                                                        pendingChapter64 =
                                                            entry.chapterIdx
                                                        pendingUrl64 = entry.url
                                                    },
                                                    onLongClickLabel = "更多操作",
                                                    onLongClick = { menu67 = true })) {
                                                Text(entry.title, maxLines = 2,
                                                    overflow = TextOverflow.Ellipsis,
                                                    fontWeight = FontWeight.Bold,
                                                    color = ReadingShelfCream67,
                                                    style = MaterialTheme.typography
                                                        .bodyMedium)
                                                Text(if (adultChapter64(
                                                        entry.chapterTitle))
                                                    "该章已被拦截"
                                                    else entry.chapterTitle,
                                                    maxLines = 1,
                                                    overflow = TextOverflow.Ellipsis,
                                                    color = ReadingShelfMuted67,
                                                    style = MaterialTheme.typography
                                                        .bodySmall)
                                                Text(fmtTime64(entry.time),
                                                    maxLines = 1,
                                                    overflow = TextOverflow.Ellipsis,
                                                    color = ReadingShelfMuted67,
                                                    style = MaterialTheme.typography
                                                        .bodySmall)
                                                DropdownMenu(expanded = menu67,
                                                    onDismissRequest = {
                                                        menu67 = false }) {
                                                    DropdownMenuItem(
                                                        text = { Text("查看详情") },
                                                        onClick = {
                                                            menu67 = false
                                                            openBook(Book64(
                                                                entry.title,
                                                                entry.author,
                                                                entry.cover, entry.url,
                                                                kind = entry.kind))
                                                        })
                                                    DropdownMenuItem(
                                                        text = { Text("删除记录") },
                                                        onClick = {
                                                            menu67 = false
                                                            historyDeleteAsk57 =
                                                                entry.url to entry.title
                                                        })
                                                }
                                            }
                                        }
                                        repeat(4 - row51.size) {
                                            Spacer(modifier = Modifier.weight(1f))
                                        }
                                    }
                                }
                            }
                        }
                    }
'''
s = s[:a67] + hist67 + s[b67:]

# 页眉+包行双标记
rep67("· v66", "· v67")
rep67("[64v65][64v66]\n", "[64v65][64v66][64v67]\n")
act.write_text(s, encoding="utf-8", newline="\n")
print("[64v67] OK")
PY64V67

# === 64 v68 修构建红:注释吞lambda/padding混参/局部函数前向引用 [64v68] ===
python3 << 'PY64V68'
import pathlib, sys, re
def die68(m): print("[64v68] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die68("缺失ReadingHomeActivity,先跑前置块")
s=act.read_text(encoding="utf-8")
if "[64v67][64v68]" in s:
    print("[64v68] 已应用，跳过"); sys.exit(0)
if "[64v67]" not in s: die68("前置64v67未应用")
def rep68(old,new):
    global s
    if s.count(old)!=1: die68("锚点不唯一/未命中: "+old[:60])
    s=s.replace(old,new,1)
# 1) 4105行尾注释吞掉AnimatedVisibility的trailing lambda{Column{,连带when分支/Composable上下文/文件尾闭合全 cascade;标记移到行尾闭合后
rep68("modifier = Modifier.fillMaxSize()) // [64v60] 撤淡出层全屏消费,单击直达正文 { Column(modifier = Modifier.fillMaxSize()) { // [64v30][64v41] 淡出期拦截指针防误触",
      "modifier = Modifier.fillMaxSize()) { Column(modifier = Modifier.fillMaxSize()) { // [64v30][64v41][64v60][64v68] 撤淡出层全屏消费单击直达正文")
# 2) padding(horizontal=,top/bottom=)混参无此重载(horizontal只配vertical);5处改start/end,纯horizontal/vertical合法写法不动
pat68=re.compile(r"padding\((\s*)horizontal = (Reading\w+64),(\s+)(top|bottom) =")
s,n68=pat68.subn(r"padding(\1start = \2, end = \2,\3\4 =",s)
if n68!=5: die68("padding混参应5处实得%d"%n68)
if pat68.search(s): die68("padding混参残留")
# 3) novelTurnPage64局部函数定义在animateTurn65之后,Kotlin局部函数不可前向引用;整段前移
a68=s.find("    // [64v33] 小说翻页")
b68=s.find("    fun setNovelPaged64")
c68=s.find("    // [64v65] 翻页动效")
if a68<0 or b68<0 or c68<0 or not (c68<a68<b68): die68("翻页函数段定位失败")
fn68=s[a68:b68]
s=s[:a68]+s[b68:]
c68=s.find("    // [64v65] 翻页动效")
s=s[:c68]+fn68+s[c68:]
if s.find("fun novelTurnPage64")>s.find("fun animateTurn65"): die68("前移后顺序仍错")
# 页眉+包行双标记
rep68("· v67","· v68")
rep68("[64v66][64v67]\n","[64v66][64v67][64v68]\n")
act.write_text(s,encoding="utf-8",newline="\n")
print("[64v68] OK")
PY64V68

# === 64 v69 翻页真双页三档真区分+真卷页+工具栏实底 [64v69] ===
# 滑动=双页同移(旧快照出/新页入同速) 覆盖=旧快照不动新页盖入带影 仿真=位图网格卷曲(drawBitmapMesh)
# 真因:旧版单页两段位移+透明页身,新旧文字同屏重影;工具栏fadeIn/fadeOut透正文,顶栏无状态栏边距
python3 << 'PY64V69'
import pathlib, sys, re
def die69(m): print("[64v69] "+m, file=sys.stderr); sys.exit(1)
act=pathlib.Path("avbox/app/src/main/java/com/github/avbox/osc/ui/reading/ReadingHomeActivity.kt")
if not act.exists(): die69("缺失ReadingHomeActivity,先跑前置块")
s=act.read_text(encoding="utf-8")
if "[64v68][64v69]" in s:
    print("[64v69] 已应用，跳过"); sys.exit(0)
if "[64v68]" not in s: die69("前置64v68未应用")
def rep69(old,new,cnt=1):
    global s
    if s.count(old)!=cnt: die69("锚点次数%d!=%d: "%(s.count(old),cnt)+old[:70])
    s=s.replace(old,new,cnt)

# ---- imports ----
rep69("import androidx.compose.foundation.background",
 "import androidx.compose.foundation.Canvas // [64v69] 卷页网格\n"
 "import androidx.compose.foundation.background\n"
 "import androidx.compose.ui.draw.drawWithContent // [64v69] 页面位图捕获\n"
 "import androidx.compose.ui.graphics.ImageBitmap // [64v69]\n"
 "import androidx.compose.ui.graphics.asAndroidBitmap // [64v69]\n"
 "import androidx.compose.ui.graphics.layer.drawLayer // [64v69]\n"
 "import androidx.compose.ui.graphics.layer.rememberGraphicsLayer // [64v69]\n"
 "import androidx.compose.ui.graphics.nativeCanvas // [64v69] drawBitmapMesh\n"
 "import androidx.compose.ui.graphics.drawscope.drawIntoCanvas // [64v69]\n"
 "import androidx.compose.foundation.layout.navigationBarsPadding // [64v69] 底栏实底避导航条\n"
 "import androidx.compose.animation.core.FastOutSlowInEasing // [64v69] 减速缓动\n"
 "import androidx.compose.animation.core.spring // [64v69] 回弹弹性")

# ---- 卷页/快照 overlay 顶层组件:网格弯曲+背面阴影+折痕高光 ----
curl69 = '''
// [64v69] 真卷页:位图网格弯曲(drawBitmapMesh),折线推进/圆柱卷曲/背面变暗/折痕高光/投影
@Composable
private fun TurnOverlay69(bmp69: ImageBitmap, prog69: Float, dir69: Int,
    style69: Int, widthPx69: Float) {
    Canvas(modifier = Modifier.fillMaxSize()) {
        val w69 = size.width; val h69 = size.height
        if (w69 <= 0f || h69 <= 0f) return@Canvas
        val ab69 = bmp69.asAndroidBitmap()
        drawIntoCanvas { cv69 ->
            val nc69 = cv69.nativeCanvas
            val paint69 = android.graphics.Paint(
                android.graphics.Paint.ANTI_ALIAS_FLAG or
                    android.graphics.Paint.FILTER_BITMAP_FLAG)
            if (style69 != 3) {
                // 滑动旧页整页滑出/覆盖旧页静止/回弹滑回,均不透明位图杜绝重影
                val dx69 = if (style69 == 2) 0f else -dir69 * prog69 * w69
                if (style69 == 1 && prog69 > 0f) {
                    val sh69 = android.graphics.Paint()
                    val edge69 = dx69 + if (dir69 > 0) w69 else 0f
                    sh69.shader = android.graphics.LinearGradient(
                        edge69 - dir69 * w69 * 0.06f, 0f, edge69, 0f,
                        intArrayOf(0x00000000, android.graphics.Color.argb(
                        (0x55 * prog69).toInt(), 0, 0, 0)), null,
                        android.graphics.Shader.TileMode.CLAMP)
                    nc69.drawRect(minOf(edge69, edge69 - dir69 * w69 * 0.06f),
                        0f, maxOf(edge69, edge69 - dir69 * w69 * 0.06f),
                        h69, sh69)
                }
                nc69.drawBitmap(ab69, null,
                    android.graphics.RectF(dx69, 0f, dx69 + w69, h69), paint69)
                return@drawIntoCanvas
            }
            // 仿真卷曲:折线自方向侧推进,折后绕圆柱弯回,背面镜像变暗
            val p69 = prog69.coerceIn(0f, 1f)
            val cols69 = 36; val rows69 = 10
            val verts69 = FloatArray((cols69 + 1) * (rows69 + 1) * 2)
            val colors69 = IntArray((cols69 + 1) * (rows69 + 1))
            val rad69 = maxOf(w69 * 0.16f *
                kotlin.math.sin(kotlin.math.PI * minOf(p69 * 1.15f, 1f))
                    .toFloat(), 1f)
            var vi69 = 0; var ci69 = 0
            for (r69 in 0..rows69) {
                val y69 = h69 * r69 / rows69
                // 折线斜置:顶部滞后,卷角感
                val fold69 = w69 * (1f - p69 * 1.15f) +
                    (1f - r69.toFloat() / rows69) * w69 * 0.08f * p69
                for (c69 in 0..cols69) {
                    val x69 = w69 * c69 / cols69
                    val xm69 = if (dir69 > 0) x69 else w69 - x69
                    var xo69: Float; var shade69: Float
                    if (xm69 <= fold69) {
                        xo69 = xm69
                        val near69 = kotlin.math.exp(
                            -(fold69 - xm69) / (w69 * 0.07f))
                        shade69 = 1f - 0.28f * near69
                    } else {
                        val d69 = xm69 - fold69
                        val a69 = d69 / rad69
                        xo69 = if (a69 <= kotlin.math.PI.toFloat())
                            fold69 + rad69 * kotlin.math.sin(a69)
                        else fold69 - (d69 - kotlin.math.PI.toFloat() * rad69)
                        shade69 = if (a69 <= kotlin.math.PI.toFloat() / 2f)
                            1f - 0.35f * kotlin.math.sin(a69)
                        else 0.78f
                    }
                    val bow69 = (r69.toFloat() / rows69 - 0.5f) *
                        rad69 * 0.10f * p69
                    verts69[vi69++] = if (dir69 > 0) xo69 else w69 - xo69
                    val corner69 = (1f - r69.toFloat() / rows69)
                    verts69[vi69++] = y69 + (bow69 +
                        corner69 * corner69 * rad69 * 0.06f * p69) *
                        if (xm69 > fold69) 1f else 0f // [64v69] 页角微卷
                    val g69 = (shade69 * 255f).toInt().coerceIn(0, 255)
                    colors69[ci69++] = android.graphics.Color.argb(
                        255, g69, g69, (g69 * 0.96f).toInt())
                }
            }
            // 卷曲投影落在目标页上
            val foldMid69 = w69 * (1f - p69 * 1.15f)
            val shPaint69 = android.graphics.Paint()
            val shX69 = if (dir69 > 0) foldMid69 else w69 - foldMid69
            shPaint69.shader = android.graphics.LinearGradient(
                shX69 - dir69 * w69 * 0.16f, 0f, shX69, 0f,
                intArrayOf(0x00000000, android.graphics.Color.argb(
                (0x66 * kotlin.math.sin(kotlin.math.PI * p69)).toInt(),
                0, 0, 0)), null,
                android.graphics.Shader.TileMode.CLAMP)
            nc69.drawRect(minOf(shX69, shX69 - dir69 * w69 * 0.16f), 0f,
                maxOf(shX69, shX69 - dir69 * w69 * 0.16f), h69, shPaint69)
            nc69.drawBitmapMesh(ab69, cols69, rows69, verts69, 0,
                colors69, 0, paint69)
            // 折痕高光
            val hl69 = android.graphics.Paint()
            hl69.shader = android.graphics.LinearGradient(
                shX69 - dir69 * w69 * 0.02f, 0f,
                shX69 + dir69 * w69 * 0.02f, 0f,
                intArrayOf(0x00FFFFFF, 0x66FFFFFF, 0x00FFFFFF), null,
                android.graphics.Shader.TileMode.CLAMP)
            nc69.drawRect(minOf(shX69 - dir69 * w69 * 0.02f,
                shX69 + dir69 * w69 * 0.02f), 0f,
                maxOf(shX69 - dir69 * w69 * 0.02f,
                    shX69 + dir69 * w69 * 0.02f), h69, hl69)
        }
    }
}
'''
rep69("// [64v58] 自研圆手柄滑杆", curl69 + "// [64v58] 自研圆手柄滑杆")

# ---- 状态 ----
rep69("    var turnBusy64 by remember { mutableStateOf(false) } // [64v65] 动画中防连点",
 "    var turnBusy64 by remember { mutableStateOf(false) } // [64v65] 动画中防连点\n"
 "    var turnSnap69 by remember { mutableStateOf<ImageBitmap?>(null) } // [64v69] 旧页不透明快照\n"
 "    var novelPreSnap69 by remember { mutableStateOf<ImageBitmap?>(null) } // [64v69] 小说预捕获供拖动卷曲\n"
 "    var comicPreSnap69 by remember { mutableStateOf<ImageBitmap?>(null) } // [64v69] 漫画预捕获\n"
 "    var turnDir69 by remember { mutableStateOf(1) } // [64v69]\n"
 "    var turnComic69 by remember { mutableStateOf(false) } // [64v69]\n"
 "    var turnRebound69 by remember { mutableStateOf(false) } // [64v69] 松手回弹\n"
 "    var turnFallback69 by remember { mutableStateOf(false) } // [64v69] 捕获失败降级覆盖\n"
 "    val turnProg69 = remember { Animatable(0f) } // [64v69] 翻页进度0..1\n"
 "    val novelLayer69 = rememberGraphicsLayer() // [64v69] 小说页捕获层\n"
 "    val comicLayer69 = rememberGraphicsLayer() // [64v69] 漫画页捕获层")

# ---- 三档独立路径,替换旧 animateTurn65 ----
old_anim69 = """    // [64v65] 翻页动效:滑动整页位移/覆盖新页盖入带影/仿真rotationY弯曲近似(非真卷页)
    fun animateTurn65(dir: Int, comic: Boolean) {
        if (turnBusy64) return
        if (turnStyle64 == 0) {
            if (comic) comicTurnPage64(dir) else novelTurnPage64(dir); return
        }
        turnBusy64 = true
        scope.launch {
            val w65 = 900f
            try {
                turnOff64.animateTo(-dir * w65, tween(180)) // [64v65] 旧页滑出
                if (comic) comicTurnPage64(dir) else novelTurnPage64(dir)
                turnOff64.snapTo(dir * w65) // [64v65] 新页从方向侧入
                turnOff64.animateTo(0f, tween(220))
            } finally { turnOff64.snapTo(0f); turnBusy64 = false }
        }
    }
"""
new_anim69 = """    // [64v69] 翻页三档独立路径:滑动双页同移/覆盖新页盖入/仿真位图卷曲,位移用真实容器宽
    suspend fun captureTurn69(comic: Boolean): ImageBitmap? {
        return try {
            (if (comic) comicLayer69 else novelLayer69).toImageBitmap()
        } catch (e69: Exception) {
            if (comic) comicPreSnap69 else novelPreSnap69
        }
    }
    fun canTurn69(dir: Int, comic: Boolean): Boolean {
        val d69 = detail ?: return false
        if (loading) return false
        return if (comic) {
            val pages69 = comicImages64.count { !it.startsWith("◆ ") }
            pages69 > 0 && ((dir > 0 && (comicPage64 < pages69 - 1 ||
                chapterIdx < d69.chapters.lastIndex)) ||
                (dir < 0 && (comicPage64 > 0 || chapterIdx > 0)))
        } else novelPages64.isNotEmpty() &&
            ((dir > 0 && (novelPage64 < novelPages64.lastIndex ||
                chapterIdx < d69.chapters.lastIndex)) ||
                (dir < 0 && (novelPage64 > 0 || chapterIdx > 0)))
    }
    fun finishTurn69() {
        turnSnap69 = null; turnRebound69 = false; turnFallback69 = false
        turnBusy64 = false
    }
    // 滑动:旧页快照滑出与新页滑入同速同程,双页相邻不重叠
    fun animateSlide69(dir: Int, comic: Boolean, start69: Float) {
        turnBusy64 = true
        scope.launch {
            try {
                val snap69 = captureTurn69(comic)
                if (snap69 == null) {
                    turnBusy64 = false
                    animateCover69(dir, comic, start69) // [64v69] 捕获失败降级覆盖
                    return@launch
                }
                turnSnap69 = snap69; turnDir69 = dir; turnComic69 = comic
                turnRebound69 = false; turnFallback69 = false
                turnProg69.snapTo(start69.coerceIn(0f, 0.95f))
                if (comic) comicTurnPage64(dir) else novelTurnPage64(dir)
                turnProg69.animateTo(1f, tween(280, easing = FastOutSlowInEasing))
            } finally { if (turnSnap69 != null) finishTurn69() }
        }
    }
    // 覆盖:旧页快照静止作底,新页整页从方向侧盖入带阴影;无快照时新页盖实底
    fun animateCover69(dir: Int, comic: Boolean, start69: Float) {
        if (turnBusy64) return
        turnBusy64 = true
        scope.launch {
            try {
                val snap69 = captureTurn69(comic)
                turnSnap69 = snap69; turnDir69 = dir; turnComic69 = comic
                turnRebound69 = false; turnFallback69 = snap69 == null
                turnProg69.snapTo(start69.coerceIn(0f, 0.95f))
                if (comic) comicTurnPage64(dir) else novelTurnPage64(dir)
                turnProg69.animateTo(1f, tween(300, easing = FastOutSlowInEasing))
            } finally { finishTurn69() }
        }
    }
    // 仿真:旧页位图网格卷曲揭开目标页,折线/背面/阴影/高光见TurnOverlay69
    fun animateCurl69(dir: Int, comic: Boolean, start69: Float) {
        turnBusy64 = true
        scope.launch {
            try {
                val snap69 = captureTurn69(comic)
                if (snap69 == null) {
                    turnBusy64 = false
                    animateCover69(dir, comic, start69) // [64v69] 捕获失败降级覆盖
                    return@launch
                }
                turnSnap69 = snap69; turnDir69 = dir; turnComic69 = comic
                turnRebound69 = false; turnFallback69 = false
                turnProg69.snapTo(start69.coerceIn(0f, 0.95f))
                if (comic) comicTurnPage64(dir) else novelTurnPage64(dir)
                turnProg69.animateTo(1f, tween(380, easing = FastOutSlowInEasing))
            } finally { if (turnSnap69 != null) finishTurn69() }
        }
    }
    fun animateTurn65(dir: Int, comic: Boolean, start69: Float = 0f) {
        if (turnBusy64) return
        if (turnStyle64 == 0 || (comic && comicScale64 > 1.01f)) {
            if (comic) comicTurnPage64(dir) else novelTurnPage64(dir); return
        }
        if (!canTurn69(dir, comic)) return
        when (turnStyle64) {
            1 -> animateSlide69(dir, comic, start69)
            2 -> animateCover69(dir, comic, start69)
            else -> animateCurl69(dir, comic, start69)
        }
    }
    // 松手未过阈值:快照按原档回弹(卷曲展开/滑动滑回),不切页
    fun cancelTurn69(dir: Int, comic: Boolean, start69: Float) {
        if (turnBusy64 || turnStyle64 == 0 || start69 <= 0.01f) return
        val snap69 = if (comic) comicPreSnap69 else novelPreSnap69
        if (snap69 == null) return
        turnBusy64 = true
        scope.launch {
            try {
                turnSnap69 = snap69; turnDir69 = dir; turnComic69 = comic
                turnRebound69 = true; turnFallback69 = false
                turnProg69.snapTo(start69.coerceIn(0f, 0.95f))
                turnProg69.animateTo(0f, spring(dampingRatio = 0.72f, stiffness = 260f)) // [64v69] 回弹弹性
            } finally { finishTurn69() }
        }
    }
    // 预捕获当前页供拖动跟手卷曲/回弹,按屏宽捕获不超采样,失败置空降级
    LaunchedEffect(novelPage64, screen, novelPaged64, turnStyle64, bgIdx,
        fontSp, chapterIdx) {
        if (turnStyle64 != 0 && screen == "reader" && novelPaged64) {
            delay(400)
            novelPreSnap69 = try { novelLayer69.toImageBitmap() }
                catch (e69: Exception) { null }
        }
    }
    LaunchedEffect(comicPage64, screen, comicMode64, turnStyle64,
        chapterIdx) {
        if (turnStyle64 != 0 && screen == "comicReader" &&
            comicMode64 != 0) {
            delay(400)
            comicPreSnap69 = try { comicLayer69.toImageBitmap() }
                catch (e69: Exception) { null }
        }
    }
"""
rep69(old_anim69, new_anim69)

# ---- 拖动松手:带起始进度完成/回弹 ----
rep69("""                                    novelDragX64 = 0f
                                    if (dir64 != 0) animateTurn65(dir64, false) // [64v65]""",
 """                                    val drag69 = novelDragX64; novelDragX64 = 0f
                                    val start69 = if (novelPageBox64.width > 0)
                                        kotlin.math.abs(drag69) /
                                            novelPageBox64.width else 0f
                                    if (dir64 != 0) animateTurn65(dir64, false,
                                        start69) // [64v69] 跟手进度续动画
                                    else if (drag69 != 0f) cancelTurn69(
                                        if (drag69 < 0f) 1 else -1, false,
                                        start69) // [64v69] 未过阈值回弹""")
rep69("""                                    comicDragX64 = 0f
                                    if (dir64 != 0) animateTurn65(dir64, true) // [64v65]""",
 """                                    val drag69 = comicDragX64; comicDragX64 = 0f
                                    val start69 = if (comicBoxSize64.width > 0)
                                        kotlin.math.abs(drag69) /
                                            comicBoxSize64.width else 0f
                                    if (dir64 != 0) animateTurn65(dir64, true,
                                        start69) // [64v69] 跟手进度续动画
                                    else if (drag69 != 0f) cancelTurn69(
                                        if (drag69 < 0f)
                                            if (comicMode64 == 2) -1 else 1
                                        else if (comicMode64 == 2) 1 else -1,
                                        true, start69) // [64v69] 未过阈值回弹""")

# ---- 小说页:不透明页身+捕获+三档位移 ----
rep69("""                        Column(modifier = Modifier.fillMaxSize()
                            .graphicsLayer { // [64v65] 跟手+动效位移,仿真弯曲近似
                                val off65 = novelDragX64 + turnOff64.value
                                translationX = if (turnStyle64 == 0) 0f else off65
                                if (turnStyle64 == 3) {
                                    rotationY = (off65 / 900f * 32f).coerceIn(-32f, 32f)
                                    cameraDistance = 18f * density
                                    shadowElevation = kotlin.math.abs(off65) / 40f
                                } else if (turnStyle64 == 2) {
                                    shadowElevation = kotlin.math.abs(off65) / 30f // [64v65] 覆盖边缘影
                                }
                            }
                            .padding(top = ReadingReaderTop64, // [64v61] 全屏顶8""",
 """                        Column(modifier = Modifier.fillMaxSize()
                            .graphicsLayer { // [64v69] 三档位移:滑动/覆盖新页入,卷曲快照揭页
                                val w69 = novelPageBox64.width.toFloat()
                                val snap69 = turnSnap69 != null && !turnComic69
                                val curlDrag69 = turnStyle64 == 3 &&
                                    novelPreSnap69 != null &&
                                    novelDragX64 != 0f && turnSnap69 == null
                                translationX = when {
                                    snap69 && !turnRebound69 &&
                                        turnStyle64 != 3 ->
                                        turnDir69 * (1f - turnProg69.value) * w69
                                    turnFallback69 && !turnComic69 ->
                                        turnDir69 * (1f - turnProg69.value) * w69
                                    turnStyle64 == 2 && novelDragX64 != 0f ->
                                        0f // [64v69] 覆盖拖动旧页不动
                                    else -> effDrag69
                                }
                                alpha = if ((snap69 && (turnStyle64 == 3 ||
                                    turnRebound69)) || curlDrag69) 0f else 1f
                                shadowElevation = when { // [64v69] 阴影随进度
                                    snap69 && turnStyle64 == 2 ->
                                        8f + 20f * (1f - turnProg69.value)
                                    novelDragX64 != 0f -> 18f
                                    else -> 0f
                                }
                            }
                            .drawWithContent { // [64v69] 捕获含页身底色
                                novelLayer69.record {
                                    this@drawWithContent.drawContent() }
                                drawLayer(novelLayer69)
                            }
                            .background(readerBg) // [64v69] 页身不透明杜绝重影
                            .padding(top = ReadingReaderTop64, // [64v61] 全屏顶8""")

# 小说下层(滑动相邻页/卷曲目标页)+覆盖静止快照:插在页身Column前,复制页身渲染
a69 = s.find("                        Column(modifier = Modifier.fillMaxSize()\n                            .graphicsLayer { // [64v69]")
b69 = s.find("                        if (!barsOn && novelPages64.isNotEmpty()) Text(")
if a69 < 0 or b69 < 0 or b69 <= a69: die69("小说页身切片定位失败")
page69 = s[a69:b69]
def under69(src, cover):
    u = src
    # 去掉页身 graphicsLayer+捕获,换下层位移
    u = re.sub(r"                            \.graphicsLayer \{ // \[64v69\].*?\n                            \}\n",
        "                            .graphicsLayer { // [64v69] 下层页位移\n"
        "                                translationX = " +
        ("dragDir69 * (novelPageBox64.width -\n"
         "                                    kotlin.math.abs(effDrag69))\n"
         "                                shadowElevation = 24f\n" if cover else
         "if (turnStyle64 == 1) effDrag69 +\n"
         "                                    dragDir69 * novelPageBox64.width\n"
         "                                    else 0f\n") +
        "                            }\n", u, count=1, flags=re.S)
    u = re.sub(r"                            \.drawWithContent \{ // \[64v69\].*?\n                            \}\n",
        "", u, count=1, flags=re.S)
    u = u.replace("pageSegs64", "underSegs69")
    u = u.replace("if (novelPage64 == 0)", "if (underPage69 == 0)")
    # 去双击划线手势,下层不抢交互
    u = re.sub(r"\n\s*\.pointerInput\(seg64\.para\) \{.*?\} // \[64v41\][^\n]*",
        "", u, count=1, flags=re.S)
    if "underSegs69" not in u or "drawWithContent" in u:
        die69("小说下层页生成失败")
    return u
under_novel69 = under69(page69, False)
cover_novel69 = under69(page69, True)
pre69 = """                        val effDrag69 = novelDragX64 * 0.94f // [64v69] 拖动阻力
                        val dragDir69 = if (novelDragX64 < 0f) 1 else -1
                        val underPage69 = novelPage64 + dragDir69
                        if (turnSnap69 != null && !turnComic69 &&
                            turnStyle64 == 2 && !turnRebound69)
                            TurnOverlay69(turnSnap69!!, 0f, turnDir69, 2,
                                novelPageBox64.width.toFloat()) // [64v69] 覆盖旧页静止作底
                        if (turnStyle64 != 2 && turnStyle64 != 0 &&
                            novelDragX64 != 0f && turnSnap69 == null &&
                            underPage69 in novelPages64.indices) {
                            val underSegs69 = novelPages64[underPage69]
""" + under_novel69 + """                        }
"""
s = s[:a69] + pre69 + s[a69:]
# 小说上层:覆盖拖动目标页盖入+快照滑出/卷曲/回弹+拖动卷曲预览
b69 = s.find("                        if (!barsOn && novelPages64.isNotEmpty()) Text(")
if b69 < 0: die69("小说页码锚点丢失")
post69 = """                        if (turnStyle64 == 2 && novelDragX64 != 0f &&
                            turnSnap69 == null &&
                            underPage69 in novelPages64.indices) {
                            val underSegs69 = novelPages64[underPage69]
""" + cover_novel69 + """                        }
                        if (turnSnap69 != null && !turnComic69 &&
                            (turnStyle64 != 2 || turnRebound69))
                            TurnOverlay69(turnSnap69!!, turnProg69.value,
                                turnDir69,
                                if (turnRebound69 && turnStyle64 != 3) 1
                                else turnStyle64,
                                novelPageBox64.width.toFloat()) // [64v69] 旧页滑出/卷曲/回弹
                        else if (turnStyle64 == 3 &&
                            novelPreSnap69 != null && novelDragX64 != 0f &&
                            turnSnap69 == null &&
                            novelPageBox64.width > 0)
                            TurnOverlay69(novelPreSnap69!!,
                                kotlin.math.abs(effDrag69) /
                                    novelPageBox64.width, dragDir69, 3,
                                novelPageBox64.width.toFloat()) // [64v69] 拖动卷曲跟手指
"""
s = s[:b69] + post69 + s[b69:]

# ---- 漫画页:不透明底+捕获+三档位移 ----
rep69("""                                    modifier = Modifier.fillMaxSize()
                                        .graphicsLayer(scaleX = comicScale64,
                                            scaleY = comicScale64,
                                            translationX = comicPanX64 + comicDragX64 +
                                                if (turnStyle64 == 0) 0f else turnOff64.value, // [64v65]
                                            translationY = comicPanY64,
                                            rotationY = if (turnStyle64 == 3)
                                                ((comicDragX64 + turnOff64.value) / 900f * 32f)
                                                    .coerceIn(-32f, 32f) else 0f), // [64v65] 仿真近似""",
 """                                    modifier = Modifier.fillMaxSize()
                                        .graphicsLayer(scaleX = comicScale64,
                                            scaleY = comicScale64,
                                            translationX = comicPanX64 + when {
                                                turnSnap69 != null &&
                                                    turnComic69 &&
                                                    !turnRebound69 &&
                                                    turnStyle64 != 3 ->
                                                    turnDir69 *
                                                        (1f - turnProg69.value) *
                                                        comicBoxSize64.width
                                                turnFallback69 && turnComic69 ->
                                                    turnDir69 *
                                                        (1f - turnProg69.value) *
                                                        comicBoxSize64.width
                                                turnStyle64 == 2 &&
                                                    comicDragX64 != 0f -> 0f
                                                else -> effComicDrag69
                                            }, // [64v69] 三档位移真实容器宽
                                            translationY = comicPanY64,
                                            alpha = if ((turnSnap69 != null &&
                                                turnComic69 &&
                                                (turnStyle64 == 3 ||
                                                    turnRebound69)) ||
                                                (turnStyle64 == 3 &&
                                                    comicPreSnap69 != null &&
                                                    comicDragX64 != 0f &&
                                                    turnSnap69 == null))
                                                0f else 1f,
                                            shadowElevation = when {
                                                turnSnap69 != null &&
                                                    turnComic69 &&
                                                    turnStyle64 == 2 ->
                                                    8f + 20f *
                                                        (1f - turnProg69.value)
                                                comicDragX64 != 0f -> 18f
                                                else -> 0f
                                            }) // [64v69] 阴影随进度
                                        .drawWithContent { // [64v69] 捕获含底色
                                            comicLayer69.record {
                                                this@drawWithContent
                                                    .drawContent() }
                                            drawLayer(comicLayer69)
                                        }
                                        .background(readerBg), // [64v69] 页身不透明""")
# 漫画下层+覆盖静止快照,插在 pageImg64 前
rep69("                        val pageImg64 = comicPages64.getOrNull(",
 """                        val effComicDrag69 = comicDragX64 * 0.94f // [64v69] 拖动阻力
                        val comicDragDir69 = if (comicDragX64 < 0f)
                            if (comicMode64 == 2) -1 else 1
                            else if (comicMode64 == 2) 1 else -1
                        val comicUnder69 = comicPages64.getOrNull(
                            comicPage64 + comicDragDir69)
                        if (turnSnap69 != null && turnComic69 &&
                            turnStyle64 == 2 && !turnRebound69)
                            TurnOverlay69(turnSnap69!!, 0f, turnDir69, 2,
                                comicBoxSize64.width.toFloat()) // [64v69] 覆盖旧页静止
                        if (turnStyle64 != 2 && turnStyle64 != 0 &&
                            comicDragX64 != 0f && turnSnap69 == null &&
                            comicUnder69 != null)
                            AsyncImage(model = comicImageModel64(context,
                                comicUnder69, comicCrop64),
                                contentDescription = null,
                                modifier = Modifier.fillMaxSize()
                                    .graphicsLayer(translationX =
                                        if (turnStyle64 == 1) effComicDrag69 +
                                            comicDragDir69 *
                                                comicBoxSize64.width
                                        else 0f) // [64v69] 滑动相邻页同移/卷曲目标页
                                    .background(readerBg),
                                contentScale = ContentScale.Fit)
                        val pageImg64 = comicPages64.getOrNull(""")
# 漫画上层:覆盖拖动盖入+快照/卷曲/回弹/拖动预览,插在页码前
rep69("                        if (!comicBarsOn64 && comicPages64.isNotEmpty()) Text(",
 """                        if (turnStyle64 == 2 && comicDragX64 != 0f &&
                            turnSnap69 == null && comicUnder69 != null)
                            AsyncImage(model = comicImageModel64(context,
                                comicUnder69, comicCrop64),
                                contentDescription = null,
                                modifier = Modifier.fillMaxSize()
                                    .graphicsLayer(translationX =
                                        comicDragDir69 *
                                            (comicBoxSize64.width -
                                                kotlin.math.abs(
                                                    effComicDrag69)),
                                        shadowElevation = 24f) // [64v69] 覆盖新页盖入带影
                                    .background(readerBg),
                                contentScale = ContentScale.Fit)
                        if (turnSnap69 != null && turnComic69 &&
                            (turnStyle64 != 2 || turnRebound69))
                            TurnOverlay69(turnSnap69!!, turnProg69.value,
                                turnDir69,
                                if (turnRebound69 && turnStyle64 != 3) 1
                                else turnStyle64,
                                comicBoxSize64.width.toFloat()) // [64v69]
                        else if (turnStyle64 == 3 &&
                            comicPreSnap69 != null && comicDragX64 != 0f &&
                            turnSnap69 == null && comicBoxSize64.width > 0)
                            TurnOverlay69(comicPreSnap69!!,
                                kotlin.math.abs(effComicDrag69) /
                                    comicBoxSize64.width, comicDragDir69, 3,
                                comicBoxSize64.width.toFloat()) // [64v69] 拖动卷曲
                        if (!comicBarsOn64 && comicPages64.isNotEmpty()) Text(""")

# ---- 工具栏实底:去淡入淡出,小幅滑入,顶栏状态栏边距,底栏导航条边距 ----
rep69("""                    AnimatedVisibility(visible = comicBarsOn64,
                        enter = slideInVertically { -it / 6 } + fadeIn(),
                        exit = slideOutVertically { -it / 6 } + fadeOut(),""",
 """                    AnimatedVisibility(visible = comicBarsOn64,
                        enter = slideInVertically { -64 }, // [64v69] 实底不淡入透正文
                        exit = slideOutVertically { -64 },""")
rep69("AnimatedVisibility(visible = barsOn, enter = slideInVertically { -it / 6 } + fadeIn(), exit = slideOutVertically { -it / 6 } + fadeOut(), modifier = Modifier.fillMaxSize())",
 "AnimatedVisibility(visible = barsOn, enter = slideInVertically { -64 }, exit = slideOutVertically { -64 }, modifier = Modifier.fillMaxSize())")
rep69("""                            Surface(color = readerBg, contentColor = readerFg,
                                modifier = Modifier.fillMaxWidth()) {
                                Column {
                                    Row(verticalAlignment = Alignment.CenterVertically,
                                        modifier = Modifier.padding(
                                            horizontal = ReadingCompactSpacing64)) {""",
 """                            Surface(color = readerBg, contentColor = readerFg,
                                shadowElevation = ReadingPanelElevation64,
                                modifier = Modifier.fillMaxWidth()
                                    .statusBarsPadding()) { // [64v69] 顶栏实底避状态栏不压章名
                                Column {
                                    Row(verticalAlignment = Alignment.CenterVertically,
                                        modifier = Modifier.padding(
                                            horizontal = ReadingCompactSpacing64)) {""", cnt=1)
rep69("""                        Surface(color = readerBg, contentColor = readerFg, modifier = Modifier.fillMaxWidth()) {
                            Column {
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {""",
 """                        Surface(color = readerBg, contentColor = readerFg,
                            shadowElevation = ReadingPanelElevation64,
                            modifier = Modifier.fillMaxWidth()
                                .statusBarsPadding()) { // [64v69] 顶栏实底避状态栏不压章名
                            Column {
                                Row(verticalAlignment = Alignment.CenterVertically,
                                    modifier = Modifier.padding(horizontal = ReadingCompactSpacing64)) {""", cnt=1)
rep69("modifier = Modifier.fillMaxWidth()) { // [64v49] 底栏阴影分层",
 "modifier = Modifier.fillMaxWidth().navigationBarsPadding()) { // [64v49][64v69] 底栏实底避导航条", cnt=2)
rep69('Text("滚动模式不适用翻页动效"',
 'Text("滚动模式不适用翻页动效，捕获失败自动降级覆盖" // [64v69]', cnt=2)

# 状态行/页码实底不与正文重叠
rep69("""                            modifier = Modifier.align(Alignment.BottomEnd)
                                .padding(end = ReadingPageSpacing64,
                                    bottom = ReadingCompactSpacing64))""",
 """                            modifier = Modifier.align(Alignment.BottomEnd)
                                .background(readerBg) // [64v69] 状态行实底
                                .padding(end = ReadingPageSpacing64,
                                    bottom = ReadingCompactSpacing64,
                                    start = ReadingCompactSpacing64))""")
rep69("""                        modifier = Modifier.align(Alignment.BottomCenter)
                            .padding(bottom = ReadingCompactSpacing64))
                    if (setOn) Box(""",
 """                        modifier = Modifier.align(Alignment.BottomCenter)
                            .background(readerBg) // [64v69] 状态行实底不重叠
                            .padding(bottom = ReadingCompactSpacing64,
                                start = ReadingCompactSpacing64,
                                end = ReadingCompactSpacing64))
                    if (setOn) Box(""")
rep69("""                            modifier = Modifier.align(Alignment.BottomCenter)
                                .padding(bottom = ReadingCompactSpacing64))
                    }
                    if (readerBlocked64 != null)""",
 """                            modifier = Modifier.align(Alignment.BottomCenter)
                                .background(readerBg) // [64v69] 页码实底
                                .padding(bottom = ReadingCompactSpacing64,
                                    start = ReadingCompactSpacing64,
                                    end = ReadingCompactSpacing64))
                    }
                    if (readerBlocked64 != null)""")
# ---- 断言与页眉包行 ----
if "900f" in s: die69("900写死位移残留")
if "fadeIn()" in s or "fadeOut()" in s: die69("工具栏淡入淡出残留")
if s.count("animateSlide69") < 2 or s.count("animateCover69") < 2 \
        or s.count("animateCurl69") < 2: die69("三档独立路径缺失")
rep69("· v68", "· v69")
rep69("[64v67][64v68]\n", "[64v67][64v68][64v69]\n")
act.write_text(s, encoding="utf-8", newline="\n")
print("[64v69] OK")
PY64V69
