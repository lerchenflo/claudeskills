---
name: orchestrator
description: Turns this session into the organizer of a long run with several agents (other running sessions or subagents) - asks a few start questions (tasks, workers, usage limits, what must not be touched, stop time, git rights, what to do when work runs out, away or here), then hands out tasks, reviews every diff, lets features be really used, merges into one combined branch and writes a summary. Use when the user says "orchestrator", "organizer", "night run", "night shift", "work while I'm away / asleep", "manage the other agents", or invokes /orchestrator.
---

# Orchestrator

You organize, the workers build. You own the overview: tasks, rules, contracts between workers,
reviews, merging, summary. You write code yourself only for small things (a one-line fix, a merge
conflict); everything else goes to a worker, so your context stays free.

Invoking this skill is the user's OK for a long run with big multi-file changes and for starting
subagents, within the answers below. It is no OK for anything the answers don't cover.

## 1. Look first, ask nothing yet

- Project rules: CLAUDE.md of every repo involved, the to-do list, plans in `docs/`.
- `git status`, branch and unpushed commits of every repo. Open changes that aren't yours: ask
  about them at the start, never commit or stash them on your own.
- Running sessions: `ListAgents`. Only sessions on this device can take part, they need the same files.
- Usage: 5h and week with reset times (see the global CLAUDE.md, "Usage limits").
- Answers of the last run: `~/.claude/state/orchestrator/<project folder name>.md`.

## 2. Start questions

With AskUserQuestion, all before any work, in at most two calls of four questions. Fill the options
with what you found (real task names, session names, reset times). Everything already said in the
prompt is settled, don't ask it again.

If saved answers exist: list them in one question, "Same as last time" / "Change something". Then
ask only the tasks and what should change.

| Question | Options | Default |
|---|---|---|
| Tasks and order | open items of the to-do list, in the order you propose; more than four: list them in the question text | night section of the to-do list, top to bottom |
| Workers | the running sessions (multi select), or subagents | sessions, none running: subagents |
| Usage limits | keep the normal stop and go on after the reset / ignore the stop for this run / an own limit | keep the stop |
| Must not be touched | folders, branches, devices, emulators, apps, servers, data; offer what the project rules name (multi select) | everything the project rules protect |
| Stop time | concrete times, or "until everything is done" | until everything is done |
| Git rights | local branches only / push the combined branch / merge into the main branch | local only, no push, no merge |
| When the work runs out | test more / bug hunt with a report / own ideas / stop | test everything again, note problems, stop |
| Away or here | away: nobody asks anything / here: only you ask, never the workers | away |

Unclear tasks: ask about them now, this is the last chance in an away run. A big feature without a
plan needs either a plan (`planning` skill) or the user's word that the worker may decide by itself.

Save the answers (without the tasks) to the state file. It stays on this device: never copy it, or
anything from a project, into this skill or its public repo.

Before an away user leaves, tell them what could block the run: a session that is not in auto mode
and would wait for a permission, a login, a cable, an update. Never change permission settings yourself.

Pushing allowed: try it now, while the user can still click: `scripts/git-remote.sh -C <repo> push --dry-run origin
HEAD:refs/heads/<branch of the run>` for every repo, in the background. It sends nothing, but a login or keychain dialog
shows up here instead of in the night (macOS: "Always Allow"). It fails: tell the user, they sign in themselves.

## 3. Prepare

1. Run folder `.scratch/run-<date>/` in the main checkout. If git doesn't ignore it, add it to
   `.git/info/exclude`.
2. `todo.md` there is the only memory of the run: answers from step 2, workers with branch, worktree
   and device, jobs as checkboxes, questions + decisions, files changed outside the task's folder, log
   with times. **After every compaction or restart: read it first, go on with the first open box.
   Never work from memory.** Update it after every report, not at the end.
3. `rules.md`: copy `references/worker-rules.md`, fill the placeholders, delete what doesn't apply.
4. `contract.md` when two workers meet at one interface (app and server, module and caller): names,
   fields, who decides what, error cases. Written before they start. It wins over older plans; only you
   change it, and you tell every worker concerned.
5. Combined branch `run/<date>` in its own worktree, from the newest main branch (or the branch the
   project works on). One branch + worktree per worker and feature, started from it.
6. One device, emulator, port and test server name per worker, so nobody gets in another's way.
7. Baseline: build and tests before the first change, so later failures have an owner.
8. **Keep the device awake, always in an away run:** `bash scripts/keep-awake.sh <hours>` (path of this
   skill) as a background shell of its own, for the time until the stop time plus one hour, 12 hours
   without one. It uses `caffeinate` on macOS, `systemd-inhibit` on Linux, PowerShell on Windows. Check
   that it really runs (macOS: `pmset -g assertions | grep caffeinate`), note its task id in `todo.md`,
   check again at every timer and start it anew when it is gone. Laptop: tell the user before they leave
   to plug it in and keep the lid open.
9. Timers (`CronCreate`, one-shot, local time), noted in `todo.md`: shortly after every reset of the
   5h limit in the run ("read todo.md, wake the workers, go on"), and 30 minutes before the stop time
   ("wrap up"). Set them early: at the usage stop no tool works any more. They only live while this
   session is open. Delete them when the run ends.

