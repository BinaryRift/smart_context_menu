import 'dart:async' show unawaited;
import 'dart:ui' as ui show ImageFilter;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart';

import '../../domain/smart_context_menu_style.dart';
import '../../domain/smart_context_menu_surface.dart';
import 'smart_context_menu_glass_shader.dart';
import 'web_glass_backdrop.dart';

/// Preloads the shader and selects the surface before the anchor is captured.
final class SmartContextMenuAnchorGlass {
  static final _useWebBackdrop =
      kIsWeb && !ui.ImageFilter.isShaderFilterSupported;
  static final _shader = _useWebBackdrop
      ? SmartContextMenuGlassShader(isSupported: () => true)
      : SmartContextMenuGlassShader.shared;

  bool _canPreload = false;

  void updateStyle(BuildContext context, SmartContextMenuStyle style) {
    final canPreload =
        style.surface == SmartContextMenuSurface.glass &&
        !(MediaQuery.maybeHighContrastOf(context) ?? false);
    if (canPreload && !_canPreload) {
      unawaited(_shader.prepare());
    }
    _canPreload = canPreload;
  }

  ({SmartContextMenuResolvedGlass? glass, RenderRepaintBoundary? webPage})
  select(
    BuildContext context,
    SmartContextMenuStyle style,
    NavigatorState root,
  ) {
    final glass = _shader.select(
      style,
      context,
      highContrast: MediaQuery.maybeHighContrastOf(context) ?? false,
    );
    if (!_useWebBackdrop || glass == null) {
      return (glass: glass, webPage: null);
    }

    // Web Glass needs a page to sample. Fall back to Standard without it.
    final page = webGlassPage(context, root);
    return (glass: page == null ? null : glass, webPage: page);
  }
}
