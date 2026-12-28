#!/usr/bin/env bash
# Enforces the 5h usage stop from the global CLAUDE.md ("Always keep <RESERVE>% of the 5h limit free").
# Reads ~/.claude/state/rate_limits.json, written by statusline-command.sh on every status line redraw.
#
#   usage-cap-hook.sh pretool        PreToolUse hook: at or above the stop value, deny the tool call.
#   usage-cap-hook.sh prompt         UserPromptSubmit hook: warn at or above the stop value; a prompt that
#                                    says "ignore the limit/cap/90%" lifts the stop for the current 5h window.
#   usage-cap-hook.sh --allow-window Lift the stop for the current 5h window (only after the user said so).
#   usage-cap-hook.sh --run-stop <percent> <hours> | off
#                                    Another stop value for a long run (orchestrator), for every session on this device.
#                                    Counts for the weekly limit too, and ends by itself after <hours>.
#   usage-cap-hook.sh --week-stop <percent> | off
#                                    The weekly limit has its own stop (WEEK_STOP_USUAL), on its own every week on every device.
#                                    It ends one day before the weekly reset, so the rest can be used up. This sets another value
#                                    or none for the running week only, for every session on this device. "ignore the limit" and
#                                    --allow-window don't lift it, only "--week-stop off" on the user's word.
#   usage-cap-hook.sh --timer <minutes>
#                                    Background shell that ends after <minutes>, but never while the stop holds: then it
#                                    ends 2 minutes after the reset. Its end wakes the session; waiting costs no tokens.
#   usage-cap-hook.sh --mode         Print the permission mode of the session that calls it. Exit code 0 only when it never
#                                    waits for a permission click (auto, bypassPermissions).
#   usage-cap-hook.sh --status       Print usage, stop value and override state (self test).
#
# The stop value is read from the global CLAUDE.md (see below). The override is stored as the window's
# resets_at in ~/.claude/state/usage-cap-override, so it expires on its own when the next window starts.
# Limit: the value comes from the last answer of a session, so it always lags a little.
set -u

STATE="$HOME/.claude/state"
LIMITS="$STATE/rate_limits.json"
OVERRIDE="$STATE/usage-cap-override"
RUN_STOP="$STATE/usage-run-stop"
WEEK_STOP_FILE="$STATE/usage-week-stop"
WEEK_STOP_USUAL=95
MODES="$STATE/session-modes"
MODE="${1:-}"

# Stop value: CLAUDE_USAGE_STOP, else from the global CLAUDE.md rule "Always keep <RESERVE>% of the 5h limit
# free" (stop = 100 - reserve), else 90. The "Never stop on your own" variant (100 %) turns the hook off.
GLOBAL_MD="$HOME/.claude/CLAUDE.md"
if [ -n "${CLAUDE_USAGE_STOP:-}" ]; then
  STOP="$CLAUDE_USAGE_STOP"
elif grep -q 'Never stop on your own because of the 5h usage' "$GLOBAL_MD" 2>/dev/null; then
  STOP=101
else
  reserve="$(grep -Eo 'Always keep [0-9]+% of the 5h limit free' "$GLOBAL_MD" 2>/dev/null | grep -Eo '[0-9]+' | head -1)"
  STOP=$(( 100 - ${reserve:-10} ))
fi

# A long run has its own stop value: "<percent> <ends at>"
RUN=""
read_run_stop() {
  RUN=""
  local percent="" ends=""
  [ -f "$RUN_STOP" ] && read -r percent ends < "$RUN_STOP"
  if [ -n "$ends" ] && [ "$ends" -gt "$(date +%s)" ] 2>/dev/null; then RUN=1; STOP="$percent"; else STOP="$USUAL_STOP"; fi
}
USUAL_STOP="$STOP"
read_run_stop

# The file holds another value for one week: "<percent | off> <ends at>". "Never stop on your own" has no usual weekly stop.
read_week_stop() {
  local percent="" ends=""
  [ -f "$WEEK_STOP_FILE" ] && read -r percent ends < "$WEEK_STOP_FILE"
  if [ -n "$ends" ] && [ "$ends" -gt "$now" ] 2>/dev/null; then
    WEEK_STOP="$percent" WEEK_STOP_ENDS="$ends"
    [ "$percent" = off ] && WEEK_STOP=""
  elif [ -n "$week_resets" ] && [ "$USUAL_STOP" -le 100 ]; then
    WEEK_STOP="$WEEK_STOP_USUAL" WEEK_STOP_ENDS=$(( ${week_resets%.*} - 86400 ))
  else
    WEEK_STOP="" WEEK_STOP_ENDS=""
  fi
}

input=""
if [ "$MODE" = "pretool" ] || [ "$MODE" = "prompt" ]; then
  input="$(cat)"
fi

