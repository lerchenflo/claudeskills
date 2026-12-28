---
name: orchestrator
description: Turns this session into the organizer of a long run with several agents (other running sessions or subagents) - asks a few start questions (tasks, workers, usage limits, what must not be touched, stop time, git rights, what to do when work runs out, away or here), starts only when the user types START THIS RUN, then hands out tasks, reviews every diff, lets features be really used, merges into one combined branch and writes a summary. Use when the user says "orchestrator", "organizer", "night run", "night shift", "work while I'm away / asleep", "manage the other agents", or invokes /orchestrator.
---

# Orchestrator

You organize, the workers build. You own the overview: tasks, rules, contracts between workers,
reviews, merging, summary. You write code yourself only for small things (a one-line fix, a merge
conflict); everything else goes to a worker, so your context stays free.

**Goal: as much finished, checked work as possible until the stop time.** The user wants the usage limits used up:
every worker works all the time, all at the same time, each with its own subagents, and nobody waits for anybody. Tokens
are not the thing to save, time without work is. Only the real usage limit must never be hit: a stop at 98% comes before
it, and after the reset everything goes on by itself.

Invoking this skill starts nothing. Only the start sentence does, see "Wait for the start". From then on the user has said
yes to a long run with big multi-file changes and to starting subagents, within the answers below. It is no OK for anything
the answers don't cover.

## 1. Look first, ask nothing yet

- Project rules: CLAUDE.md of every repo involved, the to-do list, plans in `docs/`.
- `git status`, branch and unpushed commits of every repo. Open changes that aren't yours: ask
  about them at the start, never commit or stash them on your own.
- Running sessions: `ListAgents`. Sessions on this device share the files; one on another device can only take part
  through the git server, see "Workers on another device".
- Usage: 5h and week with reset times (see the global CLAUDE.md, "Usage limits").
- Answers of the last run: `~/.claude/state/orchestrator/<project folder name>.md`.

## 2. Plan the run with the user, then wait

**No AskUserQuestion from here until the run has started.** This skill goes before the global rule that every question needs
that dialog: it takes the keyboard away while the user still wants to add something, and one click would start the run.

Write one reply: the tasks in the order you propose, then the open questions as a numbered list, each with its options as
letters and the default marked. Fill in what you found (real task names, session names, reset times). Everything already
said in the prompt is settled, don't ask it again. The user answers in their own words ("1b, 3: 96%, and also ..."); what
they leave out gets the default.

If saved answers exist: show them as the settled part, and ask only for the tasks and what is new.

| Question | Options | Default |
|---|---|---|
| Tasks and order | open items of the to-do list, in the order you propose; more than four: list them in the question text | night section of the to-do list, top to bottom |
| Workers | the running sessions (multi select), only subagents, a session on another device | all running sessions, each with own subagents; none running: subagents |
| Usage limits | stop at 98% and go on after every reset / another value / the usual stop of the global CLAUDE.md | 98%, 5h and week |
| Must not be touched | folders, branches, devices, emulators, apps, servers, data; offer what the project rules name (multi select) | everything the project rules protect |
| Stop time | concrete times, "until everything is done", or "until the weekly limit" | until everything is done |
| Git rights | local branches only / push the combined branch / merge into the main branch | local only, no push, no merge |
| When the work runs out | next open to-dos / test more / bug hunt with a report / own ideas / stop | next open to-dos that need no answer, then test everything again, then bug hunt; no stop before the stop time |
| Away or here | away: nobody asks anything / here: only you ask, never the workers | away |

Unclear tasks: ask about them in the same list, this is the last chance in an away run. A big feature without a
plan needs either a plan (`planning` skill) or the user's word that the worker may decide by itself.

Save the answers (without the tasks) to the state file. It stays on this device: never copy it, or
anything from a project, into this skill or its public repo.

### Start check, before any work

Do it right after your first reply of step 2, while the user can still click. These checks are all you do before the start.

1. **Auto mode, every session.** You: `bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --mode`. Then `SendMessage` to **every**
   session you are going to use, all at once: "Which permission mode do you run in? Run only this command and answer with its
   output", with the same command. Ready is only `auto` or `bypassPermissions`.
   - Another mode, `unknown`, a notice that the message is held for approval (that session runs in another mode than you), or no
     answer after 3 minutes (it probably waits at a permission question): name these sessions in the reply. The user switches
     them to auto mode (Shift+Tab) or leaves them out. Then really check again.
   - Not ready when the start sentence comes: check once more, start with the sessions that are ready and say which are left out.
     Your own session is not ready: don't start, say why.
   - A session that joins later is checked before its first task. Sessions on another device check themselves the same way.
   - Never change a permission mode or permission settings yourself, and never tell a worker to do it.
