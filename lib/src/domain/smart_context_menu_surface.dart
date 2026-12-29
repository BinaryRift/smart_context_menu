import 'package:meta/meta.dart' show immutable, internal;

import 'smart_context_menu_surface_details.dart';

/// Selects which surface a [SmartContextMenuStyle] uses.
///
/// The menu selects its surface on each opening. Changing the surface
/// preserves the settings of both built-in surfaces.
@immutable
final class SmartContextMenuSurface {
  /// Uses Liquid Glass with [SmartContextMenuStyle.glassStyle].
  ///
  /// The menu uses [standard] while the shader is unavailable or when the
  /// anchor requests high contrast. On the web, the menu and its header
  /// panels share an image of the Flutter page. The menu falls back to
  /// [standard] if it cannot capture the page or draw the glass.
  static const glass = SmartContextMenuSurface._('glass');

  /// Uses the standard panel with [SmartContextMenuStyle.standardStyle].
  static const standard = SmartContextMenuSurface._('standard');

  const SmartContextMenuSurface._(this._name) : builder = null;

  /// Wraps the contents of each panel with [builder].
  ///
  /// Return null to use [standard] for that panel, for example when the
  /// effect is unavailable or the user requests high contrast.
  ///
  /// ```dart
  /// SmartContextMenuSurface.custom(
  ///   builder: (context, details, child) => FadeTransition(
  ///     opacity: details.animation,
  ///     child: ClipRRect(
  ///       borderRadius: details.borderRadius,
  ///       child: ColoredBox(color: const Color(0xFF274060), child: child),
  ///     ),
  ///   ),
  /// )
  /// ```
  const SmartContextMenuSurface.custom({
    required SmartContextMenuSurfaceBuilder this.builder,
  }) : _name = 'custom';

  final String _name;

  @internal
  final SmartContextMenuSurfaceBuilder? builder;

  @override
  String toString() => 'SmartContextMenuSurface.$_name';
}
