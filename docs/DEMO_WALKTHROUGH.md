# Demo Walkthrough — CI/CD Migration to Nutanix

Use this script when presenting the migration plan to stakeholders or interviewers.

**Duration:** ~15 minutes  
**URL:** http://localhost:8080 (`admin` / `admin`)

---

## Before you present

```bash
cd "/Users/mani_shankar/Documents/migration task"
make demo
```

Confirm both agents are online: **Manage Jenkins → Nodes**.

---

## 1. Context (2 min)

**Say:**  
"We're consolidating CI from the legacy `ci.velo3d.com` setup — Jenkins in Docker on a single Linux host with data on disk — onto a Nutanix cluster with fewer, shared agents and repo-owned pipelines."

Show `README.md` mapping table (5 pieces).

---

## 2. Piece 1 — Infrastructure migration (3 min)

**Run:**

```bash
bash scripts/migrate-ci-data.sh
```

**Say:**  
"IT migrates both the container and the Jenkins home directory. In the demo, `ci-jenkins-home` is the Nutanix-backed volume; the script exports a tarball like we'd do for a cutover rehearsal."

**Show:** `docker volume inspect ci-jenkins-home`

---

## 3. Piece 2 — Agents & secrets (3 min)

**Show in Jenkins UI:**

- **Nodes:** `linux-preprint-01`, `windows-print-preprint-01` (small pool)
- **Credentials:** `team-print-api-key`, `team-python-pypi-token`, `assure-registry-creds`

**Run:**

```bash
bash scripts/setup-secrets.sh
```

**Say:**  
"Secrets are per-team, not global. In production Duncan helps propagate from the old store. Non-trivial work runs on agents — master has `numExecutors: 0`."

**Run job:** `migration-status`  
Shows parallel Linux + Windows agent stages.

---

## 4. Piece 3 — Assure Jenkinsfile (3 min)

**Open:** `repos/assure/Jenkinsfile`

**Say:**  
"The assure pipeline used Docker builds configured in the Jenkins UI. Running Docker-in-Docker on the controller was painful, so we moved the pipeline into the assure repo and run builds on Linux agents with the host Docker socket."

**Run job:** `velo3d/assure`  
Point out: build stage uses `dir('/var/jenkins_repos/assure')` and `credentials('assure-registry-creds')`.

---

## 5. Piece 4 — Windows agent consolidation (2 min)

**Open:** `agents/windows-consolidated/Dockerfile`

**Say:**  
"Print and preprint Windows agents had separate Dockerfiles. We merged dependencies into one image and one label set: `windows print preprint`. Jenkins treats them as a single pool."

**Show:** `migration-status` → Windows stage runs `simulate-windows-build.sh`.

---

## 6. Piece 5 — Python CI (2 min)

**Open:** `repos/_shared/python-ci.sh`

**Repos:**

- `velo3d/log_tools`
- `velo3d/producibility-analysis`
- `velo3d/pyveloprint`
- `velo3d/bam-powderbed-anomaly-image-segmentation`

**Say:**  
"On each PR we lint with ruff, check formatting with black, and scan dependencies with osv-scanner — only on changed Python files."

**Run job:** `velo3d/python/log_tools`

**Optional live edit:** Change `repos/log_tools/log_tools/parser.py`, commit in that repo, re-run to show changed-files-only behavior.

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Agents offline | `bash scripts/connect-agents.sh` |
| Jenkins slow to start | `docker compose logs -f jenkins` (first boot installs plugins) |
| Assure Docker build fails | Ensure Docker socket is mounted on `agent-linux` |
| Reset everything | `make down && docker volume rm ci-jenkins-home && make demo` |

---

## Talking points for Q&A

- **Why Nutanix?** Centralized infra, snapshots for Jenkins backups, IT-managed storage.
- **Why Jenkinsfile in repo?** Reviewable, versioned, no Docker-in-Docker on controller.
- **Why one Windows image?** Less maintenance, single queue for print + preprint workloads.
- **Why changed-files-only?** Faster feedback on large Python monorepos.
