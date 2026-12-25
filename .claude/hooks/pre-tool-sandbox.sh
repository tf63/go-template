#!/usr/bin/env bash

set -euo pipefail
trap 'exit 2' ERR

allow() {
  exit 0
}

deny() {
  echo "$1" >&2
  exit 2
}

INPUT=$(cat)
COMBINED=$(jq -r '
  (.tool_input.command // "")
  | gsub("\\\\(.|\n)|\u0027[^\u0027]*\u0027|\"(\\\\(.|\n)|[^\"\\\\])*\""; "")
  | gsub("^\\s+|\\s+$"; "")
  | test("(^|[|;&\n(`])\\s*(mkdir|cp|mv|golangci-lint|go\\s+(test|build|list|doc)|git\\s+(add|commit|status|diff|show|log|branch|push)|gh\\s+pr\\s+(view|diff|list|create|review|comment|edit))(\\s|[|<>;&)`]|$)")
    and test("[|<>;&\n`]|\\$\\(")
' <<<"$INPUT")

if test "$COMBINED" = true; then
  deny "mkdir / cp / mv / golangci-lint / go (test, build, list, doc) / git (add, commit, status, diff, show, log, branch, push) / gh pr (view, diff, list, create, review, comment, edit) は必ず単体で実行してください。パイプ・リダイレクト（2>&1 を含む）・&& や ; や改行での連結・コマンド置換と組み合わせると、サンドボックス内で実行されて失敗します。コマンドを1つずつ分けて実行してください。"
fi

allow
