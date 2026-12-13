#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../terraform"
: "${TF_VAR_db_password:?Set TF_VAR_db_password first}"
echo "⚠️ This destroys Terraform-managed VPC, NAT, ALB, ECS, RDS, ECR and related resources."
read -r -p "Type DESTROY to continue: " ANSWER
[[ "$ANSWER" == "DESTROY" ]] || { echo "Stopped."; exit 0; }
terraform destroy
echo "🧹 Now manually terminate dev/Jenkins EC2, empty/delete S3 state bucket, delete lab keys and check Billing."
