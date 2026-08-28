#!/usr/bin/env bash
# Two-line bash prompt: clock on top, directory and git branch below.
# Sourced from .bashrc; reads colors and limits from config/prompt.json.

PROMPT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROMPT_CONFIG="${PROMPT_CONFIG:-$PROMPT_ROOT/config/prompt.json}"

prompt_config_value() {
    local key="$1"
    local fallback="$2"
    local value=""

    if [ -f "$PROMPT_CONFIG" ] && command -v python3 >/dev/null 2>&1; then
        value="$(python3 - "$PROMPT_CONFIG" "$key" <<'PY'
import json
import sys

path, key = sys.argv[1], sys.argv[2]
try:
    with open(path, "r", encoding="utf-8") as handle:
        data = json.load(handle)
except (OSError, ValueError):
    raise SystemExit(0)

value = data.get(key, "")
if isinstance(value, bool):
    print("1" if value else "0")
elif isinstance(value, (int, float, str)):
    print(value)
PY
)"
    fi

    printf '%s' "${value:-$fallback}"
}

PROMPT_TIME_FORMAT="$(prompt_config_value time_format '%H:%M:%S')"
PROMPT_MAX_DIR="$(prompt_config_value max_dir_chars 40)"
PROMPT_SHOW_GIT="$(prompt_config_value show_git true)"
PROMPT_COLOR_TIME="$(prompt_config_value color_time 244)"
PROMPT_COLOR_DIR="$(prompt_config_value color_dir 39)"
PROMPT_COLOR_BRANCH="$(prompt_config_value color_branch 35)"

prompt_time() {
    date +"${PROMPT_TIME_FORMAT:-%H:%M:%S}"
}

prompt_short_dir() {
    local path="${1:-$PWD}"
    local home="${HOME:-/root}"
    local max="${PROMPT_MAX_DIR:-40}"

    case "$path" in
        "$home") path="~" ;;
        "$home"/*) path="~${path#"$home"}" ;;
    esac

    if [ "$max" -gt 3 ] && [ "${#path}" -gt "$max" ]; then
        path="...${path: -$((max - 3))}"
    fi

    printf '%s' "$path"
}

prompt_git_branch() {
    case "${PROMPT_SHOW_GIT:-true}" in
        1|true|yes) ;;
        *) return 0 ;;
    esac

    local branch
    branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)" || return 0
    if [ -z "$branch" ] || [ "$branch" = "HEAD" ]; then
        return 0
    fi
    printf '%s' "$branch"
}

prompt_render() {
    local time_text dir_text branch_text second_line
    time_text="$(prompt_time)"
    dir_text="$(prompt_short_dir "$PWD")"
    branch_text="$(prompt_git_branch)"

    second_line="\[\e[${PROMPT_COLOR_DIR}m\]${dir_text}\[\e[0m\]"
    if [ -n "$branch_text" ]; then
        second_line="${second_line} \[\e[${PROMPT_COLOR_BRANCH}m\](${branch_text})\[\e[0m\]"
    fi

    PS1="\[\e[${PROMPT_COLOR_TIME}m\]${time_text}\[\e[0m\]\n${second_line} \$ "
}

prompt_install() {
    case "${PROMPT_COMMAND:-}" in
        *prompt_render*) ;;
        *) PROMPT_COMMAND="prompt_render${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
    esac
    prompt_render
}

case "$-" in
    *i*) prompt_install ;;
esac
