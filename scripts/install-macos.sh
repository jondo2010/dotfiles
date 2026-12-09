#!/bin/sh
set -eu

repo_root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)
. "$repo_root/scripts/install-common.sh"

if ! command -v brew >/dev/null 2>&1; then
    note 'installing Homebrew'
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if test -x /opt/homebrew/bin/brew; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif test -x /usr/local/bin/brew; then
        eval "$(/usr/local/bin/brew shellenv)"
    else
        die 'Homebrew installation did not provide brew'
    fi
fi

brew bundle --file "$repo_root/packages/macos.Brewfile"

fish_path=$(command -v fish)
if ! grep -Fqx "$fish_path" /etc/shells; then
    printf '%s\n' "$fish_path" | sudo tee -a /etc/shells >/dev/null
fi
