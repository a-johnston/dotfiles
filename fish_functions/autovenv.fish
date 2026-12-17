# Adapted from AutoVenv for Fish Shell by @TimothyBrown.
function _autovenv_find
    set -l dir "$PWD"
    while true
        for venv in "$dir"/{venv,.venv}
            if path is -rf "$venv/bin/activate.fish"
                path resolve -Z "$venv" | string split0
                return
            end
        end

        # .git is a directory in a normal checkout and a file in a linked worktree.
        test -e "$dir/.git"; and return 1

        # path dirname fails at the filesystem root.
        set dir "$(path dirname "$dir")"; or return 1
    end
end

function _autovenv_sha256 --argument-names data
    # Don't use a hash utility supplied by an active environment.
    set -l digest (printf %s "$data" | /usr/bin/openssl dgst -sha256 -r); or return 1
    string match -r '^[0-9a-f]{64}' -- "$digest"
end

function _autovenv_deactivate
    # Child shells can inherit VIRTUAL_ENV but not the deactivate function.
    if test -n "$VIRTUAL_ENV"; and functions -q deactivate
        deactivate
    end
end

function _autovenv_untrusted --argument-names venv
    _autovenv_deactivate
    if status is-interactive
        echo "autovenv: Untrusted environment $(string escape -- "$venv"). Run `autovenv` to trust and activate." >&2
    end
    return 0
end

function _autovenv_apply --argument-names venv action
    set -l state "$HOME/.local/state/autovenv"
    if string match -q '/*' -- "$XDG_STATE_HOME"
        set state "$XDG_STATE_HOME/autovenv"
    end
    set -l key (_autovenv_sha256 "$venv"); or return 1
    set -l record "$state/$key"
    if test "$action" = forget
        _autovenv_deactivate
        /bin/rm -f -- "$record"
        return
    end

    if test "$action" = check; and not path is -rf "$record"
        _autovenv_untrusted "$venv"
        return
    end

    # split0 preserves trailing newlines and only succeeds if it found a NUL.
    # Source the verified snapshot, never a second read of the project file.
    set -l file (path resolve -Z "$venv/bin/activate.fish" | string split0)
    set -l script (string split0 <"$file")
    if test $status -ne 1; or test -z "$script"
        if test "$action" = check
            _autovenv_untrusted "$venv"
            return
        end
        echo 'autovenv: Invalid activation script.' >&2
        return 1
    end
    set -l digest (_autovenv_sha256 "$script"); or return 1
    set -l approval "$digest  $file"
    if test "$action" = check
        set -l saved (string collect -N <"$record")
        if test "$saved" != "$approval"
            _autovenv_untrusted "$venv"
            return
        end
        if functions -q deactivate; and test "$venv" -ef "$VIRTUAL_ENV"
            return 0
        end
    end

    _autovenv_deactivate
    printf %s "$script" | source; or return 1
    if not test "$venv" -ef "$VIRTUAL_ENV"
        functions -q deactivate; and deactivate
        echo 'autovenv: The script did not activate the expected environment from stdin.' >&2
        return 1
    end
    if test "$action" = approve
        /bin/mkdir -p -m 700 -- "$state"; or return 1
        printf %s "$approval" >"$record"; or return 1
    end
end

function autovenv
    set -l action check
    if not set -q argv[1]
        status is-interactive; and set action approve
    else if set -q argv[2]; or not contains -- "$argv[1]" --auto --forget
        echo 'Usage: autovenv [--forget]' >&2
        return 2
    else if test "$argv[1]" = --forget
        status is-interactive; or return 1
        set action forget
    end

    set -l venv (_autovenv_find)
    if test -z "$venv"
        _autovenv_deactivate
        if test "$action" != check
            echo 'autovenv: No virtual environment found.' >&2
            return 1
        end
        return 0
    end
    _autovenv_apply "$venv" "$action"; or begin
        _autovenv_deactivate
        return 1
    end
end
