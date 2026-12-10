#!/bin/sh
set -eu

root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)
test_home=$(mktemp -d)
trap 'test -n "${test_home:-}" && rm -r -- "$test_home"' EXIT HUP INT TERM

mkdir -p "$test_home/bin"
# shellcheck disable=SC2016
printf '#!/bin/sh\nprintf "%%s\\n" "$*" >>"$DOTFILES_TEST_LOG"\n' >"$test_home/bin/sudo"
# shellcheck disable=SC2016
printf '#!/bin/sh\nprintf "fish-entered\\n" >>"$DOTFILES_TEST_LOG"\n' >"$test_home/bin/fish"
chmod +x "$test_home/bin/sudo" "$test_home/bin/fish"
printf '# existing bash configuration\n' >"$test_home/.bashrc"

test_log=$test_home/actions.log
HOME=$test_home \
PATH="$test_home/bin:$PATH" \
DOTFILES_OS=Linux \
DOTFILES_TEST_LOG=$test_log \
DOTFILES_LOGIN_SHELL=/usr/bin/fish \
    "$root/scripts/configure-login-shell.sh"

grep -Fq 'chsh -s /bin/bash' "$test_log"
grep -Fq '# >>> dotfiles fish launcher >>>' "$test_home/.bashrc"

HOME=$test_home \
PATH="$test_home/bin:$PATH" \
DOTFILES_OS=Linux \
DOTFILES_TEST_LOG=$test_log \
DOTFILES_LOGIN_SHELL=/bin/bash \
    "$root/scripts/configure-login-shell.sh"

test "$(grep -Fc '# >>> dotfiles fish launcher >>>' "$test_home/.bashrc")" -eq 1

printf 'printf "noninteractive-ok\\n"\n' | HOME=$test_home bash --noprofile --norc -s | grep -Fq noninteractive-ok

HOME=$test_home \
PATH="$test_home/bin:$PATH" \
DOTFILES_TEST_LOG=$test_log \
    bash --noprofile --rcfile "$test_home/.bashrc" -ic 'printf "codex-payload-ok\\n"' 2>/dev/null |
    grep -Fq codex-payload-ok
