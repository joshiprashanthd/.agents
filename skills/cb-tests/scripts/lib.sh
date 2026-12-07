# Sourced by the cb-tests scripts. One log dir per skill run, one log file per command.
# CB_TESTS_LOG_DIR picks the run's dir; unset = a new $CB_ROOT/.cb-tests/<timestamp>.
CB_ROOT=${CB_ROOT:-$HOME/Workspace/Couchbase_Ponyo}
STATE=$CB_ROOT/.cb-tests # pid file and stash backups; log dirs live under it too
LOGDIR=${CB_TESTS_LOG_DIR:-$STATE/$(date +%Y%m%d-%H%M%S)}
mkdir -p "$STATE"
export CB_ROOT CB_TESTS_LOG_DIR=$LOGDIR
LAST_LOG=

# logfile <name>: path of the next numbered log, e.g. 03-repo-sync.log
logfile() {
  local n
  mkdir -p "$LOGDIR"
  n=$(find "$LOGDIR" -maxdepth 1 -name '*.log' | wc -l)
  printf '%s/%02d-%s.log' "$LOGDIR" $((n + 1)) "$(printf '%s' "$1" | tr -c 'A-Za-z0-9._+-' '_')"
}

# run <name> <cmd...>: output goes only to the log; prints one status line, and the
# log tail on failure. Sets LAST_LOG. Returns the command's exit code.
run() {
  local name=$1 rc
  shift
  LAST_LOG=$(logfile "$name")
  { echo "\$ $*"; echo "# cwd: $PWD"; echo "# start: $(date '+%F %T')"; } >"$LAST_LOG"
  "$@" >>"$LAST_LOG" 2>&1
  rc=$?
  echo "# exit: $rc  end: $(date '+%F %T')" >>"$LAST_LOG"
  echo "[exit $rc] $name -> $LAST_LOG"
  [ $rc -ne 0 ] && tail -15 "$LAST_LOG" | sed 's/^/    /'
  return $rc
}

# proj <path>: short project name for log names (drops the Go source prefix)
proj() { printf '%s' "${1#goproj/src/github.com/couchbase/}"; }
