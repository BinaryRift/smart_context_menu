import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives each sliver its own layer for glass panels painted after it.
final class WebGlassSliver extends SingleChildRenderObjectWidget {
  const WebGlassSliver({super.key, required Widget sliver})
    : super(child: sliver);

  @override
  RenderProxySliver createRenderObject(BuildContext context) => _RenderSliver();
}

final class _RenderSliver extends RenderProxySliver {
  @override
  bool get isRepaintBoundary => true;

  @override
  OffsetLayer updateCompositedLayer({required OffsetLayer? oldLayer}) =>
      oldLayer ?? _SliverLayer(this);
}

final class _SliverLayer extends OffsetLayer {
  final RenderSliver sliver;
  _SliverLayer(this.sliver);

  ui.EngineLayer get retained => engineLayer!;
}

/// The preview paints first, followed by the menu, then the headers.
/// Only earlier siblings have finished compositing. Reuse their layers in
/// a separate scene, without re-entering any glass panel's addToScene.
List<ui.EngineLayer> lowerWebGlassLayers(Layer panel, Rect area) {
  Layer? layer = panel.parent;
  while (layer != null && layer is! _SliverLayer) {
    layer = layer.parent;
  }
  final result = <ui.EngineLayer>[];
  for (
    Layer? lower = layer?.previousSibling;
    lower != null;
    lower = lower.previousSibling
  ) {
    if (lower is! _SliverLayer ||
        !lower.sliver.paintBounds.shift(lower.offset).overlaps(area)) {
      continue;
    }
    // A platform view can be missing from the image while the rest of the
    // sliver is usable. Let the actual composition decide whether it succeeds.
    result.add(lower.retained);
  }
  return result.reversed.toList(growable: false);
}
