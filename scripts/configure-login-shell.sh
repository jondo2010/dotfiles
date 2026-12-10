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
        end_marker='# <<< dotfiles fish launcher <<<'
        touch "$bashrc"
        updated_bashrc=$(mktemp "${bashrc}.XXXXXX")
        trap 'rm -f -- "${updated_bashrc:-}"' EXIT HUP INT TERM
        cp -p "$bashrc" "$updated_bashrc"
        awk -v start="$marker" -v end="$end_marker" '
            $0 == start { managed = 1; next }
            managed && $0 == end { managed = 0; next }
            !managed { print }
        ' "$bashrc" >"$updated_bashrc"
        {
            printf '\n%s\n' "$marker"
            printf '%s\n' 'case $- in'
            printf '%s\n' '    *i*) ;;'
            printf '%s\n' '    *) return ;;'
            printf '%s\n' 'esac'
            # shellcheck disable=SC2016
            printf '%s\n' 'if [ -t 0 ] && [ -t 1 ] && [ -z "${BASH_EXECUTION_STRING:-}" ] && command -v fish >/dev/null 2>&1 && [ -z "${FISH_VERSION:-}" ]; then'
            printf '%s\n' '    exec fish'
            printf '%s\n' 'fi'
            printf '%s\n' "$end_marker"
        } >>"$updated_bashrc"
        mv "$updated_bashrc" "$bashrc"
        trap - EXIT HUP INT TERM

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
