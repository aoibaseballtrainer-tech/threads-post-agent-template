#!/bin/bash
# Threads に1本投稿する
# 使い方: ./scripts/publish.sh "投稿本文"
#
# 前提:
#   - プロジェクトルートに .env がある
#   - .env に THREADS_ACCESS_TOKEN と THREADS_USER_ID が入っている

set -euo pipefail

# --- 引数チェック ---
if [ $# -lt 1 ]; then
  echo "❌ 投稿本文を引数で渡してください"
  echo "例: ./scripts/publish.sh \"今日もお疲れさまでした\""
  exit 1
fi

TEXT="$1"

# --- .env 読み込み ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

if [ ! -f "$PROJECT_ROOT/.env" ]; then
  echo "❌ .env ファイルが見つかりません: $PROJECT_ROOT/.env"
  echo "   .env.example をコピーして値を入れてください"
  exit 1
fi

set -a
source "$PROJECT_ROOT/.env"
set +a

if [ -z "${THREADS_ACCESS_TOKEN:-}" ] || [ -z "${THREADS_USER_ID:-}" ]; then
  echo "❌ THREADS_ACCESS_TOKEN または THREADS_USER_ID が .env に設定されていません"
  exit 1
fi

# --- ステップ1: 投稿コンテナを作成 ---
echo "📝 投稿コンテナを作成中..."
CREATE_RESPONSE=$(curl -s -X POST "https://graph.threads.net/v1.0/${THREADS_USER_ID}/threads" \
  -F "media_type=TEXT" \
  -F "text=${TEXT}" \
  -F "access_token=${THREADS_ACCESS_TOKEN}")

CONTAINER_ID=$(echo "$CREATE_RESPONSE" | sed -n 's/.*"id":"\([^"]*\)".*/\1/p')

if [ -z "$CONTAINER_ID" ]; then
  echo "❌ コンテナ作成失敗:"
  echo "$CREATE_RESPONSE"
  exit 1
fi
echo "✅ コンテナID: $CONTAINER_ID"

# --- ステップ2: 公開 ---
# Meta推奨: 30秒待ってから公開
sleep 5

echo "📤 公開中..."
PUBLISH_RESPONSE=$(curl -s -X POST "https://graph.threads.net/v1.0/${THREADS_USER_ID}/threads_publish" \
  -F "creation_id=${CONTAINER_ID}" \
  -F "access_token=${THREADS_ACCESS_TOKEN}")

POST_ID=$(echo "$PUBLISH_RESPONSE" | sed -n 's/.*"id":"\([^"]*\)".*/\1/p')

if [ -z "$POST_ID" ]; then
  echo "❌ 公開失敗:"
  echo "$PUBLISH_RESPONSE"
  exit 1
fi

echo "✅ 投稿完了！ Post ID: $POST_ID"
echo "🔗 https://www.threads.net/@_/post/${POST_ID}"
