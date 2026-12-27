# NakanOS

A lightweight Linux distribution built on Alpine Linux.

> **Status:** Early development. NakanOS is not ready for daily use.

## Goals

- Use Alpine Linux as the upstream base and `apk` as the package manager.
- Use **dinit** as the default init and service manager.
- Provide separate Desktop and Server editions.
- Provide a reproducible build process for x86_64 images.
- Keep the base installation small and understandable.
- Document project-specific changes and test every boot-critical change.

## Editions

- **NakanOS Desktop** — graphical workstation edition. The desktop environment and display stack are not selected yet.
- **NakanOS Server** — server-oriented edition. Its default service set is not selected yet.

A minimal edition is not currently in scope.

## Project structure

```text
.
├── .github/
│   └── workflows/
├── config/       # NakanOS-specific configuration
├── docs/         # Design and build documentation
├── packages/     # Package manifests for editions
├── scripts/      # Build and validation helpers
└── Makefile
```

## Current technical direction

| Area | Decision |
|---|---|
| Upstream base | Alpine Linux |
| Package manager | apk |
| Init and service manager | dinit |
| Initial architecture | x86_64 |
| Editions | Desktop and Server |

Alpine's package repositories remain the source for system packages. NakanOS will provide its own dinit boot integration and service definitions; it will not assume that OpenRC service scripts can be used directly by dinit.

NakanOS is a new Alpine-based distribution, not a rebrand of Tiny Core Linux. Tiny Core-specific extensions (`.tcz`), boot scripts, and build assumptions are not part of this repository.

## Development status

The repository currently contains project documentation and initial package/build scaffolding. A bootable image is not implemented yet. See [docs/architecture.md](docs/architecture.md) and [docs/dinit-integration.md](docs/dinit-integration.md).

## License

No license has been selected yet. Until one is added, all rights are reserved by the copyright holder.
