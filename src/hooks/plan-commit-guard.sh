#!/usr/bin/env bash
# PreToolUse (Bash) hook: 計画ファイルを含む git commit / git add (stage) をブロックする。
# 文字列の一致ではなく git の状態で判定する: add / stage は `git add -n` (dry run) に引数を解釈させ、
# commit は staged と、-a なら追跡済みの変更を見る。クォート内・heredoc 内の文字列には反応しない。
# 未対応: `command git` / `time git` / `--git-dir=` 前置、`git commit -- <pathspec>`、空白を含む path。
# hook 自体の失敗で全 Bash が止まらないよう、判定不能時は許可 (exit 0) に倒す。
set -u

input=$(cat) || exit 0
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null) || exit 0
case $cmd in *git*) ;; *) exit 0 ;; esac
[ "$(printf '%s' "$input" | jq -r '.tool_name // empty')" = Bash ] || exit 0
cwd=$(printf '%s' "$input" | jq -r '.cwd // "."')

# 計画ファイルとみなすパスパターン
PATTERN='(^|/)docs/plans/|(^|/)docs/superpowers/|(^|/)\.claude/plans/|\.plan\.md$|(^|/)PLAN\.md$'
SOH=$'\001'

# heredoc 本体と、空白・区切りを含むクォート文字列を落とし、; & | () 改行で 1 行 1 コマンドにする
segments=$(printf '%s\n' "$cmd" | awk -v q="'" '
  d != "" { t = $0; sub(/^[ \t]+/, "", t); if (t == d) d = ""; next }
  { print }
  match($0, "<<-?[ ]*[\"" q "]?[A-Za-z_]+") { d = substr($0, RSTART, RLENGTH); sub("^<<-?[ ]*[\"" q "]?", "", d) }' |
  tr '\n' "$SOH" | sed -E \
    -e "s/\"[^\"]*[ ;&|$SOH][^\"]*\"/Q/g" -e "s/'[^']*[ ;&|$SOH][^']*'/Q/g" \
    -e "s/[\"']//g" | tr "$SOH;&|()" '\n')

resolve() { (cd "$1" 2>/dev/null && cd "$2" 2>/dev/null && pwd) || printf '%s' "$1"; } # resolve <base> <rel>

hits=""
while read -r -a t; do
  i=0
  while [[ ${t[i]:-} == *=* ]]; do i=$((i + 1)); done
  case ${t[i]:-} in
  cd) cwd=$(resolve "$cwd" "${t[i + 1]:-.}"); continue ;;
  git | */git) ;;
  *) continue ;;
  esac
  i=$((i + 1))
  dir=$cwd
  while [ -n "${t[i]:-}" ]; do
    case ${t[i]} in
    -C) dir=$(resolve "$dir" "${t[i + 1]:-.}"); i=$((i + 2)) ;;
    -c) i=$((i + 2)) ;;
    -*) i=$((i + 1)) ;;
    *) break ;;
    esac
  done
  git -C "$dir" rev-parse --git-dir >/dev/null 2>&1 || continue
  sub=${t[i]:-}
  args=("${t[@]:i+1}")

  case $sub in
  add | stage) out=$(git -C "$dir" add -n ${args[@]+"${args[@]}"} 2>/dev/null | sed -nE "s/^add '(.*)'\$/\\1/p") ;;
  commit)
    out=$(git -C "$dir" diff --cached --diff-filter=d --name-only 2>/dev/null)
    [[ " ${args[*]+"${args[*]}"} " =~ \ (-[a-zA-Z]*a[a-zA-Z]*|--all)\  ]] && out+=$'\n'$(git -C "$dir" diff --diff-filter=d --name-only 2>/dev/null) ;;
  *) continue ;;
  esac
  hits+=$(printf '%s\n' "$out" | grep -E "$PATTERN")$'\n'
done <<<"$segments"

all=$(printf '%s' "$hits" | grep -v '^$' | sort -u)
[ -z "$all" ] && exit 0

reason="計画ファイルは commit しない運用です (rules/common/git-workflow.md)。検出: $(printf '%s' "$all" | tr '\n' ' ')— unstage してから commit するか、ユーザーの明示的な依頼がある場合のみ確認の上で進めてください。"
jq -cn --arg r "$reason" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
