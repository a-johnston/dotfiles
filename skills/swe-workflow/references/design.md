# Design and planning

Start with the outcome the user needs and how you'd know it works. Inspect the existing owners,
callers, and constraints. Lead with what you found, not a questionnaire.

## Challenge the costly parts

- Map each consequential requirement to the paths that must implement and maintain it. Name
  the owners, shared contracts and consumers affected. Estimate size and uncertainty from the
  code; a small edit can impose a large obligation.
- Look for requirements whose incremental value may not justify their cost. For example, an
  all-time aggregate might need separate mechanisms for both live updates and historical
  backfills. Ask what it adds over the longest rolling window before building both paths.
- Present credible alternatives as they emerge, including simpler behavior. Explain what each
  saves and gives up, and recommend one. Don't invent options to fill a quota. When the answer
  hinges on an unknown, propose the smallest investigation that would settle it.

## Plan only as far as useful

Keep the design in the conversation by default. For work with dependencies, identify the
steps, what each delivers, what later steps need, and how to verify the result. Flag likely
failure modes and gaps in the checks for review. Describe behavior, not test names or code
structure, unless a specific contract matters.

When the work needs several plans, use the [ledger](../SKILL.md#leave-enough-context-to-resume)
for the overview. Link to any existing design rather than duplicating it. Plan the next part
in detail against the actual code. Revisit later plans as earlier parts are verified.

Write a design document when requested, required by the project, or useful as a shared reference
across parts. Use the project's location or `docs/designs/YYYY-MM-DD-<topic>.md` on the work
branch.

A written design should record the agreement, not introduce new decisions by implication.
Surface any new tradeoff, departure, or unresolved question in the conversation and settle it
before relying on it. Don't require the user to find changes by rereading the document.

## Plan how to validate decisions

If a choice depends on seeing the result, put a checkpoint in the plan **before** the work
that assumes the answer. Name the decision, what the agent can check, and what the user
needs to judge. For example, clip coverage can be tested; choosing between two motions may
need a side-by-side comparison.

Reuse existing checks where possible. Otherwise plan the smallest useful aid: a fixture,
diagnostic, preview, or sample output. Include how to run it, where to inspect the result,
and which work waits for the answer. Keep reusable checks with the project; keep one-off
files out of commits and available through review, then clean up what you created.
