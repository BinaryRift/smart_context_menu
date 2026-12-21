# Paginated submenus

Use `SmartContextMenuItem.pagingSubmenu` when the service returns a list in
pages. Opening the submenu starts the first request with `initialMetadata`.
Return only the new items from `asyncPagingChildren`. The menu appends them
and requests the next page when it builds the loading row at the end.
A short page can trigger another request before the user scrolls.

The menu reads `pagingMetadata` from the **last item of the returned list**.
That item can be a `.simple()`, a `.separator()` or a `.row()`. If the last
item has no metadata, loading stops. Check the final list after adding
separators or grouping actions into rows.

## Page numbers for a list of contacts

Pass `contactsItem(...)` in the menu's `items`. The app supplies a loader
that accepts a one-based page number and a limit, and a callback that opens
the selected contact. Use the service's `hasMore` flag to decide whether
to advance. The menu passes the metadata through unchanged.

```dart
import 'package:smart_context_menu/smart_context_menu.dart';

typedef ContactPage = ({
  List<({String id, String name})> contacts,
  bool hasMore,
});

SmartContextMenuPagingSubmenuItem contactsItem({
  required Future<ContactPage> Function(int page, int limit) loadContacts,
  required void Function(String id) openContact,
}) {
  return SmartContextMenuItem.pagingSubmenu(
    title: 'Contacts',
    initialMetadata: const SmartContextMenuPagingMetadata(limit: 20),
    loading: SmartContextMenuItem.loading(title: 'Loading contacts'),
    error: SmartContextMenuItem.error(title: 'Retry loading contacts'),
    empty: SmartContextMenuItem.empty(title: 'No contacts'),
    asyncPagingChildren: (metadata) async {
      final page = await loadContacts(metadata.page, metadata.limit);
      return [
        for (final (index, contact) in page.contacts.indexed)
          SmartContextMenuItem.simple(
            title: contact.name,
            onTap: () => openContact(contact.id),
            pagingMetadata: page.hasMore && index == page.contacts.length - 1
                ? metadata.copyWith(page: metadata.page + 1)
                : null,
          ),
      ];
    },
  );
}
```

For an offset-based service, compute `(metadata.page - 1) * metadata.limit`
when calling it. Avoid a mutable page counter so a retry requests the same
page again.

## Cursors for rows of reactions

Here the service accepts a null cursor for the first page and returns a
null cursor at the end. Group the results into rows of up to four cells.
Put the cursor on the last **row**. Metadata on its cells is ignored.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

typedef Reaction = ({String emoji, String label});
typedef ReactionPage = ({List<Reaction> reactions, String? nextCursor});

SmartContextMenuPagingSubmenuItem reactionsItem({
  required Future<ReactionPage> Function(String? cursor, int limit) loadPage,
  required void Function(String emoji) react,
}) {
  return SmartContextMenuItem.pagingSubmenu(
    title: 'Reactions',
    initialMetadata: const SmartContextMenuPagingMetadata(limit: 16),
    asyncPagingChildren: (metadata) async {
      final page = await loadPage(metadata.nextCursor, metadata.limit);
      final cursor = page.nextCursor;
      final next = cursor == null
          ? null
          : metadata.copyWith(nextCursor: cursor);
      const columns = 4;
      return [
        for (var i = 0; i < page.reactions.length; i += columns)
          SmartContextMenuItem.row(
            size: SmartContextMenuRowSize.small,
            pagingMetadata: i + columns >= page.reactions.length ? next : null,
            children: [
              for (final reaction in page.reactions.skip(i).take(columns))
                SmartContextMenuItem.simple(
                  title: reaction.label,
                  leading: ExcludeSemantics(child: Text(reaction.emoji)),
                  onTap: () => react(reaction.emoji),
                ),
            ],
          ),
      ];
    },
  );
}
```

End the list with `pagingMetadata: null`. Calling `copyWith(nextCursor: null)`
keeps the previous cursor and can cause the same page to load repeatedly.
If the service can return an empty batch with a continuation token, handle
that in the app loader. The menu treats any empty list as the end.

## Pass additional parameters

Use `SmartContextMenuPagingMetadata.extra` for API-specific parameters
such as a snapshot ID or a second continuation token. Set any starting
values in `initialMetadata` and read `metadata.extra` in `asyncPagingChildren`.
When preparing the next page, `copyWith` preserves `extra` if omitted.
Supplying `extra` replaces the whole map, so include any entries you
still need. Fixed values can stay in the loader's closure.

## Check retries and the end of the list

- Let request failures propagate. On failure or timeout, earlier items stay
  visible and the retry action appears below them. Fail page 2 once and tap
  retry. Expect requests for pages 1, 2, 2 and a single copy of each contact.
- Return an empty first page to show the `empty` item. An empty later page
  ends the list while keeping earlier items visible.
- Return a final nonempty page without continuation metadata. Scroll to the
  end again and check that no further request runs. Go back and re-enter
  the submenu to verify that loaded pages persist until the whole menu closes.
