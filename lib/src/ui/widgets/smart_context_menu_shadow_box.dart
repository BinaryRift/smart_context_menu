// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoDynamicColor;
import 'package:flutter/widgets.dart';

final class SmartContextMenuShadowBox extends StatelessWidget {
  final BorderRadiusGeometry borderRadius;

  /// Null selects the built-in web shadow. An empty list disables shadows.
  final List<BoxShadow>? shadows;
  final Animation<double>? opacity;
  final Widget child;

  const SmartContextMenuShadowBox({
    super.key,
    required this.borderRadius,
    required this.shadows,
    this.opacity,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final shadows = this.shadows;
    if (shadows != null && shadows.isEmpty) return child;
    final shadowBox = shadows == null
        ? CustomPaint(
            painter: _WebShadowPainter(
              borderRadius.resolve(Directionality.of(context)),
            ),
            child: child,
          )
        : _buildBoxShadows(context, shadows);
    final opacity = this.opacity;
    if (opacity == null) return shadowBox;
    return AnimatedBuilder(
      animation: opacity,
      child: shadowBox,
      builder: (context, child) {
        final alpha = opacity.value.clamp(0.0, 1.0);
        if (alpha == 0) return const SizedBox.expand();
        if (alpha == 1) return child!;

        // Impeller's blurred rrect cannot accept inherited opacity.
        return ColorFiltered(
          colorFilter: ColorFilter.mode(
            const Color(0xFFFFFFFF).withValues(alpha: alpha),
            BlendMode.dstIn,
          ),
          child: child,
        );
      },
    );
  }

  Widget _buildBoxShadows(BuildContext context, List<BoxShadow> shadows) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          for (final shadow in shadows)
            BoxShadow(
              color: CupertinoDynamicColor.resolve(shadow.color, context),
              offset: shadow.offset,
              blurRadius: shadow.blurRadius,
              spreadRadius: shadow.spreadRadius,
              blurStyle: shadow.blurStyle,
            ),
        ],
      ),
      child: child,
    );
  }
}

// Scaling blurred BoxShadows can compile several WebGL programs during
// the first transitions. Draw the built-in shadow from one panel outline.
final class _WebShadowPainter extends CustomPainter {
  final BorderRadius radius;

  const _WebShadowPainter(this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final path = Path()..addRRect(radius.toRRect(Offset.zero & size));
    canvas.drawShadow(path, const Color(0xB3000000), 14, true);
  }

  @override
  bool shouldRepaint(_WebShadowPainter oldDelegate) =>
      radius != oldDelegate.radius;
}
