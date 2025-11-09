#!/bin/bash
# View logs from Drupal or MySQL pods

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

echo -e "${GREEN}Kubernetes Logs Viewer${NC}"
echo ""

# Menu
echo "Select component to view logs:"
echo "1) Drupal"
echo "2) MySQL"
echo "3) All pods"
echo "0) Exit"
echo ""
read -p "Enter choice [0-3]: " choice

case $choice in
    1)
        echo -e "${YELLOW}Drupal logs:${NC}"
        ${KUBECTL} logs -n ${NAMESPACE} -l app=drupal --tail=100 -f
        ;;
    2)
        echo -e "${YELLOW}MySQL logs:${NC}"
        ${KUBECTL} logs -n ${NAMESPACE} -l app=mysql --tail=100 -f
        ;;
    3)
        echo -e "${YELLOW}All pod logs:${NC}"
        ${KUBECTL} logs -n ${NAMESPACE} --all-containers=true --tail=100 -f
        ;;
    0)
        echo "Exiting..."
        exit 0
        ;;
    *)
        echo -e "${RED}Invalid choice${NC}"
        exit 1
        ;;
esac
