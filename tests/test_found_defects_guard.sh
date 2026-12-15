#!/usr/bin/env bash
# tests/test_found_defects_guard.sh — the decisions of bin/found-defects-guard.
#
#   bash tests/test_found_defects_guard.sh       every case, then a summary
#   bash tests/test_found_defects_guard.sh -q    failures and the summary only (sync.sh)
#
# The guard reads a Stop payload on stdin and answers in one of two ways:
#   exit 0, no output           pass — the reply may end
#   exit 0 + decision:block     the reply continues once to add the section
# Each case states which one it expects. The log goes to a temp file.

set -uo pipefail
# The session this suite runs in must not leak into its cases.
unset CLAUDE_CODE_SESSION_ID FINDINGS_SESSION

HERE="$(cd "$(dirname "$0")" && pwd)"
GUARD="${FOUND_DEFECTS_GUARD_BIN:-$HERE/../bin/found-defects-guard}"
QUIET=0
[ "${1:-}" = "-q" ] && QUIET=1
FOUND_DEFECTS_GUARD_LOG="$(mktemp)"
# The guard also records each reply's section in the findings ledger. These
# replies are fixtures: they go to a throwaway ledger, never the real one.
FINDINGS_DIR="$(mktemp -d)"
export FOUND_DEFECTS_GUARD_LOG FINDINGS_DIR PYTHONDONTWRITEBYTECODE=1
trap 'rm -rf "$FOUND_DEFECTS_GUARD_LOG" "$FINDINGS_DIR"' EXIT

pass=0
fail=0

run() { # reply, [stop_hook_active]
    jq -nc --arg m "$1" --argjson a "${2:-false}" \
        '{hook_event_name:"Stop",session_id:"t",cwd:"/tmp",stop_hook_active:$a,last_assistant_message:$m}' \
        | "$GUARD"
}

expect() { # pass|block, what, reply, [stop_hook_active]
    local out got
    out="$(run "$3" "${4:-false}")"
    # A notice alone (systemMessage, no decision) still lets the reply end.
    if [ -z "$out" ] || printf '%s' "$out" | jq -e 'has("decision") | not' >/dev/null 2>&1; then got=pass
    elif printf '%s' "$out" | jq -e '.decision == "block"' >/dev/null 2>&1; then got=block
    else got="unexpected: $out"; fi
    if [ "$got" = "$1" ]; then
        pass=$((pass + 1))
        [ "$QUIET" -eq 1 ] || printf '  ok    %-6s %s\n' "$1" "$2"
    else
        fail=$((fail + 1))
        printf '  FAIL  %s  (expected %s, got %s)\n' "$2" "$1" "$got"
    fi
}

NL=$'\n'

