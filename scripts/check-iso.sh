#!/bin/sh
set -eu

ISO=${1:-}
[ -n "$ISO" ] || { echo "Usage: $0 ISO_FILE" >&2; exit 2; }
[ -s "$ISO" ] || { echo "ISO file is missing or empty: $ISO" >&2; exit 1; }
command -v xorriso >/dev/null 2>&1 || { echo "xorriso is required." >&2; exit 1; }
REPORT=$(xorriso -indev "$ISO" -report_el_torito as_mkisofs 2>&1)
printf '%s\n' "$REPORT" | grep -q 'El Torito' || { echo "No El Torito boot catalog found." >&2; exit 1; }
printf '%s\n' "$REPORT" | grep -E 'El Torito|UEFI|BIOS' || true
echo "NakanOS ISO structure check passed."
