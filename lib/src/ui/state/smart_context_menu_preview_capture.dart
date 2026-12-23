import 'dart:ui' as ui show Brightness, Image;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoTheme;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart';

import '../routes/smart_context_menu_route.dart';
import 'smart_context_menu_session.dart';

/// Measures the anchor and captures it on opening and on brightness changes.
/// The session owns the images used by the preview and the returning Hero.
final class SmartContextMenuPreviewCapture {
  final GlobalKey boundaryKey = GlobalKey();
  final SmartContextMenuSession session;
  final VoidCallback onChanged;

  ui.Brightness? _brightness;
  Size? _openingSize;
  int _revision = 0;
  bool _refreshing = false;

  SmartContextMenuPreviewCapture({
    required this.session,
    required this.onChanged,
  });

  bool get refreshing => _refreshing;

  RenderRepaintBoundary? get _boundary =>
      boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

  Rect get anchorRect {
    final boundary = _boundary;
    if (boundary == null) return Rect.zero;
    return boundary.localToGlobal(Offset.zero) & boundary.size;
  }

  Future<ui.Image?> captureForOpening(BuildContext context) {
    _brightness = CupertinoTheme.brightnessOf(context);
    return _capture(context);
  }

  Future<ui.Image?> _capture(BuildContext context) async {
    final boundary = _boundary;
    if (boundary == null) return null;
    // Reconstructing the size from the global rect can lose precision.
    _openingSize ??= boundary.size;
    return boundary.toImage(pixelRatio: MediaQuery.devicePixelRatioOf(context));
  }

  void updateTheme(BuildContext context) {
    final route = session.activeRoute;
    if (route == null ||
        !session.isMenuVisible ||
        session.isClosing ||
        !route.isCurrent) {
      return;
    }
    final brightness = CupertinoTheme.brightnessOf(context);
    if (brightness == _brightness) return;

    _brightness = brightness;
    _refreshing = true;
    final revision = ++_revision;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _refresh(context, route, revision),
    );
  }

  Future<void> _refresh(
    BuildContext context,
    SmartContextMenuRoute route,
    int revision,
  ) async {
    bool isCurrent() =>
        context.mounted &&
        revision == _revision &&
        session.activeRoute == route;
    bool canReplace() =>
        !session.isClosing &&
        route.isCurrent &&
        _boundary?.size == _openingSize;

    if (!isCurrent()) return;
    // Hide the source again on the very next frame, even if toImage
    // is still running or fails.
    _refreshing = false;
    onChanged();
    if (!canReplace()) return;
    final ui.Image? image;
    try {
      image = await _capture(context);
    } catch (error) {
      debugPrint('Preview refresh failed: $error');
      return;
    }
    if (image == null) return;
    if (!isCurrent() || !canReplace()) {
      image.dispose();
      return;
    }
    session.setSnapshot(image);
    onChanged(); // Update the source Hero too.
  }

  void reset() {
    _refreshing = false;
    _brightness = null;
    _openingSize = null;
  }
}
