# Dotfiles

This repository contains a portable terminal configuration for macOS and Ubuntu 22.04 or later.

It uses Chezmoi and Fish.

The bootstrap supports an optional private overlay without work-specific content.

## Installation

Use the default branch for convenient installation:

```sh
curl -fsSL https://raw.githubusercontent.com/jondo2010/dotfiles/main/bootstrap.sh | sh
```

Published releases also document a commit-pinned command.

Pass a private overlay through its SSH Git URL:

```sh
curl -fsSL https://raw.githubusercontent.com/jondo2010/dotfiles/main/bootstrap.sh | sh -s -- --overlay SSH_GIT_URL
```

## Commands

- `dotfiles preview` shows pending changes.
- `dotfiles apply` applies both configured sources.
- `dotfiles update` pulls both sources and shows pending changes.
- `dotfiles doctor` checks tools and source repositories.

Set `DOTFILES_NO_ZELLIJ=1` before Fish starts to disable automatic Zellij startup.

Ubuntu keeps Bash as its login shell for POSIX remote-command compatibility.

Interactive Bash sessions immediately enter Fish and then Zellij.
