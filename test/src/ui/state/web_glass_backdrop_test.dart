import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart'
    show PaintingContext, PlatformViewLayer, RenderBox, RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/routes/smart_context_menu_route.dart';
import 'package:smart_context_menu/src/ui/state/smart_context_menu_glass_shader.dart';
import 'package:smart_context_menu/src/ui/state/web_glass_backdrop.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_glass_surface.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_highlight.dart';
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

Widget _background(GlobalKey key, Color color) => RepaintBoundary(
  key: key,
  child: ColoredBox(color: color),
);

WebGlassBackdrop _capture(GlobalKey key, SmartContextMenuFrameRate rate) {
  final page = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final source = WebGlassBackdrop.capture(
    page: page,
    size: page.size,
    pixelRatio: 1,
    frameRate: rate,
    dim: CupertinoColors.transparent,
    blur: null,
    strength: const AlwaysStoppedAnimation(1),
    onFailure: () => fail('Unexpected fallback'),
  )!;
  addTearDown(source.dispose);
  return source;
}

void main() {
  testWidgets(
    'shares the current page across panels and flushes a skipped frame',
    (tester) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = const Size(300, 240);
      addTearDown(tester.view.reset);
      final page = GlobalKey();
      await tester.pumpWidget(_background(page, const Color(0xFF000000)));
      final live = _capture(page, SmartContextMenuFrameRate.auto);
      final once = _capture(page, SmartContextMenuFrameRate.once);
      final limited = _capture(page, const SmartContextMenuFrameRate.limit(24));
      ui.Image texture(WebGlassBackdrop page) =>
          page.texture(const Offset(1, 1), 0);
      final original = texture(live);
      expect(original.width, 100);
      expect(original.height, 80);

      await tester.pumpWidget(
        _background(page, const Color(0xFFFF0000)),
        duration: const Duration(milliseconds: 5),
      );
      live.refresh();
      final updated = texture(live);
      expect(original.debugDisposed, isTrue);
      live.refresh();
      expect(texture(live), same(updated));
      expect(live.revision, 1);
      once.refresh();
      limited.refresh();
      expect(once.revision, 0);
      expect(limited.revision, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);

      await tester.pump(const Duration(milliseconds: 50));
      limited.refresh();
      expect(limited.revision, 1);
      for (final source in [live, limited, once]) {
        final bytes = await tester.runAsync(() => texture(source).toByteData());
        expect(bytes!.getUint8(0), source == once ? 0 : 255);
      }
      // Changing the dim updates the texture while the once snapshot stays black.
      final cached = texture(once);
      once.updateDim(const Color(0x800000FF));
      final tinted = await tester.runAsync(() => texture(once).toByteData());
      expect(cached.debugDisposed, isTrue);
      expect(tinted!.getUint8(0), 0);
      expect(tinted.getUint8(2), 128);

      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets('adapts to Flutter changing from 60 to 120 fps and back', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(120, 120);
    addTearDown(tester.view.reset);
    final page = GlobalKey();
    await tester.pumpWidget(_background(page, const Color(0xFF000000)));
    final live = _capture(page, SmartContextMenuFrameRate.auto);
    final at60 = _capture(page, const SmartContextMenuFrameRate.limit(60));
    final at120 = _capture(page, const SmartContextMenuFrameRate.limit(120));
    final once = _capture(page, SmartContextMenuFrameRate.once);

    // Each phase lasts 100 ms. Round frame timestamps to avoid accumulating
    // fractional microseconds when advancing the test clock.
    for (final fps in [60, 120, 60]) {
      final start = live.revision;
      final start60 = at60.revision;
      var previous = Duration.zero;
      for (var frame = 1; frame <= fps ~/ 10; frame++) {
        final time = Duration(
          microseconds: (frame * Duration.microsecondsPerSecond / fps).ceil(),
        );
        await tester.pumpWidget(
          _background(page, Color(0xFF000000 + frame)),
          duration: time - previous,
        );
        previous = time;
        for (final source in [live, at60, at120, once]) {
          source.refresh();
        }
        expect(live.revision, start + frame);
        expect(at120.revision, start + frame);
        expect(at60.revision, start60 + (fps == 120 ? frame ~/ 2 : frame));
        expect(once.revision, 0);
      }
    }
  });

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
                  child: ColoredBox(color: green, child: SizedBox(height: 100)),
                ),
              ),
              WebGlassSliver(
                sliver: SliverToBoxAdapter(
                  child: SmartContextMenuPanel(
                    child: SizedBox(width: double.infinity, height: 100),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: 400)),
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

  testWidgets('uses the root page for a tab and rejects a popup', (
    tester,
  ) async {
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      CupertinoApp(
        navigatorKey: key,
        home: CupertinoTabView(
          builder: (_) => const Center(child: Text('Tab')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final tab = tester.element(find.text('Tab'));
    final root = key.currentState!;
    final page = webGlassPage(tab, root);
    expect(page, isNotNull);
    expect(page, isNot(ModalRoute.of(tab)!.subtreeContext!.findRenderObject()));
    expect(page!.size, tester.getSize(find.byType(CupertinoTabView)));
    showCupertinoModalPopup<void>(
      context: tab,
      builder: (_) => const Text('Popup'),
    );
    await tester.pumpAndSettle();
    expect(webGlassPage(tester.element(find.text('Popup')), root), isNull);
    expect(webGlassPage(tab, root), isNull);
    root.pop();
    await tester.pumpAndSettle();
    expect(webGlassPage(tab, root), same(page));
  });

  for (final web in [false, true]) {
    testWidgets(
      'updates open menu and header glass with the theme (web: $web)',
      (tester) async {
        final program = await tester.runAsync(
          () => ui.FragmentProgram.fromAsset(
            'lib/src/ui/shaders/smart_context_menu_glass.frag',
          ),
        );
        final dispatcher = tester.platformDispatcher;
        addTearDown(dispatcher.clearPlatformBrightnessTestValue);
        dispatcher.platformBrightnessTestValue = Brightness.light;
        await tester.pumpWidget(
          const CupertinoApp(home: Center(child: Text('Anchor'))),
        );
        await tester.pumpAndSettle();
        final anchor = tester.element(find.text('Anchor'));
        final root = Navigator.of(anchor);
        const config = SmartContextMenuConfig(
          webGlassFrameRate: SmartContextMenuFrameRate.once,
          style: SmartContextMenuStyle(
            glassStyle: SmartContextMenuGlassStyle(
              border: BorderSide(color: CupertinoColors.label),
            ),
          ),
        );
        root.push(
          SmartContextMenuRoute(
            anchorRect: tester.getRect(find.text('Anchor')),
            snapshot: null,
            heroTag: 'theme',
            items: [
              SmartContextMenuItem.submenu(
                title: 'Move',
                children: [SmartContextMenuItem.simple(title: 'Archive')],
              ),
            ],
            headerSliversBuilder: (_, _) => [
              const PinnedHeaderSliver(
                child: SmartContextMenuPanel(child: SizedBox(height: 40)),
              ),
            ],
            config: config,
            glass: SmartContextMenuGlassShader.resolve(
              program!,
              config.style.glassStyle,
              anchor,
            ),
            webPage: web ? webGlassPage(anchor, root)! : null,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Move'));
        await tester.pumpAndSettle();
        final surfaces = find.byType(SmartContextMenuGlassSurface);
        Iterable<SmartContextMenuGlassSurface> panels() =>
            tester.widgetList<SmartContextMenuGlassSurface>(surfaces);
        final source = panels().first.webBackdrop;
        if (web) expect(source, isNotNull);
        for (final brightness in [
          Brightness.light,
          Brightness.dark,
          Brightness.light,
        ]) {
          dispatcher.platformBrightnessTestValue = brightness;
          await tester.pumpAndSettle();
          expect(find.text('Archive').hitTestable(), findsOneWidget);
          expect(surfaces, findsNWidgets(2));
          final expected = SmartContextMenuGlassShader.resolve(
            program,
            config.style.glassStyle,
            anchor,
          );
          for (final panel in panels()) {
            expect(panel.program, same(program));
            expect(panel.style, expected.style);
            expect(panel.webBackdrop, same(source));
          }
          if (web) {
            expect(
              source!.dim,
              CupertinoDynamicColor.resolve(
                config.style.backgroundColor,
                anchor,
              ),
            );
          }
        }
        root.pop();
        await tester.pumpAndSettle();
      },
    );
  }

  testWidgets('cancels before capture, reopens and reuses the filtered page', (
    tester,
  ) async {
    final program = await tester.runAsync(
      () => ui.FragmentProgram.fromAsset(
        'lib/src/ui/shaders/smart_context_menu_glass.frag',
      ),
    );
    final key = GlobalKey<NavigatorState>();
    final small = GlobalKey();
    await tester.pumpWidget(
      CupertinoApp(
        navigatorKey: key,
        home: Center(
          child: RepaintBoundary(key: small, child: const Text('Anchor')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final root = key.currentState!;
    final page = webGlassPage(small.currentContext!, root)!;
    void open(
      RenderRepaintBoundary source, {
      SmartContextMenuConfig config = const SmartContextMenuConfig(),
    }) {
      root.push(
        SmartContextMenuRoute(
          anchorRect: tester.getRect(find.text('Anchor')),
          snapshot: null,
          heroTag: 'test',
          items: [SmartContextMenuItem.simple(title: 'Copy')],
          config: config,
          glass: (program: program!, style: config.style.glassStyle),
          webPage: source,
        ),
      );
    }

    WebGlassBackdrop? backdrop() => tester
        .widget<SmartContextMenuPanelScope>(
          find.byType(SmartContextMenuPanelScope, skipOffstage: false),
        )
        .webBackdrop;

    open(page);
    await tester.pump();
    expect(backdrop(), isNull);
    root.pop();
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsNothing);

    open(
      page,
      config: const SmartContextMenuConfig(
        webGlassFrameRate: SmartContextMenuFrameRate.once,
      ),
    );
    await tester.pumpAndSettle();
    final first = backdrop()!;
    expect(first.revision, 0);
    expect(first.pixelRatio, 1);
    expect(find.byType(SmartContextMenuGlassSurface), findsOneWidget);
    final image = first.texture(const Offset(1, 1), 1);
    expect(first.texture(const Offset(1, 1), 1), same(image));
    final changed = first.texture(const Offset(1.1, 1), 1);
    expect(image.debugDisposed, isTrue);
    root.pop();
    await tester.pumpAndSettle();
    expect(changed.debugDisposed, isTrue);

    open(page);
    await tester.pumpAndSettle();
    expect(backdrop()!.revision, greaterThan(0));
    final beforeResize = backdrop()!.texture(const Offset(1, 1), 1);
    // Drop the stale source before compositing the first resized frame.
    addTearDown(tester.view.resetPhysicalSize);
    final size = tester.view.physicalSize;
    tester.view.physicalSize = Size(size.width - 60, size.height);
    await tester.pump(const Duration(milliseconds: 16));
    expect(backdrop(), isNull);
    expect(beforeResize.debugDisposed, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsNothing);

    // An undersized boundary cannot supply the screen. The menu must still work.
    open(small.currentContext!.findRenderObject()! as RenderRepaintBoundary);
    await tester.pumpAndSettle();
    expect(backdrop(), isNull);
    expect(find.byType(SmartContextMenuGlassSurface), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            w.foregroundPainter is SmartContextMenuHighlightPainter,
      ),
      findsOneWidget,
    );
    expect(find.text('Copy').hitTestable(), findsOneWidget);
    root.pop();
    await tester.pumpAndSettle();
  });
}
