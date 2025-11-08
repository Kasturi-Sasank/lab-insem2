#!/bin/bash

# E-Store Management System Kubernetes Cleanup Script
# This script removes all deployed resources from Kubernetes

set -e

echo "🗑️ Starting E-Store Management System Kubernetes Cleanup"

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Delete all resources in the estore-system namespace
echo "🗑️ Removing all resources from estore-system namespace..."
kubectl delete all --all -n estore-system

# Delete the namespace
echo "🗑️ Removing estore-system namespace..."
kubectl delete namespace estore-system

echo "✅ Cleanup completed successfully!"
echo ""
echo "📊 Remaining resources:"
kubectl get namespaces | grep estore || echo "No estore resources found"