#!/bin/bash
set -euo pipefail

IMAGE="topnuch/netflix:latest"
CONTAINER_NAME="netflix"

docker pull "$IMAGE"

# Remove an existing container if one remains.
if docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
    docker rm -f "$CONTAINER_NAME"
fi

docker run -d \
    --name "$CONTAINER_NAME" \
    --restart unless-stopped \
    -p 8080:80 \
    "$IMAGE"
