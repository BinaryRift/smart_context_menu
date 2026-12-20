# Organizing menu items

Follow the app's conventions and stop at the simplest arrangement that
keeps the menu easy to read. The same message menu below grows from two
actions to a row, a live pin toggle and an optional delete action.

## 1. Keep a short list inline

Start with the existing message bubble as `child`. In these first two
examples, `onCopy` and `onReply` are callbacks bound to that message.
Use the app's localized strings in place of the sample labels.

```dart
return SmartContextMenu(
  items: [
    SmartContextMenuItem.simple(title: 'Copy', onTap: onCopy),
    SmartContextMenuItem.simple(title: 'Reply', onTap: onReply),
  ],
  child: child,
);
```

## 2. Name the parts of a group

Suppose the user now wants Copy and Reply side by side. Name the items
locally to make their order clear. Dart infers the concrete type of each cell.

```dart
final copy = SmartContextMenuItem.simple(title: 'Copy', onTap: onCopy);
final reply = SmartContextMenuItem.simple(title: 'Reply', onTap: onReply);
final quickActions = SmartContextMenuItem.row(children: [copy, reply]);

return SmartContextMenu(items: [quickActions], child: child);
```

Keep the variables local to the build when they capture the current message,
permissions, theme or locale. A list cached in `initState` can retain callbacks
for an earlier message when Flutter reuses the same element.

## 3. Extract the part with its own behavior

Pinning adds a state subscription and a closing rule. Give that logic a
helper. Use the existing app-owned notifier and let the app update it
when the action succeeds. The menu reads its latest value on each notification.

```dart
SmartContextMenuListenableItem _pinItem(
  ValueListenable<bool> pinned,
  VoidCallback onTogglePin,
) {
  return SmartContextMenuItem.listenable(
    listenable: pinned,
    builder: () => SmartContextMenuItem.simple(
      title: pinned.value ? 'Unpin' : 'Pin',
      closeOnTap: false,
      onTap: onTogglePin,
    ),
  );
}
```

The concrete return type also lets this helper supply a cell if Pin moves
into the row later. Use `List<SmartContextMenuItem>` for the whole menu and
`List<SmartContextMenuRowEntry>` for a separately assembled list of cells.

## 4. Give the menu its own widget

When the screen has to coordinate the row, pin state and permissions,
move them together to `message_context_menu.dart`. Put the helper from
step 3 in the same file below this widget. The app supplies the notifier
and callbacks, so the wrapper can stay stateless.

```dart
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

class MessageContextMenu extends StatelessWidget {
  const MessageContextMenu({
    super.key,
    required this.child,
    required this.onCopy,
    required this.onReply,
    required this.pinned,
    required this.onTogglePin,
    this.onRequestDelete,
  });

  final Widget child;
  final VoidCallback onCopy;
  final VoidCallback onReply;
  final ValueListenable<bool> pinned;
  final VoidCallback onTogglePin;
  final VoidCallback? onRequestDelete;

  SmartContextMenuRowItem _quickActions() {
    final copy = SmartContextMenuItem.simple(title: 'Copy', onTap: onCopy);
    final reply = SmartContextMenuItem.simple(title: 'Reply', onTap: onReply);
    return SmartContextMenuItem.row(children: [copy, reply]);
  }

  List<SmartContextMenuItem> _items() => [
    _quickActions(),
    _pinItem(pinned, onTogglePin),
    if (onRequestDelete != null) ...[
      SmartContextMenuItem.separator(),
      SmartContextMenuItem.simple(
        title: 'Delete',
        isDestructive: true,
        onTap: onRequestDelete,
      ),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return SmartContextMenu(items: _items(), child: child);
  }
}
```

At the call site, bind the callbacks to the current message. Here
`message.pinned` is the app's `ValueListenable<bool>` for that message.

```dart
return MessageContextMenu(
  onCopy: () => copy(message),
  onReply: () => reply(message),
  pinned: message.pinned,
  onTogglePin: () => togglePin(message),
  onRequestDelete: message.canDelete ? () => requestDelete(message) : null,
  child: child,
);
```

Keep the original bubble's taps, preview bounds and existing menu options
when extracting the widget. Leave permission checks and confirmation in
the app. Read inherited labels or theme values in `build` and pass them
to the helpers that need them.

## Check the refactor

- Tap the bubble and verify that its original action still runs. Long-press
  it and check Copy and Reply against the selected message.
- Toggle Pin twice without closing. The label should follow the notifier
  even when the change originates elsewhere in the app.
- Close the menu, rebuild the same location with another message and open
  it again. Check the new pin state, callback target and visibility of
  Delete. A new build supplies items for the next opening. Use a listenable
  item for changes that must appear during the current opening.
