# Homeshick migration inventory

| Legacy path | Disposition | Replacement |
| --- | --- | --- |
| `.alias` | Curate | Relevant abbreviations move to Fish. |
| `.config/Code/User/keybindings.json` | Exclude | Desktop application configuration is outside scope. |
| `.config/Code/User/settings.json` | Exclude | Desktop application configuration is outside scope. |
| `.config/alacritty/alacritty.toml` | Exclude | Desktop application configuration is outside scope. |
| `.config/fish/config.fish` | Replace | Use guarded Starship initialization. |
| `.config/fish/conf.d/abbr.fish` | Curate | Keep safe, current abbreviations. |
| `.config/fish/fish_variables` | Exclude | Fish generates this machine state. |
| `.config/fish/functions/fish_user_key_bindings.fish` | Exclude | The function is empty. |
| `.config/nvim/.gitignore` | Exclude | The new configuration creates no local bundle directory. |
| `.config/nvim/autoload/plug.vim` | Exclude | The new configuration uses no plugin manager. |
| `.config/nvim/init.vim` | Replace | Use a small Lua configuration. |
| `.config/starship.toml` | Curate | Keep a portable prompt without font-specific symbols. |
| `.config/zellij/config.kdl` | Curate | Keep one current KDL configuration. |
| `.config/zellij/config.yaml` | Exclude | This duplicates the KDL configuration. |
| `.curlrc` | Exclude | It contains obsolete browser impersonation. |
| `.gdbinit` | Exclude | It contains machine-specific Python paths. |
| `.gitconfig` | Split | Shared behavior stays public. Work identity moves to the overlay. |
| `.ssh/config` | Split | Generic behavior stays public. Work hosts move to the overlay. |
| `.wgetrc` | Exclude | It contains obsolete browser impersonation and unsafe crawler defaults. |

## Uncommitted legacy files

| Legacy path | Relevant migration |
| --- | --- |
| `.config/alacritty/alacritty.toml` | None. |
| `.config/fish/fish_variables` | None. |
| `.gdbinit` | None. |
| `.gitconfig` | Preserve current credential-helper intent without credential values. |
| `.ssh/config` | Migrate only approved hosts through the private overlay. |
