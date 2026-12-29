#!/bin/sh
set -eu

: "${HOME:?HOME must be set}"
repo=$(CDPATH= cd -P "$(dirname "$0")" && pwd -P)

failures=0
link() {
    try_link "$@" || failures=$((failures + 1))
}

# The checkout is the source of truth; only replace identical regular files.
try_link() {
    src="$repo/$1"
    dest="$HOME/${2-$1}"
    if [ ! -f "$src" ] && [ ! -d "$src" ]; then
        printf 'Missing source: %s\n' "$src" >&2
        return 1
    fi
    if [ "$dest" -ef "$src" ]; then
        [ -L "$dest" ] && return 0
        printf 'Refusing to link %s to itself\n' "$dest" >&2
        return 1
    elif [ -f "$src" ] && [ -f "$dest" ] && [ ! -L "$dest" ] && cmp -s "$src" "$dest"; then
        ln -sf "$src" "$dest" && return 0
    elif [ -e "$dest" ] || [ -L "$dest" ]; then
        printf 'Refusing to replace %s; compare it with %s before moving it aside\n' "$dest" "$src" >&2
        return 1
    else
        mkdir -p "${dest%/*}" && ln -s "$src" "$dest" && return 0
    fi
    printf 'Failed to link %s to %s\n' "$dest" "$src" >&2
    return 1
}

link .gitignore
link .gitconfig
link .tmux.conf
link .vimrc
link fish/config.fish .config/fish/config.fish
link gruvbox.vim .vim/colors/gruvbox.vim
link zed_settings.json .config/zed/settings.json

for dir in functions conf.d; do
    for file in "$repo"/fish/"$dir"/*.fish; do
        [ -f "$file" ] || continue
        link "fish/$dir/${file##*/}" ".config/fish/$dir/${file##*/}"
    done
done

for file in "$repo"/instructions/*.md; do
    [ -f "$file" ] || continue
    name=${file##*/}
    link "instructions/$name" ".agents/instructions/$name"
done

link claude/CLAUDE.md .claude/CLAUDE.md
link claude/hooks/net-taint.sh .claude/hooks/net-taint.sh
link claude/commands/taint.md .claude/commands/taint.md
link claude/commands/untaint.md .claude/commands/untaint.md
link claude/settings.json .claude/settings.json
link pi/AGENTS.md .pi/agent/AGENTS.md
link pi/hide-providers.json .pi/agent/hide-providers.json
link antigravity/AGENTS.md .gemini/config/AGENTS.md

# Link each bundle, not the parent directory shared with other skill installers.
for skill in "$repo"/skills/*; do
    [ -f "$skill/SKILL.md" ] || continue
    name=${skill##*/}
    link "skills/$name" ".claude/skills/$name"
    link "skills/$name" ".pi/agent/skills/$name"
    link "skills/$name" ".gemini/config/skills/$name"
done

if [ "$failures" -ne 0 ]; then
    printf 'Failed links: %d\n' "$failures" >&2
    exit 1
fi
