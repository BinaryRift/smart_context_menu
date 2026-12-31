# Photo toolbar and caption

Put the toolbar first in a `PinnedHeaderSliver`. Give the caption its
own `SliverToBoxAdapter` just before the preview. Putting both in a
single pinned column would keep the caption on screen too.

## Keep the photo's original tap

Pass the existing tappable photo as `photo` and its viewer callback as
`openPhoto`. The original tap still works in the gallery. A tap on the
snapshot takes a separate path through `onPreviewTap`. The menu closes
and the preview returns to the photo before the callback runs. Let
`onPreviewTap` handle that timing. A toolbar handler that awaits
`header.close()` would resume while the preview is still moving.

Here `items` contains the photo's existing menu actions. For `tools`,
reuse a few app buttons such as Copy link and Save, with localized
tooltips, callbacks and disabled states for this photo. Tapping a tool
keeps the menu open. Pass an empty string for a missing caption.

`header.previewAlignment` sets the anchor but doesn't limit the caption to
the photo's width. Here the gallery already knows the displayed width
of each tile. Pass that width in logical pixels as `photoWidth` so
long captions wrap within the photo's edges.

## Animate the toolbar and caption together

The toolbar shares the menu surface. This example disables the header
fade and fades the caption separately. Glass and Standard fade the toolbar
automatically. For a custom surface, apply `details.animation` in the
builder to fade the toolbar as it scales.

Check the text against the app's backdrop. If it needs a panel for
contrast, replace its `FadeTransition` with a `SmartContextMenuPanel`
and pass `animation: header.animation` to the panel.

For an optional scale effect, grow the toolbar from its bottom edge
on the side chosen by `header.previewAlignment`. Use `header.animation.drive`
for the scale. Creating a `CurvedAnimation` inside the builder would
leave one to dispose on every rebuild. Keep the original animation
for opacity because the scale curve can overshoot 1. For a simple
fade, remove the `ScaleTransition` and keep the panel inside `Align`.

```dart
import 'package:flutter/material.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

Widget photoMenu({
  required Widget photo,
  required double photoWidth,
  required VoidCallback openPhoto,
  required List<SmartContextMenuItem> items,
  required List<Widget> tools,
  required String caption,
}) {
  return SmartContextMenu(
    items: items,
    onPreviewTap: openPhoto,
    previewSemanticLabel: 'Open photo',
    fadeHeaderSlivers: false,
    headerSliversBuilder: (context, header) => [
      PinnedHeaderSliver(
        child: Align(
          alignment: header.previewAlignment,
          child: ScaleTransition(
            alignment: Alignment(header.previewAlignment.x, 1),
            scale: header.animation.drive(
              CurveTween(curve: Curves.easeOutBack),
            ),
            child: SmartContextMenuPanel(
              animation: header.animation,
              child: Wrap(children: tools),
            ),
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 8)),
      if (caption.trim().isNotEmpty)
        SliverToBoxAdapter(
          child: Align(
            alignment: header.previewAlignment,
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              constraints: BoxConstraints(maxWidth: photoWidth),
              child: FadeTransition(
                opacity: header.animation,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(caption),
                ),
              ),
            ),
          ),
        ),
    ],
    child: photo,
  );
}
```

## Check scrolling and taps

- With a short photo, check the toolbar, caption, preview and actions
  from top to bottom. Tap the original photo and the preview separately.
  Each should open the same photo once. Dismissing the menu should leave
  the viewer closed.
- A tall photo can open with the caption already scrolled away. Drag
  down from the toolbar to reveal it. The caption and photo should
  move together. Also try a vertical drag on the preview. Check that
  scrolling doesn't open the viewer or trigger a tool.
- Scroll until the toolbar overlaps the photo. Tap a tool and check
  that only its callback runs. Try the tallest menu the app uses too.
  A large `menuHeightFactor` can put the first action under the toolbar
  on opening. Drag down from the toolbar to expose the action and tap
  it. If this happens often, consider a shorter toolbar or a smaller
  height limit for this menu.
