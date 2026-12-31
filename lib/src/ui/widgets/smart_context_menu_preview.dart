import 'dart:ui' as ui show Image;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';

import '../../core/ui/gestures/gesture_thresholds.dart';
import '../../core/ui/motion/tokens/motion_translation.dart';
import '../layout/smart_context_menu_horizontal_layout.dart';
import 'smart_context_menu_motion.dart';

/// The snapshot of the widget above the open menu.
///
/// Follows [motion] and writes to it while dragged, with resistance and up
/// to a small distance, so the preview feels attached to its place.
final class SmartContextMenuPreview extends StatefulWidget {
  final ValueListenable<ui.Image?> snapshot;
  final Size size;
  final String heroTag;
  final SmartContextMenuHorizontalLayout layout;
  final ValueNotifier<Offset> motion;
  final VoidCallback? onTap;
  final String semanticLabel;

  /// The key of the box with the snapshot, without the padding around it.
  final GlobalKey snapshotKey;

  const SmartContextMenuPreview({
    super.key,
    required this.snapshot,
    required this.size,
    required this.heroTag,
    required this.layout,
    required this.motion,
    required this.snapshotKey,
    this.onTap,
    required this.semanticLabel,
  });

  @override
  State<SmartContextMenuPreview> createState() =>
      _SmartContextMenuPreviewState();
}

final class _SmartContextMenuPreviewState
    extends State<SmartContextMenuPreview> {
  Offset _startPosition = MotionTranslation.none.toOffset;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final snapshot = Hero(
      tag: widget.heroTag,
      child: ValueListenableBuilder(
        valueListenable: widget.snapshot,
        builder: (_, image, _) => RawImage(image: image, fit: BoxFit.fill),
      ),
    );
    return SmartContextMenuMotion(
      motion: widget.motion,
      builder: (context, offset, child) {
        return Transform.translate(offset: offset, child: child);
      },
      child: GestureDetector(
        excludeFromSemantics: true,
        onTap: onTap,
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: (_) => _reset(),
        onPanCancel: _reset,
        child: Padding(
          padding: widget.layout.padding,
          child: Align(
            alignment: widget.layout.previewAlignment,
            child: SizedBox.fromSize(
              key: widget.snapshotKey,
              size: widget.size,
              // Only the image bounds belong to the button, not the padding.
              child: onTap == null
                  ? ExcludeSemantics(child: snapshot)
                  : Semantics(
                      button: true,
                      label: widget.semanticLabel,
                      onTap: onTap,
                      child: snapshot,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  void _onPanStart(DragStartDetails details) {
    _startPosition = details.localPosition;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final Offset delta = details.localPosition - _startPosition;
    final double maxTranslation = MotionTranslation.subtle.dx;

    final double tx = (delta.dx * GestureThresholds.dragResistance).clamp(
      -maxTranslation,
      maxTranslation,
    );
    final double ty = (delta.dy * GestureThresholds.dragResistance).clamp(
      -maxTranslation,
      maxTranslation,
    );

    widget.motion.value = Offset(tx, ty);
  }

  void _reset() {
    widget.motion.value = MotionTranslation.none.toOffset;
    _startPosition = MotionTranslation.none.toOffset;
  }
}
