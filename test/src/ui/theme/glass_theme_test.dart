import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/routes/smart_context_menu_route.dart';
import 'package:smart_context_menu/src/ui/state/smart_context_menu_glass_shader.dart';
import 'package:smart_context_menu/src/ui/state/web_glass_backdrop.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_glass_surface.dart';

import '../../../helpers/appearance_tester.dart';

void main() {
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
        const theme = SmartContextMenuThemeData(
          colorResolver: CupertinoDynamicColor.resolve,
          config: SmartContextMenuConfig(
            webGlassFrameRate: SmartContextMenuFrameRate.once,
          ),
          style: SmartContextMenuStyle(
            glassStyle: SmartContextMenuGlassStyle(
              border: BorderSide(color: CupertinoColors.label),
            ),
          ),
        );
        await tester.pumpWidget(
          const CupertinoApp(
            home: SmartContextMenuTheme.fromData(
              data: theme,
              child: Center(child: Text('Anchor')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final anchor = tester.element(find.text('Anchor'));
        final root = Navigator.of(anchor);
        final route = SmartContextMenuRoute(
          anchorRect: tester.getRect(find.text('Anchor')),
          snapshot: const AlwaysStoppedAnimation(null),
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
          theme: theme,
          glass: SmartContextMenuGlassShader.resolve(
            program!,
            theme.style.glassStyle,
            anchor,
          ),
          webPage: web ? webGlassPage(anchor, root)! : null,
        )..captureThemes(from: anchor, root: root, source: theme);
        root.push(route);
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
          expect(
            tester.dividerLookOf(dividers.last).color,
            brightness == Brightness.dark
                ? const Color(0x38FFFFFF)
                : const Color(0x2E000000),
          );
          final expected = SmartContextMenuGlassShader.resolve(
            program,
            theme.style.glassStyle,
            anchor,
          );
          for (final panel in panels()) {
            expect(panel.program, same(program));
            expect(panel.style, expected.style);
            expect(
              panel.style.border.color,
              CupertinoDynamicColor.resolve(CupertinoColors.label, anchor),
            );
            expect(panel.webBackdrop, same(source));
          }
          if (web) {
            expect(
              source!.dim,
              brightness == Brightness.dark
                  ? SmartContextMenuDefaults.backgroundColor.darkColor
                  : SmartContextMenuDefaults.backgroundColor.color,
            );
          }
        }
        // The screen can force dark menus while the system stays light.
        // The source normally recaptures its themes during a build.
        tester.binding.scheduleFrame();
        route.captureThemes(
          from: anchor,
          root: root,
          source: theme.copyWith(brightness: Brightness.dark),
        );
        await tester.pumpAndSettle();
        expect(find.text('Archive').hitTestable(), findsOneWidget);
        expect(surfaces, findsNWidgets(2));
        for (final panel in panels()) {
          expect(panel.program, same(program));
          expect(
            panel.style.color,
            isSameColorAs(SmartContextMenuDefaults.glassTint.darkColor),
          );
          expect(panel.style.blur.sigmaX, 1.8);
          expect(panel.style.edgeHighlight, 0.45);
          expect(panel.webBackdrop, same(source));
        }
        if (web) {
          expect(
            source!.dim,
            isSameColorAs(SmartContextMenuDefaults.backgroundColor.darkColor),
          );
        }
        root.pop();
        await tester.pumpAndSettle();
      },
    );
  }
}
