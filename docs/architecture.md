# NakanOS architecture

## Base system

NakanOS uses Alpine Linux v3.25 as its initial upstream base. Alpine repositories
and `apk` remain the package source and package manager. The initial target
architecture is x86_64.

The build uses the stable v3.25 repository branches. Package versions are
recorded in the generated build inventory; a frozen repository snapshot and
fully reproducible package resolution remain future work.

## Init and service management

**Dinit is the planned PID 1 and service manager** for both Desktop and Server
editions. OpenRC is not the target service manager.

Alpine provides `dinit` and `dinit-shutdown` in the v3.25 community repository
for x86_64. The rootfs builder installs these packages explicitly. It avoids
the `alpine-base` metapackage because its current dependency closure includes
OpenRC and OpenRC-specific BusyBox packages.

The current Dinit source set includes:
- `boot`: the system startup target;
- `early-filesystems`: mounts procfs, sysfs, devtmpfs, run, devpts, and shared memory;
- `tty1`: starts a BusyBox console getty.

These service definitions are initial implementation, not yet validated by a
real VM boot. Service readiness, device handling, logging, networking,
shutdown, and reboot still need integration tests.

See [dinit-integration.md](dinit-integration.md).

## Editions

### Desktop

The Desktop edition will include a graphical session. Desktop environment,
display server/protocol, display manager, audio stack, and network management
choices remain open.

### Server

The Server edition will prioritize remote administration and a small default
service set. SSH implementation, network configuration, firewall defaults,
and enabled services remain open.

A minimal edition is not currently planned.

## Package layout

- `packages/base.txt`: intentional additions to the shared base.
- `packages/desktop.txt`: Desktop-specific package selections (to be defined).
- `packages/server.txt`: Server-specific package selections (to be defined).

The rootfs builder installs lower-level Alpine base packages directly. It does
not install `alpine-base`, because that metapackage currently pulls in OpenRC.
This avoids bringing in the OpenRC service manager by dependency, but does not
yet constitute a complete audit of every optional Alpine package.

## Build strategy

The first milestone is an Alpine v3.25 x86_64 rootfs archive. The repository
contains the builder and validation scripts in `scripts/`.

The next milestones are:
1. Validate the rootfs and Dinit service graph in QEMU.
2. Add the kernel, initramfs, and bootloader.
3. Implement shutdown and reboot integration.
4. Add separate Desktop and Server package profiles.
5. Produce and test installable images.

Do not publish an image as bootable until it passes a clean VM boot and
shutdown/reboot tests.
