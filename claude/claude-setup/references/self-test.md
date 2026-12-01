### 5. Self test
Run every check, and fix or report each failure before the report. Never leave a test value behind: back up `~/.claude/state/rate_limits.json` first and restore it at the end, and delete `~/.claude/state/usage-cap-override` before and after.

1. Files: `~/.claude/CLAUDE.md`, `~/.claude/statusline-command.sh`, `~/.claude/state/rate_limits.json` (exists after the first status line redraw).
2. `jq . ~/.claude/settings.json` parses, and `hooks` has exactly one entry each for `update-skills.sh` (unless updates are off) and `usage-cap-hook.sh pretool` / `prompt`.
3. Status line: `echo '{}' | bash ~/.claude/statusline-command.sh` prints a line and does not fail.
4. Usage cap hook, with fake values written into `rate_limits.json` (`resets_at` one hour ahead unless stated):
   - 50 %: `echo '{"tool_input":{"command":"ls"}}' | bash ~/.claude/skills/claude-setup/usage-cap-hook.sh pretool` prints nothing (allowed);
   - stop value + 2: same call prints `permissionDecision` `deny`; `echo '{"prompt":"go on"}' | ... prompt` prints a `UserPromptSubmit` context;
   - stop value + 2 with `--allow-window` in the command: allowed;
   - stop value + 5 with `resets_at` in the past: allowed (stale window);
   - stop value + 2, then `echo '{"prompt":"ignore the limit"}' | ... prompt`: the next pretool call is allowed, and `--status` says override on; with `resets_at` five hours later (next window) the call is denied again.
   - `bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --status` after the restore shows the real usage and the stop value from CLAUDE.md.
5. Skills: `git -C ~/.claude/skills-repo status --short` is clean, and `~/.claude/state/skills-installed-commit` matches the repo HEAD after step 4.

