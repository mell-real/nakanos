# NakanOS

A lightweight Linux distribution built on Alpine Linux.

> **Status:** Early development. NakanOS is not ready for daily use.

## Goals

- Use Alpine Linux as the base system and `apk` as the package manager.
- Provide a reproducible build process for x86_64 images.
- Keep the base installation small and understandable.
- Use OpenRC for service management.
- Document every project-specific change and build step.

## Project structure

```text
.
├── .github/
│   └── workflows/
├── config/       # NakanOS-specific configuration
├── docs/         # Design and build documentation
├── packages/     # Package lists and package definitions
├── scripts/      # Build and validation helpers
└── Makefile
```

## Current direction

NakanOS is being developed as an Alpine-based distribution, not as a rebrand of Tiny Core Linux. Tiny Core-specific extensions (`.tcz`), boot scripts, and build assumptions are not part of this repository.

The initial target is **x86_64**. Image format, desktop environment, installer, and release process will be defined and tested before being treated as supported.

## Development

The build system is not implemented yet. See [docs/architecture.md](docs/architecture.md) for the initial technical direction.

## License

No license has been selected yet. Until one is added, all rights are reserved by the copyright holder.
