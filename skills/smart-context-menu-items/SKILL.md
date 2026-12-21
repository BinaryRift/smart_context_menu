---
name: smart-context-menu-items
description: >-
  Use when building, organizing or fixing menu items in Flutter apps
  using smart_context_menu. Build action rows, compact vertical menus
  or sections with headings, handle swipe back in submenus and RTL
  layouts, load choices on tap, paginate results or update progress
  and toggles in an open menu.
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

Default to a vertical list of ordinary items in the user's order.
For side-by-side actions, put several items in one `.row()`. Suggest
a top row only when the user identifies frequent actions. Preserve
grouping and order for styling-only changes.

For a **compact vertical menu**, stack one `.row(children: [action])`
per action in `items`. Each cell fills the row, so reduce `menuWidth`
to fit the column. The default `SmartContextMenuRowSize.medium` shows
the `leading` icon above its `title`. For a column of icons only,
use `SmartContextMenuRowSize.small` with a `leading` icon and
keep the `title` for screen readers.

Use `.separator()` between groups, `isDisabled` for unavailable actions
and `isDestructive` for destructive styling. Keep confirmation in the app.
See [Actions and rows](references/actions-and-rows.md) for section headings,
compact toolbars, accessible icon cells, drag-to-select and swipe back
in LTR and RTL submenus.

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
