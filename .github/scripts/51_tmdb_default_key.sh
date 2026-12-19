#!/usr/bin/env bash
# [51] TMDB 默认 key：嵌 TMDB v3 API key 当默认值，TMDB 默认开，开箱即有高清海报/评分/剧照（对标官方包）。
# [51v2]（2026-12-01）key 不再写明文进仓库：改从 build.yml 经环境变量 TMDB_API_KEY 传入（GitHub Secrets），缺 key 或格式不对直接 exit 1。
# [51v3]（2026-12-01）空值也回落内置 key：KV 里已存空字符串时 KV.get 返回 ""、不走默认值，致详情页无 TMDB 数据；三处 KV.get(...) 后追加 .ifEmpty { key }，存空即用内置 key；设置页 API Key 栏加占位“内置公共 Key，可能失效”（官方同款）。用户在设置里填了 key 仍以用户的值为准。
# [51v4]（2026-12-01）内嵌 key 不在设置页显示圆点：当前生效 key 为空或等于内嵌 key 时，栏里显示“（已内置key，失效请自行更换）”而非 key 本身（眼睛也看不到 key 明文）；用户填了 key 时显示用户 key（masked 圆点）；清空回落内置重新显示文案。判定只认当前生效 key 是不是内嵌那把，不另存 flag。测试接口用内置 key 回落。
# [51v5]（2026-12-01）按官方做法：栏恢复主体原文（value=state.apiKey，空即空栏＋占位“内置公共 Key，可能失效”）；tmdbState.apiKey 去掉 .ifEmpty 显示回落，内嵌 key 只在用 key 的逻辑里回落（isActive/readApiKey/两测试函数）；删 v4 的 builtInHint 条件 value 逻辑。空栏无东西可选中、无文案值、无 X，用户三点一次全解；tmdbState 默认值改空，全新安装 KV 无值时栏不冒圆点。
# 用户在设置里仍可改开关与 key；改了就以用户的值为准，默认值在未设置或存空时生效。
# 依赖：avbox 已克隆到 ./avbox（build.yml 保证）；build.yml 51 步须加 env: TMDB_API_KEY: ${{ secrets.TMDB_API_KEY }}。
set -e
# [debt-guard-51] 工程债批1终态总守卫三态：全命中跳过/零命中首跑/部分命中 exit 1 不落盘
_debt_root="$(cd "$(dirname "$0")/../.." && pwd)"
_debt_hit=0; _debt_total=2
grep -qF '[51v5]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigManageViewModel.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
grep -qF '[51v5]' "$_debt_root/avbox/app/src/main/java/com/github/avbox/osc/ui/page/ConfigTmdbPage.kt" 2>/dev/null && _debt_hit=$((_debt_hit+1))
if [ "$_debt_hit" -eq "$_debt_total" ]; then echo "[debt-guard-51] 终态 token 全命中，已应用，跳过整脚本"; exit 0; fi
if [ "$_debt_hit" -ne 0 ]; then echo "[debt-guard-51] ERROR 部分命中 $_debt_hit/$_debt_total，部分应用态，exit 1 不落盘" >&2; exit 1; fi
cd "$(dirname "$0")/../.."
AVBOX_DIR="avbox"
TMDB_KEY="${TMDB_API_KEY:-}"
if [ -z "$TMDB_KEY" ]; then
  echo "[51] 未传入 TMDB_API_KEY（请在 build.yml 51 步加 env: TMDB_API_KEY: \${{ secrets.TMDB_API_KEY }}，并在仓库 Settings → Secrets 里建 TMDB_API_KEY）" >&2
  exit 1
fi
if ! printf '%s' "$TMDB_KEY" | grep -Eq '^[0-9a-fA-F]{32}$'; then
  echo "[51] TMDB_API_KEY 格式不对（应为 32 位字母数字的 v3 API Key，请检查 Secrets 里填的是不是 v3 key 而非 v4 token）" >&2
  exit 1
fi

