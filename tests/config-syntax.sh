#!/bin/sh
set -eu

root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

check_or_skip() {
    command_name=$1
    shift
    if command -v "$command_name" >/dev/null 2>&1; then
        "$@"
    else
        printf 'skip: %s is unavailable\n' "$command_name"
    fi
}

if command -v fish >/dev/null 2>&1; then
    for file in home/dot_config/fish/config.fish home/dot_config/fish/conf.d/*.fish; do
        fish --no-execute "$file"
    done
else
    printf 'skip: fish is unavailable\n'
fi

if command -v nvim >/dev/null 2>&1; then
    nvim_state=$(mktemp -d)
    trap 'test -n "$nvim_state" && rm -r -- "$nvim_state"' EXIT HUP INT TERM
    XDG_STATE_HOME="$nvim_state" nvim --headless -u home/dot_config/nvim/init.lua '+quit'
    rm -r -- "$nvim_state"
    trap - EXIT HUP INT TERM
else
    printf 'skip: nvim is unavailable\n'
fi
git config --file home/dot_gitconfig --list >/dev/null
ssh -G -F home/dot_ssh/config localhost >/dev/null 2>&1

if command -v zellij >/dev/null 2>&1; then
    ZELLIJ_CONFIG_FILE="$root/home/dot_config/zellij/config.kdl" zellij setup --check
else
    printf 'skip: zellij is unavailable\n'
fi
