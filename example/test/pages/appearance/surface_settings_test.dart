// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
// ignore: implementation_imports
import 'package:smart_context_menu/src/ui/view/smart_context_menu_overlay.dart';
import 'package:smart_context_menu_example/pages/appearance/ui/appearance_styles.dart';
import 'package:smart_context_menu_example/pages/appearance/ui/theme_styles.dart';
import 'package:smart_context_menu_example/resources/app_theme/gradient_surface.dart';

import '../../helpers/appearance_tester.dart';

void main() {
  final overlay = find.byType(SmartContextMenuOverlay);

  SmartContextMenuStyle activeStyle(WidgetTester tester) =>
      tester.widget<SmartContextMenuOverlay>(overlay).config.style;

  Future<void> selectSurface(WidgetTester tester, String label) async {
    await tester.tap(find.byIcon(CupertinoIcons.gear));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  }

  for (final (name, style) in [
    ('Colorful', colorfulStyle),
    ('Brand', brandStyle),
    ('Terminal', terminalStyle),
    ('Glow', glowStyle),
    ('Editing rows', editingRowsStyle),
    ('Drawing toolbar', drawingToolbarStyle),
  ]) {
    testWidgets('$name switches surfaces and keeps its preset styles', (
      tester,
    ) async {
      await tester.openAppearance();

      for (final (surface, label) in [
        (SmartContextMenuSurface.standard, 'Standard'),
        (gradientSurface, 'Custom'),
        (SmartContextMenuSurface.glass, 'Glass'),
      ]) {
        await selectSurface(tester, label);
        await tester.openPreset(name);
        final menuStyle = activeStyle(tester);
        expect(menuStyle.surface, surface);
        expect(menuStyle.glassStyle, same(style.glassStyle));
        expect(menuStyle.standardStyle, same(style.standardStyle));
        Navigator.of(tester.element(overlay)).pop();
        await tester.pumpAndSettle();
      }
    });
  }

  for (final surface in ['Glass', 'Custom']) {
    testWidgets('Paper uses Standard when the app requests $surface', (
      tester,
    ) async {
      await tester.openAppearance();
      await selectSurface(tester, surface);
      await tester.openPreset('Paper');

      final menuStyle = activeStyle(tester);
      expect(menuStyle.surface, SmartContextMenuSurface.standard);
      expect(menuStyle.standardStyle, same(paperStyle.standardStyle));
    });
  }

  testWidgets('Background blur applies to Glass and Standard presets', (
    tester,
  ) async {
    await tester.openAppearance();
    await tester.tap(find.byIcon(CupertinoIcons.gear));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(CupertinoListTile, 'Background blur'),
        matching: find.byType(CupertinoSwitch),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    for (final (name, style) in [
      ('Brand', brandStyle),
      ('Paper', paperStyle),
    ]) {
      await tester.openPreset(name);
      final menuStyle = activeStyle(tester);
      expect(menuStyle.backgroundBlur, SmartContextMenuBlur.medium);
      expect(menuStyle.backgroundColor, style.backgroundColor);
      expect(menuStyle.surface, style.surface);
      Navigator.of(tester.element(overlay)).pop();
      await tester.pumpAndSettle();
    }
  });
}
