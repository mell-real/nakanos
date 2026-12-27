.PHONY: help check rootfs check-rootfs clean

help:
	@echo "NakanOS development targets:"
	@echo "  make check        - run repository sanity checks"
	@echo "  make rootfs       - assemble an Alpine v3.25 x86_64 rootfs (run as root on Alpine)"
	@echo "  make check-rootfs - validate build/rootfs after assembly"
	@echo "  make clean        - remove generated build output"

check:
	@sh ./scripts/check-repository.sh

rootfs:
	@sh ./scripts/build-rootfs.sh

check-rootfs:
	@sh ./scripts/check-rootfs.sh build/rootfs

clean:
	@rm -rf build
