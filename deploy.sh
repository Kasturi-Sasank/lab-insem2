#!/bin/bash

# E-Store Management System Kubernetes Deployment Script
# This script deploys the entire application stack to Kubernetes

set -e

echo "🚀 Starting E-Store Management System Kubernetes Deployment"

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if cluster is accessible
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Cannot connect to Kubernetes cluster. Please ensure your cluster is running and accessible."
    exit 1
fi

echo "✅ Kubernetes cluster is accessible"

# Apply namespace first
echo "📋 Creating namespace..."
kubectl apply -f k8s/namespace.yaml

# Wait for namespace to be created
sleep 2

# Deploy MySQL first
echo "📦 Deploying MySQL with persistent storage..."
kubectl apply -f k8s/mysql-deployment.yaml

echo "⏳ Waiting for MySQL pod to be created..."
sleep 10

echo "🔍 Checking MySQL pod status..."
kubectl get pods -n estore-system -l app=mysql

echo "⏳ Waiting for MySQL to be ready (this may take 1-2 minutes)..."
# Wait for MySQL with a more lenient approach
for i in {1..30}; do
    if kubectl get pods -n estore-system -l app=mysql | grep -q "Running"; then
        echo "✅ MySQL pod is running"
        break
    fi
    echo "Waiting for MySQL pod... ($i/30)"
    sleep 10
done

# Check if MySQL is actually ready
kubectl wait --for=condition=ready --timeout=300s pod -l app=mysql -n estore-system || {
    echo "⚠️  MySQL pod is running but may still be initializing"
    echo "🔍 Checking MySQL logs..."
    kubectl logs -l app=mysql -n estore-system --tail=20
}

# Wait a bit more for MySQL to fully initialize
echo "⏳ Giving MySQL more time to initialize..."
sleep 30

# Apply backend
echo "🔧 Deploying backend services..."
kubectl apply -f k8s/backend-deployment.yaml

echo "⏳ Waiting for backend to be ready..."
for i in {1..20}; do
    if kubectl get pods -n estore-system -l app=backend | grep -q "Running"; then
        echo "✅ Backend pod is running"
        break
    fi
    echo "Waiting for backend pod... ($i/20)"
    sleep 10
done

# Apply frontend
echo "🌐 Deploying frontend services..."
kubectl apply -f k8s/frontend-deployment.yaml

echo "⏳ Waiting for frontend to be ready..."
for i in {1..20}; do
    if kubectl get pods -n estore-system -l app=frontend | grep -q "Running"; then
        echo "✅ Frontend pod is running"
        break
    fi
    echo "Waiting for frontend pod... ($i/20)"
    sleep 10
done

# Apply ingress
echo "🚪 Configuring ingress..."
kubectl apply -f k8s/ingress.yaml

echo ""
echo "✅ Deployment completed!"
echo ""
echo "📊 Deployment Status:"
kubectl get all -n estore-system

echo ""
echo "🌐 Access your application:"
echo "Add the following to your /etc/hosts file:"
echo "127.0.0.1 estore.local"
echo ""
echo "Then access:"
echo "- Frontend: http://estore.local"
echo "- Backend API: http://estore.local/api"
echo "- Backend direct: http://estore.local/backend"
echo ""
echo "🔍 To check logs:"
echo "kubectl logs -f deployment/frontend -n estore-system"
echo "kubectl logs -f deployment/backend -n estore-system"
echo "kubectl logs -f deployment/mysql -n estore-system"
echo ""
echo "💡 If MySQL is still initializing, wait a bit more and check logs with:"
echo "kubectl logs -l app=mysql -n estore-system"