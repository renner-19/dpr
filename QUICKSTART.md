# Drupal Kubernetes - Quick Start Guide

## 5-Minute Setup

### Step 1: Update Secrets
```bash
# Generate strong password
PASSWORD=$(openssl rand -base64 16)
echo "Your password: $PASSWORD"

# Generate base64 encoded password
echo -n "$PASSWORD" | base64

# Update k8s/mysql-secret.yaml with the base64 value
```

### Step 2: Update Image Registry
```bash
# Edit k8s/drupal-deployment.yaml
# Change: image: your-registry/drupal:latest
# To:     image: <YOUR_REGISTRY>/drupal:latest
```

### Step 3: Deploy
```bash
# Build the image
./scripts/build.sh

# Deploy to Kubernetes
./scripts/deploy.sh

# Install Drupal
./scripts/install-drupal.sh
```

### Step 4: Access
```bash
# Port forward
kubectl port-forward -n drupal svc/drupal 8080:80

# Open browser to http://localhost:8080
```

## Common Commands

### Build & Push Image
```bash
DOCKER_REGISTRY=your-registry.com TAG=v1.0.0 PUSH=true ./scripts/build.sh
```

### Deploy/Update
```bash
./scripts/deploy.sh
```

### Update Drupal
```bash
./scripts/patch.sh
# Select option 8 for full update
```

### View Logs
```bash
./scripts/logs.sh
# or
kubectl logs -n drupal -l app=drupal -f
```

### Backup Database
```bash
kubectl exec -n drupal deployment/drupal -- \
  ./vendor/bin/drush sql:dump > backup-$(date +%Y%m%d).sql
```

### Access Drush
```bash
kubectl exec -it -n drupal deployment/drupal -- ./vendor/bin/drush status
```

### Scale Pods
```bash
kubectl scale deployment/drupal --replicas=3 -n drupal
```

### Clean Up
```bash
./scripts/cleanup.sh
```

## Troubleshooting

### Pods not ready?
```bash
kubectl get pods -n drupal
kubectl describe pod -n drupal <pod-name>
kubectl logs -n drupal <pod-name>
```

### Database connection failed?
```bash
kubectl get pods -n drupal -l app=mysql
kubectl logs -n drupal -l app=mysql
```

### Can't access the site?
```bash
kubectl get svc -n drupal
kubectl port-forward -n drupal svc/drupal 8080:80
```

## Next Steps

- Review full [README.md](README.md) for detailed documentation
- Update secrets with production values
- Configure Ingress for your domain
- Set up SSL/TLS certificates
- Implement backup strategy
- Configure monitoring

## Support

For detailed documentation, see [README.md](README.md)
