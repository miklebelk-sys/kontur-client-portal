# Учебный клиентский портал «Контур»: серверная часть и статика.
# Зависимостей у server.py нет — используется только стандартная библиотека Python.
FROM python:3.12-slim

# socat нужен, потому что server.py слушает только 127.0.0.1 и это нельзя менять:
# внутри контейнера он проксирует 0.0.0.0:8775 на 127.0.0.1:8775.
RUN apt-get update \
    && apt-get install -y --no-install-recommends socat \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY server.py check_access.py bootstrap.py entrypoint.sh ./
COPY web ./web

# sed снимает CRLF: файлы могут приехать с Windows, а /bin/sh их не понимает.
RUN sed -i 's/\r$//' entrypoint.sh \
    && chmod +x entrypoint.sh \
    && adduser --disabled-password --gecos "" portal \
    && chown -R portal:portal /app

USER portal

# PORTAL_PORT — порт server.py внутри контейнера (он же в Host и Origin).
# PORTAL_PUBLIC_PORT — порт, на который снаружи смотрит socat.
ENV PORTAL_PORT=8775 \
    PORTAL_PUBLIC_PORT=8776 \
    PYTHONUNBUFFERED=1

EXPOSE 8776

HEALTHCHECK --interval=10s --timeout=5s --start-period=20s --retries=6 \
    CMD python -c "import os,urllib.request;urllib.request.urlopen('http://127.0.0.1:%s/api/health'%os.environ['PORTAL_PORT'],timeout=4)" || exit 1

ENTRYPOINT ["./entrypoint.sh"]