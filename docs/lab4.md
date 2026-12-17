# Lab 4 — Kubernetes

Run `bash scripts/k8s-lab.sh` after publishing images; it uses Kind by default (`CLUSTER_DRIVER=minikube` for Minikube). It creates a dedicated local cluster, loads all four images, creates a fresh Secret if needed, deploys the stack, waits for readiness and runs the official pod-delete self-healing test. PostgreSQL uses a PVC and its SQL ConfigMap. Redis and backend remain ClusterIP services; the frontend has three replicas and NodePort 30080. For either driver, access reliably with `kubectl port-forward svc/ssed-frontend-svc 8081:80` then visit http://localhost:8081.

## Written answer
- apiVersion: API group/version that accepts the resource.
- kind: resource type. metadata: name, labels, etc.
- spec: desired configuration. replicas: desired pod count.
- selector: labels that match managed pods. template: blueprint for creating pods.
- Service type: exposure scope (ClusterIP internal, NodePort exposes a node port).
- port: service's virtual port. targetPort: pod's listening port.

Capture the three ready frontend Pods, endpoints, before/after Pod identity and HTTP access. The verifier performs deletion only when enabled with --allow-destructive. Use a dedicated lab cluster; do not run destructive verification on a real production cluster.
