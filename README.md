# dev-toolkit

Small bash helpers for day-to-day ops work.

## Scripts

| Script | Purpose |
|--------|---------|
| `check_port.sh` | Probe whether a TCP port is open |
| `backup_dir.sh` | Tar a directory with a timestamped name |
| `healthcheck.sh` | HTTP health probe with status code |
| `disk_report.sh` | Quick disk usage summary |
| `ssl_check.sh` | Show certificate expiry for a host:port |
| `process_monitor.sh` | Watch a process by name |
| `log_tail.sh` | Tail a systemd unit or log file |
| `open_ports.sh` | List listening TCP/UDP sockets |

## Usage

```bash
chmod +x *.sh
./healthcheck.sh http://127.0.0.1:8080/health
./ssl_check.sh example.com:443
./log_tail.sh unit nginx.service 50
./open_ports.sh
```

Keep scripts boring and dependency-light.
