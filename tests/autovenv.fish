# Run with: fish --no-config tests/autovenv.fish
set -l repo (path resolve (status dirname)/..)
set -l tmp (mktemp -d); or exit 1
function cleanup --on-event fish_exit --inherit-variable tmp
    rm -rf -- "$tmp"
end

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

set -gx VIRTUAL_ENV_DISABLE_PROMPT 1
set -p fish_function_path "$repo/fish_functions"
cd "$tree/src"; or exit 1
source "$repo/config.fish"; or exit 1
expect_venv "$tree/.venv"

# Reactivating the same environment would discard changes to PATH.
set -gx PATH "$tree/src" $PATH
cd ..; or exit 1
expect_venv "$tree/.venv"
test "$PATH[1]" = "$tree/src"; or exit 1

cd "$project"; or exit 1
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
