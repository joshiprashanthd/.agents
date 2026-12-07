# Tests

## Targets

`scripts/run.sh [--plan] [-v] [target]` resolves the target like this:

| Target | Example | Runs (in `query/test`) | Server |
|---|---|---|---|
| none or `all` | | `./runAlltest.sh -s` | yes |
| GSI case | `string_functions`, `test/gsi/test_cases/xattrs` | `bucket_create.sh`, `gsi/runtest.sh <case>`, `bucket_delete.sh` | yes |
| `*.go` file | `xattr.go`, `test/filestore/json_test.go` | its package (GSI case or `runSingleTest.sh <dir>`) | per package |
| package dir | `value`, `test/filestore/test_cases/joins/testfs`, `query-ee/updstat` | `./runSingleTest.sh <dir>` | no |
| `Test<Name>` | `TestBitwiseFunctions` | the whole package that defines it | per package |

- `-s` skips GSI cases `curl`, `fts` and `natural`. `natural` asks for secret
  credentials on stdin; `fts` needs the FTS service, which step 4 does not start.
  Run them only when the user asks and gives what they need.
- shortcut: a `Test<Name>` target runs its whole package, because `runSingleTest.sh`
  and `gsi/runtest.sh` take no `-run` flag. Add `-run` support to `run.sh` if
  single-function runs become common.
- Logs: `<run dir>/NN-runAlltest-s.log`, `NN-gsi-runtest-<case>.log` or
  `NN-runSingleTest-<dir>.log`, next to `bucket_create`, `git-apply-…` logs. The script prints a summary of
  `--- FAIL`, `FAIL` and `panic:` lines at the end.

## The patch

The repo scripts expect a server on :8091 and paths of an installed server
(`/Applications/Couchbase Server.app`, `$GOPATH`). `scripts/test-cluster-run.patch`
changes them, only for the run, to:

- `CB_PORT` (9000) for REST, cbauth URLs and bucket/user setup,
- `CB_KV_PORT` (12000) for the gocb connection in the `xattrs` case,
- `CB_ROOT` paths for cgo flags, `install/lib` and `install/bin` (`cbimport`, `js-evaluator`).

`run.sh` applies it, and reverts it on exit. If the run was killed (not
interrupted), the patch can stay applied. The next run then says
`already applied; leaving it in place` and does not revert it. Revert by hand:
`git -C <query repo> apply -R <skill>/scripts/test-cluster-run.patch`.

The old copy at `query/test-cluster-run.patch` is stale. This skill does not use it.

### Refresh the patch (when `run.sh` says it does not apply)

Upstream changed a patched file. In the query repo:

1. Check the 9 files in the patch have no user changes: `git status --short test/`.
2. `git apply --reject <skill>/scripts/test-cluster-run.patch`.
3. For each `*.rej`, make the same change by hand in the new code, with the intent above.
4. `git diff -- <the 9 files> > <skill>/scripts/test-cluster-run.patch`.
5. `git checkout -- <the 9 files>` and delete the `*.rej` files.
6. Check: `git apply --check <skill>/scripts/test-cluster-run.patch`.

## Known errors

### `[build failed]` with an error from another repo (`too many arguments in call to dictionary.DropDictionaryEntry`)
Cause: `query` and `query-ee` (or another dependency) are at different revisions.
Fix: run `scripts/sync.sh` (it moves branches that are behind), then run again. If sync.sh shows no update, see "Branch tracks another branch" in [sync.md](sync.md).

### `[build failed]` in a file the user changed
Cause: the user's own uncommitted change does not compile.
Fix: report the compiler error. Do not edit the user's change unless they ask.

### cgo or link errors (`library not found`, `'openssl/...' file not found`, `dyld: Library not loaded`)
Cause: `install/lib` or `build/tlm/deps/openssl.exploded` is missing or old.
Fix: build again ([build.md](build.md)). Check the patch was applied (the log says so).

### `no initialized server on :9000` (exit 3)
Fix: `scripts/server.sh start`, then run again.

### `Keyspace not found`, `bucket ... not found`, many failures at the start of a GSI case
Cause: buckets are not ready, or the server lost them.
Fix: `scripts/server.sh status`. Run the target again. `run.sh` recreates buckets.

### `Unable to initialize cbauth` or 401 errors in GSI tests
Cause: cbauth URLs point at the wrong port, so the patch was not applied.
Fix: check the log has `test-cluster-run.patch applied.` and `test/gsi/exportval.sh`
uses `CB_PORT` during the run.

### Filestore `test_cases` fail to open data
Cause: `test/filestore/data/dimestore/*` is missing. `run.sh` makes it for package
targets; `bucket_create.sh` makes it for the others.
Fix: check the run went through `run.sh`.

### `nothing matches '<absolute path>'` from `run.sh --plan`
Cause: `resolve` took targets relative to the query repo only.
Fix: done in `run.sh`. It now removes the `$Q/` prefix, so an absolute path in query works.

<!-- Add new cases above this line: ### symptom, Cause:, Fix:. -->
