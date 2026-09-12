#!/usr/bin/env bash
# Copy the prompt into ~/.config/bash-prompt and source it from ~/.bashrc.

set -eu

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${XDG_CONFIG_HOME:-$HOME/.config}/bash-prompt"
MARKER="# bash-prompt"

mkdir -p "$TARGET/config"

install -m 0644 "$ROOT/prompt.sh" "$TARGET/prompt.sh"
install -m 0644 "$ROOT/config/prompt.json" "$TARGET/config/prompt.json"

BASHRC="$HOME/.bashrc"
touch "$BASHRC"

if ! grep -qF "$MARKER" "$BASHRC"; then
    {
        printf '\n%s\n' "$MARKER"
        printf 'if [ -f "%s/prompt.sh" ]; then\n' "$TARGET"
        printf '    . "%s/prompt.sh"\n' "$TARGET"
        printf 'fi\n'
    } >> "$BASHRC"
    printf 'source line added to %s\n' "$BASHRC"
else
    printf 'source line already present in %s\n' "$BASHRC"
fi

printf 'installed to %s\n' "$TARGET"
printf 'reload with: source %s\n' "$BASHRC"
