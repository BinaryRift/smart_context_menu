---
name: smart-context-menu-setup
description: >-
  Use when adding smart_context_menu to an existing Flutter widget or
  fixing how it opens. Keep a card tappable, choose what appears in the
  preview, handle long presses and right-clicks, open from a button or
  give a photo inside a card its own menu.
---

# Smart Context Menu — Setup

Find the widget the user wants to lift into the preview. Check what a
tap, long press, right-click and drag already do there. Import
`package:smart_context_menu/smart_context_menu.dart`.

## Choose the preview

Wrap just the content that should appear in the preview. For a card in
a list, keep the card's decoration inside `child` and the gap between
cards outside. Keep layout widgets such as `Expanded` in their original
parent and wrap their content. A menu around just the “…” button lifts
only that button.

The preview is a snapshot taken when the menu opens. Its contents stay
fixed and the controls in the snapshot don't receive taps. If tapping
the **whole preview** should open the article, pass `onPreviewTap: openArticle`
to the menu. It runs once the menu closes and the preview returns to
its place. The original card still needs its own tap handler.

## Keep the card tappable

Suppose the app already builds an `ArticleCard` with a tappable `photo`.
Keep the card and its callbacks. Here `openArticle` and `saveArticle` act
on the current article and `saveLabel` comes from the app's localization.

```dart
return SmartContextMenu(
  items: [SmartContextMenuItem.simple(title: saveLabel, onTap: saveArticle)],
  child: ArticleCard(onTap: openArticle, photo: photo),
);
```

Check the effective `activationMode` before adding another gesture handler.
The menu uses its explicit `config`, otherwise the nearest
`SmartContextMenuTheme`, then package defaults.

| What should open the menu? | Which mode to use |
| --- | --- |
| Long press, holding the primary mouse button or right-click | `SmartContextMenuActivationMode.longPress` (default). The card keeps taps and drags. The menu takes its long press. |
| A button in addition to those gestures | Keep `longPress` and open the menu from the button too. |
| Only a button or a gesture handled by the app | Use `SmartContextMenuActivationMode.manual` and provide an explicit call to `open()`. |

Right-click opens the menu on pointer down. A child's pointer-down
listener can also run, but a secondary tap waiting for release can be
canceled. If the app must finish handling the click before opening the
menu, use `manual` and call `open()` from that handler.

## Keep long press for selection

If holding the card selects the article, let the card keep that gesture
and open the menu from its More button. Here the app's `ArticleCard`
accepts `onLongPress` and `onMore`. Use a context inside `child` so
`SmartContextMenu.of` finds this menu. Start from the existing local
config if present, or copy the theme as shown.

```dart
final base = SmartContextMenuTheme.of(context);
return SmartContextMenu(
  config: base.copyWith(
    activationMode: SmartContextMenuActivationMode.manual,
  ),
  items: [SmartContextMenuItem.simple(title: saveLabel, onTap: saveArticle)],
  child: Builder(
    builder: (cardContext) => ArticleCard(
      onTap: openArticle,
      onLongPress: selectArticle,
      onMore: () => SmartContextMenu.of(cardContext).open(),
      photo: photo,
    ),
  ),
);
```

This also turns off automatic right-click opening for this menu. If the
card should still open the menu on right-click, wire its secondary tap
to the same callback as More.

## Give the photo its own menu

For different actions on the photo and the rest of the card, nest the
menus at those two boundaries. Here `photoItems` and `articleItems` are
the app's lists of `SmartContextMenuItem` for the current photo and article.

```dart
return SmartContextMenu(
  items: articleItems,
  child: ArticleCard(
    onTap: openArticle,
    photo: SmartContextMenu(items: photoItems, child: photo),
  ),
);
```

With both menus in `longPress` mode and both lists populated, the
innermost menu handles the gesture. An empty `items` list prevents
opening even from code. An empty or `manual` inner menu lets the outer
menu handle the gesture over the photo. If the photo must be excluded
from the card's gestures, put the two menus on separate sibling regions
and check that the resulting preview bounds still fit the request.

## Check the result

- Tap the card and photo. Each should run its original action once.
  Start scrolling over the card and check that no menu opens.
- Long-press and right-click each region. Check the preview bounds,
  the actions shown and which record changes after a choice.
- In selection mode, long-press to select, then tap More to open the
  menu for that card. Dismiss it and check that a normal tap still works.
