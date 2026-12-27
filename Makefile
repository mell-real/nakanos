.PHONY: help check

help:
	@echo "NakanOS development targets:"
	@echo "  make check  - run repository sanity checks"

check:
	@./scripts/check-repository.sh