TI="$AVBOX_DIR/app/src/main/java/com/github/avbox/osc/util/TmdbImages.kt"
TP="$AVBOX_DIR/app/src/main/java/com/github/avbox/osc/api/TmdbPoster.kt"
CM="$AVBOX_DIR/app/src/main/java/com/github/avbox/osc/ui/page/ConfigManageViewModel.kt"
CT="$AVBOX_DIR/app/src/main/java/com/github/avbox/osc/ui/page/ConfigTmdbPage.kt"

for f in "$TI" "$TP" "$CM" "$CT"; do
  [ -f "$f" ] || { echo "[51] 缺文件：$f" >&2; exit 1; }
done

# --- [51v1] TmdbImages.isActive：默认开＋默认 key ---
python3 - "$TI" "$TMDB_KEY" <<'PYEOF'
import sys
path, key = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
old = '        KV.get(KVKeys.TMDB_ENABLE, false) && KV.get(KVKeys.TMDB_API_KEY, "").isNotBlank()'
new = '        KV.get(KVKeys.TMDB_ENABLE, true) && KV.get(KVKeys.TMDB_API_KEY, "' + key + '").isNotBlank() // [51v1]'
new_v3 = '        KV.get(KVKeys.TMDB_ENABLE, true) && KV.get(KVKeys.TMDB_API_KEY, "' + key + '").ifEmpty { "' + key + '" }.isNotBlank() // [51v1][51v3]'
if new not in s and new_v3 not in s:  # [51v3] v3 已应用时跳过，防二跑 exit 1
    assert s.count(old) == 1, '[51v1] TmdbImages.isActive 锚点异常'
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[51v1] TmdbImages.isActive 已改默认开＋默认 key')
else:
    print('[51v1] TmdbImages.isActive 已是默认开＋默认 key，跳过')
PYEOF

# --- [51v1] TmdbPoster.readApiKey：默认 key ---
python3 - "$TP" "$TMDB_KEY" <<'PYEOF'
import sys
path, key = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
old = '        KV.get(KVKeys.TMDB_API_KEY, "").trim()'
new = '        KV.get(KVKeys.TMDB_API_KEY, "' + key + '").trim() // [51v1]'
new_v3 = '        KV.get(KVKeys.TMDB_API_KEY, "' + key + '").ifEmpty { "' + key + '" }.trim() // [51v1][51v3]'
if new not in s and new_v3 not in s:  # [51v3] v3 已应用时跳过，防二跑 exit 1
    assert s.count(old) == 1, '[51v1] TmdbPoster.readApiKey 锚点异常'
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[51v1] TmdbPoster.readApiKey 已改默认 key')
else:
    print('[51v1] TmdbPoster.readApiKey 已是默认 key，跳过')
PYEOF

# --- [51v1] ConfigManageViewModel.tmdbState：默认开＋默认 key ---
python3 - "$CM" "$TMDB_KEY" <<'PYEOF'
import sys
path, key = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
old_enable = '            enabled = KV.get(KVKeys.TMDB_ENABLE, false),'
new_enable = '            enabled = KV.get(KVKeys.TMDB_ENABLE, true), // [51v1]'
old_key = '            apiKey = KV.get(KVKeys.TMDB_API_KEY, ""),'
new_key = '            apiKey = KV.get(KVKeys.TMDB_API_KEY, "' + key + '"), // [51v1]'
changed = False
if new_enable not in s:
    assert s.count(old_enable) == 1, '[51v1] ConfigManageViewModel enabled 锚点异常'
    s = s.replace(old_enable, new_enable, 1)
    changed = True
new_key_v3 = '            apiKey = KV.get(KVKeys.TMDB_API_KEY, "' + key + '").ifEmpty { "' + key + '" }, // [51v1][51v3]'
new_key_v5 = '            apiKey = KV.get(KVKeys.TMDB_API_KEY, ""), // [51v1][51v3][51v5]'
if new_key not in s and new_key_v3 not in s and new_key_v5 not in s:  # [51v5] v5 已应用（默认值改空）时跳过，防二跑把默认值改回内嵌 key
    assert s.count(old_key) == 1, '[51v1] ConfigManageViewModel apiKey 锚点异常'
    s = s.replace(old_key, new_key, 1)
    changed = True
