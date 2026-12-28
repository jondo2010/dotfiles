set -gx EDITOR nvim
set -gx VISUAL nvim

if test (uname -s) = Darwin
    set -l homebrew_prefix /opt/homebrew
    set -q DOTFILES_HOMEBREW_PREFIX; and set homebrew_prefix $DOTFILES_HOMEBREW_PREFIX
    fish_add_path --path $homebrew_prefix/bin $homebrew_prefix/sbin
end

fish_add_path --path $HOME/.local/bin
