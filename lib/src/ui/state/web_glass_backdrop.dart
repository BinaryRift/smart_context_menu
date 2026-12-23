import 'dart:async' show Timer;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../domain/smart_context_menu_blur.dart';
import '../../domain/smart_context_menu_frame_rate.dart';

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

/// One page image shared by all glass surfaces in the open menu.
final class WebGlassBackdrop {
  final RenderRepaintBoundary _source;
  final Size _size;
  final SmartContextMenuFrameRate _frameRate;
  ui.Image _page;
  Duration _lastFrame = SchedulerBinding.instance.currentSystemFrameTimeStamp;
  Timer? _trailingFrame;
  int _revision = 0;
  int get revision => _revision;
  final double pixelRatio;
  Color _dim;
  Color get dim => _dim;
  final SmartContextMenuBlur? blur;
  final Animation<double> strength;
  final VoidCallback onFailure;

  WebGlassBackdrop._(
    this._source,
    this._size,
    this._frameRate,
    this._page,
    this.pixelRatio,
    this._dim,
    this.blur,
    this.strength,
    this.onFailure,
  );

  static bool _canCapture(RenderRepaintBoundary page, Size size) =>
      page.attached &&
      page.hasSize &&
      page.size == size &&
      !size.isEmpty &&
      MatrixUtils.isIdentity(page.getTransformTo(null));

  static WebGlassBackdrop? capture({
    required RenderRepaintBoundary page,
    required Size size,
    required double pixelRatio,
    required Color dim,
    required SmartContextMenuBlur? blur,
    required Animation<double> strength,
    required VoidCallback onFailure,
    required SmartContextMenuFrameRate frameRate,
  }) {
    if (!_canCapture(page, size)) return null;
    try {
      final image = page.toImageSync(pixelRatio: pixelRatio);
      return WebGlassBackdrop._(
        page,
        size,
        frameRate,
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

  /// The page has already painted when the first glass layer is composited.
  void refresh() {
    if (_frameRate == SmartContextMenuFrameRate.once) return;
    final scheduler = SchedulerBinding.instance;
    final frame = scheduler.currentSystemFrameTimeStamp;
    if (frame == _lastFrame) return;
    final previous = _lastFrame;
    _lastFrame = frame;
    final limit = _frameRate.maxFramesPerSecond;
    if (limit != null && limit > 0) {
      // Use fixed time slots so 24 Hz can alternate between two and three
      // display frames at 60 Hz. A skipped last update must still be shown.
      const second = Duration.microsecondsPerSecond;
      final time = frame.inMicroseconds * limit;
      if (time ~/ second == previous.inMicroseconds * limit ~/ second) {
        _trailingFrame ??= Timer(
          Duration(microseconds: ((second - time % second) / limit).ceil()),
          () {
            _trailingFrame = null;
            scheduler.scheduleFrame();
          },
        );
        return;
      }
      _trailingFrame?.cancel();
      _trailingFrame = null;
    }
    if (!_canCapture(_source, _size)) {
      throw StateError('Web Glass page is no longer available');
    }
    final next = _source.toImageSync(pixelRatio: pixelRatio);
    _page.dispose();
    _page = next;
    _parameters = null;
    _revision++;
  }

  ui.Image? _texture;
  (double, double, double)? _parameters;

  /// Invalidate the filtered page and local panel images without recapturing
  /// the page, even when the frame rate is set to once.
  void updateDim(Color color) {
    if (_dim == color) return;
    _dim = color;
    _parameters = null;
    _revision++;
  }

  Rect get _pageBounds =>
      Rect.fromLTWH(0, 0, _page.width.toDouble(), _page.height.toDouble());

  void _paintPage(Canvas canvas) {
    final amount = strength.value;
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
    canvas.drawRect(
      _pageBounds,
      Paint()..color = dim.withValues(alpha: dim.a * amount),
    );
  }

  /// Page pixel bounds including the shader's 21-pixel reach, tangential
  /// samples, and three sigmas of local blur. Keep texel centers aligned.
  Rect sampleBounds(Rect panel, Offset scale, double sigma) {
    final padding = scale * (24 + 3 * sigma);
    final area = Rect.fromPoints(
      panel.topLeft - padding,
      panel.bottomRight + padding,
    ).intersect(_pageBounds);
    return Rect.fromLTRB(
      area.left.floorToDouble(),
      area.top.floorToDouble(),
      area.right.ceilToDouble(),
      area.bottom.ceilToDouble(),
    );
  }

  /// The page is dimmed before adding menu content. The local blur then
  /// applies to the whole stack, including any glass already drawn below.
  ui.Image compose(
    Rect bounds,
    Offset blurPixels,
    List<ui.EngineLayer> layers,
  ) {
    final recorder = ui.PictureRecorder();
    _paintPage(Canvas(recorder, bounds)..clipRect(bounds));
    final page = recorder.endRecording();
    ui.ImageFilterEngineLayer? filter;
    ui.OffsetEngineLayer? shift;
    ui.TransformEngineLayer? scale;
    ui.Scene? scene;
    try {
      final builder = ui.SceneBuilder();
      if (blurPixels != Offset.zero) {
        filter = builder.pushImageFilter(
          ui.ImageFilter.blur(
            sigmaX: blurPixels.dx,
            sigmaY: blurPixels.dy,
            tileMode: TileMode.clamp,
          ),
        );
      }
      shift = builder.pushOffset(-bounds.left, -bounds.top);
      builder.addPicture(Offset.zero, page);
      scale = builder.pushTransform(
        Matrix4.diagonal3Values(pixelRatio, pixelRatio, 1).storage,
      );
      for (final layer in layers) {
        builder.addRetained(layer);
      }
      builder.pop();
      builder.pop();
      if (filter != null) builder.pop();
      scene = builder.build();
      return scene.toImageSync(bounds.width.toInt(), bounds.height.toInt());
    } finally {
      scene?.dispose();
      scale?.dispose();
      shift?.dispose();
      filter?.dispose();
      page.dispose();
    }
  }

  ui.Image texture(Offset scale, double sigma) {
    final amount = strength.value;
    final parameters = (amount, sigma * scale.dx, sigma * scale.dy);
    if (_parameters == parameters) return _texture!;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    // Blur the page, then dim it, then apply the local glass blur before
    // refraction. Sigma on the route is in screen units, on the pane in local units.
    if (sigma > 0) {
      canvas.saveLayer(
        _pageBounds,
        Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: parameters.$2,
            sigmaY: parameters.$3,
            tileMode: TileMode.clamp,
          ),
      );
    }
    _paintPage(canvas);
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
    _trailingFrame?.cancel();
    _texture?.dispose();
    _page.dispose();
  }
}
