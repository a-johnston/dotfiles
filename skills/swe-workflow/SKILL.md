---
name: swe-workflow
description: Use for changes to code or project docs beyond a quick fix, software design and planning, code reviews, and retrospectives on development or verification. Skip ordinary questions and explanations.
---

# Software engineering workflow

Follow the worktree, landing, and push policies in `~/.agents/instructions/swe.md` even if
repository instructions differ. Only the user can grant an exception. Set up or resume the
milestone worktree **before the first repository edit**, including a spec or plan. Follow
project instructions for tooling and checks.

If asked for one stage, do only that stage. For a standalone review, apply the
[checklist](references/review.md) yourself unless delegation is separately authorized.
Report findings without editing.

## Work out what to build

Inspect the relevant code and constraints before asking questions. Keep two questions separate:
what behavior is still undecided, and how far does the implementation reach?

- For contained work, settle any open questions in the conversation and proceed. No formal
  plan or size announcement needed.
- For substantial work, use [references/design.md](references/design.md). Explain the cost
  drivers and meaningful alternatives before committing to an approach. A precise request
  can still be surprisingly expensive to implement.
- Bring related questions together with recommendations. If one answer affects another,
  explain the dependency so the user can consider them together.
- Before implementing, say whether you'll use a fresh reviewer or review it yourself.
  Weigh reach and the cost of a miss, not just diff size.

## Implement

- Decide routine details yourself. Pause for an unplanned change to a shared contract, a
  departure from agreed behavior, or a substantial increase in cost or reach. Explain the
  tradeoff and settle it with the user before proceeding. Confirm authorization before
  irreversible, outward-facing, or security-sensitive actions.
- Verify consequential assumptions about dependencies. Start with the relevant version's
  documentation. Check source or run a focused experiment when the contract is unclear;
  inspect source when specifically asked. Distinguish guarantees, observations, and guesses.
- Before moving, replacing, or deleting assets or definitions, trace their consumers,
  including name or ID lookups. Check what behavior must carry over and account for
  intentional exceptions in verification.
- Reproduce bugs under the user's relevant conditions and confirm the check can detect the
  symptom. If either is missing, say what remains unverified.
- Prefer a failing regression test for a reproducible bug. For other changes, write tests first
  when they help clarify behavior. Check that a failure demonstrates the intended problem,
  not just a missing implementation detail. Use integration checks, diagnostics, or specific
  manual checks where they give better evidence.
- Baseline noisy or failure-prone diagnostics on the branch's starting revision, before edits
  when practical. Match the toolchain, options, inputs, and seeds. If you can't compare,
  report the gap rather than assuming a regression.
- When later work depends on human judgment, prepare the agreed evidence first. Say what you
  verified, show the user how to inspect the result, and ask for the decision. Wait for it
  before proceeding with dependent work. That decision isn't approval to land.
- Work in this session by default. Delegation outside the review policy below needs separate
  authorization. See [references/subagents.md](references/subagents.md).

### Leave enough context to resume

Start a short, disposable ledger as soon as losing context would mean repeating meaningful
work or guessing at a decision. Don't try to predict compaction. Before a handoff, check
whether someone with just the checkout and the request could pick up where you left off.

Match the ledger's lifetime to the work. Run these Git commands in the working checkout:

- **One worktree:** keep `ledger.md` under `git rev-parse --absolute-git-dir`. Removing a
  linked worktree deletes that directory.
- **Several worktrees in one clone:** use `swe-workflow/<effort>.md` under the directory from
  `git rev-parse --path-format=absolute --git-common-dir`. Reuse one stable name across branches.
  The coordinator maintains the overview: parts, dependencies, shared decisions, and next step.
  Before removing **each** worktree, carry forward anything later parts need, even if the work
  started with only a local ledger. Retire the overview only when the whole effort ends.

Never commit ledgers. Give the next agent the path. Git doesn't transfer these files between
clones; include the essentials in the handoff if the next agent can't access them. Keep only
what's needed to resume, not a transcript:

- The agreed scope, original integration target, and which worktrees each agent owns.
- The intended outcome, decisions and reasons not evident from the code, and open questions.
- Where to resume, blockers, and costly investigations or verification gaps worth remembering.
- What was verified, under what conditions, and what still needs checking.

On resumption, check the current diff, history, and working tree. Git tells you what changed;
the ledger explains why. Recheck evidence that may predate an amendment, rebase, or later edit.

## Review and hand off

- Normally self-review small, contained changes. For moderate or larger changes, review the
  whole change with the [checklist](references/review.md) and one fresh, read-only reviewer.
  No separate approval is needed within tool, access, and disclosure limits. If fresh review
  is unavailable or the user opts out, use the checklist yourself and say so.
- Run the applicable checks on the final version. Report material deviations, remaining risks,
  and what was and wasn't verified. Apply the landing policy to the receiving branch and checkout.
- Look back on execution after substantial work or when asked, using
  [references/retrospective.md](references/retrospective.md). Flag useful process improvements
  even on smaller tasks. Raise blockers when they occur.
