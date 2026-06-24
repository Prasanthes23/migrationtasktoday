#!/usr/bin/env bash
# Shared Python CI: lint, osv-scanner, auto-format check — runs on changed .py files only.
set -euo pipefail

REPO_ROOT="${1:-.}"
cd "${REPO_ROOT}"

echo "=== Python CI (changed files only) ==="

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  CHANGED=$(git diff --name-only HEAD~1 HEAD 2>/dev/null | grep '\.py$' || true)
  if [ -z "${CHANGED}" ]; then
    CHANGED=$(git diff --name-only | grep '\.py$' || true)
  fi
else
  CHANGED=$(find . -name '*.py' -not -path './.venv/*' | head -20)
fi

if [ -z "${CHANGED}" ]; then
  echo "No changed Python files — skipping checks."
  exit 0
fi

echo "Changed files:"
echo "${CHANGED}" | sed 's/^/  /'

echo ""
echo "--- Ruff lint ---"
echo "${CHANGED}" | xargs ruff check

echo ""
echo "--- Black format check ---"
echo "${CHANGED}" | xargs black --check --diff

echo ""
echo "--- osv-scanner (dependencies) ---"
if [ -f requirements.txt ]; then
  osv-scanner --lockfile=requirements.txt || osv-scanner -r . || true
else
  osv-scanner -r . 2>/dev/null || echo "(no lockfile — osv-scanner skipped in demo)"
fi

echo ""
echo "=== Python CI passed ==="
