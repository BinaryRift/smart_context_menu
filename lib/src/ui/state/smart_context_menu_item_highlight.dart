import 'dart:async' show Timer;

import 'package:flutter/widgets.dart' show Key, VoidCallback;

import '../../core/ui/motion/tokens/motion_durations.dart';
import 'smart_context_menu_hover_controller.dart';

/// Tracks one item's highlight as the pointer moves between menu items.
/// A quick tap holds the highlight until the minimum press time has elapsed.
final class SmartContextMenuItemHighlight {
  final Key? itemKey;
  final bool Function() canTap;
  final VoidCallback onChanged;
  final VoidCallback onPress;
  final VoidCallback onTap;

  SmartContextMenuItemHighlight({
    required this.itemKey,
    required this.canTap,
    required this.onChanged,
    required this.onPress,
    required this.onTap,
  });

  SmartContextMenuHoverController? _controller;
  Timer? _timer;
  bool _held = false;
  bool _pressed = false;
  bool _hovered = false;

  bool get isPressed => _pressed;
  bool get isHovered => _hovered;

  void attach(SmartContextMenuHoverController? controller) {
    if (controller == _controller) return;
    _timer?.cancel();
    _controller?.removeListener(_handlePointer);
    _controller?.forget(this);
    _controller = controller;
    controller?.addListener(_handlePointer);
    sync();
  }

  void dispose() => attach(null);

  /// Follow the pointer when the item changes under it without triggering
  /// a tap or haptic feedback. The caller is already rebuilding the item.
  void sync() {
    final pointer = _pointerState;
    _pressed = pointer.isPressed;
    _hovered = pointer.isHovered;
    _held = false;
  }

  /// An interactive child or a cursor outside this item has no item key.
  void updateCursor(Key? keyAtCursor) {
    final key = itemKey;
    if (key != null && keyAtCursor == key) {
      _controller?.hover(this, key);
    } else {
      _controller?.unhover(this);
    }
  }

  ({bool isPressed, bool isHovered}) get _pointerState {
    final controller = _controller;
    if (controller == null || controller.value != itemKey || !canTap()) {
      return (isPressed: false, isHovered: false);
    }
    return (
      isPressed: !controller.isPointerHover,
      isHovered: controller.isCursor,
    );
  }

  void _handlePointer() {
    final released = _controller!.isPointerReleased;
    final wasHighlighted = _pressed || _hovered;
    final (isPressed: pressing, :isHovered) = _pointerState;

    if (pressing && (!_pressed || _held)) {
      _held = false;
      _timer?.cancel();
      _timer = Timer(MotionDurations.ultraFast, _endHold);
    }
    final pressed = pressing || _held;
    if (pressed != _pressed || isHovered != _hovered) {
      _pressed = pressed;
      _hovered = isHovered;
      onChanged();
      if (!wasHighlighted && pressed) onPress();
    }

    if (released && pressing) {
      onTap();
      if (_timer?.isActive ?? false) {
        _held = true;
      } else {
        _pressed = false;
        onChanged();
      }
    }
  }

  void _endHold() {
    if (!_held) return;
    _held = false;
    _pressed = false;
    onChanged();
  }
}
