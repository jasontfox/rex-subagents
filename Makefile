PREFIX ?= $(HOME)/.local
BINDIR ?= $(PREFIX)/bin
export CODEX_CONFIG_DIR
export REX_SUBAGENTS_GHOSTTY_THEME := $(value GHOSTTY_THEME)
unexport GHOSTTY_THEME

.PHONY: install install-executable install-hooks install-instructions agents
install:
	@python3 ./rex-subagents install-executable --configure-theme -- "$(DESTDIR)$(BINDIR)"

install-executable:
	@python3 ./rex-subagents install-executable -- "$(DESTDIR)$(BINDIR)"

install-hooks: $(if $(filter install,$(MAKECMDGOALS)),install,install-executable)
	@"$(DESTDIR)$(BINDIR)/rex-subagents" install-hooks --destdir "$(DESTDIR)" --executable "$(BINDIR)/rex-subagents"

install-instructions: $(filter install,$(MAKECMDGOALS))
	@python3 ./rex-subagents install-instructions --destdir "$(DESTDIR)" --project-dir "$(PROJECT_DIR)"

agents: install-hooks install-instructions
