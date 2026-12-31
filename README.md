# claudeskills

Claude Code skills, shared publicly. The owner uses this repo to keep the skills on all devices
(desktop and laptop) in sync, and anyone is welcome to use them.

> **Disclaimer: these are my personal preferences.** The skills, and above all `claude-setup`,
> reflect how I (lerchenflo) like to work: short token-saving English replies, `opus` with
> `xhigh` effort, no Claude attribution in commits, usage-limit stops, laptop build rules. They are
> shared as they are, without warranty. Read a skill before you install it, and adapt or skip
> whatever does not fit you.

## First launch: run `claude-setup` (required)

**After cloning, start Claude Code and run `/claude-setup` first, before you use any other skill.**
The repo is built around it: it installs the skills into `~/.claude/skills/`, sets the skill
update mode and writes the global rules the skills rely on. It shows a to-do list first and asks
before it changes your configuration. It:

- shows which skills version (commit) the device runs and the latest one on GitHub, and updates
  itself first if GitHub is newer;
- on the first setup, asks once at which percentage of the 5-hour usage limit Claude should
  stop on its own. Claude never ignores this stop by itself: before a long-running task (night,
  unattended or autonomous work) it asks whether the stop should be ignored;
- starts with a to-do list of every step and works through it;
- sets up Claude Code (global `CLAUDE.md`, status line, model, effort); it installs no plugins;
- installs all skills from this repo into `~/.claude/skills/` and asks how this device gets skill
  updates: review first (default), auto-install, or off.

macOS, Linux and Windows (Git Bash):

```bash
git clone https://github.com/lerchenflo/claudeskills.git ~/.claude/skills-repo
mkdir -p ~/.claude/skills
cp -R ~/.claude/skills-repo/claude/claude-setup ~/.claude/skills/
```

Then start Claude Code and run `/claude-setup`.

`claude-setup` applies the owner's personal preferences. If you only want some skills, copy them
as described below instead. If you use it with a fork, set `CLAUDE_SKILLS_REPO_URL` to your fork.

## Using single skills

Skills are grouped into folders here, but Claude Code expects them flat. Copy a skill folder
(`<group>/<skill>/`) to `~/.claude/skills/<skill>/` to use it everywhere, or to
`<project>/.claude/skills/<skill>/` to use it in one project.

## How the sync works

- `claude-setup` asks for an update mode and, unless you pick "off", installs a `SessionStart`
  hook that runs `claude/claude-setup/update-skills.sh --mode review|auto`. At most every 6 hours
  it pulls this repo into `~/.claude/skills-repo` and compares it with the installed skills.
  - **review** (default): the hook only lists the new, changed and removed skills. Nothing is
    installed until you agree; Claude shows you the diff first.
  - **auto**: the hook installs new and changed skills into `~/.claude/skills/` on its own.
  - **off**: no hook; skills change only when you run `claude-setup` again.
- The hook prints facts only (what changed), never instructions to Claude. What Claude does with
  them is written in your own global `CLAUDE.md`.
- A local skill is only replaced when it still equals the last synced version. Local edits are
  never overwritten; the hook reports them as conflicts and Claude merges both versions.
- When Claude changes a skill on a device, it copies the skill into its group folder here,
  commits and pushes, so the other devices get it on their next check.
- Project-specific skills (named after or only useful for one project) do not belong here. They
  live in that project's `.claude/skills/`.

## Skills

### claude - Claude Code itself

| Skill | What it does |
|-------|--------------|
| `claude-setup` | Sets up Claude Code on a device with the owner's preferences: global `CLAUDE.md`, status line (context, 5h and weekly limits), model, effort and skill sync with GitHub. Works from a to-do list, asks before it overrides an existing global `CLAUDE.md`, and lets you pick the skill update mode (review first, auto-install or off). Run it first on every new device. |
| `orchestrator` | Turns one session into the organizer of a long run (for example over night) with subagents and only those running sessions you pick: first asks you to turn on Remote Control and waits for it, asks a few start questions (tasks, workers, usage limits, what must not be touched, stop time, git rights, what to do when work runs out, away or here, output during the run on or off), starts only when the user types START THIS RUN, lets all of them work at the same time up to 98% of the usage limits and go on by itself after the reset, never hangs at a login dialog, compiles only one platform, keeps the device awake, hands out tasks, reviews every diff, has features really used, merges into one combined branch and writes a summary. |

### general

