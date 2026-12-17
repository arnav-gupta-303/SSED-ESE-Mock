# Lab 5 — Helm

After Lab 4, run `bash scripts/helm-lab.sh`. It lints the chart, builds and pushes v2 (visible release version is compiled via the Docker build argument), loads v2 into the cluster, then triggers all four lifecycle stages in the provided verifier. The generated chart Secret reuses existing keys on upgrade; each fresh namespace receives independent random credentials. Use a namespace separate from the Lab 4 namespace; the chart's stable service names are designed for one release per namespace.

To observe the lifecycle manually and capture UI screenshots (separate practice namespace):

```bash
helm install ssed-release ./helm/ssed-makeup -n ssed-demo --create-namespace --set image.tag=1.0.0 --wait --timeout 180s
helm history ssed-release -n ssed-demo
kubectl port-forward -n ssed-demo svc/ssed-frontend-svc 8083:80
# In another terminal:
helm upgrade ssed-release ./helm/ssed-makeup -n ssed-demo --set image.tag=2.0.0 --atomic --wait --timeout 180s
helm history ssed-release -n ssed-demo
# Simulate a reported defect in the new release, then restore the prior version:
helm rollback ssed-release 1 -n ssed-demo --wait --timeout 180s
helm history ssed-release -n ssed-demo
helm uninstall ssed-release -n ssed-demo --wait
kubectl get deployments,services -n ssed-demo
```

Restart port-forward after a rollout if necessary. Compare the release text on the login screen for v1 and v2.

## Written answer
Helm renders YAML from a chart and values, installs a named release and records its configuration and manifests. Upgrade renders updated values and creates another revision. Rollback reapplies a previous revision but creates a new monotonic revision (1 -> 2 -> 3). Uninstall removes the release's managed resources. A separate namespace isolates the test from the statically deployed application.
