#!/usr/bin/env bash
set -euo pipefail

# === 安全チェック: sudo / root での実行を防止 ===
if [ "${EUID:-$(id -u)}" -eq 0 ]; then
  echo "エラー: sudo（root権限）で実行されました。処理を停止します。" >&2
  echo "一般ユーザーのまま実行してください（必要な箇所のみ内部でsudoを使います）。" >&2
  exit 1
fi

# === 設定項目 ===
CONTAINER_NAME="searxng"
PORT="8888"
SEARXNG_DIR="$HOME/searxng"

# 二重チェック: 万が一保存先が /root 配下なら停止
if [[ "$SEARXNG_DIR" == /root* ]]; then
  echo "エラー: 保存先が /root 配下（${SEARXNG_DIR}）になっているため停止します。" >&2
  exit 1
fi

# Dockerコマンドのsudo要否を自動判定
if docker info >/dev/null 2>&1; then
  DOCKER="docker"
else
  DOCKER="sudo docker"
fi

echo "=== 1. 作業ディレクトリの準備と既存コンテナの確認 ==="
mkdir -p "$SEARXNG_DIR"
if $DOCKER ps -a --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"; then
  echo "既存の ${CONTAINER_NAME} コンテナを停止・削除します..."
  $DOCKER stop "$CONTAINER_NAME" >/dev/null
  $DOCKER rm "$CONTAINER_NAME" >/dev/null
fi

echo "=== 2. SearXNGを初回起動して設定ファイルを生成します (ポート: ${PORT}) ==="
$DOCKER run -d \
  --name "$CONTAINER_NAME" \
  -p "${PORT}:8080" \
  -v "${SEARXNG_DIR}:/etc/searxng:rw" \
  --restart always \
  searxng/searxng:latest

echo "設定ファイルが生成されるまで30秒待機します..."
sleep 30

echo "=== 3. コンテナを停止し、settings.yml を更新します ==="
$DOCKER stop "$CONTAINER_NAME" >/dev/null

# 自動生成された設定から secret_key を取得（取得できない場合はランダム生成）
SECRET_KEY=$(grep -E '^\s*secret_key:' "$SEARXNG_DIR/settings.yml" 2>/dev/null | head -n 1 | sed -E 's/.*secret_key:\s*"?([^"]+)"?/\1/' || true)
if [ -z "$SECRET_KEY" ] || [ "$SECRET_KEY" = "ultrasecretkey" ]; then
  SECRET_KEY=$(openssl rand -hex 32)
fi

# 元の設定をバックアップしてから書き出し
sudo cp "$SEARXNG_DIR/settings.yml" "$SEARXNG_DIR/settings.yml.bak" 2>/dev/null || true

sudo tee "$SEARXNG_DIR/settings.yml" > /dev/null << YAML
use_default_settings: true

search:
  default_lang: "ja-JP"
  formats:
    - html
    - json

server:
  secret_key: "${SECRET_KEY}"
  limiter: false
YAML

# コンテナ内ユーザーからの読み書き権限を確保
sudo chmod -R 777 "$SEARXNG_DIR"

echo "=== 4. SearXNGを再起動して疎通テストを行います ==="
$DOCKER start "$CONTAINER_NAME" >/dev/null
sleep 5

RESULT=$(curl -fsS --get "http://localhost:${PORT}/search" \
  --data-urlencode "q=test" \
  --data "format=json" | head -c 200 || true)

if [ -n "$RESULT" ]; then
  echo "インストールおよび起動に成功しました！"
  echo "保存先: ${SEARXNG_DIR}"
  echo "JSONレスポンス（先頭200文字）:"
  echo "$RESULT"
  echo ""
  echo "=== Open WebUI 側の設定値 ==="
  echo "・Web検索エンジン  : searxng"
  echo "・SearXNG クエリURL: http://host.docker.internal:${PORT}/search?q=<query>"
else
  echo "エラー: JSONレスポンスを取得できませんでした。"
  echo "ログ確認コマンド: $DOCKER logs --tail 20 $CONTAINER_NAME"
  exit 1
fi
