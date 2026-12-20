# Item styles and states

Start with the effective config for the target menu. Use the built-in
layout for a title with a leading icon or trailing value. Reach for
`customBuilder` when the content needs a different layout or has to
react to the item's pointer state.

## Compact — fit a row above a list

The Compact example fits five icon cells above a list at a menu width
of 190. Treat that width as a starting point. Check the actual touch
targets after padding, dividers and screen constraints. Widen the menu
or move actions to the list if the cells are too small.

```dart
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

SmartContextMenuConfig compactMenu(SmartContextMenuConfig base) {
  final style = base.style;
  return base.copyWith(
    menuWidth: 190,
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

## Status items and Back

Keep the app's translated strings in `config.labels`. For example, change
`labels.back` for the wording and `backButtonStyle` for its appearance.
Apply these changes to the existing style with the app's accent color.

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
