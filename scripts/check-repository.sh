#!/bin/sh
set -eu

required_files="
README.md
Makefile
assets/naku-fastfetch.ans
docs/architecture.md
docs/dinit-integration.md
docs/building.md
packages/base.txt
packages/desktop.txt
packages/server.txt
config/dinit/boot
config/dinit/early-filesystems
config/dinit/early-filesystems.sh
config/dinit/tty1
config/dinit/ttyS0
scripts/build-rootfs.sh
scripts/build-iso.sh
scripts/check-iso.sh
scripts/check-rootfs.sh
"

for file in $required_files; do
    if [ ! -f "$file" ]; then
        printf 'Missing required file: %s\n' "$file" >&2
        exit 1
    fi
done

if ! grep -Eq '^[[:space:]]*fastfetch[[:space:]]*
    printf 'packages/desktop.txt must include Niri as the default compositor.\n' >&2
    exit 1
fi

for package in dinit dinit-shutdown; do
    if ! grep -Eq "^[[:space:]]*$package[[:space:]]*$" packages/base.txt; then
        printf 'packages/base.txt must include %s.\n' "$package" >&2
        exit 1
    fi
done

if grep -Eq '^[[:space:]]*alpine-base[[:space:]]*$' packages/base.txt; then
    printf 'Do not add alpine-base: its current dependency closure pulls OpenRC.\n' >&2
    exit 1
fi

sh -n scripts/build-rootfs.sh scripts/build-iso.sh scripts/check-iso.sh scripts/check-rootfs.sh config/dinit/early-filesystems.sh
printf 'NakanOS source tree, package manifests, and shell syntax look OK.\n'
 packages/desktop.txt; then
    printf 'packages/desktop.txt must include Fastfetch.\\n' >&2
    exit 1
fi

if ! grep -Eq '^[[:space:]]*niri[[:space:]]*
    printf 'packages/desktop.txt must include Niri as the default compositor.\n' >&2
    exit 1
fi

for package in dinit dinit-shutdown; do
    if ! grep -Eq "^[[:space:]]*$package[[:space:]]*$" packages/base.txt; then
        printf 'packages/base.txt must include %s.\n' "$package" >&2
        exit 1
    fi
done

if grep -Eq '^[[:space:]]*alpine-base[[:space:]]*$' packages/base.txt; then
    printf 'Do not add alpine-base: its current dependency closure pulls OpenRC.\n' >&2
    exit 1
fi

sh -n scripts/build-rootfs.sh scripts/build-iso.sh scripts/check-iso.sh scripts/check-rootfs.sh config/dinit/early-filesystems.sh
printf 'NakanOS source tree, package manifests, and shell syntax look OK.\n'
 packages/desktop.txt; then
    printf 'packages/desktop.txt must include Niri as the default compositor.\n' >&2
    exit 1
fi

for package in dinit dinit-shutdown; do
    if ! grep -Eq "^[[:space:]]*$package[[:space:]]*$" packages/base.txt; then
        printf 'packages/base.txt must include %s.\n' "$package" >&2
        exit 1
    fi
done

if grep -Eq '^[[:space:]]*alpine-base[[:space:]]*$' packages/base.txt; then
    printf 'Do not add alpine-base: its current dependency closure pulls OpenRC.\n' >&2
    exit 1
fi

sh -n scripts/build-rootfs.sh scripts/build-iso.sh scripts/check-iso.sh scripts/check-rootfs.sh config/dinit/early-filesystems.sh
printf 'NakanOS source tree, package manifests, and shell syntax look OK.\n'
