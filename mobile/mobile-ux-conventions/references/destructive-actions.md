### 2. Destructive actions
**Prefer undo over confirmation.** "Avoid displaying alerts for common, undoable actions, even when they're destructive." Perform the action and offer "Undo" in a snackbar. Confirmation dialogs shown for routine actions get clicked through automatically and stop protecting anyone. *(HIG alerts, M3 snackbar, NN/g confirmation-dialog)*

**Confirm only irreversible, consequential actions** - permanent deletion, sending to other people, payment.

**A destructive button is never the primary/default button**, "even if that action is the most likely choice". *(HIG buttons)*

**Don't make Cancel the default either.** When you want people to actually read an alert about possible data loss, make no button the default. *(HIG alerts)*

**Destructive styling (red) marks an action the person did not deliberately choose.** If the user tapped "Delete" themselves, the confirming "Delete" in the alert does not need the destructive style. *(HIG alerts)*

**Keep consequential options away from frequent ones** - don't place "Delete" right next to "Save". *(NN/g proximity-consequential-options)*

