// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoIcons, CupertinoSwitch;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
// ignore: implementation_imports
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_glass_surface.dart';
import 'package:smart_context_menu_example/pages/settings/ui/settings_sheet.dart';

import '../../helpers/lab_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  testWidgets('high contrast uses Standard for the menu and submenu', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.openLab();
    expect(find.text('Rendering'), findsOneWidget);

    await tester.tap(find.text('Liquid Glass'));
    await tester.pumpAndSettle();
    expect(find.text('Preview'), findsOneWidget);
    expect(find.text('Standard'), findsOneWidget);

    await tester.tap(find.byIcon(CupertinoIcons.gear));
    await tester.pumpAndSettle();
    await tester.tap(optionSwitch('Background blur'));
    await tester.tap(
      find.descendant(
        of: find.byType(SettingsSheet),
        matching: find.text('Standard'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    final preview = tester.element(find.text('Open menu'));
    final menu = preview.findAncestorWidgetOfExactType<SmartContextMenu>()!;
    final appStyle = SmartContextMenuTheme.of(preview).style;
    expect(appStyle.surface, SmartContextMenuSurface.standard);
    expect(appStyle.backgroundBlur, SmartContextMenuBlur.medium);
    expect(menu.style!.surface, SmartContextMenuSurface.glass);
    expect(menu.style!.backgroundBlur, isNull);
    expect(MediaQuery.highContrastOf(preview), isTrue);

    await tester.tap(find.text('Open menu'));
    await tester.settleMenu();
    final glass = find.byType(SmartContextMenuGlassSurface);
    expect(glass, findsNothing);
    final surface = tester.element(edgeHighlight);
    await tester.tap(find.text('Browse folders'));
    await tester.pumpAndSettle();
    expect(tester.element(edgeHighlight), same(surface));
    expect(find.text('Project 1'), findsOneWidget);
    expect(find.text('Project 18').hitTestable(), findsNothing);

    await tester.fling(find.text('Project 1'), const Offset(0, -420), 1300);
    await tester.pumpAndSettle();
    expect(find.text('Project 18').hitTestable(), findsOneWidget);

    Navigator.of(surface).pop();
    await tester.pumpAndSettle();
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open menu'));
    await tester.settleMenu();
    expect(find.text('Browse folders'), findsOneWidget);
    expect(glass, findsNothing);
    expect(edgeHighlight, findsOneWidget);
  });

  testWidgets('Animate stripes starts and stops the preview animation', (
    tester,
  ) async {
    await tester.openLiquidGlass();

    final stripes = optionSwitch('Animate stripes');
    expect(tester.widget<CupertinoSwitch>(stripes).value, isFalse);
    await tester.tap(stripes);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<CupertinoSwitch>(stripes).value, isTrue);
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.tap(stripes);
    await tester.pumpAndSettle();
    expect(tester.widget<CupertinoSwitch>(stripes).value, isFalse);
  });
}
