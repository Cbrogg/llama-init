#!/bin/sh
set -eu

# Инициализатор моделей llama.cpp для RAG (Embedding + Reranking).
# Образ вшивает init.sh, а сами GGUF — константные и намертво прописаны
# в скрипте: управление через переменные среды не нужно. Контейнер
# отрабатывает как pre_start (одноразовый перед llama-server):
# скачивает недостающие модели в общий volume и завершается (exit 0).

BASE=/models
mkdir -p "$BASE"

# bge-m3 (Embedding, pooling=cls) — http://localhost:8080/v1/embeddings
EMBED_URL=https://huggingface.co/KimChen/bge-m3-GGUF/resolve/main/bge-m3-q8_0.gguf
EMBED_FILE="$BASE/bge-m3-q8_0.gguf"

# bge-reranker-v2-m3 (Reranking, pooling=rank) — /v1/rerank
RERANK_URL=https://huggingface.co/gpustack/bge-reranker-v2-m3-GGUF/resolve/main/bge-reranker-v2-m3-Q8_0.gguf
RERANK_FILE="$BASE/bge-reranker-v2-m3-Q8_0.gguf"

fetch_model() {
  url="$1"; file="$2"
  if [ -s "$file" ]; then
    echo "llama-init: exists, skip: $file"
    return
  fi
  echo "llama-init: downloading $url"
  # -C - докачка прерванного файла; --retry все классы ошибок, 5 попыток
  curl -fL --retry 5 --retry-all-errors -C - -o "$file" "$url"
  # Проверка целостности: непустой файл (curl с -f завершится с ошибкой при HTTP >= 400)
  [ -s "$file" ] || { echo "llama-init: ERROR empty file: $file" >&2; exit 1; }
}

fetch_model "$EMBED_URL" "$EMBED_FILE"
fetch_model "$RERANK_URL" "$RERANK_FILE"

echo "llama-init: done"