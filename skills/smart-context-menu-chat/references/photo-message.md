# Open a photo from the chat or its preview

If the bubble already opens a viewer, keep its tap handler and pass
the same callback to `SmartContextMenu.onPreviewTap`. Keep any existing
`Hero` inside the bubble. The menu takes care of moving its own snapshot.

The snapshot has one tap target. If a message contains several photos
or a tappable caption, decide what tapping the whole preview should do.
For independent photo previews, wrap each photo in its own menu.

## Start the flight from the bubble

The original tap opens the viewer directly. A preview tap closes the
menu first. `onPreviewTap` runs once the snapshot has returned to the
bubble. Let the menu handle dismissal. Calling `Navigator.pop` again
can close the chat, and awaiting `header.close()` from a header button
would start the flight while the preview is still moving.

This Material example adds both taps to a plain thumbnail. Supply the
chat's build context, the thumbnail and full photo widgets, and the
actions allowed for this photo. Pass through any existing menu config
and controller.

To share the text message's reaction bar, keep one `reactionHeader`
helper from the Chat example and pass `buildReactions: reactionHeader(reactions)`
to `photoMessageMenu`. Build the list for the current photo message,
with each callback bound to its message ID. An empty list omits the bar.
An existing app header builder can also go here. This example assumes
the reaction panel fades with `header.animation`. A custom surface must
apply `details.animation` for that fade when `fadeHeaderSlivers` is false.

Use the same stable `photoTag` on both routes, unique to this attachment
on the chat route. For example, pass `('chat-photo', message.id, photo.id)`.
Two messages can share an image URL. Keep the destination `Hero` in the
viewer's first frame even if the full image is still loading.

```dart
import 'package:flutter/material.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

Widget photoMessageMenu(
  BuildContext context, {
  required Object photoTag,
  required Widget thumbnail,
  required Widget fullPhoto,
  required List<SmartContextMenuItem> items,
  SmartContextMenuConfig? config,
  SmartContextMenuController? controller,
  SmartContextMenuHeaderBuilder? buildReactions,
}) {
  Future<void> openPhoto() async {
    if (!context.mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(),
          body: Center(
            child: Hero(tag: photoTag, child: fullPhoto),
          ),
        ),
      ),
    );
  }

  final bubble = GestureDetector(
    onTap: openPhoto,
    child: Hero(tag: photoTag, child: thumbnail),
  );
  if (items.isEmpty) return bubble;

  return SmartContextMenu(
    config: config,
    controller: controller,
    items: items,
    onPreviewTap: openPhoto,
    previewSemanticLabel: 'Open photo',
    headerSliversBuilder: buildReactions,
    fadeHeaderSlivers: false,
    child: bubble,
  );
}
```

## Check both paths

- Tap the photo, go back, then open its menu and tap the preview.
  Each path should open the same photo once. Check that the flight
  starts at the bubble and returns there on Back.
- Show the same image in two messages. Open each one and check which
  bubble the image flies from.
- Scroll a tall preview, pick a reaction or dismiss the menu.
  None of these gestures should open the viewer.
- React to a text message and a photo in turn. Each selection should
  reach its own message once. Check that the original trigger still
  works on both.
