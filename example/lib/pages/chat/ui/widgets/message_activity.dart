// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import 'person_avatar.dart';

/// Replaces the submenu's standard title and chevron with a count and avatars.
final class ReactionSummary extends StatelessWidget {
  final String title;
  final List<String> names;
  final SmartContextMenuStyle style;
  final Color color;

  const ReactionSummary({
    super.key,
    required this.title,
    required this.names,
    required this.style,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(CupertinoIcons.heart, color: color, size: style.defaultIconSize),
        SizedBox(width: style.itemChildrenGap),
        Expanded(
          child: Text(title, style: style.titleStyle.copyWith(color: color)),
        ),
        SizedBox(width: style.itemChildrenGap),
        ExcludeSemantics(
          child: Stack(
            children: [
              for (final (index, name) in names.indexed)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: index * 16.0),
                  child: PersonAvatar(name: name, size: 24),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One viewer, including people who did not react.
final class MessageViewerTile extends StatelessWidget {
  final String name;
  final String viewedAt;
  final String? reaction;
  final TextStyle titleStyle;

  const MessageViewerTile({
    super.key,
    required this.name,
    required this.viewedAt,
    required this.reaction,
    required this.titleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final detail = titleStyle.copyWith(
      fontSize: (titleStyle.fontSize ?? 17) * 0.8,
      color: titleStyle.color?.withValues(alpha: 0.7),
    );
    return Row(
      children: [
        ExcludeSemantics(child: PersonAvatar(name: name, size: 30)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                style: titleStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(viewedAt, style: detail),
            ],
          ),
        ),
        if (reaction case final emoji?) ...[
          const SizedBox(width: 8),
          Text(emoji, style: titleStyle.copyWith(fontSize: 22)),
        ],
      ],
    );
  }
}
