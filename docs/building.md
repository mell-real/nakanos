# Building NakanOS

## Target

NakanOS targets Alpine Linux v3.25 on x86_64, with Dinit as PID 1 and apk
as the package manager. The build avoids Alpine's `alpine-base` metapackage
because its current dependency closure pulls OpenRC-related packages.

## Edition profiles

The rootfs builder defaults to the Desktop edition (`NAKANOS_EDITION=desktop`). This installs LXQt, Openbox, X.Org, xinit, and the matching Linux LTS modules from Alpine v3.25. To build the Server profile, set `NAKANOS_EDITION=server` when running the builder. The live ISO starts at a console. Log in to the `nakanos` live account and run `startx` to launch LXQt; a display manager and automatic graphical login are not implemented yet.

## Build a live ISO

Use an x86_64 Alpine Linux v3.25 host with network access and root privileges.
The builder installs GRUB, xorriso, mtools, cpio, and static BusyBox in the build environment. The Desktop profile also includes the matching Linux LTS package and modules in the target rootfs so graphics drivers can be loaded.

```sh
make clean
make iso
make check-iso
```

The build produces:

- `build/rootfs/` — unpacked target filesystem.
- `build/nakanos-rootfs-v3.25-x86_64.tar.gz` — compressed rootfs archive.
- `build/packages-v3.25-x86_64.txt` — installed target package inventory.
- `build/nakanos-v3.25-x86_64.iso` — hybrid GRUB BIOS/UEFI live ISO.

The ISO embeds the rootfs archive in a small custom initramfs. At boot, the
initramfs mounts kernel virtual filesystems, unpacks the rootfs into a 512 MiB
tmpfs, moves `/dev`, `/proc`, and `/sys` into the new root, and executes
`/sbin/init`. That symlink resolves to Dinit. The live root filesystem is
RAM-backed and changes are not persistent across reboot.

A serial getty is included for virtual machines and headless boot testing.
The default root account remains locked; no password is embedded.

## Clean builds

The rootfs builder deliberately refuses to overwrite an existing
`build/rootfs`. Use `make clean` before rebuilding after changing the base
service definitions or package manifest.

## Automated validation

GitHub Actions:
1. Runs repository and shell syntax checks.
2. Builds and validates the rootfs in Alpine 3.25.
3. Builds the BIOS/UEFI ISO.
4. Boots the ISO in QEMU and waits for the serial login prompt.
5. Publishes the ISO as a workflow artifact when the build and boot test pass.

The ISO boot test is an initial virtual-machine smoke test, not full hardware
validation. Shutdown/reboot, persistent installation, networking, graphics,
and physical hardware support remain future work.

## Password handling

If a local interactive login is needed, generate a SHA-512 crypt hash locally
and pass it as `ROOT_PASSWORD_HASH` to the rootfs build. Never commit the hash.
If omitted, root remains locked, which is the CI default.
