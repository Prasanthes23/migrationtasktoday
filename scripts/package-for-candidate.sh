#!/usr/bin/env bash
# Create a zip archive for candidates (excludes evaluator-only files).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${ROOT}/ci-migration-skills-test.zip"

cd "${ROOT}/.."
DIR_NAME="$(basename "${ROOT}")"

zip -r "${OUT}" "${DIR_NAME}" \
  -x "${DIR_NAME}/.solution/*" \
  -x "${DIR_NAME}/.migration-backup/*" \
  -x "${DIR_NAME}/.git/*" \
  -x "${DIR_NAME}/ci-migration-skills-test.zip" \
  -x "${DIR_NAME}/docs/EVALUATOR_GUIDE.md"

echo "Package created: ${OUT}"
echo "Excluded: .solution/, EVALUATOR_GUIDE.md, .migration-backup/"
echo ""
echo "Before handing to candidate, run: bash scripts/prepare-candidate-env.sh"
