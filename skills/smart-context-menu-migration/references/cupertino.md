# Replace CupertinoContextMenu

Suppose a file tile opens a long-press menu. Details pushes a page.
Delete opens a confirmation dialog only when deletion is allowed.
The app supplies the original `tile`, localized labels, `canDelete` and
the two callbacks bound to this file. Both callbacks use the page's
context. The tile has no interactive preview.

## Before

The original code imports `package:flutter/cupertino.dart`. Each
`Builder` provides a context on the menu route. The helper waits for
that route to finish closing before opening the next page or dialog.

```dart
Future<void> dismissThen(BuildContext menuContext, VoidCallback action) async {
  final route = ModalRoute.of(menuContext)!;
  Navigator.of(menuContext).pop();
  await route.completed;
  if (context.mounted) action();
}

return CupertinoContextMenu(
  actions: [
    Builder(
      builder: (menuContext) => CupertinoContextMenuAction(
        trailingIcon: CupertinoIcons.info,
        onPressed: () => dismissThen(menuContext, showDetails),
        child: Text(detailsLabel),
      ),
    ),
    Builder(
      builder: (menuContext) => CupertinoContextMenuAction(
        isDestructiveAction: true,
        trailingIcon: CupertinoIcons.delete,
        onPressed: canDelete
            ? () => dismissThen(menuContext, confirmDelete)
            : null,
        child: Text(deleteLabel),
      ),
    ),
  ],
  child: tile,
);
```

## After

Keep the Cupertino import and add
`package:smart_context_menu/smart_context_menu.dart`. Copy the inherited
config so the change stays local. This tile keeps long press, outside
dismissal and the original default of no haptic feedback. Here the
page and dialog can open while the menu finishes closing.

```dart
return SmartContextMenu(
  config: SmartContextMenuTheme.of(context).config.copyWith(
    activationMode: SmartContextMenuActivationMode.automatic,
    barrierDismissible: true,
    enableHaptics: false,
  ),
  items: [
    SmartContextMenuItem.simple(
      title: detailsLabel,
      trailing: const Icon(CupertinoIcons.info),
      onTap: () {
        if (context.mounted) showDetails();
      },
    ),
    SmartContextMenuItem.simple(
      title: deleteLabel,
      trailing: const Icon(CupertinoIcons.delete),
      isDestructive: true,
      isDisabled: !canDelete,
      onTap: () {
        if (context.mounted) confirmDelete();
      },
    ),
  ],
  child: tile,
);
```

- Both menus use the root navigator. A simple item starts closing the
  menu before calling `onTap` by default. Remove only the pop that
  dismissed the old menu. Here both items bypass `dismissThen`. Keep
  that helper for any remaining Cupertino callers. An extra pop
  can remove the file list. Keep the dialog's own pop and the original
  navigator for Details.
- The new callbacks can run during the closing animation. If the app
  requires full dismissal first, set `closeOnTap: false`, await
  `close()` on the controller attached to this menu and check the page
  is still mounted before continuing.
- `isDestructive` changes appearance. Keep the permission check and
  confirmation in the app. For an original `isDefaultAction`, preserve
  bold emphasis with the item's `titleStyle` if needed.
- Long-press mode also supports right-click and drag-to-select. Check
  for conflicts with the tile's existing gestures. If the app must
  control the trigger, use `SmartContextMenuActivationMode.manual` and
  call an attached `SmartContextMenuController.open()` from its handler.
- If the app relied on Cupertino's background blur and nearby text
  now shows through the panel, try restoring the blur for this menu.
  With `base = SmartContextMenuTheme.of(context)`, pass
  `style: base.style.copyWith(backgroundBlur: SmartContextMenuBlur.medium)`
  to `SmartContextMenu` alongside `config`. This blurs the
  screen behind the menu. Check the effect before keeping it.

## Verify the route stack

Push the file list from another page. Choose Details and go back once.
The file list should still be there. Tap disabled Delete and check that
the menu stays open. On a writable file, cancel the dialog, then retry
and confirm. Only the last choice should delete the file, exactly once.
