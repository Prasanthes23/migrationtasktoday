#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT}"

if [ -f .env ]; then set -a; source .env; set +a; fi
TARGET_PORT="${TARGET_PORT:-8080}"

chmod +x jenkins/bootstrap.sh scripts/*.sh 2>/dev/null || true

echo "=== Starting 2 Jenkins servers ==="
echo "  Legacy (source):  http://localhost:8081  admin / legacy-admin"
echo "  Target (Nutanix): http://localhost:${TARGET_PORT}  admin / admin"
echo ""
echo "First boot installs plugins (~2-3 min each). Watch: docker compose logs -f"
echo ""

docker compose up -d

echo ""
echo "Waiting for Jenkins servers..."
for port in 8081 "${TARGET_PORT}"; do
  for i in $(seq 1 60); do
    if curl -sf "http://localhost:${port}/login" >/dev/null 2>&1; then
      echo "  Port ${port}: ready"
      break
    fi
    sleep 5
    if [ "$i" -eq 60 ]; then
      echo "  Port ${port}: not ready yet — check docker compose logs" >&2
    fi
  done
done

echo ""
echo "=== Ready ==="
echo "  Candidate brief: SKILLS_TEST.md"
echo "  Legacy jobs:     assure-legacy-ui, legacy-python/*"
echo "  Target jobs:     migration-welcome (starter only)"
