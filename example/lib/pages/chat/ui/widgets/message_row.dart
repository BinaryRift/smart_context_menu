// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../../core/ui/demo_notice.dart';
import '../../../../core/ui/reactions_bar.dart';
import '../../domain/chat.dart';
import '../../domain/chat_message.dart';
import '../chat_photo.dart';
import 'message_bubble.dart';
import 'message_footer.dart';

/// A message with a pinned reactions bar and a menu below its preview.
final class MessageRow extends StatefulWidget {
  final ChatMessage message;
  final Chat chat;
  final List<SmartContextMenuItem> items;

  const MessageRow({
    super.key,
    required this.message,
    required this.chat,
    required this.items,
  });

  @override
  State<MessageRow> createState() => _MessageRowState();
}

final class _MessageRowState extends State<MessageRow> {
  final _menu = SmartContextMenuController();

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Only double taps outside the bubble reach this layer.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onDoubleTap: _menu.open,
          ),
        ),
        SizedBox(width: double.infinity, child: _buildMessage(context)),
      ],
    );
  }

  Widget _buildMessage(BuildContext context) {
    final message = widget.message;
    final bubble = MessageBubble(message: message);
    final verticalTheme = message.verticalMenu
        ? _verticalMenuTheme(context)
        : null;
    final openPhoto = message.image == null
        ? null
        : () => openChatPhoto(context, message);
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
            controller: _menu,
            config: verticalTheme?.config,
            style: verticalTheme?.style,
            items: widget.items,
            headerSliversBuilder: _reactionsBar,
            fadeHeaderSlivers: false,
            // A tap on the photo or its preview starts the same Hero flight.
            onPreviewTap: openPhoto,
            previewSemanticLabel: 'Open photo',
            child: openPhoto == null
                ? bubble
                : GestureDetector(onTap: openPhoto, child: bubble),
          ),
          MessageFooter(
            message: message,
            isPinned: widget.chat.isPinned(message),
          ),
        ],
      ),
    );
  }

  /// Reactions above the message that scale in from its edge. They stay
  /// at the top while a tall message and its menu scroll.
  List<Widget> _reactionsBar(
    BuildContext context,
    SmartContextMenuHeaderDetails header,
  ) {
    final chat = widget.chat;
    final message = widget.message;
    return [
      PinnedHeaderSliver(
        child: Align(
          alignment: header.previewAlignment,
          child: ScaleTransition(
            scale: header.animation.drive(
              CurveTween(curve: Curves.easeOutBack),
            ),
            alignment: Alignment(header.previewAlignment.x, 1),
            child: ReactionsBar(
              expandable: true,
              animation: header.animation,
              onSelected: (reaction) async {
                DemoNotice.show('Selected reaction $reaction');
                await header.close();
                chat.react(message, reaction);
              },
            ),
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 8)),
    ];
  }

  /// The submenus share the toolbar width. Leave room for chat and viewer names.
  SmartContextMenuThemeData _verticalMenuTheme(BuildContext context) {
    final theme = SmartContextMenuTheme.of(context);
    return theme.copyWith(
      config: theme.config.copyWith(
        menuWidth: 96,
        menuAlignment: SmartContextMenuAlignment.center,
      ),
      style: theme.style.copyWith(
        itemPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        itemChildrenGap: 4,
        titleStyle: theme.style.titleStyle.copyWith(fontSize: 14),
      ),
    );
  }
}
