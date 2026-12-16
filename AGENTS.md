# Personal workflow

This file covers general agentic development practices I prefer to use across projects. Project
specific agents files take precedence if they provide meaningful diverging guidances. When in
doubt, please ask me for clarification and don't guess.

## Changes

- Every change gets its own branch and worktree located within the project folder unless explicitly told otherwise:
  ```sh
  git worktree add .worktrees/<name> -b <branch>
  ```
- Leave unrelated work and existing uncommitted changes intact.
- Run the project's tests after every source change, and all of its checks before asking to land.

## Commits and history

- Keep history linear.
- Avoid "conventional" commit message prefixes (eg fix: .., feat: ..).
- Cohesive commits: amend or squash fixups and review iterations into appropriate commits and keep independent changes in separate commits.
- Design/planning docs can be removed once the work is complete, preserving the doc in git history.

## Landing

- "Landing" is the following process:
  1) if `main` has moved, rebase and rerun checks
  2) on the primary checkout `git merge --ff-only <branch>`
  3) rerun tests/checks on `main`
  4) remove the worktree and its branch after the changes have been confirmed on `main`
- Never overrwrite unrelated local changes and never push to a remote unless explicitly instructed.
- When a branch is finished, ask before landing on `main`.

## Code style

- Follow the conventions of the surrounding code. Where the project has no preference:
  - Group imports by standard library, third-party dependencies, then project code. Separate groups with a blank line and sort each alphabetically where import order doesn't affect behavior.
  - Use braces even for single statements in languages where they're optional. A short body can share the line: `if (done) { return; }`.
- Prefer idiomatic simplifications suggested by the project's tooling, such as passing a function directly instead of wrapping it in a lambda that only forwards arguments.
- Treat new compiler and linter warnings as failures to fix.

## Design and ownership

- Before adding an implementation, read the relevant design docs and inspect the existing owner and its callers. Reshape nearby code when that makes the change fit cleanly.
- Give each piece of state one owner, as close as practical to the behavior it controls. Keep initialization and cleanup there. Avoid mirrored flags and timers that exist only to keep two implementations in sync.
- When synchronizing state, check who can change it, in what order, and how it's restored. A snapshot alone may not capture an action that must happen exactly once.
- Compose existing behavior and generalize only for demonstrated needs. Extend an abstraction when it simplifies its callers. Keep special cases local rather than teaching shared code about individual callers.
- Judge complexity by how far a change reaches, not just its size. Before expanding a shared contract, explain why the existing owner can't handle the behavior and what callers must do differently. If there's a simpler alternative, explain what it gives up.
- Flag workarounds, such as a special-case flag or a second path for the same behavior, rather than silently adding them. If the fix requires a broader design change than agreed, discuss the tradeoff before proceeding.
- When replacing an implementation, remove the superseded code and redundant state within the agreed scope.

## Tests

- Prefer fast, small unit tests over slower end-to-end tests.
- Keep small helpers with their sole caller. Don't extract a separate class or module just to make them testable.
- Keep slow tests out of the default fast suite. Document how to run them and which changes warrant running them.
