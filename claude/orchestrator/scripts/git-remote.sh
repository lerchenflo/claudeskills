#!/usr/bin/env bash
# A git command that talks to the server (push, fetch, ls-remote) and never waits for somebody to click or type.
#   git-remote.sh [--limit <seconds>] <git arguments...>   for example: git-remote.sh -C <repo> push origin main
# Returns git's exit code, or 124 when it was stopped after the limit (default 120 s).
set -um
limit=120
if [ "${1:-}" = --limit ]; then limit="${2:-}"; shift 2 || exit 2; fi
case "$limit" in ''|*[!0-9]*) echo "usage: git-remote.sh [--limit <seconds>] <git arguments...>" >&2; exit 2 ;; esac
[ $# -gt 0 ] || { echo "no git command" >&2; exit 2; }

# Questions in the terminal and login windows become an error; a dialog of the system can only be ended by the limit
export GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=never GIT_ASKPASS= SSH_ASKPASS= SSH_ASKPASS_REQUIRE=never

# A process group of its own (set -m), so the helper that shows the dialog ends too
git "$@" </dev/null &
job=$!
trap 'kill -TERM -- "-$job" 2>/dev/null; exit 130' INT TERM
end=$(( SECONDS + limit ))
while kill -0 "$job" 2>/dev/null; do
  if [ "$SECONDS" -ge "$end" ]; then
    kill -TERM -- "-$job" 2>/dev/null; sleep 2; kill -KILL -- "-$job" 2>/dev/null
    echo "STOPPED after $limit s: git $* - probably a login or permission dialog is waiting on the screen" >&2
    exit 124
  fi
  sleep 1
done
wait "$job"
