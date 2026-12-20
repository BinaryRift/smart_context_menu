---
name: smart-context-menu-items
description: >-
  Use when building, organizing or fixing actions, rows and submenus in
  Flutter apps using smart_context_menu. Covers extracting a large menu
  into a widget, loading choices on tap, paging through results, and
  updating progress or toggles while the menu stays open.
---

# Smart Context Menu — Items

Find the `SmartContextMenu` for the target widget and follow its `items` back
to the app's data and callbacks. Keep the existing trigger, theme and localized
labels. Build entries with `SmartContextMenuItem` from the public package import.

Keep a few simple actions inline. As the menu grows, name related items
with local variables and extract helpers for groups or live items. If the
menu obscures the screen's layout or appears in several places, consider
a dedicated widget that accepts the original `child`. See
[Organizing menu items](references/organizing-items.md) for a message menu built in stages.

## Choose when to get the data

| What the user needs | How to build it |
| --- | --- |
| Run a command | `.simple(onTap: ...)`. The menu closes by default. |
| Show choices already in memory | `.submenu(children: ...)`. |
| Show a count as soon as the item appears, then open details on tap | `.async(asyncItem: ...)` returning a `.submenu()` with the count and children. |
| Fetch folders only when the user enters “Move to” | `.asyncSubmenu(asyncChildren: ...)`. Call the repository inside the loader. |
| Load results in pages | `.pagingSubmenu(initialMetadata: ..., asyncPagingChildren: ...)`. Put the next request's metadata on the last item of each page. |
| Follow a download, toggle or counter owned by the app | `.listenable(listenable: ..., builder: ...)`. Read the current state inside the builder. |

For a count with details or choices fetched on tap, see
[Async items and submenus](references/async-items.md). The examples cover
when to start the request, how to handle empty results and how to retry.

For page numbers, cursors or paginated rows, see [Paginated submenus](references/pagination.md).
The menu can request another page immediately if the first page fits on screen.

## Choose the layout

For a new menu, default to a vertical list in the order the user gives.
Use `.row()` when the user asks for a row or compact toolbar, or the
supplied design shows one. If the user identifies frequent actions but
leaves the layout open, suggest a top row for those actions. Never infer
frequency from action names. For styling-only changes, keep the existing
layout and order.

Use `.row(children: ...)` to place actions side by side. For a compact vertical
toolbar, stack several rows in `items`, each with one action, such as
`.row(children: [copy])` followed by `.row(children: [share])`. A single cell
fills the row, so reduce `menuWidth` for a narrow column. The default
`SmartContextMenuRowSize.medium` shows the icon above the title. For icons
only, use `SmartContextMenuRowSize.small` with a `leading` icon and keep the
`title` for screen readers.

A row can contain any item except another row. Use `.separator()` between
groups, `isDisabled` for unavailable actions and `isDestructive` for destructive
styling. Keep any confirmation in the app. For guidance on which actions
fit in a row and examples of a mixed menu and a vertical toolbar, see
[Actions and rows](references/actions-and-rows.md).

## Update an action in the open menu

Pass `downloadItem(...)` in the menu's `items`. This example uses a value
listenable for one file. Adapt the builder to the app's existing notifier
and replace the sample labels with the app's strings. The app supplies
`start` and `remove`, publishes state changes and owns the notifier's lifetime.

```dart
import 'package:flutter/foundation.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

enum DownloadPhase { idle, running, failed, done }

SmartContextMenuItem downloadItem({
  required ValueListenable<({DownloadPhase phase, int percent})> download,
  required Future<void> Function() start,
  required Future<void> Function() remove,
}) {
  return SmartContextMenuItem.listenable(
    listenable: download,
    builder: () {
      final (:phase, :percent) = download.value;
      if (phase == DownloadPhase.running) {
        return SmartContextMenuItem.loading(title: 'Downloading $percent%');
      }
      if (phase == DownloadPhase.done) {
        return SmartContextMenuItem.simple(
          title: 'Remove download',
          isDestructive: true,
          closeOnTap: false,
          onTap: remove,
        );
      }
      return SmartContextMenuItem.simple(
        title: phase == DownloadPhase.failed ? 'Retry' : 'Download',
        closeOnTap: false,
        onTap: start,
      );
    },
  );
}
```

Set `closeOnTap: false` on the **returned action** to keep the menu open.
Start work in the callback. The builder may run many times and must only
describe the current item. A parent widget rebuild alone won't update the
open menu.

## Handle loading and retries

- A `.listenable()` builder returns a `.simple()` or a status item
  (`.loading()`, `.error()`, `.empty()`). Status items ignore taps here.
  Return a simple action for an app-managed retry, as above.
- An `.async()` loader can also return `.submenu()`, `.asyncSubmenu()` or
  `.pagingSubmenu()`. For a retryable failure, let the loader throw. The
  menu offers a retry on failure or timeout. Returning `.error()` as a
  successful result displays a passive status.
- Successful loads are cached by item ID until the menu closes. Let the
  package generate IDs unless you need explicit ones. Keep explicit IDs
  unique across the entire menu, including nested levels and row cells.

## Check the result

- Tap Download, publish progress, then completion. Check that the same open
  menu shows Remove download and that a tap during progress never restarts it.
- Publish a failure and tap Retry. Expect one new request. Close the menu
  while the app continues the download and reopen it to see the latest state.
- For async items and submenus, count loader calls on first display, on
  returning from a submenu and after closing and reopening the menu.
