#!/usr/bin/env bash
set -u

# Keep all project files next to this script, wherever it is run from.
APP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$APP_DIR/logs"
REPORT_DIR="$APP_DIR/reports"
OUTPUT_DIR="$APP_DIR/output"
EVENTS_FILE="$OUTPUT_DIR/important_events.log"

MODE=once
INTERVAL=5
LOG_FILES=()
HAS_STDIN=0

ERROR_PATTERN='(^|[^[:alpha:]])error([^[:alpha:]]|$)|exception|segmentation fault'
WARNING_PATTERN='(^|[^[:alpha:]])warn(ing)?([^[:alpha:]]|$)'
CRITICAL_PATTERN='critical|emergency|alert|kernel panic'
LOGIN_PATTERN='failed password|authentication failure|login failed|failed login|invalid user|unable to authenticate'
IMPORTANT_PATTERN="$ERROR_PATTERN|$WARNING_PATTERN|$CRITICAL_PATTERN|$LOGIN_PATTERN"

# Print help text for --help and invalid options.
usage() {
  cat <<EOF
Usage: ${0##*/} [--once | --watch] [--interval SECONDS] [LOG_FILE ...]

Options:
  --once              Scan the files once (default).
  --watch             Repeat the scan until stopped with Ctrl+C.
  --interval SECONDS  Set the delay between scans (default: 5).
  --help, -h          Show this help.

Piped standard input is scanned alongside any supplied files. If neither
standard input nor file paths are given, files in ./logs are scanned.
EOF
}

# Read options and collect any file paths supplied by the user.
parse_options() {
  while (($# > 0)); do
    case "$1" in
      --once)
        MODE=once
        shift
        ;;
      --watch)
        MODE=watch
        shift
        ;;
      --interval)
        if [[ $# -lt 2 || ! "$2" =~ ^[1-9][0-9]*$ ]]; then
          echo "Error: --interval needs a positive number of seconds." >&2
          exit 2
        fi
        INTERVAL="$2"
        shift 2
        ;;
      --help|-h)
        usage
        exit 0
        ;;
      --*)
        echo "Unknown option: $1" >&2
        usage >&2
        exit 2
        ;;
      *)
        LOG_FILES+=("$1")
        shift
        ;;
    esac
  done
}

