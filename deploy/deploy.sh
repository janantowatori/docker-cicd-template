#!/usr/bin/env bash
# Runs on the server: pulls the new image, restarts, health-checks, rolls back on failure.
set -euo pipefail

: "${IMAGE:?IMAGE is required}"
APP_DIR="${APP_DIR:-/opt/app}"
HEALTH_URL="${HEALTH_URL:-http://127.0.0.1:8000/health}"

cd "$APP_DIR"
[ -f .current_image ] && cp .current_image .previous_image || true

export IMAGE
docker compose pull
docker compose up -d --remove-orphans

for _ in $(seq 1 15); do
  if curl -fsS "$HEALTH_URL" >/dev/null; then
    echo "$IMAGE" > .current_image
    echo "Deployed $IMAGE"
    exit 0
  fi
  sleep 2
done

echo "Health check failed for $IMAGE" >&2
if [ -f .previous_image ]; then
  export IMAGE="$(cat .previous_image)"
  echo "Rolling back to $IMAGE" >&2
  docker compose up -d --remove-orphans
fi
exit 1
