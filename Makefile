.PHONY: install

# The checkout is the source of truth; only replace identical copies.
install:
	@set -eu; \
	repo=$$(pwd -P); \
	link() { \
		src="$$repo/$$1"; \
		dest="$${HOME:?HOME must be set}/$$2"; \
		if [ ! -f "$$src" ]; then \
			printf 'Missing source file: %s\n' "$$src" >&2; \
			return 1; \
		fi; \
		if [ -L "$$dest" ] && [ "$$dest" -ef "$$src" ]; then \
			return 0; \
		elif [ "$$dest" -ef "$$src" ]; then \
			printf 'Refusing to link %s to itself\n' "$$dest" >&2; \
			return 1; \
		elif [ -f "$$dest" ] && [ ! -L "$$dest" ] && cmp -s "$$src" "$$dest"; then \
			ln -sfn "$$src" "$$dest"; \
		elif [ -e "$$dest" ] || [ -L "$$dest" ]; then \
			printf 'Refusing to replace %s; compare it with %s before moving it aside\n' "$$dest" "$$src" >&2; \
			return 1; \
		else \
			mkdir -p "$${dest%/*}"; \
			ln -s "$$src" "$$dest"; \
		fi; \
	}; \
	link .gitignore .gitignore; \
	link .gitconfig .gitconfig; \
	link .tmux.conf .tmux.conf; \
	link .vimrc .vimrc; \
	link AGENT_LOCAL_SWE.md AGENT_LOCAL_SWE.md; \
	link config.fish .config/fish/config.fish; \
	link gruvbox.vim .vim/colors/gruvbox.vim; \
	link zed_settings.json .config/zed/settings.json; \
	for dir in functions conf.d; do \
		for file in fish_"$$dir"/*.fish; do \
			[ -f "$$file" ] || continue; \
			link "$$file" ".config/fish/$$dir/$${file##*/}"; \
		done; \
	done; \
	link claude/CLAUDE.md .claude/CLAUDE.md; \
	link claude/hooks/net-taint.sh .claude/hooks/net-taint.sh; \
	link claude/commands/taint.md .claude/commands/taint.md; \
	link claude/commands/untaint.md .claude/commands/untaint.md; \
	link claude/settings.json .claude/settings.json; \
	link pi/AGENTS.md .pi/agent/AGENTS.md
