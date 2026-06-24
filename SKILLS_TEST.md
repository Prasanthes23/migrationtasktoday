# DevOps Skills Test — CI Migration (2 Jenkins Servers)

**Time:** 3–4 hours recommended

## Setup

```bash
make up
```

| | Legacy (source) | Target (Nutanix) |
|---|-----------------|------------------|
| URL | http://localhost:8081 | http://localhost:8090* |
| Login | `admin` / `legacy-admin` | `admin` / `admin` |

Explore legacy first — it has sample pipelines, users, and credentials. Target is mostly empty.

\* Target port is **8090** by default (see `.env`). Use 8080 if you free that port and set `TARGET_PORT=8080`.

Migration inventory: `legacy-ci/host-data/jenkins-export-manifest.json`

---

## Tasks

### 1. Migrate CI + data
Move Jenkins configuration and persistent data from legacy → target. Script a backup/restore rehearsal.

### 2. Pipelines, secrets, triggers, agents
On **target** (see `.env` for port, default 8090):
- Migrate credentials (see manifest mapping)
- Recreate all legacy pipelines with matching triggers
- Add build agents so work does not run on the master (master has 0 executors)

### 3. Assure → repo Jenkinsfile
Move `assure-legacy-ui` pipeline logic into `repos/assure/Jenkinsfile`. Avoid Docker-in-Docker on the controller.

### 4. Consolidate Windows agents
Merge `legacy-ci/agents/windows-print/` and `legacy-ci/agents/windows-preprint/` into one agent image with labels `windows print preprint`.

### 5. Python CI
For all 4 repos under `legacy-python/`, add on target:
- **ruff** lint
- **black** format check
- **osv-scanner**
- Run only on **changed `.py` files**

Repos: `log_tools`, `producibility-analysis`, `pyveloprint`, `bam-powderbed-anomaly-image-segmentation`

---

## Submission

Tell the evaluator:
1. What you changed per task
2. Target Jenkins job URLs that prove each piece works
3. Production cutover steps you'd add for real Nutanix

## Reference paths

```
legacy-ci/host-data/jenkins-export-manifest.json
repos/assure/Jenkinsfile.candidate-stub
repos/_shared/python-ci.sh
legacy-ci/agents/windows-print/Dockerfile
legacy-ci/agents/windows-preprint/Dockerfile
```
