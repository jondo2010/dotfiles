if status is-interactive
    fish_vi_key_bindings
    command -q starship; and starship init fish | source
end
