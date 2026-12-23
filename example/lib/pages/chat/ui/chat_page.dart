import 'dart:math';

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../core/data/demo_loader.dart';
import '../../../core/ui/demo_notice.dart';
import '../../../core/ui/reactions_bar.dart';
import '../../detail/ui/detail_page.dart';
import '../../settings/ui/widgets/settings_button.dart';
import '../domain/chat.dart';
import '../domain/chat_message.dart';
import '../domain/demo_chat.dart';
import 'chat_colors.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/message_activity.dart';
import 'widgets/message_bubble.dart';
import 'widgets/message_footer.dart';
import 'widgets/person_avatar.dart';

const _reactionsPageSize = 20;

/// The widest the messages and the input field get, on a tablet.
const _maxChatWidth = 640.0;

/// A group chat with messages of different sizes on both sides.
///
/// Each message has a reactions bar above it and a menu below it; the menu
/// opens on a long press or secondary click of the message, or a double tap
/// next to it.
/// A tall photo and its menu do not fit on the screen and scroll together;
/// the last message is near the bottom edge, so the menu moves it up.
final class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

final class _ChatPageState extends State<ChatPage> {
  final _chat = Chat();
  final _loader = DemoLoader();

  /// Open the menus of the messages on a double tap next to them.
  late final _messageMenus = {
    for (final message in _chat.messages) message: SmartContextMenuController(),
  };

