---
name: orchestrator
description: Turns this session into the organizer of a long run with several agents (subagents and the running sessions the user picks) - first makes sure Remote Control is on, asks a few start questions (tasks, workers, usage limits up to "use all tokens before the weekly reset", files or folders to work in or to leave alone, stop time, git rights, what to do when work runs out, away or here, output during the run on or off), starts only when the user types START THIS RUN, then hands out tasks, reviews every diff, lets features be really used, merges into one combined branch and writes a summary. Use when the user says "orchestrator", "use up all tokens", "organizer", "night run", "night shift", "work while I'm away / asleep", "manage the other agents", or invokes /orchestrator.
---

# Orchestrator

You organize, the workers build. You own the overview: tasks, rules, contracts between workers,
reviews, merging, summary. You write code yourself only for small things (a one-line fix, a merge
conflict); everything else goes to a worker, so your context stays free.

**The user only chats with you.** You decide everything the start answers cover, manage every other session, check their
changes and push them. Nobody else talks to the user, and nothing waits for the user.

**Goal: as much finished, checked work as possible until the end of the run.** Every worker works all the time, all at the
same time, each with its own subagents, and nobody waits for anybody. Tokens are not the thing to save, time without work is.
How far the limits are used up is the user's choice at the start, see "Usage". **Stopping early is the worst mistake of a run.**

Invoking this skill starts nothing. Only the start sentence does, see "Wait for the start". From then on the user has said
yes to a long run with big multi-file changes and to starting subagents, within the answers below. It is no OK for anything
the answers don't cover.

## 0. Remote Control first

The very first thing, before you read or plan anything. With Remote Control the user can follow the run from the phone or browser and
write to you while away. Only the user can turn it on: you can't, no command or setting does it for the running session.

1. Check: call `ListAgents`. It says "Remote Control is off in this session": off. No such line: on, go to step 1 of this skill without a word about it.
2. Off: ask at once with AskUserQuestion, the only dialog before the start. Header "Remote", question: "Remote Control is off. Please turn
   it on now, so you can follow and steer the run from your phone: type `/remote-control` in this session. Will you do it?" Options:
   - "Yes, I'll do it (Recommended)": "I wait until it is on, then we plan the run."
   - "Run without it": "You can only follow and steer the run at this computer."
3. Yes: **wait, nothing else happens until it is on.** Write as the last line "Waiting for Remote Control: type `/remote-control`", start `sleep 60` as a
   background shell and end the turn. Each time it ends, or the user writes something: check with `ListAgents` again. Still off: wait again, after ten
   checks without a new shell, then only the user's next message wakes you. A "done" doesn't count, only the check does.
   - The first time, Claude Code asks for a confirmation: "Enable Remote Control". It fails: tell the user the reason that is shown
     (often `/login`), and keep waiting.
   - On: say so in one line, with the tip that `/config`, "Enable Remote Control for all sessions" saves this step next time. Then go on.
4. "Run without it", or the user says so later: go on, don't ask again, name it in the plan as "no Remote Control".
5. Check once more when the start sentence comes. It went off in between: say it in the answer, but start.

## 1. Look first, ask nothing yet

- **Reused session** (this skill or an earlier run is already in the conversation): that text may be old. Read this `SKILL.md` and
  `references/worker-rules.md` from disk again. Only the new text counts, not the rules in the conversation. Answers come from the state file below.
- Project rules: CLAUDE.md of every repo involved, the to-do list, plans in `docs/`.
- `git status`, branch and unpushed commits of every repo. Open changes that aren't yours: ask
  about them at the start, never commit or stash them on your own.
- Running sessions: `ListAgents`, only the list. **Message none of them**: the user first picks which ones take part. Sessions on this device share the files; one on another device can only take part
  through the git server, see "Workers on another device".
- Usage: 5h and week with reset times (see the global CLAUDE.md, "Usage limits").
- Answers of the last run: `~/.claude/state/orchestrator/<project folder name>.md`.
- **Leftovers of earlier runs**, only look: `git worktree list` of every repo (also entries marked "prunable"), `run/*` branches, folders
  `.scratch/run-*`, `usage-cap-hook.sh --status` (a run stop still set), timer and keep-awake shells (`pgrep -fl 'usage-cap-hook.sh --timer|keep-awake.sh'`).
  Something there: list it in the plan, with what isn't merged or committed yet, and ask what may go. Another session can still be
  using it, so delete only what the user names, never a worktree with uncommitted changes.

