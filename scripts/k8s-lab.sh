#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
CLUSTER_DRIVER=${CLUSTER_DRIVER:-kind}
case "$CLUSTER_DRIVER" in
  kind)
    kind get clusters | grep -qx ssed || kind create cluster --name ssed --wait 120s
    kubectl config use-context kind-ssed
    load() { kind load docker-image --name ssed "$@"; }
    ;;
  minikube)
    minikube start --driver=docker --cpus=2 --memory=4096
    kubectl config use-context minikube
    load() { for image in "$@"; do minikube image load "$image"; done; }
    ;;
  *) echo 'Use CLUSTER_DRIVER=kind or minikube' >&2; exit 1 ;;
esac
docker pull postgres:16-alpine
docker pull redis:7-alpine
load localhost:5000/ssed-frontend:1.0.0 localhost:5000/ssed-backend:1.0.0 postgres:16-alpine redis:7-alpine
if ! kubectl get secret ssed-secrets -n default >/dev/null 2>&1; then
  kubectl create secret generic ssed-secrets -n default --from-literal=password="$(openssl rand -hex 24)" --from-literal=jwt="$(openssl rand -hex 32)"
fi
kubectl apply -n default -f k8s
for deployment in ssed-postgres ssed-redis ssed-backend ssed-frontend; do
  kubectl rollout status -n default "deployment/$deployment" --timeout=180s
done
kubectl get deployment,pods,svc -n default
bash verify.sh -c verify.env --suite lab4 --allow-destructive --strict -v --json report.json
