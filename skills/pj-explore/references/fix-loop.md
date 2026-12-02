# The Follow-Up Loop

Part of pj-explore. The task review reported coverage ❌, a Critical or
Important finding, or a ⚠️ item you confirmed as a real gap.

Before the loop starts, two routes leave it immediately:

- Record Minor findings in the progress ledger as you go
  (`Task <N>: minor (deferred): <one-liner>`), and point the final
  cross-report review at that list so it can triage which must be answered
  before you finish. A roll-up nobody reads is a silent discard. Minor
  findings never enter the loop.
- A finding labeled plan-mandated — or any finding that conflicts with
  what the plan's text scopes in or out — is yours to rule on: weigh the
  finding against the plan text, decide with the user's input as the
  binding authority, and ledger the ruling before you act on it. Do not
  dismiss the finding because the plan scoped it out, and do not dispatch a
  follow-up that contradicts the plan without a recorded ruling.
Everything else enters the loop. A follow-up round is one follow-up
dispatch plus one scoped re-review. Five rounds maximum per task:

**Rounds 1-3 — resume the original explorer.** Send it the open findings
verbatim. Its context is intact: it knows the question, the code it read,
and its own reasoning. If your harness cannot send another message to a
live subagent, dispatch a fresh explorer carrying the brief path, the
report-file path, and the findings — the report file is the persistent
memory either way.

**Rounds 4-5 — dispatch a fresh explorer on a more capable model** (per
SKILL.md's Model Selection), with the brief path, the report-file path, the
open findings, and this framing: "A prior explorer attempted this question
[N] times; you own it now. Read the report file for what was found and
what was challenged." A loop that survives three resumes usually means the
explorer cannot see its own blind spot — fresh eyes and a capability bump
in one move.

**Every round, either way:** the explorer answers the findings, re-checks
the citations it changed, appends its follow-up section to the same report
file, and returns the short contract. Before re-dispatching the reviewer,
confirm the follow-up section exists and cites `path:line` for each
finding it answers; dispatch the re-review once it does.

**The re-review is scoped.** Dispatch
[re-review-prompt.md](../re-review-prompt.md) with the findings list, the
brief, the report file, and the round number. The re-reviewer verdicts
each finding ADDRESSED or NOT ADDRESSED and flags new errors in the
follow-up only. New Critical/Important errors in the follow-up join the
open findings list. Out-of-scope observations go to the ledger as deferred
minors — they never extend the loop.

**After each round,** append to the ledger:
`Task <N>: follow-up round <R>/5 (<X> addressed, <Y> open — <finding one-liners>)`

Never answer findings yourself in the controller session — your context
stays clean for coordination, and controller reads skip review.

**The breaker.** When round 5's re-review still leaves findings open, stop
dispatching. Adjudicate each open finding yourself — you hold the plan and
the cross-task context the reviewer lacks:

- **The reviewer is wrong, or the point is contestable:** park it —
  `Task <N>: parked — <finding> — Ruling: <why the answer stands>`. The
  final review sees both sides.
- **Real, but nothing downstream depends on it:** park it the same way,
  with a ruling that says it's real and goes to the final findings as an
  open question.
- **Real and load-bearing** — a later task builds on this answer, or it
  reveals a plan defect: rule on the smallest correction (a narrowed
  claim, a new task), ledger it as `Task <N>: Ruling: <finding> — <what
  you decided and why>`, and carry it into the dependent task's dispatch.
  Parking a wrong answer silently lets every dependent task build on it.
  Stop only when the defect leaves every path forward a guess.

Adjudicate only at the cap. Adjudicating earlier to end a loop is
pre-judging with a different name. Every adjudication is a ledger entry —
a silent discard is forbidden.