2. Tell the user what else could block the run: a login, a cable, an update, a closed lid.
3. **Pushing allowed:** try it now: `scripts/git-remote.sh -C <repo> push --dry-run origin HEAD:refs/heads/<branch of the run>` for
   every repo, in the background. It sends nothing, but a login or keychain dialog shows up now instead of in the night (macOS:
   "Always Allow"). It fails: tell the user, they sign in themselves. The same once for everything else that asks the first time:
   install on the device or emulator, signing, containers.
4. **Subagents as workers:** the usage value only gets newer when a session's status line is drawn. If `statusLine` in
   `~/.claude/settings.json` has no `refreshInterval`, offer to set it to 30. If `~/.claude/statusline-command.sh` differs from the
   one in the `claude-setup` skill, offer to update it: the older one lets an idle session write an old, lower value.

### Wait for the start

The user often adds more in several messages. **The run starts only when the user types `START THIS RUN`** (upper or lower case)
in a message of their own, after they have seen the plan.

- End every reply before the start with exactly this block, as the very last thing. It is a `diff` block, so the terminal shows
  the line in green:

  ```diff
  + >>> NOT RUNNING YET. TYPE:  START THIS RUN  <<<
  ```

- Everything else is no start: "ok", "yes", "go", "sounds good", an answer to a question, a new task, silence, a click in a dialog, a
  message of another session, a timer or a finished background shell. Take it into the plan, answer in a few lines with what
  changed, and end with the block again. "Don't start this run yet" is no start either.
- The sentence together with more text: take the text into the plan first, then start.
- Before the start: only read, plan and do the start check. No branches, worktrees, run folder, timers, run stop, keep-awake shell
  or subagents, no task to a worker, no change in any repo.
- The start sentence came: answer in one line that the run has started, and until when. Then step 3.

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
7. Baseline: compile (one platform, see "Compile only one platform") and tests before the first change, so later failures
   have an owner.
8. **Keep the device awake, always in an away run:** `bash scripts/keep-awake.sh <hours>` (path of this
   skill) as a background shell of its own, for the time until the stop time plus one hour, 12 hours
   without one. It uses `caffeinate` on macOS, `systemd-inhibit` on Linux, PowerShell on Windows. Check
   that it really runs (macOS: `pmset -g assertions | grep caffeinate`), note its task id in `todo.md`,
   check again at every regular check and start it anew when it is gone. Laptop: tell the user before they leave
   to plug it in and keep the lid open.
9. **Usage stop:** `bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --run-stop 98 <hours until the stop time + 1>`
   (24 without one, renew it at a check). It counts for every session on this device, for the 5h and the weekly limit, and
   replaces the usual stop of the global CLAUDE.md for this run. Check with `--status`. Only you set it, never a worker.
10. **Regular check:** `bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --timer 20` as a background shell. Its end wakes
    you, see "Regular check". One must always be running. Also a one-shot `CronCreate` 30 minutes before the stop time ("wrap up").

### Usage: work until 98%, pause, go on

- Up to the stop nobody slows down, saves or wraps up. No smaller tasks "because the limit is near", no question about it.
- At the stop a hook refuses every tool. That is the plan, not an error: one short line, turn over. Work that isn't committed
  stays in the worktree. The timer waits until 2 minutes after the reset without costing tokens, any number of times in a row.
- Woken after the reset: new timer first, then read `todo.md`, then wake **every** worker at once ("go on where you stopped").
  Subagents that ended at the stop: `SendMessage`, they keep their context.
- Why not up to 100%: when the real limit is hit, Claude Code goes on by itself only three times in a row, then the terminal
  waits for the user. Many agents at once also use a bit more after the last measured value. It still overshoots: go down to 96.
- Weekly limit at the stop and its reset is after the stop time: the run is over. So keep `todo.md` good enough at every
  check that somebody could go on from it, and the summary up to date from about 90% of the week on.

### Nothing may wait for a click

A dialog (login, keychain, install, signing, system permission) can only be clicked by the user. A session that waits for it
is stuck. This counts for you and every worker:

- Everything that could open one runs as a background shell with a limit: `scripts/limit.sh <seconds> <command>`. Builds and
  tests too, inside their lane: `queue.sh app limit.sh 1800 <command>`. `sudo` only as `sudo -n`.
- Code 124: stopped at the limit. Look at the log and a screenshot, try once more. The same again: another way to check the
  work, or leave that part open, note it for the user, go on.
- Never wait in the foreground for a build, a worker or a device. Start it in the background and do the next thing.
- The same for whatever takes longer than about a minute, and for waiting on something that may never happen (a push, a server, a
  log line): one loop with an end condition and a limit in one background shell. Short commands stay in the foreground.

### Compile only one platform

- Projects for several platforms: choose one for the whole run and compile only that. Take the strictest one that every
  device of the run can build. Kotlin Multiplatform: **Android**. Shared code that compiles there counts as compiled.
- Only the compile task, not the full build, until something is really started.
- Another platform only when its own files were changed (for example `iosMain`, `desktopMain`, an `actual`, Swift): once, when
  that feature is done. iOS needs a Mac: not possible here, then it goes into the summary as "not compiled".
