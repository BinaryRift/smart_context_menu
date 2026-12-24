import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Paint the preview before the menu so the glass can sample it. The
/// pinned headers remain outside this group and paint over both.
final class SmartContextMenuGlassBody extends SliverMainAxisGroup {
  const SmartContextMenuGlassBody({super.key, required super.slivers});

  @override
  RenderSliverMainAxisGroup createRenderObject(BuildContext context) =>
      _RenderGlassBody();
}

final class _RenderGlassBody extends RenderSliverMainAxisGroup {
  @override
  void paint(PaintingContext context, Offset offset) {
    // The preview, gap and menu occupy disjoint layout extents, so their
    // scroll geometry and hit testing can stay in layout order.
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (!child.geometry!.visible) continue;
      final data = child.parentData! as SliverPhysicalParentData;
      context.paintChild(child, offset + data.paintOffset);
    }
  }
}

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
