# Code Explanation

## Project summary

This Bash project scans log files for error, warning, critical, and failed-login
messages. It prints a readable summary to the terminal, saves a timestamped
report, and keeps an archive of important events.

**Short explanation:** The monitor reads one or more logs, finds lines that may
need attention, summarizes what it found, and records important events so they
are easy to review later.

## Friendly names for project terms

| Project term | Easy name | What it means |
| --- | --- | --- |
| Log file | Activity diary | A text record of what a system or application has done. |
| Important event | Line to review | A log line that matches the monitor's rules; it is not automatically a confirmed problem. |
| Summary report | Scan recap | A dated overview of the scan and its counts. |
| Event archive | First-seen list | Important matching lines, saved with the time they were first recorded. |
| Watch mode | Keep-checking mode | Repeats the scan at a chosen interval. |
| Piped input | Passed-in logs | Log text sent directly from another command. |

## Run it

Scan the sample logs in `logs/`:

```bash
./monitor.sh
```

Scan specific files:

```bash
./monitor.sh logs/system.log logs/auth.log
```

Scan compressed and uncompressed system logs through a pipeline:

```bash
zcat -f /var/log/syslog* | ./monitor.sh
```

Piped input can be combined with file arguments. If neither input nor file
paths are provided, the files in `logs/` are used.

To keep scanning every five seconds:

```bash
./monitor.sh --watch --interval 5 logs/system.log
```

Press `Ctrl+C` to stop watch mode. Use `--help` to see the available options.
Reading protected system logs may require appropriate permissions.

## Optional Bash aliases

For shorter commands, add these lines to `~/.bashrc`. Replace
`/path/to/automated-log-monitor` with the full path to this project:

```bash
alias logscan='/path/to/automated-log-monitor/monitor.sh'
alias logwatch='/path/to/automated-log-monitor/monitor.sh --watch --interval 5'
alias syslogscan='zcat -f /var/log/syslog* | /path/to/automated-log-monitor/monitor.sh'
```

Reload your shell settings with `source ~/.bashrc`, then use:

```bash
logscan                         # Scan the project's sample logs
logwatch                        # Keep scanning every five seconds
syslogscan                      # Scan compressed and uncompressed syslog files
logscan /var/log/auth.log       # Scan a specific file
```

## What happens during a scan

1. The script reads the selected files and/or piped input.
2. It labels each line with its source and removes Windows-style line endings.
3. It counts lines matching the error, warning, critical, and failed-login
   patterns, and ranks common event terms.
4. It displays and saves a summary report, then adds new important events to
   the archive.

The patterns are simple text searches, not a full security or incident
detection system. They may miss unfamiliar messages, and category counts can
overlap when one line matches more than one pattern.

## Main script parts

- `usage()` explains the command-line options.
- The option loop reads `--once`, `--watch`, `--interval`, and file paths.
- `count_matches()` counts lines matching a search pattern.
- `scan_logs()` creates a report and updates the event archive.
- The final `if` runs one scan or repeats the scan in watch mode.

## Output files

- `reports/summary_*.txt` — a timestamped report for each scan.
- `output/important_events.log` — important matching lines with the time they
  were first recorded. Repeated scans do not add an identical event again.

## Requirements

- Linux and Bash
- Standard commands: `grep`, `awk`, `sort`, `uniq`, `wc`, `tr`, and `tee`
- `zcat` for the compressed-log pipeline example