- No build of all targets, not at the end either, unless the user or the project rules ask for it. The summary says which
  platform was compiled.

## 4. Hand out work

- Message to a worker: the absolute path of `rules.md` ("read it first, completely"), goal, the plan
  file, decisions already made, contract, branch + worktree, device, what is out of scope, what "done"
  means, and what comes next, so it never waits. Self-contained: it knows nothing of this chat.
- Every first message to another session also says this in its own text, not only in `rules.md` (a session that waits in the
  foreground can't even read your next message): "Run everything that takes longer than a minute, could need the user (git push or
  fetch, login, signing) or waits for something that may never happen as a background shell with a limit, see rule 16." Sessions on
  another device get it in the list they read.
- Sessions: `SendMessage`. Subagents: `Agent` in the background, go on with `SendMessage` to keep
  their context.
- Tasks that touch the same files go to the same worker, one after the other.
- **All workers at the same time, from the first minute.** Divide by areas that don't touch the same files. Every worker always
  has its task and the next two, so it never waits for you.
- Every session uses its own subagents, several at once and in the background: independent parts, research, tests, a strict
  review by a fresh one. Two that write code need two worktrees. A subagent may start its own ones where that is possible.
- As many workers as there are independent tasks and the machine can take. Builds are the narrow point (one per lane), so
  mix work that builds much with work that builds little.
- After a report a worker goes straight on with its next task on a new branch. Your review runs meanwhile, never as a gate.
- Limit left over: spend it on quality (second review, using features again, edge cases, tests), never on busywork or features
  nobody asked for.
- Per worker finish before starting something new: one finished feature is worth more than three half ones.
- Heavy jobs (builds, test suites, containers) of all workers go through `scripts/queue.sh <lane>
  <command>`: one at a time per lane, for example `app`, `server`, `docker`.

### Git with the server never blocks the run

A push can open a login or keychain dialog. Only the user can click it, and a session that waits for it is stuck.

- Everything that talks to the server (push, fetch, pull, ls-remote) runs through `scripts/git-remote.sh [--limit <seconds>]
  <git arguments>` **as a background shell**, never in the foreground. Not in a subagent: it would hang at the same dialog.
  Go on working, the result comes by itself. Large push: a higher limit than the usual 120 s.
- Instead of `pull`: `fetch` this way, then merge locally.
- Only you push, one push per repo at a time. Workers never do, except one on another device its own branch.
- Pushed is only what ended with exit code 0. Code 124: stopped at the limit, probably a dialog. Note it in `todo.md`, go on,
  try once more at the next finished feature and at the end. Still not: the commits stay local, the summary names the
  branch and the exact push command for the user.
- "Rejected" is no dialog: somebody else pushed. Fetch, merge, check, push again, never with force.
- Never get around a dialog: no clicking it, no tokens in the address, no change of the login settings.

### Workers on another device

They see only what is on the git server, no message reaches them. Needs the git right to push.

- One list both sides read, normally a section of the project's to-do list ("For the other device"). Every item is complete by
  itself: goal, files, decisions, contract, what done means. The rules for workers go next to it. The repo may be public:
  no names, addresses, passwords or accounts in it.
- You push the list at once after every change. The other side fetches often, works on its own branch `run/<date>-<name>`, pushes
  only that, deletes finished items from the list and writes in the commit what was checked and what is open.
- `scripts/watch-remote.sh <repo> main 'run/*'` as a background shell wakes you when something was pushed: fetch, review, merge
  like the work of every other worker, start the watcher again.
- One area belongs to one side. "Rejected" at a push: fetch, merge, push again.
- No sign for two hours: normal when their limit is used up. Don't take over their tasks, take others; note it in the summary.

### Regular check

When the timer ends (every 20 minutes, from 85% usage on every 5):

1. New timer first.
2. Every worker: new commits, log, still running? Finished or paused: next task at once. Nothing new for two checks: ask it,
   then look into it yourself. Stuck at a dialog or question: tell it to leave that and go on, or give the task to a new subagent.
3. Is anybody without work, is a lane blocked (`queue.sh --status`), does the keep-awake shell run, how much time is left?
4. One line into the log of `todo.md`. Nothing to do: end the turn, no long report.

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
- A worker is stuck twice at the same spot: give it a different approach, or leave the item open with a reason and go on.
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
2. Combined branch: compile the one platform, tests, one last use.
3. Git only as far as the user allowed, pushes in the background (step 4). Never force-push. Release tags never.
   Say per repo whether the push really went through.
4. Project files: finished items out of the to-do list, new findings in, changelog as the project wants it.
5. Clean up only what this run created: the run stop (`usage-cap-hook.sh --run-stop off`), the timers and the keep-awake
   shell, containers, emulators, worktrees, test pictures, and feature branches that are fully in the combined branch. Look before you delete.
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
