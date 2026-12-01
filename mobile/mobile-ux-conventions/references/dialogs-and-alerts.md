### 1. Dialogs and alerts
**Button order: confirming action on the trailing (right) side, dismissive action to its left.** Users finish reading on the right, and on a phone held in the right hand the right side is nearest the thumb. M3: buttons sit at the trailing edge, confirming action closest to the edge - "Don't place dismissive actions to the right of confirming actions". HIG: default button on the trailing side, Cancel on the leading side. Keep the order identical in every dialog; flipping it causes mis-taps from muscle memory. *(M3 dialogs, HIG alerts)*

**Stacked buttons: confirming action on top, Cancel at the bottom.** Use stacking when labels don't fit side by side. *(M3 dialogs, HIG alerts)*

**Number of actions.** M3: at most two actions; a dialog with a single action must be a plain acknowledgement. HIG alerts allow up to three buttons. For more choices use an action sheet / bottom sheet (HIG action sheets: at most 4 buttons including Cancel; destructive choice at the top, Cancel at the bottom). *(M3 dialogs, HIG alerts, HIG action sheets)*

**Label buttons with what happens.** Avoid "OK" unless the alert is purely informational, avoid "Yes" / "No"; use the action verb ("Delete", "Send"). Title the dismiss button "Cancel". *(HIG alerts)*

**Specific title and body.** No generic titles like "Error" or "Warning"; keep titles to two lines or fewer; add body text only if it adds information the title doesn't. *(HIG alerts)*

**Use dialogs only for critical, blocking decisions.** Don't show alerts at app launch, and don't use an alert just to inform - use a snackbar, banner or inline text instead. *(M3 dialogs, HIG alerts)*

**Don't stack modals.** Only full-screen dialogs may have another dialog on top. *(M3 dialogs)*

