#!/bin/bash

set -e

echo "🚀 Starting Deployment Process..."

echo "-----------------------------------"
echo "Step 1: Provisioning Infrastructure..."
cd terraform
terraform init
terraform apply -auto-approve
cd ..

echo "-----------------------------------"
echo "Step 2: Configuring kubectl..."
$(cd terraform && terraform output -raw configure_kubectl)

echo "-----------------------------------"
echo "Step 3: Deploying App to Kubernetes..."
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml

echo "-----------------------------------"
echo "Step 4: Waiting for LoadBalancer IP (this takes a minute)..."
sleep 60 
SERVICE_IP=$(kubectl get svc activeapp-service -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
echo "✅ App Deployed! Access it here: http://$SERVICE_IP"

echo "-----------------------------------"
echo "Step 5: Running Automated Test..."
sleep 10
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://$SERVICE_IP)

if [ "$HTTP_CODE" == "200" ]; then
    echo "✅ TEST PASSED: Endpoint is returning 200 OK"
    curl -s http://$SERVICE_IP
else
    echo "❌ TEST FAILED: Endpoint returned $HTTP_CODE"
    exit 1
fi