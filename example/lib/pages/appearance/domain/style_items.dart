// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../core/data/demo_loader.dart';
import '../../../core/ui/demo_notice.dart';
import '../ui/widgets/titled_separator.dart';
import 'appearance_actions.dart';

/// The same items in most presets, so the difference in style is seen:
/// icons, a submenu, an item that loads, a disabled item, a separator
/// and a destructive item.
List<SmartContextMenuItem> sampleItems(DemoLoader loader) => [
  actionItem('Copy', CupertinoIcons.doc_on_doc),
  SmartContextMenuItem.submenu(
    title: 'Share',
    leading: const Icon(CupertinoIcons.share),
    children: [
      actionItem('Messages', CupertinoIcons.chat_bubble),
      actionItem('Mail', CupertinoIcons.mail),
    ],
  ),
  SmartContextMenuItem.async(
    asyncItem: () async {
      await loader.load('Pin');
      return actionItem('Pin', CupertinoIcons.pin);
    },
  ),
  actionItem('Archive', CupertinoIcons.archivebox, isDisabled: true),
  SmartContextMenuItem.separator(),
  actionItem('Delete', CupertinoIcons.delete, isDestructive: true),
];

/// A row of small cells, icons only, above a short list.
List<SmartContextMenuItem> compactItems() => [
  SmartContextMenuItem.row(
    size: SmartContextMenuRowSize.small,
    children: [
      actionItem('Copy', CupertinoIcons.doc_on_doc),
      actionItem('Share', CupertinoIcons.share),
      actionItem('Pin', CupertinoIcons.pin),
      actionItem('Star', CupertinoIcons.star),
      actionItem('Delete', CupertinoIcons.delete, isDestructive: true),
    ],
  ),
  actionItem('Rename', CupertinoIcons.pencil),
  actionItem('Duplicate', CupertinoIcons.plus_square_on_square),
  actionItem('Move', CupertinoIcons.folder),
  actionItem('Tags', CupertinoIcons.tag),
  actionItem('Info', CupertinoIcons.info),
];

/// A band between action groups and a titled separator above Delete.
List<SmartContextMenuItem> separatorItems() => [
  actionItem('Reply', CupertinoIcons.reply),
  actionItem('Copy', CupertinoIcons.doc_on_doc),
  actionItem('Pin', CupertinoIcons.pin),
  SmartContextMenuItem.separator(),
  actionItem('Share', CupertinoIcons.share),
  SmartContextMenuItem.separator(child: const TitledSeparator('Danger zone')),
  actionItem('Delete', CupertinoIcons.delete, isDestructive: true),
];

/// Icons in colored squares as their own `leading` widgets: the menu
/// leaves the colors of a widget as they are.
List<SmartContextMenuItem> colorfulItems() => [
  _tile('Copy', CupertinoIcons.doc_on_doc, CupertinoColors.systemBlue),
  SmartContextMenuItem.submenu(
    title: 'Share',
    leading: _square(CupertinoIcons.share, CupertinoColors.systemGreen),
    children: [
      _tile(
        'Messages',
        CupertinoIcons.chat_bubble,
        CupertinoColors.systemGreen,
      ),
      _tile('Mail', CupertinoIcons.mail, CupertinoColors.systemBlue),
    ],
  ),
  _tile('Pin', CupertinoIcons.pin, CupertinoColors.systemOrange),
  _tile('Favorite', CupertinoIcons.heart, CupertinoColors.systemPink),
  _tile('Archive', CupertinoIcons.archivebox, CupertinoColors.systemIndigo),
  _tile('Delete', CupertinoIcons.delete, CupertinoColors.systemRed),
];

/// The commands of a terminal, in lower case.
List<SmartContextMenuItem> terminalItems() => [
  actionItem('copy', CupertinoIcons.doc_on_doc),
  SmartContextMenuItem.submenu(
    title: 'share',
    leading: const Icon(CupertinoIcons.share),
    children: [
      actionItem('messages', CupertinoIcons.chat_bubble),
      actionItem('mail', CupertinoIcons.mail),
    ],
  ),
  actionItem('pin', CupertinoIcons.pin),
  actionItem('archive', CupertinoIcons.archivebox, isDisabled: true),
  SmartContextMenuItem.separator(),
  actionItem('rm -rf', CupertinoIcons.delete, isDestructive: true),
];

/// The same actions as text only.
List<SmartContextMenuItem> glowItems() => [
  _text('Copy'),
  SmartContextMenuItem.submenu(
    title: 'Share',
    children: [_text('Messages'), _text('Mail')],
  ),
  _text('Rename'),
  _text('Duplicate'),
  _text('Archive', isDisabled: true),
  SmartContextMenuItem.separator(),
  _text('Delete', isDestructive: true),
];

SmartContextMenuSimpleItem _tile(String title, IconData icon, Color color) {
  return actionItem(title, icon, leading: _square(icon, color));
}

Widget _square(IconData icon, Color color) {
  return Container(
    width: 28,
    height: 28,
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.all(Radius.circular(7)),
    ),
    child: Icon(icon, size: 17, color: CupertinoColors.white),
  );
}

SmartContextMenuSimpleItem _text(
  String title, {
  bool isDestructive = false,
  bool isDisabled = false,
}) {
  return SmartContextMenuItem.simple(
    title: title,
    isDestructive: isDestructive,
    isDisabled: isDisabled,
    onTap: () => DemoNotice.show('$title (demo only)'),
  );
}
