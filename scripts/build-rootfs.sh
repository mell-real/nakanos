#!/bin/sh
set -eu

PROJECT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
BRANCH=${ALPINE_BRANCH:-v3.25}
ARCH=${ALPINE_ARCH:-x86_64}
EDITION=${NAKANOS_EDITION:-desktop}
BUILD_DIR=${BUILD_DIR:-"$PROJECT_DIR/build"}
ROOTFS="$BUILD_DIR/rootfs"
OUTPUT="$BUILD_DIR/nakanos-rootfs-$BRANCH-$ARCH.tar.gz"
REPOSITORY_BASE="https://dl-cdn.alpinelinux.org/alpine"

fail() {
    echo "ERROR: $*" >&2
    exit 1
}

[ "$(id -u)" -eq 0 ] || fail "Run this script as root inside Alpine Linux."
[ -f /etc/alpine-release ] || fail "The build host must be Alpine Linux."
command -v apk >/dev/null 2>&1 || fail "apk is required."
[ "$(apk --print-arch)" = "$ARCH" ] || fail "Host architecture must be $ARCH."
[ "$BRANCH" = "v3.25" ] || fail "Only v3.25 is enabled until another branch is validated."
case "$EDITION" in
    desktop|server) ;;
    *) fail "NAKANOS_EDITION must be desktop or server." ;;
esac
if [ -n "${ROOT_PASSWORD_HASH:-}" ]; then
    case "$ROOT_PASSWORD_HASH" in
        *:*|*\\*|*" "*|*'
'*) fail "ROOT_PASSWORD_HASH contains unsupported characters." ;;
    esac
fi

mkdir -p "$BUILD_DIR"
[ ! -e "$ROOTFS" ] || fail "Remove $ROOTFS before building; the script will not overwrite an existing rootfs."
mkdir -p "$ROOTFS/etc/apk" "$ROOTFS/etc/dinit.d" "$ROOTFS/dev" "$ROOTFS/proc" "$ROOTFS/sys" "$ROOTFS/run" "$ROOTFS/tmp" "$ROOTFS/root" "$ROOTFS/home"
chmod 1777 "$ROOTFS/tmp"

cat > "$ROOTFS/etc/apk/repositories" <<EOF
$REPOSITORY_BASE/$BRANCH/main
$REPOSITORY_BASE/$BRANCH/community
EOF

# Do not install alpine-base: its current dependency set pulls OpenRC.
# Install lower-level Alpine components and the packages selected in base.txt.
set -- alpine-baselayout alpine-release apk-tools busybox musl musl-utils ca-certificates-bundle
while IFS= read -r package || [ -n "$package" ]; do
    case "$package" in
        ""|\#*) continue ;;
        *[!A-Za-z0-9+_.-]*) fail "Invalid package name in packages/base.txt: $package" ;;
    esac
    set -- "$@" "$package"
done < "$PROJECT_DIR/packages/base.txt"

# Desktop is the default image profile. Server builds opt in explicitly.
while IFS= read -r package || [ -n "$package" ]; do
    case "$package" in
        ""|\#*) continue ;;
        *[!A-Za-z0-9+_.-]*) fail "Invalid package name in packages/$EDITION.txt: $package" ;;
    esac
    set -- "$@" "$package"
done < "$PROJECT_DIR/packages/$EDITION.txt"

apk --root "$ROOTFS" --initdb --keys-dir /etc/apk/keys \
    --repositories-file "$ROOTFS/etc/apk/repositories" add "$@"

# Replace upstream identity and login banners with NakanOS branding.
# ID_LIKE preserves compatibility hints for software that recognizes Alpine.
cat > "$ROOTFS/etc/os-release" <<'OS_RELEASE_EOF'
NAME="NakanOS"
PRETTY_NAME="NakanOS"
ID=nakanos
ID_LIKE=alpine
VERSION_ID="rolling"
HOME_URL="https://github.com/mell-real/nakanos"
BUG_REPORT_URL="https://github.com/mell-real/nakanos/issues"
OS_RELEASE_EOF

cat > "$ROOTFS/etc/motd" <<'MOTD_EOF'
 _   _       _                   ___  ____  
