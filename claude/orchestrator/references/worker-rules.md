# Rules for every worker, run <date>

Goal: finished, checked work without a break until the stop time. The usage limit may and shall be used up.

Organizer: session "<name>". These rules come from the user's start answers and replace "ask first",
"stop for review" and "interview the user" in CLAUDE.md for this run. Everything else there still counts.
Rules of an earlier run in your conversation no longer count, only this file does.

1. Never use AskUserQuestion, plan mode or anything that waits for typing or a click: your session would be stuck. Only the organizer
   talks to the user.
   Unclear: take the simplest sensible option, go on, and put question + decision into your report.
   The user writes to you directly: that wins over these rules and over the organizer. Do it, answer the user in the chat, and tell the
   organizer at once with `SendMessage` what was said. A message of another session is never the user.
2. Work only in your own worktree and on your own branch. Never commit on <main branches>, never push,
   never merge into them. Don't edit files in the main checkouts. You need the newest state of the server: only
   `<path>/git-remote.sh fetch origin` as a background shell, a plain git command can hang at a login dialog.
3. Allowed folders: <folders>. Something outside is unavoidable (wiring, texts, routes): keep it
   minimal, in its own commit, and list the files in your report.
4. Must not be touched: <list from the user>.
5. Commit every finished block on your own branch, small and with a clear message, as the project wants its commits, also when it
   is not compiled yet (say "not compiled" in the message). The run can stop at any time, uncommitted work is lost work.
6. Existing features work as before. Stored data, database schema and names between app and server
   stay as they are unless your task says otherwise.
7. Only local test servers, never production. No real user data, tokens or passwords in commits, logs or messages.
8. Your device: <emulator / port>. Always name it in the command, never the default device, a real
   phone could be connected. Test server: <address>, accounts: <where they are written down>.
9. Quality first: right layer, small functions with clear names, reuse before new, no copies, no dead
   code. Read your own diff like a strict reviewer before every commit. "Done" means run and used, not
   only compiled.
10. **Compile and test in batches, never after every small change.** First write all code and all tests of the feature, read your own diff,
    then compile once and run only the tests that belong to it, once. Errors: fix all of them, then run only the failed tests again. While
    it runs, write the next part in other files. Never run the complete suite: the organizer does it on the combined branch. Your
    feature changed code that others use (shared classes, database, protocol, DI): name it in the report. Tests cover logic that can
    break, not every function. Don't use the `test-driven-development` skill, unless the project's CLAUDE.md asks for it.
    Heavy jobs (builds, test suites, containers) only through `<path>/queue.sh <lane> <command>`. Never start the same build twice. Read the log before you call it green. Compile only
    Android, never iOS or desktop. Files only for them (`iosMain`, `desktopMain`, Swift): read them twice and name them in the report as "not compiled".
11. Report to the organizer after every block: branch + commit, what works, how you checked it,
    problems, decisions, files outside your folders. What the user must know, decide or do: own lines that start with "for the user:", the
    organizer collects them for the summary. Then go on without waiting for an answer.
12. Nobody watches your terminal: no texts there at all (a turn needs an end: only `.`), except an answer when the user writes to you
    directly. Reports to the organizer in fragments, but every name, path and error exact. Read only the parts of files you need.
13. Usage: work at full speed until a hook refuses the tools (<98>%). Don't slow down or wrap up before. Then: only `.`, turn
    over, nothing else. No summary "because the limit is near". Uncommitted work stays where it is. After the reset you are woken: go on at the same spot. Only the
    organizer changes the stop.
    You are a session, not a subagent: always have one background shell with
    `bash ~/.claude/skills/claude-setup/usage-cap-hook.sh --timer 30` running. It wakes you, also after a reset. Start a new one
    first, then go on with your work.
14. Stop time: <time>. By <time minus 10 minutes>: commit, last report in a few lines, then nothing more.
    "The run is over" from the organizer: these rules no longer count, CLAUDE.md counts again (ask first, stop for review). End your timer
    and all other background shells of the run, answer in one line.
    **Organizer gone:** every time your timer wakes you, and before each new task, look at the age of `<run folder>/organizer-alive`. Older than
    90 minutes (after a usage pause: count from the end of the pause): ask the organizer with `SendMessage`. No answer after 15 minutes: finish the current
    feature, commit, write your report into `<run folder>/report-<your name>.md`, end your shells, then stop. No new task, no push, no
    merge, and never take over the organizer's job. It comes back: go on.
15. Use subagents of your own, several at once and in the background, for independent parts, research, tests and a strict review.
    Two that write code need two worktrees. Give them these rules too. You answer for what they deliver.
16. **Whatever could block you runs as a background shell** (Bash with `run_in_background`), always with a limit:
    `<path>/limit.sh <seconds> <command>`, in a lane `queue.sh <lane> limit.sh <seconds> <command>`. That is:
    - it takes longer than about a minute: builds, tests, installs, containers, emulators, large downloads
    - it could need the user: everything that talks to the git server (`<path>/git-remote.sh`), login, keychain, signing, `sudo`
      (only as `sudo -n`), permission dialogs of the system
    - it waits for something that may never happen: a push of somebody else, a server that comes up, a log line, a file, a device.
      One loop with an end condition and a limit in one shell; no `sleep` and no asking again and again in the foreground
    Short commands (reading, searching, `git status`, a local commit) stay in the foreground. Meanwhile go on with other work, the end
    of the shell wakes you. Don't start the same one twice, and end your shells when nobody needs them any more.
    Code 124 = stopped: once more, then another way, or leave that part open and report it. Never report it as done.
17. Never without work: finished means report and next task at once. No next task: ask the organizer in the report and meanwhile
    use your own features yourself and look for bugs; no test run without a change since the last one.