if changed:
    open(path, 'w', encoding='utf-8').write(s)
    print('[51v1] ConfigManageViewModel.tmdbState 已改默认开＋默认 key')
else:
    print('[51v1] ConfigManageViewModel.tmdbState 已是默认开＋默认 key，跳过')
PYEOF

# --- 收尾断言 ---
# --- [51v3] TmdbImages.isActive：KV 存空也回落内置 key ---
python3 - "$TI" "$TMDB_KEY" <<'PYEOF'
import sys
path, key = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
old = '        KV.get(KVKeys.TMDB_ENABLE, true) && KV.get(KVKeys.TMDB_API_KEY, "' + key + '").isNotBlank() // [51v1]'
new = '        KV.get(KVKeys.TMDB_ENABLE, true) && KV.get(KVKeys.TMDB_API_KEY, "' + key + '").ifEmpty { "' + key + '" }.isNotBlank() // [51v1][51v3]'
if new not in s:
    assert s.count(old) == 1, '[51v3] TmdbImages.isActive 空值回落锚点异常'
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[51v3] TmdbImages.isActive 已加空值回落内置 key')
else:
    print('[51v3] TmdbImages.isActive 已是空值回落内置 key，跳过')
PYEOF

# --- [51v3] TmdbPoster.readApiKey：KV 存空也回落内置 key ---
python3 - "$TP" "$TMDB_KEY" <<'PYEOF'
import sys
path, key = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
old = '        KV.get(KVKeys.TMDB_API_KEY, "' + key + '").trim() // [51v1]'
new = '        KV.get(KVKeys.TMDB_API_KEY, "' + key + '").ifEmpty { "' + key + '" }.trim() // [51v1][51v3]'
if new not in s:
    assert s.count(old) == 1, '[51v3] TmdbPoster.readApiKey 空值回落锚点异常'
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[51v3] TmdbPoster.readApiKey 已加空值回落内置 key')
else:
    print('[51v3] TmdbPoster.readApiKey 已是空值回落内置 key，跳过')
PYEOF

# --- [51v3] ConfigManageViewModel.tmdbState：KV 存空也回落内置 key ---
python3 - "$CM" "$TMDB_KEY" <<'PYEOF'
import sys
path, key = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
old = '            apiKey = KV.get(KVKeys.TMDB_API_KEY, "' + key + '"), // [51v1]'
new = '            apiKey = KV.get(KVKeys.TMDB_API_KEY, "' + key + '").ifEmpty { "' + key + '" }, // [51v1][51v3]'
if new not in s and "[51v5]" not in s:  # [51v5] v5 已应用（tmdbState 显示不再回落）时跳过，防二跑把 .ifEmpty 加回来
    assert s.count(old) == 1, '[51v3] ConfigManageViewModel apiKey 空值回落锚点异常'
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[51v3] ConfigManageViewModel.tmdbState 已加空值回落内置 key')
else:
    print('[51v3] ConfigManageViewModel.tmdbState 已是空值回落内置 key，跳过')
PYEOF

# --- [51v3] ConfigTmdbPage：API Key 栏加占位“内置公共 Key，可能失效”（官方同款） ---
python3 - "$CT" <<'PYEOF'
import sys
path = sys.argv[1]
s = open(path, encoding='utf-8').read()
old = '''                TmdbTextField(
                    label = stringResource(R.string.tmdb_api_key),
                    value = state.apiKey,
                    onValueChange = actions.setApiKey,
                    masked = true,
                    clearable = true,
                )'''
new = '''                TmdbTextField(
                    label = stringResource(R.string.tmdb_api_key),
                    value = state.apiKey,
                    onValueChange = actions.setApiKey,
                    placeholder = "内置公共 Key，可能失效", // [51v3]
                    masked = true,
                    clearable = true,
                )'''
