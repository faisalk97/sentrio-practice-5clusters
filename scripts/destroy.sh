#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
TF_DEV_DIR="${ROOT_DIR}/terraform/environments/dev"

echo "========================================================="
echo "💥 Sentrio Practice: Resource Cleanup & Destroyer"
echo "========================================================="

# 1. Purge ECR images if present using boto3
echo "🧹 Purging ECR Repository images..."
python3 -c "
import boto3
try:
    ecr = boto3.client('ecr', region_name='us-east-1')
    response = ecr.list_images(repositoryName='sentrio-practice-app')
    image_ids = [{'imageDigest': img['imageDigest']} for img in response.get('imageIds', []) if 'imageDigest' in img]
    if image_ids:
        ecr.batch_delete_image(repositoryName='sentrio-practice-app', imageIds=image_ids)
        print('Successfully deleted ECR images:', len(image_ids))
except Exception as e:
    print('ECR Notice:', e)
" 2>/dev/null || true

# 2. Execute Terraform Destroy
cd "${TF_DEV_DIR}"
echo "Destroying all 5 ECS Clusters, ALB, Target Groups, ECR, and Networking..."
terraform destroy -auto-approve

echo ""
echo "========================================================="
echo "✅ Clean up completed successfully! All AWS resources destroyed."
echo "========================================================="
