# Drupal Kubernetes Deployment

A complete solution for building, deploying, and managing Drupal in a Kubernetes environment.

## Overview

This repository contains everything needed to run Drupal 10 on Kubernetes with:
- Containerized Drupal application using PHP 8.2 and Apache
- MySQL 8.0 database
- Persistent storage for files and database
- Health checks and resource limits
- Rolling updates with zero downtime
- Scripts for building, deploying, and patching

## Architecture

```
┌─────────────────────────────────────────────┐
│          Kubernetes Cluster                 │
│                                             │
│  ┌──────────────┐      ┌──────────────┐   │
│  │   Drupal     │      │    MySQL     │   │
│  │  Deployment  │─────▶│  Deployment  │   │
│  │  (2 replicas)│      │  (1 replica) │   │
│  └──────────────┘      └──────────────┘   │
│         │                      │           │
│         ▼                      ▼           │
│  ┌──────────────┐      ┌──────────────┐   │
│  │ Drupal Files │      │ MySQL Data   │   │
│  │     PVC      │      │     PVC      │   │
│  └──────────────┘      └──────────────┘   │
│                                             │
│  ┌──────────────────────────────────────┐  │
│  │       LoadBalancer / Ingress         │  │
│  └──────────────────────────────────────┘  │
└─────────────────────────────────────────────┘
```

## Prerequisites

- Docker (for building images)
- Kubernetes cluster (v1.24+)
- kubectl configured to access your cluster
- 30GB+ available storage in your cluster

## Quick Start

### 1. Configure Environment

Copy the example environment file and update values:

```bash
cp .env.example .env
# Edit .env with your registry and configuration
```

### 2. Update Kubernetes Secrets

Edit `k8s/mysql-secret.yaml` and update the base64-encoded passwords:

```bash
# Generate base64 encoded values
echo -n 'your-strong-password' | base64

# Update the secret values in k8s/mysql-secret.yaml
```

Also update the hash salt in `k8s/drupal-configmap.yaml`:

```bash
# Generate a random hash salt
openssl rand -base64 32
```

### 3. Build Docker Image

Build and optionally push the Drupal Docker image:

```bash
# Build only
./scripts/build.sh

# Build and push
DOCKER_REGISTRY=your-registry.example.com \
IMAGE_NAME=drupal \
TAG=v1.0.0 \
PUSH=true \
./scripts/build.sh
```

### 4. Update Deployment Image

Edit `k8s/drupal-deployment.yaml` and update the image reference:

```yaml
containers:
- name: drupal
  image: your-registry.example.com/drupal:v1.0.0  # Update this
```

### 5. Deploy to Kubernetes

Deploy all components:

```bash
./scripts/deploy.sh
```

To deploy with Ingress:

```bash
DEPLOY_INGRESS=true ./scripts/deploy.sh
```

### 6. Install Drupal

Run the installation script:

```bash
./scripts/install-drupal.sh
```

This will prompt you for:
- Site name
- Admin username
- Admin password
- Admin email

### 7. Access Drupal

#### Port Forward (Local Development)

```bash
kubectl port-forward -n drupal svc/drupal 8080:80
```

Then visit http://localhost:8080

#### LoadBalancer (Production)

Get the external IP:

```bash
kubectl get svc drupal -n drupal
```

Visit the EXTERNAL-IP in your browser.

#### Ingress (Production with Domain)

Update `k8s/drupal-ingress.yaml` with your domain:

```yaml
spec:
  tls:
  - hosts:
    - your-domain.com
  rules:
  - host: your-domain.com
```

Deploy the ingress:

```bash
kubectl apply -f k8s/drupal-ingress.yaml
```

## Directory Structure

