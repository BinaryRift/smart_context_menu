# Item styles and states

Start with the effective style and config for the target menu. Use the built-in
layout for a title with a leading icon or trailing value. Reach for
`customBuilder` when the content needs a different layout or has to
react to the item's pointer state.

## Design guidelines

For touch, aim for at least 44 × 44 points on iOS or 48 × 48 dp for
Material. Measure the whole tappable cell in Flutter logical pixels,
including its internal padding. Check both width and height. A denser
layout can work for a mouse, but check touch on devices that support both.

| Menu width | Equal cells | Width per cell before spacing |
| --- | --- | --- |
| 250 (default) | 5 | 50 |
| 250 | 6 | ≈ 41.7 |
| 336 | 7 | 48 |

Start with the rendered menu width. On a 360-wide screen with the default
`screenPadding` of 16 on each side and no other insets, a requested width
of 336 shrinks to 328. Subtract horizontal row padding, gaps, dividers and
separators before dividing the remaining width among cells. With
`SmartContextMenuRowFlex`, check the smallest share. If targets are too
small, widen the menu where possible or move actions into the list.

## Compact — fit a row above a list

This deliberately dense example fits five icons into 190 logical pixels.
With four default dividers of 0.5 and no row padding or gaps, each cell
is only 37.6 wide. For touch, try `menuWidth: 250` with the same five
cells and dividers. That gives each cell 49.6 when the full width fits.

```dart
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

SmartContextMenuThemeData compactMenu(SmartContextMenuThemeData base) {
  final style = base.style;
  return base.copyWith(
    config: base.config.copyWith(menuWidth: 190),
    style: style.copyWith(
      itemPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      itemChildrenGap: 8,
      titleStyle: style.titleStyle.copyWith(fontSize: 14),
      defaultIconSize: 14,
      dividersBetweenItems: true,
      separatorThickness: 4,
      rowStyle: style.rowStyle.copyWith(dividerIndent: 6, dividerEndIndent: 6),
    ),
  );
}
```

Pass the result to `SmartContextMenuTheme.fromData` for a subtree, or
pass its `config` and `style` to a single menu.

For the icon strip, set `size: SmartContextMenuRowSize.small` on
`SmartContextMenuItem.row`. A small cell with a `leading` widget uses its
title as the accessibility label. A medium cell shows the title below the
icon. Neither built-in cell displays `trailing`. Size the app's icons
directly. `defaultIconSize` applies to icons the menu draws itself.

| What needs adjustment? | Where to change it |
| --- | --- |
| Space around a list item or between its parts | `style.itemPadding` and `style.itemChildrenGap` |
| Outside a row or between cells | `rowStyle.padding` and `rowStyle.childrenGap`. The gap belongs to no cell. |
| Inside each cell | `rowStyle.smallItemPadding` or `mediumItemPadding`. Use `rowStyle.itemChildrenGap` between a medium cell's icon and title. |
| Cell typography | `rowStyle.titleStyle` merges over the item's title style or the menu title style. The resolved foreground supplies the color. |

Check local `padding` and `childrenGap` overrides on the row and its
children before editing the theme.

### Lines and group breaks

- `dividersBetweenItems` adds horizontal lines between adjacent entries.
  `dividerIndent` and `dividerEndIndent` inset them from the start and end.
- A row inherits that switch unless it sets `dividersBetweenChildren`.
  The two indents on `rowStyle` shorten vertical lines at the top and
  bottom. Both orientations share `dividerColor` and `dividerThickness`.
- Insert `SmartContextMenuItem.separator()` between groups for a band.
  `separatorThickness` sets its height in a list or width in a row.
  `separatorColor` fills it. A supplied `child` replaces the band.
  Automatic dividers skip the edges next to a separator.

## Style navigation icons and disabled items

- Replace the submenu arrow with `style.submenuIcon` and the Back arrow
  with `style.backButtonStyle.icon`. The default arrows follow the reading
  direction. Check custom replacements in RTL.
