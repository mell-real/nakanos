# NakanOS

NakanOS is an Alpine Linux-based distribution project.

**Development status:** Experimental. The repository now includes an x86_64 live ISO build pipeline. The image is not considered validated until the QEMU boot job reaches the serial login prompt.

## Project goals

- Use Alpine Linux as the upstream base.
- Keep `apk` as the system package manager.
- Use **dinit** as PID 1 and the service manager.
- Provide separate Desktop and Server editions.
- Target x86_64 first.
- Keep builds documented and test boot-critical changes in a virtual machine.

## Planned editions

- **NakanOS Desktop** — graphical workstation edition with LXQt on X11 and Openbox.
- **NakanOS Server** — server-oriented edition. Its default network and remote-administration services are not selected yet.

A separate minimal edition is not currently in scope.

## Technology decisions

| Component | Current decision |
|---|---|
| Upstream distribution | Alpine Linux v3.25 |
| Package manager | `apk` |
| Init and service manager | `dinit` |
| Initial architecture | x86_64 |
| Editions | Desktop and Server |

OpenRC is not the planned service manager. The initial rootfs builder avoids Alpine's `alpine-base` metapackage because its current dependency set pulls OpenRC-related packages. Instead, it installs lower-level Alpine base packages and the Dinit packages directly.

## Repository layout

```text
.
├── .github/workflows/  # CI checks
├── config/dinit/       # NakanOS Dinit services and early boot
├── docs/               # Architecture and build documentation
├── packages/           # Base, Desktop, and Server package manifests
├── scripts/            # Rootfs, ISO builders, and validation
└── Makefile
```

## Build the live ISO

Run on an x86_64 Alpine Linux host as root:

```sh
make clean
make iso
make check-iso
```

The rootfs builder defaults to the Desktop profile (`NAKANOS_EDITION=desktop`), which installs LXQt, X.Org, Fastfetch, and the Naku terminal logo at `/usr/share/nakanos/fastfetch/naku.ans`. Fastfetch uses the NakanOS logo configuration by default. Use `NAKANOS_EDITION=server` to select the Server profile. The live ISO boots to a console; log in to the live account and run `startx` to launch LXQt. A graphical display manager is not included yet. The GRUB kernel command line includes `noapic` as a compatibility workaround for the QEMU IO-APIC timer panic. The builder downloads the Alpine `linux-lts` kernel and GRUB BIOS/UEFI components, packages the rootfs into a temporary initramfs, and creates a live ISO. At boot, the initramfs unpacks the rootfs into RAM and starts Dinit as PID 1. See [Building NakanOS](docs/building.md) for details.

## Development status

Implemented source:
- Alpine v3.25 x86_64 rootfs assembly script
- Base package manifest with Dinit and shutdown utilities
- Dinit boot target, early virtual-filesystem mounts, and VT/serial console gettys
- x86_64 Linux LTS kernel and GRUB BIOS/UEFI live ISO builder
- QEMU serial-console boot test in CI
- Rootfs validation script and CI shell/repository checks
- Naku ANSI Fastfetch artwork and LXQt Desktop package profile
- QEMU IO-APIC timer workaround (`noapic`) in the live ISO boot entry

Not implemented yet:
- Installer and persistent disk installation
- Shutdown/reboot integration and hardware coverage
- Graphical display manager and automatic graphical login (LXQt is launched manually with `startx`)
- Network, logging, and hardware service integration
- Persistent disk installation and release process

## License

No license has been selected yet. All rights are reserved by the copyright holder until a license is added.
