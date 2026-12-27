# dinit integration plan

## Decision

NakanOS Desktop and NakanOS Server are planned to boot with dinit as PID 1
and use dinit for service supervision. Alpine's `apk` remains the package
manager. OpenRC is not the intended service manager.

This document is a design and validation checklist, not a claim that the
integration is already complete.

## Package source

Alpine publishes dinit in its community repository for supported branches and
architectures. The build must verify that both `dinit` and `dinit-shutdown`
are available for the exact Alpine release and target architecture.

The build must also inspect the dependency closure of the selected Alpine
base/metapackages. Do not remove OpenRC packages blindly: first identify
packages and scripts required by the chosen base, installer, or other packages.

## Boot responsibilities

Before an image can be considered bootable, the integration must provide and
test all of the following:

1. The kernel command line and initramfs hand off to the intended dinit binary.
2. Essential virtual filesystems are mounted at the correct stage.
3. Device management and required runtime directories are available.
4. A system startup target brings up the required base services in dependency order.
5. A usable console login is started through a getty service.
6. Logging is available early enough to diagnose startup failures.
7. Shutdown, reboot, and poweroff invoke the dinit shutdown utilities correctly.
8. Failed required services produce useful diagnostics and do not leave the system
   in an ambiguous partially-started state.

The exact service graph and service definitions must be based on the selected
Alpine release and verified in a VM. Do not copy OpenRC service scripts into
dinit service files or assume the two formats are compatible.

## Service groups

The intended service graph will be split into reusable groups:

- **Base:** filesystem/runtime preparation, device management, logging, console.
- **Server:** networking, time synchronization, SSH, and only explicitly selected
  server services.
- **Desktop:** networking, seat/session management, display stack, audio, and
  graphical login once those components are selected.

The groups above describe responsibilities, not implemented service definitions.

## Validation checklist

- [ ] Confirm dinit and dinit-shutdown package availability for the pinned Alpine release.
- [ ] Confirm the installed init path and PID 1 handoff in the generated root filesystem.
- [ ] Audit OpenRC package dependencies and remaining OpenRC scripts.
- [ ] Add and validate base dinit service definitions.
- [ ] Confirm console login on a clean boot.
- [ ] Confirm networking starts and stops cleanly.
- [ ] Confirm shutdown and reboot in a VM.
- [ ] Test both Desktop and Server service groups independently.
- [ ] Test a second boot after package upgrades.

## References

- Alpine package index: https://pkgs.alpinelinux.org/packages?name=dinit
- dinit upstream project: https://github.com/davmac314/dinit