- `style.defaultIconColor` colors the submenu and Back arrows. The Back
  button's `foregroundColor` takes precedence. A disabled submenu arrow
  uses `style.disabledForegroundColor`. To recolor an app-supplied icon,
  check the item's foreground and the icon's own `color`.
- Use `style.disabledBackgroundColor` for a fill behind disabled items,
  including tinted ones. By default they have no fill. Compare a disabled
  action with a hovered enabled action so the two remain distinguishable.

## Status items and Back

Keep the app's translated strings in the theme or menu’s `labels`. For example, change
`labels.back` for the wording and `backButtonStyle` for its appearance.
The default spinner follows menu brightness. This Cupertino app opts
into its own indicator and icons and uses its accent for Back.

```dart
SmartContextMenuStyle submenuDetails(
  SmartContextMenuStyle style,
  Color accent,
) {
  return style.copyWith(
    statusStyle: style.statusStyle.copyWith(
      titleAlign: TextAlign.start,
      loadingIndicator: const CupertinoActivityIndicator(radius: 9),
      errorIcon: CupertinoIcons.wifi_exclamationmark,
      retryIcon: CupertinoIcons.arrow_clockwise,
      emptyIcon: CupertinoIcons.tray,
    ),
    backButtonStyle: style.backButtonStyle.copyWith(
      foregroundColor: accent,
      highlightColor: accent.withValues(alpha: 0.12),
    ),
  );
}
```

- In a list, a status item's `trailing` replaces its indicator. In a row,
  the indicator occupies the leading slot and the default labels come
  from `rowLoading`, `rowError`, `rowRetry` and `rowEmpty`. A status
  `child` replaces the entire layout.
- A standalone `.error()` shows the error icon. A failed load that the
  menu can retry uses the retry icon. Changing the icon cannot add retry
  behavior. The loading widget also appears in loading submenus and pages.
  Size it explicitly and use `loaderVerticalPadding` for the space around it.
- The pinned Back button always has a divider below it. Its
  `foregroundColor` colors both text and icon. Its `decoration` takes
  priority over its fill and corner radius.

## Terminal — keep custom content responsive

The Terminal example pairs a dark surface with a green monospaced
`titleStyle`, a dimmer `disabledForegroundColor`, a red `destructiveColor`
and a translucent `highlightColor`. Use a font registered in the app.
An item's `tintColor` takes priority over the destructive tint. Disabled
tinted items retain a dimmed tint. Use `state.foregroundColor` in custom
content to preserve these distinctions.

For a command history entry, tapping the label opens its details. A
separate button copies the command. Pass the effective menu style, the
app's localized labels and its existing callbacks.

```dart
SmartContextMenuSimpleItem commandItem({
  required SmartContextMenuStyle style,
  required String command,
  required String copyLabel,
  required bool enabled,
  required VoidCallback openDetails,
  required VoidCallback copyCommand,
}) {
  return SmartContextMenuItem.simple(
    title: command,
    isDisabled: !enabled,
    onTap: openDetails,
    customBuilder: (context, state) {
      final color = state.foregroundColor;
      final active = state.isPressed || state.isHovered;
      return Row(
        children: [
          Expanded(
            child: Text(
              command,
              maxLines: style.titleMaxLines,
              overflow: TextOverflow.ellipsis,
              style: style.titleStyle.copyWith(
                color: color,
                decoration: active ? TextDecoration.underline : null,
                decorationColor: color,
              ),
            ),
          ),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: state.isDisabled ? null : copyCommand,
            child: Icon(
              CupertinoIcons.doc_on_doc,
              color: color,
              semanticLabel: copyLabel,
            ),
          ),
        ],
      );
    },
  );
}
```

The menu still applies item padding and the highlight behind the builder.
The builder replaces the built-in content, including the submenu chevron.
If you reuse it in a row, check `state.rowSize` and provide a layout
that fits a cell. A mouse press can set both pointer flags at once.

Verify that hovering or pressing the command underlines it, then moving
away clears the underline. Tapping Copy should run only `copyCommand`
and leave the menu open. Tapping the command should run `openDetails`
and close the menu. Disable both actions together when required, since
an interactive child handles its own taps.
