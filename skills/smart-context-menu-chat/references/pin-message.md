# Pin or unpin a message

Add `pinItem(...)` to the message's `items` before checking whether the
list is empty. Include it when the app allows the user to manage pins.
Keep the existing bubble, reactions and any photo preview handler.

This example uses one chat model that notifies listeners when any
message changes. Pass that model as `chat`, supply localized labels
and bind both callbacks to the same message ID, for example
`isPinned: () => chat.isPinned(id)` and `togglePin: () => chat.togglePin(id)`.

```dart
import 'package:flutter/material.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

SmartContextMenuListenableItem pinItem({
  required Listenable chat,
  required bool Function() isPinned,
  required VoidCallback togglePin,
  required String pinLabel,
  required String unpinLabel,
}) {
  return SmartContextMenuItem.listenable(
    listenable: chat,
    builder: () {
      final pinned = isPinned();
      return SmartContextMenuItem.simple(
        title: pinned ? unpinLabel : pinLabel,
        leading: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined),
        closeOnTap: false,
        onTap: togglePin,
      );
    },
  );
}
```

Read the current state **inside** the builder. Rebuilding the chat row
alone won't refresh an open menu. Set `closeOnTap: false` on the returned
action so a tap can change Pin to Unpin in place.

The app owns the notifier, updates the pin and notifies listeners.
Drive the chat's pin indicator from the same state. The preview remains
a snapshot. If saving takes time, have the app report a pending state
for this message and disable the action with `isDisabled` while it saves.

## Check the result

- Pin, unpin and pin again in the same open menu. Check the label and
  icon after each tap, then dismiss and reopen to verify the last state.
- Change the pin from elsewhere while the menu is open. The action
  should follow that change. An update to another message should leave
  this action unchanged.
- Try a message without permission to manage pins. Check that the other
  permitted actions still work.
