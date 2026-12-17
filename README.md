# Dotfiles

Run `./install.sh` from a permanent, trusted checkout. The installer links missing paths and replaces identical regular files with symlinks. It leaves conflicts untouched, reports each failure, and tries the remaining links before exiting nonzero if any failed. Compare and back up conflicting files before moving them aside and rerunning the script.

## Fish

`fish_functions/` and `fish_conf.d/` are linked file by file into `~/.config/fish/functions/` and `~/.config/fish/conf.d/`. The `rustup.fish` snippet expects Rustup's `~/.cargo/env.fish`.

## Agent instructions

The installer links `~/.pi/agent/AGENTS.md` to `pi/AGENTS.md` and `~/.claude/CLAUDE.md` to `claude/CLAUDE.md`. Both point agents to `~/AGENT_LOCAL_SWE.md` for shared development practices.

## Shared skills

Add a directory `skills/<name>/` containing `SKILL.md` and any supporting files. Match the frontmatter `name` to the directory name. Run `./install.sh` to link each skill into both `~/.claude/skills/` and `~/.pi/agent/skills/`. Edits in this checkout are shared; unrelated skills and installer-managed directories such as `synced/` stay separate. The installer won't replace an existing skill directory.

If you have the old Claude `~/.claude/skills/workflow/`, compare it with `skills/swe-workflow/` and move the old copy outside the skills directory so both versions don't trigger. Start a new Claude session or run `/reload` in Pi after installing. To invoke explicitly, use `/swe-workflow` in Claude or `/skill:swe-workflow` in Pi.

## Claude Code

`claude/settings.json` is the full user settings file, not a fragment. If you already use the network-taint hook with an absolute home path, the new settings will differ: both hook entries now resolve the script through `$HOME`. Review and back up your existing settings before installing the link.

The hook needs Bash and `jq`. `/taint` shows the current session's download log; `/untaint` clears the taint after you review the log. Session state under `~/.claude/state/` is not tracked or linked.
