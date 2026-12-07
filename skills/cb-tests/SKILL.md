---
name: cb-tests
description: Run Couchbase query integration tests end to end - repo sync, make, cluster_run server on :9000, then all tests or one test (file, GSI case, package or Test name), then stop the server. Use when the user asks to run query tests, GSI tests, runAlltest.sh or runSingleTest.sh.
argument-hint: "[test file | gsi case | package dir | TestName] [skip sync] [skip build]"
---

# cb-tests

Run the query test suite from source against a local `cluster_run` server.

- `CB_ROOT` = `~/Workspace/Couchbase_Ponyo` (the folder with `.repo`).
- Query repo = `$CB_ROOT/goproj/src/github.com/couchbase/query`.
- Scripts live in this skill's `scripts/` folder. Call them by absolute path.
- Each step ends on its **gate**. Pass the gate before the next step.
- On any error, open the step's reference file and follow the matching case.
  When you fix a new error, add a case to that file (symptom, cause, fix).

## Logs

Every command of a skill run writes its output to its own file in one run folder:
`$CB_ROOT/.cb-tests/<timestamp>/NN-<command>.log`, for example `06-repo-sync.log`,
`14-gsi-runtest-xattrs.log`. NN gives the order. Each file starts with the command,
its folder and start time, and ends with its exit code.

- Step 1 makes the folder and prints `logs: <dir>`. Put `CB_TESTS_LOG_DIR=<dir>`
  in front of every later script call, so all logs go to the same folder.
- The scripts log their own commands. Run any other command (make, git, curl, a
  fix you try) as `CB_TESTS_LOG_DIR=<dir> scripts/log.sh <short-name> <cmd...>`.
  Pick a name that says what ran: `make-j12`, `make-clean`, `git-rebase-abort-query`.
- Each call prints one line `[exit N] <name> -> <file>`, and the last log lines on
  failure. Read the file for more.

## Step 1: Resolve the target

Run `scripts/run.sh --plan <target>` (no target = all tests). It prints the
resolved command, `needs server: yes|no` and `logs: <dir>`.
Gate: the plan names one target, and you have the log folder. A GSI case name wins over a same-named
`test/filestore/test_cases/<x>` package; pass the full path for the filestore one.

## Step 2: Sync

Skip if the user said "skip sync". Run `scripts/sync.sh`. It saves local changes,
runs `repo sync`, moves branches that are behind their upstream, and restores the
changes. On exit 1 or 5, follow [references/sync.md](references/sync.md).
Gate: `sync.sh` exits 0, or you resolved every `CONFLICT` line from its summary.

## Step 3: Build

Skip if the user said "skip build". Follow [references/build.md](references/build.md).
Gate: `log.sh make-j12 make -j12` in `$CB_ROOT` exits 0.

## Step 4: Start the server

Only if the plan says `needs server: yes`. Run `scripts/server.sh start`.
Details and errors: [references/server.md](references/server.md).
Gate: it prints `Server ready on :9000`.

## Step 5: Run the tests

Run `scripts/run.sh <target>` with Bash `run_in_background: true` (all tests take
a long time; one GSI case takes minutes). It applies
`scripts/test-cluster-run.patch`, runs, reverts the patch, and prints a summary.
Errors and triage: [references/tests.md](references/tests.md).
Gate: the run finished and you read its summary. A test failure is a result, not
a reason to loop: report it. Fix only environment errors (build failed for an
env reason, port, auth, patch), then run again.

## Step 6: Stop the server

Always, also after failures: `scripts/server.sh stop`. It stops only the server
that step 4 launched.
Gate: it prints `[exit 0] cluster_run-stop`.

## Report

- The target, the command that ran, and the log folder.
- Exit code, packages ok, and every `--- FAIL` / `FAIL` line with its log path.
- Each environment fix you made, and each reference file you added a case to.
