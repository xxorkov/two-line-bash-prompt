#!/usr/bin/env bash
# Checks for the prompt helpers. No network, no third-party tools.

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILURES=0
CHECKS=0

report() {
    local status="$1" name="$2"
    CHECKS=$((CHECKS + 1))
    if [ "$status" -eq 0 ]; then
        printf 'ok   %s\n' "$name"
    else
        printf 'FAIL %s\n' "$name"
        FAILURES=$((FAILURES + 1))
    fi
}

assert_eq() {
    local name="$1" expected="$2" actual="$3"
    if [ "$expected" = "$actual" ]; then
        report 0 "$name"
    else
        printf '  expected: %s\n  actual:   %s\n' "$expected" "$actual"
        report 1 "$name"
    fi
}

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

PROMPT_CONFIG="$TMP_DIR/missing.json"
# shellcheck source=/dev/null
. "$ROOT/prompt.sh"

assert_eq "fallback time format" "%H:%M:%S" "$PROMPT_TIME_FORMAT"
assert_eq "fallback dir limit" "40" "$PROMPT_MAX_DIR"
assert_eq "home becomes tilde" "~/work" "$(prompt_short_dir "$HOME/work")"
assert_eq "plain path kept" "/opt/src" "$(prompt_short_dir /opt/src)"
assert_eq "no branch outside repo" "" "$(cd "$TMP_DIR" && prompt_git_branch)"

printf '{"time_format":"%%H:%%M","max_dir_chars":12}\n' > "$TMP_DIR/prompt.json"
PROMPT_CONFIG="$TMP_DIR/prompt.json"
assert_eq "reads time format" "%H:%M" "$(prompt_config_value time_format '%H:%M:%S')"
assert_eq "reads numeric value" "12" "$(prompt_config_value max_dir_chars 40)"
assert_eq "missing key falls back" "35" "$(prompt_config_value color_branch 35)"

printf 'not json\n' > "$TMP_DIR/broken.json"
PROMPT_CONFIG="$TMP_DIR/broken.json"
assert_eq "broken file falls back" "7" "$(prompt_config_value color_time 7)"

printf '\n%d checks, %d failures\n' "$CHECKS" "$FAILURES"
[ "$FAILURES" -eq 0 ]
