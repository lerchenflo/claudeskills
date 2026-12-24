#!/usr/bin/env bash
# Heavy jobs of several agents wait in lanes: one job per lane, first come first served.
#   queue.sh <lane> <command...>   waits for its turn, runs the command, returns its exit code
#   queue.sh --status              who runs (first line of a lane) and who waits
set -u
root="${ORCHESTRATOR_QUEUE:-${TMPDIR:-/tmp}/orchestrator-queue-$(id -u)}"

tickets() { ls "$root/$1" 2>/dev/null | sort -t- -k1,1n -k2,2n; }
alive() { kill -0 "${1##*-}" 2>/dev/null; }

if [ "${1:-}" = --status ]; then
  for dir in "$root"/*/; do
    [ -d "$dir" ] || continue
    lane="$(basename "$dir")"; echo "== $lane"
    for t in $(tickets "$lane"); do alive "$t" && cut -c1-170 "$dir$t"; done
  done
  exit 0
fi

lane="${1:-}"
case "$lane" in ''|-*|*/*|.*) echo "usage: queue.sh <lane> <command...> | --status" >&2; exit 2 ;; esac
shift
[ $# -gt 0 ] || { echo "no command" >&2; exit 2; }

mkdir -p "$root/$lane"
ticket="$(perl -MTime::HiRes=time -e 'printf "%d", time*1000')-$$"
echo "$PWD: $*" > "$root/$lane/$ticket"
trap 'rm -f "$root/$lane/$ticket"' EXIT
trap 'exit 130' INT TERM

# Our turn when nobody alive has an older ticket
while :; do
  first=
  for t in $(tickets "$lane"); do
    if alive "$t"; then first="$t"; break; fi
    rm -f "$root/$lane/$t"
  done
  [ "$first" = "$ticket" ] && break
  sleep 1
done
"$@"