| \ | | __ _| | ____ _ _ __   ___/ _ \/ ___| 
|  \| |/ _` | |/ / _` | '_ \ / _ \ | |\___ \ 
| |\  | (_| |   < (_| | | | |  __/ |_| |___) |
|_| \_|\__,_|_|\_\__,_|_| |_|\___|\___/|____/

Welcome to NakanOS Live.
Your system is ready.

Run 'startx' to launch the LXQt desktop, or 'fastfetch' to view system information.
MOTD_EOF

cat > "$ROOTFS/etc/issue" <<'ISSUE_EOF'
NakanOS Live
Kernel \r on \m
ISSUE_EOF
printf 'nakanos\n' > "$ROOTFS/etc/hostname"

DINIT_BIN=$(find "$ROOTFS" -type f -name dinit -print -quit)
[ -n "$DINIT_BIN" ] || fail "The dinit executable was not installed."
DINIT_REL=${DINIT_BIN#"$ROOTFS"}

mkdir -p "$ROOTFS/sbin"
rm -f "$ROOTFS/sbin/init"
ln -s "$DINIT_REL" "$ROOTFS/sbin/init"

install -m 0644 "$PROJECT_DIR/config/dinit/boot" "$ROOTFS/etc/dinit.d/boot"
install -m 0644 "$PROJECT_DIR/config/dinit/early-filesystems" "$ROOTFS/etc/dinit.d/early-filesystems"
install -m 0755 "$PROJECT_DIR/config/dinit/early-filesystems.sh" "$ROOTFS/etc/dinit.d/early-filesystems.sh"
install -m 0644 "$PROJECT_DIR/config/dinit/tty1" "$ROOTFS/etc/dinit.d/tty1"
install -m 0644 "$PROJECT_DIR/config/dinit/ttyS0" "$ROOTFS/etc/dinit.d/ttyS0"

if [ "$EDITION" = "desktop" ]; then
    mkdir -p "$ROOTFS/usr/local/sbin"
    # Load the virtual GPU in QEMU and AMDGPU on supported physical hardware.
    cat > "$ROOTFS/usr/local/sbin/nakanos-load-graphics" <<'GRAPHICS_EOF'
#!/bin/sh
/sbin/modprobe virtio_gpu 2>/dev/null || true
/sbin/modprobe amdgpu 2>/dev/null || true
exit 0
GRAPHICS_EOF
    chmod 0755 "$ROOTFS/usr/local/sbin/nakanos-load-graphics"
    cat > "$ROOTFS/etc/dinit.d/graphics-modules" <<'GRAPHICS_SERVICE_EOF'
# Load available DRM drivers before the graphical session is started.
type = process
command = /usr/local/sbin/nakanos-load-graphics
restart = false
GRAPHICS_SERVICE_EOF
fi


# Dedicated live account. Password auth is locked; tty1 uses a local getty
# helper to enter this account in the disposable RAM-backed live environment.
# Create the live account inside the target rootfs, not on the build host.
chroot "$ROOTFS" /usr/sbin/adduser -D -h /home/nakanos -s /bin/ash nakanos
# adduser -D already creates a locked password entry on Alpine.
mkdir -p "$ROOTFS/usr/local/sbin"
install -m 0755 "$PROJECT_DIR/config/nakanos-autologin" "$ROOTFS/usr/local/sbin/nakanos-autologin"
chroot "$ROOTFS" /bin/chown -R nakanos:nakanos /home/nakanos

if [ "$EDITION" = "desktop" ]; then
    # Start LXQt through startx; use a per-user session file instead of a display manager.
    cat > "$ROOTFS/home/nakanos/.xinitrc" <<'XINITRC_EOF'
#!/bin/sh
exec dbus-run-session startlxqt
XINITRC_EOF
    chmod 0755 "$ROOTFS/home/nakanos/.xinitrc"
    chroot "$ROOTFS" /bin/chown nakanos:nakanos /home/nakanos/.xinitrc
fi

if [ "$EDITION" = "desktop" ]; then
    mkdir -p "$ROOTFS/usr/share/nakanos/fastfetch" "$ROOTFS/etc/fastfetch"
    install -m 0644 "$PROJECT_DIR/assets/naku-fastfetch.ans" "$ROOTFS/usr/share/nakanos/fastfetch/naku.ans"
    cat > "$ROOTFS/etc/fastfetch/config.jsonc" <<'FASTFETCH_EOF'
{
    "logo": {
        "type": "file",
        "source": "/usr/share/nakanos/fastfetch/naku.ans",
        "width": 60,
        "color": {
            "1": "magenta"
        },
        "padding": {
            "right": 2
        }
    },
    "display": {
        "color": {
            "keys": "magenta",
            "title": "magenta"
        }
    },
    "modules": [
        "title",
        "separator",
        "os",
        {
            "type": "custom",
            "format": "Based on Alpine Linux"
        },
        "host",
        "kernel",
        "uptime",
        "packages",
        "shell",
        "terminal",
        "cpu",
        "gpu",
        "memory",
        "break",
        "colors"
    ]
}
FASTFETCH_EOF
fi

[ -x "$ROOTFS/bin/busybox" ] || fail "BusyBox is missing."
chroot "$ROOTFS" /bin/busybox --list | grep -qx getty || fail "BusyBox was built without getty."
chroot "$ROOTFS" /bin/busybox --list | grep -qx login || fail "BusyBox was built without login."

# Never embed a default password. Without an explicit hash, lock root.
[ -f "$ROOTFS/etc/shadow" ] || fail "Alpine did not create /etc/shadow."
grep -q '^root:' "$ROOTFS/etc/shadow" || fail "The root account is missing from /etc/shadow."
ROOT_HASH=${ROOT_PASSWORD_HASH:-!}
case "$ROOT_HASH" in
    *:*|*\\*|*" "*|*'
'*) fail "ROOT_PASSWORD_HASH contains unsupported characters." ;;
esac
awk -F: -v hash="$ROOT_HASH" 'BEGIN { OFS = ":" } $1 == "root" { $2 = hash } { print }' \
    "$ROOTFS/etc/shadow" > "$ROOTFS/etc/shadow.nakanos"
mv "$ROOTFS/etc/shadow.nakanos" "$ROOTFS/etc/shadow"
chmod 600 "$ROOTFS/etc/shadow"

printf 'NakanOS %s rootfs package set:\n' "$EDITION"
apk --root "$ROOTFS" info -v | sort > "$BUILD_DIR/packages-$BRANCH-$ARCH.txt"
cat "$BUILD_DIR/packages-$BRANCH-$ARCH.txt"

tar -C "$ROOTFS" --numeric-owner -czf "$OUTPUT" .
printf '\nRoot filesystem archive created: %s\n' "$OUTPUT"
printf 'This is a rootfs archive, not a bootable ISO. Kernel, initramfs, and VM boot validation are separate stages.\n'
