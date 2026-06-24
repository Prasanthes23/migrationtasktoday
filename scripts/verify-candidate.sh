#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ -f "${ROOT}/.env" ]; then set -a; source "${ROOT}/.env"; set +a; fi
TARGET_PORT="${TARGET_PORT:-8080}"

echo "=== Skills test quick check ==="
curl -sf http://localhost:8081/login >/dev/null && echo "[OK] Legacy Jenkins :8081" || echo "[--] Legacy Jenkins :8081"
curl -sf "http://localhost:${TARGET_PORT}/login" >/dev/null && echo "[OK] Target Jenkins :${TARGET_PORT}" || echo "[--] Target Jenkins :${TARGET_PORT}"

echo ""
echo "Legacy should have: assure-legacy-ui, legacy-python/* jobs, 3 credentials"
echo "Target should have: migration-welcome only, admin user"
echo "Candidate tasks: SKILLS_TEST.md"
