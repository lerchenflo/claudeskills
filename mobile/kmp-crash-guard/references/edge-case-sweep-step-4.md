### Edge-case sweep (step 4)
For each screen or flow in scope, ask these questions. Each one maps to a catalog section.

- **Empty:** first launch, empty DB, server returns `[]`, a filter hides everything, a search has
  no hits. Does anything call `first()`, `[0]`, `max()`, `random()` or `reduce`, or compute
  `pageCount - 1`?
- **One element / boundaries:** the last item is deleted, the index equals `size`, a range has
  `from > to`, `coerceIn(min, max)` gets `min > max` (for example when the container is smaller
  than the content).
- **Duplicates:** lists merged from two sources, pagination that overlaps, optimistic insert plus
  a server echo, headers and items sharing one key space, several unsaved items using a
  placeholder id such as 0 or -1, a date or name used as a key.
- **Null from outside:** a JSON field that is nullable in practice but typed non-null, a Room
  single-row query for a row that doesn't exist, Android APIs that return platform types
  (intent extras, `getSystemService`, clipboard, `packageManager`).
- **Bad input:** a number with a comma or spaces, empty text, a huge value that overflows `Int`, a
  date like Feb 30, an unknown enum value from a newer server version.
- **Timing:** a double tap that navigates twice or pops twice, an action after the screen has
  left, a coroutine finishing after the list changed (a stale index), a flow collected while the
  DB is migrating.
- **Lifecycle:** process death with `rememberSaveable` holding a non-saveable or huge object
  (Android only), no app installed to handle an Intent.
- **expect/actual:** read every `actual` side by side with its siblings. Is one of them still a
  `TODO()`? Does one return null where another throws? Does an Android actual read a context
  holder that only the Activity initializes, even though the process can start from a push, an
  alarm or a worker? Does an iOS actual call UIKit off Main?
- **Android versions and permissions:** read `minSdk`/`targetSdk`. For each API newer than
  minSdk, is there a version gate? For each permission-guarded call, is there a check right
  before the call, and is the denied or revoked case handled? Are targetSdk behaviour changes
  (PendingIntent flags, receiver export flags, FGS types, exact alarms) respected?
- **iOS / iPad:** Info.plist has a usage string for every permission-using feature. The share
  sheet and action sheets have a popover anchor (they crash on iPad otherwise). The orientation
  plist matches the code. Layout survives Split View widths. No `keyWindow!!`. Every
  Swift-called API has `@Throws`. Check `TARGETED_DEVICE_FAMILY` to know whether iPad ships at
  all.

