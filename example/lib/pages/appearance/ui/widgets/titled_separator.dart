// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

/// A thin line with [title] in the middle.
final class TitledSeparator extends StatelessWidget {
  final String title;

  const TitledSeparator(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Container(
        height: 1,
        color: SmartContextMenuTheme.resolveColor(
          context,
          SmartContextMenuDefaults.dividerColor,
        ),
      ),
    );
    // The item above already has bottom padding. Match it below the line.
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: CupertinoDynamicColor.resolve(
                  CupertinoColors.secondaryLabel,
                  context,
                ),
              ),
            ),
          ),
          line,
        ],
      ),
    );
  }
}
