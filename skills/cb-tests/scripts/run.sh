#!/bin/bash
# Run query tests against the cluster_run server on :9000.
# Usage: run.sh [--plan] [-v] [target]
#   (no target) | all       every package + every GSI case (runAlltest.sh -s)
#   <gsi case>              e.g. string_functions  -> test/gsi/runtest.sh
#   <file>_test.go | <dir>  e.g. test/filestore/json_test.go, value, query-ee/updstat
#   Test<Name>              the package that defines func Test<Name>
#   --plan                  print the resolved command; run nothing
# Applies test-cluster-run.patch for the run and reverts it on exit.
# Logs: one file per command in $CB_TESTS_LOG_DIR (see lib.sh).
set -u
source "$(dirname "$0")/lib.sh"
Q=$CB_ROOT/goproj/src/github.com/couchbase/query
EE=$CB_ROOT/goproj/src/github.com/couchbase/query-ee
PATCH=$(cd "$(dirname "$0")" && pwd)/test-cluster-run.patch
AUTH=Administrator:password
export CB_PORT=9000 CB_KV_PORT=12000

plan= verbose= target=
for a; do
  case $a in
    --plan) plan=1 ;;
    -v) verbose=-v ;;
    *) target=$a ;;
  esac
done

die() { echo "ERROR: $*" >&2; exit 2; }

# Sets kind (all|gsi|pkg) and name from a directory inside query or query-ee.
from_dir() {
  local d
  d=$(cd "$1" && pwd -P) || die "no directory $1"
  case $d in
    "$Q"/test/gsi/test_cases/*)
      kind=gsi; name=${d#"$Q"/test/gsi/test_cases/}; name=${name%%/*} ;;
    "$Q") die "use no target to run everything" ;;
    "$Q"/*) kind=pkg; name=${d#"$Q"/} ;;
    "$EE" | "$EE"/*) kind=pkg; name=query-ee${d#"$EE"} ;;
    *) die "$1 is not inside query or query-ee" ;;
  esac
}

resolve() {
  local t=${target#"$Q"/} hits
  t=${t#query/}
  t=${t%/}
  if [ -z "$t" ] || [ "$t" = all ]; then kind=all; name=; return; fi
  if [ -d "$Q/test/gsi/test_cases/$t" ]; then kind=gsi; name=$t; return; fi
  case $t in
    *.go)
      if [ -f "$Q/$t" ]; then from_dir "$(dirname "$Q/$t")"; return; fi
      [[ $t == query-ee/* ]] && [ -f "$EE/${t#query-ee/}" ] && { from_dir "$(dirname "$EE/${t#query-ee/}")"; return; }
      hits=$(find "$Q" "$EE" -path '*/.git' -prune -o -type f -path "*/$t" -print 2>/dev/null) ;;
    Test*)
      hits=$(grep -rlE --include='*_test.go' "^func $t\(" "$Q" "$EE" 2>/dev/null) ;;
    *)
      [ -d "$Q/$t" ] && { from_dir "$Q/$t"; return; }
      [[ $t == query-ee* ]] && [ -d "$CB_ROOT/goproj/src/github.com/couchbase/$t" ] &&
        { from_dir "$CB_ROOT/goproj/src/github.com/couchbase/$t"; return; }
      die "unknown target '$target' (not a GSI case, file, package dir or Test name)" ;;
  esac
  [ -n "$hits" ] || die "nothing matches '$target'"
  local dirs
  dirs=$(for h in $hits; do dirname "$h"; done | sort -u)
  [ "$(echo "$dirs" | wc -l)" -eq 1 ] || die "'$target' matches several packages:
$dirs"
  from_dir "$dirs"
}

resolve
[[ $kind == pkg && $name == test/gsi* ]] && die "pick a case under test/gsi/test_cases"
case $kind in
  all) cmd="./runAlltest.sh -s $verbose"; server=yes ;;
  gsi) cmd="bucket_create.sh; gsi/runtest.sh $name; bucket_delete.sh"; server=yes ;;
  pkg) cmd="./runSingleTest.sh $verbose $name"; server=no ;;
esac
label=${name:-all}
label=${label//\//_}
planlog=$(logfile "run-plan-$label")
{
  echo "\$ $0 $*"
  echo "target: ${target:-all} -> $kind ${name}"
  echo "command (in query/test): $cmd"
  echo "needs server: $server"
} | tee "$planlog"
echo "logs: $LOGDIR"
[ -n "$plan" ] && exit 0

if [ $server = yes ] && [ "$(curl -s -o /dev/null -w '%{http_code}' -m 5 -u "$AUTH" http://127.0.0.1:9000/pools/default)" != 200 ]; then
  echo "ERROR: no initialized server on :9000. Run: $(dirname "$0")/server.sh start" >&2
  exit 3
fi

cd "$Q" || exit 2
if git apply --check "$PATCH" 2>/dev/null; then
  run git-apply-test-cluster-run.patch git apply "$PATCH" || exit 4
  trap 'cd "$Q" && run git-apply-R-test-cluster-run.patch git apply -R "$PATCH"' EXIT
elif git apply -R --check "$PATCH" 2>/dev/null; then
  echo "test-cluster-run.patch already applied; leaving it in place."
else
  echo "ERROR: test-cluster-run.patch does not apply. See references/tests.md (Refresh the patch)." >&2
  git apply --check -v "$PATCH" 2>&1 | grep -E '^error' >&2
  exit 4
fi

wait_buckets() {
  for b in customer orders product purchase review shellTest; do
    for _ in $(seq 60); do
      curl -s -u "$AUTH" "http://127.0.0.1:9000/pools/default/buckets/$b" | grep -q '"status":"healthy"' && break
      sleep 1
    done
  done
}

cd "$Q/test"
case $kind in
  all) run runAlltest-s ./runAlltest.sh -s $verbose; rc=$?; LOGF=$LAST_LOG ;;
  gsi)
    run bucket_delete-before ./bucket_delete.sh
    run bucket_create ./bucket_create.sh
    wait_buckets
    cd gsi; run "gsi-runtest-$name" ./runtest.sh "$name" </dev/null; rc=$?; LOGF=$LAST_LOG; cd ..
    run bucket_delete-after ./bucket_delete.sh ;;
  pkg)
    # filestore test_cases read test/filestore/data, which bucket_create.sh normally makes
    made=; [ -d filestore/data ] || made=1
    mkdir -p filestore/data/dimestore/{product,customer,orders,review,purchase}
    run "runSingleTest-$label" ./runSingleTest.sh $verbose "$name"; rc=$?; LOGF=$LAST_LOG
    [ -n "$made" ] && rm -rf filestore/data ;;
esac

echo
echo "== summary (exit $rc, log $LOGF) =="
grep -E '^(--- FAIL|FAIL|panic:|ok )|Failed GSI test packages|^    test_cases/' "$LOGF" | grep -v '^ok ' | head -100
grep -c '^ok ' "$LOGF" | xargs echo "packages ok:"
exit "$rc"