| Skill | What it does |
|-------|--------------|
| `summarize-and-generate-questions` | Sets up a course folder (extracts every file, interviews you about the exam scope, writes CLAUDE.md, open-question and to-verify lists, never assumes: needs two sources or asks), summarizes it with loud alarm boxes for missing content, and turns it into applied exam questions, a practice test or a learning page (summary + quiz). Every explanation says why each wrong answer is wrong; details live in `references/` so the main SKILL.md stays short. Built and calibrated for the course *Strukturierter Einstieg in die Programmierung*; it works for other courses, but its question style and folder layout target that course. |
| `domain-model-extractor` | Extracts the domain model of a project in any language (classes, embedded types, enums, relations) into one interactive HTML page: draggable diagram with click and hover highlighting, inspector, 3D view and overview list, in the same UI for every project. |
| `planning` | Plans anything with you before work starts: interviews you first, then analyzes the code (existing code to reuse, duplicates, long-term effects, compatibility, migration, security), asks every remaining big and small question and design decision, and writes `docs/<featuretitle>-plan.md` built on existing code. Runs when you ask for a plan, in plan mode and before bigger work. |
| `security-review` | Systematic security code review (injection, XSS, authentication, authorization, cryptography): reports every finding ranked by confidence, drops nothing, and always flags comments that justify an exception ("we need this open", suppression markers). |
| `test-driven-development` | Test-first workflow for features and bug fixes: write a failing test, then the code. Only used in projects whose `CLAUDE.md` asks for it, or when you ask. |
| `vori-translator` | Translates and reviews Vorarlbergerisch (Vori dialect) string resources (`values-de-rAT/strings.xml`, website texts): fills missing keys, fixes typos, Standard-German leftovers and broken placeholders. Project-specific names and jokes go into a project add-on skill (`<project>-vori`). |
| `product-finder` | Finds a product as cheaply as possible, used or new: asks for the exact product and max price, searches willhaben, Kleinanzeigen, ricardo, tutti and eBay in parallel tabs of your own browser (Safari, via AppleScript; Chrome can be added), filters by spec, price and distance, checks the best listings and writes an HTML report with links to the Desktop. Stops at CAPTCHAs, never logs in or buys. |
| `screen-mockups` | Builds HTML mockups of an existing screen (Android, iOS, desktop or web): the current screen from a screenshot you give or one it captures itself (emulator, simulator, window, page), then 3-4 clearly different variants in the platform's design system and the app's own theme, all in one row that never wraps, opened in the browser. |

### kmp-architecture - Kotlin Multiplatform / Compose app architecture

Based on skills by Philipp Lackner, changed a bit.

Every skill here starts with a short "Recommended Defaults" table (for example Room for the database).
Claude suggests these first and asks you about each one; your own choice or an existing project always wins.
Only when you are away it takes the defaults by itself and lists them in its report.

| Skill | What it does |
|-------|--------------|
| `android-project-init` | Wizard that bootstraps a fresh KMP / Compose Multiplatform project: dependencies, modules, navigation, networking, database, preferences, DI, error handling. Interviews you about every decision; only when you are away it takes the recommended defaults. |
| `android-module-structure` | Module layout, dependency rules and package organization: decides where new code lives. |
| `android-dependency-setup` | Version catalog (`libs.versions.toml`), KSP wiring and dependency bundles. |
| `android-presentation-mvi` | MVI presentation layer: State, Action, Event, ViewModel, Root/Screen composable split, UiText, SavedStateHandle. |
| `android-compose-ui` | Compose UI patterns: stability, recomposition, side effects, lazy lists, animations, previews, accessibility, design system. |
| `android-navigation` | Type-safe Navigation 3 for KMP: Route sealed interface, NavDisplay, NavBackStack, Navigator, nested backstacks. |
| `android-data-layer` | Data sources, repositories, DTOs, mappers, Room, Ktor HttpClient, token storage and offline-first. |
| `android-di-koin` | Koin modules per layer, ViewModel injection and `koinViewModel()`. |
| `android-error-handling` | Typed `Result<T, E>` wrapper, `DataError`, `EmptyResult` and helpers (`map`, `onSuccess`, `onFailure`). |
| `android-testing` | ViewModel and Compose UI tests with kotlin.test, Turbine, AssertK and fakes. Only used when tests are asked for. |

### android - Android tooling, migrations and Play Store

