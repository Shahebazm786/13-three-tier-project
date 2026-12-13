#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
sudo systemctl status jenkins --no-pager
sudo -u jenkins docker version
sudo -u jenkins aws sts get-caller-identity
sudo -u jenkins aws ecr describe-repositories --repository-names cloud-messenger-app --region "$REGION" >/dev/null && echo "✅ ECR access OK"
sudo -u jenkins aws ecs describe-services --cluster cloud-messenger-cluster --services cloud-messenger-service --region "$REGION" >/dev/null && echo "✅ ECS access OK"
echo "🧩 Install plugins listed in jenkins/plugins.txt"
echo "🆕 Create Pipeline job: cloud-messenger-cicd"
