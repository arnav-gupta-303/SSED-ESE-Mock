#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/setup-env.sh
set -a
source .env
set +a
export TF_VAR_db_password="$POSTGRES_PASSWORD" TF_VAR_jwt_secret="$JWT_SECRET"
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init -input=false
terraform -chdir=terraform plan -input=false
terraform -chdir=terraform apply -input=false -auto-approve
terraform -chdir=terraform output
terraform -chdir=terraform state list
curl -fsS --retry 20 --retry-connrefused --retry-delay 1 http://127.0.0.1:8082/health
terraform -chdir=terraform plan -input=false -detailed-exitcode
# Deliberate label change followed by another zero-drift check.
export TF_VAR_release_label=v2
terraform -chdir=terraform plan -input=false
terraform -chdir=terraform apply -input=false -auto-approve
terraform -chdir=terraform plan -input=false -detailed-exitcode
bash verify.sh -c verify.env --suite lab3 --strict -v --json report.json
terraform -chdir=terraform destroy -input=false -auto-approve 2>&1 | tee terraform/destroy.log
