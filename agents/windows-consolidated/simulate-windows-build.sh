#!/bin/bash
# Simulates a Windows print/preprint build step in the demo environment.
echo "=== Consolidated Windows Agent (print + preprint) ==="
echo "Platform: ${SIMULATED_OS:-Windows Server 2022}"
echo "Running preprint validation..."
sleep 1
echo "Running print driver check..."
sleep 1
echo "Build artifact: demo-output.zip"
zip -q /tmp/demo-output.zip -j /dev/null 2>/dev/null || echo "(zip stub — no real artifacts in demo)"
echo "=== Windows build simulation complete ==="
