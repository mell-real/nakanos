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
- `tty1`: starts a BusyBox virtual-console getty;
- `ttyS0`: starts a BusyBox serial-console getty for headless systems and VM testing.

The repository includes a live ISO pipeline using the Alpine Linux LTS kernel,
a custom RAM-root initramfs, and GRUB for BIOS/UEFI. The initramfs unpacks the
rootfs into tmpfs and then executes Dinit. QEMU serial-console boot validation
is wired into CI; physical hardware, shutdown/reboot, service readiness,
networking, and graphics still need integration tests.

See [dinit-integration.md](dinit-integration.md).

## Editions

### Desktop

The Desktop profile uses LXQt on X11 with Openbox as its window manager. X.Org and xinit provide the graphical session; the live user starts it manually with `startx`. A display manager and automatic graphical login are not included yet.

### Server

The Server edition will prioritize remote administration and a small default
service set. SSH implementation, network configuration, firewall defaults,
and enabled services remain open.

A minimal edition is not currently planned.

## Package layout

- `packages/base.txt`: intentional additions to the shared base.
- `packages/desktop.txt`: LXQt/X11 Desktop package selections.
- `packages/server.txt`: Server-specific package selections (to be defined).

The rootfs builder installs lower-level Alpine base packages directly. It does
not install `alpine-base`, because that metapackage currently pulls in OpenRC.
This avoids bringing in the OpenRC service manager by dependency, but does not
yet constitute a complete audit of every optional Alpine package.

## Build strategy

The initial rootfs and live ISO builders are in `scripts/`. The ISO is a live,
RAM-backed environment; it is not an installer and does not provide persistent
installation yet.

The next milestones are:
1. Complete QEMU and real-hardware boot validation.
2. Implement shutdown and reboot integration.
3. Add separate Desktop and Server package profiles.
4. Add persistent installation and storage setup.

Do not publish an image as bootable until it passes a clean VM boot and
shutdown/reboot tests.
