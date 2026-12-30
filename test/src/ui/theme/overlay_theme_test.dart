// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/view/smart_context_menu_overlay.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_highlight.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_preview.dart';

import '../../../helpers/appearance_tester.dart';
import '../../../helpers/menu_tester.dart';

void main() {
  const dark = Brightness.dark;
  const light = Brightness.light;

  testWidgets(
    'a nested navigator passes live screen themes to the root menu, header and custom panels',
    (tester) async {
      final mode = ValueNotifier(dark);
      addTearDown(mode.dispose);
      final root = GlobalKey<NavigatorState>();
      final controller = SmartContextMenuController();
      addTearDown(controller.dispose);

      final style = SmartContextMenuStyle(
        surface: SmartContextMenuSurface.custom(
          builder: (context, details, child) {
            final brightness = SmartContextMenuTheme.of(context).brightness;
            return ColoredBox(
              key: ValueKey('custom ${brightness!.name}'),
              color: SmartContextMenuTheme.resolveColor(
                context,
                details.style.standardStyle.color,
              ),
              child: child,
            );
          },
        ),
      );
      const config = SmartContextMenuConfig(menuWidth: 216);
      const labels = SmartContextMenuLabels(
        barrierDismissLabel: 'Close menu',
        back: 'Return',
      );
      final menu = SmartContextMenu(
        controller: controller,
        headerSliversBuilder: (context, details) => [
          SliverToBoxAdapter(
            child: SmartContextMenuPanel(
              child: Text(
                'Header ${CupertinoTheme.brightnessOf(context).name}',
              ),
            ),
          ),
        ],
        items: [
          SmartContextMenuItem.submenu(
            title: 'More',
            children: [
              for (var i = 1; i <= 30; i++)
                SmartContextMenuItem.simple(title: 'Item $i'),
            ],
          ),
        ],
        child: const Text(menuTargetText),
      );

      await tester.pumpWidget(
        CupertinoApp(
          navigatorKey: root,
          builder: (_, child) =>
              SmartContextMenuTheme(brightness: light, child: child!),
          home: Navigator(
            onGenerateRoute: (_) => CupertinoPageRoute<void>(
              builder: (_) => ValueListenableBuilder(
                valueListenable: mode,
                child: Center(child: menu),
                builder: (_, brightness, child) => CupertinoTheme(
                  data: CupertinoThemeData(brightness: brightness),
                  child: SmartContextMenuTheme(
                    brightness: brightness,
                    config: brightness == dark
                        ? config
                        : const SmartContextMenuConfig(),
                    style: brightness == dark
                        ? style
                        : const SmartContextMenuStyle(),
                    labels: brightness == dark
                        ? labels
                        : const SmartContextMenuLabels(),
                    child: child!,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.openMenu();
      final overlay = find.byType(SmartContextMenuOverlay);
      final state = tester.state(overlay);
      expect(Navigator.of(state.context), same(root.currentState));
      expect(find.text('Header dark'), findsOneWidget);
      expect(
        tester.paintedStyleOf('Header dark').color,
        SmartContextMenuDefaults.foregroundColor.darkColor,
      );
      void checkPanels(String mode, Color expected) {
        final panels = find.byKey(ValueKey('custom $mode'));
        expect(panels, findsNWidgets(2));
        for (final panel in tester.widgetList<ColoredBox>(panels)) {
          expect(panel.color, same(expected));
        }
      }

      checkPanels('dark', SmartContextMenuDefaults.menuColor.darkColor);
      await tester.tap(find.text('More'));
      await tester.settleMenu();
      final list = tester.state<ScrollableState>(
        find
            .ancestor(
              of: find.text('Item 1'),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      list.position.jumpTo(120);
      await tester.pumpAndSettle();
      final before = list.position.pixels;
      expect(before, greaterThan(0));

      mode.value = light;
      await tester.settleMenu();
      expect(tester.state(overlay), same(state));
      expect(list.position.pixels, before);
      expect(find.text('Return'), findsWidgets);
      expect(find.text('Header light'), findsOneWidget);
      expect(
        tester.paintedStyleOf('Header light').color,
        SmartContextMenuDefaults.foregroundColor.color,
      );
      checkPanels('light', SmartContextMenuDefaults.menuColor.color);
      final data = SmartContextMenuTheme.of(state.context);
      expect(data.brightness, light);
      expect(data.config, same(config));
      expect(data.style, same(style));
      expect(data.labels, same(labels));
      expect(ModalRoute.of(state.context)!.barrierLabel, 'Close menu');
      controller.close();
      await tester.settleMenu();
    },
  );

  testWidgets(
    'a local theme can change without a new preview or a menu brightness change',
    (tester) async {
      final color = ValueNotifier(const Color(0xff880000));
      addTearDown(color.dispose);
      await tester.pumpWidget(
        CupertinoApp(
          home: ValueListenableBuilder(
            valueListenable: color,
            builder: (_, primary, child) => CupertinoTheme(
              data: CupertinoThemeData(primaryColor: primary),
              child: child!,
            ),
            child: Center(
              child: SmartContextMenu(
                items: [
                  SmartContextMenuItem.simple(
                    title: 'Copy',
                    customBuilder: (context, state) => Text(
                      'Copy',
                      style: TextStyle(
                        color: CupertinoTheme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ],
                child: const Text(menuTargetText),
              ),
            ),
          ),
        ),
      );
      await tester.openMenu();
      Color? foreground() =>
          tester.widget<Text>(find.text('Copy')).style?.color;
      final snapshot = tester
          .widget<SmartContextMenuPreview>(find.byType(SmartContextMenuPreview))
          .snapshot;
      final image = snapshot.value!;

      expect(foreground(), isSameColorAs(color.value));
      color.value = const Color(0xff008800);
      await tester.settleMenu();
      expect(foreground(), isSameColorAs(color.value));
      expect(snapshot.value, same(image));
    },
  );

  testWidgets(
    'a forced brightness during capture reaches Standard and standalone panels',
    (tester) async {
      final mode = ValueNotifier(light);
      addTearDown(mode.dispose);
      final controller = SmartContextMenuController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        CupertinoApp(
          theme: const CupertinoThemeData(brightness: light),
          home: ValueListenableBuilder(
            valueListenable: mode,
            builder: (_, brightness, child) => SmartContextMenuTheme(
              brightness: brightness,
              style: const SmartContextMenuStyle(
                surface: SmartContextMenuSurface.standard,
              ),
              child: child!,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SmartContextMenuPanel(
                    child: SizedBox(width: 60, height: 40),
                  ),
                  SmartContextMenu(
                    controller: controller,
                    items: [SmartContextMenuItem.simple(title: 'Copy')],
                    child: const Text(menuTargetText),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      controller.open();
      mode.value = dark;
      await tester.settleMenu(frames: 8);
      final highlights = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.foregroundPainter is SmartContextMenuHighlightPainter,
      );
      void check(Brightness brightness, Color color) {
        expect(find.text('Copy'), findsOneWidget);
        expect(
          tester.widget<Text>(find.text('Copy')).style!.color,
          isSameColorAs(color),
        );
        expect(highlights, findsNWidgets(2));
        for (final paint in tester.widgetList<CustomPaint>(highlights)) {
          expect(
            (paint.foregroundPainter as SmartContextMenuHighlightPainter)
                .brightness,
            brightness,
          );
        }
      }

      check(dark, SmartContextMenuDefaults.foregroundColor.darkColor);
      mode.value = light;
      await tester.settleMenu();
      check(light, SmartContextMenuDefaults.foregroundColor.color);
      controller.close();
      await tester.settleMenu();
    },
  );
}
