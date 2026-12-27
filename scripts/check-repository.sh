#!/bin/sh
set -eu

required_files="
README.md
Makefile
docs/architecture.md
"

for file in $required_files; do
    if [ ! -f "$file" ]; then
        printf 'Missing required file: %s\n' "$file" >&2
        exit 1
    fi
done

printf 'Repository structure looks OK.\n'
