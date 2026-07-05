#!/usr/bin/env bash
#
# docker-cleanup.sh
# Prunes unused Docker images, containers, volumes, and networks.
#
# Usage:
#   ./docker-cleanup.sh          # safe prune (dangling only)
#   ./docker-cleanup.sh --deep   # aggressive prune (all unused images/volumes)

set -euo pipefail

if ! command -v docker &>/dev/null; then
    echo "[ERROR] Docker is not installed on this host."
    exit 1
fi

MODE="${1:-safe}"

echo "[INFO] Docker disk usage before cleanup:"
docker system df

echo "[INFO] Removing stopped containers..."
docker container prune -f

echo "[INFO] Removing dangling images..."
docker image prune -f

echo "[INFO] Removing unused networks..."
docker network prune -f

if [[ "$MODE" == "--deep" ]]; then
    echo "[WARN] Deep clean requested — removing ALL unused images and volumes."
    docker image prune -a -f
    docker volume prune -f
fi

echo "[INFO] Docker disk usage after cleanup:"
docker system df
