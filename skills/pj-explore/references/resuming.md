# Resuming From an Existing Ledger

Part of pj-explore. This plan's workspace already has a ledger at
`<workspace>/progress.md`.

If the ledger's first line names your plan file, tasks with a `Task <N>:
complete` line are DONE — do not re-dispatch them; resume at the first
task without one. A task whose last line is a follow-up round is mid-loop:
resume the loop at the next round. A ledger whose first line names a
different plan file is another plan's progress: leave it in place and
start your own, fresh.

If the plan file on disk differs from the user's current input (a new
topic that slugged to the same name), write a new plan with a distinct
slug instead of resuming.
