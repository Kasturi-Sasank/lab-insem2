# Kubernetes Manifests

This directory contains all Kubernetes manifest files for deploying the E-Store Management System.

## File Structure

```
k8s/
├── namespace.yaml              # Namespace definition
├── mysql-deployment.yaml         # MySQL database with PVC
├── backend-deployment.yaml       # Backend API service
├── frontend-deployment.yaml      # Frontend web application
└── ingress.yaml                  # Ingress configuration
```

## Usage

### Deploy All Components
```bash
kubectl apply -f k8s/
```

### Deploy Individual Components
```bash
# Create namespace first
kubectl apply -f k8s/namespace.yaml

# Deploy in order
kubectl apply -f k8s/mysql-deployment.yaml
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/frontend-deployment.yaml
kubectl apply -f k8s/ingress.yaml
```

## Configuration Details

### Namespace
- **Name**: `estore-system`
- **Purpose**: Isolates all application resources

### MySQL Database
- **Image**: `mysql:8.0`
- **Storage**: 10GB PVC with `standard` storage class
- **Configuration**: Custom MySQL configuration via ConfigMap
- **Health Checks**: Liveness and readiness probes

### Backend Service
- **Image**: `sasank16/ecommerce-backend:v1`
- **Replicas**: 2 (configurable)
- **Port**: 8080
- **Configuration**: Environment variables via ConfigMap and Secret
- **Health Checks**: Spring Boot Actuator endpoints

### Frontend Service
- **Image**: `sasank16/ecommerce-frontend:v1`
- **Replicas**: 2 (configurable)
- **Port**: 8080 (exposed as 80 via Service)
- **Configuration**: React environment variables via ConfigMap
- **Health Checks**: HTTP endpoint checks

### Ingress
- **Controller**: NGINX Ingress
- **Host**: `estore.local`
- **Routes**:
  - `/` → Frontend service
  - `/api` → Backend service
  - `/backend` → Backend service (alternative path)

## Resource Requirements

### Requests
- **Frontend**: 100m CPU, 256Mi memory
- **Backend**: 250m CPU, 512Mi memory
- **MySQL**: 500m CPU, 1Gi memory

### Limits
- **Frontend**: 250m CPU, 512Mi memory
- **Backend**: 500m CPU, 1Gi memory
- **MySQL**: 1000m CPU, 2Gi memory

## Security

- Secrets are used for sensitive data (passwords)
- ConfigMaps for non-sensitive configuration
- Resource limits to prevent resource exhaustion
- Health checks for reliability

## Monitoring

All components include:
- Liveness probes
- Readiness probes
- Startup probes
- Resource monitoring via cAdvisor