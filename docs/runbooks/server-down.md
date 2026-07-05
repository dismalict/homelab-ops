# Runbook: Server / VM Down

## Symptoms
- `monitoring/service-uptime-check.py` reports a host as DOWN
- Can't SSH into the host
- Services depending on it are failing

## Steps

1. **Confirm from a second vantage point**
   - Ping the host: `ping <ip>`
   - Check from another device on the network (rule out local network issue)

2. **Check the hypervisor (if a VM)**
   - Log into `proxmox-host01` (or equivalent)
   - Confirm the VM is running; check for resource exhaustion (CPU/RAM/disk)
   - Check VM console output for kernel panics/boot failures

3. **Check power/hardware (if bare metal)**
   - IPMI/iDRAC remote console
   - Physical check if on-site

4. **If the host is up but unreachable**
   - Check firewall rules: `security/open-ports-audit.sh`
   - Check network config / DHCP lease
   - Review recent changes (did a `firewall-rules-sync.sh` run recently?)

5. **If the host won't boot**
   - Check disk health (SMART) on the underlying storage
   - Boot into rescue mode / recovery console
   - Restore from latest backup if needed (see `backup/` scripts and this
     runbook's companion restore notes)

6. **After recovery**
   - Confirm all dependent services are back (`monitoring/service-uptime-check.py`)
   - Note the incident and root cause in `docs/server-inventory.md` or a
     dedicated incident log
   - Consider whether a monitoring gap let this go undetected too long
