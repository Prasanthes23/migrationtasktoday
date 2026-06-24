# Host data on legacy Linux box (mounted into legacy Jenkins container)

This directory simulates Jenkins-related data stored on the **host filesystem**
outside the container — the kind of data IT must copy during Nutanix migration.

## Contents

| File | Purpose |
|------|---------|
| `jenkins-export-manifest.json` | Inventory of jobs, credentials IDs, and triggers to migrate |
| `build-history-snapshot.txt` | Sample build metadata (for migration rehearsal) |

## Candidate task (Piece 1)

1. Export `ci-legacy-jenkins-home` Docker volume to a tarball
2. Restore or reconcile into `ci-jenkins-home` on the Nutanix cluster (port 8080)
3. Verify Jenkins on **http://localhost:8080** retains migrated configuration

Use `scripts/migrate-ci-data.sh` as a starting point — adapt it for the legacy → Nutanix cutover.