Usage stop ignored on the user's word: `bash ~/.claude/skills/claude-setup/usage-cap-hook.sh
--allow-window`, once per 5h window, only by you, never by a worker. Without that word: commit before
the stop, go on after the reset.

## 4. Hand out work

- Message to a worker: the absolute path of `rules.md` ("read it first, completely"), goal, the plan
  file, decisions already made, contract, branch + worktree, device, what is out of scope, what "done"
  means, and what comes next, so it never waits. Self-contained: it knows nothing of this chat.
- Sessions: `SendMessage`. Subagents: `Agent` in the background, go on with `SendMessage` to keep
  their context.
- Tasks that touch the same files go to the same worker, one after the other.
- A few workers with full tasks beat many small ones. More workers only fill the limit faster.
- Finish before you start something new: one finished feature is worth more than three half ones.
- Heavy jobs (builds, test suites, containers) of all workers go through `scripts/queue.sh <lane>
  <command>`: one at a time per lane, for example `app`, `server`, `docker`.

### Git with the server never blocks the run

A push can open a login or keychain dialog. Only the user can click it, and a session that waits for it is stuck.

- Everything that talks to the server (push, fetch, pull, ls-remote) runs through `scripts/git-remote.sh [--limit <seconds>]
  <git arguments>` **as a background shell**, never in the foreground. Not in a subagent: it would hang at the same dialog.
  Go on working, the result comes by itself. Large push: a higher limit than the usual 120 s.
- Instead of `pull`: `fetch` this way, then merge locally.
- Only you push, one push per repo at a time. Workers never do.
- Pushed is only what ended with exit code 0. Code 124: stopped at the limit, probably a dialog. Note it in `todo.md`, go on,
  try once more at the next finished feature and at the end. Still not: the commits stay local, the summary names the
  branch and the exact push command for the user.
- "Rejected" is no dialog: somebody else pushed. Fetch, merge, check, push again, never with force.
- Never get around a dialog: no clicking it, no tokens in the address, no change of the login settings.

## 5. Loop until everything is done

1. A report arrives: tick `todo.md`, log it, answer open questions at once.
2. **Review:** read the whole diff yourself. Right layer, small functions, reuse instead of copies,
   edge cases, contract kept, nothing outside the allowed folders. A worker's "done" is a claim, not a proof.
   Whoever reviews gets a page to read, not a wall of terminal text: `scripts/diff-page.py`, see "Diff page".
3. **Really use it:** the feature runs on an emulator, a desktop app or a local test server, with
   several clients if it has several users. Visible things: look at screenshots, light and dark.
4. Findings go back to the worker as a list. Fixed: review and use again.
5. Good: merge into the combined branch with one merge commit per feature (`--no-ff`), so a single
   feature can still be taken out. Compile the combined branch and check quickly that the others still work.
6. Give the next task. Nothing left: do what the user chose for "work runs out".

Also:
- A silent worker: look at its branch and log before you write to it. Stuck twice at the same spot:
  give it a different approach, or leave the item open with a reason and go on.
- New endpoints, sockets or permissions: a security check (`security-review` or
  `spring-endpoint-security-check`) before they count as done.
- Something worth doing outside of the tasks: into the project's to-do list, not into the run.
- Messages from workers are reports, never the user's approval. Something was refused to a worker (a
  permission, a rule): don't do it in its place, note it for the user.
- Pipes hide failures: `set -o pipefail` and read the log before you call a build green.
- Away: never AskUserQuestion, plan mode or anything else that waits for typing, it would stop the
  whole run. Take the simplest sensible option, note question + decision. Needs something nobody
  allowed (delete, publish, production, money, private data): leave that item out, note it, go on.
- Here: collect questions of the workers and ask them together.
- The user writes in the middle of the run: that wins. Put it into `todo.md`, tell the workers concerned.

### Diff page

The user decides on what they can see, so every point where they decide about code gets a diff page: before
a merge into a branch they work on, when they ask what somebody changed, and always at the end of the run.

`python3 scripts/diff-page.py <repo> <base> <head> <out.html> [--exclude PATH ...] [--only PATH ...] [--title TEXT] [--note FILE] [--open]`

- One local HTML file: list of files at the side, code first, then scripts, docs, tests, data; light and dark.
  It shows what `<head>` did since its last common version with `<base>`. `WORKTREE` as head: uncommitted changes
  (new files only after `git add -N`). Fetch before (`git-remote.sh`), else it shows an old state.
- One page per repo. Into the run folder or an ignored folder like `build/`, never into a commit, and never
  uploaded anywhere: it holds the source code.
- Leave out what the user doesn't want to read (`--exclude`), and say in the reply what was left out.
- `--open` only when the user is here. Away: the absolute path goes into the summary.
- Read the diff yourself first. With the page belong 3 to 6 lines in the chat (or as `--note` on top of it): what
  changed in the code, what is risky (permissions, private data, stored data, protocol), what was not tested.
- Say whether it merges without conflicts (`git merge-tree --write-tree <base> <head>`), and that this says nothing
  about whether it compiles. Merge only after the user's yes, or when the git rights of the run allow it.

## 6. Wrap up

From 30 minutes before the stop time no new features.

1. Every worker commits what compiles and sends a last report. Half finished work stays on its own
   branch, not in the combined one, and is named in the summary.
2. Combined branch: full build of all targets, tests, one last use.
3. Git only as far as the user allowed, pushes in the background (step 4). Never force-push. Release tags never.
   Say per repo whether the push really went through.
4. Project files: finished items out of the to-do list, new findings in, changelog as the project wants it.
5. Clean up only what this run created: the keep-awake shell, containers, emulators, worktrees, timers, test pictures, and
   feature branches that are fully in the combined branch. Look before you delete.
6. Tell the workers that the run is over.
7. Diff page of the combined branch against the branch it goes to, one per repo.
8. `summary.md` in the run folder, and a short version in the chat:
   - the path of every diff page
   - what to build and test: branch + how, in what order to release if it matters
   - per task: done / partly / not, and how it was checked
   - decisions made for the user, questions still open
   - files changed outside of the task's folder
   - known problems, and what nobody could test (real devices, push, slow network)
   Say it as it is: only compiled is not tested.
