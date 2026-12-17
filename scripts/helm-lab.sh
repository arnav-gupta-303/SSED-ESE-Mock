#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Lab 4 cluster is required; the registry should still be running.
helm lint --strict ./helm/ssed-makeup
docker build --build-arg APP_VERSION=2.0.0 -t localhost:5000/ssed-frontend:2.0.0 frontend
docker push localhost:5000/ssed-frontend:2.0.0
case "${CLUSTER_DRIVER:-kind}" in
  kind) kind load docker-image --name ssed localhost:5000/ssed-frontend:2.0.0 ;;
  minikube) minikube image load localhost:5000/ssed-frontend:2.0.0 ;;
  *) exit 1 ;;
esac
# The original verifier installs the chart in a separate temporary namespace,
# upgrades to v2, rolls back to v1 and uninstalls it, checking each revision.
bash verify.sh -c verify.env --suite lab5 --allow-destructive --strict -v --json report.json
