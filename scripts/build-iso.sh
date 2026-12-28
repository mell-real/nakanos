#!/bin/sh
set -eu

PROJECT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
BUILD_DIR=${BUILD_DIR:-"$PROJECT_DIR/build"}
ROOTFS="$BUILD_DIR/rootfs"
ROOTFS_ARCHIVE="$BUILD_DIR/nakanos-rootfs-v3.25-x86_64.tar.gz"
ISO_ROOT="$BUILD_DIR/iso-root"
INITRD="$BUILD_DIR/initramfs"
ISO="$BUILD_DIR/nakanos-v3.25-x86_64.iso"
INITRAMFS="$ISO_ROOT/boot/initramfs-nakanos.cpio.gz"

fail() {
    echo "ERROR: $*" >&2
    exit 1
}

[ "$(id -u)" -eq 0 ] || fail "Run this script as root inside Alpine Linux."
[ -f /etc/alpine-release ] || fail "The build host must be Alpine Linux."
[ "$(apk --print-arch)" = "x86_64" ] || fail "The ISO builder currently supports x86_64 only."

if [ ! -d "$ROOTFS" ]; then
    sh "$PROJECT_DIR/scripts/build-rootfs.sh"
fi
sh "$PROJECT_DIR/scripts/check-rootfs.sh" "$ROOTFS"

[ -s "$ROOTFS_ARCHIVE" ] || fail "The rootfs archive is missing: $ROOTFS_ARCHIVE"

# Build-only tools stay outside the target NakanOS root filesystem.
apk add --no-cache --no-scripts linux-lts grub grub-bios grub-efi xorriso mtools cpio gzip busybox-static

[ -s /boot/vmlinuz-lts ] || fail "linux-lts did not provide /boot/vmlinuz-lts."
BUSYBOX=$(command -v busybox.static || true)
[ -n "$BUSYBOX" ] || BUSYBOX=$(find /bin /usr/bin -type f -name 'busybox.static' -print -quit)
[ -n "$BUSYBOX" ] || fail "busybox-static did not provide busybox.static."

rm -rf "$ISO_ROOT" "$INITRD"
mkdir -p "$ISO_ROOT/boot/grub" "$INITRD/bin" "$INITRD/dev" "$INITRD/proc" "$INITRD/sys" "$INITRD/newroot"
mknod -m 600 "$INITRD/dev/console" c 5 1
mknod -m 666 "$INITRD/dev/null" c 1 3

"$BUSYBOX" --list | grep -qx switch_root || fail "The static BusyBox build lacks switch_root."
"$BUSYBOX" --list | grep -qx tar || fail "The static BusyBox build lacks tar."
"$BUSYBOX" --list | grep -qx mount || fail "The static BusyBox build lacks mount."

cp /boot/vmlinuz-lts "$ISO_ROOT/boot/vmlinuz-lts"
cp "$BUSYBOX" "$INITRD/bin/busybox"
chmod 0755 "$INITRD/bin/busybox"
ln -s busybox "$INITRD/bin/sh"
cp "$ROOTFS_ARCHIVE" "$INITRD/rootfs.tar.gz"

cat > "$INITRD/init" <<'INIT_EOF'
#!/bin/sh
set -eu

BB=/bin/busybox
PATH=/bin
export PATH

log() {
    echo "NakanOS initramfs: $*" >/dev/console
    [ ! -c /dev/ttyS0 ] || echo "NakanOS initramfs: $*" >/dev/ttyS0
}

fail() {
    log "FATAL: $*"
    exec "$BB" sh
}

log "starting"
"$BB" mount -t devtmpfs devtmpfs /dev || fail "cannot mount devtmpfs"
log "devtmpfs mounted"
"$BB" mount -t proc proc /proc || fail "cannot mount proc"
log "proc mounted"
"$BB" mount -t sysfs sysfs /sys || fail "cannot mount sysfs"
log "sysfs mounted"
"$BB" mount -t tmpfs -o mode=755 tmpfs /newroot || fail "cannot create temporary root"
log "temporary root mounted; unpacking rootfs"
"$BB" tar -xzf /rootfs.tar.gz -C /newroot || fail "cannot unpack NakanOS rootfs"
log "rootfs unpacked"

