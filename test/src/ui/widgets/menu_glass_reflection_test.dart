import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/routes/smart_context_menu_route.dart';
import 'package:smart_context_menu/src/ui/state/smart_context_menu_glass_shader.dart';
import 'package:smart_context_menu/src/ui/state/web_glass_backdrop.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_glass_surface.dart';

void main() {
  for (final (withHeader, gap) in [(true, 12.0), (false, 12.0), (true, 48.0)]) {
    testWidgets(
      'glass reflects a nearby preview (header: $withHeader, gap: $gap)',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(800, 600);
        addTearDown(tester.view.reset);
        final program = await tester.runAsync(
          () => ui.FragmentProgram.fromAsset(
            'lib/src/ui/shaders/smart_context_menu_glass.frag',
          ),
        );
        final screen = GlobalKey();
        final page = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: screen,
            child: CupertinoApp(
              theme: const CupertinoThemeData(brightness: Brightness.dark),
              builder: (_, child) => SmartContextMenuTheme(
                brightness: Brightness.dark,
                child: child!,
              ),
              home: ColoredBox(
                key: page,
                color: const Color(0xFF101010),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final anchor = page.currentContext!;
        final root = Navigator.of(anchor);
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawColor(const Color(0xFF007AFF), BlendMode.src);
        final picture = recorder.endRecording();
        final preview = picture.toImageSync(280, 40);
        picture.dispose();
        addTearDown(preview.dispose);
        var tapped = false;
        final theme = SmartContextMenuThemeData(
          brightness: Brightness.dark,
          config: SmartContextMenuConfig(
            menuGap: gap,
            webGlassFrameRate: SmartContextMenuFrameRate.once,
          ),
        );
        root.push(
          SmartContextMenuRoute(
            anchorRect: const Rect.fromLTWH(260, 200, 280, 40),
            snapshot: AlwaysStoppedAnimation(preview),
            heroTag: 'preview',
            items: [
              SmartContextMenuItem.simple(
                title: 'Copy',
                onTap: () => tapped = true,
              ),
            ],
            headerSliversBuilder: !withHeader
                ? null
                : (_, _) => [
                    const PinnedHeaderSliver(
                      child: Center(
                        child: SmartContextMenuPanel(
                          width: 280,
                          child: SizedBox(width: double.infinity, height: 44),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  ],
            theme: theme,
            glass: SmartContextMenuGlassShader.resolve(
              program!,
              theme.style.glassStyle,
              anchor,
            ),
            // Exercise the Web Glass composition path on the default test
            // renderer and the native backdrop filter with --enable-impeller.
            webPage: ui.ImageFilter.isShaderFilterSupported
                ? null
                : webGlassPage(anchor, root)!,
          ),
        );
        await tester.pumpAndSettle();
        final panels = find.byType(SmartContextMenuGlassSurface);
        expect(panels, findsNWidgets(withHeader ? 2 : 1));
        final boundary =
            screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final data = await tester.runAsync(() async {
          final image = await boundary.toImage();
          try {
            return await image.toByteData();
          } finally {
            image.dispose();
          }
        });
        final width = boundary.size.width.round();
        int blueMinusRedAt(int y) {
          final offset = (y * width + width ~/ 2) * 4;
          return data!.getUint8(offset + 2) - data.getUint8(offset);
        }

        expect(blueMinusRedAt(220), greaterThan(200), reason: 'blue preview');
        if (withHeader) {
          final bottom = tester.getBottomLeft(panels.first).dy.round();
          expect(
            blueMinusRedAt(bottom - 1),
            greaterThan(10),
            reason: 'header rim',
          );
        }
        final top = tester.getTopLeft(panels.last).dy.round();
        expect(
          blueMinusRedAt(top),
          gap == 12 ? greaterThan(10) : lessThan(10),
          reason: 'menu rim',
        );
        await tester.tap(find.text('Copy'));
        await tester.pumpAndSettle();
        expect(tapped, isTrue);
        expect(panels, findsNothing);
      },
    );
  }
}
