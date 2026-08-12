#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
TF_DEV_DIR="${ROOT_DIR}/terraform/environments/dev"

echo "========================================================="
echo "💥 Sentrio Practice: Resource Cleanup & Destroyer"
echo "========================================================="

cd "${TF_DEV_DIR}"
echo "Destroying all 5 ECS Clusters, ALB, Target Groups, ECR, and Networking..."
terraform destroy -auto-approve

echo ""
echo "========================================================="
echo "✅ Clean up completed successfully! All AWS resources destroyed."
echo "========================================================="
