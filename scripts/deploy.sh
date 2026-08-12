#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
APP_DIR="${ROOT_DIR}/app"
TF_DEV_DIR="${ROOT_DIR}/terraform/environments/dev"

echo "========================================================="
echo "🚀 Sentrio Practice: Multi-Cluster ECS & ALB Deployer"
echo "========================================================="

# 1. AWS Credentials & Region Check
export AWS_REGION="${AWS_REGION:-us-east-1}"
echo "📍 Using AWS Region: ${AWS_REGION}"

# Check if terraform is available
if ! command -v terraform &> /dev/null; then
    echo "❌ Error: terraform binary not found."
    exit 1
fi

# Check if docker is available
if ! command -v docker &> /dev/null; then
    echo "❌ Error: docker binary not found."
    exit 1
fi

# 2. Step 1: Initialize Terraform & Deploy ECR Repository
echo ""
echo "📦 [Step 1/4] Initializing Terraform & Creating ECR Repository..."
cd "${TF_DEV_DIR}"
terraform init
terraform apply -target=module.ecr -auto-approve

ECR_URL=$(terraform output -raw ecr_repository_url)
echo "✅ ECR Repository Ready: ${ECR_URL}"

# 3. Step 2: Build Docker Image locally
echo ""
echo "🐳 [Step 2/4] Building Application Docker Image..."
cd "${APP_DIR}"
docker build -t sentrio-practice-app:latest .
docker tag sentrio-practice-app:latest "${ECR_URL}:latest"
echo "✅ Docker image built and tagged."

# 4. Step 3: Authenticate & Push Docker Image to AWS ECR
echo ""
echo "🔑 [Step 3/4] Authenticating Docker & Pushing Image to ECR..."

if command -v aws &> /dev/null; then
    aws ecr get-login-password --region "${AWS_REGION}" | docker login --username AWS --password-stdin "${ECR_URL}"
else
    echo "🔑 Authenticating with ECR using Python boto3..."
    python3 -c "
import base64, boto3, subprocess
ecr = boto3.client('ecr', region_name='${AWS_REGION}')
token = ecr.get_authorization_token()
auth_data = token['authorizationData'][0]
auth_token = base64.b64decode(auth_data['authorizationToken']).decode('utf-8')
username, password = auth_token.split(':')
endpoint = auth_data['proxyEndpoint']
subprocess.run(['docker', 'login', '-u', username, '-p', password, endpoint], check=True)
"
fi

docker push "${ECR_URL}:latest"
echo "✅ Docker image successfully pushed to ECR!"

# 5. Step 4: Provision 5 ECS Clusters, ALB, Target Groups & Services
echo ""
echo "🏗️ [Step 4/4] Provisioning 5 ECS Clusters, ALB, Target Groups & Services..."
cd "${TF_DEV_DIR}"
terraform apply -auto-approve

ALB_DNS=$(terraform output -raw alb_dns_name)

echo ""
echo "========================================================="
echo "🎉 DEPLOYMENT COMPLETE!"
echo "========================================================="
echo "Application Load Balancer (ALB) URL: http://${ALB_DNS}"
echo ""
echo "Test Endpoints for the 5 Clusters:"
echo "1️⃣ App 1 (Cluster 1): http://${ALB_DNS}/app1/api/v1/hello"
echo "2️⃣ App 2 (Cluster 2): http://${ALB_DNS}/app2/api/v1/hello"
echo "3️⃣ App 3 (Cluster 3): http://${ALB_DNS}/app3/api/v1/hello"
echo "4️⃣ App 4 (Cluster 4): http://${ALB_DNS}/app4/api/v1/hello"
echo "5️⃣ App 5 (Cluster 5): http://${ALB_DNS}/app5/api/v1/hello"
echo "========================================================="
