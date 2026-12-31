# Migrate an interactive photo preview

Inspect the closed tile, the press animation and the fully open
`CupertinoContextMenu.builder` separately. The builder can change the
widget across all three. `SmartContextMenu` captures the tile as it
looks when opening. The snapshot stays fixed until dismissal.

| Requested behavior | Implementation |
| --- | --- |
| Tap the photo in the gallery | Keep the tile's tap handler. |
| Tap the open photo to dismiss and view it | Pass the viewer callback to `onPreviewTap`. The menu closes and the preview returns before the callback runs. |
| Keep Favorite on the gallery tile only | Leave the tile's button in place. Add no Favorite control to the menu. |
| Include Favorite in the action list | Use `SmartContextMenuItem.simple` with `closeOnTap: false` if the menu should stay open. |
| Keep Favorite above the preview | Put the live button in `headerSliversBuilder` as shown below. |
| Scrub a playing video, zoom the photo or keep controls at exact positions inside it | The snapshot cannot provide this interaction. Keep the existing menu if the live preview is required. |

Use `onPreviewTap` for one action across the whole preview. Buttons
visible on the tile have no separate tap targets there.

## Keep the same favorite button

Here the original button appears only in the open preview. The user
accepts moving it above the photo. Tapping it saves the change
immediately, even if the user later dismisses the menu.

Use `package:flutter/cupertino.dart` and `ValueListenable` from
`package:flutter/foundation.dart`. The app supplies a tappable `tile`
that calls `openPhoto`, a plain `photo` for the old preview, localized
labels and a `ValueListenable<bool>` named `favorite`. Bind
`toggleFavorite` and the listenable to the same photo. Build this
button before the return statement in either version.

```dart
final favoriteButton = ValueListenableBuilder<bool>(
  valueListenable: favorite,
  builder: (context, saved, _) => CupertinoButton(
    onPressed: toggleFavorite,
    child: Text(saved ? removeLabel : addLabel),
  ),
);
```

The button listens on the menu route so its label updates while the
menu is open. Keep the listenable alive for the lifetime of that route.

## Before

The original `actions` list contains the app's Cupertino menu commands.
Only the preview tap needs to dismiss the menu before calling the
gallery's viewer.

```dart
return CupertinoContextMenu.builder(
  actions: actions,
  builder: (menuContext, animation) {
    if (animation.value <= CupertinoContextMenu.animationOpensAt) {
      return tile;
    }
    return Stack(
      children: [
        GestureDetector(
          onTap: () async {
            final route = ModalRoute.of(menuContext)!;
            Navigator.of(menuContext).pop();
            await route.completed;
            if (context.mounted) openPhoto();
          },
          child: photo,
        ),
        Positioned(top: 0, right: 0, child: favoriteButton),
      ],
    );
  },
);
```

## After

Add `package:smart_context_menu/smart_context_menu.dart`. Pass the
converted commands as a nonempty `items` list. Keep the original
tile as `child`. Drop the old preview's pop and the extra photo widget.

```dart
return SmartContextMenu(
  config: SmartContextMenuTheme.of(context).config.copyWith(
    activationMode: SmartContextMenuActivationMode.automatic,
    barrierDismissible: true,
    enableHaptics: false,
  ),
  items: items,
  previewSemanticLabel: 'Open photo',
  onPreviewTap: () {
    if (context.mounted) openPhoto();
  },
  fadeHeaderSlivers: false,
  headerSliversBuilder: (context, header) => [
    PinnedHeaderSliver(
      child: Align(
        alignment: header.previewAlignment,
        child: SmartContextMenuPanel(
          animation: header.animation,
          child: favoriteButton,
        ),
      ),
    ),
    const SliverToBoxAdapter(child: SizedBox(height: 8)),
  ],
  child: tile,
);
```

The pinned button stays reachable when a tall preview scrolls.
The button's panel inherits the menu surface. With the header fade
disabled here, a custom surface needs to fade the button using
`details.animation`. Glass and Standard handle that fade automatically.
`header.animation` controls the header only. It cannot reproduce
a custom press animation on the photo itself.

## Check both versions

- Tap the closed tile, then long-press and tap the preview. Each path
  should open the same photo once with no menu left on the stack.
- Toggle Favorite. Check that the label changes immediately, the menu
  stays open and the viewer stays closed. Dismiss and reopen to check
  persistence. Open another photo to check that its state is independent.
- Check the new button placement on a narrow screen. Scroll a tall
  preview toward the top and toggle Favorite while the actions are
  offscreen. Scroll back down and tap an action.
