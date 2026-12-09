#!/bin/sh
set -eu

repo_root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)

"$repo_root/tests/source-contract.sh"
"$repo_root/tests/config-syntax.sh"

for target in \
    "$HOME/.config/fish/config.fish" \
    "$HOME/.config/nvim/init.lua" \
    "$HOME/.config/starship.toml" \
    "$HOME/.config/zellij/config.kdl" \
    "$HOME/.gitconfig" \
    "$HOME/.ssh/config"; do
    test -f "$target" || {
        printf 'error: managed target is missing: %s\n' "$target" >&2
        exit 1
    }
done

chezmoi --source "$repo_root" diff
