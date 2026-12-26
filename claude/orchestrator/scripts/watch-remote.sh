#!/usr/bin/env bash
# Ends as soon as somebody pushed. Start it as a background shell, its end wakes the session.
#   watch-remote.sh <repo> <branch or pattern...>   for example: watch-remote.sh . main 'run/*'
# Prints the branches that changed since this repo's last fetch.
set -u
repo="${1:-}"
[ $# -ge 2 ] || { echo "usage: watch-remote.sh <repo> <branch or pattern...>" >&2; exit 2; }
shift
refs=(); for name in "$@"; do refs+=("refs/heads/$name"); done
while :; do
  changed="$(bash "$(dirname "$0")/git-remote.sh" --limit 60 -C "$repo" ls-remote origin "${refs[@]}" 2>/dev/null | while read -r sha ref; do
    [ "$(git -C "$repo" rev-parse -q --verify "refs/remotes/origin/${ref#refs/heads/}")" = "$sha" ] || echo "${ref#refs/heads/} $sha"
  done)"
  [ -n "$changed" ] && { echo "$changed"; exit 0; }
  sleep 90
done
