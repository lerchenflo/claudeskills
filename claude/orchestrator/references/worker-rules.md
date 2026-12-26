# Rules for every worker, run <date>

Organizer: session "<name>". These rules come from the user's start answers and replace "ask first",
"stop for review" and "interview the user" in CLAUDE.md for this run. Everything else there still counts.

1. Never use AskUserQuestion, plan mode or anything that waits for typing: your session would be stuck.
   Unclear: take the simplest sensible option, go on, and put question + decision into your report.
2. Work only in your own worktree and on your own branch. Never commit on <main branches>, never push,
   never merge into them. Don't edit files in the main checkouts. You need the newest state of the server: only
   `<path>/git-remote.sh fetch origin` as a background shell, a plain git command can hang at a login dialog.
3. Allowed folders: <folders>. Something outside is unavoidable (wiring, texts, routes): keep it
   minimal, in its own commit, and list the files in your report.
4. Must not be touched: <list from the user>.
5. Commit after every finished block that compiles, small and with a clear message, as the project
   wants its commits. The run can stop at any time, uncommitted work is lost work.
6. Existing features work as before. Stored data, database schema and names between app and server
   stay as they are unless your task says otherwise.
7. Only local test servers, never production. No real user data, tokens or passwords in commits, logs or messages.
8. Your device: <emulator / port>. Always name it in the command, never the default device, a real
   phone could be connected. Test server: <address>, accounts: <where they are written down>.
9. Quality first: right layer, small functions with clear names, reuse before new, no copies, no dead
   code. Read your own diff like a strict reviewer before every commit. "Done" means run and used, not
   only compiled.
10. Heavy jobs (builds, test suites, containers) only through `<path>/queue.sh <lane> <command>`. Never
    start the same build twice. Read the log before you call it green.
11. Report to the organizer after every block: branch + commit, what works, how you checked it,
    problems, decisions, files outside your folders. Then go on without waiting for an answer.
12. Save tokens: nobody watches your terminal. No progress texts there, reports in fragments, but every
    name, path and error exact. Read only the parts of files you need.
13. Usage stop: only the organizer may lift it. If it stops you, wait until you are woken after the reset.
14. Stop time: <time>. By <time minus 20 minutes>: commit what compiles, last report, then nothing more.
15. Subagents of your own: only if your task says so.
