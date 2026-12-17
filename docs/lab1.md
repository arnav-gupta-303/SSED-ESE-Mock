# Lab 1 — Compose and Nginx

Run from the repository root:

```bash
bash scripts/setup-env.sh
docker compose up -d --build --wait
docker compose ps
docker compose exec frontend nginx -t
docker compose exec frontend nginx -s reload
curl -fsS http://127.0.0.1/health
bash verify.sh -c verify.env --suite lab1 --strict -v
```

The browser connects to Nginx on localhost:80. React uses same-origin /api/* calls. Nginx forwards them to backend:3000 via Compose DNS. PostgreSQL and Redis are never published to the host. The named volume persists PostgreSQL data; the init SQL runs when the volume is first initialized. Do not remove the volume if you want to preserve its data.

## Written answers

1. A user-defined bridge provides automatic DNS lookup by service name and isolates the project from unrelated containers. Default bridge containers typically require explicit linking or IPs; IPs can change.
2. A reverse proxy receives client requests and forwards API requests to the internal backend while serving built frontend assets. Host preserves the requested host; X-Real-IP identifies the direct client; X-Forwarded-For records the proxy chain; X-Forwarded-Proto records the original protocol. The backend must only trust these headers from known proxies.

## Evidence
Capture compose ps, nginx -t/reload, frontend UI, proxied /health, and the verifier output after actual execution.
