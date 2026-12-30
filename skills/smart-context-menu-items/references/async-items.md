# Async items and submenus

Decide what the user needs to see **before tapping**. Start the request
inside the chosen loader. Capturing an already started future in a callback
fetches too early and can replay the same failure on every retry.

Pass the returned item in `SmartContextMenu.items`. Both examples take
app callbacks. Adapt the records to the app's models and localize the labels.

## Show a count as soon as the item appears

Use `.async()` when the parent menu needs the result. If one request returns
all readers, use that same list for the count and the submenu. Tapping the
loaded item then opens the list immediately.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

SmartContextMenuAsyncItem seenByItem({
  required Future<List<({String id, String name})>> Function() loadReaders,
  required void Function(String id) openProfile,
}) {
  return SmartContextMenuItem.async(
    loading: SmartContextMenuItem.loading(title: 'Seen by'),
    error: SmartContextMenuItem.error(title: 'Could not load readers'),
    asyncItem: () async {
      final readers = await loadReaders();
      if (readers.isEmpty) {
        return SmartContextMenuItem.empty(title: 'No readers yet');
      }
      return SmartContextMenuItem.submenu(
        title: 'Seen by',
        trailing: Text('${readers.length}'),
        children: [
          for (final reader in readers)
            SmartContextMenuItem.simple(
              title: reader.name,
              onTap: () => openProfile(reader.id),
            ),
        ],
      );
    },
  );
}
```

If the service supplies a total separately, show that total and defer the
details to `.asyncSubmenu()` or `.pagingSubmenu()`. A single page's length
can undercount readers. A row cell hides `trailing`, so include the count
in a visible label if the item is inside a row.

## Fetch choices only after the user enters a submenu

Use `.asyncSubmenu()` when the parent already has everything it needs to
display “Move to”. Start the folder request inside `asyncChildren`. Keep the
current folder visible and disable it by ID, even if names repeat.

```dart
import 'package:smart_context_menu/smart_context_menu.dart';

SmartContextMenuAsyncSubmenuItem moveToItem({
  required String currentFolderId,
  required Future<List<({String id, String name})>> Function() loadFolders,
  required Future<void> Function(String id) moveTo,
}) {
  return SmartContextMenuItem.asyncSubmenu(
    title: 'Move to',
    loading: SmartContextMenuItem.loading(title: 'Loading folders'),
    error: SmartContextMenuItem.error(title: 'Could not load folders'),
    empty: SmartContextMenuItem.empty(title: 'No folders'),
    asyncChildren: () async {
      final folders = await loadFolders();
      return [
        for (final folder in folders)
          SmartContextMenuItem.simple(
            title: folder.name,
            isDisabled: folder.id == currentFolderId,
            onTap: () => moveTo(folder.id),
          ),
      ];
    },
  );
}
```

## Distinguish an empty result from a failed request

- For zero readers, `asyncItem` returns one `.empty()` item. For zero folders,
  `asyncChildren` returns an empty list and the submenu shows its `empty` item.
  Both are successful results.
- Let a failed request propagate through the loader's future. On failure or
  timeout, the menu displays the configured `error` item. Tapping it calls the
  loader again. Converting a failure to an empty list would cache an empty
  result and hide the retry action.
- Loading and error items are live regions. Give a custom `child` text or
  a semantic label describing the state. The menu adds a retry hint to
  custom error content when the request can be retried.
- Both constructors accept `timeout` and default to
  `SmartContextMenuDefaults.loadingTimeout` (10 seconds). Keep side effects
  such as moving the file in the selected action's `onTap`.

## Verify request timing

With both items in a test menu, count calls to the two loaders. Use successful,
nonempty responses for this sequence.

| Action | Reader calls so far | Folder calls so far |
| --- | --- | --- |
| Open the menu and wait for the count | 1 | 0 |
| Open Seen by, then go back | 1 | 0 |
| Open Move to, then go back | 1 | 1 |
| Enter Move to again | 1 | 1 |
| Close the entire menu and reopen it | 2 | 1 |
| Enter Move to | 2 | 2 |

Also test a pending request, an empty result and a failure followed by a
successful retry. Verify that tapping the current folder does nothing and
selecting another folder invokes `moveTo` once with its ID.
