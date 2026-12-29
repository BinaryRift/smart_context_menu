// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart'
    show
        CupertinoDynamicColor,
        CupertinoListTile,
        CupertinoSlider,
        CupertinoSwitch,
        CupertinoTextField;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
// ignore: implementation_imports
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_highlight.dart';
import 'package:smart_context_menu_example/pages/lab/ui/surface_settings_sheet.dart';

import '../../helpers/lab_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  testWidgets('Standard settings apply to the preview and both menu levels', (
    tester,
  ) async {
    await tester.openLiquidGlass();

    final toggle = optionSwitch('Edge highlight');
    expect(toggle, findsNothing);
    expect(find.text('Glass settings'), findsOneWidget);
    expect(find.text('Standard settings'), findsNothing);
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    expect(find.text('Standard settings'), findsOneWidget);
    expect(find.text('Glass settings'), findsNothing);
    expect(toggle, findsNothing);

    Future<void> openSettings() async {
      await tester.tap(
        find.widgetWithText(CupertinoListTile, 'Standard settings'),
      );
      await tester.pumpAndSettle();
    }

    final glassDefaults = tester.previewStyle.glassStyle;
    await openSettings();
    expect(find.byType(SurfaceSettingsSheet), findsOneWidget);
    expect(tester.widget<CupertinoSwitch>(toggle).value, isTrue);
    final direction = surfaceSlider('Light direction');
    expect(tester.widget<CupertinoSlider>(direction).value, -135);
    tester.widget<CupertinoSlider>(direction).onChanged!(90);
    final blur = surfaceSlider('Local blur');
    expect(tester.widget<CupertinoSlider>(blur).value, 1);
    tester.widget<CupertinoSlider>(blur).onChanged!(8);
    final fill = find.byType(CupertinoTextField);
    await tester.ensureVisible(fill);
    await tester.enterText(fill, '334455');
    final opacity = surfaceSlider('Fill opacity');
    await tester.ensureVisible(opacity);
    expect(tester.widget<CupertinoSlider>(opacity).value, 0.3);
    tester.widget<CupertinoSlider>(opacity).onChanged!(0.5);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(tester.previewStyle.standardStyle.blur?.sigmaX, 8);
    expect(
      tester.previewStyle.standardStyle.color.toARGB32() & 0xFFFFFF,
      0x334455,
    );
    expect(tester.previewStyle.standardStyle.color.a, 0.5);
    expect(tester.previewStyle.glassStyle, glassDefaults);

    await tester.tap(find.text('Open menu'));
    await tester.settleMenu();
    final painter = tester.element(edgeHighlight);
    final edge =
        (painter.widget as CustomPaint).foregroundPainter
            as SmartContextMenuHighlightPainter;
    expect(edge.lightDirection.dx, closeTo(0, 1e-9));
    expect(edge.lightDirection.dy, 1);
    await tester.tap(find.text('Browse folders'));
    await tester.pumpAndSettle();

    expect(tester.element(edgeHighlight), same(painter));
    expect(
      find.descendant(
        of: edgeHighlight,
        matching: find.text('Back').hitTestable(),
      ),
      findsOneWidget,
    );

    Navigator.of(painter).pop();
    await tester.pumpAndSettle();
    await openSettings();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<CupertinoSlider>(direction).onChanged, isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tester.previewStyle.standardStyle.showEdgeHighlight, isTrue);

    await openSettings();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open menu'));
    await tester.settleMenu();
    expect(find.text('Browse folders'), findsOneWidget);
    expect(edgeHighlight, findsNothing);

    Navigator.of(tester.element(find.text('Browse folders'))).pop();
    await tester.pumpAndSettle();
    await openSettings();
    await tester.resetSurfaceSettings();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    final standard = tester.previewStyle.standardStyle;
    expect(standard.blur?.sigmaX, 1);
    final fillColor = standard.color as CupertinoDynamicColor;
    final defaultFill = SmartContextMenuDefaults.menuColor;
    expect(fillColor.color, defaultFill.color.withValues(alpha: 0.3));
    expect(fillColor.darkColor, defaultFill.darkColor.withValues(alpha: 0.3));
    expect(standard.showEdgeHighlight, isTrue);
    expect(standard.lightDirection, const Offset(-1, -1));
  });
}
