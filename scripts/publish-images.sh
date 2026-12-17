#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# REGISTRY_BIND=0.0.0.0 only when the separate local VM must reach the port.
if ! docker inspect local-registry >/dev/null 2>&1; then
  docker run -d --name local-registry -p "${REGISTRY_BIND:-127.0.0.1}:5000:5000" -v ssed-registry-data:/var/lib/registry registry:2
else
  docker start local-registry >/dev/null
fi
for i in {1..30}; do
  if curl -fsS http://127.0.0.1:5000/v2/ >/dev/null; then break; fi
  sleep 1
done
curl -fsS http://127.0.0.1:5000/v2/ >/dev/null
docker build -t localhost:5000/ssed-backend:1.0.0 backend
docker build --build-arg APP_VERSION=1.0.0 -t localhost:5000/ssed-frontend:1.0.0 frontend
docker push localhost:5000/ssed-backend:1.0.0
docker push localhost:5000/ssed-frontend:1.0.0
curl -fsS http://127.0.0.1:5000/v2/_catalog
