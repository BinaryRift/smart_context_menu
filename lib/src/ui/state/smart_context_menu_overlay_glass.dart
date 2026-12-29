import 'dart:ui' as ui show Brightness;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart'
    show CupertinoDynamicColor, CupertinoTheme;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart';

import '../../domain/smart_context_menu_theme_data.dart';
import '../widgets/smart_context_menu_background.dart';
import 'smart_context_menu_glass_shader.dart';
import 'web_glass_backdrop.dart';

/// The glass shared by the menu and its header panels for one opening.
final class SmartContextMenuOverlayGlass {
  final SmartContextMenuThemeData theme;
  final VoidCallback onChanged;

  SmartContextMenuResolvedGlass? _glass;
  ui.Brightness? _brightness;
  CurvedAnimation? _webStrength;
  WebGlassBackdrop? _backdrop;
  bool _pending = false;

  SmartContextMenuOverlayGlass({
    required this.theme,
    required SmartContextMenuResolvedGlass? glass,
    required this.onChanged,
  }) : _glass = glass;

  bool get pending => _pending;
  WebGlassBackdrop? get backdrop => _backdrop;

  /// On Web, show Standard if capture or composition failed.
  SmartContextMenuResolvedGlass? get resolved =>
      _webStrength == null || _backdrop != null ? _glass : null;

  void updateTheme(BuildContext context) {
    final current = _glass;
    if (current == null) return;
    // Keep the anchor's initial style until the menu theme changes.
    final brightness = CupertinoTheme.brightnessOf(context);
    if (_brightness != null && _brightness != brightness) {
      _glass = SmartContextMenuGlassShader.resolve(
        current.program,
        theme.style.glassStyle,
        context,
      );
    }
    _brightness = brightness;
    _backdrop?.updateDim(_dim(context));
  }

  Color _dim(BuildContext context) =>
      CupertinoDynamicColor.resolve(theme.style.backgroundColor, context);

  void captureAfterOpening(
    BuildContext context,
    RenderRepaintBoundary page,
    Animation<double> route,
  ) {
    _pending = true;
    final strength = SmartContextMenuBackground.curveFor(route);
    _webStrength = strength;

    void capture(Duration _) {
      if (!_pending || !context.mounted) return;
      _pending = false;
      if (route.status != AnimationStatus.reverse &&
          ModalRoute.of(context)?.isCurrent == true) {
        _backdrop = WebGlassBackdrop.capture(
          page: page,
          size: MediaQuery.of(context).size,
          pixelRatio: 1,
          frameRate: theme.config.webGlassFrameRate,
          dim: _dim(context),
          blur: theme.style.backgroundBlur,
          strength: strength,
          onFailure: _useStandard,
        );
      }
      onChanged();
    }

    // The first post-frame callback marks the route open. Wait for the
    // resulting paint with the anchor hidden and Hero in the overlay.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pending) WidgetsBinding.instance.addPostFrameCallback(capture);
    });
  }

  void _useStandard() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_backdrop == null) return;
      releaseBackdrop();
      onChanged();
    });
  }

  void releaseBackdrop() {
    _pending = false;
    _backdrop?.dispose();
    _backdrop = null;
  }

  void dispose() {
    releaseBackdrop();
    _webStrength?.dispose();
  }
}
