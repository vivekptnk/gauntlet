.PHONY: install install-claude install-codex uninstall uninstall-claude uninstall-codex lint

install: install-claude

install-claude:
	./install.sh

install-codex:
	./install.sh --codex

uninstall: uninstall-claude

uninstall-claude:
	./uninstall.sh

uninstall-codex:
	./uninstall.sh --codex

lint:
	shellcheck install.sh uninstall.sh
