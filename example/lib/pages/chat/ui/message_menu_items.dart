import 'dart:math';

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../core/data/demo_loader.dart';
import '../../../core/ui/demo_notice.dart';
import '../domain/chat.dart';
import '../domain/chat_message.dart';
import '../domain/demo_chat.dart';
import 'widgets/message_activity.dart';

const _reactionsPageSize = 20;

/// Builds the actions and lazy submenus for messages in one chat.
final class MessageMenuItems {
  final Chat _chat;
  final _loader = DemoLoader();

  MessageMenuItems(this._chat);

  List<SmartContextMenuItem> build(BuildContext context, ChatMessage message) {
    final items = <SmartContextMenuItem>[
      _action('Reply', CupertinoIcons.reply),
      if (message.image == null)
        _action('Copy', CupertinoIcons.doc_on_doc)
      else
        _action('Save', CupertinoIcons.arrow_down_to_line),
      _forwardItem(),
      _pinItem(message),
      if (message.isMine)
        _activityItem(context, message)
      else if (message.reactionCount > 0)
        _reactionsItem(context, message),
      SmartContextMenuItem.separator(),
      _action('Delete', CupertinoIcons.delete, isDestructive: true),
    ];
    if (!message.verticalMenu) return items;

    // Keep the separator between rows, and give each action its own row.
    return [
      for (final item in items)
        switch (item) {
          SmartContextMenuSeparatorItem() => item,
          SmartContextMenuRowEntry cell => SmartContextMenuItem.row(
            children: [cell],
          ),
          _ => item,
        },
    ];
  }

  /// A submenu loaded when it opens.
  SmartContextMenuAsyncSubmenuItem _forwardItem() {
    return SmartContextMenuItem.asyncSubmenu(
      title: 'Forward',
      leading: const Icon(CupertinoIcons.arrowshape_turn_up_right),
      asyncChildren: () async {
        await _loader.load('Chats');
        return [
          for (final chat in chats)
            _action(chat, null, notice: 'Forward to $chat (demo only)'),
        ];
      },
    );
  }

  /// Rebuilds from [_chat] while the menu is open.
  SmartContextMenuItem _pinItem(ChatMessage message) {
    return SmartContextMenuItem.listenable(
      listenable: _chat,
      builder: () {
        final isPinned = _chat.isPinned(message);
        return SmartContextMenuItem.simple(
          title: isPinned ? 'Unpin' : 'Pin',
          leading: Icon(
            isPinned ? CupertinoIcons.pin_slash : CupertinoIcons.pin,
          ),
          closeOnTap: false,
          onTap: () => _chat.togglePin(message),
        );
      },
    );
  }

  /// A submenu that loads the next page of people when it scrolls
  /// to the end.
  SmartContextMenuItem _reactionsItem(
    BuildContext context,
    ChatMessage message,
  ) {
    final style = SmartContextMenuTheme.of(context).style;
    final count = message.reactionCount;
    return SmartContextMenuItem.pagingSubmenu(
      title: 'Reactions',
      trailing: _count(context, count),
      leading: const Icon(CupertinoIcons.smiley),
      initialMetadata: const SmartContextMenuPagingMetadata(
        limit: _reactionsPageSize,
      ),
      asyncPagingChildren: (metadata) async {
        await _loader.load('Reactions, page ${metadata.page}');
        final first = (metadata.page - 1) * metadata.limit;
        final last = min(first + metadata.limit, count);
        return [
          for (var i = first; i < last; i++)
            SmartContextMenuItem.simple(
              title: personName(i),
              // The vertical toolbar shares its narrow width with its submenus.
              trailing: message.verticalMenu
                  ? Text(reactionAt(message, i))
                  : null,
              customBuilder: message.verticalMenu
                  ? null
                  : (context, state) => MessageActivityTile(
                      name: personName(i),
                      time: activityTime(i),
                      reaction: reactionAt(message, i),
                      titleStyle: style.titleStyle.copyWith(
                        color: state.foregroundColor,
                      ),
                    ),
              onTap: () => DemoNotice.show(
                '${personName(i)} reacted ${reactionAt(message, i)}',
              ),
              // The last item of a page asks for the next one.
              pagingMetadata: i == last - 1 && last < count
                  ? metadata.copyWith(page: metadata.page + 1)
                  : null,
            ),
        ];
      },
    );
  }

  /// Loads the totals with the menu and the viewers on entering the submenu.
  SmartContextMenuItem _activityItem(
    BuildContext context,
    ChatMessage message,
  ) {
    final style = SmartContextMenuTheme.of(context).style;
    final reacted = message.reactionCount;
    final views = message.viewerCount;
    final count = _count(context, views);
    return SmartContextMenuItem.async(
      loading: SmartContextMenuItem.loading(
        title: 'Seen by',
        leading: const Icon(CupertinoIcons.eye),
      ),
      asyncItem: () async {
        await _loader.load('Message activity');
        final title = reacted == 0 ? 'Seen by' : '$reacted/$views reacted';
        return SmartContextMenuItem.pagingSubmenu(
          title: title,
          leading: const Icon(CupertinoIcons.eye),
          trailing: count,
          customBuilder: reacted == 0
              ? null
              : (context, state) => ReactionSummary(
                  title: title,
                  names: List.generate(min(3, reacted), viewerName),
                  style: style,
                  color: state.foregroundColor,
                ),
          initialMetadata: const SmartContextMenuPagingMetadata(
            limit: _reactionsPageSize,
          ),
          asyncPagingChildren: (metadata) async {
            await _loader.load('Viewers, page ${metadata.page}');
            final first = (metadata.page - 1) * metadata.limit;
            final last = min(first + metadata.limit, views);
            return [
              for (var i = first; i < last; i++)
                SmartContextMenuItem.simple(
                  title: viewerName(i),
                  onTap: () =>
                      DemoNotice.show('Selected ${viewerName(i)} (demo only)'),
                  customBuilder: (context, state) => MessageActivityTile(
                    name: viewerName(i),
                    time: activityTime(i),
                    reaction: i < reacted ? reactionAt(message, i) : null,
                    titleStyle: style.titleStyle.copyWith(
                      color: state.foregroundColor,
                    ),
                  ),
                  pagingMetadata: i == last - 1 && last < views
                      ? metadata.copyWith(page: metadata.page + 1)
                      : null,
                ),
            ];
          },
        );
      },
    );
  }

  /// A count before the chevron of a submenu, as in the menus of iOS.
  Widget _count(BuildContext context, int count) {
    return Text(
      '$count',
      style: TextStyle(
        color: CupertinoDynamicColor.resolve(
          CupertinoColors.secondaryLabel,
          context,
        ),
        fontWeight: FontWeight.w600,
      ),
    );
  }

  SmartContextMenuSimpleItem _action(
    String title,
    IconData? icon, {
    bool isDestructive = false,
    String? notice,
  }) {
    return SmartContextMenuItem.simple(
      title: title,
      leading: icon == null ? null : Icon(icon),
      isDestructive: isDestructive,
      onTap: () => DemoNotice.show(notice ?? '$title (demo only)'),
    );
  }
}
