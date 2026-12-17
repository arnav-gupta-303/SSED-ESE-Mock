#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
compose() { docker compose -f docker-compose.yml -f monitoring/compose.yml "$@"; }
compose up -d --wait
compose exec -T prometheus promtool check rules /etc/prometheus/alerts.yml
for i in {1..45}; do
  targets=$(curl -fsS http://127.0.0.1:9090/api/v1/targets 2>/dev/null || echo '{}')
  if jq -e '([.data.activeTargets[]? | select(.health=="up")] | length) >= 4' <<<"$targets" >/dev/null && curl -fsS http://127.0.0.1:3000/api/health >/dev/null; then break; fi
  sleep 2
done
curl -fsS http://127.0.0.1:9090/api/v1/targets | jq '.data.activeTargets | map({job:.labels.job,health,lastError})'
# Generate real API telemetry (unauthenticated tasks requests return 401).
for i in {1..25}; do
  curl -sS -o /dev/null http://127.0.0.1/api/tasks
  curl -fsS -o /dev/null http://127.0.0.1/health
  sleep 0.3
done
sleep 10
bash verify.sh -c verify.env --suite lab6 --strict -v --json report.json
# Intentionally stop only the local lab backend and restore it even on error.
trap 'compose start backend >/dev/null' EXIT
compose stop backend
fired=false
for i in {1..30}; do
  if curl -fsS http://127.0.0.1:9090/api/v1/alerts | jq -e '.data.alerts[] | select(.labels.alertname=="TaskFlowBackendDown" and .state=="firing")' ; then
    fired=true
    break
  fi
  sleep 2
done
[[ "$fired" == true ]]
compose start backend
trap - EXIT
curl -fsS --retry 30 --retry-all-errors --retry-delay 1 http://127.0.0.1/health
