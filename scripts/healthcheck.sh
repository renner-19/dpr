#!/bin/bash
# Health check script for Drupal container

# Check if Apache is running
if ! pgrep -x apache2 > /dev/null; then
    echo "Apache is not running"
    exit 1
fi

# Check if the web root is accessible
if [ ! -d "/var/www/html/web" ]; then
    echo "Web root not found"
    exit 1
fi

# Try to access the site
response=$(curl -s -o /dev/null -w "%{http_code}" http://localhost/)
if [ "$response" != "200" ] && [ "$response" != "302" ] && [ "$response" != "301" ]; then
    echo "HTTP check failed with status: $response"
    exit 1
fi

exit 0
