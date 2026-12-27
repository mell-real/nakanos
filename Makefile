.PHONY: help check rootfs check-rootfs iso check-iso clean

help:
	@echo "NakanOS development targets:"
	@echo "  make check        - run repository sanity checks"
	@echo "  make rootfs       - assemble an Alpine v3.25 x86_64 root filesystem"
	@echo "  make check-rootfs - validate build/rootfs after assembly"
	@echo "  make iso          - build a BIOS/UEFI live ISO (run as root on Alpine)"
	@echo "  make check-iso    - validate the generated ISO boot catalog"
	@echo "  make clean        - remove generated build output"

check:
	@sh ./scripts/check-repository.sh

rootfs:
	@sh ./scripts/build-rootfs.sh

check-rootfs:
	@sh ./scripts/check-rootfs.sh build/rootfs

iso:
	@sh ./scripts/build-iso.sh

check-iso:
	@sh ./scripts/check-iso.sh build/nakanos-v3.25-x86_64.iso

clean:
	@rm -rf build
