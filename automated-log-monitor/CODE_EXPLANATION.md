# How the monitor works

`monitor.sh` scans log files or piped input for errors, warnings, critical
messages, and failed-login indicators. With no input arguments, it scans files
in `logs/`.

## Main steps

1. Parse `--once`, `--watch`, `--interval`, and file arguments.
2. Read each source with `awk`, adding its name to every line.
3. Use `grep` to count matching categories and collect important lines.
4. Use `tr`, `sort`, and `uniq` to rank common event terms.
5. Use `tee` to display and save a timestamped report.
6. Add new important lines to `output/important_events.log`.

`wc` counts lines, while `date`, `mkdir`, `touch`, `mktemp`, `cat`, and `rm`
support timestamps, output files, and temporary input. Watch mode repeats the
same scan with `sleep`; the `zcat` example in [README.md](./README.md) shows
how to scan compressed system logs.

The matching rules are text patterns, not a complete security detection
system. Counts may overlap when one line matches more than one category.
