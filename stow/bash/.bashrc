#!/usr/bin/env bash

[[ $- != *i* ]] && return

eval "$(starship init bash)"

fastfetch
