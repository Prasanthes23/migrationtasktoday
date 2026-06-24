#!/bin/bash
set -euo pipefail

JENKINS_URL="${JENKINS_URL:-http://jenkins:8080}"
AGENT_NAME="${JENKINS_AGENT_NAME:-windows-agent}"
WORKDIR="${JENKINS_AGENT_WORKDIR:-/home/jenkins/agent}"

wait_for_jenkins() {
  for i in $(seq 1 60); do
    curl -sf "${JENKINS_URL}/login" >/dev/null 2>&1 && return 0
    sleep 5
  done
  exit 1
}

wait_for_jenkins

if [ -z "${JENKINS_SECRET:-}" ]; then
  echo "Set JENKINS_AGENT_SECRET or run scripts/connect-agents.sh" >&2
  exit 1
fi

exec java -jar /usr/share/jenkins/agent.jar \
  -url "${JENKINS_URL}" \
  -secret "${JENKINS_SECRET}" \
  -name "${AGENT_NAME}" \
  -workDir "${WORKDIR}"
