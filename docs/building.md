# Building the NakanOS root filesystem

## Current target

The first build target is an x86_64 Alpine v3.25 root filesystem with Dinit as
PID 1. Alpine's package manager remains `apk`.

Alpine v3.25 publishes `dinit` and `dinit-shutdown` in the community
repository for x86_64. The `alpine-base` metapackage currently depends on
OpenRC-related packages, so the initial builder deliberately installs the
lower-level base packages instead of `alpine-base`.

This is an initial rootfs assembly stage, not a finished distribution image.
It does not yet include a kernel, initramfs, bootloader, installer, desktop, or
server profile.

## Build host

Use an x86_64 Alpine Linux host with network access and root privileges.

Generate a SHA-512 crypt password hash on the build host (for example with
`openssl passwd -6`) and pass it through the environment. Never commit the
hash or a plaintext password.

```sh
export ROOT_PASSWORD_HASH='<sha512-crypt-hash>'
make rootfs
make check-rootfs
```

The build script refuses to overwrite an existing `build/rootfs` directory.
Remove that directory deliberately before starting a fresh build.

## Output

- `build/rootfs/` — unpacked target filesystem.
- `build/nakanos-rootfs-v3.25-x86_64.tar.gz` — rootfs archive.
- `build/packages-v3.25-x86_64.txt` — installed package inventory.

The package inventory records the exact package versions selected from the
v3.25 repositories at build time. Repository branch pinning is not the same as
a frozen repository snapshot, so fully reproducible package resolution is still
future work.

## Important implementation notes

- The builder does not install Alpine's `alpine-base` metapackage because its
  dependency closure pulls in OpenRC.
- It installs `alpine-baselayout`, `alpine-release`, `apk-tools`, BusyBox,
  musl, Dinit, and Dinit shutdown utilities directly.
- The rootfs receives a Dinit `boot` target and a BusyBox getty service.
- The root password hash is supplied by the builder and is never stored in git.
- The generated archive is not advertised as bootable until a kernel,
  initramfs, shutdown path, and QEMU boot test have been completed.