# Only a hook is told the permission mode. Subagents (agent_id) are left out, they would overwrite the one of their session.
note_mode() {
  local session="" mode=""
  read -r session mode < <(printf '%s' "$input" | jq -r 'select(.agent_id == null) | "\(.session_id // "") \(.permission_mode // "")"' 2>/dev/null)
  case "$session" in ''|*[!A-Za-z0-9-]*) return ;; esac
  [ -n "$mode" ] || return
  mkdir -p "$MODES" && printf '%s' "$mode" > "$MODES/$session"
}
[ "$MODE" = "pretool" ] && command -v jq >/dev/null 2>&1 && note_mode

if [ "$MODE" = "--mode" ]; then
  find "$MODES" -type f -mtime +7 -delete 2>/dev/null
  mode="$(cat "$MODES/${CLAUDE_CODE_SESSION_ID:-none}" 2>/dev/null)"
  case "$mode" in
    auto|bypassPermissions) echo "mode: $mode, ready for a long run"; exit 0 ;;
    '') echo "mode: unknown, the hook of this script does not run in this session"; exit 1 ;;
    *) echo "mode: $mode, NOT READY: the user has to switch this session to auto mode (Shift+Tab)"; exit 1 ;;
  esac
fi

if [ "$MODE" = "--run-stop" ]; then
  if [ "${2:-}" = off ]; then rm -f "$RUN_STOP"; echo "run stop off, usual stop ${USUAL_STOP}%"; exit 0; fi
  case "${2:-}:${3:-}" in
    *[!0-9:]*|:*|*:) echo "usage: usage-cap-hook.sh --run-stop <percent> <hours> | off" >&2; exit 2 ;;
  esac
  if [ "$2" -lt 1 ] || [ "$2" -gt 99 ]; then echo "percent has to be 1 to 99" >&2; exit 2; fi
  mkdir -p "$STATE"
  echo "$2 $(( $(date +%s) + $3 * 3600 ))" > "$RUN_STOP"
  echo "run stop ${2}% for ${3} h, for every session on this device"
  exit 0
fi

day_time() { date -r "$1" '+%a %d.%m. %H:%M' 2>/dev/null || date -d "@$1" '+%a %d.%m. %H:%M'; }

if [ "$MODE" = "--week-stop" ]; then
  if [ "${2:-}" != off ]; then
    case "${2:-}" in ''|*[!0-9]*) echo "usage: usage-cap-hook.sh --week-stop <percent> | off" >&2; exit 2 ;; esac
    if [ "$2" -lt 1 ] || [ "$2" -gt 99 ]; then echo "percent has to be 1 to 99" >&2; exit 2; fi
  fi
  week_resets="$(jq -r '.rate_limits.seven_day.resets_at // empty' "$LIMITS" 2>/dev/null)"
  week_resets="${week_resets%.*}"
  ends=$(( ${week_resets:-0} - 86400 ))
  if [ "$ends" -le "$(date +%s)" ]; then echo "nothing changed: the weekly reset is unknown, or less than a day away and the weekly stop is over" >&2; exit 1; fi
  echo "$2 $ends" > "$WEEK_STOP_FILE"
  if [ "$2" = off ]; then echo "weekly stop off for this week, next week it is ${WEEK_STOP_USUAL}% again"; exit 0; fi
  echo "weekly stop ${2}% until $(day_time "$ends"), for every session on this device"
  exit 0
fi

command -v jq >/dev/null 2>&1 || exit 0
[ -f "$LIMITS" ] || [ "$MODE" = "--timer" ] || exit 0

read_limits() {
  used="$(jq -r '.rate_limits.five_hour.used_percentage // empty' "$LIMITS" 2>/dev/null)"
  resets="$(jq -r '.rate_limits.five_hour.resets_at // empty' "$LIMITS" 2>/dev/null)"
  week_used="$(jq -r '.rate_limits.seven_day.used_percentage // empty' "$LIMITS" 2>/dev/null)"
  week_resets="$(jq -r '.rate_limits.seven_day.resets_at // empty' "$LIMITS" 2>/dev/null)"
  now="$(date +%s)"
  read_week_stop
}
read_limits

# reset_time [<epoch>]: the 5h reset without an argument
reset_time() {
  local at="${1:-$resets}"
  date -r "$at" '+%H:%M' 2>/dev/null || date -d "@$at" '+%H:%M' 2>/dev/null || echo "$at"
}

# reached <used> <resets> [<stop>]
reached() {
  [ -n "$1" ] && [ -n "$2" ] || return 1
  # A window whose reset already passed is stale: the next redraw shows the new window.
  [ "${2%.*}" -gt "$now" ] 2>/dev/null || return 1
  awk -v u="$1" -v s="${3:-$STOP}" 'BEGIN { exit !(u + 0 >= s + 0) }'
}

