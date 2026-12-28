### 3. Settings
Merge these keys into `~/.claude/settings.json` (keep every other key; on a conflict ask the user which value to keep):

```json
{
  "model": "opus",
  "effortLevel": "xhigh",
  "attribution": { "commit": "", "pr": "" }
}
```

`attribution` with empty strings hides the Claude co-author trailer in commits and the "Generated with Claude Code" line in pull requests (the older `includeCoAuthoredBy` key is deprecated; remove it if present). Settings are not synced via GitHub - this section is their only source.

The setup installs no plugins. Older versions of this setup enabled the plugins `caveman@caveman` and `claude-mem@thedotmack` (with their marketplaces). The user dropped caveman (2026-11-21): if `caveman@caveman` is installed, uninstall it (`claude plugin uninstall caveman@caveman`, `claude plugin marketplace remove caveman`) and delete `~/.config/caveman/`, `~/.claude/.caveman-sessions/` and `~/.claude/plugins/cache/caveman/`. Leave `claude-mem` as it is unless the user asks, but name it in the report; for `claude-mem`, also say that its worker needs the Bun runtime and records nothing without it (check `~/.claude-mem/logs/` for "Bun runtime not found").

### Skill update mode (SessionStart hook)

Each device picks how it gets skill updates from GitHub. Check `~/.claude/settings.json` for a `SessionStart` entry that runs `update-skills.sh`, and `~/.claude/state/skills-update-mode`:

- Entry with `--mode review` or `--mode auto`: keep it (only fix an older matcher, see below). Report the mode, do not ask.
- Entry without `--mode` (older setup; it behaves like auto): ask the question below once and rewrite the entry with the chosen mode.
- No entry and the mode file says `off` (or the older `~/.claude/state/skills-hook-declined` exists): report "skill updates: off", do not ask.
- No entry and no mode file: ask with AskUserQuestion (header "Updates", question "How should this device get skill updates from GitHub (lerchenflo/claudeskills)?"):
  - "Review first (Recommended)": the hook checks GitHub at most every 6 hours and only reports which skills changed. Nothing is installed until the user agrees.
  - "Auto-install": the hook installs new and changed skills on its own. Local edits are never overwritten.
  - "Off": no hook. Skills update only when this skill runs again (or with `update-skills.sh --force --mode auto`).

Store the answer: review or auto - merge the entry below with that mode and write the mode into `~/.claude/state/skills-update-mode`; off - write `off` there and remove an existing entry. Change the mode later only when the user asks.

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup|resume",
        "hooks": [
          { "type": "command", "shell": "bash", "command": "bash ~/.claude/skills/claude-setup/update-skills.sh --mode review", "timeout": 60 }
        ]
      }
    ]
  }
}
```

Append the entry to any existing `SessionStart` list and never add it twice; an existing entry with an older matcher (e.g. only `startup`) gets this one. `startup|resume` because a resumed session (`claude --resume` / `--continue`) is a restart too, and the hook would never run on devices that always resume.

What the hook does: at most every 6 hours (`CLAUDE_SKILLS_CHECK_INTERVAL`, in seconds) it fetches the repo into `~/.claude/skills-repo` and compares it with the last installed commit. Review mode prints the new, changed and removed skills and installs nothing; the user's global CLAUDE.md tells Claude to show the diffs and install only after the user agrees. Auto mode installs new and changed skills into `~/.claude/skills/`. In both modes it never overwrites a local copy that has its own changes or a local skill that was never synced (it reports them as conflicts), and a skill deleted or renamed in the repo is removed locally only while the local copy still equals the last synced version. The hook prints facts only, never instructions to Claude. In review mode `update-skills.sh` itself changes only when the user installs an update, so no unreviewed code runs. Offline it stays silent. Needs `git`, `bash`, `diff` and `tar`; on Windows these come with Git for Windows, whose Git Bash runs the hook (`"shell": "bash"`).

### Usage cap hook (PreToolUse + UserPromptSubmit)

The 5h stop from step 1 is enforced by a hook, not only by text: sessions drift past a text rule in long work (user, 2026-11-20). Merge both entries into `~/.claude/settings.json` (append to existing lists, never twice; replace an older entry that runs `usage-cap-hook.sh`):

```json
{
  "hooks": {
    "PreToolUse": [
      { "matcher": "*", "hooks": [ { "type": "command", "shell": "bash", "command": "bash ~/.claude/skills/claude-setup/usage-cap-hook.sh pretool", "timeout": 10 } ] }
    ],
    "UserPromptSubmit": [
      { "hooks": [ { "type": "command", "shell": "bash", "command": "bash ~/.claude/skills/claude-setup/usage-cap-hook.sh prompt", "timeout": 10 } ] }
    ]
  }
}
```

Long runs (`orchestrator` skill): `--run-stop <percent> <hours>` sets another stop value for every session on this device, for the 5h and the weekly limit, and ends by itself; `--run-stop off` ends it at once. `--timer <minutes>` as a background shell wakes the session, and waits for the reset while the stop holds. Reason: when the real limit is hit, Claude Code goes on by itself only three times in a row, then the terminal waits for the user (user, 2026-12-26).

Weekly stop: on its own every week on every device with this hook, at 95 % of the weekly limit (`WEEK_STOP_USUAL` in the script), until one day before the weekly reset, so the rest can be used up. "ignore the limit" does not lift it. Only on the user's word: `--week-stop off` (none this week) or `--week-stop <percent>` (another value this week), both for this device only. The "Never stop on your own" variant has no weekly stop (user, 2026-12-28).

What `usage-cap-hook.sh` does: reads `~/.claude/state/rate_limits.json` (written by the status line, step 2). The stop value comes from the global CLAUDE.md rule "Always keep <RESERVE>% of the 5h limit free" (stop = 100 - reserve; the "Never stop on your own" variant turns the hook off; `CLAUDE_USAGE_STOP` overrides). At or above the stop it denies every tool call with a message to stop cleanly and report, and warns on every prompt. A prompt that says "ignore the limit" (or cap / stop / 90%) lifts the stop for the current 5h window; after a yes in AskUserQuestion Claude runs `bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --allow-window` (the only command the hook lets through). The lift is stored as the window's `resets_at` in `~/.claude/state/usage-cap-override` and ends with the window. Limit: the status line refreshes only after a reply ends, so inside one long turn the value lags. Needs `jq` and `awk`.

