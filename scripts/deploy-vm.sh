#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Run on a local host with Multipass, with the registry reachable on HOST_IP.
: "${HOST_IP:?Set HOST_IP to the host address reachable from the Ubuntu VM}"
[[ "$HOST_IP" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo 'HOST_IP must be an IPv4 address' >&2; exit 1; }
VM_NAME=${VM_NAME:-ssed-vm}
SSH_KEY=${SSH_KEY:-"$HOME/.ssh/ssed_lab_ed25519"}
mkdir -p "$(dirname "$SSH_KEY")"
[[ -f "$SSH_KEY" ]] || ssh-keygen -q -t ed25519 -N '' -f "$SSH_KEY"
if ! multipass info "$VM_NAME" >/dev/null 2>&1; then
  multipass launch 24.04 --name "$VM_NAME" --cpus 2 --memory 3G --disk 12G
fi
if [[ "$(multipass info "$VM_NAME" --format json | jq -r --arg n "$VM_NAME" '.info[$n].state')" != Running ]]; then
  multipass start "$VM_NAME"
fi
multipass exec "$VM_NAME" -- sudo apt-get update
multipass exec "$VM_NAME" -- sudo apt-get install -y docker.io docker-compose-v2 ufw openssl
multipass exec "$VM_NAME" -- sudo install -d -m 700 -o ubuntu -g ubuntu /home/ubuntu/.ssh
multipass transfer "$SSH_KEY.pub" "$VM_NAME":/tmp/ssed-lab.pub
multipass exec "$VM_NAME" -- bash -c 'touch ~/.ssh/authorized_keys; chmod 600 ~/.ssh/authorized_keys; grep -qxF "$(cat /tmp/ssed-lab.pub)" ~/.ssh/authorized_keys || cat /tmp/ssed-lab.pub >> ~/.ssh/authorized_keys'
multipass exec "$VM_NAME" -- sudo usermod -aG docker ubuntu
multipass exec "$VM_NAME" -- sudo python3 -c 'import json, pathlib, sys; p=pathlib.Path("/etc/docker/daemon.json"); d=json.loads(p.read_text()) if p.exists() else {}; d["insecure-registries"]=sorted(set(d.get("insecure-registries",[])+[sys.argv[1]+":5000"])); p.write_text(json.dumps(d))' "$HOST_IP"
multipass exec "$VM_NAME" -- sudo systemctl restart docker
multipass exec "$VM_NAME" -- sudo ufw default deny incoming
multipass exec "$VM_NAME" -- sudo ufw allow OpenSSH
multipass exec "$VM_NAME" -- sudo ufw allow 80/tcp
multipass exec "$VM_NAME" -- sudo ufw --force enable
multipass exec "$VM_NAME" -- mkdir -p taskflow/backend/db taskflow/scripts
multipass transfer docker-compose.deploy.yml "$VM_NAME":/home/ubuntu/taskflow/docker-compose.deploy.yml
multipass transfer backend/db/init.sql "$VM_NAME":/home/ubuntu/taskflow/backend/db/init.sql
multipass transfer scripts/setup-env.sh "$VM_NAME":/home/ubuntu/taskflow/scripts/setup-env.sh
multipass exec "$VM_NAME" -- bash -c 'cd taskflow; bash scripts/setup-env.sh; sudo env REGISTRY_HOST="$1:5000" WEB_BIND=0.0.0.0 docker compose -f docker-compose.deploy.yml pull; sudo env REGISTRY_HOST="$1:5000" WEB_BIND=0.0.0.0 docker compose -f docker-compose.deploy.yml up -d --wait' _ "$HOST_IP"
VM_IP=$(multipass info "$VM_NAME" --format json | jq -r --arg n "$VM_NAME" '.info[$n].ipv4[0]')
curl -fsS --retry 20 --retry-all-errors --retry-delay 1 "http://$VM_IP/health"
printf '\nSet VM_PUBLIC_IP=%s, VM_SSH_USER=ubuntu, VM_SSH_KEY=%s in a local copy of verify.env.\n' "$VM_IP" "$SSH_KEY"
