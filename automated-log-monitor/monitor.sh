#!/usr/bin/env bash
# Automated Log Monitoring and Error Detection System

set -u

APP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$APP_DIR/logs"
REPORT_DIR="$APP_DIR/reports"
OUTPUT_DIR="$APP_DIR/output"
EVENTS_FILE="$OUTPUT_DIR/important_events.log"

MODE="once"
INTERVAL=5
LOG_FILES=()

usage() {
  echo "Usage: $0 [--once | --watch] [--interval SECONDS] [LOG_FILE ...]"
  echo "Without log files, the files in ./logs are analyzed."
}

while (($# > 0)); do
  case "$1" in
    --once) MODE="once"; shift ;;
    --watch) MODE="watch"; shift ;;
    --interval)
      if [[ $# -lt 2 || ! "$2" =~ ^[1-9][0-9]*$ ]]; then
        echo "Error: --interval needs a positive number of seconds." >&2
        exit 2
      fi
      INTERVAL="$2"
      shift 2
      ;;
    --help|-h) usage; exit 0 ;;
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

mkdir -p "$LOG_DIR" "$REPORT_DIR" "$OUTPUT_DIR"
touch "$EVENTS_FILE"

if ((${#LOG_FILES[@]} == 0)); then
  for file in "$LOG_DIR"/*; do
    [[ -f "$file" ]] && LOG_FILES+=("$file")
  done
fi

if ((${#LOG_FILES[@]} == 0)); then
  echo "No log files found. Add files to ./logs or provide file paths." >&2
  exit 1
fi

VALID_FILES=()
for file in "${LOG_FILES[@]}"; do
  if [[ -f "$file" && -r "$file" ]]; then
    VALID_FILES+=("$file")
  else
    echo "Warning: cannot read log file: $file" >&2
  fi
done

if ((${#VALID_FILES[@]} == 0)); then
  echo "No readable log files to analyze." >&2
  exit 1
fi
LOG_FILES=("${VALID_FILES[@]}")

ERROR_PATTERN='(^|[^[:alpha:]])error([^[:alpha:]]|$)|exception|segmentation fault'
WARNING_PATTERN='(^|[^[:alpha:]])warn(ing)?([^[:alpha:]]|$)'
CRITICAL_PATTERN='critical|emergency|alert|kernel panic'
LOGIN_PATTERN='failed password|authentication failure|login failed|failed login|invalid user|unable to authenticate'
IMPORTANT_PATTERN="$ERROR_PATTERN|$WARNING_PATTERN|$CRITICAL_PATTERN|$LOGIN_PATTERN"

COMBINED_FILE="$(mktemp)"
MATCHES_FILE="$(mktemp)"
trap 'rm -f "$COMBINED_FILE" "$MATCHES_FILE"' EXIT

scan_logs() {
  local report stamp total_lines error_count warning_count
  local critical_count failed_count event_count event

  stamp="$(date '+%Y%m%d_%H%M%S')"
  report="$REPORT_DIR/summary_$stamp.txt"

  # Include the source filename on each line so events can be traced.
  awk '{ print FILENAME ":" $0 }' "${LOG_FILES[@]}" > "$COMBINED_FILE"
  sed -i 's/\r$//' "$COMBINED_FILE"

  total_lines="$(wc -l < "$COMBINED_FILE" | awk '{print $1}')"
  error_count="$(grep -Eic "$ERROR_PATTERN" "$COMBINED_FILE" || true)"
  warning_count="$(grep -Eic "$WARNING_PATTERN" "$COMBINED_FILE" || true)"
  critical_count="$(grep -Eic "$CRITICAL_PATTERN" "$COMBINED_FILE" || true)"
  failed_count="$(grep -Eic "$LOGIN_PATTERN" "$COMBINED_FILE" || true)"

  grep -Ei "$IMPORTANT_PATTERN" "$COMBINED_FILE" > "$MATCHES_FILE" || true
  event_count="$(wc -l < "$MATCHES_FILE" | awk '{print $1}')"

  {
    echo "AUTOMATED LOG MONITORING AND ERROR DETECTION SYSTEM"
    echo "Generated: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Log files analyzed: ${#LOG_FILES[@]}"
    printf '  %s\n' "${LOG_FILES[@]}"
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
  } > "$report"

  # The archive has a timestamp before each event; compare the event text after it.
  while IFS= read -r event; do
    if ! grep -Fq "] $event" "$EVENTS_FILE"; then
      printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$event" >> "$EVENTS_FILE"
    fi
  done < "$MATCHES_FILE"

  echo "Report saved to: $report"
  echo "Important events saved to: $EVENTS_FILE"
  echo "Counts: lines=$total_lines errors=$error_count warnings=$warning_count critical=$critical_count failed_logins=$failed_count"
}

if [[ "$MODE" == "watch" ]]; then
  echo "Monitoring ${#LOG_FILES[@]} log file(s) every $INTERVAL seconds. Press Ctrl+C to stop."
  trap 'echo; echo "Monitoring stopped."; exit 0' INT TERM
  while true; do
    scan_logs
    sleep "$INTERVAL"
  done
else
  scan_logs
fi
