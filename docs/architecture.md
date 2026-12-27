# NakanOS architecture

## Base system

NakanOS uses Alpine Linux as its upstream base. Alpine repositories and `apk`
remain the package source and package manager. The initial target architecture is
x86_64.

The exact Alpine release must be pinned before image builds are considered
reproducible. Do not silently track `edge` for release images.

## Init and service management

**dinit is the planned default init and service manager** for both Desktop and
Server editions. OpenRC is not the target service manager.

Alpine packages dinit in its community repository. Package availability must be
checked against the selected Alpine release and architecture during each build.
The image build must explicitly install the dinit runtime and shutdown utilities,
and must verify which OpenRC packages or scripts are pulled in by Alpine
metapackages rather than assuming they can be removed safely.

Dinit service definitions are maintained separately from Alpine OpenRC scripts.
A service is not considered supported until its dependencies, startup order,
readiness behavior, logging, restart policy, and shutdown behavior have been
tested on a booted image.

See [dinit-integration.md](dinit-integration.md).

## Editions

### Desktop

The Desktop edition will include a graphical session. Desktop environment,
display server/protocol, display manager, audio stack, and network management
choices remain open.

### Server

The Server edition will prioritize remote administration and a small default
service set. The SSH implementation, network configuration approach, firewall
defaults, and enabled services remain open.

A minimal edition is not currently planned.

## Package layout

- `packages/base.txt`: packages required by the common NakanOS base.
- `packages/desktop.txt`: Desktop-specific package selections (to be defined).
- `packages/server.txt`: Server-specific package selections (to be defined).

The Alpine base already supplies core tools such as `apk` and BusyBox. Package
manifests should list intentional additions, not duplicate every dependency.

## Build strategy

The build process should use maintained Alpine tooling and documented package
sources. Compare Alpine's supported image-building tools, including `mkimage`,
before selecting and pinning the ISO workflow.

Builds should be reproducible where practical:

- record the Alpine release, repository branches, and repository URLs;
- pin build-tool versions and record package selections;
- separate host build dependencies from target packages;
- keep edition manifests in version control;
- validate the image contents and boot it in a virtual machine before publishing.

## Decisions still required

- Exact Alpine release and repository snapshot policy
- BIOS and UEFI support
- Desktop environment and graphical stack
- Server default services and network configuration
- Installer choice
- Release and image-signing strategy
- Upgrade and rollback strategy