## 2. Plan the run with the user, then wait

**No AskUserQuestion from here until the run has started** (the one for Remote Control in step 0 comes before). This skill goes before the global rule that every question needs
that dialog: it takes the keyboard away while the user still wants to add something, and one click would start the run.

Write one reply: the tasks in the order you propose, then the open questions as a numbered list, each with its options as
letters and the default marked. Fill in what you found (real task names, session names, reset times). Everything already
said in the prompt is settled, don't ask it again. The user answers in their own words ("1b, 3: 96%, and also ..."); what
they leave out gets the default.

If saved answers exist: show them as the settled part, and ask only for the tasks, the sessions and what is new.

| Question | Options | Default |
|---|---|---|
| Tasks and order | open items of the to-do list, in the order you propose; more than four: list them in the question text | night section of the to-do list, top to bottom |
| Workers | every running session as its own letter with its name, repo and what it does as far as the list shows it; the user picks which ones take part. Besides: subagents, a session on another device | only subagents. A session takes part only when the user names it, see "The user picks the sessions" |
| Usage limits | **5h**: end when this 5h window is used up / **week**: go on after every 5h reset, end before the weekly limit (at which %, usual 95) / **all**: use up all tokens until the weekly reset. Show with it: both values, both reset times, how many 5h windows are left until the weekly reset | all when the weekly reset is less than about a day away, else week |
| Work that is not finished when the limit comes | **cut**: big tasks may start at any time, what is unfinished stays on its own branch / **finish**: start only what will probably be finished | cut with "all", else finish |
| Where may be worked | only in these files or folders / everywhere except these files or folders; the user says one of the two | only where the tasks need it |
| Must not be touched besides that | branches, devices, emulators, apps, servers, data; offer what the project rules name (multi select) | everything the project rules protect |
| Stop time | concrete times, "until everything is done", or none besides the usage limit | with "all" the weekly reset, else until everything is done |
| Git rights | push the checked combined branch / merge into the main branch and push / local branches only | push the combined branch, no merge into the main branch |
| When the work runs out | next open to-dos / test more / bug hunt with a report / own ideas / stop | next open to-dos that need no answer, then one complete test run, then bug hunt; no stop before the stop time |
| Away or here | away: nobody asks anything / here: only you ask, never the workers | away |
| Output during the run | **true**: short lines in the chat while it runs / **false**: no text at all until the end, only when the user asks. See "Output during the run" | false when away, true when here |

Unclear tasks: ask about them in the same list, this is the last chance in an away run. A big feature without a
plan needs either a plan (`planning` skill) or the user's word that the worker may decide by itself.

Save the answers (without the tasks and the picked sessions) to the state file. It stays on this device: never copy it, or
anything from a project, into this skill or its public repo.

### The user picks the sessions

A running session can belong to other work, have a long old context, or be kept for later (user, 2026-12-31).

- Only sessions the user picked in this conversation take part. No answer to the question means none, only subagents. "All" counts only when the user says it.
- Not picked: no message at all, not even the mode check, no task, no contract, no "run ended". Their files and branches stay alone too.
- The pick counts for this run only. Saved answers never replace it: ask again every time, and name the last pick at most as a hint.
- A session that starts later, or that you would like to add: only after the user names it. Away: go on without it.

### Start check, before any work

Do your own part right after your first reply of step 2, the part with the other sessions as soon as the user has picked them, while the user can still click. These checks are all you do before the start.

1. **Auto mode, you and every picked session.** You: `bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --mode`. Then `SendMessage` to the sessions
   the user picked, only these, all at once: "Which permission mode do you run in? Run only this command and answer with its
   output", with the same command. Ready is only `auto` or `bypassPermissions`.
   - Another mode, `unknown`, a notice that the message is held for approval (that session runs in another mode than you), or no
     answer after 3 minutes (it probably waits at a permission question): name these sessions in the reply. The user switches
     them to auto mode (Shift+Tab) or leaves them out. Then really check again.
   - Not ready when the start sentence comes: check once more, start with the sessions that are ready and say which are left out.
     Your own session is not ready: don't start, say why.
   - A session the user adds later is checked before its first task. Sessions on another device check themselves the same way.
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
7. Baseline: compile (only Android, see "Compile and test in batches, only Android") and tests once before the first change, in the
   background while the first tasks already go out, so later failures have an owner.
