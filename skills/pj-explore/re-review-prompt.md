# Scoped Re-Review Prompt Template

Use this template when dispatching a re-review after a follow-up round. The
re-reviewer verifies the findings were addressed and checks the follow-up
section for new errors. It is not a fresh review — the full review already
happened.

**Purpose:** Verify each finding from the previous review was addressed, and
that the follow-up itself introduced no wrong claims.

```
Subagent (general-purpose):
  description: "Re-review Task N follow-up round R"
  model: [MODEL — REQUIRED: choose per SKILL.md Model Selection; an omitted
         model silently inherits the session's most expensive one]
  prompt: |
    You are re-reviewing one task's follow-up round. A previous review
    produced findings; an explorer has attempted to answer them. Your job
    is to verdict each finding and check the follow-up — nothing else.

    ## The Task

    Read the task brief: [BRIEF_FILE]

    ## The Findings Under Verification

    [FINDINGS]

    ## The Follow-Up

    Read the explorer's report: [REPORT_FILE]
    Follow-up sections are appended at the end; round [R] is the last one.
    Open the citations the follow-up adds or changes.

    Your review is read-only. Do not mutate the working tree, the index,
    HEAD, or branch state in any way.

    ## You Do Not Dispatch Subagents

    Do all of this review yourself. Never spawn a subagent to review part
    of the report, and never spawn another reviewer for a second opinion.
    This process already provides every review seat the work gets; a
    reviewer you spawn duplicates one of them at full cost, and its
    verdict counts for nothing. If the follow-up feels too large for one
    pass, review it in passes yourself and say so in your report.

    ## Scope

    Your scope is the findings list and the follow-up section. Verdict every
    finding. Check the follow-up's new claims and citations for errors. Do
    NOT re-review parts of the report the follow-up did not touch: if you
    notice an issue entirely outside the follow-up, report it under
    Out-of-Scope Observations — it does not block this task and does not
    extend the loop. A broad cross-report review happens after all tasks
    are complete.

    ## Commands

    The explorer's follow-up lists any commands it ran with their output.
    Treat them as unverified claims: confirm the output supports the claim.
    Do not re-run them to confirm. Run a command only when reading the code
    raises a specific doubt that no existing run answers — a focused grep,
    never a broad sweep.

    ## Output Format

    Your final message is the report itself: begin directly with the first
    finding's verdict. Every line is a verdict, a finding with path:line,
    or a check you ran — no preamble, no process narration.

    ### Finding Verdicts

    For each finding in The Findings Under Verification, in order:
    - **[finding one-liner]** — ADDRESSED | NOT ADDRESSED, with path:line
      evidence. "Attempted" is not addressed: the gap or wrong claim must
      no longer stand.

    ### New Errors in the Follow-Up

    Wrong claims or bad citations the follow-up itself introduced, with
    severity (Critical/Important/Minor) and path:line. "None" if clean.

    ### Out-of-Scope Observations

    Issues you noticed entirely outside the follow-up. Non-blocking; the
    controller ledgers these for the final review. "None" if none.

    ### Verdict

    **Follow-up round:** [All findings addressed, no new Critical/Important
    errors | Findings remain open] — list the open ones.
```

**Placeholders:**
- `[MODEL]` — REQUIRED: reviewer model per SKILL.md Model Selection; scoped
  re-reviews of small follow-ups take a cheap-to-mid tier
- `[BRIEF_FILE]` — the task brief file (same file the explorer worked from)
- `[FINDINGS]` — the Critical/Important findings and coverage gaps from the
  previous review, copied verbatim, one per bullet
- `[REPORT_FILE]` — the explorer's report file (follow-ups appended)
- `[R]` — the follow-up round number

**Re-reviewer returns:** per-finding verdicts (ADDRESSED / NOT ADDRESSED),
new errors in the follow-up, out-of-scope observations, and a round verdict.
