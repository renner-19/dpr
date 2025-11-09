#!/bin/bash
# Install Drupal using Drush

set -e

# Configuration
NAMESPACE="${NAMESPACE:-drupal}"
KUBECTL="${KUBECTL:-kubectl}"
POD_SELECTOR="app=drupal"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}Drupal Installation Script${NC}"
echo ""

# Function to get first Drupal pod
get_drupal_pod() {
    ${KUBECTL} get pods -n ${NAMESPACE} -l ${POD_SELECTOR} -o jsonpath='{.items[0].metadata.name}'
}

# Get Drupal pod
POD=$(get_drupal_pod)
if [ -z "$POD" ]; then
    echo -e "${RED}Error: No Drupal pods found${NC}"
    exit 1
fi

echo -e "${BLUE}Using pod: ${POD}${NC}"
echo ""

# Prompt for site information
read -p "Site name [My Drupal Site]: " SITE_NAME
SITE_NAME=${SITE_NAME:-"My Drupal Site"}

read -p "Admin username [admin]: " ADMIN_USER
ADMIN_USER=${ADMIN_USER:-"admin"}

read -sp "Admin password: " ADMIN_PASS
echo ""
if [ -z "$ADMIN_PASS" ]; then
    ADMIN_PASS="admin"
    echo -e "${YELLOW}Using default password: admin${NC}"
fi

read -p "Admin email [admin@example.com]: " ADMIN_EMAIL
ADMIN_EMAIL=${ADMIN_EMAIL:-"admin@example.com"}

echo ""
echo -e "${YELLOW}Installing Drupal...${NC}"
echo "Site name: ${SITE_NAME}"
echo "Admin user: ${ADMIN_USER}"
echo "Admin email: ${ADMIN_EMAIL}"
echo ""

# Install Drupal
${KUBECTL} exec -n ${NAMESPACE} ${POD} -- ./vendor/bin/drush site:install standard \
    --site-name="${SITE_NAME}" \
    --account-name="${ADMIN_USER}" \
    --account-pass="${ADMIN_PASS}" \
    --account-mail="${ADMIN_EMAIL}" \
    --db-url="mysql://drupal:drupal_pass@mysql:3306/drupal" \
    -y

echo ""
echo -e "${GREEN}Drupal installed successfully!${NC}"
echo ""
echo -e "${BLUE}Installation details:${NC}"
echo "Site name: ${SITE_NAME}"
echo "Admin username: ${ADMIN_USER}"
echo "Admin email: ${ADMIN_EMAIL}"
echo ""
echo -e "${YELLOW}To access Drupal:${NC}"
echo "1. Port forward: kubectl port-forward -n ${NAMESPACE} svc/drupal 8080:80"
echo "2. Visit: http://localhost:8080"
echo "3. Login with username '${ADMIN_USER}' and the password you provided"
