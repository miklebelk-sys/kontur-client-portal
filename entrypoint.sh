#!/bin/sh
# Точка входа контейнера. Файлы server.py, check_access.py и web не изменяются.
#
# server.py жёстко привязан к 127.0.0.1:PORTAL_PORT и сверяет Host/Origin с ним,
# поэтому он остаётся на внутреннем порту, а наружу смотрит socat на другом.
# Снаружи хост публикует тот же 8775, так что браузер шлёт именно те Host и Origin,
# которые ожидает сервер.
set -e

PORT="${PORTAL_PORT:-8775}"
PUBLIC_PORT="${PORTAL_PUBLIC_PORT:-8776}"
DATA_DIR="${PORTAL_DATA_DIR:-/app/runtime}"

mkdir -p "$DATA_DIR"

# Первый запуск: учебная база создаётся один раз, пароль нигде не печатается.
if [ ! -f "$DATA_DIR/portal.sqlite3" ]; then
    if [ -n "$PORTAL_TRAINING_PASSWORD" ] || [ -t 0 ]; then
        echo "Первый запуск контейнера. Готовим три учебных входа: client-a, client-b, operator."
        python bootstrap.py --port "$PORT" --data-dir "$DATA_DIR"
    else
        echo "Учебная база ещё не создана. Задайте учебный пароль в терминале:"
        echo "  docker compose run --rm --entrypoint python portal bootstrap.py"
        echo "Затем снова выполните: docker compose up -d"
        exit 0
    fi
fi

# socat проксирует 0.0.0.0:PUBLIC_PORT на 127.0.0.1:PORT.
socat TCP-LISTEN:"$PUBLIC_PORT",fork,reuseaddr TCP:127.0.0.1:"$PORT" &

exec python server.py --port "$PORT" --data-dir "$DATA_DIR"