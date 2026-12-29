// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

/// Selected in Settings for both the menu and the reactions bar.
const gradientSurface = SmartContextMenuSurface.custom(builder: _buildGradient);

Widget? _buildGradient(
  BuildContext context,
  SmartContextMenuSurfaceDetails details,
  Widget child,
) {
  if (MediaQuery.highContrastOf(context)) return null;

  // Keep the preset's base color opaque so the page can't obscure the labels.
  final base = CupertinoDynamicColor.resolve(
    details.style.standardStyle.color,
    context,
  ).withValues(alpha: 1);
  final shadows =
      details.shadows ??
      const [
        BoxShadow(
          color: Color(0x33231A54),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ];

  return FadeTransition(
    opacity: details.animation,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: details.borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(const Color(0x4000CFB4), base),
            Color.alphaBlend(const Color(0x338470FF), base),
            Color.alphaBlend(const Color(0x40FF83B8), base),
          ],
        ),
        border: Border.all(color: const Color(0x66FFFFFF)),
        boxShadow: [
          for (final shadow in shadows)
            shadow.copyWith(
              color: CupertinoDynamicColor.resolve(shadow.color, context),
            ),
        ],
      ),
      child: ClipRRect(borderRadius: details.borderRadius, child: child),
    ),
  );
}
