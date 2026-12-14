#!/usr/bin/env bash

[[ $- != *i* ]] && return

shopt -s histappend
HISTCONTROL=ignoreboth:erasedups
HISTSIZE=10000
HISTFILESIZE=20000

eval "$(fzf --bash)"
eval "$(starship init bash --print-full-init)"

if ((SHLVL == 1)); then
  fastfetch
fi
