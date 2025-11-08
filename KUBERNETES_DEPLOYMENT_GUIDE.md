# E-Store Management System - Kubernetes Deployment Guide

## Overview
This guide provides comprehensive instructions for deploying the E-Store Management System on Kubernetes using containerization and orchestration.

## Architecture
The application consists of three main components:
- **Frontend**: React-based web application served via Tomcat
- **Backend**: Spring Boot REST API running on Tomcat
- **Database**: MySQL 8.0 for data persistence

## Prerequisites

### Required Tools
- **Kubernetes Cluster** (Minikube, Kind, Docker Desktop, or cloud provider)
- **kubectl** configured to access your cluster
- **Docker** for building images (optional, if building custom images)
- **Ingress Controller** (nginx-ingress recommended)

### System Requirements
- Minimum 4 CPU cores
- 8GB RAM
- 20GB storage

## Quick Start

### 1. Clone and Setup
```bash
# Clone the repository
git clone <your-repo-url>
cd EStore-Management-System

# Make scripts executable
chmod +x deploy.sh cleanup.sh
```

### 2. Deploy the Application
```bash
# Deploy everything with one command
./deploy.sh
```

### 3. Access the Application
Add to your `/etc/hosts` file:
```
127.0.0.1 estore.local
```

Access the application:
- Frontend: http://estore.local
- Backend API: http://estore.local/api
- Backend direct: http://estore.local/backend

## Manual Deployment

### Step 1: Create Namespace
```bash
kubectl apply -f k8s/namespace.yaml
```

### Step 2: Deploy Database
```bash
kubectl apply -f k8s/mysql-deployment.yaml
```

### Step 3: Deploy Backend
```bash
kubectl apply -f k8s/backend-deployment.yaml
```

### Step 4: Deploy Frontend
```bash
kubectl apply -f k8s/frontend-deployment.yaml
```

### Step 5: Configure Ingress
```bash
kubectl apply -f k8s/ingress.yaml
```

## Configuration

### Environment Variables

#### Backend Configuration
- `SPRING_DATASOURCE_URL`: JDBC connection string
- `SPRING_DATASOURCE_USERNAME`: Database username
- `SPRING_DATASOURCE_PASSWORD`: Database password
- `SPRING_JPA_HIBERNATE_DDL_AUTO`: JPA DDL auto mode

#### Frontend Configuration
- `REACT_APP_BACKEND_URL`: Backend service URL
- `REACT_APP_API_URL`: API endpoint URL
- `REACT_APP_ENVIRONMENT`: Environment setting

#### Database Configuration
- `MYSQL_DATABASE`: Database name
- `MYSQL_ROOT_PASSWORD`: Root password
- `MYSQL_CHARSET`: Character set
- `MYSQL_COLLATION`: Collation setting

### Scaling

#### Scale Backend
```bash
kubectl scale deployment backend -n estore-system --replicas=3
```

#### Scale Frontend
```bash
kubectl scale deployment frontend -n estore-system --replicas=3
```

## Monitoring and Debugging

### Check Pod Status
```bash
kubectl get pods -n estore-system
```

### View Logs
```bash
# Frontend logs
kubectl logs -f deployment/frontend -n estore-system

# Backend logs
kubectl logs -f deployment/backend -n estore-system

# Database logs
kubectl logs -f deployment/mysql -n estore-system
```

### Port Forwarding (for debugging)
```bash
# Access backend directly
kubectl port-forward svc/backend 8080:8080 -n estore-system

# Access database
kubectl port-forward svc/mysql 3306:3306 -n estore-system
```

### Health Checks
The deployment includes comprehensive health checks:
- **Liveness Probe**: Checks if the container is running
- **Readiness Probe**: Checks if the container is ready to serve traffic
- **Startup Probe**: Checks if the application has started successfully

## Security Considerations

### Secrets Management
- Database passwords are stored in Kubernetes secrets
- Consider using external secret management solutions for production
- Rotate secrets regularly

### Network Policies
Consider implementing network policies to restrict traffic between components.

### Resource Limits
All deployments include resource requests and limits to prevent resource exhaustion.

## Troubleshooting

### Common Issues

#### Pods Not Starting
```bash
kubectl describe pod <pod-name> -n estore-system
kubectl logs <pod-name> -n estore-system
```

#### Database Connection Issues
```bash
kubectl exec -it deployment/mysql -n estore-system -- mysql -uroot -p
```

#### Ingress Not Working
```bash
kubectl get ingress -n estore-system
kubectl describe ingress estore-ingress -n estore-system
```

### Cleanup
To remove all deployed resources:
```bash
./cleanup.sh
```

## Production Considerations

### High Availability
- Use multiple replicas for all components
- Configure pod disruption budgets
- Use anti-affinity rules for pod distribution

### Backup and Recovery
- Implement regular database backups
- Use persistent volumes with appropriate storage classes
- Test recovery procedures regularly

### Monitoring
- Deploy Prometheus and Grafana for monitoring
- Set up alerts for critical metrics
- Monitor resource usage and performance

### Security
- Use TLS certificates for ingress
- Implement proper RBAC policies
- Regular security updates and patches

## Support
For issues and questions:
- Check the troubleshooting section
- Review Kubernetes logs
- Examine pod events and status

## Contributing
Feel free to submit issues and enhancement requests!