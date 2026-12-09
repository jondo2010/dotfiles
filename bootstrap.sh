#!/bin/sh
set -eu

base_url=${DOTFILES_BASE_URL:-https://github.com/jondo2010/dotfiles.git}
base_source=${DOTFILES_BASE_SOURCE:-"$HOME/.local/share/chezmoi-base"}
overlay_source=${DOTFILES_OVERLAY_SOURCE:-"$HOME/.local/share/chezmoi-overlay"}
overlay_url=
non_interactive=0
skip_shell_change=0
from_checkout=0

usage() {
    cat <<'USAGE'
Usage: bootstrap.sh [OPTIONS]

Options:
  --overlay SSH_URL       Apply a private overlay from an SSH Git URL.
  --non-interactive       Do not prompt for secrets.
  --skip-shell-change     Do not change the login shell.
  --help                  Show this help.
USAGE
}

die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

while test "$#" -gt 0; do
    case $1 in
        --overlay)
            test "$#" -ge 2 || die '--overlay requires an SSH URL'
            overlay_url=$2
            shift 2
            ;;
        --non-interactive)
            non_interactive=1
            shift
            ;;
        --skip-shell-change)
            skip_shell_change=1
            shift
            ;;
        --from-checkout)
            from_checkout=1
            shift
            ;;
        --help)
            usage
            exit 0
            ;;
        *)
            die "unknown argument: $1"
            ;;
    esac
done

os_name=${DOTFILES_OS:-$(uname -s)}
case $os_name in
    Darwin|Linux) ;;
    *) die "unsupported operating system: $os_name" ;;
esac

if test "$from_checkout" -eq 0; then
    if ! command -v git >/dev/null 2>&1; then
        if test "$os_name" = Linux; then
            sudo apt-get update
            sudo apt-get install -y ca-certificates curl git
        else
            command -v brew >/dev/null 2>&1 || \
                NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
            brew install git
        fi
    fi

    if test -d "$base_source/.git"; then
        git -C "$base_source" pull --ff-only
    elif test -e "$base_source"; then
        die "base source exists but is not a Git repository: $base_source"
    else
        mkdir -p "$(dirname "$base_source")"
        git clone "$base_url" "$base_source"
    fi

    set -- --from-checkout
    test -z "$overlay_url" || set -- "$@" --overlay "$overlay_url"
    test "$non_interactive" -eq 0 || set -- "$@" --non-interactive
    test "$skip_shell_change" -eq 0 || set -- "$@" --skip-shell-change
    exec "$base_source/bootstrap.sh" "$@"
fi

repo_root=$(unset CDPATH; cd -- "$(dirname -- "$0")" && pwd)
. "$repo_root/scripts/install-common.sh"

if test "${DOTFILES_SKIP_PACKAGES:-0}" -ne 1; then
    case $os_name in
        Darwin) "$repo_root/scripts/install-macos.sh" ;;
        Linux) "$repo_root/scripts/install-ubuntu.sh" ;;
    esac
fi

need git
need chezmoi

if test -n "$overlay_url"; then
    case $overlay_url in
        git@*:*) ;;
        *) die '--overlay requires an SSH Git URL' ;;
    esac

    if test -d "$overlay_source/.git"; then
        git -C "$overlay_source" pull --ff-only
    elif test -e "$overlay_source"; then
        die "overlay source exists but is not a Git repository: $overlay_source"
    else
        mkdir -p "$(dirname "$overlay_source")"
        git clone "$overlay_url" "$overlay_source"
    fi
fi

if test "${DOTFILES_SKIP_APPLY:-0}" -ne 1; then
    chezmoi --source "$repo_root" apply --force
    if test -n "$overlay_url"; then
        chezmoi --source "$overlay_source" apply --force
    fi
fi

test ! -x "$repo_root/scripts/validate.sh" || "$repo_root/scripts/validate.sh"
test ! -x "$overlay_source/scripts/validate-overlay.sh" || "$overlay_source/scripts/validate-overlay.sh"

if test "$non_interactive" -eq 0 && command -v dotfiles-secrets >/dev/null 2>&1; then
    dotfiles-secrets status || dotfiles-secrets provision </dev/tty
fi

if test "$skip_shell_change" -eq 0; then
    fish_path=$(command -v fish)
    current_shell=$(getent passwd "$(id -un)" 2>/dev/null | cut -d: -f7 || true)
    if test "$current_shell" != "$fish_path"; then
        chsh -s "$fish_path"
    fi
fi

note 'installation complete'
