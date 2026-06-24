#!/usr/bin/env bash
# Demo: per-team secrets propagation (coordinate with Duncan in production).
set -euo pipefail

JENKINS_URL="${JENKINS_URL:-http://localhost:8080}"
USER="${JENKINS_USER:-admin}"
PASS="${JENKINS_PASS:-admin}"

echo "=== Piece 2: Granular per-team secrets ==="
echo "Jenkins URL: ${JENKINS_URL}"
echo ""

curl -sf -u "${USER}:${PASS}" "${JENKINS_URL}/login" >/dev/null || {
  echo "Jenkins not reachable. Start with: docker compose up -d jenkins" >&2
  exit 1
}

echo "Configured demo credentials (see jenkins/casc.yaml):"
echo "  - team-print-api-key        (print / Windows team)"
echo "  - team-python-pypi-token    (Python repos)"
echo "  - assure-registry-creds     (assure Docker registry)"
echo ""
echo "Production steps:"
echo "  1. Export secrets from legacy Jenkins credential store"
echo "  2. Map each secret to team folder RBAC in Nutanix Jenkins"
echo "  3. Rotate any secrets exposed during migration"
echo ""
echo "View in UI: ${JENKINS_URL}/manage/credentials/"
