#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT}"

echo "=== Resetting skills-test environment ==="
docker compose down

echo "Removing Jenkins volumes for clean start..."
docker volume rm ci-jenkins-home ci-legacy-jenkins-home 2>/dev/null || true

bash scripts/setup-demo.sh
