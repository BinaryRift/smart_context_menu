// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../core/data/demo_loader.dart';
import '../../../core/ui/demo_notice.dart';
import '../../../resources/app_theme/tint_colors.dart';
import '../ui/appearance_styles.dart';
import '../ui/widgets/inbox_item_content.dart';
import '../ui/widgets/tag_color_row.dart';
import '../ui/widgets/titled_separator.dart';
import 'appearance_actions.dart';

/// Items with their own content: a row of buttons and two lines of text,
/// items tinted with their own colors and a separator with a title; the
/// preset adds dividers between the items.
List<SmartContextMenuItem> customContentItems(
  ValueNotifier<Color> tagColor,
) => [
  actionItem('Rename', CupertinoIcons.pencil),
  SmartContextMenuItem.separator(child: const TitledSeparator('Organize')),
  actionItem(
    'Favorite',
    CupertinoIcons.heart,
    tintColor: readableTint(CupertinoColors.systemPurple),
  ),
  actionItem(
    'Mark as done',
    CupertinoIcons.checkmark_circle,
    tintColor: readableTint(CupertinoColors.systemGreen),
  ),
  // The buttons handle their own taps. The item has no action and does
  // not close the menu, so it is not highlighted and a tap next to the
  // buttons does nothing.
  SmartContextMenuItem.simple(
    closeOnTap: false,
    customBuilder: (context, state) =>
        TagColorRow(selected: tagColor, foregroundColor: state.foregroundColor),
  ),
  SmartContextMenuItem.simple(
    onTap: () => DemoNotice.show('Version history (demo only)'),
    customBuilder: (context, state) => Row(
      children: [
        Icon(CupertinoIcons.clock, color: state.foregroundColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Version history',
                style: TextStyle(fontSize: 17, color: state.foregroundColor),
              ),
              Text(
                'Edited 5 minutes ago',
                style: TextStyle(
                  fontSize: 13,
                  color: state.foregroundColor.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  ),
  SmartContextMenuItem.separator(),
  actionItem('Delete', CupertinoIcons.delete, isDestructive: true),
];

const _tagColors = {
  'Red': CupertinoColors.systemRed,
  'Orange': CupertinoColors.systemOrange,
  'Green': CupertinoColors.systemGreen,
  'Blue': CupertinoColors.systemBlue,
  'Purple': CupertinoColors.systemPurple,
};

/// Rows in their own style, see [styledRowStyle]: a cell with a badge,
/// a wider cell, and a row of colors to tag with; the preset adds dividers
/// between the items and the cells.
List<SmartContextMenuItem> styledRowItems(ValueNotifier<Color> tagColor) => [
  SmartContextMenuItem.row(
    children: [
      SmartContextMenuItem.simple(
        title: 'Inbox',
        onTap: () => DemoNotice.show('Inbox (demo only)'),
        customBuilder: (context, state) =>
            InboxItemContent(state: state, unread: 3),
      ),
      actionItem('Flag', CupertinoIcons.flag),
      SmartContextMenuRowFlex(
        flex: 2,
        child: actionItem('Mark as Read', CupertinoIcons.envelope_open),
      ),
    ],
  ),
  // Built-in cells instead of the own buttons of Custom content: they are
  // highlighted and picked by drag-to-select like other items.
  SmartContextMenuItem.row(
    size: SmartContextMenuRowSize.small,
    dividersBetweenChildren: false,
    padding: const EdgeInsets.all(4),
    children: [
      for (final MapEntry(key: name, value: color) in _tagColors.entries)
        SmartContextMenuItem.listenable(
          listenable: tagColor,
          builder: () => SmartContextMenuItem.simple(
            title: name,
            leading: Icon(
              tagColor.value == color
                  ? CupertinoIcons.checkmark_circle_fill
                  : CupertinoIcons.circle_fill,
            ),
            tintColor: readableTint(color),
            closeOnTap: false,
            onTap: () => tagColor.value = color,
          ),
        ),
    ],
  ),
  actionItem('Move', CupertinoIcons.folder),
  actionItem('Delete', CupertinoIcons.delete, isDestructive: true),
];

/// A row of medium cells above the list in the Paper preset.
List<SmartContextMenuItem> paperItems() => [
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
      actionItem('Pin', CupertinoIcons.pin),
    ],
  ),
  actionItem('Rename', CupertinoIcons.pencil),
  actionItem('Move', CupertinoIcons.folder),
  actionItem('Archive', CupertinoIcons.archivebox, isDisabled: true),
  SmartContextMenuItem.separator(),
  actionItem('Delete', CupertinoIcons.delete, isDestructive: true),
];

/// Items in Russian, with the strings the menu shows itself in Russian too.
///
/// [failingLoader] fails every other time, so the first load shows the error
/// and the retry; the archive is an empty submenu with the back item.
List<SmartContextMenuItem> russianItems(DemoLoader failingLoader) => [
  _russianAction('Копировать', CupertinoIcons.doc_on_doc),
  SmartContextMenuItem.submenu(
    title: 'Поделиться',
    leading: const Icon(CupertinoIcons.share),
    children: [
      _russianAction('Сообщения', CupertinoIcons.chat_bubble),
      _russianAction('Почта', CupertinoIcons.mail),
    ],
  ),
  SmartContextMenuItem.async(
    asyncItem: () async {
      await failingLoader.load('Закрепить');
      return _russianAction('Закрепить', CupertinoIcons.pin);
    },
  ),
  SmartContextMenuItem.asyncSubmenu(
    title: 'Архив',
    leading: const Icon(CupertinoIcons.archivebox),
    asyncChildren: () async {
      await Future<void>.delayed(demoLoadDelay);
      return [];
    },
  ),
  SmartContextMenuItem.separator(),
  _russianAction('Удалить', CupertinoIcons.delete, isDestructive: true),
];

SmartContextMenuSimpleItem _russianAction(
  String title,
  IconData icon, {
  bool isDestructive = false,
}) => actionItem(
  title,
  icon,
  isDestructive: isDestructive,
  notice: '$title (только демонстрация)',
);

/// Loading, error and empty items with the icons of the preset.
///
/// [failingLoader] fails every other time, so the first load shows
/// the error and the retry.
List<SmartContextMenuItem> statusItems(DemoLoader failingLoader) => [
  SmartContextMenuItem.loading(title: 'Syncing'),
  SmartContextMenuItem.async(
    asyncItem: () async {
      await failingLoader.load('Pin');
      return actionItem('Pin', CupertinoIcons.pin);
    },
  ),
  SmartContextMenuItem.asyncSubmenu(
    title: 'Archive',
    leading: const Icon(CupertinoIcons.archivebox),
    asyncChildren: () async {
      await Future<void>.delayed(demoLoadDelay);
      return [];
    },
  ),
];
