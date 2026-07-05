# Runbook: Disk Full / High Disk Usage

## Symptoms
- `monitoring/disk-usage-alert.sh` alert fired
- Services failing to write logs, temp files, or database data
- "No space left on device" errors

## Steps

1. **Identify what's consuming space**
   ```bash
   df -h
   du -sh /* 2>/dev/null | sort -rh | head -20
   ```

2. **Common culprits to check first**
   - `/var/log` — check for runaway logs: `maintenance/log-rotation-check.sh`
   - Docker: `maintenance/docker-cleanup.sh`
   - Old kernels: `dpkg -l | grep linux-image` then `apt-get autoremove`
   - Local backup archives that failed to sync/clean up:
     `backup/prune-old-backups.sh`
   - Database bloat / WAL files (Postgres): check `pg_wal` directory size

3. **Immediate relief (if critical)**
   - Clear old logs: `journalctl --vacuum-time=3d`
   - Run `maintenance/docker-cleanup.sh --deep` if Docker is in use
   - Remove old backup archives past retention:
     `backup/prune-old-backups.sh <dir> <days>`

4. **Root cause**
   - Was logrotate misconfigured for a noisy service?
   - Is a backup job not cleaning up after itself?
   - Did a runaway process fill up disk with temp files?

5. **After resolution**
   - Confirm `monitoring/disk-usage-alert.sh` reports OK
   - Consider lowering the alert threshold if this was a slow leak that
     should've been caught earlier
   - Document the cause in `docs/server-inventory.md`
