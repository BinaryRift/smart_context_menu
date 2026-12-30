# Extract a card menu

Suppose two screens show the same article card. One reserves long press
for selection and opens the menu from the card's More button. The other
has a toolbar button and keeps the theme's opening gestures. Extract
the shared behavior once. Each screen supplies its original card and
the actions available for the current article.

## Move the existing menu

Replace the original `SmartContextMenu` at the same point in the tree.
Keep the same `child`, including its tap handlers and any nested photo
menu. Leave list spacing and the toolbar outside the preview. If the
original menu also had options such as `onPreviewTap` or
`headerSliversBuilder`, carry those through the extraction.

In `article_context_menu.dart`, let the wrapper stay stateless. It
borrows a controller when one is supplied. Otherwise `SmartContextMenu`
creates and disposes its own.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

class ArticleContextMenu extends StatelessWidget {
  const ArticleContextMenu({
    super.key,
    required this.child,
    required this.items,
    this.controller,
    this.config,
    this.style,
    this.labels,
    this.reserveLongPress = false,
  });

  final Widget child;
  final List<SmartContextMenuItem> items;
  final SmartContextMenuController? controller;
  final SmartContextMenuConfig? config;
  final SmartContextMenuStyle? style;
  final SmartContextMenuLabels? labels;
  final bool reserveLongPress;

  @override
  Widget build(BuildContext context) {
    final base = config ?? SmartContextMenuTheme.of(context).config;
    return SmartContextMenu(
      controller: controller,
      style: style,
      labels: labels,
      config: reserveLongPress
          ? base.copyWith(activationMode: SmartContextMenuActivationMode.manual)
          : base,
      items: items,
      child: child,
    );
  }
}
```

Keep the wrapper below the same menu theme. Pass through any explicit
`config`, `style` and `labels`. Omitted groups inherit independently.
When `reserveLongPress` is false the effective config may still specify
`manual`, so preserve any existing way to open the menu.

## Keep selection and the in-card button

Here `articleItems` is the screen's current list. The app's `ArticleCard`
already accepts a photo and callbacks for opening, selecting and showing
more actions. The card handles selection. The wrapper only disables the
menu's automatic long press and right-click.

```dart
return ArticleContextMenu(
  items: articleItems,
  reserveLongPress: true,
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

The `Builder` stays inside `child`. A context from
`ArticleContextMenu.build` is above the menu it returns. If the button
already uses a context inside the card, keep that code as it is.

## Keep the toolbar controller on the page

In the [article page](article_page.dart), import the extracted widget
and replace the `Center` in its body with this expression. The toolbar still
calls `_menu.open` and the page's `State` still disposes `_menu`.

```dart
Center(
  child: ArticleContextMenu(
    controller: _menu,
    items: widget.items,
    child: widget.card,
  ),
)
```

Pass the current controller straight through on every build. The menu
handles detaching the previous controller and attaching its replacement.
If the wrapper itself subscribes to a borrowed controller, move that
listener when the controller changes and remove it on disposal.

## Compare before and after

- Tap the card and photo, scroll from the card and try both opening
  gestures. Check which menu opens and what its preview includes.
- Long-press to select on the first screen. Tap More and verify the
  action targets the selected article. On the second screen, use the
  toolbar and check that only the card lifts.
- Close the menu, change the theme or reuse the same location for a
  different article, and reopen. Check labels, gestures and action
  callbacks. If the page swaps controllers, only the new one should
  open this menu.
