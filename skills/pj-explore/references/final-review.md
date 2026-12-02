# Final Review and Finish

Part of pj-explore. Every task in the plan is complete.

The final cross-report review reads the reports, not your summary of them:
include the plan path, the ledger path, and every task's report path in
the dispatch, so the final reviewer reads the files instead of your
paraphrase. Dispatch on the most capable available model (see SKILL.md's
Model Selection). Ask it for, with `path:line` evidence:

- **Contradictions:** two reports that claim different things about the
  same code
- **Seams:** the hand-offs between tasks' areas — does the flow one report
  ends with connect to where the next report begins?
- **Gaps:** parts of the user's input and the plan's Goal that no report
  answers
- **Triage:** the ledger's deferred-minor and parked lines — which must be
  answered before you finish

It returns Critical/Important/Minor findings in the task-reviewer format
and a verdict: Findings consistent | Needs follow-up.

If the final cross-report review returns findings, dispatch ONE follow-up
explorer with the complete findings list and the report paths it touches —
not one explorer per finding. Per-finding explorers each rebuild context and
re-read the same code; a real session's final follow-up wave cost more than
all its tasks combined. It writes to `<workspace>/final-followup-report.md`.
Then run exactly one scoped re-review of the follow-up
([re-review-prompt.md](../re-review-prompt.md)). Adjudicate any residual
findings as in the follow-up loop's breaker (references/fix-loop.md): park
with rulings, or rule on the load-bearing ones and ledger what you decided.
Only the four things that stop a running exploration (top of SKILL.md) stop
you here. There is no second follow-up wave — residual findings surface to
your human partner as open questions in the findings.

### Finish

Write `<workspace>/findings.md`. Now — and only now — read the reports
yourself, the parts you need. Shape:

- **Goal** — from the plan, one sentence
- **Answer** — the topic explained in a short narrative, top-down
- **Map** — one line per key location: `path:START-END  role`
- **Flows** — ordered steps with `path:line`, for each flow the reports traced
- **Verified vs assumed** — which load-bearing claims were verified
- **Open questions** — parked findings and what the code could not tell
- **Rulings I made** — see below

Before you present anything, collect every ledger line containing `Ruling:`
— preflight rulings, parked findings, breaker adjudications, all of them —
into the findings under "Rulings I made", in the order you made them, each
with what it costs if wrong. The list is exhaustive: if the ledger holds a
ruling, the list holds it. That list is the only place the decisions you
took on your human partner's behalf reach them — they read it and re-check
whatever you got wrong. A ruling hidden in the ledger was a decision made
in secret.

Keep the workspace: the reports and findings are the product, and there is
no git history to recover them from. Give your human partner the absolute
path of `findings.md`, and in your final message a short version of the
Answer, the Map, the Open questions, and the Rulings. Sibling directories
belong to other plans; leave them alone.
