# dinit integration

## Decision

NakanOS uses Dinit as its intended PID 1 and service manager. Alpine's `apk`
remains the package manager. OpenRC is not the target service manager.

## Package source

Alpine v3.25 provides `dinit` and `dinit-shutdown` in the community repository
for x86_64. The rootfs builder installs them explicitly.

The builder intentionally does not install Alpine's `alpine-base` metapackage:
its current dependency set includes `openrc`, `busybox-openrc`, and
`busybox-mdev-openrc`. Lower-level base packages are installed directly
instead. Any additional package must have its dependency closure checked before
it is added to the base.

## Initial service graph

The repository now contains initial Dinit service definitions:

- `config/dinit/boot` — system startup target.
- `config/dinit/early-filesystems` — scripted early mount service.
- `config/dinit/early-filesystems.sh` — mounts procfs, sysfs, devtmpfs,
  `/run`, devpts, and `/dev/shm`.
- `config/dinit/tty1` — BusyBox getty on the first virtual console.

The service graph is source-complete for this first stage but has not yet been
validated by booting the generated rootfs in a VM.

## Remaining validation

- [x] Confirm Dinit packages exist for Alpine v3.25 x86_64.
- [x] Add initial Dinit boot and console service definitions.
- [x] Add rootfs package assembly and static validation scripts.
- [ ] Verify Dinit service files with the installed Dinit checker.
- [ ] Boot the rootfs with a kernel and initramfs in QEMU.
- [ ] Confirm console login on a clean boot.
- [ ] Add and test logging and device-management services.
- [ ] Confirm networking starts and stops cleanly.
- [ ] Confirm shutdown and reboot in a VM.
- [ ] Test Desktop and Server service groups independently.

## References

- Alpine Dinit package: https://pkgs.alpinelinux.org/package/v3.25/community/x86_64/dinit
- Alpine Dinit shutdown package: https://pkgs.alpinelinux.org/package/v3.25/community/x86_64/dinit-shutdown
- Alpine base metapackage: https://pkgs.alpinelinux.org/package/v3.25/main/x86_64/alpine-base
- Dinit upstream: https://github.com/davmac314/dinit
