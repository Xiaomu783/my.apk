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