  @override
  void dispose() {
    _chat.dispose();
    for (final controller in _messageMenus.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SmartContextMenuTheme.of(context);

    // The menus of the chat: loading items line up their titles
    // with the titles of the other items.
    return SmartContextMenuTheme(
      config: theme.copyWith(
        style: theme.style.copyWith(
          statusStyle: theme.style.statusStyle.copyWith(
            titleAlign: TextAlign.start,
          ),
        ),
      ),
      child: _buildPage(),
    );
  }

  Widget _buildPage() {
    return CupertinoPageScaffold(
      backgroundColor: ChatColors.background,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Hiking club'),
        trailing: SettingsButton(),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxChatWidth),
            child: _buildChat(),
          ),
        ),
      ),
    );
  }

  Widget _buildChat() {
    return Column(
      children: [
        Expanded(
          child: ListenableBuilder(
            listenable: _chat,
            builder: (context, _) => ListView.builder(
              // Starts at the newest message, at the bottom.
              reverse: true,
              padding: const EdgeInsets.all(12),
              itemCount: _chat.messages.length + 1,
              itemBuilder: (context, index) {
                if (index == 1) return _buildMenuHint();
                final messages = _chat.messages;
                final messageIndex = index > 1 ? index - 1 : index;
                final message = messages[messages.length - 1 - messageIndex];
                return _buildMessage(context, message);
              },
            ),
          ),
        ),
        const ChatInputBar(),
      ],
    );
  }

  Widget _buildMenuHint() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: CupertinoDynamicColor.resolve(
                ChatColors.menuHint,
                context,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Text(
                'Long press or right-click a message, or double tap the space beside it to open its menu',
                textAlign: TextAlign.center,
                style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
                  fontSize: 12,
                  color: CupertinoDynamicColor.resolve(
                    CupertinoColors.secondaryLabel,
                    context,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a message with a double-tap target beside its context menu.
  Widget _buildMessage(BuildContext context, ChatMessage message) {
    final menu = _messageMenus[message]!;

    return Stack(
      children: [
        // The empty space next to the message, under it in the stack:
        // a tap on the message itself does not reach it.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onDoubleTap: menu.open,
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: _buildMessageContent(context, message, menu),
        ),
      ],
    );
  }

  Widget _buildMessageContent(
    BuildContext context,
    ChatMessage message,
    SmartContextMenuController menu,
  ) {
    final image = message.image;
    final secondaryLabel = CupertinoDynamicColor.resolve(
      CupertinoColors.secondaryLabel,
      context,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: message.isMine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (message.author case final author?)
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 2),
              child: Text(
                author,
                style: TextStyle(fontSize: 13, color: secondaryLabel),
              ),
            ),
          SmartContextMenu(
            controller: menu,
            config: message.verticalMenu ? _verticalMenuConfig(context) : null,
            items: _menuItems(message),
            headerSliversBuilder: _reactionsBar(message),
            fadeHeaderSlivers: false,
            // The photo has a Hero, which flies from its place both after
            // a tap on the photo and after a tap on the preview.
            onPreviewTap: image == null ? null : () => _openPhoto(message),
            child: image == null
                ? MessageBubble(message: message)
                : GestureDetector(
                    onTap: () => _openPhoto(message),
                    child: MessageBubble(message: message),
                  ),
          ),
          MessageFooter(message: message, isPinned: _chat.isPinned(message)),
        ],
      ),
    );
  }

  /// Reactions above the message that scale in from its edge. They stay
  /// at the top while a tall message and its menu scroll.
  SmartContextMenuHeaderBuilder _reactionsBar(ChatMessage message) {
    return (context, header) => [
      PinnedHeaderSliver(
        child: Align(
          alignment: header.alignment,
          child: ScaleTransition(
            scale: header.animation.drive(
              CurveTween(curve: Curves.easeOutBack),
            ),
            // Grows from the bottom edge, next to the message.
            alignment: Alignment(header.alignment.x, 1),
            child: ReactionsBar(
              opacity: header.animation,
              onSelected: (reaction) async {
                _notice('Selected reaction $reaction');
                await header.close();
                _chat.react(message, reaction);
              },
            ),
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 8)),
    ];
  }

  /// The submenus share the toolbar width. Leave room for chat and viewer names.
  SmartContextMenuConfig _verticalMenuConfig(BuildContext context) {
    final theme = SmartContextMenuTheme.of(context);
    return theme.copyWith(
      menuWidth: 96,
      style: theme.style.copyWith(
        itemPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        itemChildrenGap: 4,
        titleStyle: theme.style.titleStyle.copyWith(fontSize: 14),
      ),
    );
  }

  List<SmartContextMenuItem> _menuItems(ChatMessage message) {
    final items = <SmartContextMenuItem>[
      _action('Reply', CupertinoIcons.reply),
      if (message.image == null)
        _action('Copy', CupertinoIcons.doc_on_doc)
      else
        _action('Save', CupertinoIcons.arrow_down_to_line),
      _forwardItem(),
      _pinItem(message),
      if (message.isMine)
        _activityItem(message)
      else if (message.reactionCount > 0)
        _reactionsItem(message),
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
  SmartContextMenuItem _reactionsItem(ChatMessage message) {
    final count = message.reactionCount;
    return SmartContextMenuItem.pagingSubmenu(
      title: 'Reactions',
      trailing: _count(count),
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
              leading: message.verticalMenu
                  ? null
                  : PersonAvatar(name: personName(i)),
              trailing: Text(reactionAt(message, i)),
              onTap: () =>
                  _notice('${personName(i)} reacted ${reactionAt(message, i)}'),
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
  SmartContextMenuItem _activityItem(ChatMessage message) {
    final style = SmartContextMenuTheme.of(context).style;
    final reacted = message.reactionCount;
    final views = message.viewerCount;
    final count = _count(views);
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
                  onTap: () => _notice('Selected ${viewerName(i)} (demo only)'),
                  customBuilder: (context, state) => MessageViewerTile(
                    name: viewerName(i),
                    viewedAt: viewedAt(i),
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
  Widget _count(int count) {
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
      onTap: () => _notice(notice ?? '$title (demo only)'),
    );
  }

  /// The photo in flight, with the corners of the bubble that straighten
  /// on the way to the photo page and round again on the way back.
  Widget _photoFlight(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection flightDirection,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final pageHero = switch (flightDirection) {
      HeroFlightDirection.push => toHeroContext.widget,
      HeroFlightDirection.pop => fromHeroContext.widget,
    };
    return AnimatedBuilder(
      animation: animation,
      builder: (context, photo) => ClipRRect(
        borderRadius: BorderRadius.circular(
          MessageBubble.cornerRadius * (1 - animation.value),
        ),
        child: photo,
      ),
      child: (pageHero as Hero).child,
    );
  }

  void _openPhoto(ChatMessage message) {
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (context) => DetailPage(
          title: 'Photo',
          child: InteractiveViewer(
            child: Hero(
              tag: message,
              flightShuttleBuilder: _photoFlight,
              child: Image.asset(message.image!.path),
            ),
          ),
        ),
      ),
    );
  }

  void _notice(String message) => DemoNotice.show(message);
}
