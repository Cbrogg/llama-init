# llama-init

Pre-start инициализатор моделей llama.cpp для RAG (Embedding + Reranking).
Контейнер-`pre_start` перед `ghcr.io/ggml-org/llama.cpp:server`: скачивает
недостающие GGUF в общий volume и завершается (exit 0), после чего Compose
запускает сам llama-server.

Модели **константные**, управление через переменные среды не нужно.

## Модели

| Модель | GGUF | Pooling | Endpoint |
|--------|------|---------|----------|
| `bge-m3` (embedding) | `bge-m3-q8_0.gguf` | `cls` | `/v1/embeddings` |
| `bge-reranker-v2-m3` (reranking) | `bge-reranker-v2-m3-Q8_0.gguf` | `rank` | `/v1/rerank` |

Скачиваются из HF в `/models` (общий volume).

## Сборка / публикация

```bash
docker build -t ghcr.io/cbrogg/llama-init:latest .
docker push ghcr.io/cbrogg/llama-init:latest
```

Публикация на master также выполняется автоматически через
`.github/workflows/ci.yml` (multiarch `linux/amd64,linux/arm64`).

## Использование в compose

```yaml
services:
  llama:
    image: ghcr.io/ggml-org/llama.cpp:server
    pre_start:
      - image: ghcr.io/cbrogg/llama-init:latest
    volumes:
      - llama-models:/models
    # ... args llama-server (--models-dir /models и т.д.)

volumes:
  llama-models:
```

## Проверка

```bash
# Модели докачиваются, повторный запуск ничего не качает
docker run --rm -v myllama-models:/models ghcr.io/cbrogg/llama-init:latest
# -> llama-init: exists, skip: ...
# -> llama-init: done
```