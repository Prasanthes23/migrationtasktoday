# Legacy CI reference data

This folder holds **reference artifacts** for the migration task.  
The two Jenkins servers are started from the repo root:

```bash
make up
```

| Server | URL |
|--------|-----|
| Legacy | http://localhost:8081 |
| Target | http://localhost:8080 |

## Contents

- `host-data/jenkins-export-manifest.json` — jobs, credentials, triggers to migrate
- `agents/windows-print/` — legacy print agent Dockerfile
- `agents/windows-preprint/` — legacy preprint agent Dockerfile
