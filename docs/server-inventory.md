# Server Inventory Notes

This is a human-readable companion to `inventory/hosts.yml`. Use it for
context that doesn't fit neatly into YAML: purpose, dependencies, and
quirks of each host.

## proxmox-host01
- Bare-metal hypervisor, hosts all VMs below.
- IPMI/iDRAC access: [note IP/creds location, not the creds themselves]
- Backup: config backed up via `backup-configs.sh`.

## vm-webserver01
- Runs nginx reverse proxy + static sites.
- Depends on: vm-db01 (for app data), Let's Encrypt certs.
- Cert renewal: certbot timer, checked via `monitoring/cert-expiry-check.sh`.

## vm-db01
- PostgreSQL primary instance.
- Backed up nightly via `backup/backup-databases.sh`.
- Restore procedure: see `docs/runbooks/`.

## vm-monitoring01
- Runs Prometheus + Grafana (see `dashboards/`).
- Single point of failure for alerting — monitor this host's uptime from
  an external service too (e.g. UptimeRobot) since it can't monitor itself.

## nas01
- Backup target for all `backup/*.sh` scripts.
- TrueNAS, RAID-Z2, weekly SMART tests scheduled in TrueNAS UI.

---
Add a new section per host/VM as your network grows. Keep this in sync
with `inventory/hosts.yml`.
