import 'package:flutter/widgets.dart'
    show ChangeNotifier, Matrix4, Offset, Size;

import '../../core/ui/motion/tokens/motion_scales.dart';
import '../../core/ui/motion/tokens/motion_translation_factor.dart';
import '../../core/ui/motion/tokens/motion_translation.dart';

/// Transforms the menu while the pointer presses or drags it.
final class SmartContextMenuStretchController extends ChangeNotifier {
  double _pressScale = MotionScale.none.x;
  double _scaleX = MotionScale.none.x;
  double _scaleY = MotionScale.none.y;
  double _translateX = MotionTranslationFactor.none.dx;
  double _translateY = MotionTranslationFactor.none.dy;

  /// The menu shift, followed by the preview.
  Offset get translation => Offset(_translateX, _translateY);

  double get pressScale => _pressScale;

  Matrix4 get transform => Matrix4.identity()
    ..setTranslationRaw(
      _translateX,
      _translateY,
      MotionTranslationFactor.none.dz,
    )
    ..setEntry(0, 0, _scaleX)
    ..setEntry(1, 1, _scaleY)
    ..setEntry(2, 2, MotionScale.none.value);

  bool get _isStretched =>
      _pressScale != MotionScale.none.x ||
      _scaleX != MotionScale.none.x ||
      _scaleY != MotionScale.none.y ||
      _translateX != MotionTranslationFactor.none.dx ||
      _translateY != MotionTranslationFactor.none.dy;

  void press() {
    if (_pressScale == MotionScale.menuPressed.x) return;
    _pressScale = MotionScale.menuPressed.x;
    notifyListeners();
  }

  /// Stretches the menu along the pointer offset [delta] from the press and
  /// compresses it across that offset. [menuSize] bounds both effects.
  void stretch(Offset delta, Size menuSize) {
    final maxTranslation = MotionTranslationFactor.full;
    final double relX = (delta.dx / menuSize.width).clamp(
      -maxTranslation.dx,
      maxTranslation.dx,
    );
    final double relY = (delta.dy / menuSize.height).clamp(
      -maxTranslation.dy,
      maxTranslation.dy,
    );

    final maxScale = MotionScale.stretch;
    final minScale = MotionScale.dragCompression;
    final horizontal = relX.abs();
    final vertical = relY.abs();
    _scaleX =
        MotionScale.none.x +
        horizontal * (maxScale.x - MotionScale.none.x) +
        vertical * (minScale.x - MotionScale.none.x);
    _scaleY =
        MotionScale.none.y +
        vertical * (maxScale.y - MotionScale.none.y) +
        horizontal * (minScale.y - MotionScale.none.y);

    _translateX = relX * MotionTranslation.subtle.dx;
    _translateY = relY * MotionTranslation.subtle.dy;

    notifyListeners();
  }

  void reset() {
    if (!_isStretched) return;
    _pressScale = MotionScale.none.x;
    _scaleX = MotionScale.none.x;
    _scaleY = MotionScale.none.y;
    _translateX = MotionTranslationFactor.none.dx;
    _translateY = MotionTranslationFactor.none.dy;
    notifyListeners();
  }
}
