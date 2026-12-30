# Actions and rows

Use `.simple()` for a command. To put several commands side by side, pass
those same items to `.row(children: ...)`. Each cell keeps its own action,
enabled state and closing behavior. Keep the app's callbacks and localize
the sample labels.

## Design guidelines

| User request | Layout |
| --- | --- |
| “Add Copy, Share, Pin and Delete.” | Use a vertical list in that order. |
| “Copy and Share are the actions I use most.” | Suggest a top row for Copy and Share with the remaining actions below. Keep the list until the user chooses the row. |
| “Put Copy and Share side by side.” | Build a row for those actions and keep the remaining actions in their original order. |
| “Make the icons smaller.” | Keep the current grouping and order. |

- Give each icon action a `leading` and a localized `title`. Use `small`
  for familiar icons such as bold and italic. Choose `medium` when the
  visible label helps distinguish actions, such as Copy and Copy link.
- At the default `menuWidth` of 250, start with up to five equal cells
  for touch. That leaves 50 logical pixels each before row padding, gaps
  and dividers. Check the narrowest cell on the smallest supported screen,
  especially with unequal flex values. If space is tight, widen the menu
  where possible or suggest moving an action to the list.

## Group actions under headings

Use `.separator(child: ...)` for a section heading. It has no action or
press highlight. A disabled command would still look like an action.
Here the app supplies localized headings, a readable text style and two
lists of actions filtered by permission. Use the result as the menu's
`items` or a submenu's `children`.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

List<SmartContextMenuItem> groupedActions({
  required String shareLabel,
  required String manageLabel,
  required TextStyle headingStyle,
  required List<SmartContextMenuItem> share,
  required List<SmartContextMenuItem> manage,
}) {
  if (share.isEmpty && manage.isEmpty) return [];

  SmartContextMenuSeparatorItem heading(String label) {
    return SmartContextMenuItem.separator(
      child: Semantics(
        header: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(label, style: headingStyle),
        ),
      ),
    );
  }

  return [heading(shareLabel), ...share, heading(manageLabel), ...manage];
}
```

A heading can start a list, just below Back in a submenu. A plain band
appears only between entries. Consecutive separators collapse to the
last one with a child, or the first band if all are plain. Trailing
separators disappear. Try hiding Share's actions, then Manage's. Only
the heading for the remaining group should appear.

The early return keeps the root menu from opening with just separators
when both groups are empty.

## Mix a row with a list

Pass `fileActions(...)` as the menu's `items`. Supply icons from the app.
The default `SmartContextMenuRowSize.medium` places each icon above its
title. Give the longer “Copy link” label twice the width of “Copy” and
keep Delete separate so the user can see which action is destructive.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

List<SmartContextMenuItem> fileActions({
  required Widget copyIcon,
  required Widget linkIcon,
  required VoidCallback copy,
  required VoidCallback copyLink,
  required bool canCopyLink,
  required Future<void> Function() confirmDelete,
}) {
  final actions = <SmartContextMenuRowEntry>[
    SmartContextMenuItem.simple(title: 'Copy', leading: copyIcon, onTap: copy),
    SmartContextMenuRowFlex(
      flex: 2,
      child: SmartContextMenuItem.simple(
        title: 'Copy link',
        leading: linkIcon,
        isDisabled: !canCopyLink,
        onTap: copyLink,
      ),
    ),
  ];
  return [
    SmartContextMenuItem.row(children: actions),
    SmartContextMenuItem.separator(),
    SmartContextMenuItem.simple(
      title: 'Delete',
      isDestructive: true,
      onTap: confirmDelete,
    ),
  ];
}
```

- A simple item starts closing the menu before calling `onTap` by default.
  Avoid an extra `Navigator.pop` to dismiss it. The app's `confirmDelete`
  handles confirmation and deletion. `isDestructive` only changes the color.
- Use `isDisabled: true` to keep an unavailable command visible. Omitting
  `onTap` alone leaves a simple item that still closes the menu. Omit the
  entire item when it should be hidden.
- Use `List<SmartContextMenuRowEntry>` for a list of cells built in advance.
  For a helper that returns a simple cell, keep the concrete return type
  `SmartContextMenuSimpleItem`. The broader `SmartContextMenuItem` also
  permits rows, which cannot be nested.
