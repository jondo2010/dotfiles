#!/bin/sh
set -eu

root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)

TERM=xterm-256color \
    fish --no-config --interactive --command \
    "source '$root/home/dot_config/fish/config.fish'; bind -a" \
    </dev/null 2>/dev/null |
    grep -q -- '-M insert'
