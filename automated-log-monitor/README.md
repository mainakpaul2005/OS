# Automated Log Monitor

A Bash utility that searches logs for errors, warnings, critical messages, and
failed-login indicators. It prints a summary, saves a timestamped report, and
archives important event lines.

## Use

Scan the sample logs in `logs/`:

```bash
./monitor.sh
```

Scan specific files:

```bash
./monitor.sh logs/system.log logs/auth.log
```

Scan compressed and uncompressed system logs from a pipeline:

```bash
zcat -f /var/log/syslog* | ./monitor.sh
```

Piped input can be combined with file arguments. If no input or files are
provided, files in `logs/` are scanned.

Repeat a scan every five seconds; press `Ctrl+C` to stop:

```bash
./monitor.sh --watch --interval 5 logs/system.log
```

Use `./monitor.sh --help` for the available options. Reading protected system
logs may require appropriate permissions.

## Optional aliases

Add these lines to `~/.bashrc`, replacing the project path:

```bash
alias logscan='/path/to/automated-log-monitor/monitor.sh'
alias logwatch='/path/to/automated-log-monitor/monitor.sh --watch --interval 5'
alias syslogscan='zcat -f /var/log/syslog* | /path/to/automated-log-monitor/monitor.sh'
```

Reload the aliases with `source ~/.bashrc`, then use:

```bash
logscan
logwatch
syslogscan
logscan /var/log/auth.log
```

## Output

- `reports/summary_*.txt` — one timestamped report per scan.
- `output/important_events.log` — important matching lines, recorded once.

See [CODE_EXPLANATION.md](./CODE_EXPLANATION.md) for a brief description of
the script's processing steps.

## Requirements

- Linux and Bash
- Standard commands: `awk`, `cat`, `date`, `grep`, `mkdir`, `mktemp`, `rm`,
  `sleep`, `sort`, `tee`, `touch`, `tr`, `uniq`, and `wc`
- `zcat` for the compressed-log pipeline example
