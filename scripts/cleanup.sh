#!/bin/bash
# Cleanup script to remove Drupal deployment

set -e

# Configuration
NAMESPACE="${NAMESPACE:-drupal}"
KUBECTL="${KUBECTL:-kubectl}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${RED}WARNING: This will delete all Drupal resources!${NC}"
echo "Namespace: ${NAMESPACE}"
echo ""
read -p "Are you sure? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Aborted."
    exit 0
fi

echo ""
echo -e "${YELLOW}Deleting Drupal resources...${NC}"

# Delete in reverse order
if ${KUBECTL} get ingress drupal-ingress -n ${NAMESPACE} &> /dev/null; then
    ${KUBECTL} delete -f k8s/drupal-ingress.yaml
fi

${KUBECTL} delete -f k8s/drupal-service.yaml
${KUBECTL} delete -f k8s/drupal-deployment.yaml
${KUBECTL} delete -f k8s/drupal-pvc.yaml
${KUBECTL} delete -f k8s/drupal-configmap.yaml

${KUBECTL} delete -f k8s/mysql-service.yaml
${KUBECTL} delete -f k8s/mysql-deployment.yaml
${KUBECTL} delete -f k8s/mysql-pvc.yaml
${KUBECTL} delete -f k8s/mysql-secret.yaml

echo ""
read -p "Delete namespace '${NAMESPACE}'? (yes/no): " delete_ns

if [ "$delete_ns" = "yes" ]; then
    ${KUBECTL} delete -f k8s/namespace.yaml
    echo -e "${GREEN}Namespace deleted${NC}"
fi

echo ""
echo -e "${GREEN}Cleanup complete!${NC}"
