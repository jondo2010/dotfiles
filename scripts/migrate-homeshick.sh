#!/bin/sh
set -eu

legacy_root=$HOME/.homesick/repos/dotfiles/home

remove_legacy_link() {
    relative_path=$1
    target_path=$HOME/$relative_path
    test -L "$target_path" || return 0
    resolved=$(realpath "$target_path")
    case $resolved in
        "$legacy_root"/*)
            rm -- "$target_path"
            printf 'removed legacy link: %s\n' "$target_path"
            ;;
    esac
}

for relative_path in \
    .alias \
    .config/Code/User/keybindings.json \
    .config/Code/User/settings.json \
    .config/alacritty/alacritty.toml \
    .config/fish/conf.d/abbr.fish \
    .config/fish/fish_variables \
    .config/fish/functions/fish_user_key_bindings.fish \
    .config/nvim/.gitignore \
    .config/nvim/autoload/plug.vim \
    .config/nvim/init.vim \
    .config/zellij/config.yaml \
    .curlrc \
    .gdbinit \
    .wgetrc; do
    remove_legacy_link "$relative_path"
done
