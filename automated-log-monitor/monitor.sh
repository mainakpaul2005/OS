#!/usr/bin/env bash
# Automated Log Monitoring and Error Detection System
# Uses grep, sed, awk, sort, uniq, and wc.
set -uo pipefail

APP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="${APP_DIR}/logs"
REPORT_DIR="${APP_DIR}/reports"
OUTPUT_DIR="${APP_DIR}/output"
EVENTS_FILE="${OUTPUT_DIR}/important_events.log"
DEFAULT_INTERVAL=10

usage() {
  cat <<EOF
Usage:
  $0 [--once] [--watch] [--interval SECONDS] [LOG_FILE ...]
  $0 --help

Options:
  --once             Analyze logs once (default).
  --watch            Re-scan logs every interval.
  --interval N       Watch interval in seconds (default: ${DEFAULT_INTERVAL}).
  --help             Show this help.

If no log paths are supplied, files in ${LOG_DIR} are analyzed.
For real system logs, pass readable paths explicitly, e.g.:
  sudo $0 --once /var/log/auth.log /var/log/syslog
  sudo $0 --watch --interval 5 /var/log/auth.log
EOF
}

MODE="once"
INTERVAL="$DEFAULT_INTERVAL"
declare -a LOG_FILES=()

while (($#)); do
  case "$1" in
    --once) MODE="once"; shift ;;
    --watch) MODE="watch"; shift ;;
    --interval)
      if [[ $# -lt 2 || ! "$2" =~ ^[1-9][0-9]*$ ]]; then
        echo "Error: --interval requires a positive integer." >&2
        exit 2
      fi
      INTERVAL="$2"; shift 2 ;;
    --help|-h) usage; exit 0 ;;
    --*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) LOG_FILES+=("$1"); shift ;;
  esac
done

mkdir -p "$REPORT_DIR" "$OUTPUT_DIR" "$LOG_DIR"
touch "$EVENTS_FILE"

if ((${#LOG_FILES[@]} == 0)); then
  while IFS= read -r -d '' file; do LOG_FILES+=("$file"); done \
    < <(find "$LOG_DIR" -maxdepth 1 -type f -print0)
fi

if ((${#LOG_FILES[@]} == 0)); then
  echo "No log files found. Add files to ./logs/ or pass log paths." >&2
  exit 1
fi

VALID_FILES=()
for file in "${LOG_FILES[@]}"; do
  if [[ -f "$file" && -r "$file" ]]; then
    VALID_FILES+=("$file")
  else
    echo "Warning: not a readable regular file: $file" >&2
  fi
done
if ((${#VALID_FILES[@]} == 0)); then
  echo "No readable log files to analyze." >&2
  exit 1
fi
LOG_FILES=("${VALID_FILES[@]}")

timestamp() { date '+%Y-%m-%d %H:%M:%S'; }

scan_logs() {
  local stamp report raw_events combined
  stamp="$(date '+%Y%m%d_%H%M%S')"
  report="${REPORT_DIR}/summary_${stamp}.txt"
  raw_events="$(mktemp)"
  combined="$(mktemp)"
  trap 'rm -f "$raw_events" "$combined"' RETURN

  : > "$combined"
  for file in "${LOG_FILES[@]}"; do
    # Prefix each line with its source to make reports and events traceable.
    awk -v source="$file" '{ print source ":" $0 }' "$file" >> "$combined"
  done

  # sed normalizes carriage returns; grep performs case-insensitive matching.
  sed 's/\r$//' "$combined" > "${combined}.clean"
  mv "${combined}.clean" "$combined"

  local error_count warning_count critical_count failed_count total_lines
  error_count="$(grep -Eic '(^|[^[:alpha:]])error([^[:alpha:]]|$)|exception|segmentation fault' "$combined" || true)"
  warning_count="$(grep -Eic '(^|[^[:alpha:]])warn(ing)?([^[:alpha:]]|$)' "$combined" || true)"
  critical_count="$(grep -Eic 'critical|emergency|alert|kernel panic' "$combined" || true)"
  failed_count="$(grep -Eic 'failed password|authentication failure|login failed|failed login|invalid user|unable to authenticate' "$combined" || true)"
  total_lines="$(wc -l < "$combined" | awk '{print $1}')"

  grep -Ei '(^|[^[:alpha:]])error([^[:alpha:]]|$)|exception|segmentation fault|(^|[^[:alpha:]])warn(ing)?([^[:alpha:]]|$)|critical|emergency|alert|kernel panic|failed password|authentication failure|login failed|failed login|invalid user|unable to authenticate' \
    "$combined" > "$raw_events" || true

  {
    echo "AUTOMATED LOG MONITORING AND ERROR DETECTION SYSTEM"
    echo "==================================================="
    echo "Generated at : $(timestamp)"
    echo "Mode         : ${MODE}"
    echo "Log files    : ${#LOG_FILES[@]}"
    printf '  - %s\n' "${LOG_FILES[@]}"
    echo
    echo "SUMMARY"
    echo "-------"
    printf 'Total log lines analyzed : %s\n' "$total_lines"
    printf 'Errors / exceptions      : %s\n' "$error_count"
    printf 'Warnings                 : %s\n' "$warning_count"
    printf 'Critical events          : %s\n' "$critical_count"
    printf 'Failed-login indicators  : %s\n' "$failed_count"
    printf 'Important event matches  : %s\n' "$(wc -l < "$raw_events" | awk '{print $1}')"
    echo
    echo "MOST FREQUENT ERROR/WARNING TERMS"
    echo "---------------------------------"
    grep -Eio 'error|exception|segmentation fault|warning|warn|critical|emergency|alert|kernel panic' "$combined" \
      | tr '[:upper:]' '[:lower:]' | sort | uniq -c | sort -nr || true
    echo
    echo "FAILED-LOGIN INDICATORS"
    echo "-----------------------"
    grep -Ei 'failed password|authentication failure|login failed|failed login|invalid user|unable to authenticate' "$combined" || echo "None found."
    echo
    echo "IMPORTANT EVENTS"
    echo "----------------"
    cat "$raw_events"
    echo
    echo "End of report."
  } > "$report"

  # Append only events not already in the archive, avoiding duplicate lines on watch scans.
  while IFS= read -r event; do
    [[ -z "$event" ]] && continue
    if ! grep -Fqx -- "$event" "$EVENTS_FILE"; then
      printf '[%s] %s\n' "$(timestamp)" "$event" >> "$EVENTS_FILE"
    fi
  done < "$raw_events"

  echo "[$(timestamp)] Analysis complete."
  echo "Report: $report"
  echo "Important events archive: $EVENTS_FILE"
  echo "Counts: lines=$total_lines errors=$error_count warnings=$warning_count critical=$critical_count failed_login_indicators=$failed_count"
  rm -f "$raw_events" "$combined"
  trap - RETURN
}

if [[ "$MODE" == "once" ]]; then
  scan_logs
else
  echo "Watching ${#LOG_FILES[@]} log file(s); interval ${INTERVAL}s. Press Ctrl+C to stop."
  trap 'echo; echo "Monitoring stopped."; exit 0' INT TERM
  while true; do
    scan_logs
    sleep "$INTERVAL"
  done
fi
