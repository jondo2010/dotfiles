#!/bin/sh
set -eu

root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)
fish_bin=$(command -v fish)
test_root=$(mktemp -d)
trap 'test -n "${test_root:-}" && rm -r -- "$test_root"' EXIT HUP INT TERM

mkdir -p "$test_root/bin" "$test_root/homebrew/bin" "$test_root/homebrew/sbin"
# shellcheck disable=SC2016
printf '#!/bin/sh\nprintf "%%s\\n" "$DOTFILES_TEST_OS"\n' >"$test_root/bin/uname"
chmod +x "$test_root/bin/uname"

fish_config=$root/home/dot_config/fish/conf.d/10-env.fish

darwin_path=$(PATH="$test_root/bin:/usr/bin:/bin" \
    DOTFILES_TEST_OS=Darwin \
    DOTFILES_HOMEBREW_PREFIX="$test_root/homebrew" \
    HOME="$test_root" \
    "$fish_bin" --no-config --command "source '$fish_config'; string join : \$PATH")

case :$darwin_path: in
    *:"$test_root/homebrew/bin":*) ;;
    *) echo 'Darwin PATH omits the Homebrew bin directory' >&2; exit 1 ;;
esac

case :$darwin_path: in
    *:"$test_root/homebrew/sbin":*) ;;
    *) echo 'Darwin PATH omits the Homebrew sbin directory' >&2; exit 1 ;;
esac

linux_path=$(PATH="$test_root/bin:/usr/bin:/bin" \
    DOTFILES_TEST_OS=Linux \
    DOTFILES_HOMEBREW_PREFIX="$test_root/homebrew" \
    HOME="$test_root" \
    "$fish_bin" --no-config --command "source '$fish_config'; string join : \$PATH")

case :$linux_path: in
    *:"$test_root/homebrew/bin":*)
        echo 'Linux PATH includes the macOS Homebrew directory' >&2
        exit 1
        ;;
esac
