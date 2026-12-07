import 'package:flutter/widgets.dart';

/// Can align overflowing content before the preview's Hero measures its slot.
final class SmartContextMenuScrollController extends ScrollController {
  double? _extraTopPadding;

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
    if (controller.takePendingScrollToBottom(maxScrollExtent) &&
        pixels != maxScrollExtent) {
      correctBy(maxScrollExtent - pixels);
      // Lay out the slivers at the new offset before painting the preview.
      return false;
    }

    return super.applyContentDimensions(minScrollExtent, maxScrollExtent);
  }
}
