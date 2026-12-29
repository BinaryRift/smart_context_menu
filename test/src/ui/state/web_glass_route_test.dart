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

void main() {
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
    void open(
      RenderRepaintBoundary source, {
      SmartContextMenuConfig config = const SmartContextMenuConfig(),
    }) {
      final theme = SmartContextMenuThemeData(config: config);
      root.push(
        SmartContextMenuRoute(
          anchorRect: tester.getRect(find.text('Anchor')),
          snapshot: const AlwaysStoppedAnimation(null),
          heroTag: 'test',
          items: [SmartContextMenuItem.simple(title: 'Copy')],
          theme: theme,
          glass: (program: program!, style: theme.style.glassStyle),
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
