#!/bin/sh
set -eu

mount_if_missing() {
    fs_type=$1
    source=$2
    target=$3
    shift 3

    if ! grep -qs " $target " /proc/mounts; then
        mount -t "$fs_type" "$@" "$source" "$target"
    fi
}

mount_if_missing proc proc /proc
mount_if_missing sysfs sysfs /sys
mount_if_missing devtmpfs devtmpfs /dev
mount_if_missing tmpfs tmpfs /run -o mode=0755,nosuid,nodev
mkdir -p /dev/pts /dev/shm
mount_if_missing devpts devpts /dev/pts -o gid=5,mode=620
mount_if_missing tmpfs tmpfs /dev/shm -o mode=1777,nosuid,nodev

exit 0
