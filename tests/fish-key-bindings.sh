#!/bin/sh
set -eu

root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)
test_root=$(mktemp -d)
trap 'test -n "${test_root:-}" && rm -r -- "$test_root"' EXIT HUP INT TERM

mkdir -p "$test_root/fish"
cp "$root/home/dot_config/fish/config.fish" "$test_root/fish/config.fish"
# shellcheck disable=SC2016
fish_command='test "$fish_key_bindings" = fish_vi_key_bindings'

TERM=xterm-256color XDG_CONFIG_HOME="$test_root" \
    fish --interactive --command \
    "$fish_command" \
    </dev/null
