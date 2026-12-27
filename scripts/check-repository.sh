#!/bin/sh
set -eu

required_files="
README.md
Makefile
docs/architecture.md
docs/dinit-integration.md
packages/base.txt
packages/desktop.txt
packages/server.txt
"

for file in $required_files; do
    if [ ! -f "$file" ]; then
        printf 'Missing required file: %s\n' "$file" >&2
        exit 1
    fi
done

if ! grep -Eq '^[[:space:]]*dinit[[:space:]]*$' packages/base.txt; then
    printf 'packages/base.txt must include dinit.\n' >&2
    exit 1
fi

if ! grep -Eq '^[[:space:]]*dinit-shutdown[[:space:]]*$' packages/base.txt; then
    printf 'packages/base.txt must include dinit-shutdown.\n' >&2
    exit 1
fi

printf 'Repository structure and base init package manifest look OK.\n'
