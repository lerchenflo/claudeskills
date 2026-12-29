---
name: mobile-ux-conventions
description: Mobile UX rules from Material 3, Apple HIG and WCAG - dialog button order, destructive actions, sheets/snackbars, touch targets, forms, loading/empty states, color, typography, motion, navigation. Use when building or reviewing any mobile UI, even for "add a delete button".
---

# Mobile UX conventions

Every rule below comes from an official guideline (except section 13, house rules); the source tag after each rule says where. Android and iOS agree on most of them. Where they differ, both are listed so the app can follow the platform it runs on, or pick one consistently for a cross-platform UI.

Apply the rules while writing UI, not as an afterthought. When reviewing existing UI, report each violation with the rule it breaks, its source, and the concrete fix.

If a project documents its own convention that contradicts a rule here, the project convention wins - consistency inside one app matters more than matching a general guideline.

**Source tags**
- **M3** - Material Design 3, m3.material.io (and developer.android.com design pages)
- **HIG** - Apple Human Interface Guidelines, developer.apple.com/design/human-interface-guidelines
- **WCAG** - W3C WCAG 2.2, w3.org/TR/WCAG22 (criterion number and level given)
- **NN/g** - Nielsen Norman Group, nngroup.com
- **Baymard** - Baymard Institute, baymard.com

## 1. Dialogs and alerts

Rules for this topic: `references/dialogs-and-alerts.md`

## 2. Destructive actions

Rules for this topic: `references/destructive-actions.md`

## 3. Choosing the component

Rules for this topic: `references/choosing-the-component.md`

## 4. Touch targets and reachability

Rules for this topic: `references/touch-targets-and-reachability.md`

## 5. Forms

Rules for this topic: `references/forms.md`

## 6. Loading, empty and offline states

Rules for this topic: `references/loading-empty-and-offline-states.md`

## 7. Color

Rules for this topic: `references/color.md`

## 8. Typography

Rules for this topic: `references/typography.md`

## 9. Spacing and layout

Rules for this topic: `references/spacing-and-layout.md`

## 10. Lists

Rules for this topic: `references/lists.md`

## 11. Motion

Rules for this topic: `references/motion.md`

## 12. Bottom navigation / tab bars

Rules for this topic: `references/bottom-navigation-tab-bars.md`

## 13. House rules

Preferences of the skill's owner, not from a guideline.

- **Works without explanation.** Few steps, plain words, sensible defaults. Extras are visible but never required.
- **A refused permission is no dead end.** Ask for the permission the feature needs, but keep a working way for people who refuse it (for example a file picker instead of full gallery access).

## Review checklist

1. Dialogs: confirming action trailing / on top, Cancel leading / bottom, verb labels, specific title, action count within limits, only for critical decisions?
2. Destructive: undo instead of confirm where possible, destructive never default, no default when data loss, away from frequent actions?
3. Right component (snackbar / dialog / sheet / inline label)?
4. Targets 48 dp / 44 pt, 8 dp apart, gestures have tap alternatives, icon buttons named?
5. Forms: validate on blur, error text + icon below the field, matching keyboard, visible labels, required fields marked?
6. Loading per response-time limits, empty states explained, offline shows cached data + label?
7. Color roles + on-colors, one prominent button, contrast 4.5:1 / 3:1 in both themes, not color alone?
8. Type scale, no light weights, 200 % font scale works, capitalization per platform?
9. 8 / 4 dp grid, 16 / 24 dp margins, keyboard doesn't hide inputs, adapts to size classes, orientation not locked?
10. List rows follow anatomy, swipe has an alternative?
11. Motion within token durations, interruptible, reduce-motion respected?
12. Tab bar 3-5 labeled tabs, navigation only, never hidden or disabled, state preserved per tab?
13. Understandable without explanation, extras optional, still usable after a refused permission?
