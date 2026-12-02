# The Pre-flight Scan

Part of pj-explore. Run it once, before dispatching Task 1.

Before dispatching Task 1, scan the exploration plan once for conflicts,
writing down what you checked as you check it:

- tasks that overlap (two tasks would read and answer the same code), or
  that contradict the plan's Global Constraints (a task that starts outside
  the boundary)
- gaps: a part of the user's input — a named file, a named directory, a
  facet of the topic — that no task covers
- tasks that depend on another task's answer (they cannot run in the same
  parallel wave)

The scan's output is a table, not a verdict. One row for every pair of tasks
that share a file or a symbol: the two tasks, what each asks about it, and
what you found. One row for every item of the user's input: which task
covers it. One row for every task: whether its question, its "Start from",
and its "Done when" agree with each other. "The scan is clean" without
those rows is not a scan you ran.

Write the table to the ledger. Rule on everything you find before
exploration begins — merge overlapping tasks, add a task for each gap, order
dependent tasks into waves — and record each ruling in the ledger. If the
scan is clean, proceed without comment. The user's input is the binding
authority, the plan is its argument. Then dispatch the first wave. The
review loop remains the net for gaps that only emerge from reading the code.
