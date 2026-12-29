import 'dart:math' show max;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:smart_context_menu/smart_context_menu.dart';

const _quickReactions = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

/// A simple row in Lab and an expandable picker in Chat.
final class ReactionsBar extends StatelessWidget {
  final ValueChanged<String> onSelected;
  final Animation<double> animation;
  final bool expandable;

  const ReactionsBar({
    super.key,
    required this.animation,
    required this.onSelected,
    this.expandable = false,
  });

  @override
  Widget build(BuildContext context) {
    return SmartContextMenuPanel(
      borderRadius: BorderRadius.circular(24),
      animation: animation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: expandable
            ? _ExpandableReactions(onSelected: onSelected)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final reaction in _quickReactions)
                    _ReactionButton(reaction, onSelected),
                ],
              ),
      ),
    );
  }
}

final class _ReactionButton extends StatelessWidget {
  final String reaction;
  final ValueChanged<String> onSelected;

  const _ReactionButton(this.reaction, this.onSelected);

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: const EdgeInsets.all(6),
      minimumSize: const Size.square(36),
      onPressed: () => onSelected(reaction),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(reaction, style: const TextStyle(fontSize: 26)),
      ),
    );
  }
}

final class _ExpandableReactions extends StatefulWidget {
  final ValueChanged<String> onSelected;

  const _ExpandableReactions({required this.onSelected});

  @override
  State<_ExpandableReactions> createState() => _ExpandableReactionsState();
}

final class _ExpandableReactionsState extends State<_ExpandableReactions> {
  // dart format off
  static const _reactions = [
    ..._quickReactions,
    '🔥', '🎉', '🤩', '🤔', '🤯', '😍', '👏',
    '😎', '🥰', '🤣', '😱', '🤝', '💯', '⚡',
    '😁', '😭', '🤪', '🫡', '👀', '🚀', '💔',
  ];
  // dart format on
  static const _cell = 44.0;
  static const _duration = Duration(milliseconds: 220);

  bool _expanded = false;
  double _dragStart = 0;

  void _toggle() => setState(() => _expanded = !_expanded);

  void _onDragEnd(DragEndDetails details) {
    final distance = details.globalPosition.dy - _dragStart;
    if (_expanded ? distance < -28 : distance > 28) _toggle();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      dragStartBehavior: DragStartBehavior.down,
      onVerticalDragStart: (details) => _dragStart = details.globalPosition.dy,
      onVerticalDragEnd: _onDragEnd,
      child: LayoutBuilder(builder: _buildRows),
    );
  }

  Widget _buildRows(BuildContext context, BoxConstraints constraints) {
    // Leave one cell for the arrow. On narrow screens the remaining
    // quick reactions become the first cells of the next row.
    final columns = (constraints.maxWidth / _cell).floor().clamp(
      2,
      _quickReactions.length + 1,
    );
    final quick = columns - 1;
    return SizedBox(
      width: columns * _cell,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (final reaction in _reactions.take(quick)) _button(reaction),
              _arrow(context),
            ],
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: _expanded ? 1 : 0),
            duration: _duration,
            curve: Curves.easeInOut,
            child: _buildGrid(context, quick),
            builder: (context, value, child) {
              if (value == 0) return const SizedBox.shrink();
              return ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: value,
                  child: child,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context, int quick) {
    // Leave room for the menu under the pinned panel. When the grid
    // needs to scroll, a swipe on the quick row still collapses it.
    final height =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).vertical;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: max(_cell, height * 0.4 - _cell)),
      child: SingleChildScrollView(
        primary: false,
        physics: const ClampingScrollPhysics(),
        child: Wrap(
          children: [
            for (final reaction in _reactions.skip(quick)) _button(reaction),
          ],
        ),
      ),
    );
  }

  Widget _button(String reaction) => SizedBox.square(
    dimension: _cell,
    child: _ReactionButton(reaction, widget.onSelected),
  );

  Widget _arrow(BuildContext context) {
    return SizedBox.square(
      dimension: _cell,
      child: CupertinoButton(
        padding: const EdgeInsets.all(6),
        onPressed: _toggle,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: CupertinoDynamicColor.resolve(
              CupertinoColors.systemFill,
              context,
            ),
          ),
          child: Center(
            child: AnimatedRotation(
              turns: _expanded ? 0.5 : 0,
              duration: _duration,
              curve: Curves.easeInOut,
              child: Icon(
                CupertinoIcons.chevron_down,
                color: CupertinoColors.label,
                size: 18,
                semanticLabel: _expanded
                    ? 'Collapse reactions'
                    : 'More reactions',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