expect pass  "plain report"            "Готово: тесты прошли.${NL}${NL}## Предлагаю${NL}1. Запушить."
expect block "the case that made it"   "Сделал X.${NL}${NL}Ещё нашёл ошибку в каноне: lib/x.py считает лишнее. Отдельная задача, если нужна."
expect block "исправить отдельно"      "Сделал X. Баг в парсере можно исправить отдельно."
expect block "попутно заметил"         "Сделал X. Попутно заметил, что README устарел."
expect block "en: also noticed"        "Done. I also noticed the cache key is wrong."
expect block "en: out of scope"        "Done. The flaky test is out of scope here."
expect block "en: separate task"       "Done. Renaming the module is a separate task."
# Not recorded: these test the phrase check, and bare items are blocked for their ids.
FINDINGS_RECORD=off expect pass  "defect in final section" "Сделал X.${NL}${NL}## Предлагаю${NL}1. Запушить.${NL}${NL}## Найдено попутно${NL}1. [не связано] \`lib/x.py:41\` — отдельная задача — проверено. Исправить?"
FINDINGS_RECORD=off expect pass  "en final section"        "Done.${NL}${NL}## Found along the way${NL}1. [unrelated] \`a.py\` — out of scope bug — unverified. Fix?"
expect block "section not last"        "Сделал X.${NL}${NL}## Найдено попутно${NL}1. [связано] a — b — c. Исправить?${NL}${NL}## Предлагаю${NL}1. Запушить."
expect block "phrase before section"   "Ещё нашёл баг в y.${NL}${NL}## Найдено попутно${NL}1. [связано] x — z — c. Исправить?"
expect pass  "phrase in code block"    "Пример:${NL}\`\`\`${NL}Отдельная задача, если нужна.${NL}\`\`\`${NL}Готово."
expect pass  "phrase in inline code"   "Ищем \`out of scope\` в логах. Готово."
expect pass  "phrase in «quotes»"      "Правило запрещает фразы вроде «отдельная задача, если нужна». Готово."
expect pass  "phrase in blockquote"    "Было так:${NL}> Ещё нашёл ошибку. Отдельная задача.${NL}Теперь правило это ловит."
expect pass  "deferral inside proposals" "Готово.${NL}${NL}## Предлагаю${NL}1. Сделать слой 6 отдельной задачей."
expect pass  "Out of scope as a name"  "В тикете обновил раздел Out of scope: осталось одно закрепление."
expect pass  "отдельные вопросы (count)" "Обе строки записаны как отдельные вопросы. Готово."
expect pass  "отдельных вопросах"      "На отдельных вопросах разброс от −56% до +21%."
expect block "отдельной задачей"       "Сделал X. Баг в парсере — отдельной задачей."
expect pass  "отдельной задачи нет (F397)" "F396 закрыта сейчас, отдельной задачи нет. Её исправляет 0.10.5."
expect pass  "не отдельная задача"     "Это не отдельная задача, она закрыта этим релизом."
expect pass  "отдельной задачи не нужно" "Отдельной задачи не нужно: всё вошло в релиз."
expect block "отдельной задачи (genitive)" "Сделал X. Для бага в парсере заведу тикет как часть отдельной задачи."
expect block "это отдельная задача"     "Громкость по приложениям нужен COM API, а это отдельная задача."
expect block "в отдельную задачу"      "Сделал X. Баг в парсере вынесу в отдельную задачу."
expect pass  "Scheduler task, list bullet (F792)" "Записал решения:${NL}- отдельная задача на каждую копию (предложено, ответа нет)."
expect pass  "Scheduler task, object (F792)"      "Галочка At sign-in создаёт отдельную задачу в Планировщике."
expect pass  "task of a plan (F792)"   "Итоговое ревью нашло вещи, которых ни одно ревью отдельной задачи не видело."
expect pass  "отдельной задачи не было (F792)" "Отдельной задачи не было, к этому привела цепочка запросов."
expect pass  "en: no separate task"    "Done. No separate task is needed for it."
expect pass  "en: not a separate task" "Done. It is not a separate task."
expect pass  "нашёл и исправил"        "По итогам поправил формулировку и попутно нашёл и исправил ложное срабатывание хука C."
expect pass  "en: found and fixed"     "Done. I also found and fixed a stale cache key."
expect block "нашёл, но не исправил"   "Сделал X. Попутно нашёл ошибку в парсере, её стоит посмотреть."
expect pass  "second stop passes"     "Ещё нашёл ошибку. Отдельная задача." true
expect pass  "empty reply"             ""

# A section already printed: the continuation numbers on from it, not from 1.
reason_has() { # what, needle, reply
    if run "$3" | jq -r '.reason // ""' | grep -qF -- "$2"; then
        pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || printf '  ok    reason %s\n' "$1"
    else
        fail=$((fail + 1)); printf '  FAIL  reason %s  (no "%s")\n' "$1" "$2"
    fi
}
reason_has "numbers on after 3 items" "numbered from 4" \
    "Ещё нашёл баг в y.${NL}${NL}## Найдено попутно${NL}1. [связано] a — b. Исправить?${NL}2. [связано] c — d. Исправить?${NL}3. [связано] e — f. Исправить?"
# Claude Code shows the reason to the user: it stays at three lines.
n="$(run "Ещё нашёл баг в y." | jq -r '.reason' | wc -l)"
if [ "$n" -le 3 ]; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    reason fits in 3 lines"
else fail=$((fail + 1)); echo "  FAIL  reason is $n lines"; fi
out="$(run "Ещё нашёл баг в y." | jq -r '.reason')"
if ! printf '%s' "$out" | grep -qF "numbered from"; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    reason no section, no numbering hint"
else fail=$((fail + 1)); echo "  FAIL  reason no section: numbering hint present"; fi

