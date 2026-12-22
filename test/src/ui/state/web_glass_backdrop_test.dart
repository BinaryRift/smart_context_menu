import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/routes/smart_context_menu_route.dart';
import 'package:smart_context_menu/src/ui/state/web_glass_backdrop.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_glass_surface.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_highlight.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_panel.dart';
import 'package:smart_context_menu/src/ui/widgets/web_glass_sliver.dart';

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
    final background = RepaintBoundary(
      key: page,
      child: const ColoredBox(color: black),
    );
    await tester.pumpWidget(background);
    final source = WebGlassBackdrop.capture(
      page: page.currentContext!.findRenderObject()! as RenderRepaintBoundary,
      size: const Size(320, 400),
      pixelRatio: 2,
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
    await tester.pumpWidget(
      Directionality(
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
                    child: ColoredBox(color: red, child: SizedBox(height: 100)),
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
                      child: SizedBox(width: double.infinity, height: 100),
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 400)),
              ],
            ),
          ),
        ),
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
    await tester.pumpWidget(const SizedBox.shrink());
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
    void open(RenderRepaintBoundary source) {
      const config = SmartContextMenuConfig();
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

    open(page);
    await tester.pumpAndSettle();
    final first = backdrop()!;
    expect(find.byType(SmartContextMenuGlassSurface), findsOneWidget);
    final image = first.texture(const Offset(1, 1), 1);
    expect(first.texture(const Offset(1, 1), 1), same(image));
    final changed = first.texture(const Offset(1.1, 1), 1);
    expect(image.debugDisposed, isTrue);
    root.pop();
    await tester.pumpAndSettle();
    expect(changed.debugDisposed, isTrue);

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
