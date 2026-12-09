#!/bin/sh

die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

note() {
    printf 'dotfiles: %s\n' "$*" >&2
}

need() {
    command -v "$1" >/dev/null 2>&1 || die "required command missing: $1"
}

download() {
    curl --fail --silent --show-error --location "$1" --output "$2"
}

verify_sha256() {
    file=$1
    expected=$2

    if command -v sha256sum >/dev/null 2>&1; then
        printf '%s  %s\n' "$expected" "$file" | sha256sum -c - >/dev/null
    elif command -v shasum >/dev/null 2>&1; then
        printf '%s  %s\n' "$expected" "$file" | shasum -a 256 -c - >/dev/null
    else
        die 'no SHA-256 utility is available'
    fi
}

install_release_binary() {
    binary_name=$1
    artifact_url=$2
    artifact_sha256=$3
    work_dir=$4

    archive=$work_dir/$binary_name.tar.gz
    extract_dir=$work_dir/$binary_name
    mkdir -p "$extract_dir"
    download "$artifact_url" "$archive"
    verify_sha256 "$archive" "$artifact_sha256"
    tar -xzf "$archive" -C "$extract_dir"
    binary_path=$(find "$extract_dir" -type f -name "$binary_name" -print -quit)
    test -n "$binary_path" || die "release archive contains no $binary_name binary"
    sudo install -m 0755 "$binary_path" "/usr/local/bin/$binary_name"
}

install_neovim_release() {
    artifact_url=$1
    artifact_sha256=$2
    version=$3
    work_dir=$4

    archive=$work_dir/neovim.tar.gz
    extract_dir=$work_dir/neovim
    install_dir=/opt/nvim-$version
    mkdir -p "$extract_dir"
    download "$artifact_url" "$archive"
    verify_sha256 "$archive" "$artifact_sha256"
    tar -xzf "$archive" -C "$extract_dir"
    nvim_path=$(find "$extract_dir" -type f -path '*/bin/nvim' -print -quit)
    test -n "$nvim_path" || die 'Neovim archive contains no nvim binary'
    source_root=$(unset CDPATH; cd -- "$(dirname -- "$nvim_path")/.." && pwd)

    if test ! -d "$install_dir"; then
        sudo mkdir -p "$install_dir"
        sudo cp -R "$source_root/." "$install_dir/"
    fi
    test -x "$install_dir/bin/nvim" || die "invalid Neovim installation at $install_dir"
    sudo ln -sfn "$install_dir/bin/nvim" /usr/local/bin/nvim
}