# The notice: which F number each item got, when the reply did not say.
notice() { run "$1" | jq -r '.systemMessage // ""'; }
msg="$(notice "Готово.${NL}${NL}## Найдено попутно${NL}1. [связано] \`/tmp/n1.txt:3\` — без номера — x. Исправить?")"
if printf '%s' "$msg" | grep -qE '^  1\. F[0-9]+  n1\.txt:3 — без номера$'; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    notice maps chat number to id, file and gist"
else fail=$((fail + 1)); echo "  FAIL  notice: $msg"; fi
msg="$(notice "Готово.${NL}${NL}## Найдено попутно${NL}1. [связано] \`/tmp/n1.txt:3\` — без номера — x. Исправить?")"
if printf '%s' "$msg" | grep -q '(already recorded: open)'; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    notice marks an item already in the ledger"
else fail=$((fail + 1)); echo "  FAIL  duplicate notice: $msg"; fi
msg="$(notice "Готово.${NL}${NL}## Найдено попутно${NL}1. [связано] \`/tmp/n3.txt:9\` — очень длинное описание того, что сломано, оно не влезает в одну строку уведомления — x. Исправить?")"
if printf '%s' "$msg" | grep -qE '^  1\. F[0-9]+  n3\.txt:9 — очень длинное .{20,}…$'; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    a long gist is cut with an ellipsis"
else fail=$((fail + 1)); echo "  FAIL  long gist: $msg"; fi
msg="$(notice "Готово.${NL}${NL}## Найдено попутно${NL}1. [связано] \`/tmp/common.sh\` (validate_env) — нет проверки VPN_DNS — x. Исправить?")"
if printf '%s' "$msg" | grep -qE '^  1\. F[0-9]+  common\.sh — \(validate_env\) нет проверки VPN_DNS$'; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    a qualifier after the path keeps the gist (F722)"
else fail=$((fail + 1)); echo "  FAIL  qualifier gist: $msg"; fi
id="$(FINDINGS_DIR="$FINDINGS_DIR" "$HERE/../bin/findings" reserve --session t)"
msg="$(notice "Готово.${NL}${NL}## Найдено попутно${NL}1. $id: [связано] \`/tmp/n2.txt:4\` — с номером — x. Исправить?")"
if ! printf '%s' "$msg" | grep -q 'findings recorded'; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    no id notice when every item carries its id"
else fail=$((fail + 1)); echo "  FAIL  notice despite ids: $msg"; fi
# Items grouped by project: the labels are not items, numbering runs through.
msg="$(notice "Готово.${NL}${NL}## Найдено попутно${NL}\`/tmp\` — этот проект:${NL}1. [связано] \`/tmp/g1.txt:1\` — первая группа — x. Исправить?${NL}${NL}\`/var\`:${NL}2. [не связано] \`/tmp/g2.txt:2\` — вторая группа — x. Исправить?")"
if printf '%s' "$msg" | grep -qE '^  1\. F[0-9]+  g1\.txt:1 — первая группа$' \
   && printf '%s' "$msg" | grep -qE '^  2\. F[0-9]+  g2\.txt:2 — вторая группа$' \
   && [ "$(printf '%s' "$msg" | grep -cE '^  [0-9]+\. F')" = 2 ]; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    project labels are skipped, numbering runs through the groups"
else fail=$((fail + 1)); echo "  FAIL  grouped section: $msg"; fi

check_msg() { # what, needle, msg
    if printf '%s' "$3" | grep -qF -- "$2"; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    $1"
    else fail=$((fail + 1)); echo "  FAIL  $1: $3"; fi
}

