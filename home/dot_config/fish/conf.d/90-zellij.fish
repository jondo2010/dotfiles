if not set -q TERM_PROGRAM; or test "$TERM_PROGRAM" != vscode
    if status is-interactive \
            && test (uname -s) = Darwin \
            && command -q zellij \
            && not set -q ZELLIJ \
            && not set -q DOTFILES_NO_ZELLIJ \
            && test "$TERM" != dumb
        exec zellij attach --create main
    end
end
