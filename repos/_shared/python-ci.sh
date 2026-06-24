#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="${1:-.}"
cd "${REPO_ROOT}"

echo "=== Python CI (safe Jenkins version) ==="

# Detect changed files safely
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then

  CHANGED=$(git diff --name-only --diff-filter=ACMRT origin/main...HEAD 2>/dev/null || true)

  if [ -z "${CHANGED}" ]; then
    CHANGED=$(git diff --name-only 2>/dev/null || true)
  fi

else
  CHANGED=$(find . -name '*.py' -not -path './.venv/*')
fi

if [ -z "${CHANGED}" ]; then
  echo "No changes detected — skipping CI."
  exit 0
fi

echo "Changed files:"
echo "${CHANGED}"

# Filter ONLY python files (IMPORTANT FIX)
#PY_FILES=$(echo "${CHANGED}" | tr ' ' '\n' | grep '\.py$' || true)
PY_FILES=$(echo "${CHANGED}" | tr '\n' '\n' | grep '\.py$' || true)
echo ""
echo "--- Ruff ---"
if [ -n "${PY_FILES}" ]; then
  echo "${PY_FILES}" | xargs -r ruff check --config repos/_shared/ruff.toml
else
  echo "No Python files for Ruff"
fi

echo ""
echo "--- Black ---"
if [ -n "${PY_FILES}" ]; then
  echo "${PY_FILES}" | xargs -r black --check --diff
else
  echo "No Python files for Black"
fi

echo ""
echo "--- OSV Scanner ---"
if [ -f requirements.txt ]; then
  osv-scanner -r .
else
  echo "No requirements.txt found — skipping dependency scan"
fi

echo ""
echo "=== Python CI PASSED ==="
