import 'package:flutter/widgets.dart';

/// Can align overflowing content before the preview's Hero measures its slot.
final class SmartContextMenuScrollController extends ScrollController {
  double? _extraTopPadding;
  double? _previewShift;

  /// Only the part of a header resize that moves the preview in the
  /// scrollable content needs to be offset during layout.
  void headerResizedOnLayout(double previewShift) {
    _previewShift = previewShift;
  }

  /// Ignore overflow caused only by provisional padding on the first layout.
  void scrollToBottomOnLayout({double extraTopPadding = 0}) {
    _extraTopPadding = extraTopPadding;
  }

  bool takePendingScrollToBottom(double maxScrollExtent) {
    final extraTopPadding = _extraTopPadding;
    _extraTopPadding = null;
    return extraTopPadding != null && maxScrollExtent > extraTopPadding;
  }

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _SmartMenuScrollPosition(
      controller: this,
      physics: physics,
      context: context,
      oldPosition: oldPosition,
    );
  }
}

final class _SmartMenuScrollPosition extends ScrollPositionWithSingleContext {
  final SmartContextMenuScrollController controller;

  _SmartMenuScrollPosition({
    required this.controller,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    final shift = controller._previewShift;
    controller._previewShift = null;
    var target = pixels;
    if (controller.takePendingScrollToBottom(maxScrollExtent)) {
      target = maxScrollExtent;
    } else if (shift != null && hasContentDimensions) {
      if (pixels >= this.maxScrollExtent) {
        target = maxScrollExtent;
      } else if (pixels > this.minScrollExtent) {
        // Mid-scroll, keep the same part of the preview on screen. At
        // the top, let the header push the preview down as it grows.
        target = (pixels + shift).clamp(minScrollExtent, maxScrollExtent);
      }
    }
    if (target != pixels) {
      correctBy(target - pixels);
      // Lay out the slivers at the new offset before painting the preview.
      return false;
    }

    return super.applyContentDimensions(minScrollExtent, maxScrollExtent);
  }
}
