#!/bin/sh
set -eu

root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)
test_root=$(mktemp -d)
trap 'test -n "${test_root:-}" && rm -r -- "$test_root"' EXIT HUP INT TERM

mkdir -p "$test_root/bin"
# shellcheck disable=SC2016
printf '#!/bin/sh\nprintf "%%s\\n" "$DOTFILES_TEST_OS"\n' >"$test_root/bin/uname"
# shellcheck disable=SC2016
printf '#!/bin/sh\nprintf "%%s\\n" "$*" >>"$DOTFILES_ZELLIJ_LOG"\n' >"$test_root/bin/zellij"
chmod +x "$test_root/bin/uname" "$test_root/bin/zellij"

fish_config=$root/home/dot_config/fish/conf.d/90-zellij.fish

run_startup() {
    os_name=$1
    term_program=${2:-terminal}
    log=$test_root/$os_name-$term_program.log
    : >"$log"
    PATH="$test_root/bin:$PATH" \
    DOTFILES_TEST_OS=$os_name \
    DOTFILES_ZELLIJ_LOG=$log \
    TERM_PROGRAM=$term_program \
    TERM=xterm-256color \
        fish --no-config --interactive --command "source '$fish_config'; exit" \
        </dev/null >/dev/null 2>&1
}

run_startup Darwin
test "$(cat "$test_root/Darwin-terminal.log")" = 'attach --create main'

run_startup Darwin vscode
test ! -s "$test_root/Darwin-vscode.log"

run_startup Linux
test ! -s "$test_root/Linux-terminal.log"
