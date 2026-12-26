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