if new not in s and "isBuiltInKey" not in s:  # [51v4] v4 已应用时跳过，防二跑 exit 1
    assert s.count(old) == 1, '[51v3] ConfigTmdbPage API Key 占位锚点异常'
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[51v3] ConfigTmdbPage API Key 栏已加占位说明')
else:
    print('[51v3] ConfigTmdbPage API Key 栏已有占位说明，跳过')
PYEOF

# --- [51v4] ConfigTmdbPage：内嵌 key 不显示圆点，栏里显示文案“（已内置key，失效请自行更换）” ---
# 判定只认“当前生效 key 是不是内嵌那把”（空或等于内嵌 key 即内置），不另存 flag；比较用 v3 同一份 key。
python3 - "$CT" "$TMDB_KEY" <<'PYEOF'
import sys
path, key = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
hint = "（已内置key，失效请自行更换）"
old = '''                TmdbTextField(
                    label = stringResource(R.string.tmdb_api_key),
                    value = state.apiKey,
                    onValueChange = actions.setApiKey,
                    placeholder = "内置公共 Key，可能失效", // [51v3]
                    masked = true,
                    clearable = true,
                )'''
new = '''                // [51v4] 内嵌 key 不显示圆点：当前生效 key 为空或等于内嵌 key 时，栏里显示文案而非 key 本身（眼睛也看不到 key 明文）；用户填了 key 时显示用户 key（masked 圆点）。
                val isBuiltInKey = state.apiKey.isEmpty() || state.apiKey == "''' + key + '''"
                val builtInHint = "''' + hint + '''"
                TmdbTextField(
                    label = stringResource(R.string.tmdb_api_key),
                    value = if (isBuiltInKey) builtInHint else state.apiKey,
                    onValueChange = { newValue ->
                        if (!isBuiltInKey) {
                            actions.setApiKey(newValue)
                        } else if (newValue == builtInHint) {
                            // 未改动
                        } else if (newValue.startsWith(builtInHint)) {
                            val typed = newValue.removePrefix(builtInHint)
                            if (typed.isNotEmpty()) actions.setApiKey(typed)
                        } else if (newValue.isEmpty()) {
                            actions.setApiKey("")
                        } else if (builtInHint.startsWith(newValue)) {
                            // 正在删文案本身，忽略（未删空前不写回）
                        } else {
                            actions.setApiKey(newValue)
                        }
                    },
                    placeholder = "内置公共 Key，可能失效", // [51v3]
                    masked = !isBuiltInKey,
                    clearable = true,
                )'''
if "isBuiltInKey" not in s and "[51v5]" not in s:  # [51v5] v5 已应用（栏恢复主体原文）时跳过，防二跑把 builtInHint 加回来
    assert s.count(old) == 1, '[51v4] ConfigTmdbPage 内嵌 key 显示文案锚点异常'
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[51v4] ConfigTmdbPage API Key 栏已改内嵌 key 显示文案')
else:
    print('[51v4] ConfigTmdbPage API Key 栏已有内嵌 key 显示文案，跳过')
PYEOF

# --- [51v4] ConfigManageViewModel testTmdbApi：测试接口用内置 key 回落（栏清空回落内置时，测试仍走内置 key） ---
python3 - "$CM" "$TMDB_KEY" <<'PYEOF'
import sys
path, key = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
old = '''        tmdbState.value = tmdbState.value.copy(apiBaseError = false)
        val apiKey = tmdbState.value.apiKey.trim()'''
new = '''        tmdbState.value = tmdbState.value.copy(apiBaseError = false)
        val apiKey = tmdbState.value.apiKey.trim().ifEmpty { "''' + key + '''" } // [51v4]'''
if new not in s:
    assert s.count(old) == 1, '[51v4] ConfigManageViewModel testApi 锚点异常'
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[51v4] ConfigManageViewModel testApi 已用内置 key 回落')
else:
    print('[51v4] ConfigManageViewModel testApi 已用内置 key 回落，跳过')
PYEOF

