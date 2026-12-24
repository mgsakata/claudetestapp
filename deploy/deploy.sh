#!/usr/bin/env bash
# Deploy on the server: pull, build, migrate, restart, confirm.
#
# Migrations run in a one-off container before the restart, so the site is never up with
# code expecting a table that is missing.
set -euo pipefail

cd "$(dirname "$0")/.."
compose=(docker compose -f deploy/compose.yml)

if [[ ! -f .env ]]; then
    echo "no .env in $(pwd); see docs/DEPLOY.md" >&2
    exit 1
fi

git pull --ff-only
"${compose[@]}" build --pull web
"${compose[@]}" run --rm --no-deps web python manage.py migrate --noinput
"${compose[@]}" up -d --remove-orphans

# Wait for the container's own health probe rather than trusting `up` returning.
for _ in $(seq 1 30); do
    status=$(docker inspect --format '{{.State.Health.Status}}' claudetestapp-web 2>/dev/null || echo starting)
    if [[ "$status" == "healthy" ]]; then
        break
    fi
    sleep 2
done
"${compose[@]}" ps
if [[ "${status:-}" != "healthy" ]]; then
    echo "claudetestapp-web is '${status:-unknown}', not healthy; check: ${compose[*]} logs web" >&2
    exit 1
fi
