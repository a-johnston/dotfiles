# Run with: fish --no-config tests/autovenv.fish
set -l fish (status fish-path)
if not status is-interactive
    exec $fish --no-config -i (status filename)
end

set -l repo (path resolve (status dirname)/..)
set -l tmp (mktemp -d); or exit 1
function cleanup --on-event fish_exit --inherit-variable tmp
    rm -rf -- "$tmp"
end
set -gx XDG_STATE_HOME "$tmp/local state"
set -gx HOME "$tmp"
set -e VIRTUAL_ENV
set -e _OLD_VIRTUAL_PATH

function expect_venv --argument-names expected
    if test "$VIRTUAL_ENV" != "$expected"
        echo "In $PWD: expected '$expected', got '$VIRTUAL_ENV'" >&2
        exit 1
    end
    if test -n "$expected"; and test "$(command -s python3)" != "$expected/bin/python3"
        echo "In $PWD: expected python3 from '$expected', got '$(command -s python3)'" >&2
        exit 1
    end
end

set -l project "$tmp/my project"
set -l tree "$project/.worktrees/feature"
python3 -m venv --without-pip "$project/.venv" "$tree/.venv"; or exit 1
set -l fresh "$project/.worktrees/fresh"
mkdir -p "$tree/src" "$fresh/src" "$project/nested/.git"; or exit 1
touch "$tree/.git" "$fresh/.git"; or exit 1
set -l script "$tree/.venv/bin/activate.fish"
echo 'touch "$HOME/activated"' >>"$script"

# Neither startup nor a noninteractive command can approve a script.
set -p fish_function_path "$repo/fish/functions"
cd "$tree/src"; or exit 1
source "$repo/fish/config.fish" 2>"$tmp/hint"; or exit 1
expect_venv ''
string match -q '*autovenv*' <"$tmp/hint"; or exit 1
$fish --no-config -c '
    set -p fish_function_path "$argv[1]/fish/functions"
    source "$argv[1]/fish/config.fish"; or exit 1
    autovenv
    not set -q VIRTUAL_ENV
' "$repo" 2>"$tmp/errors"; or exit 1
test ! -s "$tmp/errors"; and test ! -e "$tmp/activated"; or exit 1

autovenv; or exit 1
expect_venv "$tree/.venv"
test -e "$tmp/activated"; or exit 1

# Reactivating the same environment would discard changes to PATH.
set -gx PATH "$tree/src" $PATH
cd ..; or exit 1
expect_venv "$tree/.venv"
test "$PATH[1]" = "$tree/src"; or exit 1

cd "$project"; or exit 1
expect_venv ''
autovenv; or exit 1
expect_venv "$project/.venv"

# Neither a new worktree nor a nested repository should inherit the outer venv.
cd "$fresh/src"; or exit 1
expect_venv ''
cd "$project/nested"; or exit 1
expect_venv ''
cd "$tree"; or exit 1
expect_venv "$tree/.venv"
cd /; or exit 1
expect_venv ''

# Trust follows a canonical environment, not a script linked into another one.
ln -s "$tree/.venv" "$tmp/.venv"; or exit 1
mkdir -p "$fresh/.venv/bin"; or exit 1
ln -s "$script" "$fresh/.venv/bin/activate.fish"; or exit 1
$fish --no-config -c '
    set -p fish_function_path "$argv[1]/fish/functions"
    source "$argv[1]/fish/config.fish"; or exit 1
    cd "$HOME"; or exit 1
    test "$VIRTUAL_ENV" = "$argv[2]/.venv"; or exit 1
    cd "$argv[3]"; or exit 1
    not set -q VIRTUAL_ENV
' "$repo" "$tree" "$fresh"; or exit 1

# Recheck even when staying in the active environment.
cd "$tree"; or exit 1
expect_venv "$tree/.venv"
echo 'touch "$HOME/changed"' >>"$script"
cd src; or exit 1
expect_venv ''
test ! -e "$tmp/changed"; or exit 1
autovenv; or exit 1
expect_venv "$tree/.venv"
test -e "$tmp/changed"; or exit 1
autovenv --forget; or exit 1
expect_venv ''
cd ..; or exit 1
expect_venv ''
