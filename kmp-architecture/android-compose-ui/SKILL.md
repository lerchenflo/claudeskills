---
name: android-compose-ui
description: |
  Compose UI patterns for Android/KMP - stability, recomposition, side effects, lazy lists, animations, previews, accessibility, modifier extensions, and design system composables. Use this skill whenever writing or reviewing composables, optimizing recomposition, adding animations, creating previews, writing custom modifiers, structuring a design system, or making any Compose UI decision beyond the MVI/ViewModel layer. Trigger on phrases like "composable", "recomposition", "LaunchedEffect", "Modifier", "LazyColumn", "preview", "animation", "design system", "stability", "contentDescription", "graphicsLayer", "slot API", or "Compose performance".
---

# Android / KMP Compose UI Patterns

## Recommended Defaults

Recommendations, not rules. What the user or the existing project already chose wins and is not asked again.

- **User is there:** the user decides. Ask about every open choice the task needs, never pick silently and never offer "all defaults" as one click. Recommended option first, marked "(Recommended)", with the reason and when another choice is the better one.
- **User wants it differently:** ask once if they really want it this way and say what it costs. There are good exceptions, so a yes counts and is not questioned again.
- **User is away** (said so, unattended run, subagent): take the recommended one for everything the task needs, and list these choices in the report.

| Need | Recommended |
|---|---|
| UI toolkit | Compose Multiplatform, UI shared by all platforms |
| Design system | Material 3, light and dark theme, colors only from `MaterialTheme.colorScheme` |
| Images | Coil 3 |
| Texts and images in the app | Compose resources (`components-resources`) |
| Tablet / desktop layouts | `material3-adaptive` window size classes |
| Shared components | One `sharedUi/` package; reuse before building a new one |

---

## Core Principle

The UI is dumb. Composables render state and forward user actions — nothing more. All state lives in the ViewModel. All logic lives in the ViewModel, domain, or data layer. Compose code should contain zero business logic, zero data transformation, and minimal side effects.

---

## Examples

Full code examples live in `examples/`. Read the matching file before writing code for that topic:

| Topic | File |
|---|---|
| Stability, `@Stable`, state ownership, `derivedStateOf`, TextField | `examples/stability-and-state.md` |
| Side effects, `DisposableEffect`, `LaunchedEffect` | `examples/side-effects.md` |
| Lazy list keys, low-level animations, deferred state reads | `examples/lazy-layouts-and-animations.md` |
| Modifier extensions, design system, slot APIs | `examples/modifiers-and-design-system.md` |
| Previews, `contentDescription` / accessibility | `examples/previews-and-accessibility.md` |

---

## Rules

### Stability & Recomposition

- Strong skipping mode is enabled by default in modern Compose — no explicit opt-in needed.
- Only annotate a state data class with `@Stable` when it contains fields the compiler considers unstable (`List`, `Map`, `Set`, interfaces, abstract types). All-primitive/`String` state needs no annotation.

### State Ownership

- All application state lives in the ViewModel (`StateFlow` + `collectAsStateWithLifecycle()`). Never `remember` / `rememberSaveable` for application state.
- Only Compose-internal state (`LazyListState`, `ScrollState`, `PagerState`) is held with `remember*`.
- `derivedStateOf` only where Compose-internal state drives a derived value. If the derivation can happen in the ViewModel, it should.

### Side Effects

- Avoid when possible — prefer routing through the ViewModel via an Action.
- When truly necessary (lifecycle APIs with no ViewModel equivalent), extract into a dedicated composable.
- `LaunchedEffect` acceptable when genuinely needed; question ViewModel placement first.
- Do not use custom `CompositionLocal`s.

### Lazy Layouts

- Add `key` to lazy items when an obvious unique identifier exists. Don't force it otherwise.

### Animations

- Never animate in a way that recomposes every frame. Use `graphicsLayer`, offset lambdas, `Canvas`, or `animateFloatAsState` + `graphicsLayer`.
- Pass animated values as lambdas (deferred state reads) so the read happens in layout/draw phase, not composition.

### Modifier Extensions

- Plain `Modifier` extension functions or `Modifier.Node`-based factories. Never `@Composable` modifier extensions.

### Design System & Slot APIs

- Slot APIs (`@Composable` lambda parameters) for design system components with flexible content areas.
- Feature-level composables prefer typed parameters over slots.
- Build the whole app from a small set of shared components (about 10 to 15), with one button component used everywhere instead of plain Material buttons.
- A second screen needs something similar: first move the existing piece to the shared components, then use it in both places. Never build a second version.

### Colors

- Text and icons must be readable on their background in every theme of the app: 4.5:1 for text, 3:1 for large text and icons.
- Always use matching pairs (`primaryContainer` + `onPrimaryContainer`); `contentColorFor(...)` finds the partner of a theme color. Never mix roles of different pairs, never hardcode a color.

### Previews

- Every new composable gets a `@Preview` with realistic state, wrapped in the app theme, not only Screens: private, at the bottom of the same file, one per state worth seeing (normal, loading, error). Add it automatically — never wait to be asked (Screens: see **android-presentation-mvi**).

### Accessibility

- Meaningful `contentDescription` (from string resources) on all interactive/informational elements; `null` on decorative ones.

### TextField

- Text input state lives in the ViewModel; every keystroke dispatches an Action. See **android-presentation-mvi** for the full pattern.

---

## Checklist: Writing a Composable

- [ ] No business logic, no data transformation in the composable
- [ ] State from ViewModel via `collectAsStateWithLifecycle()`
- [ ] `@Stable` only where unstable fields exist
- [ ] Lazy items keyed where a unique id is obvious
- [ ] Animations run below the recomposition layer
- [ ] Preview for every new composable, one per state worth seeing, realistic data, app theme
- [ ] Shared component reused or extended instead of a second version
- [ ] Text and icon colors are a matching pair, readable in every theme
- [ ] `contentDescription` set (resource string or `null`)
