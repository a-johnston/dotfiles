Collection of a bunch of common files which are synced between machines. Run `./install.sh` from a checkout to setup links. Installer complains about existing/mismatched files and does not auto-resolve conflicts.

## Fish virtual environments

Fish looks for `venv` or `.venv` in the current directory and its parents, stopping at the Git root. Run `autovenv` in an interactive shell to **execute and trust** the detected environment. Review it first: the activation script is shell code, and the environment puts its executables on `PATH`.

Startup and `cd` only activate approved environments. Approval covers one canonical environment directory and the path and SHA-256 of its `bin/activate.fish`, not the other files in the environment. Fish uses `/usr/bin/openssl` for hashing so the environment can't supply its own hash utility. Run `autovenv` again after a script change, or `autovenv --forget` to revoke approval and deactivate. Approvals stay in `$XDG_STATE_HOME/autovenv` (default `~/.local/state/autovenv`).

Fish sources the verified bytes from stdin rather than reopening the file. Scripts that depend on their own filename, including `uv venv --relocatable`, need manual activation instead.

Run `fish --no-config tests/autovenv.fish` to test with temporary environments and isolated approvals.
