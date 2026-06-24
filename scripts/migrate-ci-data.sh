#!/usr/bin/env bash
# Simulates migrating CI data from legacy host (ci.velo3d.com) to Nutanix cluster volume.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BACKUP_DIR="${ROOT}/.migration-backup"
VOLUME_NAME="ci-jenkins-home"

echo "=== Piece 1: CI migration to Nutanix cluster ==="
echo "Legacy: Docker container on Linux host + data on host disk"
echo "Target: Jenkins on Nutanix with persistent volume (ci-jenkins-home)"
echo ""

mkdir -p "${BACKUP_DIR}"

if docker volume inspect "${VOLUME_NAME}" >/dev/null 2>&1; then
  echo "Exporting existing Jenkins home volume..."
  docker run --rm \
    -v "${VOLUME_NAME}:/source:ro" \
    -v "${BACKUP_DIR}:/backup" \
    alpine tar czf /backup/jenkins-home-$(date +%Y%m%d-%H%M%S).tar.gz -C /source .
  echo "Backup saved under ${BACKUP_DIR}/"
else
  echo "No existing volume — first-time Nutanix deployment (fresh jenkins_home)."
fi

echo ""
echo "Migration checklist:"
echo "  [x] Container image defined (jenkins/Dockerfile)"
echo "  [x] Persistent data volume (docker-compose: jenkins_home)"
echo "  [ ] Coordinate with IT for Nutanix storage class (production)"
echo "  [ ] DNS cutover ci.velo3d.com → Nutanix ingress (production)"
echo ""
echo "Run: docker compose up -d jenkins"
