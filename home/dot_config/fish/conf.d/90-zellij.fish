if status is-interactive \
        && command -q zellij \
        && not set -q ZELLIJ \
        && not set -q DOTFILES_NO_ZELLIJ \
        && test "$TERM" != dumb
    exec zellij attach --create main
end
