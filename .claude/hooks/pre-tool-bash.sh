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
COMMAND=$(jq -r '.tool_input.command // empty' <<<"$INPUT")

CONFIG_FILE="${VETOL_CONFIG_PATH:-}"

if ! test -f "$CONFIG_FILE"; then
  deny "vetol がセットアップされていません。ユーザーに確認してください: ${CONFIG_FILE}"
fi

if ! DETAIL=$(vetol --config "$CONFIG_FILE" "$COMMAND" 2>&1 >/dev/null); then
  deny "コマンドを実行できません: ${COMMAND}
${DETAIL}
実行できないことをユーザーに通知してください。"
fi

allow
