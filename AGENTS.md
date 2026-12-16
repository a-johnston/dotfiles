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

## Tests

- Prefer fast, small unit tests over slower end-to-end tests.
