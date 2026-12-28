if set -q TERM_PROGRAM; and test "$TERM_PROGRAM" = vscode
    return
end

if status is-interactive \
        && test (uname -s) = Darwin \
        && command -q zellij \
        && not set -q ZELLIJ \
        && not set -q DOTFILES_NO_ZELLIJ \
        && test "$TERM" != dumb
    exec zellij attach --create main
end
