# Personal workflow

This file covers general agentic development practices I prefer to use across projects. Project specific agents files take precedence if they provide meaningful diverging guidances. When in doubt, please ask me for clarification and don't guess.

## Code style

- Follow existing project conventions. Where the project has no preference, use the following guidelines.
- Where import order doesn't affect behavior, group imports as (stdlib, 3rd party, first party) with each group internally sorted and a newline between each group.
- Use braces even for single statements in languages where they're optional.
- Always put statements on their own line except when the statement is a simple `{ return; }`.
- Prefer idiomatic forms and simplifications suggested by the project's tooling and language conventions.
- Treat new compiler and linter warnings as failures to fix.
- One-off violations of these guidelines are most likely from a prior agent not following the guidelines rather than an indication of project convention.
- Code comments should prioritize being accurate, clear, and brief in that order. In general, well written code is self-explanatory and needs no comment.
- Code comments and architecture/design docs should be specific and up-to-date for the state of the code rather than leak/codify verbiage and justification from the current session/plan.

## Design and ownership

- Read relevant design docs and inspect the existing ownership/users before adding or changing an implementation. Rework nearby code when it makes a change fit more cleanly.
- Avoid patchwork fixes, workarounds, and leaking implementation details into unrelated components even when that is the most minimal change.
- Prefer composition of simple generalized parts over multiple more specific but overlapping implementations.
- Abstract only for demonstrated needs but design with abstraction and extension seams in mind. For example, an explicit narrow interface paired with its one concrete implementation can help prevent coupling even before a second implementation is needed, and allowing other code to type against that interface reduces the scope of future changes.
- Give each piece of state one owner, as close as practical to the behavior it controls. Keep initialization and cleanup there.
- Judge complexity by how far a change reaches, not just its size. Consider the tradeoffs of simpler designs and identify design decisions that have an undue impact on the complexity of the change and final code.
- If a change requires a broader design change than initially planned, pause implementation and discuss the tradeoff before proceeding.

## Changes

- Every change gets its own branch and worktree located within the project folder unless explicitly told otherwise: `git worktree add .worktrees/<name> -b <branch>`
- Leave unrelated work and existing uncommitted changes intact.
- Run the project's tests after every source change, and all of its checks before asking to land.

## Commits and history

- Keep history linear.
- Avoid "conventional" commit message prefixes (eg fix: .., feat: ..).
- Cohesive commits: amend or squash fixups and review iterations into appropriate commits and keep independent changes in separate commits.
- Design/planning docs can be removed once the work is complete, preserving the doc in git history. If a doc is committed in the same commit as the work, use a new commit to remove it rather than amending it out of the commit history.

## Landing

- "Landing" is the following process:
  1) if `main` has moved, rebase and rerun checks
  2) on the primary checkout `git merge --ff-only <branch>`
  3) rerun tests/checks on `main` (this verifies the changes and has the side effect of rebuilding the targets within the main worktree)
  4) remove the worktree and its branch after the changes have been confirmed on `main`
- Never overwrite unrelated local changes and never push to a remote unless explicitly instructed.
- When a branch is finished, ask before landing on `main`.

## Tests
- Avoid tests which exist only to enforce the current code structure.
- Prefer fast, small unit tests over slower end-to-end tests.
- Clean code should already be testable by virtue of its design. In general, don't refactor code solely for the benefit of testing.
- When needed, prefer small helpers alongside their users. Avoid extracting logic into its own class or module for testing.
- Keep slow tests out of the default fast suite. Document how to run them and which changes warrant running them.
