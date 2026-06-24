#!/usr/bin/env bash
# Starts both Jenkins servers (legacy-ci is now part of root docker-compose).
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/setup-demo.sh