# Ids missing or wrong in the chat are put right UNDER the reply: no block, no
# reprint — a second copy of the section came back three times (2026-11-09).
nobl() { # what, out — passes when the reply is not blocked
    if ! printf '%s' "$2" | jq -e 'has("decision")' >/dev/null 2>&1; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    $1"
    else fail=$((fail + 1)); echo "  FAIL  $1: $2"; fi
}
sm() { printf '%s' "$1" | jq -r '.systemMessage // ""'; }
out="$(run "Готово.${NL}${NL}## Найдено попутно${NL}1. [связано] \`/tmp/b1.txt:1\` — без номера — x. Исправить?${NL}${NL}Решение одной строкой: /findings park F1-F3")"
nobl "bare items: no block, no reprint" "$out"
check_msg "bare items: the notice maps chat number to id" "  1. F" "$(sm "$out")"
b1="$(sm "$out" | sed -n 's/^  1\. \(F[0-9]*\) .*/\1/p')"
check_msg "bare items: a ready answer with the real id" "Решить одной строкой: /findings fix|park|skip|done|open $b1" "$(sm "$out")"
out="$(run "Готово.${NL}${NL}## Найдено попутно${NL}1. [связано] \`/tmp/b2.txt:1\` — без номера — x. Исправить?" true)"
if ! printf '%s' "$out" | jq -e 'has("decision")' >/dev/null 2>&1; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    bare items: never a second block"
else fail=$((fail + 1)); echo "  FAIL  bare items blocked twice: $out"; fi
f1="$(FINDINGS_DIR="$FINDINGS_DIR" "$HERE/../bin/findings" reserve --session t)"
# An item carrying a guessed id that belongs to another finding: the reason
# says so, instead of "without ids" (F547 shown, F550 recorded, 2026-11-06).
taken="$(FINDINGS_DIR="$FINDINGS_DIR" "$HERE/../bin/findings" add --where /tmp/taken.txt --text "someone else's finding" --session other | sed -n 's/^added \(F[0-9]*\).*/\1/p')"
out="$(run "Готово.${NL}${NL}## Найдено попутно${NL}1. $taken: [связано] алерт следит только за старыми VM — x. Исправить?")"
nobl "a guessed taken id: no block" "$out"
new="$(sm "$out" | sed -n 's/^  1\. \(F[0-9]*\) .*/\1/p')"
check_msg "a guessed taken id: the ready answer names the real one" "open $new" "$(sm "$out")"
# The section printed again by the same session, reworded: the id names the
# same finding, nothing new is recorded (F552 beside F551, 2026-11-06).
run "Готово.${NL}${NL}## Найдено попутно${NL}1. $new: [связано] Алерт следит лишь за старыми машинами, новые без него — x. Исправить?" true >/dev/null
n="$(FINDINGS_DIR="$FINDINGS_DIR" "$HERE/../bin/findings" list --scope all --status any | grep -c 'старыми')"
if [ "$n" = 1 ]; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    a reworded reprint with its id records nothing new"
else fail=$((fail + 1)); echo "  FAIL  reprint recorded again: $n rows"; fi

# A guessed id that is free is kept: no reprint, the chat and the ledger agree
# (F493, an unused reservation of another session, went in as F557, 2026-11-07).
nxt="$(FINDINGS_DIR="$FINDINGS_DIR" "$HERE/../bin/findings" reserve --session t | tr -d F)"; nxt=$((nxt + 1))
out="$(run "Готово.${NL}${NL}## Найдено попутно${NL}1. F$nxt: [связано] \`/tmp/guess-next.txt:1\` — угадан следующий номер — x. Исправить?${NL}${NL}Решить одной строкой: /findings fix F$nxt${NL}fix — исправить · park — отложить · skip — отклонить")"
if ! printf '%s' "$out" | jq -e 'has("decision")' >/dev/null 2>&1; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    a guessed next id is kept: no reprint"
else fail=$((fail + 1)); echo "  FAIL  guessed next id: $out"; fi
check_msg "the guessed next id is the recorded one" "F$nxt " "$(FINDINGS_DIR="$FINDINGS_DIR" "$HERE/../bin/findings" list --scope all)"
old="$(jq -nc --arg ts "$(date -u -d '-2 hours' +%Y-%m-%dT%H:%M:%S+0000)" --argjson i "$((nxt + 1))" '{op:"reserve",ts:$ts,ids:[$i],session:"stale"}')"
printf '%s\n' "$old" >> "$FINDINGS_DIR/ledger.jsonl"
out="$(run "Готово.${NL}${NL}## Найдено попутно${NL}1. F$((nxt + 1)): [связано] \`/tmp/guess-stale.txt:1\` — старый чужой резерв — x. Исправить?${NL}${NL}Решить одной строкой: /findings fix F$((nxt + 1))${NL}fix — исправить · park — отложить · skip — отклонить")"
if ! printf '%s' "$out" | jq -e 'has("decision")' >/dev/null 2>&1; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    another session's unused reservation, over an hour old, is kept"
else fail=$((fail + 1)); echo "  FAIL  stale reservation: $out"; fi
fresh="$(FINDINGS_DIR="$FINDINGS_DIR" "$HERE/../bin/findings" reserve --session other2)"
out="$(run "Готово.${NL}${NL}## Найдено попутно${NL}1. $fresh: [связано] \`/tmp/guess-fresh.txt:1\` — свежий чужой резерв — x. Исправить?")"
nobl "a fresh reservation of another session: no block" "$out"
got="$(sm "$out" | sed -n "s/^  1\. \(F[0-9]*\) .*/\1/p")"
if [ -n "$got" ] && [ "$got" != "$fresh" ]; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    a fresh reservation of another session is not taken ($fresh → $got)"
else fail=$((fail + 1)); echo "  FAIL  fresh reservation taken: fresh=$fresh got=$got"; fi

