---
name: couchbase-cli
description: Run non-interactive CLI commands against a Couchbase Server cluster — couchbase-cli for buckets/scopes/collections, cbimport for loading documents, and curl against the query REST endpoint for one-shot queries. Use when the user wants to script Couchbase setup or data loading without an interactive shell.
---

# Couchbase Server: non-interactive CLI

Reference: https://docs.couchbase.com/server/current/cli/cli-intro.html

These commands run standalone from a script or terminal — no interactive
session (this intentionally excludes the `cbq` shell).

Common connection flags across `couchbase-cli` subcommands:
`-c` / `--cluster <host:port>`, `-u` / `--username`, `-p` / `--password`.

## Create a bucket

```bash
couchbase-cli bucket-create -c 192.168.1.5:8091 -u Administrator -p password \
  --bucket travel-data --bucket-type couchbase --storage-backend magma \
  --bucket-ramsize 1024 --bucket-replica 1 --wait
```

- `--bucket-type`: `couchbase` or `ephemeral`.
- `--storage-backend`: `couchstore` or `magma` (couchbase buckets only).
- `--bucket-ramsize`: memory quota in MiB (minimum 100).
- `--wait`: block until the bucket is ready.

Other lifecycle commands: `bucket-list`, `bucket-edit`, `bucket-delete`,
`bucket-flush`, `bucket-compact` — same connection flags, see
`couchbase-cli <subcommand> --help`.

## Create a scope and collection

```bash
couchbase-cli collection-manage -c 192.168.1.5 -u Administrator -p password \
  --bucket travel-data --create-scope inventory

couchbase-cli collection-manage -c 192.168.1.5 -u Administrator -p password \
  --bucket travel-data --create-collection inventory.airline
```

`--create-collection` takes `<scope>.<collection>`.

List / drop:

```bash
couchbase-cli collection-manage -c 192.168.1.5 -u Administrator -p password \
  --bucket travel-data --list-scopes

couchbase-cli collection-manage -c 192.168.1.5 -u Administrator -p password \
  --bucket travel-data --list-collections inventory

couchbase-cli collection-manage -c 192.168.1.5 -u Administrator -p password \
  --bucket travel-data --drop-collection inventory.airline

couchbase-cli collection-manage -c 192.168.1.5 -u Administrator -p password \
  --bucket travel-data --drop-scope inventory
```

## Insert documents (bulk load)

Use `cbimport` to load documents from a file — no interactive shell needed.

JSON list file, one document per array element, key from a field plus a
generated UUID:

```bash
cbimport json -c couchbase://127.0.0.1 -u Administrator -p password \
  -b travel-data -d file:///data/airlines.json -f list \
  -g key::%name%::#UUID# --scope-collection-exp inventory.airline
```

- `-d` / `--dataset`: source file, prefixed `file://`.
- `-f` / `--format`: `list` (JSON array), `lines` (newline-delimited JSON),
  or `sample` (Couchbase sample `.zip`).
- `-g` / `--generate-key`: document key pattern — `%field%` pulls a value
  from the document, `#UUID#` generates one.
- `--scope-collection-exp`: target scope/collection, supports `%field%`
  routing based on document content.

CSV import works the same way via `cbimport csv` with the same connection
and key-generation flags.

## Run a query, non-interactively (no cbq shell)

Use `curl` against the query service REST endpoint (port `8093`, or `18093`
for TLS) instead of the `cbq` shell:

```bash
curl -s http://192.168.1.5:8093/query/service \
  -u Administrator:password \
  -d 'statement=SELECT name FROM `travel-data`.inventory.airline LIMIT 5'
```

For a statement that needs a trailing semicolon or nested quotes, send it as
JSON instead of form data:

```bash
curl -s http://192.168.1.5:8093/query/service \
  -u Administrator:password \
  -H 'Content-Type: application/json' \
  -d '{"statement": "SELECT name FROM `travel-data`.inventory.airline LIMIT 5;"}'
```

This works for any SQL++ statement — `SELECT`, `INSERT`, `CREATE INDEX`,
`CREATE PRIMARY INDEX`, `DROP INDEX`, etc. — the response is JSON with a
`results` array and a `status` field (`"success"` or `"errors"`).

## Verify

After running any of the above, confirm state without an interactive shell:

```bash
couchbase-cli bucket-list -c 192.168.1.5 -u Administrator -p password
couchbase-cli collection-manage -c 192.168.1.5 -u Administrator -p password \
  --bucket travel-data --list-collections inventory
curl -s http://192.168.1.5:8093/query/service -u Administrator:password \
  -d 'statement=SELECT COUNT(*) FROM `travel-data`.inventory.airline'
```