# --- [51v4] ConfigManageViewModel testTmdbImage：测试图片也用内置 key 回落 ---
python3 - "$CM" "$TMDB_KEY" <<'PYEOF'
import sys
path, key = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
old = '''        tmdbState.value = tmdbState.value.copy(imageBaseError = false)
        val apiKey = tmdbState.value.apiKey.trim()'''
new = '''        tmdbState.value = tmdbState.value.copy(imageBaseError = false)
        val apiKey = tmdbState.value.apiKey.trim().ifEmpty { "''' + key + '''" } // [51v4]'''
if new not in s:
    assert s.count(old) == 1, '[51v4] ConfigManageViewModel testImage 锚点异常'
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[51v4] ConfigManageViewModel testImage 已用内置 key 回落')
else:
    print('[51v4] ConfigManageViewModel testImage 已用内置 key 回落，跳过')
PYEOF

# --- [51v5] ConfigManageViewModel.tmdbState：显示不再回落内置 key（栏空即空栏；内嵌 key 只在用 key 的逻辑里回落）；默认值改空（全新安装 KV 无值时栏不冒圆点） ---
python3 - "$CM" "$TMDB_KEY" <<'PYEOF'
import sys
path, key = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
old = '            apiKey = KV.get(KVKeys.TMDB_API_KEY, "' + key + '").ifEmpty { "' + key + '" }, // [51v1][51v3]'
old_v5 = '            apiKey = KV.get(KVKeys.TMDB_API_KEY, "' + key + '"), // [51v1][51v3][51v5]'
new = '            apiKey = KV.get(KVKeys.TMDB_API_KEY, ""), // [51v1][51v3][51v5]'
if new not in s:
    if s.count(old) == 1:
        s = s.replace(old, new, 1)
        open(path, 'w', encoding='utf-8').write(s)
        print('[51v5] ConfigManageViewModel.tmdbState 已去掉显示回落、默认值改空')
    elif s.count(old_v5) == 1:
        s = s.replace(old_v5, new, 1)
        open(path, 'w', encoding='utf-8').write(s)
        print('[51v5] ConfigManageViewModel.tmdbState 默认值已改空（旧 v5 行形）')
    else:
        assert False, '[51v5] ConfigManageViewModel tmdbState 默认值改空锚点异常'
else:
    print('[51v5] ConfigManageViewModel.tmdbState 默认值已为空，跳过')
PYEOF

# --- [51v5] ConfigTmdbPage：删 v4 的 builtInHint 条件 value 逻辑，栏恢复主体原文（value=state.apiKey，空即空栏＋占位） ---
python3 - "$CT" "$TMDB_KEY" <<'PYEOF'
import sys
path, key = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
old = '''                // [51v4] 内嵌 key 不显示圆点：当前生效 key 为空或等于内嵌 key 时，栏里显示文案而非 key 本身（眼睛也看不到 key 明文）；用户填了 key 时显示用户 key（masked 圆点）。
                val isBuiltInKey = state.apiKey.isEmpty() || state.apiKey == "''' + key + '''"
                val builtInHint = "（已内置key，失效请自行更换）"
                TmdbTextField(
                    label = stringResource(R.string.tmdb_api_key),
                    value = if (isBuiltInKey) builtInHint else state.apiKey,
                    onValueChange = { newValue ->
                        if (!isBuiltInKey) {
                            actions.setApiKey(newValue)
                        } else if (newValue == builtInHint) {
                            // 未改动
                        } else if (newValue.startsWith(builtInHint)) {
                            val typed = newValue.removePrefix(builtInHint)
                            if (typed.isNotEmpty()) actions.setApiKey(typed)
                        } else if (newValue.isEmpty()) {
                            actions.setApiKey("")
                        } else if (builtInHint.startsWith(newValue)) {
                            // 正在删文案本身，忽略（未删空前不写回）
                        } else {
                            actions.setApiKey(newValue)
                        }
                    },
                    placeholder = "内置公共 Key，可能失效", // [51v3]
                    masked = !isBuiltInKey,
                    clearable = true,
                )'''
