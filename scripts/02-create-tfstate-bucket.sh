#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TF_DIR="$PROJECT_DIR/terraform"
REGION="${AWS_REGION:-ap-south-1}"
export AWS_REGION="$REGION"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
BUCKET="${TFSTATE_BUCKET:-cm-tfstate-${ACCOUNT_ID}-${REGION}}"

if [[ ! "$ACCOUNT_ID" =~ ^[0-9]{12}$ ]]; then
  echo "ERROR: Could not determine a 12-digit AWS account ID. Check your AWS credentials." >&2
  exit 1
fi

if aws s3api head-bucket --bucket "$BUCKET" >/dev/null 2>&1; then
  echo "S3 state bucket already exists and is accessible: $BUCKET"
else
  echo "Creating S3 state bucket: $BUCKET in $REGION"
  if [[ "$REGION" == "us-east-1" ]]; then
    aws s3api create-bucket --bucket "$BUCKET" --region "$REGION"
  else
    aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" \
      --create-bucket-configuration "LocationConstraint=$REGION"
  fi
fi

aws s3api put-bucket-versioning --bucket "$BUCKET" \
  --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket "$BUCKET" \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
aws s3api put-public-access-block --bucket "$BUCKET" \
  --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

cat > "$TF_DIR/backend.hcl" <<EOF
bucket       = "$BUCKET"
key          = "cloud-messenger/terraform.tfstate"
region       = "$REGION"
encrypt      = true
use_lockfile = true
EOF
chmod 600 "$TF_DIR/backend.hcl"
echo "S3 state bucket ready: $BUCKET"
echo "Terraform backend config written to terraform/backend.hcl"