# Another session's finding in the ready answer is foreign; one this session
# recorded earlier is a decision on it, as `fix F397 · done F395` was (F398).
fo="$(FINDINGS_DIR="$FINDINGS_DIR" "$HERE/../bin/findings" add --where /tmp/other.txt --text "found by another session" --session other | sed -n 's/^added \(F[0-9]*\).*/\1/p')"
mine="$(FINDINGS_DIR="$FINDINGS_DIR" "$HERE/../bin/findings" add --where /tmp/mine.txt --text "found earlier in this session" --session t | sed -n 's/^added \(F[0-9]*\).*/\1/p')"
out="$(run "Готово.${NL}${NL}## Найдено попутно${NL}1. $f1: [связано] \`/tmp/b3.txt:1\` — с номером — x. Исправить?${NL}${NL}Решение одной строкой: /findings park $fo")"
nobl "foreign ids in the ready answer: no block" "$out"
check_msg "foreign ids in the ready answer: the real one under the reply" "open $f1" "$(sm "$out")"
out="$(run "Готово.${NL}${NL}## Найдено попутно${NL}1. $f1: [связано] \`/tmp/b3.txt:1\` — с номером — x. Исправить?${NL}${NL}Решение одной строкой: /findings fix $f1 · done $mine${NL}fix — исправить · park — отложить · skip — отклонить")"
if ! printf '%s' "$out" | jq -e 'has("decision")' >/dev/null 2>&1; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    an earlier finding of this session in the ready answer passes (F398)"
else fail=$((fail + 1)); echo "  FAIL  own earlier id blocked: $out"; fi
out="$(run "Готово.${NL}${NL}## Найдено попутно${NL}1. $f1: [связано] \`/tmp/b3.txt:1\` — с номером — x. Исправить?${NL}${NL}Решение одной строкой: /findings park $f1${NL}fix — исправить · park — отложить · skip — отклонить")"
if [ -z "$out" ]; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    a section printed again with its ids: no block, no notice"
else fail=$((fail + 1)); echo "  FAIL  reprint with ids: $out"; fi

# The mini-help: shown by the hook when the section does not carry it.
ids="$(FINDINGS_DIR="$FINDINGS_DIR" "$HERE/../bin/findings" reserve 2 --session t)"
h1="${ids%% *}"; h2="${ids##* }"
msg="$(notice "Готово.${NL}${NL}## Найдено попутно${NL}1. $h1: [связано] \`/tmp/h1.txt:1\` — раз — x. Исправить?${NL}2. $h2: [связано] \`/tmp/h2.txt:2\` — два — x. Исправить?")"
check_msg "no mini-help in the section: the hook shows it" "fix — исправить · park — отложить" "$msg"
check_msg "the ready answer carries the section's ids" "/findings fix|park|skip|done|open $h1,$h2" "$msg"
msg="$(notice "Готово.${NL}${NL}## Найдено попутно${NL}  $h1 [related] \`/tmp/h1.txt:1\` — раз  — 2026-10-04")"
check_msg "a digest without help gets it too" "open $h1" "$msg"
msg="$(notice "Done.${NL}${NL}## Found along the way${NL}  $h2 [related] \`/tmp/h2.txt:2\` — two  — 2026-10-04")"
check_msg "English heading, English help" "fix — fix now · park — defer" "$msg"
# Codex calls the command `$findings`; its Stop payload carries `turn_id`
# (codex-rs/hooks/src/schema.rs, StopCommandInput), Claude Code's does not.
msg="$(jq -nc --arg m "Done.${NL}${NL}## Found along the way${NL}  $h2 [related] \`/tmp/h2.txt:2\` — two  — 2026-10-04" \
    '{hook_event_name:"Stop",session_id:"t",turn_id:"u1",transcript_path:null,cwd:"/tmp",stop_hook_active:false,last_assistant_message:$m}' \
    | "$GUARD" | jq -r '.systemMessage // ""')"