new = '''                // [51v5] 按官方做法：栏恢复主体原文（value=state.apiKey，空即空栏＋占位）；内嵌 key 只在用 key 的逻辑里回落，绝不塞进栏显示。
                TmdbTextField(
                    label = stringResource(R.string.tmdb_api_key),
                    value = state.apiKey,
                    onValueChange = actions.setApiKey,
                    placeholder = "内置公共 Key，可能失效", // [51v3]
                    masked = true,
                    clearable = true,
                )'''
if "isBuiltInKey" in s:
    assert s.count(old) == 1, '[51v5] ConfigTmdbPage 删 v4 文案逻辑锚点异常'
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print('[51v5] ConfigTmdbPage 已删 v4 文案逻辑，栏恢复主体原文')
else:
    print('[51v5] ConfigTmdbPage 已是主体原文栏，跳过')
PYEOF

grep -F -q 'KV.get(KVKeys.TMDB_ENABLE, true)' "$TI" || { echo "[51] 收尾：TmdbImages 未默认开" >&2; exit 1; }
grep -F -q 'KV.get(KVKeys.TMDB_API_KEY, "'"$TMDB_KEY"'")' "$TI" || { echo "[51] 收尾：TmdbImages 未嵌默认 key" >&2; exit 1; }
grep -F -q 'KV.get(KVKeys.TMDB_API_KEY, "'"$TMDB_KEY"'")' "$TP" || { echo "[51] 收尾：TmdbPoster 未嵌默认 key" >&2; exit 1; }
grep -F -q 'KV.get(KVKeys.TMDB_ENABLE, true)' "$CM" || { echo "[51] 收尾：ConfigManageViewModel 未默认开" >&2; exit 1; }
grep -F -q 'apiKey = KV.get(KVKeys.TMDB_API_KEY, ""), // [51v1][51v3][51v5]' "$CM" || { echo "[51] 收尾：ConfigManageViewModel tmdbState 默认值不为空" >&2; exit 1; }
grep -F -q '.ifEmpty { "'"$TMDB_KEY"'" }' "$TI" || { echo "[51] 收尾：TmdbImages 未加空值回落" >&2; exit 1; }
grep -F -q '.ifEmpty { "'"$TMDB_KEY"'" }' "$TP" || { echo "[51] 收尾：TmdbPoster 未加空值回落" >&2; exit 1; }
grep -F -q '.ifEmpty { "'"$TMDB_KEY"'" }' "$CM" || { echo "[51] 收尾：ConfigManageViewModel 未加空值回落" >&2; exit 1; }
! grep -F -q 'apiKey = KV.get(KVKeys.TMDB_API_KEY, "'"$TMDB_KEY"'").ifEmpty' "$CM" || { echo "[51] 收尾：ConfigManageViewModel tmdbState 仍有显示回落" >&2; exit 1; }
grep -F -q '内置公共 Key，可能失效' "$CT" || { echo "[51] 收尾：ConfigTmdbPage 未加占位说明" >&2; exit 1; }
grep -F -q 'value = state.apiKey,' "$CT" || { echo "[51] 收尾：ConfigTmdbPage 未恢复主体原文栏" >&2; exit 1; }
grep -F -q '[51v5]' "$CT" || { echo "[51] 收尾：ConfigTmdbPage 未加 v5 标记" >&2; exit 1; }
! grep -F -q 'isBuiltInKey' "$CT" || { echo "[51] 收尾：ConfigTmdbPage 仍有 v4 文案逻辑" >&2; exit 1; }
! grep -F -q '（已内置key，失效请自行更换）' "$CT" || { echo "[51] 收尾：ConfigTmdbPage 仍有 v4 文案" >&2; exit 1; }
grep -F -q 'trim().ifEmpty' "$CM" || { echo "[51] 收尾：测试接口未用内置 key 回落" >&2; exit 1; }
echo "[51] TMDB 默认 key 已嵌（默认开＋默认 key；内嵌 key 只在用 key 的逻辑里回落，栏空即空栏＋占位；用户 key 显示圆点）"
