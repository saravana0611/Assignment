#!/bin/bash

set -e

echo "=========================================="
echo "Minikube Setup Script"
echo "=========================================="

# Check if Minikube is installed
if ! command -v minikube &> /dev/null; then
    echo "Minikube is not installed. Please install Minikube first."
    exit 1
fi

# Start Minikube
echo "Starting Minikube..."
minikube start

# Enable ingress addon
echo "Enabling ingress addon..."
minikube addons enable ingress

# Build image in Minikube
echo "Building Docker image in Minikube..."
eval $(minikube docker-env)
cd ../app
docker build -t devops-sample-app:latest .
cd ../scripts

# Apply Kubernetes manifests
echo "Applying Kubernetes manifests..."
kubectl apply -f ../k8s/

# Wait for deployment
echo "Waiting for deployment to be ready..."
kubectl rollout status deployment/devops-sample-app --timeout=2m

# Show status
echo ""
echo "=========================================="
echo "Deployment Status"
echo "=========================================="
kubectl get pods
kubectl get services
kubectl get ingress

echo ""
echo "To access the app:"
echo "  minikube service devops-sample-app-service"
echo ""
echo "Or add to /etc/hosts:"
echo "  $(minikube ip) app.local"
echo "  Then access: http://app.local"
echo ""

