#!/usr/bin/env bash
# ducktrace.sh – duck‑themed logging for bash scripts
DUCKTRACE_VERSION="0.1.0"


# Prevent multiple sourcing
if [[ -n "$_DUCKTRACE_LOADED" ]]; then
    return 0
fi
_DUCKTRACE_LOADED=1


# Default values (can be overridden by environment or dt_setup)
: "${DT_LOG_PATH:=$HOME/.config/duckTrace}"
: "${DT_LOG_FILE:=script.log}"
: "${DT_LOG_LEVEL:=INFO}"

# Map log level names to numbers (0=DEBUG … 4=CRITICAL)
declare -A DT_LEVEL_MAP=(
    [DEBUG]=0
    [INFO]=1
    [WARNING]=2
    [ERROR]=3
    [CRITICAL]=4
)
DT_LOG_LEVEL_NUM="${DT_LEVEL_MAP[${DT_LOG_LEVEL^^}]:-1}"



BOLD="\033[1m"
BLINK="\033[5m"
YELLOW="\033[33m"
BLUE="\033[34m"
GREEN="\033[0;32m"
RED="\033[1;31m"
ALERT="\033[1;5;31m"
GRAY="\033[38;5;244m"
DSAY="\033[3m\033[38;2;0;150;150m"
NC="\033[0m"
RESET="$NC"

bold() { echo -e "${BOLD}$1${RESET}"; }

# elapsed_since_start: prints seconds since dt_setup was called (requires bc)
elapsed_since_start() {
    if [[ -z "$_DT_START" ]]; then
        echo "0.000"
        return
    fi
    local now
    now=$(date +%s.%N 2>/dev/null || date +%s)
    if command -v bc >/dev/null 2>&1; then
        local elapsed
        elapsed=$(echo "$now - $_DT_START" | bc 2>/dev/null || echo "0")
        printf "%.3f" "$elapsed"
    else
        echo "0.000"
    fi
}


_dt_log() {
    local level="$1"
    local symbol="$2"
    local color="$3"
    local message="$4"
    local blink="${5:-false}"
    local level_num="${DT_LEVEL_MAP[$level]:-0}"

    # Skip if below current log level
    (( level_num < DT_LOG_LEVEL_NUM )) && return

    local timestamp
    timestamp=$(date +"%H:%M:%S")
    local blink_code=""
    [[ "$blink" == "true" ]] && blink_code="$BLINK"


    local output="${color}${BOLD}${blink_code}[🦆📜] [${timestamp}] ${symbol}${level}${symbol} ⮞ ${message}${RESET}"
    echo -e "$output" >&2

    # Duck say for errors and criticals
    if [[ "$level" == "ERROR" || "$level" == "CRITICAL" ]]; then
        echo -e "${DSAY}🦆 duck say ${BOLD}\033[38;2;255;255;0m⮞${RESET}${DSAY} fuck ❌ ${message}${RESET}" >&2
    fi

    local log_file="${DT_LOG_PATH}/${DT_LOG_FILE}"
    mkdir -p "$(dirname "$log_file")"
    echo "[${timestamp}] ${level} - ${message}" >> "$log_file"

    if [[ -f "$log_file" && $(stat -c%s "$log_file" 2>/dev/null || stat -f%z "$log_file" 2>/dev/null) -gt 1048576 ]]; then
        mv "$log_file" "$log_file.old"
    fi
}


dt_debug() {
    local elapsed
    elapsed=$(elapsed_since_start)
    # Only add elapsed if it's nonzero and less than 10000
    if [[ "$elapsed" != "0.000" && $(echo "$elapsed < 10000" | bc 2>/dev/null) -eq 1 ]]; then
        _dt_log "DEBUG" "⁉️" "$BLUE" "+${elapsed}s $1"
    else
        _dt_log "DEBUG" "⁉️" "$BLUE" "$1"
    fi
}

dt_info() {
    _dt_log "INFO" "✅" "$GREEN" "$1"
}

dt_warning() {
    _dt_log "WARNING" "⚠️" "$YELLOW" "$1"
}

dt_error() {
    _dt_log "ERROR" "❌" "$RED" "$1" true
    create_error_state "$1" "ERROR"
}

dt_critical() {
    _dt_log "CRITICAL" "🚨" "$RED" "$1" true
    create_error_state "$1" "CRITICAL"
}

dt_success() {
    _dt_log "SUCCESS" "✅" "$GREEN" "$1"
    clear_error_state
}

dt_duck_say() {
    echo -e "${DSAY}🦆 duck say ${BOLD}\033[38;2;255;255;0m⮞${RESET}${DSAY} $1${RESET}" >&2
}

create_error_state() {
    local message="$1"
    local level="$2"
    local error_state_file="${DT_LOG_PATH}/error_state"
    local timestamp
    timestamp=$(date +"%H:%M:%S")
    local last_update
    last_update=$(date -Iseconds 2>/dev/null || date +"%Y-%m-%dT%H:%M:%S%z")
    local hostname
    hostname=$(hostname 2>/dev/null || echo "unknown")

    mkdir -p "$(dirname "$error_state_file")"
    cat > "$error_state_file" <<EOF
ERROR_STATE=1
LEVEL=$level
MESSAGE=$message
TIMESTAMP=$timestamp
HOSTNAME=$hostname
LAST_UPDATE=$last_update
EOF
}

clear_error_state() {
    local error_state_file="${DT_LOG_PATH}/error_state"
    [[ -f "$error_state_file" ]] && rm "$error_state_file"
}


# Usage: dt_setup [name] [log_level]
#   name      – base name of log file (without .log). Defaults to script name or env DT_LOG_FILE.
#   log_level – one of DEBUG, INFO, WARNING, ERROR, CRITICAL. Overrides DT_LOG_LEVEL.
dt_setup() {
    # Set numeric locale to C for bc
    export LC_NUMERIC=C

    # Record start time for elapsed measurements
    _DT_START=$(date +%s.%N 2>/dev/null || date +%s)

    # Determine log file name
    local name="${1:-}"
    if [[ -n "$name" ]]; then
        DT_LOG_FILE="${name}.log"
    elif [[ -z "$DT_LOG_FILE" ]]; then
        # fallback to script name
        local script_name
        script_name=$(basename "${BASH_SOURCE[1]:-unknown}" .sh)
        DT_LOG_FILE="${script_name}.log"
    fi

    # Determine log level
    local level_arg="${2:-}"
    if [[ -n "$level_arg" ]]; then
        DT_LOG_LEVEL="${level_arg^^}"
        DT_LOG_LEVEL_NUM="${DT_LEVEL_MAP[$DT_LOG_LEVEL]:-1}"
    else
        DT_LOG_LEVEL_NUM="${DT_LEVEL_MAP[${DT_LOG_LEVEL^^}]:-1}"
    fi

    mkdir -p "$DT_LOG_PATH"
    touch "$DT_LOG_PATH/$DT_LOG_FILE"

    dt_info "ducktrace initialised: level=$DT_LOG_LEVEL, file=$DT_LOG_PATH/$DT_LOG_FILE"
}

export DT_LOG_PATH DT_LOG_FILE DT_LOG_LEVEL DT_LOG_LEVEL_NUM
