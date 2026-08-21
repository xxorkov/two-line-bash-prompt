# shellcheck shell=bash
# Interactive bash settings; the prompt itself lives in ~/.config/bash-prompt.

PROMPT_HOME="${XDG_CONFIG_HOME:-$HOME/.config}/bash-prompt"

if [ -f "${PROMPT_HOME}/prompt.sh" ]; then
    # shellcheck source=/dev/null
    . "${PROMPT_HOME}/prompt.sh"
fi

export HISTSIZE=5000
export HISTFILESIZE=10000
export HISTCONTROL=ignoreboth:erasedups
export EDITOR="${EDITOR:-vi}"

shopt -s histappend
shopt -s checkwinsize
shopt -s cdspell

alias ll='ls -alF'
alias ..='cd ..'
alias ...='cd ../..'

bind 'set completion-ignore-case on' 2>/dev/null
