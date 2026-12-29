import 'dart:async' show unawaited;

import 'package:flutter/widgets.dart';

import '../../domain/smart_context_menu_style.dart';
import '../../domain/smart_context_menu_surface.dart';
import '../../domain/smart_context_menu_surface_details.dart';
import '../state/smart_context_menu_glass_shader.dart';
import '../state/web_glass_backdrop.dart';
import '../theme/smart_context_menu_theme.dart';
import 'smart_context_menu_glass_surface.dart';
import 'smart_context_menu_standard_surface.dart';

/// Applies the same built-in or custom surface as [SmartContextMenu] to
/// any child widget.
///
/// A standalone Glass panel uses Standard until its shader is ready.
/// It keeps Standard if shader filters are unavailable, loading fails or
/// [MediaQueryData.highContrast] is enabled. On CanvasKit and Skwasm, Glass
/// requires the menu's web backdrop. Omit [style] in a menu header to share
/// the surface selected for that opening.
///
/// A custom surface decides when to use Standard by returning null from
/// its builder.
final class SmartContextMenuPanel extends StatefulWidget {
  /// The surface, radius and shadows to use. When omitted, the panel uses
  /// the active menu's style or the nearest [SmartContextMenuTheme].
  final SmartContextMenuStyle? style;

  /// Overrides the radius from [style]. A custom Standard decoration still
  /// supplies its own shape and clipping.
  final BorderRadiusGeometry? borderRadius;

  /// The panel width. When omitted, the width follows the child and constraints.
  final double? width;

  /// Runs from 0 to 1 as the panel appears and back to 0 as it hides.
  ///
  /// The built-in surfaces use this animation to fade the contents and
  /// adjust the strength of backdrop effects. By default the panel is
  /// fully visible. A custom builder receives the animation and decides
  /// how to apply it.
  final Animation<double> animation;

  /// The widget displayed on the panel.
  final Widget child;

  const SmartContextMenuPanel({
    super.key,
    this.style,
    this.borderRadius,
    this.width,
    this.animation = const AlwaysStoppedAnimation(1),
    required this.child,
  });

  @override
  State<SmartContextMenuPanel> createState() => _SmartContextMenuPanelState();
}

final class _SmartContextMenuPanelState extends State<SmartContextMenuPanel> {
  static final _shader = SmartContextMenuGlassShader.shared;

  final _childKey = GlobalKey();
  SmartContextMenuPanelScope? _menu;
  late SmartContextMenuStyle _style;
  bool _loadGlass = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveStyle();
  }

  @override
  void didUpdateWidget(SmartContextMenuPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.style != oldWidget.style) _resolveStyle();
  }

  void _resolveStyle() {
    final scope = SmartContextMenuPanelScope.maybeOf(context);
    // An explicit Web style still samples the menu's isolated page.
    _menu = widget.style == null || scope?.webBackdrop != null ? scope : null;
    _style =
        widget.style ?? _menu?.style ?? SmartContextMenuTheme.of(context).style;
    final loadGlass =
        _menu == null &&
        _style.surface == SmartContextMenuSurface.glass &&
        !(MediaQuery.maybeHighContrastOf(context) ?? false);
    if (loadGlass && !_loadGlass) unawaited(_shader.prepare());
    _loadGlass = loadGlass;
  }

  @override
  Widget build(BuildContext context) {
    // Keep the child's state when the panel switches rendering paths.
    final child = KeyedSubtree(key: _childKey, child: widget.child);
    if (!_loadGlass) {
      var glass = _menu?.glass;
      if (glass != null && widget.style != null) {
        glass =
            _style.surface == SmartContextMenuSurface.glass &&
                !(MediaQuery.maybeHighContrastOf(context) ?? false)
            ? SmartContextMenuGlassShader.resolve(
                glass.program,
                _style.glassStyle,
                context,
              )
            : null;
      }
      return _buildSurface(glass, child);
    }

    return StreamBuilder<void>(
      stream: _shader.ready,
      builder: (context, _) => _buildSurface(
        _shader.resolveReady(_style.glassStyle, context),
        child,
      ),
    );
  }

  Widget _buildSurface(SmartContextMenuResolvedGlass? glass, Widget child) {
    final radius = widget.borderRadius ?? _style.borderRadius;
    if (glass != null) {
      return SizedBox(
        width: widget.width,
        child: SmartContextMenuGlassSurface(
          program: glass.program,
          webBackdrop: _menu?.webBackdrop,
          opacity: widget.animation,
          borderRadius: radius,
          shadows: _style.customMenuShadows ?? const [],
          style: glass.style,
          child: child,
        ),
      );
    }

    final custom = _style.surface.builder?.call(
      context,
      SmartContextMenuSurfaceDetails(
        borderRadius: radius,
        animation: widget.animation,
        shadows: _style.customMenuShadows,
        style: _style,
      ),
      child,
    );
    if (custom != null) return SizedBox(width: widget.width, child: custom);

    return SmartContextMenuStandardSurface(
      width: widget.width,
      animation: widget.animation,
      borderRadius: radius,
      customShadows: _style.customMenuShadows,
      style: _style.standardStyle,
      child: child,
    );
  }
}

/// The surface and style selected for an open menu and its header panels.
final class SmartContextMenuPanelScope extends InheritedWidget {
  final SmartContextMenuStyle style;
  final SmartContextMenuResolvedGlass? glass;
  final WebGlassBackdrop? webBackdrop;

  const SmartContextMenuPanelScope({
    super.key,
    required this.style,
    required this.glass,
    this.webBackdrop,
    required super.child,
  });

  static SmartContextMenuPanelScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SmartContextMenuPanelScope>();

  @override
  bool updateShouldNotify(SmartContextMenuPanelScope oldWidget) =>
      style != oldWidget.style ||
      glass != oldWidget.glass ||
      webBackdrop != oldWidget.webBackdrop;
}
