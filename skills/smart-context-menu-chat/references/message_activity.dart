// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

/// Totals count distinct viewers. Only the avatar preview needs user IDs.
typedef ActivitySummary = ({
  int viewerCount,
  int reactedCount,
  List<String> reactorIds,
});

typedef MessageViewer = ({
  String userId,
  String name,
  String viewedAtLabel,
  String? reaction,
});

typedef ViewerPage = ({List<MessageViewer> viewers, String? nextCursor});

/// Bind both loaders to the same message when building its menu.
SmartContextMenuItem? messageActivityItem({
  required bool isMine,
  required bool canViewActivity,
  required SmartContextMenuStyle style,
  required String seenByLabel,
  required String Function(int reacted, int total) reactedLabel,
  required String emptyLabel,
  required Widget Function(String userId) avatarFor,
  required Future<ViewerPage> Function(String? cursor, int limit) loadViewers,
  ActivitySummary? summary,
  Future<ActivitySummary> Function()? loadSummary,
}) {
  if (!isMine || !canViewActivity) return null;

  Future<List<SmartContextMenuItem>> loadPage(
    SmartContextMenuPagingMetadata metadata,
  ) async {
    final page = await loadViewers(metadata.nextCursor, metadata.limit);
    final cursor = page.nextCursor;
    final next = cursor == null ? null : metadata.copyWith(nextCursor: cursor);
    return [
      for (final (index, viewer) in page.viewers.indexed)
        SmartContextMenuItem.simple(
          title: viewer.name,
          closeOnTap: false,
          pagingMetadata: index == page.viewers.length - 1 ? next : null,
          customBuilder: (context, state) => MessageViewerTile(
            viewer: viewer,
            avatar: avatarFor(viewer.userId),
            titleStyle: style.titleStyle.copyWith(color: state.foregroundColor),
          ),
        ),
    ];
  }

  SmartContextMenuPagingSubmenuItem submenu(ActivitySummary data) {
    final reacted = data.reactedCount > 0;
    final title = reacted
        ? reactedLabel(data.reactedCount, data.viewerCount)
        : seenByLabel;

    Widget reactionSummary(
      BuildContext context,
      SmartContextMenuItemState state,
    ) {
      final color = state.foregroundColor;
      return Row(
        children: [
          Icon(
            Icons.favorite_border,
            color: color,
            size: style.defaultIconSize,
          ),
          SizedBox(width: style.itemChildrenGap),
          Expanded(
            child: Text(title, style: style.titleStyle.copyWith(color: color)),
          ),
          if (data.reactorIds.isNotEmpty) ...[
            SizedBox(width: style.itemChildrenGap),
            ReactionAvatars(ids: data.reactorIds, avatarFor: avatarFor),
          ],
        ],
      );
    }

    return SmartContextMenuItem.pagingSubmenu(
      title: title,
      leading: const Icon(Icons.done_all),
      trailing: Text('${data.viewerCount}'),
      customBuilder: reacted ? reactionSummary : null,
      initialMetadata: const SmartContextMenuPagingMetadata(limit: 20),
      asyncPagingChildren: loadPage,
      empty: SmartContextMenuItem.empty(title: emptyLabel),
    );
  }

  if (summary != null) return submenu(summary);
  if (loadSummary == null) return null;
  return SmartContextMenuItem.async(
    loading: SmartContextMenuItem.loading(title: seenByLabel),
    asyncItem: () async => submenu(await loadSummary()),
  );
}

class ReactionAvatars extends StatelessWidget {
  const ReactionAvatars({
    super.key,
    required this.ids,
    required this.avatarFor,
  });

  final List<String> ids;
  final Widget Function(String userId) avatarFor;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        children: [
          for (final (index, id) in ids.toSet().take(3).indexed)
            Padding(
              padding: EdgeInsetsDirectional.only(start: index * 16.0),
              child: SizedBox.square(dimension: 24, child: avatarFor(id)),
            ),
        ],
      ),
    );
  }
}

class MessageViewerTile extends StatelessWidget {
  const MessageViewerTile({
    super.key,
    required this.viewer,
    required this.avatar,
    required this.titleStyle,
  });

  final MessageViewer viewer;
  final Widget avatar;
  final TextStyle titleStyle;

  @override
  Widget build(BuildContext context) {
    final reaction = viewer.reaction;
    final detail = titleStyle.copyWith(
      fontSize: (titleStyle.fontSize ?? 17) * 0.8,
      color: titleStyle.color?.withValues(alpha: 0.7),
    );
    return Row(
      children: [
        ExcludeSemantics(child: SizedBox.square(dimension: 30, child: avatar)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                viewer.name,
                style: titleStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                children: [
                  Icon(
                    reaction == null ? Icons.done_all : Icons.favorite_border,
                    color: detail.color,
                    size: detail.fontSize,
                  ),
                  const SizedBox(width: 4),
                  Expanded(child: Text(viewer.viewedAtLabel, style: detail)),
                ],
              ),
            ],
          ),
        ),
        if (reaction != null) ...[
          const SizedBox(width: 8),
          Text(reaction, style: titleStyle.copyWith(fontSize: 22)),
        ],
      ],
    );
  }
}