- A plain `.separator()` draws a horizontal band between list entries or
  a vertical band between cells. Leading and trailing bands disappear.
  Use `dividersBetweenChildren: true` on a row for lines between its cells.

## Stack single-cell rows for a compact vertical menu

For a narrow column with Reply, Forward, Delete, Copy, Edit, Star and
Info each centered below its icon, use the default `medium` size. Keep
the app's actions in order, each with a `leading` icon and localized
`title`. Here `actions` is a `List<SmartContextMenuRowEntry>` and `base`
is the menu's effective config. Start with a width that fits the longest
label and check it at the app's supported text scales.

```dart
final config = base.copyWith(menuWidth: 96);
final items = [
  for (final action in actions) SmartContextMenuItem.row(children: [action]),
];
```

Pass `config` and `items` to the existing menu. Each action keeps its
callback and closing behavior. To show only the icons, set
`size: SmartContextMenuRowSize.small` on each row.

### Icon-only zoom controls

For repeated zoom adjustments, set `closeOnTap: false` on both actions.

```dart
import 'package:flutter/widgets.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

Widget zoomMenu(
  BuildContext context, {
  required Widget child,
  required VoidCallback zoomIn,
  required VoidCallback zoomOut,
}) {
  final actions = [
    SmartContextMenuItem.simple(
      title: 'Zoom in',
      leading: const ExcludeSemantics(child: Text('+')),
      closeOnTap: false,
      onTap: zoomIn,
    ),
    SmartContextMenuItem.simple(
      title: 'Zoom out',
      leading: const ExcludeSemantics(child: Text('−')),
      closeOnTap: false,
      onTap: zoomOut,
    ),
  ];
  return SmartContextMenu(
    config: SmartContextMenuTheme.of(context).config.copyWith(menuWidth: 80),
    items: [
      for (final action in actions)
        SmartContextMenuItem.row(
          size: SmartContextMenuRowSize.small,
          children: [action],
        ),
    ],
    child: child,
  );
}
```

In a small cell, `leading` is visible and `title` supplies the semantic
label. Exclude the decorative symbol's own semantics so the label contains
“Zoom in” only once, without an extra “+”. Without a `leading`, the title
is visible. Neither size displays `trailing`. If a value must change while
the menu stays open, use a `.listenable()` cell. The preview itself is a
snapshot of the child.

## Navigate a submenu

The pinned Back item returns one level and keeps the menu open. A back
swipe goes right in LTR and left in RTL. A short, slow swipe snaps back
to the current level. To disable the gesture across the menu, use
`base.copyWith(enableSwipeBack: false)` on its effective config. Back
remains available.

System Back and the screen reader dismiss action on an item return one
level at a time and close the root menu. To close the entire menu from
any level, call `controller.close()`.

| Where the drag starts | Default behavior in a submenu |
| --- | --- |
| A list item or Back | Swipe toward the trailing edge to return to the parent. |
| A row | Drag horizontally across cells to select on release. Set `enableSwipeBack: true` on that row to allow a back swipe there too. The menu's setting must also be enabled. |

Keep cells in logical order. The menu follows the route's `Directionality`
for row order, default navigation chevrons and submenu transitions. In RTL
the first cell is on the right. Reversing `children` manually flips it twice.
Check custom arrows separately.

## Check layout and interaction

- Rows stay on one line. Check the narrowest supported screen and large
  text. If the layout allows, split crowded actions across rows in order.
  Each row divides its width independently, so a shorter final row has
  wider cells.
- In the open menu, press Copy, drag to Copy link and release. Only the
  enabled cell under the release should run. Repeat with Copy link disabled
  and verify that the menu stays open. Drag across the separator to Delete
  and check that the app asks for confirmation once.
- Open a long submenu in each reading direction. Scroll the list vertically,
  then swipe back from a list item. Neither gesture should run a command.
  Repeat the back swipe from a row and check whether the row should select
  a cell or return to the parent. Try the pinned Back item as well.
- Tap both zoom controls without reopening the menu. Check the semantics
  tree for “Zoom in” and “Zoom out” even though only the symbols are visible.
  For multiple cells in one row, also check whether each action receives
  focus separately. A single semantics node can contain several labels.
