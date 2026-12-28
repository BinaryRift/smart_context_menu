import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart'
    show DeviceGestureSettings, DragStartBehavior;
import 'package:smart_context_menu/smart_context_menu.dart';

import 'widgets/contrast_pattern.dart';

const _size = Size.square(320);
const _panel = Size(184, 128);
const _radius = 24.0;
// Keep grid lines sharp so a sampling error is visible on either renderer.
const _glass = SmartContextMenuGlassStyle(
  color: Color(0x33F7FAFF),
  blur: SmartContextMenuBlur.none,
  edgeHighlight: 1,
);

/// Compares an explicit Web sampler with the native backdrop on the same grid.
final class GlassShaderPage extends StatefulWidget {
  const GlassShaderPage({super.key});

  static bool get isSupported =>
      kIsWeb || ui.ImageFilter.isShaderFilterSupported;

  @override
  State<GlassShaderPage> createState() => _GlassShaderPageState();
}

final class _GlassShaderPageState extends State<GlassShaderPage> {
  Offset _center = _size.center(Offset.zero);
  double _x = 1;
  double _y = 1;

  @override
  Widget build(BuildContext context) {
    final width = _panel.width * _x;
    final height = _panel.height * _y;
    Offset clamp(Offset point) => Offset(
      point.dx.clamp(width / 2, _size.width - width / 2),
      point.dy.clamp(height / 2, _size.height - height / 2),
    );
    final rect = Rect.fromCenter(
      center: clamp(_center),
      width: width,
      height: height,
    );
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('Shader test')),
      child: SafeArea(
        child: ListView(
          primary: false,
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              kIsWeb ? 'Image sampler' : 'Native backdrop',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              // Let the grid claim the first movement before the list starts scrolling.
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  gestureSettings: const DeviceGestureSettings(touchSlop: 0),
                ),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  dragStartBehavior: DragStartBehavior.down,
                  onPanStart: (_) => _center = clamp(_center),
                  onPanUpdate: (event) =>
                      setState(() => _center = clamp(_center + event.delta)),
                  child: SizedBox.fromSize(
                    size: _size,
                    child: kIsWeb
                        ? _Sampler(key: ValueKey(dpr), dpr: dpr, rect: rect)
                        : _nativeBackdrop(rect),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Drag to move the glass', textAlign: TextAlign.center),
            _slider('X', _x, (value) => _x = value),
            _slider('Y', _y, (value) => _y = value),
            CupertinoButton(
              onPressed: () => setState(() {
                _center = _size.center(Offset.zero);
                _x = _y = 1;
              }),
              child: const Text('Reset'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nativeBackdrop(Rect rect) => ClipRect(
    child: CustomPaint(
      painter: const ContrastPattern(),
      child: Stack(
        children: [
          Positioned.fromRect(
            rect: rect,
            child: FittedBox(
              fit: BoxFit.fill,
              child: SmartContextMenuPanel(
                width: _panel.width,
                style: const SmartContextMenuStyle(
                  glassStyle: _glass,
                  borderRadius: BorderRadius.all(Radius.circular(_radius)),
                  menuShadows: [],
                ),
                child: SizedBox.fromSize(size: _panel),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _slider(String axis, double value, ValueChanged<double> update) => Row(
    children: [
      Text('Scale $axis'),
      Expanded(
        child: CupertinoSlider(
          min: 0.7,
          max: 1.3,
          value: value,
          onChanged: (v) => setState(() => update(v)),
        ),
      ),
      Text(value.toStringAsFixed(2)),
    ],
  );
}

final class _Sampler extends StatefulWidget {
  final double dpr;
  final Rect rect;
  const _Sampler({super.key, required this.dpr, required this.rect});

  @override
  State<_Sampler> createState() => _SamplerState();
}

final class _SamplerState extends State<_Sampler> {
  ui.Image? _image;
  ui.FragmentShader? _shader;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final program = await ui.FragmentProgram.fromAsset(
        'packages/smart_context_menu/lib/src/ui/shaders/smart_context_menu_glass.frag',
      );
      if (!mounted) return;
      final pixels = (_size.width * widget.dpr).ceil();
      final recorder = ui.PictureRecorder();
      const ContrastPattern().paint(
        Canvas(recorder)..scale(pixels / _size.width),
        _size,
      );
      final picture = recorder.endRecording();
      try {
        final image = await picture.toImage(pixels, pixels);
        if (!mounted) {
          image.dispose();
          return;
        }
        _image = image;
        setState(() => _shader = program.fragmentShader());
      } finally {
        picture.dispose();
      }
    } catch (error) {
      debugPrint('Glass shader test failed: $error');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _shader?.dispose();
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return const Center(child: Text('Could not load the shader test.'));
    }
    if (_shader == null) return const CupertinoActivityIndicator();
    return CustomPaint(painter: _GlassPainter(_image!, _shader!, widget.rect));
  }
}

final class _GlassPainter extends CustomPainter {
  final ui.Image image;
  final ui.FragmentShader shader;
  final Rect rect;

  const _GlassPainter(this.image, this.shader, this.rect);

  @override
  void paint(Canvas canvas, Size size) {
    // Draw both passes in texture pixels. Use the actual rounded image size.
    final width = image.width.toDouble();
    final height = image.height.toDouble();
    final rx = width / size.width;
    final ry = height / size.height;
    final sx = rx * rect.width / _panel.width;
    final sy = ry * rect.height / _panel.height;
    final tint = _glass.color;
    final light = _glass.lightDirection;
    // Same slots as smart_context_menu_glass.frag, including the two floats
    // normally supplied by Impeller.
    final values = <double>[
      width,
      height,
      rect.left * rx,
      rect.top * ry,
      sx,
      sy,
      _panel.width,
      _panel.height,
      _radius,
      _radius,
      _radius,
      _radius,
      1,
      tint.r,
      tint.g,
      tint.b,
      tint.a,
      _glass.refraction,
      _glass.edgeHighlight,
      _glass.rimWidth,
      _glass.bevelWidth,
      light.dx,
      light.dy,
    ];
    for (var i = 0; i < values.length; i++) {
      shader.setFloat(i, values[i]);
    }

    // CanvasKit can lose the sampler between draws. Rebind the cached image.
    shader.setImageSampler(0, image);

    canvas.save();
    canvas.scale(1 / rx, 1 / ry);
    canvas.drawImage(image, Offset.zero, Paint());
    final bounds = Rect.fromLTWH(
      rect.left * rx,
      rect.top * ry,
      rect.width * rx,
      rect.height * ry,
    );
    canvas.clipRRect(RRect.fromRectXY(bounds, _radius * sx, _radius * sy));
    canvas.drawRect(bounds, Paint()..shader = shader);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlassPainter oldDelegate) =>
      image != oldDelegate.image ||
      shader != oldDelegate.shader ||
      rect != oldDelegate.rect;
}
