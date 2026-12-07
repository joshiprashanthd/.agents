# Sync

Run `scripts/sync.sh` (it runs in `$CB_ROOT`; extra args go to `repo sync`,
default `-j12 --fail-fast`). Use Bash `run_in_background: true`. It does 4 things:

1. **Save.** For every project with changes (tracked or untracked, not ignored), it
   writes a plain patch to `$CB_ROOT/.cb-tests/backups/<ts>/<path>.patch`, then
   `git stash push -u -m "cb-tests <ts>"`.
2. **Sync.** `repo sync`.
3. **Catch up.** For every project on a branch that is behind its upstream (`@{u}`),
   it saves the old tip as `refs/cb-tests-backup/<ts>/<branch>`, then
   fast-forwards (no local commits) or `git rebase --rebase-merges @{u}`.
   `repo sync` does not do this for a published topic branch, so without it a
   repo stays old (seen: `query-ee` on `any-all`, 44 behind, so `query` did not compile).
   On a rebase conflict it runs `git rebase --abort`: the branch stays as it was.
4. **Restore.** `git stash pop` in each saved project. On a conflict git keeps
   the stash and leaves conflict markers.

Exit codes: `0` ok, `1` repo sync failed (changes restored; nothing rebased),
`5` conflicts. Read the `== sync summary ==` block. Each `CONFLICT` line names the
project and the case. Nothing is lost in any case: the stash, the patch file and
the backup ref all stay.

## Conflict cases (exit 5)

Resolve each one yourself. Keep both intents: the upstream change and the user's
change. If the right merge is not clear, undo as written and ask the user.

### `<branch> in progress before sync`
A rebase, merge or cherry-pick was open before the run. The script changed nothing.
Ask the user to finish or abort it. It is their work in progress.

### `rebase of <branch> onto <upstream> conflicts; aborted`
In that project:
1. `git stash push -u -m "cb-tests manual"` (if `git status --porcelain` shows changes).
2. `git rebase --rebase-merges @{u}`. Fix each conflicted file, `git add` it,
   `git rebase --continue`.
3. `git stash pop` (if you stashed in step 1).
Undo: `git rebase --abort`, or `git reset --hard refs/cb-tests-backup/<ts>/<branch>`
when the tree is clean.

### `stash pop conflicts; stash kept as stash@{0}`
The files listed have conflict markers (`git status` shows `UU`).
1. Fix the markers in each file.
2. `git restore --staged <files>` (keep them as unstaged changes, as before).
3. `git stash drop` only after `git diff` shows the user's change is in place.
Undo: `git checkout -- <files>`, then `git stash pop` later on the old base.

### `top stash is not 'cb-tests <ts>'; not popped`
Something pushed a stash during the run. Find `cb-tests <ts>` in `git stash list`
and `git stash pop stash@{N}`.

## Other errors

### `repo sync` fails (exit 1)
Read its first error line. Changes are already restored.
- `fatal: Could not read from remote repository`, timeouts: VPN off or SSH key not
  loaded. Tell the user. Run again after they fix it.
- `contains uncommitted changes`: a change that `git status --porcelain` did not show
  (for example, a submodule). Stash that project by hand, run again.

### `could not stash <path>`
The script popped every stash it made and stopped before the sync.
Run `git -C <path> stash push -u` by hand to see the error.

### Branch tracks another branch than the manifest wants
`sync.sh` moves a branch to its own upstream. If `query` and `query-ee` track
different upstreams (for example `master` and `morpheus`), they can still not
compile together. Check: `git -C <path> rev-parse --abbrev-ref @{u}` in both.
Ask the user which line they want.

### `SyncFailFastError ... query rebase <sha>^1`, then `rebase-merge in progress (left by repo sync); stash ... not popped`
Cause: `.repo/manifests` is broken (`rev-parse HEAD on manifests failed`), so the
manifest is old and pins `query` to an older `revision`. `repo sync` rebases the
local branch (many commits ahead) onto that pin, and the rebase stops on a conflict.
`sync.sh` sees the open rebase and keeps the stash.
Fix: in query, run `git rebase --abort`. Check that `git stash list -1` is
`cb-tests <ts>`, then run `git stash pop`. Do not run repo sync again until the
user repairs `.repo/manifests` (`repo init` again). Build what is checked out.

<!-- Add new cases above this line: ### symptom, then cause and fix. -->
