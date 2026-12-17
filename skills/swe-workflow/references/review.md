# Review

Review the requested change against the user's goal and agreed behavior. Use any design,
ledger, and prior findings as context, not prerequisites.

- **Initial review:** for a branch, inspect its diff and history from the merge base. Include
  relevant uncommitted work.
- **Follow-up review:** start with the previous finding and what changed since that review.
  Reproduce the problem where possible, verify the fix addresses the cause, and check related
  cases and regressions the fix could introduce. Widen the review if the fix changes the
  design or reaches new consumers.

When briefing a fresh reviewer under the [review policy](../SKILL.md#review-and-hand-off),
use a clean context. Give them the goal, agreed behavior, checkout, scope, constraints,
risks, and evidence—not your verdict. For follow-ups, include the findings to revisit.

## What to check

- **Scope and cost:** what's missing or extra? Did implementation introduce a new obligation
  or a second path that warrants revisiting the design?
- **Review focus:** trace the risky inputs and interactions identified during design through
  the actual code. Look beyond that list for errors, partial failure, interruption, concurrency,
  and unusual input where relevant.
- **Evidence:** would the checks catch the behavior breaking? Do they exercise the real
  integration? For a human checkpoint, did the user judge the result being shipped, or was
  the preview merely generated? Identify what wasn't verified. In a read-only review, run
  only permitted, non-mutating checks.
- **Documentation:** do the instructions and examples match the resulting behavior?

Report findings in order of impact and likelihood. Rare data loss can outweigh common polish
issues. Give file:line, triggering conditions, consequence, and a suggested fix. Separate
confirmed issues from uncertainties. For a review-only request, stop here.

## Resolve and re-review

Verify findings before acting. Fix valid issues in scope, including inexpensive polish and
completeness fixes. Defer items for a concrete reason, not just because they're minor. Surface
unresolved serious issues and discuss them before proposing to land.

Re-review substantive fixes with the scope above. Repeat when there's a specific risk to
investigate, not just to obtain another clean verdict.