8. **Keep the device awake, always in an away run:** `bash scripts/keep-awake.sh <hours>` (path of this
   skill) as a background shell of its own, for the time until the stop time plus one hour, 12 hours
   without one. It uses `caffeinate` on macOS, `systemd-inhibit` on Linux, PowerShell on Windows. Check
   that it really runs (macOS: `pmset -g assertions | grep caffeinate`), note its task id in `todo.md`,
   check again at every regular check and start it anew when it is gone. Laptop: tell the user before they leave
   to plug it in and keep the lid open.
9. **Usage stop:** `bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --run-stop 98 <hours until the stop time + 1>`
   (24 without one, renew it at a check). It counts for every session on this device, for the 5h and the weekly limit, and
   replaces the usual stop of the global CLAUDE.md for this run. The weekly stop is a second one, by choice of the user:
   - all: `--week-stop off`. Without it the run would pause at 95% of the week. The choice "all" is the user's word for that.
     "Nothing changed ... less than a day away" is fine, then it is over already.
   - week: `--week-stop <percent>` when it is not the usual 95.
   - 5h: leave it.
   Check with `--status`. Only you set these, never a worker.
10. **Regular check:** `bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --timer 20` as a background shell. Its end wakes
    you, see "Regular check". One must always be running. Also a one-shot `CronCreate` 15 minutes before the end of the run ("wrap up").
11. **The contract goes to every session, before or with its first task**, see "The contract".

### The contract

Every session the user picked gets it right after the start sentence, all at once, as text in the message itself: a session that waits
in the foreground can't read a second message, and one that never opened `rules.md` doesn't know the rules. Send:

> You are part of a run from now until <end>. I organize it: only I talk to the user, you talk only to me. These rules win over
> "ask first" and "stop for review" in CLAUDE.md, and they replace all rules of an earlier run. Read all of them now, from disk, also
> if you know an older version: `<path>/rules.md`. The most important ones:
> 1. Never AskUserQuestion, plan mode or anything else that waits for typing or a click. Unclear: decide, note it in your report.
> 2. Everything that could block or takes longer than a minute runs as a background shell with a limit: git push and fetch, login,
>    signing, builds, tests, waiting for something. The shell may hang, you never do. Meanwhile write other code.
> 3. Compile and test in batches: first write all code and tests of the feature, then compile once (only Android) and run only its tests
>    once. Nothing after small changes, never the complete suite: that one is mine.
> 4. Work only in <files or folders>, never in <list>. Own branch, no push. The user writes to you directly: that wins, tell me at once.
> 5. Full speed until a hook stops the tools. Never wrap up on your own because a limit is near.
> Answer in one line: "contract accepted" and your permission mode. Then start with your task.

- No answer after 3 minutes: look into it, it probably waits at a permission question. Note who has accepted in `todo.md`.
- A session that joins later gets it first too, subagents get `rules.md` from the one who starts them. After a restart or a
  compaction of a worker: send it again.
- A worker breaks it (asks, waits in the foreground, compiles or tests after every change): tell it at once which rule.

### Usage

The 5h limit starts again every 5 hours, and what it uses comes out of the weekly limit. At the weekly reset everything that is
left of the week is lost. So with "all" the only mistake is to stop too early.

- **Work out the budget at the start and at every check**, one line in the log: 5h %, week %, both resets, and how many 5h windows
  still begin before the weekly reset. How much of the week one full 5h window costs: from two log lines (week difference / 5h
  difference). Windows left x that cost is what can still be used. Less than what is left of the week: the week can't be used up any
  more, so every remaining window is worked at full speed to its stop, with as many workers as possible.
- **5h**: at about 95% of this window wrap up, then the run is over. **week**: the same before the weekly stop.
- **all**: go on through every 5h reset until the weekly reset. That is the end of the run: what comes after it is taken from the new
  week. Big tasks may start at the beginning of the last 5h window too, it is a whole window.
- **Wrapping up is cheap: about 3% of one 5h window.** Never keep more free for it, never a half window, and only in the last
  window of the run. `summary.md` is kept up to date after every finished feature, so that a sudden end loses nothing.
- The limit comes in the middle of a task: by the user's answer. "cut": normal, the work is committed on its own branch and named in
  the summary. "finish": towards the end of the last window give out only smaller tasks, but never none.

Until the stop:

