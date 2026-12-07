#!/bin/bash
# Start, stop or check a one-node cluster_run server for query tests.
# Usage: server.sh start|stop|status|reset
#   start  : quit other Couchbase servers, run cluster_run in background, init cluster
#   stop   : stop the cluster_run that "start" launched (leaves others alone)
#   status : print whether :9000 answers and the cluster is initialized
#   reset  : stop, "make dataclean" in ns_server, start again (deletes cluster data)
# Logs: one file per command in $CB_TESTS_LOG_DIR (see lib.sh). "status" is not logged.
set -u
source "$(dirname "$0")/lib.sh"
NS=$CB_ROOT/ns_server
PIDF=$STATE/cluster_run.pid
REST=http://127.0.0.1:9000
AUTH=Administrator:password
http_code() { curl -s -o /dev/null -w '%{http_code}' -m 5 "$@"; }
listening() { lsof -nP -iTCP:"$1" -sTCP:LISTEN -t 2>/dev/null; }
up() { [ "$(http_code "$REST/pools")" != 000 ]; } # 401 once initialized

wait_ports_free() { # $1 seconds, rest ports
  local n=$1; shift
  for _ in $(seq "$n"); do
    local busy=
    for p in "$@"; do [ -n "$(listening "$p")" ] && busy=1; done
    [ -z "$busy" ] && return 0
    sleep 1
  done
  return 1
}

quit_other_server() {
  [ -z "$(listening 8091)$(listening 11210)" ] && return 0
  echo "Another Couchbase server holds :8091/:11210 (pids: $(listening 8091) $(listening 11210))."
  echo "It uses the same ports as cluster_run (e.g. indexer :9100). Quitting it."
  run quit-couchbase-server-app osascript -e 'quit app "Couchbase Server"'
  if ! wait_ports_free 90 8091 11210; then
    echo "ERROR: ports 8091/11210 still busy. Owners:"
    lsof -nP -iTCP:8091 -iTCP:11210 -sTCP:LISTEN
    return 1
  fi
}

init_cluster() {
  local code
  code=$(http_code -u "$AUTH" "$REST/pools/default")
  case $code in
    200) echo "Cluster already initialized." ;;
    404)
      echo "Initializing cluster: kv,n1ql,index as $AUTH"
      run cluster-init-kv-n1ql-index curl -sS -f -X POST "$REST/clusterInit" \
        -d services=kv,n1ql,index -d username=Administrator -d password=password \
        -d port=SAME -d memoryQuota=2048 -d indexMemoryQuota=512 \
        -d indexerStorageMode=plasma -d afamily=ipv4 -d nodeEncryption=off ||
        { echo "ERROR: clusterInit failed"; return 1; } ;;
    401) echo "ERROR: cluster exists with other credentials. Run: $0 reset"; return 1 ;;
    *) echo "ERROR: GET /pools/default gave HTTP $code"; return 1 ;;
  esac
  for _ in $(seq 120); do
    curl -s -u "$AUTH" "$REST/pools/default" | grep -q '"status":"healthy"' &&
      { echo "Server ready on :9000 (KV :12000)."; return 0; }
    sleep 1
  done
  echo "ERROR: node not healthy after 120s. See the cluster_run log in $LOGDIR"; return 1
}

start() {
  if up; then
    echo "A server already answers on :9000; reusing it."
    init_cluster; return
  fi
  quit_other_server || return 1
  cd "$NS" || return 1
  set -m # own process group, so stop can signal every child
  local LOG
  LOG=$(logfile cluster_run-dont-rename)
  echo "\$ ./cluster_run --dont-rename  # cwd $NS, start $(date '+%F %T')" >"$LOG"
  nohup ./cluster_run --dont-rename >>"$LOG" 2>&1 &
  local pid=$!
  set +m
  echo "$pid" >"$PIDF"
  echo "cluster_run pid $pid, log $LOG"
  for _ in $(seq 180); do
    up && { init_cluster; return; }
    kill -0 "$pid" 2>/dev/null || { echo "ERROR: cluster_run exited:"; tail -40 "$LOG"; rm -f "$PIDF"; return 1; }
    sleep 1
  done
  echo "ERROR: :9000 did not answer in 180s:"; tail -40 "$LOG"; return 1
}

stop() { run cluster_run-stop do_stop; }

do_stop() {
  local pid
  pid=$(cat "$PIDF" 2>/dev/null)
  if [ -z "$pid" ] || ! kill -0 "$pid" 2>/dev/null; then
    rm -f "$PIDF"; echo "No cluster_run launched by this script is running."; return 0
  fi
  kill -INT -- "-$pid" 2>/dev/null
  if ! wait_ports_free 60 9000 12000; then
    kill -KILL -- "-$pid" 2>/dev/null
    # erlang ports may leave their group; their sockets name them
    wait_ports_free 10 9000 12000 || kill -KILL $(listening 9000) $(listening 12000) 2>/dev/null
  fi
  rm -f "$PIDF"
  wait_ports_free 10 9000 12000 && echo "Server stopped." || { echo "ERROR: :9000/:12000 still busy"; return 1; }
}

status() {
  if up; then echo "UP :9000, /pools/default HTTP $(http_code -u "$AUTH" "$REST/pools/default")"; else echo "DOWN :9000"; fi
  [ -f "$PIDF" ] && echo "launched by this script: pid $(cat "$PIDF")"
  [ -n "$(listening 8091)" ] && echo "note: another server listens on :8091"
  return 0
}

reset() {
  stop || return 1
  if up; then echo "ERROR: a cluster_run not launched by this script holds :9000. Stop it first."; return 1; fi
  run ns_server-make-dataclean make -C "$NS" dataclean || return 1
  start
}

case ${1:-} in
  start | stop | status | reset) "$1" ;;
  *) sed -n 2,8p "$0"; exit 2 ;;
esac
