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

## Keep the panel's appearance

For a fill or border, reuse the old decoration in `standardStyle.decoration`
with `SmartContextMenuSurface.standard`. If the app already has a widget
for the panel background or a third-party effect, set the menu style's
`surface` to `SmartContextMenuSurface.custom(builder: ...)` (2.0.0+).
Extract just the visual wrapper. Leave the old overlay, barrier and
gesture handlers out of the builder.

Wrap the supplied `child` once for all menu levels. Use
`details.borderRadius` for clipping and `details.animation` for the
effect and content transitions. Return `null` to use Standard for that
panel when the effect is unavailable.

## Decide which tile actions to include

Check the original tile, open preview and menu commands separately.
Follow the user's requested changes and preserve the remaining behavior
without asking for confirmation. If Favorite worked only on the closed
tile, keep it there. If it was already a menu command, keep it once.
Map an existing whole-preview tap to `onPreviewTap`.

The new preview is a snapshot with a single tap target. Ask only when
the migration leaves a meaningful choice unresolved, such as where to
move a separate preview control. Explain the specific limitation and
offer options that preserve the action.

> The preview currently opens the photo and has a separate Favorite
> button. The snapshot can still open the photo. Should Favorite go
> above the preview or in the action list?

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
