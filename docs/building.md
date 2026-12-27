# Building the NakanOS root filesystem

## Current target

The first build target is an x86_64 Alpine v3.25 root filesystem with Dinit as
PID 1. Alpine's package manager remains `apk`.

Alpine v3.25 provides `dinit` and `dinit-shutdown` in its community
repository for x86_64. The builder deliberately avoids the `alpine-base`
metapackage because its current dependency set pulls OpenRC-related packages.
Instead, it installs lower-level Alpine base packages and the Dinit packages
from `packages/base.txt`.

This stage creates a rootfs directory and archive. It is not a finished
distribution image: kernel, initramfs, bootloader, installer, and VM boot
validation are still separate work.

## Local build

Use an x86_64 Alpine Linux host with network access and root privileges.

For a local build, you may provide a SHA-512 crypt password hash generated
locally (for example with `openssl passwd -6`). The hash is not written to git.

```sh
export ROOT_PASSWORD_HASH='<sha512-crypt-hash>'
make rootfs
make check-rootfs
```

If `ROOT_PASSWORD_HASH` is omitted, the builder keeps the root account locked.
That is the mode used for automated builds; do not assume the generated rootfs
is ready for interactive login.

The build script refuses to overwrite an existing `build/rootfs` directory.
Remove that directory deliberately before starting a fresh build.

## Output

- `build/rootfs/` — unpacked target filesystem.
- `build/nakanos-rootfs-v3.25-x86_64.tar.gz` — compressed rootfs archive.
- `build/packages-v3.25-x86_64.txt` — installed package inventory.

The package inventory records the package versions selected from the v3.25
repositories at build time. Repository branch pinning is not the same as a
frozen repository snapshot, so fully reproducible package resolution remains
future work.

## Automated build

GitHub Actions builds the same rootfs in an Alpine 3.25 container and publishes
the rootfs archive and package inventory as workflow artifacts when the build
succeeds.

## Implementation notes

- The builder does not install `alpine-base`, whose current dependency closure
  includes OpenRC.
- It installs Alpine base components, BusyBox, musl, Dinit, and Dinit shutdown
  utilities directly.
- The rootfs contains Dinit services for early virtual filesystems and a
  BusyBox console getty.
- No default root password is embedded.
- The generated archive is not called bootable until kernel, initramfs,
  shutdown/reboot, and QEMU tests pass.
