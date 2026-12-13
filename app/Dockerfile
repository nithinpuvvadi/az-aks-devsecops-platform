# Stage 1: Build virtual environment and app deps
FROM python:3.13-slim AS builder

WORKDIR /build
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

COPY app/requirements.txt /tmp/app-requirements.txt
RUN pip install --no-cache-dir --upgrade pip "setuptools>=78.1.1" \
    && pip install --no-cache-dir -r /tmp/app-requirements.txt \
    && pip install --no-cache-dir --upgrade "msgpack>=1.2.3" "urllib3>=2.8.0"

# Stage 2: Minimal non-root runtime image with patched OS & Python packages
FROM python:3.13-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH" \
    PORT=8080

WORKDIR /app

RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && find / \( -path /proc -o -path /sys -o -path /dev -o -path /opt/venv \) -prune -o -iname "*setuptools*" -exec rm -rf {} + 2>/dev/null || true \
    && groupadd --system --gid 10001 appgroup \
    && useradd --system --uid 10001 --gid appgroup --home-dir /app --shell /sbin/nologin appuser \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/venv /opt/venv
COPY --chown=appuser:appgroup app/src/ ./src/

USER 10001:10001
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/healthz', timeout=2).read()" || exit 1

CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "2", "--threads", "4", "src.app:app"]
