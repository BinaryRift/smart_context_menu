# Check whether the replacement fits

Trace the interaction on each target platform. A file row opened by
touch and a desktop canvas opened at the cursor may share commands
while needing different menus. Keep shared handlers in the app. If
only one surface can migrate, confirm that scope before splitting it.

## MenuAnchor

| Existing behavior | What to check before switching |
| --- | --- |
| A More button opens the menu | Wrap the intended preview target. Use `SmartContextMenuActivationMode.manual` and an attached controller's `open()` from the button. Preserve the button's enabled state and focus node. |
| `MenuController.open(position: ...)` places commands near the pointer | `SmartContextMenuController.open()` takes no coordinates. Right-click opens against the wrapped widget. Try opposite ends of a wide row. Keep the existing menu if the commands must follow the pointer. |
| `SubmenuButton` opens a cascading menu | `SmartContextMenuItem.submenu` shows another level in the same panel. Check whether users need simultaneous panels, hover navigation or arrow keys. |
| Tapping another control dismisses the menu and activates that control | Check `consumeOutsideTap`. The new menu uses a modal route. `barrierDismissible` controls outside dismissal. It doesn't pass the tap to the control below. |
| `onOpen` and `onClose` drive app state | Listen for changes to `controller.isOpen`. Awaiting `open()` resumes after dismissal. Keep selection separate from visibility. |

If placement matters, describe the concrete choice before editing.

> Right-click currently opens the commands beside the pointer. Would
> opening them next to the file row work, or should we keep the current
> menu on desktop?

### Test the whole keyboard path

Focus the trigger and press Enter. Move through enabled commands with
the arrow keys, enter and leave a submenu, select with Enter and reopen
to dismiss with Escape. Check which control receives the next keystroke.

A focusable trigger can open the new menu from the keyboard. Standard
`.simple` items don't provide `MenuItemButton` arrow traversal and
activation. Keep the keyboard menu where that path is required unless
an alternative has been agreed and tested. Preserve app shortcuts and
their permission checks. A displayed shortcut label alone doesn't
register a binding.

### Restore focus after cancellation

If dismissal loses focus and the original menu returned it to the
trigger, keep the button's `FocusNode` alive. Wait for the trigger to
be visible again. For a button with a typed result, run this in the
cancellation branch after the menu closes. Here `page` is the owning
page's `BuildContext` and `focus` is the trigger's node. Use the app's
`package:flutter/material.dart` import.

```dart
await WidgetsBinding.instance.endOfFrame;
if (page.mounted &&
    ModalRoute.of(page)?.isCurrent == true &&
    focus.context != null &&
    focus.canRequestFocus) {
  focus.requestFocus();
}
```

Use this only when the trigger still belongs to the same record and
should regain focus. Skip it when a command opens a dialog or page,
or the app deliberately moved focus elsewhere.

## Custom OverlayEntry

Find who inserts the entry, positions it, handles outside taps and
removes it. Check the original overlay against the root navigator used
by `SmartContextMenu`. In a nested navigator, verify which parts of the
screen should be blocked and which navigator owns the next page.

- A `CompositedTransformFollower` may track a moving target. The new
  menu takes anchor bounds at opening. Test scrolling and resizing if
  the menu must stay attached while the target moves.
- If `entry.markNeedsBuild()` updates a command while open, bind
  `SmartContextMenuItem.listenable` to the same state. Test an update
  before closing. Rebuilding the underlying row alone won't refresh
  the open menu.
- If the overlay contains a live editor or player, identify what needs
  to remain interactive. Separate controls can move above the preview
  with consent. Keep the original surface if editing or playback must
  remain interactive inside the preview.
- When replacing an app-owned entry, retire its insertion, barrier and
  cleanup together for that path. Preserve shared overlay infrastructure
  used elsewhere. Remove an inserted entry once before disposing it.
  Keep app cleanup such as clearing a selection on dismissal. A simple
  item already starts closing the menu by default.

## Third-party menus

Inspect the resolved package version, its app wrapper and the actual
platform branch. Trace one command and one cancellation through the
wrapper. A native desktop menu may depend on system shortcuts or focus
behavior that a Flutter route doesn't reproduce.

Map commands by stable IDs or typed values. Check whether the package
invokes an item handler, returns a result or does both. Preserve each
side effect once. Test dismissing without selecting and opening again
on another record. Check other call sites and platform branches before
removing a shared wrapper or dependency.
