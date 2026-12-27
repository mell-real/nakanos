# NakanOS

NakanOS is an Alpine Linux-based distribution project.

> **Development status:** Experimental. The project now contains an initial Alpine root-filesystem builder and Dinit boot-service sources. A bootable ISO is not available yet.

## Project goals

- Use Alpine Linux as the upstream base.
- Keep `apk` as the system package manager.
- Use **dinit** as PID 1 and the service manager.
- Provide separate Desktop and Server editions.
- Target x86_64 first.
- Keep builds documented and test boot-critical changes in a virtual machine.

## Planned editions

- **NakanOS Desktop** — graphical workstation edition. The desktop environment and graphical stack are not selected yet.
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
├── scripts/            # Rootfs builder and validation
└── Makefile
```

## Build the first root filesystem

Run the build on an x86_64 Alpine Linux host as root. Supply a SHA-512 crypt password hash through `ROOT_PASSWORD_HASH`; no default password is embedded.

See [Building NakanOS](docs/building.md) for the exact commands and output paths.

The current build creates a rootfs directory and a compressed rootfs archive. It does **not** yet create a bootable ISO: kernel, initramfs, bootloader, shutdown testing, and QEMU validation are still required.

## Development status

Implemented source:
- Alpine v3.25 x86_64 rootfs assembly script
- Base package manifest with Dinit and shutdown utilities
- Dinit boot target, early virtual-filesystem mounts, and first console getty
- Rootfs validation script and CI shell/repository checks

Not implemented yet:
- Bootable ISO and installer
- Validated kernel/initramfs and shutdown/reboot path
- Desktop and Server package profiles
- Network, logging, and hardware service integration
- QEMU boot test and release artifacts

## License

No license has been selected yet. All rights are reserved by the copyright holder until a license is added.
