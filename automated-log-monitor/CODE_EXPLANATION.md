# Code Explanation

## Project overview

`monitor.sh` checks log files for errors, warnings, critical messages, and
failed-login attempts. It creates a summary report and saves important lines
in an event archive.

## Main steps

1. **Read options.** The script accepts log file paths, `--once`, `--watch`,
   `--interval SECONDS`, and `--help`/`-h`. It scans once by default.
2. **Choose log files.** If no paths are given, it uses regular files in
   `logs/`. It skips files that are missing or unreadable.
3. **Prepare the log data.** `awk` adds each file's name to its lines and
   removes Windows-style line endings.
4. **Find events.** `grep` counts lines matching the error, warning, critical,
   and failed-login patterns. It also collects all important lines.
5. **Write a report.** The report contains the counts, failed-login lines,
   important events, and a ranking of common terms.
6. **Save new events.** Important lines are added to
   `output/important_events.log` with the time they were first recorded.
7. **Repeat if requested.** In watch mode, the script waits for the selected
   interval and scans again until stopped with `Ctrl+C`.

## Important implementation details

- Bash arrays keep multiple file paths together safely, including paths with
  spaces.
- The search patterns are case-insensitive. They are simple text patterns, so
  they may miss unfamiliar messages or match text that is not a real incident.
- Temporary files hold the combined log data and matching lines. A shell
  `trap` removes them when the script exits.
- Event counts are counts of matching lines. One line can match more than one
  category, so category counts may overlap.

## Output

- `reports/summary_*.txt` contains one report for each scan.
- `output/important_events.log` stores important lines with their first-seen
  timestamps. Repeated scans do not add an identical line again.
