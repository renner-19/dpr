#!/bin/bash
# Patch/Update script for Drupal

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

echo -e "${GREEN}Drupal Patch/Update Script${NC}"
echo ""

# Check if kubectl is installed
if ! command -v ${KUBECTL} &> /dev/null; then
    echo -e "${RED}Error: kubectl is not installed${NC}"
    exit 1
fi

# Function to get first Drupal pod
get_drupal_pod() {
    ${KUBECTL} get pods -n ${NAMESPACE} -l ${POD_SELECTOR} -o jsonpath='{.items[0].metadata.name}'
}

# Function to execute drush command
drush_exec() {
    local pod=$(get_drupal_pod)
    if [ -z "$pod" ]; then
        echo -e "${RED}Error: No Drupal pods found${NC}"
        exit 1
    fi
    echo -e "${BLUE}Executing on pod: ${pod}${NC}"
    ${KUBECTL} exec -n ${NAMESPACE} ${pod} -- ./vendor/bin/drush "$@"
}

# Function to execute composer command
composer_exec() {
    local pod=$(get_drupal_pod)
    if [ -z "$pod" ]; then
        echo -e "${RED}Error: No Drupal pods found${NC}"
        exit 1
    fi
    echo -e "${BLUE}Executing on pod: ${pod}${NC}"
    ${KUBECTL} exec -n ${NAMESPACE} ${pod} -- composer "$@"
}

# Main menu
echo "Select an operation:"
echo "1) Update Drupal core"
echo "2) Update all modules"
echo "3) Apply database updates"
echo "4) Clear cache"
echo "5) Update specific module"
echo "6) Run security updates"
echo "7) Backup database"
echo "8) Full update (core + modules + database)"
echo "9) Custom drush command"
echo "0) Exit"
echo ""
read -p "Enter choice [0-9]: " choice

case $choice in
    1)
        echo -e "${YELLOW}Updating Drupal core...${NC}"
        drush_exec pm:security-php
        composer_exec update drupal/core "drupal/core-*" --with-all-dependencies
        drush_exec updatedb -y
        drush_exec cache:rebuild
        echo -e "${GREEN}Drupal core updated${NC}"
        ;;
    2)
        echo -e "${YELLOW}Updating all modules...${NC}"
        drush_exec pm:update --no-core -y
        drush_exec updatedb -y
        drush_exec cache:rebuild
        echo -e "${GREEN}All modules updated${NC}"
        ;;
    3)
        echo -e "${YELLOW}Applying database updates...${NC}"
        drush_exec updatedb -y
        drush_exec cache:rebuild
        echo -e "${GREEN}Database updates applied${NC}"
        ;;
    4)
        echo -e "${YELLOW}Clearing cache...${NC}"
        drush_exec cache:rebuild
        echo -e "${GREEN}Cache cleared${NC}"
        ;;
    5)
        read -p "Enter module name: " module_name
        echo -e "${YELLOW}Updating ${module_name}...${NC}"
        drush_exec pm:update ${module_name} -y
        drush_exec updatedb -y
        drush_exec cache:rebuild
        echo -e "${GREEN}${module_name} updated${NC}"
        ;;
    6)
        echo -e "${YELLOW}Running security updates...${NC}"
        drush_exec pm:security-php
        drush_exec pm:security -y
        drush_exec updatedb -y
        drush_exec cache:rebuild
        echo -e "${GREEN}Security updates applied${NC}"
        ;;
    7)
        echo -e "${YELLOW}Backing up database...${NC}"
        backup_file="backup-$(date +%Y%m%d-%H%M%S).sql"
        drush_exec sql:dump > "${backup_file}"
        echo -e "${GREEN}Database backed up to ${backup_file}${NC}"
        ;;
    8)
        echo -e "${YELLOW}Running full update...${NC}"
        echo -e "${BLUE}Step 1: Backing up database...${NC}"
        drush_exec sql:dump > "backup-before-update-$(date +%Y%m%d-%H%M%S).sql"
        echo -e "${BLUE}Step 2: Putting site in maintenance mode...${NC}"
        drush_exec state:set system.maintenance_mode 1 --input-format=integer
        drush_exec cache:rebuild
        echo -e "${BLUE}Step 3: Updating Drupal core...${NC}"
        composer_exec update drupal/core "drupal/core-*" --with-all-dependencies
        echo -e "${BLUE}Step 4: Updating modules...${NC}"
        drush_exec pm:update --no-core -y
        echo -e "${BLUE}Step 5: Applying database updates...${NC}"
        drush_exec updatedb -y
        echo -e "${BLUE}Step 6: Clearing cache...${NC}"
        drush_exec cache:rebuild
        echo -e "${BLUE}Step 7: Taking site out of maintenance mode...${NC}"
        drush_exec state:set system.maintenance_mode 0 --input-format=integer
        drush_exec cache:rebuild
        echo -e "${GREEN}Full update completed${NC}"
        ;;
    9)
        read -p "Enter drush command: " drush_cmd
        echo -e "${YELLOW}Executing: drush ${drush_cmd}${NC}"
        drush_exec ${drush_cmd}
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

echo ""
echo -e "${GREEN}Operation completed successfully!${NC}"
