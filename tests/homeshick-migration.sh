#!/bin/sh
set -eu

root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)
test_home=$(mktemp -d)
trap 'test -n "${test_home:-}" && rm -r -- "$test_home"' EXIT HUP INT TERM

legacy=$test_home/.homesick/repos/dotfiles/home
mkdir -p "$legacy/.config/nvim" "$test_home/.config/nvim" "$test_home/unrelated"
printf 'legacy\n' >"$legacy/.config/nvim/init.vim"
printf 'unrelated\n' >"$test_home/unrelated/file"
ln -s ../../.homesick/repos/dotfiles/home/.config/nvim/init.vim "$test_home/.config/nvim/init.vim"
ln -s unrelated/file "$test_home/unrelated-link"
printf 'regular\n' >"$test_home/.curlrc"

HOME=$test_home "$root/scripts/migrate-homeshick.sh" >/dev/null

test ! -e "$test_home/.config/nvim/init.vim"
test -L "$test_home/unrelated-link"
test -f "$test_home/.curlrc"
