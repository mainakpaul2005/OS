# Code Explanation

## Project overview

`monitor.sh` is a Bash program that reads one or more Linux log files and looks
for lines that may describe errors, warnings, critical events, or failed login
attempts. It creates a summary report and keeps a separate archive of important
matching lines.

## 1. Shell setup and project paths

```bash
set -u
APP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
```

`set -u` makes Bash report an error if the script uses a variable that has not
been set. `BASH_SOURCE[0]` identifies the script itself, so `APP_DIR` is set to
the project folder even when the script is launched from a different directory.
The next variables point to the log, report, and output folders.

## 2. Command-line options

The script reads its arguments with a `while` loop and `case` statement:

- `--once` analyzes the selected files one time. This is the default.
- `--watch` repeats the analysis.
- `--interval N` sets the number of seconds between watch scans. The default is
  five seconds.
- `--help` or `-h` prints a short usage message.
- Any other argument is treated as a log file path.

The interval is checked to make sure it is a positive whole number. Unknown
options and invalid intervals produce an error instead of starting the scan.

## 3. Choosing and checking log files

The script creates the output folders if needed and creates the event archive
file. If no file paths are provided, it selects regular files from the
project's `logs/` folder. It checks each selected path and skips files that
cannot be read. If there are no usable files, it prints an error and exits.

The `LOG_FILES` Bash array holds the paths. Arrays let the script pass multiple
file names safely, including names containing spaces.

## 4. Search patterns

Four variables hold the text patterns used by `grep`:

- `ERROR_PATTERN` matches errors, exceptions, and segmentation faults.
- `WARNING_PATTERN` matches `warn` and `warning`.
- `CRITICAL_PATTERN` matches critical, emergency, alert, and kernel-panic
  messages.
- `LOGIN_PATTERN` matches common failed-login messages.

`IMPORTANT_PATTERN` combines these patterns. The combined pattern is used to
collect all important lines for the report and archive. Matching is
case-insensitive, so for example `ERROR` and `error` are both recognized.

These are text searches rather than a full understanding of each log entry.
Therefore, a matching line is an indicator and not proof that an incident
occurred.

## 5. The `scan_logs` function

The `scan_logs` function performs one analysis:

1. It creates a timestamped report filename.
2. `awk` reads the selected files and prefixes each line with its source
   filename. This helps identify which log produced an event.
3. `sed` removes carriage-return characters that can occur in Windows-style
   line endings.
4. `wc -l` counts the total number of lines.
5. `grep -Eic` counts the lines matching each error, warning, critical, and
   failed-login pattern. The `-i` flag ignores case, `-c` counts matches, and
   `-E` enables extended regular expressions.
6. Another `grep` writes all important matching lines to a temporary file.
7. The script writes the counts, failed-login lines, and important events to
   the report.

The frequent-term section uses a command pipeline:

```bash
grep -Eio 'error|exception|...' "$COMBINED_FILE" |
  tr '[:upper:]' '[:lower:]' | sort | uniq -c | sort -nr
```

`grep -o` prints each matching term, `tr` converts terms to lowercase, `sort`
groups identical terms together, and `uniq -c` counts each group. The final
`sort -nr` orders the counts from largest to smallest.

## 6. Important-events archive

For each important line, the script checks whether the archive already contains
that event. If it is not already present, the script adds it with the time it
was first recorded. This prevents a repeated watch scan from adding the same
source-prefixed line again.

Because matching identical lines are treated as the same event, this simple
archive may not record every later occurrence of an identical message from the
same file.

## 7. One-time and watch modes

At the end of the script, `MODE` controls what happens:

- In one-time mode, `scan_logs` is called once.
- In watch mode, the script calls `scan_logs`, waits for the configured
  interval with `sleep`, and then scans again.

Press `Ctrl+C` to stop watch mode. Temporary files are removed when the script
exits.

## Output files

- `reports/summary_*.txt` contains a timestamped summary for each scan.
- `output/important_events.log` contains important lines and their first-seen
  timestamps.

The reported counts are counts of matching **lines**. A line can match more
than one category, so category counts are not necessarily mutually exclusive.
