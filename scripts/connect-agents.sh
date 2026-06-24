#!/usr/bin/env bash
# Connect inbound agents after Jenkins seeds nodes (Piece 2: small agent pool).
set -euo pipefail

JENKINS_URL="${JENKINS_URL:-http://65.2.132.119:8080}"
USER="${JENKINS_USER:-admin}"
PASS="${JENKINS_PASS:-admin}"

fetch_secret() {
  local node="$1"
  local jnlp
  jnlp=$(curl -sf -u "${USER}:${PASS}" "${JENKINS_URL}/computer/${node}/jenkins-agent.jnlp")
  echo "${jnlp}" | grep -o '<argument>[^<]*</argument>' | head -1 | sed 's/<[^>]*>//g'
}

wait_for_node() {
  local node="$1"
  for _ in $(seq 1 30); do
    if curl -sf -u "${USER}:${PASS}" "${JENKINS_URL}/computer/${node}/api/json" >/dev/null 2>&1; then
      return 0
    fi
    sleep 3
  done
  echo "Node ${node} not found in Jenkins" >&2
  exit 1
}

echo "Fetching agent secrets from Jenkins..."
wait_for_node "linux-preprint-01"
wait_for_node "windows-print-preprint-01"

LINUX_SECRET=$(fetch_secret "linux-preprint-01")
WIN_SECRET=$(fetch_secret "windows-print-preprint-01")

if [ -z "${LINUX_SECRET}" ] || [ -z "${WIN_SECRET}" ]; then
  echo "Could not parse agent secrets. Open Jenkins → Manage Nodes and connect manually." >&2
  exit 1
fi

export JENKINS_AGENT_SECRET="${LINUX_SECRET}"
docker compose up -d agent-linux

JENKINS_AGENT_SECRET="${WIN_SECRET}" docker compose up -d agent-windows

echo ""
echo "Agents starting. Verify: ${JENKINS_URL}/computer/"
