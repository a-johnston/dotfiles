# Dotfiles

Run `./install.sh` from a permanent, trusted checkout. The installer links missing files and replaces identical copies with symlinks. If it stops on a conflict, compare the two files, keep any changes you want, and back up the conflicting file before rerunning. Files not managed by this repository are left alone.

## Fish

`fish_functions/` and `fish_conf.d/` are linked file by file into `~/.config/fish/functions/` and `~/.config/fish/conf.d/`. The `rustup.fish` snippet expects Rustup's `~/.cargo/env.fish`.

## Agent instructions

`pi/AGENTS.md` and `claude/CLAUDE.md` link to `~/.pi/agent/AGENTS.md` and `~/.claude/CLAUDE.md`, respectively. Both point agents to `~/AGENT_LOCAL_SWE.md` for shared development practices.

## Claude Code

`claude/settings.json` is the full user settings file, not a fragment. If you already use the network-taint hook with an absolute home path, the new settings will differ: both hook entries now resolve the script through `$HOME`. Review and back up your existing settings before installing the link.

The hook needs Bash and `jq`. `/taint` shows the current session's download log; `/untaint` clears the taint after you review the log. Session state under `~/.claude/state/` is not tracked or linked.
