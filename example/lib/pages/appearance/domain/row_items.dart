// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../ui/appearance_styles.dart';
import '../ui/widgets/wide_row_icon.dart';
import 'appearance_actions.dart';

/// The most used actions as a row above the usual list.
List<SmartContextMenuItem> quickActionItems() => [
  SmartContextMenuItem.row(
    children: [
      actionItem('Copy', CupertinoIcons.doc_on_doc),
      SmartContextMenuItem.submenu(
        title: 'Share',
        leading: const Icon(CupertinoIcons.share),
        children: [
          actionItem('Messages', CupertinoIcons.chat_bubble),
          actionItem('Mail', CupertinoIcons.mail),
        ],
      ),
      actionItem('Delete', CupertinoIcons.delete, isDestructive: true),
    ],
  ),
  actionItem('Pin', CupertinoIcons.pin),
  actionItem('Select', CupertinoIcons.checkmark_circle),
  actionItem('Rename', CupertinoIcons.pencil),
];

/// A menu of rows only: eight small cells in two rows, a separator and
/// a row of medium cells.
List<SmartContextMenuItem> onlyRowItems() => [
  SmartContextMenuItem.row(
    size: SmartContextMenuRowSize.small,
    children: [
      for (final (:title, :icon) in formattingActions) actionItem(title, icon),
    ],
  ),
  SmartContextMenuItem.row(
    size: SmartContextMenuRowSize.small,
    children: [
      for (final (:title, :icon) in alignmentActions) actionItem(title, icon),
    ],
  ),
  SmartContextMenuItem.separator(),
  SmartContextMenuItem.row(
    children: [
      for (final (:title, :icon) in clipboardActions) actionItem(title, icon),
    ],
  ),
];

/// One icon per row, with the title kept for screen readers.
List<SmartContextMenuItem> verticalToolbarItems() {
  SmartContextMenuRowItem tool(AppearanceAction action) {
    return SmartContextMenuItem.row(
      size: SmartContextMenuRowSize.small,
      children: [actionItem(action.title, action.icon)],
    );
  }

  return [
    for (final action in formattingActions) tool(action),
    SmartContextMenuItem.separator(),
    for (final action in clipboardActions) tool(action),
  ];
}

/// Seven small cells in one row of a wider menu, see [wideRowMenuWidth],
/// and a submenu of one row of medium cells.
List<SmartContextMenuItem> wideRowItems() => [
  SmartContextMenuItem.row(
    size: SmartContextMenuRowSize.small,
    children: [
      for (final (:title, :icon) in drawingToolActions)
        actionItem(title, icon, leading: WideRowIcon(icon)),
      SmartContextMenuItem.submenu(
        title: 'Shapes',
        leading: const WideRowIcon(CupertinoIcons.square_on_circle),
        children: [
          SmartContextMenuItem.row(
            children: [
              for (final (:title, :icon) in shapeActions)
                actionItem(title, icon, leading: WideRowIcon(icon)),
            ],
          ),
        ],
      ),
    ],
  ),
];
