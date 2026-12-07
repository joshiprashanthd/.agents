# Server

`scripts/server.sh start|stop|status|reset` manages one `cluster_run --dont-rename`
node from `$CB_ROOT/ns_server`.

- `start` quits the Couchbase Server app if it holds :8091/:11210, launches
  `cluster_run` in its own process group (log: `<run dir>/NN-cluster_run-dont-rename.log`,
  pid: `$CB_ROOT/.cb-tests/cluster_run.pid`), waits for :9000, then initializes the
  cluster if needed: `Administrator:password`, services `kv,n1ql,index`,
  memory quota 2048 MB, index quota 512 MB. A server already on :9000 is reused.
- `stop` stops only the pid that `start` wrote. It does not touch a server you
  started by hand, or the Couchbase Server app.
- `reset` = `stop`, `make dataclean` in `ns_server`, `start`. It deletes all
  cluster data (buckets, users). Use it only for the cases below.

Ports of node 0: REST 9000, KV 12000, query 9499, indexer 9100+.
The Couchbase Server app uses 8091, 11210 and also 9100+, so only one can run.
After the run, tell the user that you quit the app, if `start` said so. Relaunch:
`open -a "Couchbase Server"`.

## Known errors

### `ports 8091/11210 still busy`
Cause: a server that is not the app (an old `cluster_run` on 8091, a Docker container).
Fix: read the `lsof` lines it prints. For your own old `cluster_run`, kill that
process group. For anything else, ask the user.

### `cluster_run exited` or `:9000 did not answer in 180s`
Cause: often a port held by an old node (`eaddrinuse` in the log), or a broken build.
Fix: `grep -n -i -E 'eaddrinuse|crash|error' <run dir>/*-cluster_run-dont-rename.log | head`.
Port held: free it as above. Repeated crash with old data: `server.sh reset`.
Missing binaries in `install/bin`: build again ([build.md](build.md)).

### `cluster exists with other credentials`
Cause: `ns_server/data/n_0` holds a cluster made with another password
(`cluster_connect` uses `asdasd`).
Fix: `server.sh reset`.

### `clusterInit failed`
Cause: usually a memory quota larger than free RAM, or an old half-initialized node.
Fix: read the curl output. Try `server.sh reset` once. Then report.

### `node not healthy after 120s`
Cause: a service (often indexer or memcached) failed to start.
Fix: `curl -s -u Administrator:password http://127.0.0.1:9000/pools/default` and
read `nodes[].status`, then the log. Try `server.sh reset` once.

<!-- Add new cases above this line: ### symptom, Cause:, Fix:. -->