```
.
├── Dockerfile                  # Drupal container definition
├── config/
│   └── php.ini                # PHP configuration
├── scripts/
│   ├── build.sh               # Build Docker image
│   ├── deploy.sh              # Deploy to Kubernetes
│   ├── patch.sh               # Update/patch Drupal
│   ├── install-drupal.sh      # Install Drupal via Drush
│   ├── logs.sh                # View pod logs
│   ├── cleanup.sh             # Remove all resources
│   └── healthcheck.sh         # Container health check
├── k8s/
│   ├── namespace.yaml         # Kubernetes namespace
│   ├── mysql-secret.yaml      # Database credentials
│   ├── mysql-pvc.yaml         # MySQL persistent storage
│   ├── mysql-deployment.yaml  # MySQL deployment
│   ├── mysql-service.yaml     # MySQL service
│   ├── drupal-configmap.yaml  # Drupal configuration
│   ├── drupal-pvc.yaml        # Drupal files storage
│   ├── drupal-deployment.yaml # Drupal deployment
│   ├── drupal-service.yaml    # Drupal load balancer
│   └── drupal-ingress.yaml    # Ingress configuration
└── README.md
```

## Scripts

### Build Script (`scripts/build.sh`)

Build the Drupal Docker image:

```bash
# Basic build
./scripts/build.sh

# Build with custom tag
TAG=v1.0.0 ./scripts/build.sh

# Build and push to registry
DOCKER_REGISTRY=your-registry.example.com \
TAG=v1.0.0 \
PUSH=true \
./scripts/build.sh
```

### Deploy Script (`scripts/deploy.sh`)

Deploy Drupal to Kubernetes:

```bash
# Deploy to default namespace (drupal)
./scripts/deploy.sh

# Deploy to custom namespace
NAMESPACE=my-drupal ./scripts/deploy.sh

# Deploy with Ingress
DEPLOY_INGRESS=true ./scripts/deploy.sh
```

### Patch Script (`scripts/patch.sh`)

Update and maintain Drupal:

```bash
./scripts/patch.sh
```

Options:
1. Update Drupal core
2. Update all modules
3. Apply database updates
4. Clear cache
5. Update specific module
6. Run security updates
7. Backup database
8. Full update (recommended)
9. Custom drush command

### Install Script (`scripts/install-drupal.sh`)

Install Drupal via Drush:

```bash
./scripts/install-drupal.sh
```

### Logs Script (`scripts/logs.sh`)

View logs from pods:

```bash
./scripts/logs.sh
```

### Cleanup Script (`scripts/cleanup.sh`)

Remove all Drupal resources:

```bash
./scripts/cleanup.sh
```

## Updating Drupal

### Rolling Update (Zero Downtime)

1. Build new image with updated tag:
```bash
TAG=v1.1.0 PUSH=true ./scripts/build.sh
```

2. Update the image in deployment:
```bash
kubectl set image deployment/drupal \
  drupal=your-registry.example.com/drupal:v1.1.0 \
  -n drupal
```

3. Watch the rollout:
```bash
kubectl rollout status deployment/drupal -n drupal
```

4. If something goes wrong, rollback:
```bash
kubectl rollout undo deployment/drupal -n drupal
```

### Applying Patches

Use the patch script for Drupal updates:

```bash
./scripts/patch.sh
# Select option 8 for full update
```

## Backup and Restore

### Backup Database

```bash
./scripts/patch.sh
# Select option 7 for database backup
```

Or manually:

```bash
kubectl exec -n drupal deployment/drupal -- \
  ./vendor/bin/drush sql:dump > backup.sql
```

### Backup Files

```bash
kubectl exec -n drupal deployment/drupal -- \
  tar czf /tmp/files-backup.tar.gz \
  /var/www/html/web/sites/default/files

kubectl cp drupal/$(kubectl get pod -n drupal -l app=drupal -o jsonpath='{.items[0].metadata.name}'):/tmp/files-backup.tar.gz \
  ./files-backup.tar.gz
```

### Restore Database

```bash
kubectl exec -i -n drupal deployment/drupal -- \
  ./vendor/bin/drush sql:cli < backup.sql
```

## Scaling

Scale Drupal pods horizontally:

```bash
kubectl scale deployment/drupal --replicas=5 -n drupal
```

Update resource limits in `k8s/drupal-deployment.yaml`:

```yaml
resources:
  requests:
    memory: "1Gi"
    cpu: "500m"
  limits:
    memory: "2Gi"
    cpu: "2000m"
```

## Monitoring

