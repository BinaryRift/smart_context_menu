// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart'
    show CupertinoDynamicColor, CupertinoTheme;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

import '../../core/ui/styles/smart_context_menu_defaults.dart';
import '../../domain/smart_context_menu_standard_style.dart';
import 'smart_context_menu_blur_box.dart';
import 'smart_context_menu_highlight.dart';
import 'smart_context_menu_shadow_box.dart';

/// The Standard panel, also used when Glass is unavailable.
final class SmartContextMenuStandardSurface extends StatelessWidget {
  final double? width;
  final Animation<double> animation;
  final BorderRadiusGeometry borderRadius;
  final List<BoxShadow>? customShadows;
  final SmartContextMenuStandardStyle style;
  final Widget child;

  const SmartContextMenuStandardSurface({
    super.key,
    required this.width,
    required this.animation,
    required this.borderRadius,
    required this.customShadows,
    required this.style,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Use Standard's platform defaults even when the requested surface is Glass.
    final shadows =
        customShadows ?? (kIsWeb ? null : SmartContextMenuDefaults.menuShadows);
    final decoration = style.decoration;
    final blur = style.blur;
    Widget surface = Container(
      width: width,
      decoration:
          decoration ??
          BoxDecoration(
            color: CupertinoDynamicColor.resolve(style.color, context),
            borderRadius: borderRadius,
          ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
    if (blur != null) {
      surface = ClipRRect(borderRadius: borderRadius, child: surface);
    }
    if (decoration == null) {
      final border = style.border.copyWith(
        color: CupertinoDynamicColor.resolve(style.border.color, context),
      );
      final hasBorder = border.style != BorderStyle.none && border.color.a > 0;
      if (hasBorder) {
        // The outline sits above the contents and outside the backdrop clip.
        surface = DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.fromBorderSide(border),
          ),
          child: surface,
        );
      }
      if (style.showEdgeHighlight) {
        surface = CustomPaint(
          foregroundPainter: SmartContextMenuHighlightPainter(
            borderRadius: borderRadius.resolve(Directionality.of(context)),
            border: hasBorder ? border : const BorderSide(),
            brightness: CupertinoTheme.brightnessOf(context),
            lightDirection: style.lightDirection,
          ),
          child: surface,
        );
      }
    }
    if (blur == null) {
      return FadeTransition(
        opacity: animation,
        child: SmartContextMenuShadowBox(
          borderRadius: borderRadius,
          shadows: shadows,
          child: surface,
        ),
      );
    }

    // The backdrop samples the same scene during the visibility animation.
    return Stack(
      children: [
        Positioned.fill(
          child: SmartContextMenuShadowBox(
            borderRadius: borderRadius,
            shadows: shadows,
            opacity: animation,
            child: const SizedBox.expand(),
          ),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: animation,
            child: const SizedBox.expand(),
            builder: (context, child) => SmartContextMenuBlurBox(
              blur: blur,
              borderRadius: borderRadius,
              strength: animation.value,
              child: child!,
            ),
          ),
        ),
        FadeTransition(opacity: animation, child: surface),
      ],
    );
  }
}
