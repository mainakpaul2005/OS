# Automated Log Monitor - Function Reference

This document explains every Bash function defined in `monitor.sh`.

## `usage()`

**Purpose**

Displays the command-line usage, supported options, and piped-input behavior.

**Arguments**

None.

**Behavior**

- Prints a usage example and all available options using a Bash here-document.
- Displays the script name using `${0##*/}`.
- Has no explicit return value.

**Where it is used**

- Called by `parse_options()` when `--help` or `-h` is supplied.
- Called by `parse_options()` when an unknown or invalid option is encountered.

## `parse_options()`

**Purpose**

Processes command-line options and collects positional log file paths.

**Arguments**

- `$@`: All arguments passed to the script.

**Behavior**

- `--once` sets `MODE` to `once`.
- `--watch` sets `MODE` to `watch`.
- `--interval SECONDS` validates and sets `INTERVAL`.
- `--help` or `-h` calls `usage()` and exits successfully.
- Unknown `--` options print an error, call `usage()`, and exit with status `2`.
- Invalid interval values print an error and exit with status `2`.
- Positional arguments are appended to `LOG_FILES`.

**Variables updated**

- `MODE`
- `INTERVAL`
- `LOG_FILES`

**Where it is used**

Called once from the main program flow with `parse_options "$@"`.

## `select_log_files()`

**Purpose**

Chooses the log sources to analyze and retains only readable regular files.

**Arguments**

None. It uses `HAS_STDIN` and `LOG_FILES`.

**Behavior**

- If no piped input or file arguments are supplied, it searches `LOG_DIR` for log files.
- Exits with status `1` when the default `logs` directory contains no files.
- For each requested file, verifies that it is a regular file and readable.
- Prints a warning for files that cannot be read.
- Replaces `LOG_FILES` with the readable file list.
- Exits with status `1` when no readable file and no piped input are available.

**Variables updated**

- `LOG_FILES`

**Where it is used**

Called from the main program flow after `parse_options()` and piped-input detection.

## `cleanup()`

**Purpose**

Removes temporary files created while processing log input.

**Arguments**

None.

**Behavior**

- Removes `COMBINED_FILE`.
- Removes `MATCHES_FILE`.
- Removes `STDIN_FILE` when piped input was saved to a temporary file.

**Where it is used**

Automatically registered with the shell's `EXIT` trap.

## `count_matches()`

**Purpose**

Counts lines matching a regular-expression pattern in the combined log file.

**Arguments**

- `$1`: A regular expression to search for.

**Behavior**

- Runs `grep -Eic "$1" "$COMBINED_FILE"`.
- Uses `|| true` so that grep's status `1` for no matches does not stop the script.
- Prints the count to standard output.

**Where it is used**

Called four times by `scan_logs()`:

- `"$ERROR_PATTERN"`
- `"$WARNING_PATTERN"`
- `"$CRITICAL_PATTERN"`
- `"$LOGIN_PATTERN"`

## `save_new_events()`

**Purpose**

Archives important event lines once, preventing duplicate entries.

**Arguments**

None.

**Behavior**

- If `EVENTS_FILE` is empty, creates it with:
  - `IMPORTANT LOG EVENTS`
  - A generated timestamp
- Reads each important event line from `MATCHES_FILE`.
- Compares the event text with entries already in `EVENTS_FILE`.
- Appends only new events with a timestamp.

**Variables and files used**

- `EVENTS_FILE`
- `MATCHES_FILE`

**Where it is used**

Called by `scan_logs()` after the report is generated.

## `scan_logs()`

**Purpose**

Performs one complete log scan and creates a timestamped report.

**Arguments**

None.

**Behavior**

- Generates a timestamp and report filename.
- Uses `awk` to combine scan sources and prefix every line with its source name.
- Removes Windows-style `\r` line endings.
- Counts total log lines with `wc`.
- Calls `count_matches()` for errors, warnings, critical events, and failed-login indicators.
- Uses `grep` to extract all important matching lines into `MATCHES_FILE`.
- Counts important event lines.
- Writes the complete report to standard output and a timestamped file through `tee`.
- Calls `save_new_events()` to update the persistent event archive.
- Prints the report location, event archive location, and scan counts.

**Variables and files used**

- `stamp`
- `report`
- `total_lines`
- `error_count`
- `warning_count`
- `critical_count`
- `failed_count`
- `event_count`
- `SCAN_FILES`
- `COMBINED_FILE`
- `MATCHES_FILE`
- `REPORT_DIR`
- `EVENTS_FILE`

**Where it is used**

- Called once in default or `--once` mode.
- Called repeatedly by the infinite loop in `--watch` mode.

## Execution Flow

1. `parse_options "$@"` parses command-line options.
2. Piped standard input is detected.
3. `select_log_files()` validates the available sources.
4. Output directories and temporary files are prepared.
5. `scan_logs()` performs the scan.
6. In watch mode, `scan_logs()` repeats every `INTERVAL` seconds.
7. `cleanup()` removes temporary files when the script exits.
