---
name: kmp-crash-guard
description: Find runtime crashes the Kotlin compiler misses in KMP/Compose/Android/iOS code (lazy keys, !!, casts, empty collections, parsing, coroutines, Room, permissions, API levels, iPad) and rank them with fixes; edits only after OK. Use for crash checks, "can this crash", pre-release passes.
---

# KMP / Compose crash guard

Compile-clean Kotlin still crashes in production. The compiler can't see that a server sent two
rows with the same id, that a list was empty on first launch, or that a user typed "12,5" into a
number field. This skill finds those places, proves that each one is reachable, and reports them
ranked, with the input that triggers the crash.

The scan script only finds candidates. The real work is **deciding which ones can actually
happen**, which means tracing where the value comes from. A report that lists 40 `!!` without
tracing any of them is noise, and the user will stop reading it. Five proven crashes, each with a
concrete trigger, is much more useful.

## Workflow

1. **Scope.** Take whatever the user named: a file, a feature, a diff (`git diff main...HEAD`) or
   the whole repo. With no scope, scan the whole repo but trace the UI and data layers first,
   since that's where crashes reach users.
2. **Collect candidates** by running the bundled scanner from the project root:
   ```bash
   bash ~/.claude/skills/kmp-crash-guard/scripts/scan.sh [path ...]
   ```
   It prints grep hits grouped by category and skips `build/`, generated code and test sources.
   It's a fast first pass, not the whole search. Some categories can't be grepped (see step 4).
3. **Triage each hit** with `references/crash-catalog.md` (common code) and
   `references/platform-crashes.md` (expect/actual, Android, iOS/iPad), which gives the exact exception, what
   triggers it and the fix for each pattern. Read the catalog section for a category before
   judging hits in it, because many cases look safe and aren't. For example, `items(key = { it.id })`
   looks fine until you notice that the list is `local + remote`.
4. **Hunt what grep can't see.** Read the scoped screens and ViewModels and go through the
   edge-case sweep below. Most of the worst crashes (merged lists, empty first launch, double
   taps) only show up when you read the code.
5. **Prove reachability.** For every surviving candidate, trace where the value comes from (server
   JSON, DB row, user input, nav argument, platform API) and write down the concrete trigger,
   e.g. "the server returns an event with `shift = null`" or "the user deletes the last entry and
   then presses back". If you can show the value is guaranteed, drop the candidate or list it
   under *Checked, safe*. If you can't decide, mark it **Possible** and say what would settle it.
6. **Report** in the format below, then ask whether to fix. Don't edit code before the user
   agrees. Crash fixes change behaviour (what shows up instead of the crash), and that is the
   user's decision.
7. **When fixing:** apply the smallest fix that keeps the intended behaviour, and match the local
   error-handling style (the existing Result/snackbar/log helper) instead of adding a new one.
   Compile after the edits. Say which fixes are only compile-checked and not runtime-tested.

## Edge-case sweep (step 4)

Read before step 4: `references/edge-case-sweep-step-4.md`

## Severity

- **Crash-likely:** reachable by normal use or ordinary data (empty list, second tap, common
  server shape). Fix before release.
- **Crash-possible:** needs unusual but real data or timing (server bug, a race, a rare
  locale). Worth hardening.
- **Hardening:** crashing is currently impossible, but only because of an assumption made
  somewhere else. Mention it briefly and don't pad the report with these.

## Output format

```
## Crash guard: <scope>

| # | Severity | Platform | Where | Exception | Trigger (concrete) | Fix |
|---|----------|----------|-------|-----------|--------------------|-----|
| 1 | Crash-likely | all | `path/File.kt:123` | IllegalArgumentException: Key "5" was already used | Server returns the same event in "mine" and "all", and the lists are concatenated | `distinctBy { it.id }` before `items`, or prefix the keys per section |

### Details
<only for findings whose fix or trigger needs more than one table row: short code snippet of the fix>

### Checked, safe
<one line each: pattern + why it can't crash (e.g. "`EventsScreen.kt:206` key = id - ids are the Room primary key, single source")>

### Not covered
<anything you could not verify: e.g. server contract unknown, iOS code not in scope>
```

Rank by severity first, then by how easy the trigger is. Keep *Checked, safe* short. It's there
so the user knows those spots were looked at, not to fill space.

End with one question asking whether to apply the fixes, and name which findings you would fix.

## References

| When | Read |
|---|---|
| Triage common-code categories (scanner sections 1-16), or before calling a candidate safe | `references/crash-catalog.md` |
| expect/actual, Android permissions / API level / targetSdk, iOS and iPad, manifest and plist checks (scanner sections 17-20). **Read this whenever the project has `androidMain`/`iosMain` or an `iosApp`** | `references/platform-crashes.md` |
| Candidate search | `scripts/scan.sh` (run it; read it only to extend the patterns) |
