# Evaluator Guide — CI/CD Migration Skills Test

This document is for the person **administering** the test. Do not include it in the candidate package (`scripts/package-for-candidate.sh` excludes it).

## Overview

| Mode | Command | Purpose |
|------|---------|---------|
| Reference solution | `make demo` | Verify environment works end-to-end |
| Candidate start | `make candidate` | Reset to broken/incomplete state |
| Verify submission | `make verify` | Automated grading checks |
| Package for candidate | `make package` | Zip without `.solution/` |

**Recommended time:** 3–4 hours  
**Prerequisites:** Docker Desktop, ports 8080 + 8081 free, ~4 GB RAM

---

## Before the interview

1. Validate the reference solution:

```bash
cd "/Users/mani_shankar/Documents/migration task"
make demo
```

2. Confirm:
   - http://localhost:8080 — `migration-status`, `velo3d/assure`, `velo3d/python/log_tools` all pass
   - http://localhost:8081 — legacy jobs visible

3. Reset for candidate:

```bash
make candidate
# or: bash scripts/prepare-candidate-env.sh
```

4. Optionally create distributable zip:

```bash
make package
```

Hand the candidate `SKILLS_TEST.md` and the project folder (or zip).

---

## What the candidate receives (starting state)

| Item | State |
|------|-------|
| Target Jenkins (8080) | Running, agents **not** connected, pipelines **not** seeded |
| Legacy Jenkins (8081) | Running with UI-managed assure job + legacy Python jobs |
| `repos/*/Jenkinsfile` | Stubs with `error 'Implement...'` |
| `agents/windows-consolidated/Dockerfile` | Incomplete stub (missing merged deps) |
| `repos/_shared/python-ci.sh` | Present (candidate may extend) |
| `.solution/` | **Excluded** from candidate package |

---

## Grading rubric

### Piece 1 — CI migration (15%)

| Score | Criteria |
|-------|----------|
| Full | Volume backup/restore scripted or documented; `ci-jenkins-home` in use |
| Partial | Understands migration concept but incomplete automation |
| None | No persistent volume strategy |

### Piece 2 — Pipelines, secrets, agents (25%)

| Score | Criteria |
|-------|----------|
| Full | Both agents online, per-team secrets, all 5+ jobs created, master executors = 0 |
| Partial | Agents or secrets work; missing triggers or folder structure |
| None | Work still runs on master only |

### Piece 3 — Assure Jenkinsfile (20%)

| Score | Criteria |
|-------|----------|
| Full | Repo Jenkinsfile, Docker on Linux agent, credentials, green build |
| Partial | Jenkinsfile exists but DinD on master or build fails |
| None | Still relies on legacy UI job |

### Piece 4 — Windows consolidation (15%)

| Score | Criteria |
|-------|----------|
| Full | Single image with print + preprint tools, unified labels |
| Partial | Image works but missing tools or wrong labels |
| None | Still two separate agent images |

### Piece 5 — Python CI (25%)

| Score | Criteria |
|-------|----------|
| Full | All 4 repos, changed-files-only, ruff + black + osv-scanner |
| Partial | Some repos or missing changed-files optimization |
| None | No lint/scan/format gates |

---

## Automated verification

```bash
bash scripts/verify-candidate.sh
```

Manual checks after automation passes:
1. Build `velo3d/assure` — watch agent assignment (must be `linux-preprint-01`)
2. Build `velo3d/python/log_tools` — confirm ruff/black/osv output
3. Edit `repos/log_tools/log_tools/parser.py` with bad formatting — pipeline should fail

---

## Reset after interview

```bash
bash scripts/restore-solution.sh
make demo
```

To fully wipe Jenkins data:

```bash
make down
docker volume rm ci-jenkins-home ci-legacy-jenkins-home 2>/dev/null || true
```

---

## Reference solution location

Complete implementations are in `.solution/`:

- `repos/*/Jenkinsfile`
- `agents/windows-consolidated/Dockerfile`
- `jenkins/init.groovy.d/02-seed-pipelines.groovy`
- `python-ci.sh`

---

## Common candidate pitfalls

1. **DinD on master** — assure build runs on controller instead of Linux agent
2. **Forgetting agent connection** — `connect-agents.sh` must run after Jenkins seeds nodes
3. **Scanning all files** — Python CI should filter to changed `.py` only
4. **Wrong credential IDs** — must match `jenkins-export-manifest.json` mapping
5. **Legacy port confusion** — 8081 = source, 8080 = target

---

## Discussion questions (optional, post-test)

- How would you do blue/green cutover for `ci.velo3d.com` DNS?
- How would Nutanix snapshots change your Jenkins backup strategy?
- How would you enforce per-team secret RBAC in production?
