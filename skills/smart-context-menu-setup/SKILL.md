---
name: smart-context-menu-setup
description: >-
  Use when attaching smart_context_menu to a Flutter widget or adjusting
  how the menu opens, fits on screen or closes. Keep a card tappable,
  handle long presses and right-clicks, open from a button or controller,
  adjust preview placement and spacing, disable haptics or outside
  dismissal, nest menus, localize labels or extract a reusable menu widget.
---

# Smart Context Menu — Setup

Find the widget the user wants to lift into the preview. Check what a
tap, long press, right-click and drag already do there. Import
`package:smart_context_menu/smart_context_menu.dart`.

When moving an existing menu into a reusable widget, see
[Extract a card menu](references/extracting-a-menu.md). It keeps the
same preview and handles both an in-card button and a page toolbar.

To translate Back, retry and status text, see
[Localize menu labels](references/localization.md). The app supplies
action titles separately.

## Choose the preview

Wrap just the content that should appear in the preview. For a card in
a list, keep the card's decoration inside `child` and the gap between
cards outside. Keep layout widgets such as `Expanded` in their original
parent and wrap their content. A menu around just the “…” button lifts
only that button.

The preview is a snapshot taken when the menu opens. Switching between
light and dark themes captures the current content again if the child
still has its original size. Controls in the snapshot don't receive taps. If tapping
the **whole preview** should open the article, pass `onPreviewTap: openArticle`
to the menu. It runs once the menu closes and the preview returns to
its place. The original card still needs its own tap handler.

For a menu that shifts, shrinks or scrolls, see
[Position the menu and preview](references/positioning.md). It covers
alignment, the gap below the preview and limits on menu height.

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
`SmartContextMenuTheme` that sets `config`, then package defaults.
The menu inherits `style` and `labels` independently.

| What should open the menu? | Which mode to use |
| --- | --- |
| Long press, holding the primary mouse button or right-click | `SmartContextMenuActivationMode.automatic` (default). The card keeps taps and drags. The menu takes its long press. |
| A button in addition to those gestures | Keep `automatic` and open the menu from the button too. |
| Only a button or a gesture handled by the app | Use `SmartContextMenuActivationMode.manual` and provide an explicit call to `open()`. |

Right-click opens the menu on pointer down. A child's pointer-down
listener can also run, but a secondary tap waiting for release can be
canceled. If the app must finish handling the click before opening the
menu, use `manual` and call `open()` from that handler.

## Adjust feedback and dismissal

To turn off vibration and keep one menu open on outside taps, pass the
following `config` to that menu. Here `localConfig` is its existing
nullable config. For an inherited menu, start directly from the theme.

```dart
final base = localConfig ?? SmartContextMenuTheme.of(context).config;
final config = base.copyWith(enableHaptics: false, barrierDismissible: false);
```

Both settings default to true. Change only the ones requested.
`enableHaptics` controls the menu's own feedback, including long press
and item selection. App callbacks can still produce feedback.

With `barrierDismissible: false`, tapping outside leaves the menu open
and blocks the tap from reaching the page. Check how users can still
cancel, for example with an existing Cancel item or a call to
`controller.close()`. A change in screen size still dismisses the menu
without a selection, for example when rotating the device.

## Check right-click on the web

A right-click can bring up the browser's own menu over the Flutter
menu. Check the app's existing browser menu settings before changing
them. `BrowserContextMenu.disableContextMenu()` affects the **whole
page**, including text fields. If users need it in a search field,
leave it enabled and explain that both menus can appear on right-click.
Offer a More button as another way to open the Flutter menu.

If the app should suppress the browser menu everywhere, import
`BrowserContextMenu` from `package:flutter/services.dart` and `kIsWeb`
from `package:flutter/foundation.dart`. In the app's async startup,
after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp`,
use `if (kIsWeb) await BrowserContextMenu.disableContextMenu();`.
Check right-click on the target and text selection in a field.

## Open from inside the card

`SmartContextMenu.of(context)` returns the nearest enclosing menu's
controller, including one supplied by the app. A button built inside
`ArticleCard.build` can use that method's context directly. For an inline
callback, put a `Builder` inside `child` as shown below. The context that
builds the menu itself can find an outer menu or none at all. The menu
items live on a separate route, outside `child`.

Use `SmartContextMenu.maybeOf(context)` when the widget also works
outside a menu. It returns `null` there. Leave disposal to the owner.

If holding the card selects the article, let the card keep that gesture
and open the menu from its More button. Here the app's `ArticleCard`
accepts `onLongPress` and `onMore`. Start from the existing local config
if present, or copy the inherited config as shown.

```dart
final base = SmartContextMenuTheme.of(context).config;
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

## Open from outside the card

For a toolbar button or another sibling, see
[Article page with an external controller](references/article_page.dart).
The page owns one `SmartContextMenuController` in its `State`, passes it
to the menu and disposes it when the page goes away. Keep the app's card,
localized button label and actions. Only the card appears in the preview.
The example inherits the theme's gestures, so the button can coexist
with long press.

- Attach a controller to only one menu at a time. Calling `open()` before
  attachment or with no items does nothing.
- To observe visibility, listen to the controller and read `isOpen`.
  For a menu that opens, `await controller.open()` resumes after it
  **closes**, including dismissal. Handle the choice in the item's
  callback. Check `mounted` before using page state after the wait.
- To dismiss from code, call `controller.close()`. Await it if the next
  operation needs the closing animation to finish.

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

With both menus in `automatic` mode and both lists populated, the
innermost menu handles the gesture. An empty `items` list prevents
opening even from code. An empty or `manual` inner menu lets the outer
menu handle the gesture over the photo. If the photo must be excluded
from the card's gestures, put the two menus on separate sibling regions
and check that the resulting preview bounds still fit the request.

## Diagnose a failed snapshot

If a Material row fails to open from an `IconButton` or right-click
with a `!debugNeedsPaint` assertion in `RenderRepaintBoundary.toImage`,
the preview boundary still needs painting. For a `ListTile` in its
own `Material`, try `child: RepaintBoundary(child: materialRow)` on
`SmartContextMenu` to isolate the row's repaints. Keep the decoration
and button inside that boundary. Retry both triggers and check the
snapshot. Use this workaround only if the failure reproduces.

## Check the result

- Tap the card and photo. Each should run its original action once.
  Start scrolling over the card and check that no menu opens.
- Long-press and right-click each region. Check the preview bounds,
  the actions shown and which record changes after a choice.
- In selection mode, long-press to select, then tap More to open the
  menu for that card. Dismiss it and check that a normal tap still works.
