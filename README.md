# NakanOS

NakanOS is an Alpine Linux-based distribution project.

> **Development status:** Experimental. No bootable NakanOS image is available yet. Do not use this project as a daily-driver operating system.

## Project goals

- Use Alpine Linux as the upstream base.
- Keep `apk` as the system package manager.
- Use **dinit** as PID 1 and the service manager in the Desktop and Server editions.
- Maintain separate Desktop and Server package selections.
- Target x86_64 first.
- Build images reproducibly and test boot-critical changes in a virtual machine.

## Planned editions

- **NakanOS Desktop** — a graphical workstation edition. The desktop environment, display stack, audio stack, and graphical login manager have not yet been selected.
- **NakanOS Server** — a server-oriented edition with a deliberately small default service set. Networking and remote-administration defaults are still to be selected.

A separate minimal edition is not currently in scope.

## Technology decisions

| Component | Current decision |
|---|---|
| Upstream distribution | Alpine Linux |
| Package manager | `apk` |
| Init and service manager | `dinit` |
| Initial architecture | x86_64 |
| Editions | Desktop and Server |

OpenRC is not the planned service manager. Alpine packages and dependencies must be audited carefully: NakanOS must not assume that OpenRC service scripts are compatible with dinit, nor remove OpenRC-related packages until the selected Alpine base and package dependency closure have been checked.

## Repository layout

```text
.
├── .github/workflows/  # CI checks
├── docs/               # Architecture and integration notes
├── packages/           # Base, Desktop, and Server package manifests
├── scripts/            # Repository validation and build helpers
└── Makefile
```

## Current implementation status

The repository currently contains the initial architecture, package manifests, and repository checks. The dinit boot service graph, root filesystem builder, installer, and bootable ISO are **not implemented yet**.

Start with:

- [Architecture](docs/architecture.md)
- [dinit integration plan](docs/dinit-integration.md)

Do not treat a package manifest as proof that a package is available for every Alpine branch or architecture. The build must pin an Alpine release and verify package availability before producing an image.

## License

No license has been selected yet. All rights are reserved by the copyright holder until a license is added.
