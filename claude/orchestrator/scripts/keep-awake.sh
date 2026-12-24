#!/usr/bin/env bash
# Keeps the device awake for <hours> (default 12), then lets go by itself. Start it as a background shell.
# The screen may turn off. A closed laptop lid or an empty battery still ends the run.
set -eu
hours="${1:-12}"
case "$hours" in ''|*[!0-9]*) echo "usage: keep-awake.sh <whole hours>" >&2; exit 2 ;; esac
seconds=$(( hours * 3600 ))

case "$(uname -s)" in
  Darwin) exec caffeinate -i -m -s -t "$seconds" ;;
  Linux) exec systemd-inhibit --what=idle:sleep --who=orchestrator --why="long agent run" sleep "$seconds" ;;
  MINGW*|MSYS*|CYGWIN*)
    # 2147483649 = ES_CONTINUOUS + ES_SYSTEM_REQUIRED, counts as long as this process lives
    exec powershell.exe -NoProfile -Command "\$p = Add-Type -Name Power -Namespace Awake -PassThru -MemberDefinition '[DllImport(\"kernel32.dll\")] public static extern uint SetThreadExecutionState(uint flags);'; [void]\$p::SetThreadExecutionState([uint32]2147483649); Start-Sleep -Seconds $seconds" ;;
  *) echo "unknown system: $(uname -s)" >&2; exit 1 ;;
esac
