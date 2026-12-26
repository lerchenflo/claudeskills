#!/usr/bin/env bash
# Runs a command that could wait for somebody to click or type, and ends it after a limit.
#   limit.sh <seconds> <command...>
# Returns the command's exit code, or 124 when it was stopped.
set -um
limit="${1:-}"
case "$limit" in ''|*[!0-9]*) echo "usage: limit.sh <seconds> <command...>" >&2; exit 2 ;; esac
shift
[ $# -gt 0 ] || { echo "no command" >&2; exit 2; }

# A process group of its own (set -m), so helpers that show a dialog end too
"$@" </dev/null &
job=$!
trap 'kill -TERM -- "-$job" 2>/dev/null; exit 130' INT TERM
end=$(( SECONDS + limit ))
while kill -0 "$job" 2>/dev/null; do
  if [ "$SECONDS" -ge "$end" ]; then
    { kill -TERM -- "-$job"; sleep 2; kill -KILL -- "-$job"; } 2>/dev/null
    echo "STOPPED after $limit s: $* - probably a dialog is waiting on the screen" >&2
    exit 124
  fi
  sleep 1
done
wait "$job"
