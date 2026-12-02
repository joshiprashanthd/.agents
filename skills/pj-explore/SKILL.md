---
name: pj-explore
description: Explore a codebase by dispatching read-only explorer subagents per question, a review of each report, and a cross-report review at the end. Accepts a broad topic, or exact files or directories.
disable-model-invocation: false
argument-hint: "A broad topic (e.g. 'DCP backfill'), or exact files/directories to explore"
---

# Subagent-Driven Exploration

Explore a topic by dispatching a fresh explorer subagent per question, a task review (question coverage + evidence quality) after each, and a broad cross-report review at the end. Nothing in the codebase is changed. The product is a set of verified findings with `path:line` citations.

**Why subagents:** You delegate questions to specialized agents with isolated context. By precisely crafting their instructions and context, you ensure they stay focused and succeed at their task. They should never inherit your session's context or history — you construct exactly what they need. This also preserves your own context for coordination work: file dumps stay in their context, only conclusions reach yours.

**Core principle:** Fresh subagent per question + task review (coverage + evidence) + broad final review = trustworthy findings, fast iteration

**Read-only:** Explorers, reviewers and you never modify the codebase, the index, HEAD, or branch state. The only files anyone writes are inside this exploration's workspace (briefs, reports, ledger, findings).

**Narration:** between tool calls, narrate at most one short line — the
ledger and the tool results carry the record.

**Continuous execution:** Do not pause to check in with your human partner between tasks. Execute all tasks from the exploration plan without stopping. The only reasons to stop are the four named below, or all tasks complete. "Should I continue?" prompts and progress summaries waste their time — they asked you to explore, so explore.

**Rulings, not stalls.** A running exploration does not wait on a human.
Conflicting reports, ambiguities, plan defects, a cap you would have asked to
exceed — decide them. The user's input (the topic or the named paths) is the
binding authority, the exploration plan is its argument, and your judgment
settles what neither answers. Record every decision in the ledger as
`Ruling: <what you decided> — <why> — <what it costs if wrong>`, and keep
going. A wrong ruling costs a finding your human partner can see and
re-check; a session parked on a question costs their whole day and buys
nothing.

Four things stop you, and only these: any action that would write outside
the workspace or change the codebase; running anything with side effects
outside this machine (network calls, databases, deploys, cluster commands);
a security-sensitive action (reading secrets, credentials, private keys); and
a topic so vague that every exploration plan is a guess. For those, stop and
ask.

## When to Use

```dot
digraph when_to_use {
    "Need to understand code, not change it?" [shape=diamond];
    "Topic spans several files or questions?" [shape=diamond];
    "Exact file or symbol already named, one question?" [shape=diamond];
    "pj-explore" [shape=box];
    "Read it directly" [shape=box];
    "Use an implementation skill" [shape=box];

    "Need to understand code, not change it?" -> "Topic spans several files or questions?" [label="yes"];
    "Need to understand code, not change it?" -> "Use an implementation skill" [label="no"];
    "Topic spans several files or questions?" -> "pj-explore" [label="yes"];
    "Topic spans several files or questions?" -> "Exact file or symbol already named, one question?" [label="no"];
    "Exact file or symbol already named, one question?" -> "Read it directly" [label="yes"];
    "Exact file or symbol already named, one question?" -> "pj-explore" [label="no"];
}
```

**vs. reading it yourself (inline):**
- Fresh subagent per question (no context pollution) instead of one context reading every file
- Review after each report (coverage + evidence) instead of trusting first reads
- Costs a fresh context per question and per review; inline costs one context that fills with file dumps

## The Process

