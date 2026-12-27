#!/bin/sh
set -eu

EDITION=${NAKANOS_EDITION:-desktop}
[ "$#" -ge 1 ] || {
    echo "Usage: $0 ROOTFS_DIRECTORY" >&2
    exit 2
}
ROOTFS=$1
[ -d "$ROOTFS" ] || {
    echo "Rootfs directory not found: $ROOTFS" >&2
    exit 1
}

fail() {
    echo "ERROR: $*" >&2
    exit 1
}

[ -x "$ROOTFS/bin/busybox" ] || fail "BusyBox is missing."
[ -f "$ROOTFS/etc/dinit.d/boot" ] || fail "Dinit boot target is missing."
[ -f "$ROOTFS/etc/dinit.d/early-filesystems" ] || fail "Early-filesystems service is missing."
[ -x "$ROOTFS/etc/dinit.d/early-filesystems.sh" ] || fail "Early-filesystems script is missing or not executable."
[ -f "$ROOTFS/etc/dinit.d/tty1" ] || fail "TTY1 service is missing."
[ -f "$ROOTFS/etc/dinit.d/ttyS0" ] || fail "Serial console service is missing."
[ -f "$ROOTFS/etc/dinit.d/graphics-modules" ] || fail "Desktop graphics module service is missing."
[ -x "$ROOTFS/usr/local/sbin/nakanos-autologin" ] || fail "Live autologin helper is missing."
grep -q '^nakanos:' "$ROOTFS/etc/passwd" || fail "Live user nakanos is missing."
awk -F: '$1 == "nakanos" && $2 ~ /^[!*]/ { found = 1 } END { exit !found }' "$ROOTFS/etc/shadow" || fail "Live user password must remain locked."
[ -L "$ROOTFS/sbin/init" ] || fail "/sbin/init must be a symlink to Dinit."
INIT_TARGET=$(readlink "$ROOTFS/sbin/init")
case "$INIT_TARGET" in
    /*) INIT_FILE="$ROOTFS$INIT_TARGET" ;;
    *) INIT_FILE="$ROOTFS/sbin/$INIT_TARGET" ;;
esac
[ -x "$INIT_FILE" ] || fail "/sbin/init target is not executable inside the rootfs."
[ -f "$ROOTFS/lib/apk/db/installed" ] || fail "APK package database is missing."
[ -s "$ROOTFS/etc/motd" ] || fail "NakanOS MOTD is missing."
grep -q '/bin/busybox hostname nakanos' "$ROOTFS/usr/local/sbin/nakanos-autologin" || fail "Live autologin must set the NakanOS hostname."
grep -q 'cat /etc/motd' "$ROOTFS/usr/local/sbin/nakanos-autologin" || fail "Live autologin must display the NakanOS MOTD."
grep -q '^PRETTY_NAME="NakanOS"$' "$ROOTFS/etc/os-release" || fail "NakanOS os-release identity is missing."

if grep -Eq '^P:(openrc|busybox-openrc|busybox-mdev-openrc)$' "$ROOTFS/lib/apk/db/installed"; then
    fail "OpenRC package detected in the NakanOS base rootfs."
fi

grep -q '^P:dinit$' "$ROOTFS/lib/apk/db/installed" || fail "Dinit package is not recorded as installed."
grep -q '^P:dinit-shutdown$' "$ROOTFS/lib/apk/db/installed" || fail "Dinit shutdown utilities are missing."

if [ "$EDITION" = "desktop" ]; then
    [ -x "$ROOTFS/usr/bin/startx" ] || fail "X11 startx command is missing from the Desktop rootfs."
    [ -x "$ROOTFS/usr/bin/startlxqt" ] || fail "LXQt session launcher is missing from the Desktop rootfs."
    [ -x "$ROOTFS/usr/bin/openbox" ] || fail "Openbox window manager is missing from the Desktop rootfs."
    [ -s "$ROOTFS/home/nakanos/.xinitrc" ] || fail "LXQt X11 session file is missing."
    [ -x "$ROOTFS/usr/local/sbin/nakanos-load-graphics" ] || fail "Graphics module loader is missing."
    grep -q '^P:linux-lts
    [ -x "$ROOTFS/usr/bin/fastfetch" ] || fail "Fastfetch is missing from the Desktop rootfs."
    grep -q '^P:fastfetch$' "$ROOTFS/lib/apk/db/installed" || fail "Fastfetch package is not recorded as installed."
    [ -s "$ROOTFS/usr/share/nakanos/fastfetch/naku.ans" ] || fail "Naku Fastfetch logo is missing."
    [ -s "$ROOTFS/etc/fastfetch/config.jsonc" ] || fail "NakanOS Fastfetch config is missing."
    grep -q 'Based on Alpine Linux' "$ROOTFS/etc/fastfetch/config.jsonc" || fail "Fastfetch must identify Alpine as the technical base."
fi

echo "NakanOS rootfs checks passed."
 "$ROOTFS/lib/apk/db/installed" || fail "Linux LTS modules are missing from the Desktop rootfs."
    grep -q '^P:xorg-server
    [ -x "$ROOTFS/usr/bin/fastfetch" ] || fail "Fastfetch is missing from the Desktop rootfs."
    grep -q '^P:fastfetch$' "$ROOTFS/lib/apk/db/installed" || fail "Fastfetch package is not recorded as installed."
    [ -s "$ROOTFS/usr/share/nakanos/fastfetch/naku.ans" ] || fail "Naku Fastfetch logo is missing."
    [ -s "$ROOTFS/etc/fastfetch/config.jsonc" ] || fail "NakanOS Fastfetch config is missing."
    grep -q 'Based on Alpine Linux' "$ROOTFS/etc/fastfetch/config.jsonc" || fail "Fastfetch must identify Alpine as the technical base."
fi

echo "NakanOS rootfs checks passed."
 "$ROOTFS/lib/apk/db/installed" || fail "X.Org server is missing from the Desktop rootfs."
    grep -q '^P:lxqt-session
    [ -x "$ROOTFS/usr/bin/fastfetch" ] || fail "Fastfetch is missing from the Desktop rootfs."
    grep -q '^P:fastfetch$' "$ROOTFS/lib/apk/db/installed" || fail "Fastfetch package is not recorded as installed."
    [ -s "$ROOTFS/usr/share/nakanos/fastfetch/naku.ans" ] || fail "Naku Fastfetch logo is missing."
    [ -s "$ROOTFS/etc/fastfetch/config.jsonc" ] || fail "NakanOS Fastfetch config is missing."
    grep -q 'Based on Alpine Linux' "$ROOTFS/etc/fastfetch/config.jsonc" || fail "Fastfetch must identify Alpine as the technical base."
fi

echo "NakanOS rootfs checks passed."
 "$ROOTFS/lib/apk/db/installed" || fail "LXQt session package is missing from the Desktop rootfs."
    [ -x "$ROOTFS/usr/bin/fastfetch" ] || fail "Fastfetch is missing from the Desktop rootfs."
    grep -q '^P:fastfetch$' "$ROOTFS/lib/apk/db/installed" || fail "Fastfetch package is not recorded as installed."
    [ -s "$ROOTFS/usr/share/nakanos/fastfetch/naku.ans" ] || fail "Naku Fastfetch logo is missing."
    [ -s "$ROOTFS/etc/fastfetch/config.jsonc" ] || fail "NakanOS Fastfetch config is missing."
    grep -q 'Based on Alpine Linux' "$ROOTFS/etc/fastfetch/config.jsonc" || fail "Fastfetch must identify Alpine as the technical base."
fi

echo "NakanOS rootfs checks passed."
