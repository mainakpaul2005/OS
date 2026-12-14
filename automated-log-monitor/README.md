# Automated Log Monitoring and Error Detection System

## Introduction

This Bash project scans Linux log files for errors, warnings, critical messages,
and failed-login attempts. It counts matching lines, creates a summary report,
and saves important events in a separate file.

## Requirements

- Linux and Bash
- Standard commands: `grep`, `awk`, `sed`, `sort`, `uniq`, `wc`, and `tr`

## Run

Analyze the sample logs in `logs/`:

```bash
chmod +x monitor.sh
./monitor.sh
```

Analyze specific files:

```bash
./monitor.sh logs/system.log logs/auth.log
```

Repeat the scan every five seconds:

```bash
./monitor.sh --watch --interval 5 logs/system.log logs/auth.log
```

Stop monitoring with `Ctrl+C`. For system logs that require extra permission,
run the script with `sudo` and provide the log file paths.

## Output

- `reports/summary_*.txt` contains the line counts, error/warning/critical
  counts, failed-login events, and frequently occurring terms.
- `output/important_events.log` stores matching log lines with the time they
  were first recorded. Repeated scans do not add the same event again.

## How it works

1. Select the provided log files or use the files in `logs/`.
2. Use `awk` to include each source filename with its log lines.
3. Use `sed` to remove Windows-style carriage returns.
4. Use `grep` to find and count important messages.
5. Use `wc` to count lines and events.
6. Use `sort` and `uniq` to rank common error and warning terms.
7. Write a timestamped report and update the important-events file.

This is a simple educational example. Its text patterns may miss unfamiliar
messages or match text that is not a real incident.
