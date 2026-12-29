import 'package:flutter/widgets.dart'
    show Animation, BorderRadiusGeometry, BoxShadow, BuildContext, Widget;
import 'package:meta/meta.dart' show immutable, internal;

import 'smart_context_menu_style.dart';

/// Builds the surface of a menu or a [SmartContextMenuPanel].
///
/// Wrap `child` once, return it unchanged for a bare panel, or return null
/// to use Standard with the current [SmartContextMenuStyle.standardStyle].
/// The menu supplies one child for the entire stack of menu levels.
///
/// The panel keeps its width. The builder controls clipping, shadows and
/// animation of both the surface and its contents. Listen to
/// [SmartContextMenuSurfaceDetails.animation] in the returned widget to
/// animate it without rebuilding the menu on every tick.
typedef SmartContextMenuSurfaceBuilder =
    Widget? Function(
      BuildContext context,
      SmartContextMenuSurfaceDetails details,
      Widget child,
    );

/// Settings for one panel passed to [SmartContextMenuSurfaceBuilder].
@immutable
final class SmartContextMenuSurfaceDetails {
  /// The panel's radius override, or [SmartContextMenuStyle.borderRadius].
  final BorderRadiusGeometry borderRadius;

  /// Runs from 0 to 1 as the panel appears and back to 0 as it hides.
  /// A standalone panel without an explicit animation stays at 1.
  final Animation<double> animation;

  /// The shadows supplied by the app. Use the surface's own defaults
  /// when null and omit shadows when the list is empty.
  final List<BoxShadow>? shadows;

  /// The style selected for this panel, including any explicit override.
  final SmartContextMenuStyle style;

  @internal
  const SmartContextMenuSurfaceDetails({
    required this.borderRadius,
    required this.animation,
    required this.shadows,
    required this.style,
  });
}