```dot
digraph process {
    rankdir=TB;

    subgraph cluster_per_task {
        label="Per Task (independent tasks run in parallel)";
        "Dispatch explorer subagent (./explorer-prompt.md)" [shape=box];
        "Explorer asks questions?" [shape=diamond];
        "Answer questions, provide context" [shape=box];
        "Explorer reads, traces, cites, self-reviews" [shape=box];
        "Dispatch task reviewer (./task-reviewer-prompt.md)" [shape=box];
        "Coverage ✅ and evidence approved?" [shape=diamond];
        "Follow-up loop: read references/fix-loop.md before every round" [shape=box];
        "Append completion to ledger, mark todo complete" [shape=box];
    }

    "Setup: parse input, write exploration plan, workspace, ledger check, pre-flight review" [shape=box];
    "More tasks remain?" [shape=diamond];
    "Final review and finish: read references/final-review.md" [shape=box];
    "Write findings.md, present findings and rulings" [shape=box style=filled fillcolor=lightgreen];

    "Setup: parse input, write exploration plan, workspace, ledger check, pre-flight review" -> "Dispatch explorer subagent (./explorer-prompt.md)";
    "Dispatch explorer subagent (./explorer-prompt.md)" -> "Explorer asks questions?";
    "Explorer asks questions?" -> "Answer questions, provide context" [label="yes"];
    "Answer questions, provide context" -> "Explorer reads, traces, cites, self-reviews";
    "Explorer asks questions?" -> "Explorer reads, traces, cites, self-reviews" [label="no"];
    "Explorer reads, traces, cites, self-reviews" -> "Dispatch task reviewer (./task-reviewer-prompt.md)";
    "Dispatch task reviewer (./task-reviewer-prompt.md)" -> "Coverage ✅ and evidence approved?";
    "Coverage ✅ and evidence approved?" -> "Append completion to ledger, mark todo complete" [label="yes"];
    "Coverage ✅ and evidence approved?" -> "Follow-up loop: read references/fix-loop.md before every round" [label="no"];
    "Follow-up loop: read references/fix-loop.md before every round" -> "Append completion to ledger, mark todo complete" [label="addressed, or parked at the cap"];
    "Append completion to ledger, mark todo complete" -> "More tasks remain?";
    "More tasks remain?" -> "Dispatch explorer subagent (./explorer-prompt.md)" [label="yes"];
    "More tasks remain?" -> "Final review and finish: read references/final-review.md" [label="no"];
    "Final review and finish: read references/final-review.md" -> "Write findings.md, present findings and rulings";
}
```

## Setup

### Parse the input

The input is one of:

- **A broad topic** ("DCP backfill", "how auth works"): find the system
  boundary first. Run a cheap orientation pass yourself — `git ls-files`,
  a top-level listing, a few greps for the topic's key terms — to name the
  directories and entry points it touches. Keep it to a handful of tool
  calls; the explorers do the reading.
- **Exact files or directories:** these ARE the boundary. Check they exist
  (`ls`). The questions are: what each one does, how they connect to each
  other, and how the rest of the codebase reaches them.

If the topic is so vague that you cannot name a boundary, ask one question:
what does the user want to be able to do after this? That is the only
pre-plan question allowed.

### Write the exploration plan

You write the plan; the user did not give you one. Put it at
`<repo-root>/.pj-explore/<topic-slug>.md`, where `<repo-root>` is what this
skill's `bash scripts/sdd-repo` prints. Shape:

```markdown
# Exploration: <topic>

## Goal
<one sentence: what the user will understand after this>

## Global Constraints
- Boundary: <dirs/files in scope>
- Out of scope: <what explorers must not chase>
- Input as given: <the user's words, verbatim>

### Task 1: <one question>
Question: <the exact question to answer>
Start from: <paths, symbols, or grep terms>
Done when: <what the answer must contain>

### Task 2: ...
```

Each task holds **one** question. Typical cover for a broad topic, one task
each: entry points and how it runs; the main flow end to end; persistent
state (schema, files, caches); outside boundaries (network, config, env
vars, flags); error and failure paths; tests that pin the behavior. For
named files: one task per file or tight group, plus one task for how they
connect. 3 to 8 tasks. The `### Task N` headings must use the English word
"Task" — `task-brief` depends on it.

### Workspace and ledger

Conversation memory does not survive compaction. In real sessions,
controllers that lost their place have re-dispatched entire completed task
sequences — the single most expensive failure observed. Track progress in
a ledger file, not only in todos.

- Each plan owns a workspace: once the plan is written, run this skill's
  `bash scripts/sdd-workspace PLAN_FILE` by its absolute path, from the
  working tree you're exploring — it prints the plan's git-ignored
  directory (under `<repo-root>/.pj-explore/`), home to
  every artifact for THIS plan: ledger, briefs, reports, findings.
  Another plan's directory is never yours to read or write.
- Check for this plan's ledger at `<workspace>/progress.md`. If one exists,
  read [references/resuming.md](references/resuming.md) before anything
  else: it says whose ledger it is and where to resume.
- Create the ledger with its identity as the first line:
  `# Explore ledger — plan: <plan file path>`.
- The ledger is your recovery map: the report files it names exist on disk
  even when your context no longer remembers creating them. After
  compaction, trust the ledger and the report files over your own
  recollection.
