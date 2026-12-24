import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Measures the headers and applies the space above them in the same frame.
/// The group includes the preview and menu so a pinned header stays pinned
/// until the entire menu scrolls out of view.
final class SmartContextMenuContent extends SingleChildRenderObjectWidget {
  final int headerCount;
  final double initialTop;
  final double Function(double headerExtent) topPadding;

  SmartContextMenuContent({
    super.key,
    required this.headerCount,
    required this.initialTop,
    required this.topPadding,
    required List<Widget> slivers,
  }) : super(child: SliverMainAxisGroup(slivers: slivers));

  @override
  RenderSmartContextMenuContent createRenderObject(BuildContext context) =>
      RenderSmartContextMenuContent(this);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSmartContextMenuContent renderObject,
  ) {
    renderObject.update(this);
  }
}

final class RenderSmartContextMenuContent
    extends RenderSliverEdgeInsetsPadding {
  late int _headerCount;
  late double Function(double) _topPadding;

  RenderSmartContextMenuContent(SmartContextMenuContent content) {
    update(content);
  }

  void update(SmartContextMenuContent content) {
    _headerCount = content.headerCount;
    _topPadding = content.topPadding;
    resolvedPadding = EdgeInsets.only(top: content.initialTop);
    markNeedsLayout();
  }

  @override
  EdgeInsets resolvedPadding = EdgeInsets.zero;

  @override
  void performLayout() {
    // Start with the previous padding. Only a change in the space above
    // the headers needs a second layout before painting.
    super.performLayout();
    if (geometry!.scrollOffsetCorrection != null) return;

    final group = child! as RenderSliverMainAxisGroup;
    var sliver = group.firstChild;
    var extent = 0.0;
    for (var i = 0; i < _headerCount; i++) {
      extent += sliver!.geometry!.scrollExtent;
      sliver = group.childAfter(sliver);
    }
    final top = _topPadding(extent);
    if (top == resolvedPadding.top) return;
    resolvedPadding = EdgeInsets.only(top: top);
    super.performLayout();
  }
}
