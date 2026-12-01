### 3. Choosing the component
| Situation | Component | Source |
|---|---|---|
| Brief feedback on a user action, at most one action (e.g. "Undo") | Snackbar | M3 snackbar |
| Critical information or a decision that blocks the user | Dialog / alert | M3 dialogs, M3 snackbar |
| A set of choices related to an action the user started | Action sheet / bottom sheet | HIG action sheets |
| A problem the user should know about while still using the app (e.g. offline) | Non-intrusive label / banner with cached data | HIG alerts |

Never put critical information in a snackbar - it disappears. *(M3 snackbar)*