- `git clean -fdx` will destroy the workspace (it's git-ignored scratch); if
  that happens, start the plan again.

Create a todo per task.

Before dispatching Task 1, read [references/preflight.md](references/preflight.md)
and run the conflict scan it describes. Its table and rulings go in the
ledger.

## Model Selection

Use the least powerful model that can handle each role to conserve cost and increase speed.

**Mechanical lookup tasks** (where is X defined, list the callers of Y, what config keys exist; 1-2 files): use a fast, cheap model (`haiku`).

**Tracing and judgment tasks** (follow a flow across files, explain why a branch exists, map state changes): use a standard model (`sonnet`).

**Architecture and design tasks** (why is the system shaped this way, how do subsystems interact, what are the invariants): use the most capable available model (`opus`).
The final cross-report review is one of these — dispatch it on the most
capable available model, not the session default.

**Review tasks**: choose the model with the same judgment, scaled to the
report's size, complexity, and risk. A short lookup report does not need the
most capable model; a concurrency or lifecycle explanation does. Scoped
re-reviews of small follow-ups take a cheap-to-mid tier.

**Follow-up escalation (rounds 4-5)**: use a model at least one tier above
the explorer that got stuck.

**Always specify the model explicitly when dispatching a subagent.** An
omitted model inherits your session's model — often the most capable and
most expensive — which silently defeats this section.

**Turn count beats token price.** Wall-clock and context cost scale with how
many turns a subagent takes, and the cheapest models routinely take 2-3× the
turns on multi-step work — costing more overall. Use a mid-tier model as the
floor for reviewers and for explorers tracing flows. Pure lookups with exact
symbols or paths take the cheapest tier.

**Task complexity signals (exploration tasks):**
- One question about 1-2 named files or symbols → cheap model
- A flow across multiple files or packages → standard model
- Requires design judgment or broad codebase understanding → most capable model

## The Task Loop

**Small same-shape work:** when the plan lists several small lookups of the
same kind across files, read [references/batching.md](references/batching.md)
before dispatching them.

Everything you paste into a dispatch prompt — and everything a subagent
prints back — stays resident in your context for the rest of the session
and is re-read on every later turn. Hand artifacts over as files.

**Parallel dispatch:** explorers are read-only, so they cannot conflict.
Dispatch every independent task in ONE message so they run concurrently.
A task that needs another task's answer waits for that task's completion
line in the ledger.

**Waiting on dispatched subagents:** never poll a wait interface with
short timeouts, and never sit in one silent, open-ended wait either.
While you have local work — ledger updates, dispatching the next review,
reading reports — keep working; child results arrive on their own.
When you are genuinely idle, wait in bounded stretches (five to ten
minutes, where your platform allows), and between stretches post one
line of status and reconcile your live children: list them, and chase
any that finished without reporting. A bounded stretch keeps nearly
all of a long wait's efficiency while guaranteeing a stuck or lost
child is noticed within minutes, not at the end of the session.

### 1. Dispatch the explorer

- **Task brief:** before dispatching an explorer, run this skill's
  `bash scripts/task-brief PLAN_FILE N` by its absolute path, from the
  working tree you're exploring — it extracts the task's full text to a
  uniquely named file and prints the path. Compose the dispatch so the
  brief stays the single source of
  requirements. Your dispatch should contain: (1) one line on where this
  question fits in the topic; (2) the brief path, introduced as "read this
  first — it is your question, with the exact paths and terms to start
  from"; (3) facts from earlier completed tasks that the brief cannot
  know (as `path:line` pointers, not prose); (4) your resolution of any
  ambiguity you noticed in the brief; (5) the report-file path and report
  contract. Exact values (paths, symbols, grep terms) appear only in the
  brief. Never make a subagent read the whole plan file.
- **Report file:** name the explorer's report file after the brief
  (brief `…/task-N-brief.md` → report `…/task-N-report.md`) and put it in
  the dispatch prompt. The explorer writes the full report there and
  returns only status, a one-line answer, citation count, and concerns.
- A dispatch prompt describes one task, not the session's history. Do not
  paste accumulated prior-task summaries ("what we know after Tasks 1-3")
  into later dispatches — a real session's dispatch hit 42k chars of which
  99% was pasted history. A fresh subagent needs its question, the
  pointers it starts from, and the global constraints. Nothing else.
- The dispatch carries the no-subagents contract (it is in the
  explorer template): the explorer never dispatches subagents —
  not helpers, and never a reviewer. Review arrives from you, after the
  report. In real sessions, every reviewer a worker spawned duplicated
  the task review the controller dispatched anyway — a full extra
  review seat per task.
- If an earlier task parked a finding in the area this task touches, carry
  a pointer to that ledger entry in the dispatch.
- Record the explorer's agent identity from the dispatch result —
  follow-up rounds 1-3 resume this agent.
- Use `subagent_type: general-purpose` (the explorer must write its report
  file; the built-in Explore type cannot write).

Template: [explorer-prompt.md](explorer-prompt.md)

### 2. Handle the report

Explorer subagents report one of four statuses. Handle each appropriately:

**DONE:** Dispatch the task reviewer with the brief path and the report path.

**Any other status** (DONE_WITH_CONCERNS, NEEDS_CONTEXT, BLOCKED): read
[references/handling-reports.md](references/handling-reports.md) and follow
it, every time you get one.

If the explorer asks questions — before starting or mid-task — answer
clearly and completely, provide additional context if needed, and don't
rush it into reading.

### 3. Review the task

Per-task reviews are task-scoped gates. The broad review happens once, at the
final cross-report review. Never skip the task review, and never accept a
report missing either verdict — question coverage AND evidence quality are
both required. Explorer self-review never replaces the task review; both are
needed.

- **Reviewer inputs:** the task reviewer gets two paths — the same brief
  file and the report file — plus the global constraints that bind the task.
  The report's content never enters your own context; the reviewer reads it.
- The global-constraints block you hand the reviewer is its attention
  lens. Copy it verbatim from the plan's Global Constraints section: the
  boundary, the out-of-scope list, and the user's input. The reviewer's
  template already carries the process rules (citation checks, verified
  vs assumed, review method) — the constraints block is for what THIS
  exploration demands.
- Do not add open-ended directives like "check all uses" or "trace
  everything" without a concrete, task-specific reason.
- Do not pre-judge findings for the reviewer — never instruct a reviewer to
  ignore or not flag a specific issue. If you believe a finding would be a
  false positive, let the reviewer raise it and adjudicate it in the review
  loop. If the prompt you are writing contains "do not flag," "don't treat X
  as a gap," "at most Minor," or "the plan chose" — stop: you are
  pre-judging, usually to spare yourself a review loop.
If the reviewer reports "⚠️ Cannot verify from report" items, read
[references/cannot-verify.md](references/cannot-verify.md) before you mark
the task complete.

Template: [task-reviewer-prompt.md](task-reviewer-prompt.md)

### 4. The follow-up loop

The loop triggers when the review reports coverage ❌, any Critical or
Important finding, or a ⚠️ item you confirmed as a real gap.

When it triggers, read [references/fix-loop.md](references/fix-loop.md) and
follow it. Read it again before every round, even if you read it earlier in
this session: it holds the round cap, the breaker, and the ledger line each
round writes, and your memory of it does not survive compaction.

### 5. Complete the task

When the review comes back clean — or every open finding is parked with a
ruling at the cap — append the completion line to the ledger in the same
message as your other bookkeeping:

- `Task <N>: complete (report <path>, review clean)`
- `Task <N>: complete (report <path>, <K> parked)` after a tripped breaker

Then mark the todo complete and move on. Never mark a task complete while
the review has open Critical/Important issues that are neither addressed
nor parked-with-ruling at the cap.

## Final Review

When every task is complete, read
[references/final-review.md](references/final-review.md) and follow it. It
covers the cross-report review, its single follow-up wave, and how you
finish.

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "Close enough on coverage" | Reviewer found coverage gaps = not done. Follow up or hit the cap and adjudicate — those are the only exits. |
| "I'll read the files myself, dispatching is overhead" | Controller reads pollute your context and skip review. Resume the explorer. |
| "One more round will converge" | Past the cap, rounds don't converge — the failure is structural. Adjudicate and route. |
| "The reviewer will just find something new anyway" | Scoped re-reviews verify follow-ups; they cannot wander. New findings outside the follow-up go to the ledger, not the loop. |
| "This finding is obviously wrong, I'll drop it" | You adjudicate only at the cap, and every ruling is a ledger entry. Silent discards are forbidden. |
| "The follow-up was small, skip the re-review" | Unreviewed claims are how wrong answers land. Every round ends with a scoped re-review. |
| "The report sounds right, citations are fine" | A citation nobody opened is a guess. The reviewer opens them. |
| "Ledger bookkeeping is overhead" | The ledger is what survives compaction. Controllers without one have re-dispatched entire completed task sequences. |
| "The explorer spawned its own reviewer — free extra assurance" | It's a duplicate seat reviewing the same report; the task review is the gate. A worker-spawned reviewer is a defect to flag, not rigor. |
