# Adapted from AutoVenv for Fish Shell by @TimothyBrown.
function _find_venv
    set -l dir "$PWD"
    while true
        for venv in "$dir"/{venv,.venv}
            if path is -rf "$venv/bin/activate.fish"
                echo "$venv"
                return
            end
        end

        # .git is a directory in a normal checkout and a file in a linked worktree.
        test -e "$dir/.git"; and return 1

        # path dirname fails at the filesystem root.
        set dir "$(path dirname "$dir")"; or return 1
    end
end

function autovenv --on-variable PWD
    set -l venv "$(_find_venv)"
    # Child shells can inherit VIRTUAL_ENV but not the deactivate function.
    if test -n "$VIRTUAL_ENV"; and functions -q deactivate
        if test -n "$venv"; and test "$venv" -ef "$VIRTUAL_ENV"
            return
        end
        deactivate
    end

    if test -n "$venv"
        source "$venv/bin/activate.fish"
    end
end
