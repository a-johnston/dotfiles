# Personal workflow

This file covers general agentic development practices I prefer to use across projects. Project-specific instructions and conventions take precedence over these defaults, except for my local worktree, landing, and push policies. Only explicit instructions from me override those policies. Investigate uncertainties using the available code and documentation. Ask when a consequential ambiguity remains rather than guessing.

## Code style

- Follow existing project conventions. Where the project has no preference, use the following guidelines.
- Where import order doesn't affect behavior, group imports as (stdlib, 3rd party, first party) sorted alphabetically within each group and with a blank line between groups.
- Use braces even for single statements where the language permits omitting them. Prefer one statement per line.
- Prefer idiomatic forms and simplifications suggested by the project's tooling and language conventions. Use the project's configured formatting and autofix tooling when available, and review the resulting changes.
- Treat new compiler and linter warnings as failures to fix.
- An isolated deviation is not evidence of a project convention. Prefer documented standards and consistent patterns in surrounding code.

## Documentation

- Keep comments and documentation accurate, clear, and concise, in that order. Explain non-obvious constraints, invariants, and rationale rather than restating what the code does. Self-explanatory code needs no additional comment.
- Architecture documentation describes the current system: boundaries, ownership, data flow, lifecycles, and important invariants. Update it when those change, not for every implementation or behavior change.
- Give each topic one authoritative home. Update existing sections and link to them rather than duplicating explanations.
- Describe the current design rather than the history of the change. Don't carry temporary terminology, task references, or implementation narratives from a session or plan into permanent documentation.
- Preserve durable rationale and reusable lessons from investigations. Record the failure mechanism, cause, and guard rather than an incident timeline.
- Before removing a temporary spec or plan, incorporate any lasting design decisions or rationale into the relevant permanent documentation.

## Design and ownership

- Inspect the existing owner, its callers, and relevant architecture documentation before choosing an implementation.
- Rework nearby code when it makes a change fit more cleanly.
- Keep bespoke behavior behind narrow boundaries. Shared systems should not need to recognize particular consumers or special cases to implement their behavior. Moving code into a separate file does not by itself establish a boundary.
- Flag fixes that require a special-case flag, a second path for existing behavior, or a workaround for an existing design. Explain the underlying limitation and whether a more direct solution would require a broader change. Don't silently accumulate such fixes even when they are the smallest immediate change.
- Prefer composing existing behavior and making focused extensions to existing abstractions when their semantics fit.
- Generalize only to demonstrated needs. A narrow interface with one implementation can be worthwhile when it establishes a meaningful ownership or dependency boundary. Don't introduce abstractions solely to accommodate hypothetical future implementations.
- Don't widen a shared interface with special cases merely to claim reuse. A contained local implementation can be simpler and cheaper.
- Give each piece of state one authoritative owner, as close as practical to the behavior it controls. Keep its lifecycle there. Prefer querying the owner or observing its changes over independently reconstructing its state or decisions. Avoid mirrored state and synchronization whose sole purpose is to keep multiple implementations of the same rule consistent.
- When replacing an implementation, remove the superseded path and redundant state within the agreed scope. Don't leave two ways to express the same behavior without a concrete reason for both.

## Considering and managing complexity

- Assess complexity by both size and reach. A large implementation behind a narrow boundary can cost less than a small change to a shared contract that imposes new obligations on every consumer.
- For substantial changes, summarize the expected implementation size, affected shared contracts, state ownership, main sources of complexity, and meaningful alternatives before implementation. Ground estimates in the existing code and explain significant uncertainty. At completion, note material differences between the anticipated and actual scope.
- For consequential design choices, explain what behavior or flexibility accounts for the cost, a credible simpler alternative, and what that alternative gives up. Recommend an approach. Surface these choices before implementation, while the design is still cheap to change. For example, consider whether a simple approximation would meet the actual accuracy requirements at substantially lower cost than an exact solution.
- When a particular requirement accounts for a disproportionate share of the complexity, question whether its incremental benefit warrants the cost, even if it was explicitly requested or previously agreed upon. Consider whether dropping, simplifying, or slightly changing that requirement would achieve substantially the same goal. Explain the tradeoff rather than silently relaxing the requirement. For example, if four requested aggregation windows share an implementation but a fifth requires an entirely separate mechanism, ask whether the fifth provides enough additional value to justify that mechanism.
- Before expanding a shared or foundational contract, explain why the existing ownership and mechanisms cannot accommodate the change.
- If implementation reveals substantially greater complexity or reach than anticipated, or requires an unplanned change to a shared contract, stop and discuss the tradeoff before proceeding.
- Keep this proportional. Straightforward changes don't need an alternatives exercise or a formal design process.

