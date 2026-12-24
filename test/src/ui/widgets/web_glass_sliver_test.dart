import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart'
    show PaintingContext, PlatformViewLayer, RenderBox, RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/state/web_glass_backdrop.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_content.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_glass_surface.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_panel.dart';
import 'package:smart_context_menu/src/ui/widgets/web_glass_sliver.dart';

// Contribute a platform view layer without registering a native view.
class _PlatformView extends LeafRenderObjectWidget {
  const _PlatformView();

  @override
  RenderBox createRenderObject(BuildContext context) => _RenderPlatformView();
}

class _RenderPlatformView extends RenderBox {
  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void performLayout() => size = constraints.biggest;

  @override
  void paint(PaintingContext context, Offset offset) {
    context.addLayer(PlatformViewLayer(rect: offset & size, viewId: 1));
  }
}

void main() {
  testWidgets('pinned glass samples the moving slivers in paint order', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(640, 800);
    addTearDown(tester.view.reset);
    final program = await tester.runAsync(
      () => ui.FragmentProgram.fromAsset(
        'lib/src/ui/shaders/smart_context_menu_glass.frag',
      ),
    );
    final page = GlobalKey();
    final overlay = GlobalKey();
    final controller = ScrollController();
    addTearDown(controller.dispose);
    const black = Color(0xFF000000);
    const red = Color(0xFFFF0000);
    const green = Color(0xFF00FF00);
    const blue = Color(0xFF0000FF);
    final photo = ValueNotifier<ui.Image?>(null);
    addTearDown(photo.dispose);
    final background = RepaintBoundary(
      key: page,
      child: ColoredBox(
        color: black,
        child: ValueListenableBuilder(
          valueListenable: photo,
          builder: (_, image, _) => RawImage(image: image, fit: BoxFit.fill),
        ),
      ),
    );
    await tester.pumpWidget(background);
    final source = WebGlassBackdrop.capture(
      page: page.currentContext!.findRenderObject()! as RenderRepaintBoundary,
      size: const Size(320, 400),
      pixelRatio: 2,
      frameRate: SmartContextMenuFrameRate.auto,
      dim: CupertinoColors.transparent,
      blur: null,
      strength: const AlwaysStoppedAnimation(1),
      onFailure: () => fail('Unexpected fallback'),
    )!;
    addTearDown(source.dispose);
    const style = SmartContextMenuStyle(
      glassStyle: SmartContextMenuGlassStyle(color: blue),
      menuShadows: [],
    );
    // A half-black tint distinguishes sampled pixels from uncovered slivers.
    const tinted = SmartContextMenuStyle(
      glassStyle: SmartContextMenuGlassStyle(
        color: Color(0x80000000),
        refraction: 0,
        edgeHighlight: 0,
      ),
      menuShadows: [],
    );
    final menu = Directionality(
      textDirection: TextDirection.ltr,
      child: SmartContextMenuPanelScope(
        style: style,
        glass: (program: program!, style: style.glassStyle),
        webBackdrop: source,
        child: RepaintBoundary(
          key: overlay,
          child: CustomScrollView(
            controller: controller,
            slivers: [
              SmartContextMenuContent(
                headerCount: 1,
                initialTop: 0,
                topPadding: (_) => 0,
                slivers: const [
                  WebGlassSliver(
                    sliver: PinnedHeaderSliver(
                      child: Center(
                        child: SmartContextMenuPanel(
                          width: 120,
                          style: tinted,
                          child: SizedBox(width: double.infinity, height: 60),
                        ),
                      ),
                    ),
                  ),
                  SmartContextMenuGlassBody(
                    slivers: [
                      WebGlassSliver(
                        sliver: SliverToBoxAdapter(
                          // A platform view in the corner must not suppress the red
                          // pixels under the pinned panel in the middle.
                          child: ColoredBox(
                            color: red,
                            child: SizedBox(
                              height: 100,
                              child: Align(
                                alignment: Alignment.topLeft,
                                child: SizedBox.square(
                                  dimension: 10,
                                  child: _PlatformView(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      WebGlassSliver(
                        sliver: SliverToBoxAdapter(
                          child: ColoredBox(
                            color: green,
                            child: SizedBox(height: 100),
                          ),
                        ),
                      ),
                      WebGlassSliver(
                        sliver: SliverToBoxAdapter(
                          child: SmartContextMenuPanel(
                            child: SizedBox(
                              width: double.infinity,
                              height: 100,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 400)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [background, menu],
      ),
    );
    expect(find.byType(SmartContextMenuGlassSurface), findsNWidgets(2));
    Future<void> check(double offset, Color expected) async {
      controller.jumpTo(offset);
      await tester.pump();
      final boundary =
          overlay.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final pixel = await tester.runAsync(() async {
        final image = await boundary.toImage();
        try {
          final data = await image.toByteData();
          final offset = (30 * image.width + 160) * 4;
          return Color.fromARGB(
            data!.getUint8(offset + 3),
            data.getUint8(offset),
            data.getUint8(offset + 1),
            data.getUint8(offset + 2),
          );
        } finally {
          image.dispose();
        }
      });
      expect(pixel, expected);
    }

    await check(0, black);
    await check(65, const Color(0xFF7F0000));
    await check(165, const Color(0xFF007F00));
    await check(265, const Color(0xFF00007F));
    await check(165, const Color(0xFF007F00));
    await check(0, black);

    // Both panels must see a late image in this frame, even when the
    // overlapping slivers and their relative positions haven't changed.
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(red, BlendMode.src);
    final picture = recorder.endRecording();
    photo.value = picture.toImageSync(2, 2);
    picture.dispose();
    final revision = source.revision;
    await tester.pump(const Duration(milliseconds: 16));
    expect(source.revision, revision + 1);
    await check(0, const Color(0xFF7F0000));
    expect(source.revision, revision + 1);
    await tester.pumpWidget(const SizedBox.shrink());
    photo.value!.dispose();
  });
}
