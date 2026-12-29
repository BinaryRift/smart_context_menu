---
name: smart-context-menu-slivers
description: >-
  Use when adding or fixing widgets above the menu preview in Flutter
  apps using smart_context_menu. Pin a file label picker, scroll a
  caption with a photo, or pin and animate a toolbar that matches the
  menu surface using headerSliversBuilder.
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
- Put `Align(alignment: header.previewAlignment, child: ...)` **inside** the
  sliver to follow the preview's left edge, center or right edge.

## Match the menu surface

Use `SmartContextMenuPanel` by default for toolbars and other floating
panels above the preview. Omit `style` to inherit the open menu's style,
including its Glass fallback or custom builder. Pass an explicit `style`
if the toolbar needs a different surface. Plain text and images can stand
on their own.

Pass `animation: header.animation` to the panel. Glass and Standard animate
the contents and backdrop together. With `SmartContextMenuSurface.custom`
(2.0.0+), each panel calls the builder separately. It receives the header
animation as `details.animation` and controls the fade itself. Returning
`null` selects Standard for that panel alone.

If the panel already fades, set `fadeHeaderSlivers: false` to avoid fading
it twice. This disables the default fade for **all** header slivers. Give
other content such as a caption its own
`FadeTransition(opacity: header.animation, child: ...)`. For a single fade
across the entire header, keep the default and omit the panel's
`animation` argument.

For a pinned toolbar that scales in while the caption scrolls with the
photo, see [Photo toolbar and caption](references/photo-toolbar.md).
It also shows how to open the photo after the preview returns.

## Pin a file label picker

This example uses Material buttons and applies each choice immediately.
Done only closes the menu. Dismissing it another way also keeps the
last choice. If the app requires confirmation, edit a draft and commit
it only on Done.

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
    fadeHeaderSlivers: false,
    headerSliversBuilder: (context, header) {
      final picker = SmartContextMenuPanel(
        animation: header.animation,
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
          child: Align(alignment: header.previewAlignment, child: picker),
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

## Time the header

`header.animation` runs from 0 to 1 as the header appears and back to 0
as it hides. To start later, set the menu's `headerSliversDelay`, for
example `const Duration(milliseconds: 150)`. The delay counts from the
start of opening, so 150 ms is midway through the usual 300 ms opening.

If the content scrolls on opening, the header also waits until the
preview is nearly in place. Both conditions must be met. If the content
is still scrolled when closing starts, the header hides immediately.
Use the supplied animation for those cases instead of a separate timer.

## Check the result

- Compare the panel and menu with the app's own style. Watch the first
  and last frames for a flash of text or a backdrop that appears late.
- Pick a color, switch colors and tap the selected color to clear it.
  Check the mark and the file's state after each tap. Choose again, tap
  Done and reopen. Only that file should have the new label.
- Open near both edges and scroll a tall preview. Check that the picker
  follows the preview's alignment, stays reachable and leaves room for
  the actions. Try a narrow screen and a longer translation of Done.
- Drag from a color onto an action and release. Neither should fire.
  Tap empty space beside the picker. It should dismiss the menu only
  when `barrierDismissible` is true.
