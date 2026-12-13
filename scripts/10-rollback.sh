#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
echo "Available task definition revisions:"
aws ecs list-task-definitions --family-prefix cloud-messenger-task --sort DESC --region "$REGION"
read -r -p "Enter previous revision number, for example 3: " REVISION
[[ "$REVISION" =~ ^[0-9]+$ ]] || { echo "❌ Revision must be a number"; exit 1; }
aws ecs update-service --cluster cloud-messenger-cluster --service cloud-messenger-service \
  --task-definition "cloud-messenger-task:$REVISION" --region "$REGION"
aws ecs wait services-stable --cluster cloud-messenger-cluster --services cloud-messenger-service --region "$REGION"
echo "✅ Rollback complete to revision $REVISION"
