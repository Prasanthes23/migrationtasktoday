# CI/CD Migration — Local Skills Test

Two Jenkins servers for a DevOps migration exercise: move pipelines, users, and credentials from **legacy** to **target**.

## Quick start

```bash
make up
```

| Server | URL | Login | Role |
|--------|-----|-------|------|
| **Legacy** (ci.velo3d.com) | http://localhost:8081 | `admin` / `legacy-admin` | Pre-loaded pipelines, users, credentials |
| **Target** (Nutanix) | http://localhost:8090* | `admin` / `admin` | Empty destination — candidate builds here |

\* Default in `.env` is port **8090** if 8080 is busy (common on macOS). Change `TARGET_PORT` in `.env` or stop the service on 8080.

First boot takes **2–4 minutes** (plugins install on each server). Watch progress:

```bash
docker compose logs -f
```

## What's pre-loaded on legacy (:8081)

**Users:** `admin`, `team-print`, `team-python`

**Credentials:**
- `legacy-print-api-key`
- `legacy-python-pypi-token`
- `legacy-assure-registry`

**Pipelines:**
- `assure-legacy-ui` — UI-managed assure pipeline (migrate to `repos/assure/Jenkinsfile`)
- `legacy-python/log_tools`
- `legacy-python/producibility-analysis`
- `legacy-python/pyveloprint`
- `legacy-python/bam-powderbed-anomaly-image-segmentation`

**Export manifest:** `legacy-ci/host-data/jenkins-export-manifest.json`

## What's on target (:8080)

- `admin` user only
- `migration-welcome` starter job
- Master executors = 0 (work must run on agents candidate adds)

## Candidate instructions

See **[SKILLS_TEST.md](SKILLS_TEST.md)** for the 5 migration tasks.

## Commands

```bash
make up         # start both Jenkins servers
make candidate  # wipe volumes + fresh start for a new candidate
make verify     # quick health check
make reset      # stop and delete all Jenkins data
make logs       # follow container logs
make down       # stop containers
```

## Prerequisites

- Docker Desktop running
- Ports **8080** and **8081** free
- ~2 GB RAM

## Layout

```
├── docker-compose.yml       # 2 Jenkins servers (stock image, no custom build)
├── jenkins/
│   ├── bootstrap.sh         # installs plugins on first boot
│   └── plugins.txt          # minimal plugin set
├── jenkins-legacy/          # legacy config + seed jobs
├── jenkins-target/          # target config (mostly empty)
├── legacy-ci/host-data/     # migration manifest
├── repos/                   # sample git repos + Jenkinsfile stubs
└── SKILLS_TEST.md           # give this to the candidate
```

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Plugin install fails | `make reset && make up` |
| Jenkins slow on first boot | Normal — wait 3–4 min, check `make logs` |
| Jobs missing on legacy | `make candidate` for clean re-seed |
| Port in use on 8080 | Copy `.env.example` to `.env` and set `TARGET_PORT=8090`, or stop the service using 8080 (`httpd`/Apache is common on macOS) |
