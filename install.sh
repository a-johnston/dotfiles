#!/bin/sh
set -eu

: "${HOME:?HOME must be set}"
repo=$(CDPATH= cd -P "$(dirname "$0")" && pwd -P)

# The checkout is the source of truth; only replace identical regular files.
link() {
    src="$repo/$1"
    dest="$HOME/$2"
    if [ ! -f "$src" ] && [ ! -d "$src" ]; then
        printf 'Missing source: %s\n' "$src" >&2
        return 1
    fi
    if [ "$dest" -ef "$src" ]; then
        [ -L "$dest" ] && return 0
        printf 'Refusing to link %s to itself\n' "$dest" >&2
        return 1
    elif [ -f "$src" ] && [ -f "$dest" ] && [ ! -L "$dest" ] && cmp -s "$src" "$dest"; then
        ln -sf "$src" "$dest"
    elif [ -e "$dest" ] || [ -L "$dest" ]; then
        printf 'Refusing to replace %s; compare it with %s before moving it aside\n' "$dest" "$src" >&2
        return 1
    else
        mkdir -p "${dest%/*}"
        ln -s "$src" "$dest"
    fi
}

link .gitignore .gitignore
link .gitconfig .gitconfig
link .tmux.conf .tmux.conf
link .vimrc .vimrc
link AGENT_LOCAL_SWE.md AGENT_LOCAL_SWE.md
link config.fish .config/fish/config.fish
link gruvbox.vim .vim/colors/gruvbox.vim
link zed_settings.json .config/zed/settings.json

for dir in functions conf.d; do
    for file in "$repo"/fish_"$dir"/*.fish; do
        [ -f "$file" ] || continue
        link "fish_$dir/${file##*/}" ".config/fish/$dir/${file##*/}"
    done
done

link claude/CLAUDE.md .claude/CLAUDE.md
link claude/hooks/net-taint.sh .claude/hooks/net-taint.sh
link claude/commands/taint.md .claude/commands/taint.md
link claude/commands/untaint.md .claude/commands/untaint.md
link claude/settings.json .claude/settings.json
link pi/AGENTS.md .pi/agent/AGENTS.md

# Link each bundle, not the parent directory shared with other skill installers.
for skill in "$repo"/skills/*; do
    [ -f "$skill/SKILL.md" ] || continue
    name=${skill##*/}
    link "skills/$name" ".claude/skills/$name"
    link "skills/$name" ".pi/agent/skills/$name"
done
