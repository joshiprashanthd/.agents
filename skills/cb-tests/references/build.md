# Build

All commands run in `$CB_ROOT`. A full build can take a long time: use Bash
`run_in_background: true`.

## Procedure

1. Stop a server that this skill launched (`scripts/server.sh stop`). It runs from `install/`.
2. `CB_TESTS_LOG_DIR=<dir> scripts/log.sh make-j12 make -j12` (log: `<dir>/NN-make-j12.log`).
3. If it fails, find the first real error, not the last line:
   `grep -n -m10 -E 'error:|Error [0-9]+|FAILED:|CMake Error' <dir>/*-make-j12.log`
4. Match it to a case below. If no case matches: `log.sh make-clean make clean`, then step 2 again.
   `make clean` deletes `build/`, `install/` and `ns_server/_build`. The next build is a full build.
5. If the clean build also fails: research the error yourself. Read the failing
   target's source and its recent `git log`. Fix the cause. Add a case below.

## Known errors

### Stale CMake state after sync (`No rule to make target`, `CMake Error` about a moved/missing file)
Cause: the sync renamed or removed files that the CMake cache still names.
Fix: `make clean`, then build again.

### Go compile error that names a function in another repo (`too many arguments in call to ...`, `undefined: ...`)
Cause: two repos are at different revisions, usually a topic branch behind upstream.
Fix: run `scripts/sync.sh` (it moves branches that are behind). `make clean` does not fix this. If sync.sh shows no update, see "Branch tracks another branch" in [sync.md](sync.md).

<!-- Add new cases above this line: ### symptom, Cause:, Fix:. -->