check_msg "codex: the ready answer names \$findings" "Decide in one line: \$findings fix|park|skip|done|open $h2" "$msg"
if printf '%s' "$msg" | grep -qF '/findings'; then fail=$((fail + 1)); echo "  FAIL  codex: a slash command in the help: $msg"
else pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    codex: no /findings in the help"; fi
msg="$(notice "Готово.${NL}${NL}## Найдено попутно${NL}  $h1 [related] \`/tmp/h1.txt:1\` — раз${NL}${NL}Решить одной строкой: /findings park $h1${NL}fix — исправить · park — отложить · skip — отклонить · done — уже исправлено · open — вернуть")"
if [ -z "$msg" ]; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    help present: the hook stays silent"
else fail=$((fail + 1)); echo "  FAIL  help present, still: $msg"; fi

# Heading variants: "Найдено по пути" was not recognised and nothing was recorded.
msg="$(notice "Готово.${NL}${NL}## Найдено по пути${NL}1. [связано] \`/tmp/v1.txt:1\` — вариант заголовка — x. Исправить?")"
check_msg "heading «Найдено по пути» is a section" "v1.txt:1 — вариант заголовка" "$msg"

# A section written mid-turn: the Stop payload holds only the last text block,
# the transcript holds the whole turn.
TR="$(mktemp)"
jq -nc '{type:"user",message:{content:"сделай X"}}' >> "$TR"
jq -nc --arg t "Сделал.${NL}${NL}## Найдено попутно${NL}1. [связано] \`/tmp/mid.txt:7\` — раздел посреди хода — x. Исправить?" \
    '{type:"assistant",message:{content:[{type:"text",text:$t},{type:"tool_use",name:"AskUserQuestion"}]}}' >> "$TR"
jq -nc '{type:"user",message:{content:[{type:"tool_result",content:"ok"}]}}' >> "$TR"
jq -nc '{type:"assistant",message:{content:[{type:"text",text:"Готово, правки внесены."}]}}' >> "$TR"
out="$(jq -nc --arg tp "$TR" '{hook_event_name:"Stop",session_id:"t",cwd:"/tmp",stop_hook_active:false,transcript_path:$tp,last_assistant_message:"Готово, правки внесены."}' | "$GUARD")"
check_msg "a mid-turn section is recorded from the transcript" "mid.txt:7 — раздел посреди хода" "$(printf '%s' "$out" | jq -r '.systemMessage // ""')"
jq -nc '{type:"user",message:{content:"следующий вопрос"}}' >> "$TR"
jq -nc '{type:"assistant",message:{content:[{type:"text",text:"Ответ без раздела."}]}}' >> "$TR"
out="$(jq -nc --arg tp "$TR" '{hook_event_name:"Stop",session_id:"t",cwd:"/tmp",stop_hook_active:false,transcript_path:$tp,last_assistant_message:"Ответ без раздела."}' | "$GUARD")"
if [ -z "$out" ]; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    an earlier turn's section is not read again"
else fail=$((fail + 1)); echo "  FAIL  earlier turn read again: $out"; fi
rm -f "$TR"

# Disabled by env, and fails open on garbage input.
out="$(FOUND_DEFECTS_GUARD=off run "Ещё нашёл ошибку. Отдельная задача.")"
if [ -z "$out" ]; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    pass   FOUND_DEFECTS_GUARD=off"
else fail=$((fail + 1)); echo "  FAIL  FOUND_DEFECTS_GUARD=off"; fi
out="$(printf 'not json' | "$GUARD")"; rc=$?
if [ -z "$out" ] && [ "$rc" -eq 0 ]; then pass=$((pass + 1)); [ "$QUIET" -eq 1 ] || echo "  ok    pass   unparsable input fails open"
else fail=$((fail + 1)); echo "  FAIL  unparsable input (rc=$rc, out=$out)"; fi

echo "found-defects-guard: passed $pass, failed $fail"
[ "$fail" -eq 0 ]
