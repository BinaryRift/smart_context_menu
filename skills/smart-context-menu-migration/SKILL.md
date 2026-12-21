---
name: smart-context-menu-migration
description: >-
  Use when asked to replace an existing Flutter menu such as
  CupertinoContextMenu, showMenu, PopupMenuButton, MenuAnchor, a custom
  OverlayEntry menu or a third-party menu with smart_context_menu.
  Check compatibility and preserve gestures, selection and cancellation.
  Skip version upgrades and edits to existing smart_context_menu menus.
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

For `MenuAnchor`, a custom overlay or a third-party menu, check
[placement, keyboard access and dismissal](references/compatibility.md)
before choosing a replacement. If a required interaction has no
equivalent, keep it working while you agree on an alternative.

## Decide which tile actions to include

Separate the tile's main tap from its other controls and the existing
menu commands. Preserve all actions on the original tile and keep the
existing menu commands by default. Avoid duplicating an action that's
already in the menu.

If the tile or preview has additional controls and the request leaves
their role in the open menu unclear, ask before editing. Name the
actual actions and offer a choice for each.

> Should tapping the preview just open the photo, or should Favorite
> and Download also be available while the menu is open? Each can go
> in the action list or above the preview.

Skip the question when there are no extra controls or the user has
already specified what to do. Flag any behavior you can't preserve
before replacing the menu.

For a `CupertinoContextMenu.builder` with separate tap targets, see
[Migrate an interactive photo preview](references/interactive-preview.md).
It keeps the viewer on the photo and moves a live favorite button
above the snapshot.

## Map the actions

For a long-press menu with manual dismissal, see
[Replace CupertinoContextMenu](references/cupertino.md). The example
keeps page navigation and a guarded delete action.

For `showMenu<T>` or `PopupMenuButton<T>`, see
[Preserve a Material menu result](references/material-results.md).
Use [FileMenuButton](references/file_menu_button.dart) for a complete
example that returns the choice to one caller after dismissal.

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
Test the original tile's controls and each agreed action in the open menu.
Check the callback count and record ID, the visible page and focus after
each exit. Reopen on another record and exercise an unchanged menu if
it shares the original wrapper.

Compare both menus over real screen content. Check whether text behind
the panel competes with command labels and whether disabled actions
remain distinguishable.