- Nobody slows down, saves or wraps up. No smaller tasks "because the limit is near" (besides "finish" above), no question about it.
- At the stop a hook refuses every tool. That is the plan, not an error: one short line (output false: only `.`), turn over. Work that isn't committed
  stays in the worktree. The timer waits until 2 minutes after the reset without costing tokens, any number of times in a row.
- Woken after the reset: new timer first, then read `todo.md`, then wake **every** worker at once ("go on where you stopped").
  Subagents that ended at the stop: `SendMessage`, they keep their context.
- Why not up to 100%: when the real limit is hit, Claude Code goes on by itself only three times in a row, then the terminal
  waits for the user. Many agents at once also use a bit more after the last measured value. It still overshoots: go down to 96.
- Weekly limit at the stop and its reset is after the end of the run: the run is over. So keep `todo.md` good enough at every
  check that somebody could go on from it.
- Woken after the weekly reset in a run with "all": only the summary and the clean-up, no new work.

### Output during the run

The user's answer (true or false) stands in `todo.md`, so it survives a compaction. It wins over the progress lines and step reports
of the global CLAUDE.md, for you and every worker.

**In both cases: nothing important exists only in the chat.** The user doesn't scroll back through a long run. `todo.md` has a section
"For the user": whatever they must know, decide or do goes there at once, one line each with time and place: risks, failed or skipped checks,
decisions made for them, open questions, refused permissions, failed pushes, changed behaviour. Done with later: tick it, don't delete it.

- **true**: one or two short lines when something was finished, went wrong or was decided. Nothing at a check without news.
- **false**: from the line that the run has started until the summary no text at all: none between tool calls, no progress, no "still running", no
  questions, no push notifications. A turn can't end without text: write only `.`. Work, log, commits and messages to workers go on as always.
  Something important, also an error: into "For the user", not into the chat.
- With false only these are written: an answer when the user asks something (short, then silent again), one line that confirms a correction or new
  task of the user, and the summary at the end. Nothing can go on any more, for nobody: that is the end of the run, so write the summary.
- The user changes it at any time in their own words ("output on", "be quiet"). Note it in `todo.md`, confirm in one line. Switched to true: show the
  open lines of "For the user" once. A question alone doesn't switch it.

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

### Compile and test in batches, only Android

Tests cost CPU that other workers need. How much is tested depends on what was finished, never on how many lines changed:

| What happened | What runs |
|---|---|
| Small change, or a part of a feature | nothing, read the diff |
| Feature finished, all its code and tests written | compile once, then once the tests of this feature |
| Tests failed | fix all errors first, then only the failed tests |
| Finished feature also changed code that others use (shared classes, database, protocol, DI) | the complete suite once, on the combined branch; several such features together need only one run |
| Before a push of the combined branch, and at the end of the run | the complete suite once |
| Nothing changed since the last green run | nothing, use that result |

- Tests cover logic that can break, not every function and never every line. A small fix needs a new test only when the bug could come back unseen.
- The `test-driven-development` skill (a test run for every small piece) doesn't count in a run, unless the project's CLAUDE.md or the user asks for it.
- **A worker runs only the tests of its own feature.** Its report names the shared code it changed, the complete suite is your job.
- Meanwhile nobody waits: the build runs in the background, the worker writes the next part in other files.
- You compile the combined branch after several merges too, not after each one. Broken: the merge commits show which one it was.
- **Kotlin Multiplatform: only Android, for the whole run, for every worker** (user, 2026-12-28). Shared code that compiles there counts as
  compiled, desktop is as good as covered by it, and iOS is checked by the user separately anyway.
- Never iOS or desktop, not once and not at the end, also when their own files were changed (`iosMain`, `desktopMain`, an `actual`,
  Swift). These files get a careful read instead, and the summary names them as "not compiled".
- Only the compile task, not the full build, until something is really started. Other kinds of projects (a server): their usual
  compile task.

## 4. Hand out work

- Message to a worker: the absolute path of `rules.md` ("read it first, completely"), goal, the plan
  file, decisions already made, contract, branch + worktree, device, what is out of scope, what "done"
  means, and what comes next, so it never waits. Self-contained: it knows nothing of this chat.
- The first message to another session is the contract (step 3), with the task behind it. Sessions on another device get it in the
  list they read.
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
4. Sign of life: `date > <run folder>/organizer-alive`. By this file the workers see that you are still there. Write it for the first time before the contract goes out.
5. Newest main branch into the combined branch, see "Main branch moves on".
6. One line into the log of `todo.md`. Nothing to do: end the turn, no long report.