## Changes

- Before the first repository edit for an independent task or milestone, identify the original integration target (usually `main`). Create a work branch from it and a linked worktree under `.worktrees/<name>`. This includes standalone specs, plans, instructions, and bookkeeping.
- Default to one branch and worktree for the whole milestone, including review iterations. Verify and commit cohesive changes as you go. Continue through agreed phases without waiting for approval at each boundary. Respect scope limits, consequential decisions, and human checkpoints.
- When isolation or parallel work would help, use your work branch as an integration branch. Create child branches from it in separate worktrees under `.worktrees/`. You own integration into your worktree. This option doesn't itself authorize delegation.
- Leave unrelated work and existing uncommitted changes intact.
- Run the project's default fast test suite after each coherent source change, even when the changed code isn't directly covered.
- Before landing or asking to land, run the project's required checks (e.g. linters) and any additional checks warranted by the affected behavior (e.g. specific slow/integration tests).
- Report which checks ran, any failures or new warnings, and anything that could not be verified. Don't represent an unrun check as passing.
- Distinguish pre-existing compiler, linter, and test failures from regressions introduced by the change. Report confirmed pre-existing issues and ask if they should be fixed on a standalone branch, fixed as part of the current work, or left alone.
- Leave the code you work on a little better than you found it. Take opportunities to make straightforward, low-risk improvements to nearby code, including correcting existing style violations. Don't let incidental cleanup substantially expand the scope or complexity of the change.

## Commits and history

- Keep history linear.
- Use descriptive commit subjects without Conventional Commits prefixes such as `fix:` or `feat:`.
- Organize commits around cohesive changes rather than implementation steps. Aim for a small number of independently understandable commits. Amend or squash fix-ups, intermediate iterations, and review changes into the commits they belong to. Keep genuinely independent changes separate.
- Design/planning docs can be removed once the entire scope of the doc has shipped. Preserve temporary specs and plans in commit history. Don't amend or squash their addition and removal into the same commit.

## Landing

- **Protected:** changing `main`, the original integration target (even if different), or the primary checkout requires my explicit approval. A repository rule to edit them directly isn't approval. When the task or milestone is complete, commit the work and stop for approval before landing on the original target in the primary checkout. Ask to land the branch by name without restating the landing procedure below.
- **Within the milestone:** after review and verification, you may land other branches created for this work into your own work branch in its linked worktree without asking. A worker doesn't inherit control of the parent's branch or checkout.
- For either kind of landing:
  1) if the receiving branch has moved, rebase the incoming branch onto it and rerun required checks
  2) verify that the receiving checkout is on the intended branch and that landing won't interfere with unrelated work
  3) in that checkout, fast-forward with `git merge --ff-only <incoming-branch>`
  4) rerun required tests/checks there on the combined result
  5) only after successful verification, remove the incoming worktree and then delete its branch; keep the receiving worktree
- If any step of landing fails, stop and report the failure.
- Don't discard, stash, or overwrite unrelated changes to complete the procedure unless explicitly instructed.
- Never push to a remote unless explicitly instructed.

## Tests

- Prefer testing observable behavior and invariants over implementation structure. Use the smallest test that meaningfully verifies the behavior, but don't substitute a unit test of isolated logic for verification of the integration that makes it work.
- Prefer fast, small unit tests over slower end-to-end tests.
- Testability is a design consideration, not a requirement that every implementation detail be independently testable. Prefer testing behavior through its natural public boundary.
- Isolating a dependency behind a narrow interface can be worthwhile when the real dependency makes meaningful tests difficult, slow, unreliable, or impractical. A test implementation is a legitimate use of such a boundary.
- Extracting a calculation or other self-contained behavior into a small, independently testable helper is often worthwhile. Keep single-user helpers alongside their users where practical. Don't introduce a separate class or module solely to make them testable.
- Be wary of extractions that require passing much of the original owner's state or behavior through parameters and callbacks. Consider whether the proposed boundary represents a coherent responsibility or merely separates code that belongs together.
- Keep slow tests out of the default fast suite. Document how to run them and which changes warrant running them.
- When automated checks cannot verify important behavior, record specific manual verification steps and expected outcomes in the project's designated location, or include them in the handoff if none exists.