# Use the sample logs by default, then keep only readable requested files.
select_log_files() {
  local file
  local -a readable_files=()

  if ((HAS_STDIN == 0 && ${#LOG_FILES[@]} == 0)); then
    for file in "$LOG_DIR"/*; do
      [[ -f "$file" ]] && LOG_FILES+=("$file")
    done

    if ((${#LOG_FILES[@]} == 0)); then
      echo "No log files found. Add files to ./logs or provide file paths." >&2
      exit 1
    fi
  fi

  for file in "${LOG_FILES[@]}"; do
    if [[ -f "$file" && -r "$file" ]]; then
      readable_files+=("$file")
    else
      echo "Warning: cannot read log file: $file" >&2
    fi
  done
  LOG_FILES=("${readable_files[@]}")

  if ((${#LOG_FILES[@]} == 0 && HAS_STDIN == 0)); then
    echo "No readable log files to analyze." >&2
    exit 1
  fi
}

# Remove temporary files, including the saved copy of piped input.
cleanup() {
  rm -f "$COMBINED_FILE" "$MATCHES_FILE"
  if [[ -n "$STDIN_FILE" ]]; then
    rm -f "$STDIN_FILE"
  fi
}

# grep returns 1 when there are no matches; its output is still the count 0.
count_matches() {
  grep -Eic "$1" "$COMBINED_FILE" || true
}

# Store each important line once, even when scans are repeated.
save_new_events() {
  local event

  if [[ ! -s "$EVENTS_FILE" ]]; then
    {
      echo "IMPORTANT LOG EVENTS"
      echo "Generated: $(date '+%Y-%m-%d %H:%M:%S')"
      echo
    } > "$EVENTS_FILE"
  fi

  while IFS= read -r event; do
    # Archive entries have timestamps, so compare only the event text.
    if ! grep -Fq "] $event" "$EVENTS_FILE"; then
      printf '  [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$event" >> "$EVENTS_FILE"
    fi
  done < "$MATCHES_FILE"
}

# Build the report and update the event archive for one scan.
scan_logs() {
  local stamp report total_lines error_count warning_count
  local critical_count failed_count event_count

  stamp="$(date '+%Y%m%d_%H%M%S')"
  report="$REPORT_DIR/summary_$stamp.txt"

  # Add each source name to its lines and remove Windows-style line endings.
  awk -v stdin_file="$STDIN_FILE" '
    {
      source = FILENAME
      if (stdin_file != "" && FILENAME == stdin_file) source = "stdin"
      sub(/\r$/, "")
      print source ":" $0
    }
  ' "${SCAN_FILES[@]}" > "$COMBINED_FILE"

  total_lines="$(wc -l < "$COMBINED_FILE")"
  error_count="$(count_matches "$ERROR_PATTERN")"
  warning_count="$(count_matches "$WARNING_PATTERN")"
  critical_count="$(count_matches "$CRITICAL_PATTERN")"
  failed_count="$(count_matches "$LOGIN_PATTERN")"

  # Keep one copy of matching lines for both the report and event archive.
  grep -Ei "$IMPORTANT_PATTERN" "$COMBINED_FILE" > "$MATCHES_FILE" || true
  event_count="$(wc -l < "$MATCHES_FILE")"

  {
    echo "AUTOMATED LOG MONITORING AND ERROR DETECTION SYSTEM"
    echo "Generated: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Log files analyzed: $LOG_COUNT"
    if ((${#LOG_FILES[@]} > 0)); then
      printf '  %s\n' "${LOG_FILES[@]}"
    fi
    if ((HAS_STDIN)); then
      echo "  stdin (piped input)"
    fi
    echo
    echo "SUMMARY"
    echo "Total log lines: $total_lines"
    echo "Errors: $error_count"
    echo "Warnings: $warning_count"
    echo "Critical events: $critical_count"
    echo "Failed-login indicators: $failed_count"
    echo "Important event lines: $event_count"
    echo
    echo "MOST FREQUENT ERROR AND WARNING TERMS"
    grep -Eio 'error|exception|segmentation fault|warning|warn|critical|emergency|alert|kernel panic' "$COMBINED_FILE" |
      tr '[:upper:]' '[:lower:]' | sort | uniq -c | sort -nr
    echo
    echo "FAILED-LOGIN EVENTS"
    if ! grep -Ei "$LOGIN_PATTERN" "$COMBINED_FILE"; then
      echo "None found."
    fi
    echo
    echo "IMPORTANT EVENTS"
    if [[ -s "$MATCHES_FILE" ]]; then
      cat "$MATCHES_FILE"
    else
      echo "None found."
    fi
  } | tee "$report"

  save_new_events

  echo "Report saved to: $report"
  echo "Important events saved to: $EVENTS_FILE"
  echo "Counts: lines=$total_lines errors=$error_count warnings=$warning_count critical=$critical_count failed_logins=$failed_count"
}

parse_options "$@"

# Piped input is an additional source, not a replacement for file arguments.
if [[ ! -t 0 ]]; then
  HAS_STDIN=1
fi

select_log_files
LOG_COUNT=$((${#LOG_FILES[@]} + HAS_STDIN))

# Prepare output locations and temporary files before reading any input.
mkdir -p "$REPORT_DIR" "$OUTPUT_DIR"
touch "$EVENTS_FILE"

COMBINED_FILE="$(mktemp)"
MATCHES_FILE="$(mktemp)"
STDIN_FILE=""
SCAN_FILES=("${LOG_FILES[@]}")
trap cleanup EXIT

if ((HAS_STDIN)); then
  STDIN_FILE="$(mktemp)"
  if ! cat > "$STDIN_FILE"; then
    echo "Error: could not read piped standard input." >&2
    exit 1
  fi
  SCAN_FILES+=("$STDIN_FILE")
fi

# Run one scan or repeat it until the user stops watch mode.
if [[ "$MODE" == watch ]]; then
  echo "Monitoring $LOG_COUNT log source(s) every $INTERVAL seconds. Press Ctrl+C to stop."
  trap 'echo; echo "Monitoring stopped."; exit 0' INT TERM
  while true; do
    scan_logs
    sleep "$INTERVAL"
  done
else
  scan_logs
fi
