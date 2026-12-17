# Delegating work

Delegate only when authorized. Check what context, tools and permissions the worker will
have. Assign implementation only to workers with write access.

- **Sequential:** hand off a bounded task when the worker needs a small part of a long
  discussion. This can save context even when tasks depend on one another. Verify the result
  before briefing the next worker against the updated code.
- **Parallel:** give independent implementers disjoint ownership and isolated worktrees,
  accounting for generated files, build outputs and shared test state. Don't let concurrent
  workers stage or commit in the same checkout. If isolation isn't practical, serialize writes.
- **Independent review:** follow the default in [SKILL.md](../SKILL.md) and the checklist in
  [review.md](review.md).

## Brief the worker at dispatch

Give the worker enough to act without replaying the whole discussion:

- The outcome, boundaries, decisions that matter and questions to bring back.
- The assigned checkout, files they own, current contracts, and what downstream work relies on.
  For a child branch, name the parent branch and who will integrate the result.
- Applicable instructions and restrictions, including network taint if present.
- How to verify the result, and what to report: changes, evidence, unresolved risks and any
  friction that made execution or verification harder than expected.

When model selection is permitted, reserve the most capable model for review where useful.
Implementers commit on their assigned branches and leave integration to the coordinator.
As coordinator, inspect the changes, reconcile them with the agreed design, and verify the
combined behavior rather than relying on individual success reports.