| Skill | What it does |
|-------|--------------|
| `agp-9-upgrade` | Migrates an Android project (not KMP) to Android Gradle Plugin 9. |
| `android-cli` | Installs and uses the `android` CLI: create projects, run apps, manage emulators and SDK components, look up docs. |
| `android-profiler` | Records and analyzes Perfetto traces, heap dumps and method recordings for jank, memory leaks and slow startup. |
| `appfunctions` | Exposes app workflows as AppFunctions so AI agents and system shortcuts can run them without opening the app. |
| `edge-to-edge` | Migrates a Compose app to edge-to-edge and fixes insets, IME and system bar problems. |
| `migrate-xml-views-to-jetpack-compose` | Step-by-step migration of an XML View to Jetpack Compose. |
| `navigation-3` | Installs or migrates to Jetpack Navigation 3: deep links, multiple backstacks, scenes, conditional navigation, results. |
| `play-billing-library-version-upgrade` | Upgrades the Google Play Billing Library to the latest stable version. |
| `play-policy-insights` | Audits an Android app against Google Play policies (permissions, accounts, data safety) and writes a compliance report. |
| `r8-analyzer` | Finds redundant or too broad R8 / ProGuard keep rules to make the app smaller. |
| `restore-credentials` | Implements Restore Credentials (`androidx.credentials`) for silent sign-in after a device restore. |

### mobile - cross-platform mobile apps

| Skill | What it does |
|-------|--------------|
| `flow-stability` | Traces one flow end-to-end across a KMP client and its Spring Boot backend and reports where it can crash, race, get stuck on a loading state or drift out of sync. Findings table, no code edits. A project can add its own add-on skill with hop maps and known gaps. |
| `kmp-crash-guard` | Hunts runtime crashes the compiler misses in KMP, Compose, Android and iOS code (duplicate lazy keys, `!!`, unsafe casts, platform-only crashes) and ranks them with fixes. |
| `mobile-ux-conventions` | Mobile UX rules from Material 3, Apple HIG and WCAG: dialog button order, destructive actions, touch targets, forms, loading and empty states, color, typography, motion. |
| `store-image-generator` | Captures emulator screens and builds App Store / Play Store screenshots with captions, store icons and the Play Store feature graphic. |

### spring-boot - Kotlin + Spring Boot + MongoDB backends

| Skill | What it does |
|-------|--------------|
| `spring-boot-project-init` | Wizard that adds a web server, JWT auth (register, login, refresh, logout) and a STOMP WebSocket to a fresh start.spring.io project. |
| `spring-boot-architecture` | House architecture: feature packages with Controller / Service / LookupService, one repository package, `core/` and `util/`. |
| `spring-delta-sync-endpoint` | Adds `/x/sync` delta-sync endpoints (timestamp diff or version watermark) with soft deletes for offline clients. |
| `spring-realtime-push` | Realtime updates and push notifications: WebSocket first, FCM and APNs fallback through one NotificationService. |
| `spring-endpoint-security-check` | Audits REST endpoints for missing auth, IDOR, input validation, injection, rate limiting and secret exposure; lists every finding and every opening that only a comment justifies. |

## Contributing

Anyone may open issues and pull requests, also with the help of an AI agent: new skills,
improvements, or fixes for anything that is broken. Only the owner (@lerchenflo) merges; nobody else gets write access.

Forks are welcome, but they are meant to be merged back: open a pull request against this repo
so that all users profit from the changes.

A pull request is only merged when it explains itself:

- The commit messages and the pull request description say what was broken (or missing) and what
  was changed to fix it.
- If the change affects how something is used (a new skill, a new requirement, a changed
  command), the README is updated in the same pull request.

Rules for skills and scripts:

- One skill per folder: `<group>/<skill>/SKILL.md` with `name` and `description` frontmatter.
  Add every new skill to the list above.
- No project-specific skills, no secrets, tokens or personal data.
- Scripts must run on macOS, Linux and Windows (Git Bash). Line endings stay LF
  (`.gitattributes` enforces this).
- Skills that come from third parties keep their original license file.

## License

The owner's own skills and scripts are under the MIT License (`LICENSE`). Skills from third parties
keep their own license, which lies in their folder:

- `android/*`: Google's official Android skills ([android/skills](https://github.com/android/skills)), Apache License 2.0 (`LICENSE.txt`).
- `kmp-architecture/*`: based on skills by Philipp Lackner; his terms apply.

## Credits

Some skills are sourced from Philipp Lackner and changed a bit (the `kmp-architecture` group).
