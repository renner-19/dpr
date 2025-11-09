#!/bin/bash
# Deployment script for Drupal on Kubernetes

set -e

# Configuration
NAMESPACE="${NAMESPACE:-drupal}"
KUBECTL="${KUBECTL:-kubectl}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}Deploying Drupal to Kubernetes...${NC}"
echo "Namespace: ${NAMESPACE}"
echo ""

# Check if kubectl is installed
if ! command -v ${KUBECTL} &> /dev/null; then
    echo -e "${RED}Error: kubectl is not installed${NC}"
    exit 1
fi

# Check cluster connection
echo -e "${BLUE}Checking cluster connection...${NC}"
if ! ${KUBECTL} cluster-info &> /dev/null; then
    echo -e "${RED}Error: Cannot connect to Kubernetes cluster${NC}"
    exit 1
fi
echo -e "${GREEN}Connected to cluster${NC}"
echo ""

# Create namespace
echo -e "${YELLOW}Creating namespace...${NC}"
${KUBECTL} apply -f k8s/namespace.yaml

# Deploy MySQL
echo -e "${YELLOW}Deploying MySQL...${NC}"
${KUBECTL} apply -f k8s/mysql-secret.yaml
${KUBECTL} apply -f k8s/mysql-pvc.yaml
${KUBECTL} apply -f k8s/mysql-deployment.yaml
${KUBECTL} apply -f k8s/mysql-service.yaml

# Wait for MySQL to be ready
echo -e "${YELLOW}Waiting for MySQL to be ready...${NC}"
${KUBECTL} wait --for=condition=available --timeout=300s deployment/mysql -n ${NAMESPACE}
echo -e "${GREEN}MySQL is ready${NC}"
echo ""

# Deploy Drupal
echo -e "${YELLOW}Deploying Drupal...${NC}"
${KUBECTL} apply -f k8s/drupal-configmap.yaml
${KUBECTL} apply -f k8s/drupal-pvc.yaml
${KUBECTL} apply -f k8s/drupal-deployment.yaml
${KUBECTL} apply -f k8s/drupal-service.yaml

# Wait for Drupal to be ready
echo -e "${YELLOW}Waiting for Drupal to be ready...${NC}"
${KUBECTL} wait --for=condition=available --timeout=300s deployment/drupal -n ${NAMESPACE}
echo -e "${GREEN}Drupal is ready${NC}"
echo ""

# Optional: Deploy Ingress
if [ "${DEPLOY_INGRESS}" = "true" ]; then
    echo -e "${YELLOW}Deploying Ingress...${NC}"
    ${KUBECTL} apply -f k8s/drupal-ingress.yaml
fi

# Show deployment status
echo ""
echo -e "${GREEN}Deployment complete!${NC}"
echo ""
echo -e "${BLUE}Deployment status:${NC}"
${KUBECTL} get all -n ${NAMESPACE}

echo ""
echo -e "${BLUE}Service endpoints:${NC}"
${KUBECTL} get svc -n ${NAMESPACE}

echo ""
echo -e "${YELLOW}To access Drupal, use:${NC}"
echo "  kubectl port-forward -n ${NAMESPACE} svc/drupal 8080:80"
echo "  Then visit: http://localhost:8080"

echo ""
echo -e "${YELLOW}To get the LoadBalancer IP (if available):${NC}"
echo "  kubectl get svc drupal -n ${NAMESPACE} -o jsonpath='{.status.loadBalancer.ingress[0].ip}'"
