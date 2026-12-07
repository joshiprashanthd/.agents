#!/bin/bash
# Save local changes, repo sync, move topic branches up to their upstream,
# then put the local changes back.
# Usage: sync.sh [repo sync args]   (default: -j12 --fail-fast)
# Exit: 0 ok | 1 repo sync failed (changes restored) | 5 conflicts to resolve
# Backups: $CB_ROOT/.cb-tests/backups/<ts>/ (patches) and refs/cb-tests-backup/<ts>/<branch>
# Logs: one file per command in $CB_TESTS_LOG_DIR (see lib.sh).
set -u
source "$(dirname "$0")/lib.sh"
TS=$(date +%Y%m%d-%H%M%S)
BK=$STATE/backups/$TS
MSG="cb-tests $TS"
[ $# -eq 0 ] && set -- -j12 --fail-fast
cd "$CB_ROOT" || exit 1
mkdir -p "$BK"

run repo-forall-list-projects repo forall -c 'echo "$REPO_PATH"'
paths=$(grep -E '^[A-Za-z0-9_./-]+$' "$LAST_LOG")
[ -n "$paths" ] || { echo "ERROR: repo forall listed no projects in $CB_ROOT"; exit 1; }

stashed=() updated=() conflicts=() notes=()

# busy <path>: a rebase, merge or cherry-pick is open there
busy() {
  local gd f
  gd=$(git -C "$1" rev-parse --absolute-git-dir 2>/dev/null) || return 1
  for f in rebase-merge rebase-apply MERGE_HEAD CHERRY_PICK_HEAD; do
    [ -e "$gd/$f" ] && { echo "$f"; return 0; }
  done
  return 1
}

# A half-done rebase/merge must be finished by a human first; touch nothing.
for p in $paths; do
  what=$(busy "$p") && conflicts+=("$p: $what in progress before sync")
done
if [ ${#conflicts[@]} -gt 0 ]; then printf 'CONFLICT %s\n' "${conflicts[@]}"; exit 5; fi

# 1. Save: patch file (plain backup) + stash (what we restore from).
for p in $paths; do
  [ -n "$(git -C "$p" status --porcelain 2>/dev/null)" ] || continue
  f=$BK/${p//\//_}
  git -C "$p" diff HEAD --binary >"$f.patch"
  git -C "$p" status --porcelain >"$f.status"
  if run "git-stash-push-$(proj "$p")" git -C "$p" stash push -u -m "$MSG" &&
     [ -z "$(git -C "$p" status --porcelain)" ]; then
    stashed+=("$p")
  else
    echo "ERROR: could not stash $p; restoring stashes made so far"
    for s in ${stashed[@]+"${stashed[@]}"}; do run "git-stash-pop-$(proj "$s")" git -C "$s" stash pop; done
    exit 1
  fi
done

# 2. Sync.
run repo-sync repo sync "$@"
sync_rc=$?

# 3. Move topic branches that are behind their upstream (skip when sync failed).
if [ $sync_rc -eq 0 ]; then
  for p in $paths; do
    b=$(git -C "$p" symbolic-ref -q --short HEAD) || continue # detached: repo sync moved it
    git -C "$p" rev-parse -q --verify '@{u}' >/dev/null || continue
    n=$(proj "$p")
    run "git-fetch-$n-$b" git -C "$p" fetch "$(git -C "$p" config "branch.$b.remote")" ||
      notes+=("$p: fetch of $b upstream failed; compared with the last fetched state")
    read -r ahead behind < <(git -C "$p" rev-list --left-right --count 'HEAD...@{u}')
    [ "$behind" -gt 0 ] || continue
    up=$(git -C "$p" rev-parse --abbrev-ref '@{u}')
    run "git-update-ref-backup-$n-$b" git -C "$p" update-ref "refs/cb-tests-backup/$TS/$b" HEAD
    if [ "$ahead" -eq 0 ]; then
      run "git-merge-ff-only-$n-$b" git -C "$p" merge --ff-only '@{u}' &&
        updated+=("$p: $b fast-forwarded $behind commits to $up")
    elif run "git-rebase-$n-$b" git -C "$p" rebase --rebase-merges '@{u}'; then
      updated+=("$p: $b rebased ($ahead local commits) onto $up, was $behind behind")
    else
      run "git-rebase-abort-$n-$b" git -C "$p" rebase --abort
      conflicts+=("$p: rebase of $b onto $up conflicts; aborted, branch unchanged ($ahead ahead, $behind behind)")
    fi
  done
fi

# 4. Restore local changes. On conflict git keeps the stash and leaves markers.
for p in ${stashed[@]+"${stashed[@]}"}; do
  n=$(proj "$p")
  if what=$(busy "$p"); then
    conflicts+=("$p: $what in progress (left by repo sync); stash '$MSG' not popped")
  elif ! git -C "$p" stash list -1 --format=%s | grep -qF "$MSG"; then
    conflicts+=("$p: top stash is not '$MSG'; not popped, find it in git stash list")
  elif ! run "git-stash-pop-$n" git -C "$p" stash pop; then
    conflicts+=("$p: stash pop conflicts; stash kept as stash@{0}, files: $(git -C "$p" diff --name-only --diff-filter=U | tr '\n' ' ')")
  fi
done

echo
echo "== sync summary =="
echo "repo sync exit: $sync_rc"
echo "backups: $BK"
echo "logs: $LOGDIR"
for x in ${updated[@]+"${updated[@]}"}; do echo "updated: $x"; done
for x in ${notes[@]+"${notes[@]}"}; do echo "note: $x"; done
for x in ${conflicts[@]+"${conflicts[@]}"}; do echo "CONFLICT $x"; done
[ ${#conflicts[@]} -gt 0 ] && exit 5
[ $sync_rc -ne 0 ] && exit 1
exit 0
