# Preserve a Material menu result

Find the code that consumes the choice. Keep its result type, the
meaning of cancellation and the original handlers. Check both the
item's `onTap` and the caller for side effects before moving either.

## Before

These alternatives use the same file actions. The app supplies localized
labels, permissions and handlers for one file. Use
`package:flutter/material.dart` and the fields and `FileAction` enum
from [FileMenuButton](file_menu_button.dart). Both examples use these
entries in the button's State.

```dart
List<PopupMenuEntry<FileAction>> _entries() => [
  PopupMenuItem(value: FileAction.share, child: Text(widget.shareLabel)),
  PopupMenuItem(
    value: FileAction.rename,
    enabled: widget.canRename,
    child: Text(widget.renameLabel),
  ),
];
```

### A caller awaits showMenu

Here `position` is the app's existing anchor rectangle. The caller
owns dispatch. Keep any confirmation, navigation or analytics there.

```dart
Future<void> _showAt(RelativeRect position) async {
  final result = await showMenu<FileAction>(
    context: context,
    position: position,
    items: _entries(),
  );
  if (!mounted) return;
  if (result == null) {
    widget.onCanceled?.call();
  } else {
    widget.onSelected(result);
  }
}
```

### A PopupMenuButton dispatches callbacks

```dart
@override
Widget build(BuildContext context) {
  return PopupMenuButton<FileAction>(
    tooltip: widget.moreLabel,
    enabled: widget.enabled,
    itemBuilder: (_) => _entries(),
    onSelected: widget.onSelected,
    onCanceled: widget.onCanceled,
  );
}
```

## After

Use [FileMenuButton](file_menu_button.dart) for a More button that can
serve as the new preview and anchor. In a list, key it by file ID and
bind the callbacks to that file. Keep the app's labels and permission
checks. If the original menu must open at the cursor, review placement
before replacing it. The new menu uses the wrapped widget and the root
navigator. Material popups use the nearest navigator by default.

Keep the inner `RepaintBoundary` around this `IconButton`. It isolates
the press repaint so opening from `onPressed` can capture the button
without a `!debugNeedsPaint` assertion.

- For `showMenu<FileAction>`, replace the awaited call with `await _pick()`
  and keep the caller's result handling. Carry over the pending guard
  from `_show`. If cancellation used to do nothing, leave it that way.
- For `PopupMenuButton<FileAction>`, pass the original `onSelected` and
  `onCanceled` to the new button. Its `_show` handles both paths. Keep
  button availability separate from individual item permissions.
  If the original `itemBuilder` checks permissions at opening time,
  ensure the new item list reflects changes before the next opening.

### How the result reaches the caller

1. Manual activation routes every opening through the button. Guard
   the entire wait so a second press cannot start another consumer.
   Reset the choice on each opening. Here `null` means cancellation.
2. Each item uses `closeOnTap: false` to record its value **before**
   calling `close()`. Leave dispatch to the caller. A second
   `Navigator.pop` could close the page.
3. `controller.open()` returns `Future<void>`. Once the menu has closed,
   `_pick` returns the recorded value. The caller checks `mounted` and
   runs one callback. The result arrives after the closing animation,
   which can be later than a Material popup result.

The example always has entries and opens from an attached button.
If all entries can be hidden, disable the trigger or skip opening when
the list is empty. An empty menu or an unattached controller completes
`open()` immediately. Neither counts as a user cancellation.

## Compare the two versions

- Choose Share, reopen and dismiss outside, then reopen and press Back.
  Expect one Share and two cancellations, with no replay of Share.
- On a locked file, tap Rename. The menu should stay open. Try Share
  from that same menu. On a writable file, Rename should run once.
- Press More twice quickly. Check that one choice produces one result.
  Disable the button and verify that neither callback runs.
