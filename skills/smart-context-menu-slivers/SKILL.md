---
name: smart-context-menu-slivers
description: >-
  Use when adding or fixing widgets above the menu preview in Flutter
  apps using smart_context_menu. Pin a file label picker, scroll a
  caption with a photo, or keep a toolbar visible while the menu scrolls
  using headerSliversBuilder.
---

# Smart Context Menu — Slivers

Find the `SmartContextMenu` that previews the file or photo. Add
`headerSliversBuilder` there. Keep the existing `child`, actions, config
and opening gestures. The preview is a snapshot of `child`. Put live
controls above it in the header. For a row of commands **inside** the
menu, use `SmartContextMenuItem.row` in `items`.

## Choose what stays visible

Return a list of slivers in display order. The menu already provides
the scroll view, horizontal padding and movement during a drag.

- Wrap an ordinary widget in `SliverToBoxAdapter` to let it scroll away
  with the preview. It may already be offscreen when a tall preview opens.
- Return a `PinnedHeaderSliver` directly in the list to keep a control
  visible below the status bar. Keep it compact. The preview and actions
  can scroll underneath it.
- Put `Align(alignment: header.alignment, child: ...)` **inside** the
  sliver to follow the preview's left edge, center or right edge.

For a toolbar that stays visible while a caption scrolls with the photo,
see [Photo toolbar and caption](references/photo-toolbar.md). It also
shows how to open the photo from the preview after the menu closes.

## Pin a file label picker

This Material example applies each choice immediately. Done only closes
the menu. Dismissing it another way also keeps the last choice. If the
app requires confirmation, edit a draft and commit it only on Done.

The app supplies the file widget, its nonempty action list, colors and
localized names, and the localized Done label. Bind `selectedId` to the
current file's state and have `select` update it. Keep the listenable
alive while the menu is open. The header builds on the menu route, so
listen there for changes. Rebuilding the file row alone won't refresh it.

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

Widget fileMenu({
  required Widget child,
  required List<SmartContextMenuItem> items,
  required List<({String id, String name, Color color})> labels,
  required ValueListenable<String?> selectedId,
  required ValueChanged<String?> select,
  required String doneLabel,
}) {
  return SmartContextMenu(
    items: items,
    headerSliversBuilder: (context, header) {
      final picker = Material(
        borderRadius: BorderRadius.circular(16),
        child: ValueListenableBuilder<String?>(
          valueListenable: selectedId,
          builder: (context, current, _) => Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final label in labels)
                IconButton(
                  tooltip: label.name,
                  isSelected: current == label.id,
                  icon: Icon(
                    current == label.id ? Icons.check_circle : Icons.circle,
                    color: label.color,
                  ),
                  onPressed: () =>
                      select(current == label.id ? null : label.id),
                ),
              TextButton(
                onPressed: () async {
                  await header.close();
                },
                child: Text(doneLabel),
              ),
            ],
          ),
        ),
      );
      return [
        PinnedHeaderSliver(
          child: Align(alignment: header.alignment, child: picker),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
      ];
    },
    child: child,
  );
}
```

A tap on a header control leaves the menu open unless its handler closes
it. `await header.close()` resumes **75% through** the closing animation.
For a tap on the whole preview that should open a file after the preview
returns to its place, use the menu's `onPreviewTap`.

## Check the result

- Pick a color, switch colors and tap the selected color to clear it.
  Check the mark and the file's state after each tap. Choose again, tap
  Done and reopen. Only that file should have the new label.
- Open near both edges and scroll a tall preview. Check that the picker
  follows the preview's alignment, stays reachable and leaves room for
  the actions. Try a narrow screen and a longer translation of Done.
- Drag from a color onto an action and release. Neither should fire.
  Tap empty space beside the picker. It should dismiss the menu only
  when `barrierDismissible` is true.
