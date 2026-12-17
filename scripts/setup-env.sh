#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -f .env ]]; then
  echo '.env already exists; leaving it unchanged.'
  exit 0
fi
umask 077
db_password=$(openssl rand -hex 24)
jwt_secret=$(openssl rand -hex 32)
cat > .env <<EOF
POSTGRES_DB=taskflow
POSTGRES_USER=taskflow_user
POSTGRES_PASSWORD=$db_password
DATABASE_URL=postgresql://taskflow_user:$db_password@postgres:5432/taskflow
REDIS_URL=redis://redis:6379
JWT_SECRET=$jwt_secret
PORT=3000
EOF
echo 'Created local .env with generated secrets.'
