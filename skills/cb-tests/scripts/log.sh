#!/bin/bash
# Run any command with its output in its own numbered log of the current run.
# Usage: CB_TESTS_LOG_DIR=<run dir> log.sh <log-name> <cmd...>
#   e.g. log.sh make-j12 make -j12      log.sh make-clean make clean
# With no args, prints the log dir (a new one if CB_TESTS_LOG_DIR is unset).
source "$(dirname "$0")/lib.sh"
if [ $# -eq 0 ]; then echo "$LOGDIR"; exit 0; fi
[ $# -ge 2 ] || { sed -n 2,5p "$0"; exit 2; }
run "$@"
