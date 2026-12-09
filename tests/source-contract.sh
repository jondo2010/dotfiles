#!/bin/sh
set -eu

root=$(unset CDPATH; cd -- "$(dirname -- "$0")/.." && pwd)

test "$(cat "$root/.chezmoiroot")" = home
test -d "$root/home"

if rg -n -i 'arm\.com|gitlab\.geo|ais-munich|john\.hughes@arm' "$root" \
    -g '!docs/migration-inventory.md' \
    -g '!tests/source-contract.sh'; then
    echo 'public source contains work-specific data' >&2
    exit 1
fi

if rg -n -i '(password|token|secret)[[:space:]]*[:=][[:space:]]*[^<[:space:]]+' "$root/home"; then
    echo 'public source contains a possible secret value' >&2
    exit 1
fi
