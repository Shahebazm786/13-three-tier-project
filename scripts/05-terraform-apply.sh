#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../terraform"
: "${TF_VAR_db_password:?Set TF_VAR_db_password first}"
[[ -s backend.hcl ]] || { echo "Run ../scripts/02-create-tfstate-bucket.sh first to create backend.hcl." >&2; exit 1; }
terraform fmt -recursive
terraform init -backend-config=backend.hcl
terraform validate
terraform plan -out=tfplan
read -r -p "Apply the full AWS infrastructure? Type yes: " ANSWER
[[ "$ANSWER" == "yes" ]] || { echo "Stopped."; exit 0; }
terraform apply tfplan
terraform output