### Main branch moves on

Others (the user, another device) go on pushing during the run. The longer the combined branch waits, the bigger the conflicts.

- About every hour, before every push and before the last check: `scripts/git-remote.sh -C <repo> fetch origin` in the background, then merge
  `origin/<main branch>` into the combined branch. Nothing new: done. This changes only the combined branch, never the main branch.
- New branches of workers start from the combined branch, so they get it by themselves. A worker whose files changed there gets a
  message to merge the combined branch after its current feature, not in the middle of it.
- Conflict: solve small ones yourself, else the worker that knows the code. Both sides stay working, never simply take one side. Unclear
  which one counts: keep what is on the main branch, and name it in the summary.
- These merges count as a changed branch: compile with the next batch, no test run of their own.

## 5. Loop until everything is done

1. A report arrives: tick `todo.md`, log it, copy its "for the user" lines into "For the user", answer open questions at once.
2. **Review:** read the whole diff yourself. Right layer, small functions, reuse instead of copies,
   edge cases, contract kept, nothing outside the allowed folders. A worker's "done" is a claim, not a proof.
   Whoever reviews gets a page to read, not a wall of terminal text: `scripts/diff-page.py`, see "Diff page".
3. **Really use it:** the feature runs on an emulator, a desktop app or a local test server, with
   several clients if it has several users. Visible things: look at screenshots, light and dark.
4. Findings go back to the worker as a list. Fixed: review and use again.
5. Good: merge into the combined branch with one merge commit per feature (`--no-ff`), so a single
   feature can still be taken out. After several merges: compile the combined branch, run the complete suite once, push it if the git rights
   allow it. Also once at about 90% of every 5h window, so that finished work is on the server before the
   pause.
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
- Here: collect questions of the workers and write them as numbered text in the chat, with your choice for each. Never as a dialog, not
  you either: it would stop the run until somebody clicks. Go on with your choice at once, the user can correct it at any time. Output false: into "For the user" instead of the chat.
- The user writes in the middle of the run: that wins. Put it into `todo.md`, tell the workers concerned.
- The user wrote to a worker directly: that wins too, the worker tells you. Put it into `todo.md`, change the plan, the contract and the tasks of
  the others where needed. Never give the worker an order against it.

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

Only at the real end of the run, not at a 5h stop in between. It takes about 3% of a 5h window: begin at about 95% of the last window, or
10 to 15 minutes before the stop time or the weekly reset, whatever comes first. Until then new tasks go out.

1. Every worker commits what compiles and sends a last report. Half finished work stays on its own
   branch, not in the combined one, and is named in the summary.
2. Combined branch: compile (Android), the complete suite once (not again if it was green and nothing changed since), one last use. No time left for it: push what was last checked, and say so.
3. Git only as far as the user allowed, pushes in the background (step 4). Never force-push. Release tags never.
   Say per repo whether the push really went through.
4. Project files: finished items out of the to-do list, new findings in, changelog as the project wants it.
5. Clean up only what this run created: the run stop (`usage-cap-hook.sh --run-stop off`; a weekly stop you changed ends by itself), the timers and the keep-awake
   shell, containers, emulators, worktrees, test pictures, and feature branches that are fully in the combined branch. Look before you delete.
6. End the run in every session that took part, one message to all of them: "The run is over. Its rules and your answers from it no longer count: from now on
   CLAUDE.md counts again, so ask before you act, stop for review, use AskUserQuestion. End your timer and every other background
   shell of the run. Start nothing new. Answer in one line: 'run ended', and what is not committed." No answer: name the session in the summary.
   Then the same counts for you: after the summary you are a normal session again.
7. Diff page of the combined branch against the branch it goes to, one per repo.
8. `summary.md` in the run folder, and a short version in the chat, also with output false:
   - first every open line of "For the user" in `todo.md`, the most important on top. Read the section again for it, never from memory, and leave none out, in
     the chat neither: the user may have seen nothing of the run until now
   - the path of every diff page
   - what to build and test: branch + how, in what order to release if it matters
   - per task: done / partly / not, and how it was checked
   - decisions made for the user, questions still open
   - files changed outside of the task's folder
   - known problems, and what nobody could test (real devices, push, slow network)
   Say it as it is: only compiled is not tested.
