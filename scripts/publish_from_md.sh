#!/bin/bash
# output/posts_*.md から指定番号の投稿を抽出してThreadsに投稿
# 使い方: ./scripts/publish_from_md.sh output/posts_2026-05.md 1
#         （ファイル内の「投稿 01」を投稿）

set -euo pipefail

if [ $# -lt 2 ]; then
  echo "使い方: ./scripts/publish_from_md.sh <mdファイル> <投稿番号>"
  echo "例:    ./scripts/publish_from_md.sh output/posts_2026-05.md 1"
  exit 1
fi

MD_FILE="$1"
POST_NUM="$2"

if [ ! -f "$MD_FILE" ]; then
  echo "❌ ファイルが見つかりません: $MD_FILE"
  exit 1
fi

# 「## 投稿 NN」から次の「---」までを抽出
PADDED=$(printf "%02d" "$POST_NUM")
TEXT=$(awk -v num="$PADDED" '
  /^## 投稿 / {
    if ($3 == num) { capture=1; next }
    if (capture) { capture=0 }
  }
  capture && !/^\*\*/ && !/^---$/ { print }
' "$MD_FILE" | sed '/./,$!d' | sed -e :a -e '/^\s*$/{$d;N;ba' -e '}')

if [ -z "$TEXT" ]; then
  echo "❌ 投稿 $PADDED が見つからないか、本文が空です"
  exit 1
fi

echo "--- 投稿予定 ---"
echo "$TEXT"
echo "----------------"
read -p "この内容で投稿しますか？ [y/N] " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
  echo "キャンセル"
  exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$SCRIPT_DIR/publish.sh" "$TEXT"
