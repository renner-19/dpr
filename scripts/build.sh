#!/bin/bash
# Build script for Drupal Docker image

set -e

# Configuration
REGISTRY="${DOCKER_REGISTRY:-your-registry}"
IMAGE_NAME="${IMAGE_NAME:-drupal}"
TAG="${TAG:-latest}"
FULL_IMAGE="${REGISTRY}/${IMAGE_NAME}:${TAG}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Building Drupal Docker image...${NC}"
echo "Registry: ${REGISTRY}"
echo "Image: ${IMAGE_NAME}"
echo "Tag: ${TAG}"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}Error: Docker is not installed${NC}"
    exit 1
fi

# Build the image
echo -e "${YELLOW}Building image: ${FULL_IMAGE}${NC}"
docker build -t "${FULL_IMAGE}" .

# Tag as latest if not already
if [ "${TAG}" != "latest" ]; then
    echo -e "${YELLOW}Tagging as latest...${NC}"
    docker tag "${FULL_IMAGE}" "${REGISTRY}/${IMAGE_NAME}:latest"
fi

# Show image info
echo ""
echo -e "${GREEN}Image built successfully!${NC}"
docker images | grep "${IMAGE_NAME}" | head -5

# Push to registry (optional, requires PUSH=true)
if [ "${PUSH}" = "true" ]; then
    echo ""
    echo -e "${YELLOW}Pushing image to registry...${NC}"
    docker push "${FULL_IMAGE}"
    if [ "${TAG}" != "latest" ]; then
        docker push "${REGISTRY}/${IMAGE_NAME}:latest"
    fi
    echo -e "${GREEN}Image pushed successfully!${NC}"
fi

echo ""
echo -e "${GREEN}Build complete!${NC}"
echo "To push the image, run: PUSH=true ./scripts/build.sh"
echo "Or manually: docker push ${FULL_IMAGE}"
