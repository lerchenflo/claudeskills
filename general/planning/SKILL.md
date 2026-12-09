---
name: planning
description: Plan anything with the user through a thorough interview before work starts - first ask what is unclear, then analyze the existing code (reuse, duplicates, long-term effects, compatibility, security), then ask every remaining big and small question and design decision, then write docs/<featuretitle>-plan.md built on existing code. Use whenever the user wants to plan something ("let's plan", "make a plan", "how should we build/structure X", "what's the best way to add X"), whenever plan mode is on, and on your own before any bigger work - new feature, refactor, migration, schema or API change, multi-file or client+server change - even when the user did not say "plan". Also for plans without code (study plan, document, trip).
---

# Planning

Goal: a plan that is right at the first shot. The user would rather answer too many questions
than get a plan built on guesses, so when in doubt, ask. Wrong assumptions found during
implementation cost far more than one more question now.

## When to run

- The user asks for a plan, or plan mode is on.
- On your own before bigger work: a new feature, refactor, migration, data model / API change,
  work across several files or across client and server. Say in one line that you plan first
  ("Bigger change - planning first"), then start.
- Skip for small, fully clear edits (typo, one-line fix, a rename the user spelled out).

## Phase 0 - Set up

- Pick a short title and its kebab-case form `<featuretitle>`. The plan file is
  `docs/<featuretitle>-plan.md` in the project root (create `docs/` if missing).
- If the file already exists, read it and continue from there: decisions in it are settled,
  do not ask them again.
- Read the project CLAUDE.md, project skills and other `docs/*-plan.md` that touch the same area:
  they hold architecture rules and earlier decisions.

## Phase 1 - First interview, before reading code

Ask what only the user knows, before analysing anything. Intent cannot be read from code, and
knowing it first keeps the analysis on target.

- Goal and the problem behind it; who uses it; what the user sees and does.
- Scope and non-goals: what is explicitly not part of this.
- Constraints: platforms, deadline, behaviour that must not change, budget.
- What "done" looks like.
- Ideas or preferences the user already has.

Ask only what the request does not already answer. Facts you can check in the code are not
questions for this phase.

## Phase 2 - Analyse

Check facts instead of asking about them. For a code plan:

1. **Existing code first.** Search for code that already does the job or part of it: domain
   words and synonyms, similar features, helpers / utils / extensions, base classes, shared UI
   components, existing endpoints, repository queries, shared modules (`core/`, `util/`,
   `common/`, design system). Note each candidate as `path:line` and what it covers.
2. **Duplicates.** Find logic that already exists twice or more near the change. The plan should
   merge it into one reusable piece instead of adding another copy.
3. **Conventions.** Architecture, layers, naming, module placement from CLAUDE.md and project
   skills. The plan follows them.
4. **Touchpoints.** Every file, module, API, DB collection, setting and other repo the change
   touches; grep the callers of every function that would change.
5. **Long term.** How will this area grow? Which future features will likely need the same thing
   (other screens, other entity types, client and server)? Where does a generic, reusable function
   or component pay off, and where would it be over-engineering? Which choices are hard to change
   later (data format, API fields, DB schema, public names)?
6. **Compatibility and migration.** Released app versions still in use, existing DB data,
   API contracts, the other repo (client / server), stored files and settings.
7. **Security and privacy.** New endpoints, data flows and permissions: who may read or change
   what. Apply the rules of the `security-review` / `spring-endpoint-security-check` skills
   (caller identity only from a verified token, no cross-user access, comments are not evidence).

For a plan without code, do the same with the material that exists: notes, files, earlier
plans, what can be reused, what will likely come next.

## Phase 3 - Second interview: decisions

Start with a short summary of the findings: what exists, what can be reused, duplicates found,
risks. The user may not know these, and they change the answers.

Then ask every open point, big and small, in as many rounds as needed:

- **Design decisions**: 2-3 concrete options taken from the analysis, each with its effect on
  long-term growth, reuse and effort; recommended option first, with the reason.
- **Reuse**: use existing `X` as is / extend `X` / new generic piece / new specific piece.
- **Duplicates**: merge them now, or leave them for later.
- **Migration**: always ask whether existing data or old released versions must be migrated or
  supported, or whether migration may be skipped (no real users yet, data may be reset, forced
  update). Never decide this alone.
- **Compatibility**: must API changes stay backward compatible; what old clients will see.
- **Security**: who may do what, edge cases (blocked user, removed member, expired token).
- **Edge cases and errors**: empty, offline, concurrency, limits, failures halfway.
- **Naming, placement, UI text** where it matters.
- **Things the user may not be aware of**: hidden coupling, side effects on other features,
  performance, cost, maintenance burden.
- **Done criteria and verification**: what proves it works (tests, manual check, on device).

If an answer raises new questions, ask them too. Do not stop early to save questions. Do not
re-ask anything already decided (plan file, CLAUDE.md, earlier in the conversation).

How to ask: with the AskUserQuestion tool (max 4 questions per call, 2-4 options each,
recommended option first with "(Recommended)"), each question understandable on its own.

## Phase 4 - Write the plan

Write `docs/<featuretitle>-plan.md` in the project's documentation language (default English):

```markdown
# <Title> - Plan
Status: draft · Date: YYYY-MM-DD

## Goal
## Scope / non-goals
## Decisions
| # | Question | Decision | Why | Date |
## Reuse
- Existing code used: `path:line` - how
- Duplicates merged: ...
- New reusable pieces: what, where they live, which later uses they serve
## Design
Data model, API fields, flow. A diagram only if it helps.
## Compatibility + migration
## Security + privacy
## Steps
1. <what> - files (max 5) - how to check - risk - rollback
## Done criteria + verification
## Open points
(empty before approval)
```

Rules for the content:

- Build on existing code wherever it fits; every new function says whether it is meant for reuse
  and where it lives.
- Every step is small enough to review (max 5 changed files), compiles or checks on its own and
  ends with a review point.
- Nothing in the plan rests on a guess: an unverified fact goes to "Open points" and back to the
  user.

## Phase 5 - Approval and follow-up

- Show a short summary (key decisions, reused code, number of steps) and the file path, then ask
  for approval ("Approve plan" / "Change something"). In plan mode, present the plan with
  ExitPlanMode.
- Start implementing only after approval. Set `Status: approved`, then `in progress`, tick steps
  as they are done, `done` at the end.
- A new decision during implementation: ask, then add it to the Decisions table.
