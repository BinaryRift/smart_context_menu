# Show who reacted

Add `reactionsItem(...)` to the message's `items` when the app allows
the user to see who reacted. The count comes from the message, so
opening the menu needs no request for people. Use the app's rule for
zero reactions, such as omitting the item.

## Load the list in pages

Pass localized labels, the formatted total as `countLabel` and the
app's avatar builder. Bind the loader to the current message, for
example `loadPage: (page, limit) => chat.reactions(id, page, limit)`.
Adapt the records to the app's response. Each entry here represents
one reaction. Supply `openProfile` only if tapping a person should
open their profile.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

typedef MessageReaction = ({String userId, String name, String emoji});
typedef ReactionPage = ({List<MessageReaction> reactions, bool hasMore});

SmartContextMenuPagingSubmenuItem reactionsItem({
  required String reactionsLabel,
  required String countLabel,
  required String emptyLabel,
  required Future<ReactionPage> Function(int page, int limit) loadPage,
  required Widget Function(String userId) avatarFor,
  ValueChanged<String>? openProfile,
}) {
  return SmartContextMenuItem.pagingSubmenu(
    title: reactionsLabel,
    trailing: Text(countLabel),
    initialMetadata: const SmartContextMenuPagingMetadata(limit: 20),
    empty: SmartContextMenuItem.empty(title: emptyLabel),
    asyncPagingChildren: (metadata) async {
      final page = await loadPage(metadata.page, metadata.limit);
      return [
        for (final (index, reaction) in page.reactions.indexed)
          SmartContextMenuItem.simple(
            leading: avatarFor(reaction.userId),
            title: reaction.name,
            trailing: Text(reaction.emoji),
            closeOnTap: openProfile != null,
            onTap: openProfile == null
                ? null
                : () => openProfile(reaction.userId),
            pagingMetadata: page.hasMore && index == page.reactions.length - 1
                ? metadata.copyWith(page: metadata.page + 1)
                : null,
          ),
      ];
    },
  );
}
```

Entering Reactions requests page 1. Return only the new entries.
The menu reads `pagingMetadata` from the last item and appends the
next page when it builds the loading row. A short page can trigger
another request before the first scroll. Null metadata on the last
item or an empty page ends pagination.

Let errors reach the menu so it can retry the same page. Use the page
number supplied by the menu each time. The displayed total can change
on the server, so rely on the response's `hasMore` to decide when to stop.

## Use a cursor

For a cursor-based API, replace `bool hasMore` with `String? nextCursor`
in `ReactionPage`. Let the loader accept `String? cursor` and call
`loadPage(metadata.nextCursor, metadata.limit)`. The first cursor is
null. A retry receives the same cursor as the failed request.

On the last item, set `pagingMetadata` to
`metadata.copyWith(nextCursor: page.nextCursor)` only when the response
has a next cursor. Otherwise set `pagingMetadata` to null.
`copyWith(nextCursor: null)` keeps the previous cursor and can repeat
the last page.

## Pass additional parameters

Keep the message ID in the loader's closure. If the server returns a
snapshot ID to keep the reaction list consistent across pages, pass it
in `SmartContextMenuPagingMetadata.extra` alongside the next page number
or cursor. Read it from `metadata.extra` in `asyncPagingChildren`.
`copyWith` preserves `extra` when omitted. Supplying `extra` replaces
the whole map, so include any entries you still need.

## Check the result

- Open Reactions on two messages. Check the count, avatars and emoji
  against each message. Selecting a person should never add a reaction.
- Scroll past a full page. Fail page 2 once and retry. Expect requests
  for pages 1, 2, 2 with the first page retained and no duplicates.
- Go back and re-enter to check that loaded pages are reused. After
  closing the entire menu, the next visit starts at page 1 again.
