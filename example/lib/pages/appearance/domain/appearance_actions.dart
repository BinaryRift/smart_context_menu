// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../core/ui/demo_notice.dart';

typedef AppearanceAction = ({String title, IconData icon});

const formattingActions = <AppearanceAction>[
  (title: 'Bold', icon: CupertinoIcons.bold),
  (title: 'Italic', icon: CupertinoIcons.italic),
  (title: 'Underline', icon: CupertinoIcons.underline),
  (title: 'Strikethrough', icon: CupertinoIcons.strikethrough),
];

const alignmentActions = <AppearanceAction>[
  (title: 'Align Left', icon: CupertinoIcons.text_alignleft),
  (title: 'Center', icon: CupertinoIcons.text_aligncenter),
  (title: 'Align Right', icon: CupertinoIcons.text_alignright),
  (title: 'Justify', icon: CupertinoIcons.text_justify),
];

const clipboardActions = <AppearanceAction>[
  (title: 'Cut', icon: CupertinoIcons.scissors),
  (title: 'Copy', icon: CupertinoIcons.doc_on_doc),
  (title: 'Paste', icon: CupertinoIcons.doc_on_clipboard),
];

const drawingToolActions = <AppearanceAction>[
  (title: 'Pen', icon: CupertinoIcons.pencil),
  (title: 'Brush', icon: CupertinoIcons.paintbrush),
  (title: 'Scribble', icon: CupertinoIcons.scribble),
  (title: 'Lasso', icon: CupertinoIcons.lasso),
  (title: 'Text', icon: CupertinoIcons.textformat),
  (title: 'Eyedropper', icon: CupertinoIcons.eyedropper),
];

const shapeActions = <AppearanceAction>[
  (title: 'Square', icon: CupertinoIcons.square),
  (title: 'Circle', icon: CupertinoIcons.circle),
  (title: 'Triangle', icon: CupertinoIcons.triangle),
  (title: 'Hexagon', icon: CupertinoIcons.hexagon),
  (title: 'Star', icon: CupertinoIcons.star),
];

/// A demo action shared by the presets on the Appearance page.
SmartContextMenuSimpleItem actionItem(
  String title,
  IconData icon, {
  bool isDestructive = false,
  bool isDisabled = false,
  Color? tintColor,
  Widget? leading,
  String? notice,
}) {
  return SmartContextMenuItem.simple(
    title: title,
    leading: leading ?? Icon(icon),
    isDestructive: isDestructive,
    isDisabled: isDisabled,
    tintColor: tintColor,
    onTap: () => DemoNotice.show(notice ?? '$title (demo only)'),
  );
}