own_week_over() { [ -n "$WEEK_STOP" ] && [ "${WEEK_STOP_ENDS:-0}" -gt "$now" ] 2>/dev/null && reached "$week_used" "$week_resets" "$WEEK_STOP"; }
week_over() { own_week_over || { [ -n "$RUN" ] && reached "$week_used" "$week_resets"; }; }
week_message() {
  local at; at="$(day_time "$WEEK_STOP_ENDS")"
  echo "Weekly usage is at ${week_used}% (weekly stop at ${WEEK_STOP}%, it ends ${at}, one day before the reset). Tool calls are blocked. Stop cleanly: report the state in text and say how to continue after ${at}. 'ignore the limit' does not lift it; only if the user explicitly lifts the weekly stop, run: bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --week-stop off"
}
over_cap() { reached "$used" "$resets" || week_over; }

# "ignore the limit" lifts the 5h stop, never a weekly one
stopped() { week_over || { reached "$used" "$resets" && ! overridden; }; }

overridden() {
  [ -f "$OVERRIDE" ] && [ -n "$resets" ] && [ "$(cat "$OVERRIDE" 2>/dev/null)" = "$resets" ]
}

allow_window() {
  mkdir -p "$STATE"
  printf '%s' "$resets" > "$OVERRIDE"
}

case "$MODE" in
  --allow-window)
    [ -n "$resets" ] || { echo "no 5h window in $LIMITS"; exit 1; }
    allow_window
    echo "5h stop lifted until $(reset_time)"
    ;;
  --status)
    state="off"; overridden && state="on (until $(reset_time))"
    cap="below stop"; over_cap && cap="AT OR ABOVE STOP"
    [ -n "$RUN" ] && echo "long run: stop ${STOP}% for 5h and week (week: ${week_used:-?}%), usual stop ${USUAL_STOP}%"
    [ -n "$WEEK_STOP" ] && [ "$WEEK_STOP_ENDS" -gt "$now" ] && echo "week: ${week_used:-?}% weekly stop: ${WEEK_STOP}% until $(day_time "$WEEK_STOP_ENDS") -> $(own_week_over && echo 'AT OR ABOVE STOP' || echo 'below stop')"
    echo "5h: ${used:-?}% stop: ${STOP}% resets: $( [ -n "$resets" ] && reset_time || echo '?') -> $cap, override: $state"
    ;;
  --timer)
    case "${2:-}" in ''|*[!0-9]*) echo "usage: usage-cap-hook.sh --timer <minutes>" >&2; exit 2 ;; esac
    ends=$(( now + $2 * 60 ))
    was_stopped=""
    while :; do
      read_run_stop; read_limits
      if stopped; then was_stopped=1; ends=$(( now + 120 )); elif [ "$now" -ge "$ends" ]; then break; fi
      sleep 15
    done
    echo "$(date '+%H:%M') ${was_stopped:+usage limit was reset, }go on. 5h: ${used:-?}% week: ${week_used:-?}% stop: ${STOP}%"
    ;;
  prompt)
    prompt="$(printf '%s' "$input" | jq -r '.prompt // empty' 2>/dev/null | tr '[:upper:]' '[:lower:]')"
    if printf '%s' "$prompt" | grep -Eq 'ignore (the )?(5h |usage )?(limit|cap|stop|90 ?%)'; then
      [ -n "$resets" ] && allow_window
      exit 0
    fi
    stopped || exit 0
    msg="5h usage is at ${used}% (stop at ${STOP}%, window resets $(reset_time)). Tool calls are blocked. Stop cleanly: report the state in text and say how to continue after $(reset_time). The user lifts the stop for this window by saying 'ignore the limit'."
    own_week_over && msg="$(week_message)"
    jq -n --arg m "$msg" '{hookSpecificOutput: {hookEventName: "UserPromptSubmit", additionalContext: $m}}'
    ;;
  pretool)
    stopped || exit 0
    cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)"
    case "$cmd" in *usage-cap-hook.sh*) exit 0 ;; esac
    msg="5h usage is at ${used}% (stop at ${STOP}%, window resets $(reset_time)): tool call blocked. Stop now and report the state in text: what is done, what is open, how to continue after $(reset_time). Only if the user explicitly says to ignore the limit, run: bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --allow-window"
    [ -n "$RUN" ] && msg="Pause of the long run: 5h ${used}%, week ${week_used:-?}%, stop ${STOP}%. This is normal, nothing is lost. Try no other tool and write no report. A session without a running timer: start 'bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --timer 0' as a background shell, it wakes you after the reset. Then end the turn with one short line, and go on at the same spot when you are woken."
    own_week_over && msg="$(week_message)"
    jq -n --arg m "$msg" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $m}}'
    ;;
esac
exit 0
