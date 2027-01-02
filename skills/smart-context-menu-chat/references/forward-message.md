# Forward a message

Add `forwardItem(...)` to `items` when the app allows forwarding this
message. Use `.asyncSubmenu()` for a single list of destinations loaded
when the user opens Forward. If the app already has a recipient picker
with search or multiple selection, open it from a `.simple()` action.

## Load eligible chats on demand

Pass the message's stable ID, localized labels and the app's callbacks.
Adapt the record to the app's model. Let `loadRecipients` return the
chats eligible for this message in the app's order. Give chats with the
same name distinguishable labels and use their IDs for selection.

```dart
import 'package:smart_context_menu/smart_context_menu.dart';

typedef ForwardRecipient = ({String chatId, String label});

SmartContextMenuAsyncSubmenuItem forwardItem({
  required String messageId,
  required String forwardLabel,
  required String emptyLabel,
  required Future<List<ForwardRecipient>> Function(String id) loadRecipients,
  required Future<void> Function(String messageId, String chatId) onSelected,
}) {
  return SmartContextMenuItem.asyncSubmenu(
    title: forwardLabel,
    empty: SmartContextMenuItem.empty(title: emptyLabel),
    asyncChildren: () async {
      final recipients = await loadRecipients(messageId);
      return [
        for (final recipient in recipients)
          SmartContextMenuItem.simple(
            title: recipient.label,
            onTap: () => onSelected(messageId, recipient.chatId),
          ),
      ];
    },
  );
}
```

Start the request inside `asyncChildren`. The submenu shows a spinner
while it waits. Return an empty list for no eligible chats to show
`emptyLabel`. Let errors propagate so the menu offers a retry after a
failure or timeout. Each retry should start a fresh request. After a
successful load, going back and entering Forward again reuses the
result until the menu closes.

## Keep selection separate from loading

The recipient action closes the menu automatically. Use `onSelected`
to enter the app's forwarding flow, including any permission checks,
confirmation and send error handling. The submenu's retry only reloads
recipients. Back and dismissal should leave the message unsent.

## Check the result

- Open the message menu. Expect no request until you enter Forward.
  Go back after a successful load and enter again. Expect one request
  in total. Close the menu, reopen it and enter Forward to load again.
- Try an empty list and a failed load. Retry the failure and check
  that loading alone never invokes `onSelected`.
- Select a chat and check that the app receives the original message ID
  and the chosen chat ID exactly once. Repeat with another message.
- The default chevrons and status icons use the package's bundled font.
  If a custom icon appears as a square, check that the app includes its font.
  In widget tests, load the relevant fonts before taking snapshots.
