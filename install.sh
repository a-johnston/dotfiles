#!/bin/sh
set -eu

: "${HOME:?HOME must be set}"
repo=$(CDPATH= cd -P "$(dirname "$0")" && pwd -P)

usage() {
    printf 'Usage: %s [--diff | --force]\n' "$0"
}

mode=install
while [ "$#" -gt 0 ]; do
    case "$1" in
        -d|--diff)
            if [ "$mode" = force ]; then
                printf 'Cannot combine --diff and --force\n' >&2
                exit 2
            fi
            mode=diff
            ;;
        -f|--force)
            if [ "$mode" = diff ]; then
                printf 'Cannot combine --diff and --force\n' >&2
                exit 2
            fi
            mode=force
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            break
            ;;
        *)
            usage >&2
            exit 2
            ;;
    esac
    shift
done

if [ "$#" -ne 0 ]; then
    usage >&2
    exit 2
fi

failures=0
link() {
    try_link "$@" || failures=$((failures + 1))
}

show_diff() {
    src=$1
    dest=$2
    if [ -L "$dest" ]; then
        printf 'Conflict (symlink): %s -> %s (expected %s)\n' "$dest" "$(readlink "$dest")" "$src"
    fi
    if [ -f "$src" ] && [ -f "$dest" ]; then
        diff -u "$dest" "$src" || true
    elif [ -d "$src" ] && [ -d "$dest" ]; then
        diff -ru "$dest" "$src" || true
    else
        printf 'Conflict (type mismatch): %s vs %s\n' "$dest" "$src"
    fi
}

# The checkout is the source of truth; only replace identical regular files or broken links unless --force is set.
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
    fi

    if [ -L "$dest" ] && [ ! -e "$dest" ]; then
        if [ "$mode" = diff ]; then
            printf 'Would replace broken link: %s -> %s (expected %s)\n' "$dest" "$(readlink "$dest")" "$src"
            return 0
        fi
        rm -f "$dest" && ln -s "$src" "$dest" && return 0
    elif [ -f "$src" ] && [ -f "$dest" ] && [ ! -L "$dest" ] && cmp -s "$src" "$dest"; then
        [ "$mode" = diff ] && return 0
        ln -sf "$src" "$dest" && return 0
    elif [ -e "$dest" ] || [ -L "$dest" ]; then
        if [ "$mode" = diff ]; then
            show_diff "$src" "$dest"
            return 0
        elif [ "$mode" = force ]; then
            if [ -d "$dest" ] && [ ! -L "$dest" ]; then
                printf 'Refusing to remove directory %s; move it aside manually\n' "$dest" >&2
                return 1
            fi
            rm -f "$dest" && ln -s "$src" "$dest" && return 0
        fi
        printf 'Refusing to replace %s; run with --diff to compare or --force to overwrite\n' "$dest" >&2
        return 1
    else
        [ "$mode" = diff ] && return 0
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
