import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../domain/smart_context_menu_blur.dart';

/// Locate the page before pushing the menu onto the root navigator.
/// A tab's own route can cover just part of the window.
RenderRepaintBoundary? webGlassPage(BuildContext anchor, NavigatorState root) {
  var route = ModalRoute.of(anchor);
  while (route != null) {
    final navigator = route.navigator;
    if (navigator == null ||
        !route.isCurrent ||
        !route.opaque ||
        route.animation?.isCompleted != true) {
      return null;
    }
    if (navigator == root) {
      final page = route.subtreeContext;
      if (page == null || View.of(page) != View.of(anchor)) return null;
      final boundary = page.findRenderObject();
      return boundary is RenderRepaintBoundary ? boundary : null;
    }
    route = ModalRoute.of(navigator.context);
  }
  return null;
}

/// One immutable page image per opening. The filtered image can change
/// during the route animation without repainting or recapturing the page.
final class WebGlassBackdrop {
  final ui.Image _page;
  final double pixelRatio;
  final Color dim;
  final SmartContextMenuBlur? blur;
  final Animation<double> strength;
  final VoidCallback onFailure;

  WebGlassBackdrop._(
    this._page,
    this.pixelRatio,
    this.dim,
    this.blur,
    this.strength,
    this.onFailure,
  );

  static WebGlassBackdrop? capture({
    required RenderRepaintBoundary page,
    required Size size,
    required double pixelRatio,
    required Color dim,
    required SmartContextMenuBlur? blur,
    required Animation<double> strength,
    required VoidCallback onFailure,
  }) {
    if (!page.attached ||
        !page.hasSize ||
        page.size != size ||
        size.isEmpty ||
        !MatrixUtils.isIdentity(page.getTransformTo(null))) {
      return null;
    }
    try {
      final image = page.toImageSync(pixelRatio: pixelRatio);
      return WebGlassBackdrop._(
        image,
        pixelRatio,
        dim,
        blur,
        strength,
        onFailure,
      );
    } catch (error) {
      debugPrint('Web Glass page capture failed: $error');
      return null;
    }
  }

  ui.Image? _texture;
  (double, double, double)? _parameters;

  ui.Image texture(Offset scale, double sigma) {
    final amount = strength.value;
    final parameters = (amount, sigma * scale.dx, sigma * scale.dy);
    if (_parameters == parameters) return _texture!;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final bounds = Rect.fromLTWH(
      0,
      0,
      _page.width.toDouble(),
      _page.height.toDouble(),
    );
    // Blur the page, then dim it, then apply the local glass blur before
    // refraction. Sigma on the route is in screen units, on the pane in local units.
    if (sigma > 0) {
      canvas.saveLayer(
        bounds,
        Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: parameters.$2,
            sigmaY: parameters.$3,
            tileMode: TileMode.clamp,
          ),
      );
    }
    final paint = Paint();
    final background = blur;
    if (background != null && amount > 0) {
      paint.imageFilter = ui.ImageFilter.blur(
        sigmaX: background.sigmaX * amount * pixelRatio,
        sigmaY: background.sigmaY * amount * pixelRatio,
        tileMode: TileMode.clamp,
      );
    }
    canvas.drawImage(_page, Offset.zero, paint);
    canvas.drawColor(dim.withValues(alpha: dim.a * amount), BlendMode.srcOver);
    if (sigma > 0) canvas.restore();
    final picture = recorder.endRecording();
    try {
      final next = picture.toImageSync(_page.width, _page.height);
      _texture?.dispose();
      _texture = next;
      _parameters = parameters;
      return next;
    } finally {
      picture.dispose();
    }
  }

  void dispose() {
    _texture?.dispose();
    _page.dispose();
  }
}
