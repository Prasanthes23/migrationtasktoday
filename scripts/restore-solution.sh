#!/usr/bin/env bash
# Restore reference solution (evaluator / post-test reset).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT}"

SOL="${ROOT}/.solution"
if [ ! -d "${SOL}" ]; then
  echo ".solution/ not found — cannot restore" >&2
  exit 1
fi

cp "${SOL}/repos/assure/Jenkinsfile" repos/assure/
cp "${SOL}/repos/log_tools/Jenkinsfile" repos/log_tools/
cp "${SOL}/repos/producibility-analysis/Jenkinsfile" repos/producibility-analysis/
cp "${SOL}/repos/pyveloprint/Jenkinsfile" repos/pyveloprint/
cp "${SOL}/repos/bam-powderbed-anomaly-image-segmentation/Jenkinsfile" repos/bam-powderbed-anomaly-image-segmentation/
cp "${SOL}/agents/windows-consolidated/Dockerfile" agents/windows-consolidated/

if [ -f jenkins/init.groovy.d/02-seed-pipelines.groovy.disabled ]; then
  mv jenkins/init.groovy.d/02-seed-pipelines.groovy.disabled jenkins/init.groovy.d/02-seed-pipelines.groovy
fi

echo "Solution restored. Run: make demo"
