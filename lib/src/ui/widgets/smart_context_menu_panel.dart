import 'dart:async' show unawaited;

import 'package:flutter/widgets.dart';

import '../../domain/smart_context_menu_style.dart';
import '../../domain/smart_context_menu_surface.dart';
import '../state/smart_context_menu_glass_shader.dart';
import '../state/web_glass_backdrop.dart';
import '../theme/smart_context_menu_theme.dart';
import 'smart_context_menu_glass_surface.dart';
import 'smart_context_menu_standard_surface.dart';

/// The same Liquid Glass and Standard surfaces used by [SmartContextMenu],
/// sized to fit any child widget.
///
/// A standalone panel starts on Standard while Glass loads and updates when
/// the shader is ready. It uses Standard when shader filters are unavailable,
/// loading fails, or the surrounding [MediaQueryData.highContrast] is enabled.
/// On CanvasKit and Skwasm, a standalone panel uses Standard. A panel
/// in a menu header can use the menu's web backdrop. Omit [style] to
/// share the surface selected for that opening.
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
  /// fully visible.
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
    if (glass == null) {
      return SmartContextMenuStandardSurface(
        width: widget.width,
        animation: widget.animation,
        borderRadius: radius,
        customShadows: _style.customMenuShadows,
        style: _style.standardStyle,
        child: child,
      );
    }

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
