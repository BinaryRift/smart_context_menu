---
name: smart-context-menu-migration
description: >-
  Use when asked to replace an existing Flutter menu such as
  CupertinoContextMenu with smart_context_menu while preserving its
  gestures, actions, dismissal and navigation. Skip package version
  upgrades and changes to a menu already using smart_context_menu.
---

# Smart Context Menu — Migration

Trace one opening of the old menu from trigger to dismissal. Follow the
callbacks into the caller, including any code that runs after an await.
If the wrapper serves several screens, identify which uses should change.

## Before replacing the menu

- **Opening.** Identify the gesture or button, anchor bounds, preview
  content and what a normal tap does. Check keyboard access and where
  focus returns on dismissal.
- **Commands.** Record the order, localized labels, icons, emphasis and
  permission checks. Distinguish a hidden command from a disabled one.
  For each action, identify the target record, confirmation step and
  whether the menu stays open.
- **Exit.** Trace selection and cancellation separately. Which route
  closes, who receives a result and who starts the next action? Keep
  one owner for each side effect.

Flag differences before editing. For example, the new preview is a
snapshot of the wrapped widget. If the original needs live controls,
agree on their placement before removing the old implementation.

## Map the actions

For a long-press menu with manual dismissal, see
[Replace CupertinoContextMenu](references/cupertino.md). The example
keeps page navigation and a guarded delete action.

Import `package:smart_context_menu/smart_context_menu.dart`. Wrap the
original preview target with `SmartContextMenu` and map ordinary actions
to `SmartContextMenuItem.simple`. Keep the app's callbacks bound to the
same record. For example, if the original kept Rename visible while a
file was locked, use the app's `renameLabel`, `isLocked` and `renameFile`
in the `items` list.

```dart
SmartContextMenuItem.simple(
  title: renameLabel,
  isDisabled: isLocked,
  onTap: renameFile,
)
```

Omitting `onTap` alone still lets a tap dismiss the menu. If the old
menu hid Rename instead, keep the condition around the list entry.
Set `closeOnTap: false` for an action that should leave the menu open.

## Check the result

Run the same interactions on both versions. Dismiss without choosing,
try an unavailable command, cancel a confirmation and complete an action.
Check the callback count and record ID, the visible page and focus after
each exit. Reopen on another record and exercise an unchanged menu if
it shares the original wrapper.