"$BB" mkdir -p /newroot/dev /newroot/proc /newroot/sys
"$BB" mount -o move /dev /newroot/dev || fail "cannot move /dev"
"$BB" mount -o move /proc /newroot/proc || fail "cannot move /proc"
"$BB" mount -o move /sys /newroot/sys || fail "cannot move /sys"
log "switching to NakanOS"

exec "$BB" switch_root /newroot /sbin/init
INIT_EOF
chmod 0755 "$INITRD/init"

(
    cd "$INITRD"
    # Store archive paths relative to the initramfs root (init, bin/...),
    # not as ./init. This keeps the kernel's rdinit=/init lookup unambiguous.
    find . -mindepth 1 -print | sed 's#^\./##' | cpio -o -H newc > "$BUILD_DIR/initramfs.cpio"
)
[ -s "$BUILD_DIR/initramfs.cpio" ] || fail "The initramfs cpio archive is empty."
gzip -9 -n -c "$BUILD_DIR/initramfs.cpio" > "$INITRAMFS"
[ -s "$INITRAMFS" ] || fail "The compressed initramfs is empty."
gzip -t "$INITRAMFS" || fail "The initramfs gzip stream is corrupt."
gzip -dc "$INITRAMFS" | cpio -it >/dev/null 2>&1 || fail "The compressed initramfs cpio archive cannot be read."

# BusyBox cpio may print entries with or without a leading ./; normalize them.
cpio -it < "$BUILD_DIR/initramfs.cpio" 2>/dev/null | sed 's#^\./##' > "$BUILD_DIR/initramfs.contents"
grep -qx 'init' "$BUILD_DIR/initramfs.contents" || fail "The initramfs does not contain init."
grep -qx 'rootfs.tar.gz' "$BUILD_DIR/initramfs.contents" || fail "The initramfs does not contain rootfs.tar.gz."

cat > "$ISO_ROOT/boot/grub/grub.cfg" <<'GRUB_EOF'
set default=0
set timeout=5

menuentry "NakanOS v3.25 (Live)" {
    linux /boot/vmlinuz-lts noapic rdinit=/init earlyprintk=serial,ttyS0,115200 console=ttyS0,115200n8 console=tty0 ignore_loglevel loglevel=8 initcall_debug
    initrd /boot/initramfs-nakanos.cpio.gz
}
GRUB_EOF

grub-mkrescue -o "$ISO" "$ISO_ROOT"
[ -s "$ISO" ] || fail "GRUB did not create the ISO image."
xorriso -indev "$ISO" -report_el_torito as_mkisofs 2>&1 | grep -q 'El Torito' || fail "ISO boot catalog validation failed."
xorriso -osirrox on -indev "$ISO" -extract /boot/initramfs-nakanos.cpio.gz "$BUILD_DIR/iso-initramfs-check.cpio.gz" >/dev/null 2>&1 || fail "Could not read the initramfs back from the finished ISO."
cmp "$INITRAMFS" "$BUILD_DIR/iso-initramfs-check.cpio.gz" || fail "The initramfs inside the ISO differs from the built archive."
gzip -t "$BUILD_DIR/iso-initramfs-check.cpio.gz" || fail "The ISO initramfs gzip stream is corrupt."
gzip -dc "$BUILD_DIR/iso-initramfs-check.cpio.gz" | cpio -it 2>/dev/null | sed 's#^\./##' | grep -qx init || fail "The ISO initramfs does not contain /init."

printf '\nNakanOS ISO created: %s\n' "$ISO"
printf 'The ISO boots a live rootfs from RAM and starts Dinit as PID 1.\n'
printf 'BIOS and UEFI boot entries are provided by GRUB.\n'
