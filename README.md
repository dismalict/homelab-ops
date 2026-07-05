# homelab-ops

Central repository for monitoring, backup, maintenance, provisioning, and
security scripts used to manage servers and VMs across my network.

## Layout

| Folder          | Purpose                                                        |
|-----------------|-----------------------------------------------------------------|
| `inventory/`    | Host list and environment config templates                     |
| `monitoring/`   | Health checks: disk, uptime, certs, logs                        |
| `backup/`       | Config/database backups, off-site sync, restore verification    |
| `maintenance/`  | Updates, Docker cleanup, log rotation, reboots                  |
| `provisioning/` | New VM bootstrap, user setup, SSH hardening                     |
| `security/`     | Port audits, fail2ban reports, SSH key audits                   |
| `dashboards/`   | Grafana/Prometheus configs (optional)                           |
| `docs/`         | Server inventory notes and incident runbooks                    |

## Getting started

1. Copy `inventory/secrets.env.example` to `inventory/secrets.env` and fill
   in real values. **Never commit `secrets.env`** — it's already in
   `.gitignore`.
2. Edit `inventory/hosts.yml` with your actual servers/VMs.
3. Make scripts executable:
   ```bash
   chmod +x monitoring/*.sh backup/*.sh maintenance/*.sh provisioning/*.sh security/*.sh networking/*.sh
   ```
4. Wire up cron jobs from `monitoring/cron/monitoring-crontab` (or use
   systemd timers if you prefer).

## Conventions

- Shell scripts use `#!/usr/bin/env bash` and `set -euo pipefail`.
- Python scripts target Python 3.9+, no exotic dependencies unless noted
  in a `requirements.txt` next to the script.
- Every script prints clear success/failure output and uses a non-zero
  exit code on failure, so they play nicely with cron + alerting.
- Secrets/config never live in scripts — read them from `inventory/`
  or environment variables.

## Notes / Runbooks

See `docs/runbooks/` for step-by-step incident response notes
(server down, disk full, etc.) that pair with these scripts.
