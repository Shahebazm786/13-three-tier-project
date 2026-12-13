#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
REGION="${AWS_REGION:-ap-south-1}"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
REGISTRY="$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com"
IMAGE_TAG="${IMAGE_TAG:-v1}"
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker build -t "cloud-messenger-app:$IMAGE_TAG" ./app
docker tag "cloud-messenger-app:$IMAGE_TAG" "$REGISTRY/cloud-messenger-app:$IMAGE_TAG"
docker push "$REGISTRY/cloud-messenger-app:$IMAGE_TAG"
aws ecr describe-images --repository-name cloud-messenger-app --region "$REGION"
echo "✅ Pushed $REGISTRY/cloud-messenger-app:$IMAGE_TAG"
