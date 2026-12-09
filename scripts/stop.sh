#!/bin/bash
set -euo pipefail

CONTAINER_NAME="netflix"

if docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
    docker stop "$CONTAINER_NAME"
    docker rm "$CONTAINER_NAME"
else
    echo "Container $CONTAINER_NAME does not exist; nothing to stop."
fi
