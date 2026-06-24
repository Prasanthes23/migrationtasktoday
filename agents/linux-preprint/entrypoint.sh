#!/bin/bash
set -euo pipefail

JENKINS_URL="${JENKINS_URL:-http://jenkins:8080}"
AGENT_NAME="${JENKINS_AGENT_NAME:-linux-agent}"
WORKDIR="${JENKINS_AGENT_WORKDIR:-/home/jenkins/agent}"

wait_for_jenkins() {
  echo "Waiting for Jenkins at ${JENKINS_URL}..."
  for i in $(seq 1 60); do
    if curl -sf "${JENKINS_URL}/login" >/dev/null 2>&1; then
      echo "Jenkins is up."
      return 0
    fi
    sleep 5
  done
  echo "Jenkins did not become ready in time." >&2
  exit 1
}

get_secret() {
  if [ -n "${JENKINS_SECRET:-}" ]; then
    echo "${JENKINS_SECRET}"
    return
  fi
  # Demo fallback: fetch from Jenkins CLI via groovy (requires admin on internal network)
  echo "Set JENKINS_AGENT_SECRET or run scripts/connect-agents.sh after Jenkins starts." >&2
  exit 1
}

wait_for_jenkins
SECRET=$(get_secret)

exec java -jar /usr/share/jenkins/agent.jar \
  -url "${JENKINS_URL}" \
  -secret "${SECRET}" \
  -name "${AGENT_NAME}" \
  -workDir "${WORKDIR}"
