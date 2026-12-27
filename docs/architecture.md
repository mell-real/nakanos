# NakanOS architecture

## Base system

NakanOS uses Alpine Linux as its upstream base. The project should rely on Alpine's
package repositories and `apk` rather than introducing a separate package manager.

## Init and services

The initial design follows Alpine's default OpenRC service model. Any custom service
must include a clear reason, configuration, and enablement instructions.

## Build strategy

The build process should use Alpine-supported tooling and documented package sources.
Before choosing an ISO-generation workflow, compare the maintained Alpine image-building
options (including Alpine's `mkimage` tooling) and pin the relevant versions.

Builds should be reproducible where practical:
- record the Alpine release and repository branches;
- keep package selections in version-controlled files;
- separate host build dependencies from target packages;
- validate generated images before publishing them.

## Initial target

- Architecture: x86_64
- Base: Alpine Linux
- Init: OpenRC
- Package manager: apk

## Decisions still required

- Minimum supported Alpine release
- BIOS and UEFI boot support
- CLI-only or graphical default image
- Desktop environment, if any
- Installer choice
- Release and signing strategy