### Check Pod Status

```bash
kubectl get pods -n drupal
```

### View Logs

```bash
# Drupal logs
kubectl logs -n drupal -l app=drupal -f

# MySQL logs
kubectl logs -n drupal -l app=mysql -f

# Or use the script
./scripts/logs.sh
```

### Resource Usage

```bash
kubectl top pods -n drupal
```

### Events

```bash
kubectl get events -n drupal --sort-by='.lastTimestamp'
```

## Troubleshooting

### Pods Not Starting

Check pod status:
```bash
kubectl describe pod -n drupal -l app=drupal
```

Check logs:
```bash
kubectl logs -n drupal -l app=drupal
```

### Database Connection Issues

Verify MySQL is running:
```bash
kubectl get pods -n drupal -l app=mysql
```

Test connection from Drupal pod:
```bash
kubectl exec -n drupal deployment/drupal -- \
  mysql -h mysql -u drupal -pdrupal_pass -e "SELECT 1"
```

### Permission Issues

Fix file permissions:
```bash
kubectl exec -n drupal deployment/drupal -- \
  chown -R www-data:www-data /var/www/html/web/sites/default/files
```

### Clear Cache

```bash
kubectl exec -n drupal deployment/drupal -- \
  ./vendor/bin/drush cache:rebuild
```

## Security Considerations

1. **Update Secrets**: Change default passwords in `k8s/mysql-secret.yaml`
2. **Use Image Tags**: Always use specific version tags, not `latest`
3. **Network Policies**: Implement network policies to restrict pod communication
4. **HTTPS**: Configure TLS/SSL certificates for production
5. **Regular Updates**: Apply security updates regularly using `scripts/patch.sh`
6. **Backup**: Implement regular backup strategy
7. **Resource Limits**: Set appropriate resource limits to prevent DoS
8. **RBAC**: Configure Kubernetes RBAC for access control

## Production Checklist

- [ ] Update all passwords in `k8s/mysql-secret.yaml`
- [ ] Update hash salt in `k8s/drupal-configmap.yaml`
- [ ] Configure proper storage class for your environment
- [ ] Set up SSL/TLS certificates
- [ ] Configure Ingress with your domain
- [ ] Implement backup strategy
- [ ] Configure monitoring and alerting
- [ ] Set up log aggregation
- [ ] Review and adjust resource limits
- [ ] Enable network policies
- [ ] Configure RBAC
- [ ] Set up CI/CD pipeline for automated deployments

## CI/CD Integration

### AWS CodeBuild

Update `buildspec.yml` to build and push images:

```yaml
version: 0.2

phases:
  pre_build:
    commands:
      - echo Logging in to Amazon ECR...
      - aws ecr get-login-password --region $AWS_DEFAULT_REGION | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com
  build:
    commands:
      - echo Build started on `date`
      - docker build -t $IMAGE_REPO_NAME:$IMAGE_TAG .
      - docker tag $IMAGE_REPO_NAME:$IMAGE_TAG $AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com/$IMAGE_REPO_NAME:$IMAGE_TAG
  post_build:
    commands:
      - echo Build completed on `date`
      - echo Pushing the Docker image...
      - docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com/$IMAGE_REPO_NAME:$IMAGE_TAG
```

### GitHub Actions

Create `.github/workflows/deploy.yml`:

```yaml
name: Build and Deploy

on:
  push:
    branches: [ main ]

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v2
    - name: Build image
      run: ./scripts/build.sh
    - name: Push image
      run: PUSH=true ./scripts/build.sh
    - name: Deploy to K8s
      run: ./scripts/deploy.sh
```

## Support

For issues and questions:
- Check the troubleshooting section above
- Review Kubernetes events and logs
- Consult [Drupal documentation](https://www.drupal.org/docs)
- Check [Kubernetes documentation](https://kubernetes.io/docs/)

## License

This repository structure and scripts are provided as-is for deploying Drupal on Kubernetes.
Drupal itself is licensed under the GPL v2 or later.

## Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

---

**Note**: This setup is designed for production use but should be customized based on your specific requirements, security policies, and infrastructure.
