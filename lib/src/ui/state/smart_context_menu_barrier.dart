import 'package:flutter/widgets.dart';

import '../../core/ui/gestures/gesture_thresholds.dart';
import '../extensions/render_object_ext.dart';

/// Distinguishes taps outside the menu, preview and header from scrolling.
final class SmartContextMenuBarrier {
  final GlobalKey menuKey = GlobalKey();
  final GlobalKey previewKey = GlobalKey();
  final List<GlobalKey> _headerKeys = [];
  Offset? _pointerDownPos;
  bool _isScrolling = false;

  GlobalKey headerKeyOf(int index) {
    while (_headerKeys.length <= index) {
      _headerKeys.add(GlobalKey());
    }
    return _headerKeys[index];
  }

  /// Whether [position] is on the menu, the preview or a widget in the
  /// header slivers, so a tap there does not close the menu.
  bool _isOnContent(BuildContext context, Offset position) {
    RenderObject? find(GlobalKey key) => key.currentContext?.findRenderObject();

    final menu = find(menuKey);
    final preview = find(previewKey);
    final header = [for (final key in _headerKeys) ?find(key)];
    return (menu is RenderBox && menu.containsGlobal(position)) ||
        (preview is RenderBox && preview.containsGlobal(position)) ||
        header.anyHitAt(position, viewId: View.of(context).viewId);
  }

  void handlePointerDown(PointerDownEvent event) {
    _pointerDownPos = event.position;
  }

  bool shouldDismiss(
    BuildContext context,
    PointerUpEvent event, {
    required bool dismissible,
  }) {
    if (_pointerDownPos == null) return false;
    if (!dismissible) {
      _pointerDownPos = null;
      return false;
    }

    if (_isScrolling) {
      _isScrolling = false;
      return false;
    }

    // Ignore tiny finger movements: treat as a tap only within tap slop.
    final double distance = (event.position - _pointerDownPos!).distance;
    _pointerDownPos = null;
    return distance <= GestureThresholds.tapSlop &&
        !_isOnContent(context, event.position);
  }

  bool handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null) {
      _isScrolling = true;
    }
    return false;
  }
}
