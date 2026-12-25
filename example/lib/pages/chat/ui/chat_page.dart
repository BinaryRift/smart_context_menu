// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../settings/ui/widgets/settings_button.dart';
import '../domain/chat.dart';
import 'chat_colors.dart';
import 'message_menu_items.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/message_row.dart';

/// The widest the messages and the input field get, on a tablet.
const _maxChatWidth = 640.0;

/// A group chat with messages of different sizes on both sides.
///
/// Each message has a reactions bar above it and a menu below it. The menu
/// opens on a long press or secondary click of the message, or a double tap
/// next to it.
/// A tall photo and its menu do not fit on the screen and scroll together.
/// The last message is near the bottom edge, so the menu moves it up.
final class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

final class _ChatPageState extends State<ChatPage> {
  final _chat = Chat();
  late final _menuItems = MessageMenuItems(_chat);

  @override
  void dispose() {
    _chat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SmartContextMenuTheme.of(context);

    // Align loading titles with the other menu items.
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
                return MessageRow(
                  key: ObjectKey(message),
                  message: message,
                  chat: _chat,
                  items: _menuItems.build(context, message),
                );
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
}
