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
FILE_PATH=$(jq -r '.tool_input.file_path // empty' <<<"$INPUT")
INSTRUCTION=$(
  cat <<EOF
代わりに offset と limit、または rg、head、tail を使ってください。

使い方:
- offset と limit: 狭い範囲を読む
- rg : シンボルやクラスを探す
- sed -n START,ENDp: 狭い範囲を読む
- head -c: 先頭の N バイトを読む
- tail -c: 末尾の N バイトを読む

例:
  rg 'def perform' $FILE_PATH
  sed -n '120,180p' $FILE_PATH
  head -c 5000 $FILE_PATH
  tail -c 5000 $FILE_PATH
EOF
)

if jq -e '.tool_input.allow_large == true' <<<"$INPUT" >/dev/null; then
  deny "allow_large は禁止されています。${INSTRUCTION}"
fi

allow
