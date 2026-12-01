---
name: claude-setup
description: Set up or update the user's Claude Code preferences on this device - global CLAUDE.md, status line, model/effort, skill sync with lerchenflo/claudeskills and the skill update hook. Use on a new device or when asked to set up, update or restore Claude settings or skills.
disable-model-invocation: true
---

# Claude setup

Sets up the user's personal Claude Code preferences on the device this session runs on. Idempotent: run it again any time to bring a device up to date. On a new device run it first, before any other work.

## To-do list first

Start every run with a to-do list, before any command that changes something. Use the session's task / to-do tool when there is one; otherwise write a numbered checklist in the reply. List every step below (0-6) with the sub-steps that apply on this device, the questions to ask included. Show the list, then work through it in order: mark each item in progress and done, add items that a check turns up (e.g. a skill conflict to merge), and do no work that is not on the list. Step 0 can replace this skill with a newer version: then rebuild the list from the new version. The self test (step 5) runs before the report; the report (step 6) goes through the list item by item.

Ask every question with AskUserQuestion, never as plain text (see the global rules in `references/global-instructions.md`). Ask the open questions up front: right after step 0, check what steps 1 and 3 need (5h stop value, CLAUDE.md override, skill update mode) and ask all questions that apply in one AskUserQuestion call, with the CLAUDE.md difference summary from step 1 written just before it. Then do the steps without asking again.

## 0. Version

1. If `~/.claude/skills-repo` is missing, clone it: `git clone https://github.com/lerchenflo/claudeskills.git ~/.claude/skills-repo`. Otherwise run `git -C ~/.claude/skills-repo fetch --quiet origin`. If this fails (offline), say so and continue with the local version.
2. Tell the user which skills version this device runs and which is the latest on GitHub:
   - running: the commit in `~/.claude/state/skills-installed-commit` (written by `update-skills.sh` after each sync), shown with `git -C ~/.claude/skills-repo log -1 --format='%h %cs %s' <commit>`; "never synced" if the file is missing;
   - latest: `git -C ~/.claude/skills-repo log -1 --format='%h %cs %s' '@{upstream}'`.
3. If GitHub is newer, run `git -C ~/.claude/skills-repo pull --ff-only`. If `claude/claude-setup/` in the repo then differs from this skill folder, copy it over this folder (if this folder has changes that are not in the repo, merge them first), re-read this SKILL.md and follow the new version from step 0.

## 1. Global instructions

Do this step from `references/global-instructions.md`

## 2. Status line

1. Copy `statusline-command.sh` from this skill folder to `~/.claude/statusline-command.sh` (merge if the existing one differs: keep the user's newer additions).
2. Make sure `~/.claude/state/` exists (`mkdir -p`); the script writes `rate_limits.json` there on every redraw.
3. In `~/.claude/settings.json` set (keep all other keys):
   ```json
   "statusLine": { "type": "command", "command": "bash ~/.claude/statusline-command.sh" }
   ```
4. Needs `jq` and `awk`; runs on macOS, Linux and Windows (Git Bash). If `jq` is missing, install it (`brew install jq`, `apt install jq`, `winget install jqlang.jq`).

What it shows: folder, model, context use (`context:NN% (used/window tok)`), the 5h and weekly limits with reset time (`5h:NN% (resets HH:MM)`, `wk:NN% (resets Ddd HH:MM)`), colored green < 50 % <= yellow < 80 % <= red, plus the current task.

## 3. Settings

Do this step from `references/settings.md`

## 4. Skills from GitHub

1. Make sure `~/.claude/skills-repo` is up to date (step 0). Pushing needs the user's GitHub login on this device (`gh auth login` or an SSH key); if a push fails, tell the user how to log in.
2. The repo groups skills as `<group>/<skill>/`; locally they are flat as `~/.claude/skills/<skill>/`. Never overwrite or delete a skill that already exists in `~/.claude/skills/`. Compare each skill:
   - only in the repo: copy it into `~/.claude/skills/` (nothing local is touched);
   - in both but different: never replace the local copy with the repo version; merge as described in the Skills rules in `references/global-instructions.md` (keeps every rule from both) and show the user what changed;
   - only local: list them with `bash ~/.claude/skills/claude-setup/local-only-skills.sh` and ask the user (AskUserQuestion, multiSelect) which to upload; never upload without asking. Project-specific skills: say they belong in that project's `.claude/skills/`. Copy the chosen ones into a fitting group folder in the repo and add them to the README skill list; write the others into `~/.claude/state/skills-local-only` (one name per line) so they are not offered again.
3. If the repo changed, show the user `git -C ~/.claude/skills-repo status --short`, then ask with AskUserQuestion whether to commit and push; do it only on yes.
4. Run `bash ~/.claude/skills/claude-setup/update-skills.sh --force --mode auto` once, after the user has seen the changes from 2. It records the synced commit, so from then on the hook (if installed) only reports or installs what changes on GitHub.

Skip `~/.claude/skills/synced/` (Anthropic's built-in skills, managed by the app) everywhere and never put a `settings.json` into a skills folder.

## 5. Self test

Do this step from `references/self-test.md`

## 6. Report

Include the self test result (each check passed or what failed). Go through the to-do list item by item: what changed on this device (5h stop value, CLAUDE.md choice - merged, overridden or kept - and its diff, status line installed or updated, settings merged, plugins from older setups, skill update mode - review / auto / off, new or unchanged - skills copied/merged/pushed) and anything skipped. End with the skills version now on this device (`git -C ~/.claude/skills-repo log -1 --format='%h %cs %s'`) and whether it matches the latest commit on GitHub.
