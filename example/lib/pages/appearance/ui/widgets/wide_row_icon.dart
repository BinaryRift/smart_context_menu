// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';

import '../theme_styles.dart';

/// The carousel palette with deeper shades for the light theme.
final class WideRowIcon extends StatelessWidget {
  final IconData icon;

  const WideRowIcon(this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = switch (icon) {
      CupertinoIcons.pencil || CupertinoIcons.square => drawingToolbarAccent,
      CupertinoIcons.paintbrush ||
      CupertinoIcons.circle => const CupertinoDynamicColor.withBrightness(
        color: Color(0xFF225BA9),
        darkColor: Color(0xFF8ABEFF),
      ),
      CupertinoIcons.scribble ||
      CupertinoIcons.triangle => const CupertinoDynamicColor.withBrightness(
        color: Color(0xFFA42B56),
        darkColor: Color(0xFFFFA1C5),
      ),
      CupertinoIcons.lasso ||
      CupertinoIcons.hexagon => drawingToolbarEditingColor,
      CupertinoIcons.textformat ||
      CupertinoIcons.star => const CupertinoDynamicColor.withBrightness(
        color: Color(0xFF8B6300),
        darkColor: Color(0xFFFFE192),
      ),
      CupertinoIcons.eyedropper => const CupertinoDynamicColor.withBrightness(
        color: Color(0xFF415A6B),
        darkColor: Color(0xFFE4F4FB),
      ),
      CupertinoIcons.square_on_circle => drawingToolbarPaint,
      _ => null,
    };
    final leading = Icon(
      icon,
      color: CupertinoDynamicColor.maybeResolve(color, context),
    );
    if (icon != CupertinoIcons.eyedropper) return leading;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        leading,
        PositionedDirectional(
          end: -2,
          bottom: 0,
          child: Semantics(
            label: 'Current color is apricot',
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFFFFB48D),
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(dimension: 5),
            ),
          ),
        ),
      ],
    );
  }
}
