#!/bin/bash

# Ensure the script halts if any command fails (e.g., stopping a Docker
# container) to prevent data corruption.
set -e

# Update Ubuntu packages.
(apt update && apt upgrade -y)

# Pull and update all Docker containers with minimal downtime.
(cd immich/ && docker compose pull && docker compose up -d)
(cd lab/ && docker compose pull && docker compose up -d)
(cd memos/ && docker compose pull && docker compose up -d)

# Clean up unused images, cache, and volumes.
docker system prune -a -f

# Report completion.
echo "Success!"
