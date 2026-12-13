#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../terraform"
: "${TF_VAR_db_password:?Set TF_VAR_db_password first}"
[[ -s backend.hcl ]] || { echo "Run ../scripts/02-create-tfstate-bucket.sh first to create backend.hcl." >&2; exit 1; }
terraform fmt -recursive
terraform init -backend-config=backend.hcl
terraform validate
terraform plan -target=aws_ecr_repository.app -target=aws_ecr_lifecycle_policy.app
read -r -p "Create only the ECR repository now? Type yes: " ANSWER
[[ "$ANSWER" == "yes" ]] || { echo "Stopped."; exit 0; }
terraform apply -target=aws_ecr_repository.app -target=aws_ecr_lifecycle_policy.app
terraform output ecr_repository_url
