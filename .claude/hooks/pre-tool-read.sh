#!/usr/bin/env bash

set -euo pipefail

# @NOTE: Deny reads of blocked paths, allow_large, and ranges over 5000 characters

INPUT="$(cat)"
FILE_PATH=$(jq -r '.tool_input.file_path' <<<"$INPUT")
INSTRUCTION=$(
  cat <<EOF
代わりに offset と limit、または rg、head、tail を使ってください。

使い方:
- offset と limit: 狭い範囲を読む
- rg --heading -n: シンボルやクラスを探す
- sed -n START,ENDp: 狭い範囲を読む
- head -c: 先頭の N バイトを読む
- tail -c: 末尾の N バイトを読む

例:
  rg --heading -n 'def perform' $FILE_PATH
  sed -n '120,180p' $FILE_PATH
  head -c 5000 $FILE_PATH
  tail -c 5000 $FILE_PATH
EOF
)

deny() {
  local reason="$1"

  jq -n \
    --arg reason "$reason" \
    '{
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision: "deny",
        permissionDecisionReason: $reason
      }
    }'

  exit 2
}

if jq -e '.tool_input.allow_large == true' <<<"$INPUT" >/dev/null; then
  deny "allow_large は禁止されています。${INSTRUCTION}"
fi

case "$FILE_PATH" in
node_modules/* | */node_modules/* | \
  deprecated/* | */deprecated/*)
  deny "読み込みが禁止されたパスです: $FILE_PATH"
  ;;
esac

if [[ -f "$FILE_PATH" ]]; then
  OFFSET=$(jq -r '[.tool_input.offset // 1, 1] | max' <<<"$INPUT")
  LIMIT=$(jq -r '.tool_input.limit // 0' <<<"$INPUT")
  CHARS=$(awk -v start="$OFFSET" -v limit="$LIMIT" \
    'NR >= start && (limit == 0 || NR < start + limit)' "$FILE_PATH" |
    LC_ALL=en_US.UTF-8 wc -m)

  if ((CHARS > 5000)); then
    deny "ファイルが大きすぎるため読み込めません: $FILE_PATH ($((CHARS))文字)。${INSTRUCTION}"
  fi
fi
