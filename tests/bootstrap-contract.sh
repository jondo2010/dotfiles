#!/bin/sh
set -eu

root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

"$root/bootstrap.sh" --help >/dev/null

if "$root/bootstrap.sh" --overlay >/dev/null 2>&1; then
    fail 'missing overlay value succeeded'
fi

if DOTFILES_OS=Plan9 "$root/bootstrap.sh" --from-checkout --skip-shell-change >/dev/null 2>&1; then
    fail 'unsupported operating system succeeded'
fi

if ! grep -Fq 'dotfiles-secrets provision </dev/tty' "$root/bootstrap.sh"; then
    fail 'secret provisioning does not use /dev/tty'
fi

# shellcheck disable=SC2016
base_line=$(grep -n 'chezmoi --source "$repo_root" apply' "$root/bootstrap.sh" | cut -d: -f1)
# shellcheck disable=SC2016
overlay_line=$(grep -n 'chezmoi --source "$overlay_source" apply' "$root/bootstrap.sh" | cut -d: -f1)
validate_line=$(grep -n 'scripts/validate.sh' "$root/bootstrap.sh" | cut -d: -f1)
shell_line=$(grep -n 'scripts/configure-login-shell.sh' "$root/bootstrap.sh" | cut -d: -f1)

test "$base_line" -lt "$overlay_line" || fail 'overlay apply precedes base apply'
test "$overlay_line" -lt "$validate_line" || fail 'validation precedes apply'
test "$validate_line" -lt "$shell_line" || fail 'shell change precedes validation'
