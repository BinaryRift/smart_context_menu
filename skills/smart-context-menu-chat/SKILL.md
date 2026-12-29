---
name: smart-context-menu-chat
description: >-
  Use when building a chat message menu in a Flutter app using
  smart_context_menu. Add a reaction bar, show who viewed or reacted
  to a message, toggle Pin, load recipients on Forward, or open a
  photo from the bubble and its preview with a Hero transition.
---

# Smart Context Menu — Chat

## Choose the preview and actions

Wrap the message bubble in `SmartContextMenu` **inside** the row's
existing alignment. Keep the avatar, space beside the bubble and any
separate footer outside the snapshot. A full-width row can center the
preview even when the bubble sits on the right.

When extending a menu, keep its `config`, `controller` and opening
gesture or button. A menu in `manual` mode still needs its call to
`open()`. Pass an existing controller through to that message only.
Its owner handles disposal.

Use the app's permissions for each message. Authorship alone doesn't
determine which commands are available. Capture the message ID when
building the row, e.g. `onReply: canReply ? () => reply(id) : null`.
A new message can change list indices while the menu is open.

Add only the features the message needs.

- [Open a photo from the chat or its preview](references/photo-message.md)
  to share the viewer callback and start the Hero flight from the bubble.
- [Pin or unpin a message](references/pin-message.md) to update the
  action in the open menu when the chat's pin state changes.
- [Forward a message](references/forward-message.md) to load recipient
  chats on demand and pass the selection to the app.
- [Show who reacted](references/message-reactions.md) for a count
  and a paginated list of people and their emoji. To let users add
  reactions, use the bar above the preview.
- [Combine views and reactions](references/message-activity.md) when
  the list includes everyone who saw the message, with view times
  and optional reactions. Use the [Dart example](references/message_activity.dart)
  for the summary, overlapping avatars and two-line viewer entries.
  Choose one list unless the user asks for both.

## Organize the message menu

Keep simple actions inline. As the menu grows, build the action list
and header slivers separately. Give the reaction bar its own widget
and extract complex items such as Forward and Pin into helper functions.

When the menu starts to obscure the chat layout, move it into a
`MessageContextMenu` widget that accepts the original bubble as its
`child`. Follow the app's existing architecture and keep permissions,
state and business logic in the app.

## Add reactions above a text message

This Material example takes the existing bubble, localized action labels
and a short list of allowed emoji with accessible names. Pass null for
unavailable actions and an empty list to omit the reaction bar. The app
handles reply, copying the message text and updating the chosen reaction.

```dart
import 'package:flutter/material.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

Widget textMessageMenu({
  required Widget bubble,
  required String replyLabel,
  required String copyLabel,
  required VoidCallback? onReply,
  required VoidCallback? onCopy,
  required List<({String emoji, String label, VoidCallback select})> reactions,
  SmartContextMenuConfig? config,
  SmartContextMenuController? controller,
}) {
  final items = <SmartContextMenuItem>[
    if (onReply != null)
      SmartContextMenuItem.simple(title: replyLabel, onTap: onReply),
    if (onCopy != null)
      SmartContextMenuItem.simple(title: copyLabel, onTap: onCopy),
  ];
  if (items.isEmpty) return bubble;

  return SmartContextMenu(
    config: config,
    controller: controller,
    items: items,
    headerSliversBuilder: reactionHeader(reactions),
    fadeHeaderSlivers: false,
    child: bubble,
  );
}

SmartContextMenuHeaderBuilder? reactionHeader(
  List<({String emoji, String label, VoidCallback select})> reactions,
) {
  if (reactions.isEmpty) return null;
  return (context, header) {
    return [
      PinnedHeaderSliver(
        child: Align(
          alignment: header.previewAlignment,
          child: SmartContextMenuPanel(
            animation: header.animation,
            child: Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (final reaction in reactions)
                  IconButton(
                    tooltip: reaction.label,
                    icon: ExcludeSemantics(
                      child: Text(
                        reaction.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                    onPressed: () async {
                      await header.close();
                      reaction.select();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 8)),
    ];
  };
}
```

The menu needs at least one item to open. This example leaves the
bubble alone when both commands are unavailable. If users can only
react, keep the app's separate reaction picker or offer the allowed
reactions as menu items.

`header.previewAlignment` follows the preview's actual position on either
side. `PinnedHeaderSliver` keeps the controls reachable while a long
message scrolls underneath. The reaction bar inherits the menu surface.
Glass and Standard fade it with `header.animation`. With
`SmartContextMenuSurface.custom` (2.0.0+), the builder runs separately
for the bar and receives `header.animation` as `details.animation`.
The example disables the header fade, so apply that animation in the
builder. To let the header fade the entire bar instead, omit both
`fadeHeaderSlivers: false` and the panel's `animation` argument.

Reply and Copy close the menu automatically. Header buttons handle
closing themselves. `await header.close()` resumes 75% through the
closing animation. Apply the reaction once in the app, for example
`select: () => react(id, emoji)`. The preview is a snapshot.
Show the updated reaction on the original message.

## Check the result

- Open the menu on incoming and outgoing messages with the app's usual
  trigger. Check preview bounds, reaction bar alignment and available
  actions on each side.
- Scroll a long message, pick a reaction and reopen. Only that message
  should change, exactly once. Try a narrow screen and a rapid second tap.
- Check the reply target and copied text. Dismiss without choosing
  anything and verify the chat stays unchanged.
