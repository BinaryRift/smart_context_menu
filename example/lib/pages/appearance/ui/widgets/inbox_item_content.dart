// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../appearance_styles.dart';
import 'count_badge.dart';

/// The Inbox icon, unread count and label in a list or a row cell.
final class InboxItemContent extends StatelessWidget {
  final SmartContextMenuItemState state;
  final int unread;

  const InboxItemContent({
    super.key,
    required this.state,
    required this.unread,
  });

  @override
  Widget build(BuildContext context) {
    const icon = Icon(CupertinoIcons.tray);
    final badge = CountBadge(count: unread);
    final title = Text(
      'Inbox',
      textAlign: state.rowSize == null ? TextAlign.start : TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: SmartContextMenuDefaults.titleStyle
          .merge(state.rowSize == null ? null : styledRowStyle.titleStyle)
          .copyWith(color: state.foregroundColor),
    );
    final iconWithBadge = Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        PositionedDirectional(top: -6, start: 14, child: badge),
      ],
    );

    return IconTheme.merge(
      data: IconThemeData(color: state.foregroundColor),
      child: switch (state.rowSize) {
        null => Row(
          children: [
            icon,
            const SizedBox(width: SmartContextMenuDefaults.itemChildrenGap),
            Expanded(child: title),
            badge,
          ],
        ),
        // Only the built-in content is centered in its cell, at the top.
        SmartContextMenuRowSize.small => Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          // The built-in content labels an icon without a title, own
          // content labels itself.
          child: Semantics(label: 'Inbox', child: iconWithBadge),
        ),
        SmartContextMenuRowSize.medium => Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconWithBadge,
              const SizedBox(
                height: SmartContextMenuDefaults.rowItemChildrenGap,
              ),
              title,
            ],
          ),
        ),
      },
    );
  }
}
