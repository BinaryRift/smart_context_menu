// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:smart_context_menu/src/ui/view/smart_context_menu_overlay.dart';
import 'package:smart_context_menu_example/pages/appearance/ui/theme_styles.dart';

import '../../helpers/appearance_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  final menu = find.byType(SmartContextMenuOverlay);

  testWidgets('Vertical toolbar stacks icon-only actions', (tester) async {
    await tester.openAppearance();
    await tester.openPreset('Vertical toolbar');

    final bold = tester.getCenter(find.byIcon(CupertinoIcons.bold));
    final italic = tester.getCenter(find.byIcon(CupertinoIcons.italic));
    final copy = find.byIcon(CupertinoIcons.doc_on_doc);
    expect(find.text('Bold'), findsNothing);
    expect(find.text('Copy'), findsNothing);
    expect(italic.dx, bold.dx);
    expect(italic.dy - bold.dy, greaterThanOrEqualTo(44));
    expect(tester.getCenter(copy).dx, bold.dx);
    expect(tester.getCenter(copy).dy, greaterThan(italic.dy));

    await tester.tap(copy);
    await tester.settleMenu();
    expect(find.text('Copy (demo only)'), findsOneWidget);
  });

  testWidgets('Wide row keeps its cells wider than 44 on a narrow phone', (
    tester,
  ) async {
    await tester.openAppearance(physicalSize: const Size(1080, 2340));
    await tester.openPreset('Wide row');

    final scribble = tester.getCenter(find.byIcon(CupertinoIcons.scribble));
    final lasso = tester.getCenter(find.byIcon(CupertinoIcons.lasso));
    expect(lasso.dx - scribble.dx, greaterThanOrEqualTo(44));
  });

  testWidgets('Shapes in Wide row opens colored medium cells', (tester) async {
    await tester.openAppearance();
    await tester.openPreset('Wide row');

    await tester.tap(find.byIcon(CupertinoIcons.square_on_circle));
    await tester.settleMenu();

    expect(find.text('Back'), findsWidgets);
    expect(find.text('Hexagon'), findsOneWidget);
    final colors = {
      for (final icon in [
        CupertinoIcons.square,
        CupertinoIcons.circle,
        CupertinoIcons.triangle,
        CupertinoIcons.hexagon,
        CupertinoIcons.star,
      ])
        tester
            .widget<Icon>(
              find.descendant(of: menu, matching: find.byIcon(icon)),
            )
            .color,
    };
    expect(colors, hasLength(5));
    expect(colors, isNot(contains(null)));
  });

  testWidgets('editing rows keep independent formatting selections', (
    tester,
  ) async {
    await tester.openAppearance();
    await tester.openPreset('Editing rows');

    final bold = find.text('B');
    final italic = find.text('I');
    final accent = editingRowsAccent.resolveFrom(tester.element(bold));
    Color? colorOf(Finder label) => tester.widget<Text>(label).style?.color;
    expect(colorOf(bold), accent);
    expect(colorOf(italic), isNot(accent));

    await tester.tap(italic);
    await tester.pumpAndSettle();

    expect(colorOf(bold), accent);
    expect(colorOf(italic), accent);
  });

  for (final (preset, icon, light, dark) in [
    (
      'Editing rows',
      CupertinoIcons.scissors,
      const Color(0xFFDC2858),
      const Color(0xFFFF718F),
    ),
    (
      'Drawing toolbar',
      CupertinoIcons.pencil,
      drawingToolbarAccent.color,
      drawingToolbarAccent.darkColor,
    ),
    (
      'Wide row',
      CupertinoIcons.paintbrush,
      const Color(0xFF225BA9),
      const Color(0xFF8ABEFF),
    ),
  ]) {
    testWidgets('$preset follows brightness changes while open', (
      tester,
    ) async {
      final dispatcher = tester.binding.platformDispatcher;
      dispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(dispatcher.clearPlatformBrightnessTestValue);
      await tester.openAppearance();
      await tester.openPreset(preset);

      final menuIcon = find.descendant(of: menu, matching: find.byIcon(icon));
      int iconColor() => tester.widget<Icon>(menuIcon).color!.toARGB32();
      expect(iconColor(), light.toARGB32());

      dispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(iconColor(), dark.toARGB32());

      dispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(iconColor(), light.toARGB32());
    });
  }
}
