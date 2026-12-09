#!/bin/sh
set -eu

os_name=${DOTFILES_OS:-$(uname -s)}

case $os_name in
    Darwin)
        fish_path=$(command -v fish)
        current_shell=${DOTFILES_LOGIN_SHELL:-$(dscl . -read "/Users/$(id -un)" UserShell | awk '{ print $2 }')}
        if test "$current_shell" != "$fish_path"; then
            chsh -s "$fish_path"
        fi
        ;;
    Linux)
        bashrc=$HOME/.bashrc
        marker='# >>> dotfiles fish launcher >>>'
        if ! test -f "$bashrc" || ! grep -Fq "$marker" "$bashrc"; then
            {
                printf '\n%s\n' "$marker"
                printf '%s\n' 'case $- in'
                printf '%s\n' '    *i*) ;;'
                printf '%s\n' '    *) return ;;'
                printf '%s\n' 'esac'
                # shellcheck disable=SC2016
                printf '%s\n' 'if command -v fish >/dev/null 2>&1 && [ -z "${FISH_VERSION:-}" ]; then'
                printf '%s\n' '    exec fish'
                printf '%s\n' 'fi'
                printf '%s\n' '# <<< dotfiles fish launcher <<<'
            } >>"$bashrc"
        fi

        current_shell=${DOTFILES_LOGIN_SHELL:-$(getent passwd "$(id -un)" | cut -d: -f7)}
        if test "$current_shell" != /bin/bash; then
            sudo chsh -s /bin/bash "$(id -un)"
        fi
        ;;
    *)
        printf 'error: unsupported operating system: %s\n' "$os_name" >&2
        exit 1
        ;;
esac
