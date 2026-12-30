#!/usr/bin/env bash
# plan-commit-guard hook のテスト。依存は jq と git のみ。
# temp 配下の repo に疑似の hook 入力を渡し、deny / 許可を確かめる。
# 使い方: bash tests/plan-commit-guard.sh   (失敗があれば exit 1)
set -u

ROOT=$(cd "$(dirname "$0")/.." && pwd)
HOOK="$ROOT/src/hooks/plan-commit-guard.sh"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null

pass=0
fail=0
ok() { pass=$((pass + 1)); echo "PASS: $1"; }
ng() { fail=$((fail + 1)); echo "FAIL: $1"; }

# 空の commit を 1 つ持つ repo を作り、パスを返す
make_repo() {
  local d="$TMP/$1"
  git init -q "$d"
  git -C "$d" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m init
  mkdir -p "$d/docs/plans"
  printf '%s' "$d"
}

# hook を実行して出力を返す。引数: <cwd> <command> [tool_name]
run_hook() {
  jq -nc --arg c "$1" --arg m "$2" --arg t "${3:-Bash}" \
    '{tool_name:$t,cwd:$c,tool_input:{command:$m}}' | (cd "$1" && bash "$HOOK")
}

# expect <deny|allow> <name> <cwd> <command> [tool_name]
expect() {
  local want=$1 name=$2 out got=allow
  out=$(run_hook "${@:3}")
  [ "$(jq -r '.hookSpecificOutput.permissionDecision // empty' <<<"$out")" = deny ] && got=deny
  if [ "$got" = "$want" ]; then ok "$name"; else ng "$name (want=$want got=$got)"; fi
}

# 計画ファイルが untracked の repo
untracked=$(make_repo untracked)
echo x >"$untracked/docs/plans/x.md"

# 計画ファイルが staged 済みの repo
staged=$(make_repo staged)
echo x >"$staged/docs/plans/x.md"
git -C "$staged" add docs/plans/x.md

# 計画ファイルが追跡済みで、変更されているが staged ではない repo
tracked=$(make_repo tracked)
echo x >"$tracked/docs/plans/x.md"
git -C "$tracked" add docs/plans/x.md
git -C "$tracked" -c user.name=t -c user.email=t@example.com commit -q -m plan
echo y >>"$tracked/docs/plans/x.md"

# 計画ファイルが無い repo
clean=$(make_repo clean)

expect deny "git add <plan>" "$untracked" 'git add docs/plans/x.md'
expect deny "git -C . add <plan>" "$untracked" 'git -C . add docs/plans/x.md'
expect deny "git stage <plan>" "$untracked" 'git stage docs/plans/x.md'
expect deny "クォートされた plan path の add" "$untracked" 'git add "docs/plans/x.md"'
expect deny "git add <plan> && git commit" "$untracked" 'git add docs/plans/x.md && git commit -m x'
expect deny "git add -A && git commit (untracked の plan)" "$untracked" 'git add -A && git commit -m x'
expect deny "git add . && git commit (untracked の plan)" "$untracked" 'git add . && git commit -m x'
expect deny "git add -A だけでも plan が staged になるなら deny" "$untracked" 'git add -A'
expect allow "git add -A && git commit (plan が無い repo)" "$clean" 'git add -A && git commit -m x'

expect deny "staged の plan がある git commit" "$staged" 'git commit -m x'
expect deny "git -c k=v commit" "$staged" 'git -c k=v commit -m x'
expect deny "git -C <dir> commit は dir の repo を見る" "$TMP" "git -C $staged commit -m x"
expect deny "cd <dir> && git commit は dir の repo を見る" "$TMP" "cd $staged && git commit -m x"
expect allow "git -C <plan の無い repo> commit" "$staged" "git -C $clean commit -m x"

expect deny "git commit -am (追跡済み plan の変更)" "$tracked" 'git commit -am x'
expect allow "git commit -m (追跡済み plan の変更は staged でない)" "$tracked" 'git commit -m x'
expect allow "git commit -am (untracked の plan は対象外)" "$untracked" 'git commit -am x'

# add の引数は git (add -n) に解釈させる: ディレクトリ、glob、末尾スラッシュなし、結合フラグ
multi=$(make_repo multi)
mkdir -p "$multi/src"
echo x >"$multi/docs/plans/x.md"
echo x >"$multi/docs/other.md"
echo x >"$multi/src/a.txt"
expect deny "git add docs/ && git commit" "$multi" 'git add docs/ && git commit -m x'
expect deny "git add docs/plans (末尾スラッシュなし)" "$multi" 'git add docs/plans'
expect deny "git add 'docs/*' (glob)" "$multi" "git add 'docs/*'"
expect deny "git add -Av && git commit" "$multi" 'git add -Av && git commit -m x'
expect deny "git add docs src && git commit" "$multi" 'git add docs src && git commit -m x'
expect deny "git add --all && git commit" "$multi" 'git add --all && git commit -m x'
expect allow "cd src && git add . && git commit (. は src)" "$multi" 'cd src && git add . && git commit -m x'
expect allow "git add src" "$multi" 'git add src && git commit -m x'
expect deny "引数なしの git commit (staged の plan)" "$staged" 'git commit'

# 追跡済みの plan を repo から消すのは規約どおりなので許可する (commit に残るパスだけを数える)
make_tracked() {
  local d
  d=$(make_repo "$1")
  echo x >"$d/docs/plans/a.md"
  git -C "$d" add docs/plans/a.md
  git -C "$d" -c user.name=t -c user.email=t@example.com commit -q -m plan
  printf '%s' "$d"
}
r=$(make_tracked rm1)
git -C "$r" rm -q docs/plans/a.md
expect allow "git rm した plan の commit" "$r" 'git commit -m x'
r=$(make_tracked rm2)
rm "$r/docs/plans/a.md"
expect allow "作業ツリーから消した plan の commit -am" "$r" 'git commit -am x'
expect allow "作業ツリーから消した plan の git add -A" "$r" 'git add -A'
expect allow "作業ツリーから消した plan の git add <dir>" "$r" 'git add docs'
r=$(make_tracked mod1)
echo y >>"$r/docs/plans/a.md"
git -C "$r" add docs/plans/a.md
expect deny "変更して staged にした plan の commit" "$r" 'git commit -m x'
r=$(make_tracked mv1)
git -C "$r" mv docs/plans/a.md docs/plans/b.md
expect deny "plan から別の plan への rename" "$r" 'git commit -m x'

expect allow "ls docs/plans/" "$untracked" 'ls docs/plans/'
expect allow "commit && ls docs/plans/ (plan は staged でない)" "$untracked" 'git commit -m wip && ls docs/plans/'
expect allow "echo の文字列に git add <plan>" "$untracked" 'echo "git add docs/plans/x.md"'
expect allow "commit message に git add <plan>" "$untracked" 'git commit -m "do not git add docs/plans/x.md && echo"'
expect allow "heredoc 内の git add <plan>" "$untracked" $'cat <<\'EOF\' >notes.txt\ngit add docs/plans/x.md\nEOF\nls'
expect allow "git 以外のコマンドの引数" "$untracked" 'grep -r foo docs/plans/'

nongit="$TMP/nongit"
mkdir -p "$nongit"
expect allow "git repo でなければ add でも許可" "$nongit" 'git add docs/plans/x.md'
expect allow "git repo でなければ commit も許可" "$nongit" 'git commit -m x'
expect allow "Bash 以外のツール" "$staged" 'git commit -m x' Edit

echo
echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
