# Execution retrospective

Give the user visibility into the part they didn't watch: what made the change harder to
implement or verify than it needed to be? Ordinary design iteration isn't a process failure.

Look for concrete evidence in your work and, where applicable, workers' reports:

- **Tools and environment:** what failed, required repeated setup, or appeared to succeed
  without producing the expected result?
- **Instructions and handoffs:** what misled an agent, omitted a prerequisite, or forced
  someone to rediscover a decision? Did the brief give the worker enough context to act?
- **Verification:** which behavior was hard, expensive, or impossible to observe? What did
  the available checks actually establish, and what still needed a human?
- **Time and context:** where did repeated searches, retries, large outputs, redundant plans,
  or review cycles consume time or tokens without improving the result? What worked well
  enough to reuse?

Report the most useful observations briefly: **what happened → effect on the work or confidence
→ smallest improvement and where it belongs**. Distinguish observed causes from suspicions.
Don't invent measurements or fill every category. If nothing actionable surfaced, skip an
unsolicited report.

For example, if checking one attack required replaying a level, propose a small test scene
with a fixed target that reports whether the hit landed and how much damage it did. Explain
what that would let an agent verify and what still needs playtesting, such as timing and feel.

Prefer fixing the tool, test fixture, or misleading instruction at its source over adding a
standing rule. Suggest follow-ups; don't expand the task or edit instructions, skills, or
configuration without approval.
