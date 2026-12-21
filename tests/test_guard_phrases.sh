#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
trap 'echo "Failed at line $LINENO" >&2' ERR
mkdir "$tmp/.agents"
export BANNED_PHRASES_FILE="$tmp/.agents/banned-phrases.md"
ln -s "$tmp/list" "$BANNED_PHRASES_FILE"
core="$root/bin/guard-phrases"
claude="$root/bin/claude-guard-phrases"
codex="$root/bin/codex-guard-phrases"
agy="$root/bin/agy-guard-phrases"

run() {
    local rc=0
    "$2" "${@:4}" <<<"$3" >"$tmp/out" 2>"$tmp/err" || rc=$?
    if [[ $rc != "$1" ]]; then
        cat "$tmp/err" >&2
        echo "Expected $1 from $2, got $rc for $3" >&2
        exit 1
    fi
}
check() { run "$1" "$core" "$2" check; }
json() {
    run 0 "$1" "$2"
    jq -e --argjson want "$3" '. == $want' "$tmp/out" >/dev/null
}
for invalid in missing malformed; do
    if [[ $invalid == malformed ]]; then echo '## Exact phrases' >"$tmp/list"; fi
    check 0 'a+b (c)'
    [[ -s "$tmp/err" ]]
    run 0 "$core" "" session
    [[ ! -s "$tmp/out" ]]
    if [[ $invalid == missing ]]; then [[ ! -s "$tmp/err" ]]; fi
done
printf '%s\n' '# Banned phrases' '' '## Consolidated patterns' '' '## Exact phrases' '' '```text' '```' >"$tmp/list"
json "$codex" '{"hook_event_name":"SessionStart"}' '{}'
json "$agy" '{"hookEventName":"SessionStart"}' '{}'
cat >"$tmp/list" <<'RULES'
# Banned phrases

## Consolidated patterns

### State facts

- Bad: "An elegant fix."
- Good: "One call."

## Exact phrases

```text
is the part I'd skip
a+b (c)
# literal
say "hello"
café
```
RULES
context="$("$core" session)"
[[ "$context" == *'An elegant fix.'* && "$context" == *'# literal'* ]]
check 0 'An elegant fix.'
check 0 'aaab c'
check 0 "\`a+b (c)\`"
check 0 '```text
a+b (c)
```'
check 2 'CAFÉ'
check 2 '# literal'
check 2 'say “hello”'
check 2 "IS THE PART **I’d
skip**"
check 2 "a+b (c) and # literal"
grep -Fx 'a+b (c)' "$tmp/err"
grep -Fx '# literal' "$tmp/err"
check 2 'a+b (c)'
reason="$(cat "$tmp/err")"
[[ "$reason" == *'Send the reply again'* ]]
run 0 "$claude" '{"hook_event_name":"SessionStart"}'
[[ "$(cat "$tmp/out")" == "$context" ]]
json "$codex" '{"hook_event_name":"SessionStart"}' \
    "$(jq -n --arg t "$context" '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:$t}}')"
json "$agy" '{"hookEventName":"SessionStart"}' \
    "$(jq -n --arg t "$context" '{injectSteps:[{systemMessage:{systemMessage:$t}}]}')"
stop='{"hook_event_name":"Stop","last_assistant_message":"a+b (c)"}'
run 2 "$claude" "$stop"
[[ ! -s "$tmp/out" && "$(cat "$tmp/err")" == "$reason" ]]
json "$codex" "$stop" "$(jq -n --arg reason "$reason" '{decision:"block",reason:$reason}')"
for payload in "$(jq '.stop_hook_active=true' <<<"$stop")" '{"hook_event_name":"Stop","last_assistant_message":"fine"}'; do
    run 0 "$claude" "$payload"
    [[ ! -s "$tmp/out" && ! -s "$tmp/err" ]]
    json "$codex" "$payload" '{}'
done
stop="$(jq -n --arg path "$tmp/transcript.jsonl" '{hookEventName:"Stop",terminationReason:"NO_TOOL_CALL",transcriptPath:$path}')"
json "$agy" "$stop" '{}'
echo '{"type":"PLANNER_RESPONSE","content":"safe"}' >"$tmp/transcript.jsonl"
cat >"$tmp/transcript_full.jsonl" <<'JSONL'
{"type":"PLANNER_RESPONSE","content":"earlier"}
{"type":"PLANNER_RESPONSE","content":"a+b (c)","tool_calls":[]}
{"type":"PLANNER_RESPONSE","content":"tool","tool_calls":[{}]}
{"type":"PLANNER_RESPONSE","content":""}
{"type":"USER_INPUT","content":"later"}
JSONL
rewrite="$(jq -n --arg reason "$reason" '{decision:"continue",reason:$reason}')"
json "$agy" "$stop" "$rewrite"
json "$agy" "$(jq '.continuationActive=true' <<<"$stop")" '{}'
json "$agy" "$(jq '.terminationReason="ERROR"' <<<"$stop")" '{}'
mv "$tmp/transcript_full.jsonl" "$tmp/transcript.jsonl"
json "$agy" "$stop" "$rewrite"
for event in SessionStart Stop; do
    jq -e --arg e "$event" '.hooks[$e] == [{hooks:[{type:"command",command:"$HOME/bin/codex-guard-phrases"}]}]' "$root/codex/hooks.json" >/dev/null
    jq -e --arg e "$event" '.["guard-phrases"][$e] == [{type:"command",command:"$HOME/bin/agy-guard-phrases"}]' "$root/antigravity/hooks.json" >/dev/null
done
# A fresh shell needs the Homebrew jq path even without the real user profile.
# shellcheck disable=SC2016  # expand PATH in the child shell
printf 'export PATH="%s:$PATH"\n' "$(dirname "$(command -v jq)")" >"$tmp/.zshenv"
[[ "$(env -i HOME="$tmp" zsh -c '"$1" session' zsh "$core")" == "$context" ]]
echo "Phrase checks and harness contracts passed"
