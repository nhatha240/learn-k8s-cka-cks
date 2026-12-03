SHELL := /bin/bash
BIN_DIR ?= $(HOME)/.local/bin
SH_FILES := $(shell find bin lib cluster questions templates -type f \( -name '*.sh' -o -path 'bin/*' \) 2>/dev/null)

.PHONY: install uninstall doctor lint up status selftest
install:            ## link the lab CLI into ~/.local/bin (no sudo)
	@mkdir -p $(BIN_DIR)
	@ln -sf $(CURDIR)/bin/lab $(BIN_DIR)/lab
	@echo "installed: $(BIN_DIR)/lab"
	@case ":$$PATH:" in *":$(BIN_DIR):"*) ;; *) echo "add to your shell rc: export PATH=\"$(BIN_DIR):\$$PATH\"";; esac
	@$(CURDIR)/bin/lab doctor || true
uninstall:
	@rm -f $(BIN_DIR)/lab && echo "removed $(BIN_DIR)/lab"
doctor:
	@bin/lab doctor
lint:               ## shellcheck every script
	shellcheck -x -P SCRIPTDIR $(SH_FILES)
up:
	bin/lab up
status:
	bin/lab status
selftest:           ## run the full question selftest (hours)
	bin/lab selftest
