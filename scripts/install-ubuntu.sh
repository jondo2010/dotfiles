#!/bin/sh
set -eu

repo_root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)
. "$repo_root/scripts/install-common.sh"
# shellcheck disable=SC1091
. "$repo_root/packages/ubuntu-22.04.env"

# shellcheck disable=SC1091
. /etc/os-release
test "$ID" = ubuntu || die "unsupported Linux distribution: $ID"
ubuntu_major=${VERSION_ID%%.*}
test "$ubuntu_major" -ge 22 || die "Ubuntu 22.04 or later is required: $VERSION_ID"

case $(uname -m) in
    x86_64)
        chezmoi_url=$CHEZMOI_AMD64_URL
        chezmoi_sha=$CHEZMOI_AMD64_SHA256
        starship_url=$STARSHIP_AMD64_URL
        starship_sha=$STARSHIP_AMD64_SHA256
        zellij_url=$ZELLIJ_AMD64_URL
        zellij_sha=$ZELLIJ_AMD64_SHA256
        eza_url=$EZA_AMD64_URL
        eza_sha=$EZA_AMD64_SHA256
        neovim_url=$NEOVIM_AMD64_URL
        neovim_sha=$NEOVIM_AMD64_SHA256
        delta_url=$DELTA_AMD64_URL
        delta_sha=$DELTA_AMD64_SHA256
        ;;
    aarch64|arm64)
        chezmoi_url=$CHEZMOI_ARM64_URL
        chezmoi_sha=$CHEZMOI_ARM64_SHA256
        starship_url=$STARSHIP_ARM64_URL
        starship_sha=$STARSHIP_ARM64_SHA256
        zellij_url=$ZELLIJ_ARM64_URL
        zellij_sha=$ZELLIJ_ARM64_SHA256
        eza_url=$EZA_ARM64_URL
        eza_sha=$EZA_ARM64_SHA256
        neovim_url=$NEOVIM_ARM64_URL
        neovim_sha=$NEOVIM_ARM64_SHA256
        delta_url=$DELTA_ARM64_URL
        delta_sha=$DELTA_ARM64_SHA256
        ;;
    *)
        die "unsupported CPU architecture: $(uname -m)"
        ;;
esac

sudo apt-get update
sudo apt-get install -y ca-certificates curl fd-find fish fzf git jq ripgrep shellcheck tar

tmp_dir=$(mktemp -d)
trap 'test -n "${tmp_dir:-}" && rm -r -- "$tmp_dir"' EXIT HUP INT TERM

install_release_binary chezmoi "$chezmoi_url" "$chezmoi_sha" "$tmp_dir"
install_release_binary starship "$starship_url" "$starship_sha" "$tmp_dir"
install_release_binary zellij "$zellij_url" "$zellij_sha" "$tmp_dir"
install_release_binary eza "$eza_url" "$eza_sha" "$tmp_dir"
install_release_binary delta "$delta_url" "$delta_sha" "$tmp_dir"
install_neovim_release "$neovim_url" "$neovim_sha" "$NEOVIM_VERSION" "$tmp_dir"

if ! command -v fd >/dev/null 2>&1 && command -v fdfind >/dev/null 2>&1; then
    sudo ln -sfn "$(command -v fdfind)" /usr/local/bin/fd
fi

fish_path=$(command -v fish)
if ! grep -Fqx "$fish_path" /etc/shells; then
    printf '%s\n' "$fish_path" | sudo tee -a /etc/shells >/dev/null
fi
