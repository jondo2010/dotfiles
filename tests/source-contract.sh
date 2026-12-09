#!/bin/sh
set -eu

root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)

test "$(cat "$root/.chezmoiroot")" = home
test -d "$root/home"

if git -C "$root" grep -n -i -E \
    'arm\.com|gitlab\.geo|ais-munich|john\.hughes@arm' -- \
    . \
    ':(exclude)docs/migration-inventory.md' \
    ':(exclude)tests/source-contract.sh'; then
    echo 'public source contains work-specific data' >&2
    exit 1
fi

if git -C "$root" grep -n -i -E \
    '(password|token|secret)[[:space:]]*[:=][[:space:]]*[^<[:space:]]+' -- home; then
    echo 'public source contains a possible secret value' >&2
    exit 1
fi
