# Production image: one process, gunicorn (see deploy/compose.yml).
#
# Static files are collected at build time so a container starts serving without
# touching the database. The settings passed to collectstatic are build-only
# placeholders.
FROM python:3.14-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

RUN groupadd --system app \
    && useradd --system --gid app --home-dir /app --shell /usr/sbin/nologin app

WORKDIR /app

# Requirements first so a source change does not reinstall every wheel.
COPY requirements.txt .
RUN pip install -r requirements.txt

COPY --chown=app:app . .

RUN mkdir -p /app/staticfiles && chown app:app /app/staticfiles

USER app

RUN DEBUG=False SECRET_KEY=collectstatic-build-only \
    python manage.py collectstatic --noinput

EXPOSE 8000

# Only Caddy can reach this port, over the Docker network, so its forwarded headers are
# trusted. That is how Django knows a request arrived over https, which the admin
# sign-in's CSRF check depends on.
CMD ["gunicorn", "config.wsgi", \
     "--bind", "0.0.0.0:8000", "--workers", "2", \
     "--forwarded-allow-ips", "*", "--access-logfile", "-", \
     "--no-control-socket"]
