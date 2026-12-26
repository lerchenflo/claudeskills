#!/usr/bin/env bash
# A git command that talks to the server (push, fetch, ls-remote) and never waits for somebody to click or type.
#   git-remote.sh [--limit <seconds>] <git arguments...>   for example: git-remote.sh -C <repo> push origin main
# Returns git's exit code, or 124 when it was stopped after the limit (default 120 s).
set -u
limit=120
if [ "${1:-}" = --limit ]; then limit="${2:-}"; shift 2 || exit 2; fi
[ $# -gt 0 ] || { echo "no git command" >&2; exit 2; }

# Questions in the terminal and login windows become an error; a dialog of the system can only be ended by the limit
export GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=never GIT_ASKPASS= SSH_ASKPASS= SSH_ASKPASS_REQUIRE=never
exec bash "$(dirname "$0")/limit.sh" "$limit" git "$@"
