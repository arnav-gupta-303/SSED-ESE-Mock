# Lab 6 — Prometheus and Grafana

Start with the Lab 1 application and run `bash scripts/monitoring-lab.sh`. The Compose override keeps the monitoring containers on the same private network as the backend. Prometheus scrapes the app, node exporter, cAdvisor and itself. Grafana provisions a Prometheus datasource and six real PromQL panels. All host UI/metrics ports bind to loopback. Grafana's default admin/admin is for this isolated lab only; change for any shared deployment and update verify.env accordingly. Run monitoring on a trusted Linux machine: cAdvisor requires privileged access to collect container metrics, and Docker Desktop will report its Linux VM's metrics rather than native Windows host metrics.

Endpoints: http://localhost:9090/targets, http://localhost:9090/alerts, http://localhost:3000/d/ssed-taskflow (admin/admin).

The script generates actual requests, verifies health/rules/data, deliberately stops the lab backend, waits for TaskFlowBackendDown to fire, and restores the backend. Capture the targets, the Grafana dashboard before/during the outage and the firing alert. The verifier normally checks rule presence; the script additionally demands a real firing alert.

## Written answers
1. Prometheus collects and stores timestamped metrics, provides PromQL, and evaluates alerting rules. Grafana queries that source and displays dashboards for operators.
2. Metrics measure latency, requests, failures, and resource use. Alerts evaluate conditions over time so sustained breaches can be identified; dashboards let operators correlate signals to diagnose the affected service and recover it. A production deployment would connect Alertmanager to notification channels; this lab demonstrates the Prometheus alert state itself.
