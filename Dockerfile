# Универсальный образ pre-start инициализатора моделей llama.cpp для RAG.
# init.sh вшит в образ; модели константные (bge-m3 + bge-reranker-v2-m3),
# управление через переменные среды не нужно. Контейнер отрабатывает
# скачивание моделей в общий volume и завершается (exit 0).
#
# Сборка:
#   docker build -t ghcr.io/cbrogg/llama-init:latest .
#
# База — alpine + curl (не curlimages/curl: тот read-only и non-root и не
# может писать в volume). Здесь процесс идёт root, поэтому каталог /models
# (named volume) доступен на запись.
#
# Локальный запуск / использование в compose pre_start:
#   services:
#     llama:
#       image: ghcr.io/ggml-org/llama.cpp:server
#       pre_start:
#         - image: ghcr.io/cbrogg/llama-init:latest
#       volumes:
#         - llama-models:/models
FROM alpine:3.21

RUN apk add --no-cache curl

COPY init.sh /init.sh

ENTRYPOINT ["/bin/sh", "/init.sh"]