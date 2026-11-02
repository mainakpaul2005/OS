# Automated Log Monitoring and Error Detection System

## 1. Introduction
A Bash shell-script application that analyzes Linux log files, detects errors, warnings, critical events, and failed-login indicators, counts occurrences, creates timestamped reports, and maintains an archive of important events.

## 2. Features
- One-time analysis (`--once`)
- Repeated monitoring (`--watch`)
- Configurable monitoring interval
- Multiple input log files
- Summary counts and frequent-term analysis
- Separate important-event archive
- Sample logs for safe demonstration
- Warnings for unreadable or missing log paths

## 3. Requirements
- Linux
- Bash
- Standard utilities: `grep`, `awk`, `sed`, `sort`, `uniq`, `wc`, `find`, `tr`, `date`
- Read access to the log files being analyzed

No packages or external dependencies are required on most Linux distributions.

## 4. Project structure
```text
automated-log-monitor/
├── monitor.sh
├── README.md
├── logs/
│   ├── system.log
│   └── auth.log
├── reports/
│   └── summary_YYYYMMDD_HHMMSS.txt
└── output/
    └── important_events.log
```

## 5. Installation
```bash
cd automated-log-monitor
chmod +x monitor.sh
```

## 6. Run the project
Analyze the included sample logs:
```bash
./monitor.sh --once
```

Analyze specific logs:
```bash
./monitor.sh --once logs/system.log logs/auth.log
```

Monitor by repeating the scan every 5 seconds:
```bash
./monitor.sh --watch --interval 5 logs/system.log logs/auth.log
```
Stop watch mode with `Ctrl+C`.

For real system logs, use paths available on your distribution. Debian/Ubuntu commonly use `/var/log/auth.log` and `/var/log/syslog`; Fedora/RHEL commonly use `/var/log/secure` and `/var/log/messages`. Some systems use systemd journal instead of writing these files. Use `sudo` only when necessary to grant access to protected logs:
```bash
sudo ./monitor.sh --once /var/log/auth.log /var/log/syslog
```

## 7. Output
- `reports/summary_*.txt`: a report for each scan, including totals, frequent terms, failed-login indicators, and important event matches.
- `output/important_events.log`: an archive of unique important event lines, timestamped when first recorded.

The archive avoids duplicate copies of the same source-prefixed log line during repeated scans. If a log line is rotated or identical lines recur later, identical text may be archived only once; this is a simple educational implementation, not a forensic-grade event store.

## 8. Concepts used
| Command | Purpose |
|---|---|
| `grep -E/-i/-c` | Match patterns, ignore case, count matching lines |
| `awk` | Prefix records with source file and format counts |
| `sed` | Normalize carriage returns |
| `sort` | Order terms by frequency |
| `uniq -c` | Count repeated terms |
| `wc -l` | Count log lines and event matches |
| `tr` | Normalize case |
| Bash arrays/functions | Manage files and reusable analysis |
| `mktemp` | Create temporary working files safely |

## 9. Algorithm
1. Read mode, interval, and log file paths.
2. If no paths are given, use files in `logs/`.
3. Validate that each path is a readable regular file.
4. Combine log records while preserving their source filenames.
5. Normalize line endings.
6. Search patterns for errors, warnings, critical events, and failed logins.
7. Count records and rank common terms.
8. Generate a timestamped report.
9. Append previously unseen important events to the archive.
10. Repeat after the configured interval if watch mode is enabled.

## 10. Limitations
- Pattern matching is rule-based; it can miss unfamiliar messages or flag benign text.
- Counts are matching **lines**, not necessarily unique incidents.
- Watch mode rescans the selected files rather than following file descriptors in real time.
- The event archive deduplicates identical source-prefixed lines, so repeated identical events may not each appear.
- Journald-only systems may require `journalctl` output to be saved to a file first.
- This is an academic project, not a replacement for SIEM tools or production alerting.

## 11. Suggested improvements
- Add email alerts for critical events.
- Add date-range filters and IP address extraction.
- Parse `journalctl` output.
- Add log rotation handling and a persistent cursor.
- Export reports as CSV/HTML.
- Add configurable patterns in a separate configuration file.
