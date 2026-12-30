---
name: smart-context-menu-styling
description: >-
  Use when styling smart_context_menu in Flutter. Match a design or
  screenshot, theme menus, adjust typography, width or the gap below
  the preview, style rows, icons, status items and customBuilder states,
  tune Liquid Glass and Standard, wrap a panel in a custom or third-party
  surface, or build standalone toolbars with SmartContextMenuPanel.
  Diagnose lost styles and overrides.
---

# Smart Context Menu — Styling

Find the target menu or panel, its local overrides and the nearest
`SmartContextMenuTheme`. Check where the app gets its colors, type and
spacing. Reuse those values and change only the requested properties.
Use the public import `package:smart_context_menu/smart_context_menu.dart`.

For a screenshot or design mockup, read
[Match a design reference](references/matching-a-design.md). It shows how
to map visible details to app tokens, align dividers with titles and
decide when an item needs a custom layout.

For `SmartContextMenuSurface.custom`, unexpected Standard fallback or a
toolbar that should look like the menu, read
[Menu surfaces and standalone panels](references/surfaces-and-panels.md).

For touch target sizes, row spacing, dividers, icons, status indicators,
disabled items, Back or custom content that responds to hover and press, read
[Item styles and states](references/item-styles-and-states.md).

## Choose the theme scope

Look for existing menu themes, shared styles and repeated local configs.
Place shared defaults at the **nearest common ancestor** of the menus
that should inherit them. Check which other menus sit below that ancestor
before widening the scope. The number of menus alone doesn't decide it.

| What should change? | Where to apply it |
| --- | --- |
| One menu | Update its `style` for appearance or `config` for layout and gestures. |
| Repeated menus in a list or on a screen | Derive one `SmartContextMenuTheme` for the list or screen from the outer theme. |
| Several screens in one section | Put the theme above their shared navigator or another ancestor that wraps all those screens. |
| Selected menus on unrelated screens | Reuse a `SmartContextMenuStyle` where needed and keep each menu's own behavior. |
| All menus that inherit app defaults | Update the existing app-wide `SmartContextMenuTheme` or add one around the navigator in the app's `builder`. Preserve the existing builder and its child. |

In 2.0.0, `config`, `style` and `labels` inherit independently. Each
explicit group replaces that group. A fresh config with only `menuWidth`
resets inherited gestures but keeps the style and translations. For
unrelated screens, pass `style: sharedStyle` directly to the target menus.
Copy the effective style first if they only share a few properties.

## Change only one menu's width

If the menu already receives a config, edit that expression or call
`copyWith` on it. If it inherits everything, start with
`SmartContextMenuTheme.of(context).config`. Here `localConfig` is the menu's
existing nullable config. Keep its child, actions, controller and any
other arguments in place.

```dart
final base = localConfig ?? SmartContextMenuTheme.of(context).config;
return SmartContextMenu(
  config: base.copyWith(menuWidth: 280),
  controller: controller,
  items: items,
  child: child,
);
```

For other spacing changes, identify the two edges in the design first.

| Space to change | Where to adjust it |
| --- | --- |
| Preview to panel | `base.copyWith(menuGap: 8)` leaves 8 logical pixels below the snapshot. Padding inside `child` is part of the snapshot. |
| Panel to screen edge | `base.screenPadding` adds to the safe area and can limit the rendered width. |
| Panel edge to item content | `style.itemPadding` for list items or `style.rowStyle.padding` around a row. Check local overrides first. |

## Give a section its own typography

For menus in a file list, make titles slightly bolder and show dividers.
Copy each layer you change. Copying the existing `TextStyle` keeps its
font family, size and color. The section inherits behavior and labels.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

Widget fileListTheme(BuildContext context, Widget fileList) {
  final style = SmartContextMenuTheme.of(context).style;
  return SmartContextMenuTheme(
    style: style.copyWith(
      titleStyle: style.titleStyle.copyWith(fontWeight: FontWeight.w600),
      dividersBetweenItems: true,
    ),
    child: fileList,
  );
}
```

Read the outer theme **above** the new wrapper to derive it. Read the
section theme **below** the wrapper when applying a local override.
If both are built in one method, use a `Builder` inside the wrapper or
let a descendant widget read its own context. A menu with a fixed local
style keeps that style even inside the section.

## Set app-wide defaults

If the app has no menu theme yet, wrap the navigator in the app's
`builder`. Here `menuConfig` is the app's shared configuration and
`child` is the navigator supplied by Flutter. Use this body when the
app provides a home or routes. If the builder already wraps the child,
keep those wrappers and insert the menu theme where its inputs are in scope.

```dart
return SmartContextMenuTheme(config: menuConfig, child: child!);
```

To replace all groups with a stored `SmartContextMenuThemeData`, use
`SmartContextMenuTheme.fromData(data: preset, child: child!)`.

## Match the app theme

The menu follows system brightness by default. In the app builder,
supply `brightness: Theme.brightnessOf(context)` for a Material app or
`brightness: CupertinoTheme.brightnessOf(context)` for a Cupertino app
that controls its theme. Repeat the override under a local screen theme
when needed. Preserve the existing navigator and builder wrappers.

- Use `SmartContextMenuDynamicColor(color: light, darkColor: dark)` for
  two variants. `withValues(alpha: …)` changes both.
- To keep app-specific colors, set `colorResolver` on the theme. Use
  `CupertinoDynamicColor.resolve` from the app's own Cupertino library
  for Cupertino colors. The package handles its own variants first.
- Resolve custom content colors with
  `SmartContextMenuTheme.resolveColor(context, color)` inside the builder.
  Use `state.foregroundColor` for the current item state.
- The overlay supplies a platform font. Set an app font on `titleStyle`
  and on custom text explicitly. Give any `InkWell` a local `Material`.

## Diagnose a mismatch

- **A width change reset gestures.** Check which config the menu used
  before the change. `SmartContextMenuTheme.of(context)` only reads an
  ancestor theme. It cannot recover an explicit config on the menu.
- **Only some titles changed.** Check item-level `titleStyle`, the row's
  `rowStyle.titleStyle` and any `customBuilder` that draws its own text.
- **The wrong area changed color.** `style.backgroundColor` dims the screen
  behind the menu. Check the active surface's fill in `style.glassStyle`,
  `style.standardStyle` or the custom builder. Check Standard separately
  if the surface can fall back to it.

## Verify the scope

Open the target and a neighboring menu before and after the edit. For a
width-only change, check the width on a screen with enough space, the
localized Back label in a submenu, the original opening gesture or button,
and the unchanged neighbor. For a section theme, check a menu outside the
section and a menu with an explicit style inside it. Switch brightness
while a submenu is open. Reopen after changing styles or locale to see
the new settings.
