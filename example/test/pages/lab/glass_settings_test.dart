import 'dart:ui' as ui show Brightness;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart'
    show
        CupertinoDynamicColor,
        CupertinoModalPopupRoute,
        CupertinoSlider,
        CupertinoTextField;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../helpers/lab_tester.dart';

void main() {
  testWidgets('Glass settings apply to the preview and reset to defaults', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = ui.Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.openLiquidGlass();

    final defaults = tester.previewStyle.glassStyle;
    expect(defaults.blur.sigmaX, 1);
    final tintColor = defaults.color as CupertinoDynamicColor;
    expect(tintColor.color.a, 0.3);
    expect(tintColor.darkColor.a, 0.3);
    Future<void> openSettings() async {
      await tester.tap(find.text('Glass settings'));
      await tester.pumpAndSettle();
      final route = ModalRoute.of(tester.element(find.text('Apply')));
      expect(route, isA<CupertinoModalPopupRoute<dynamic>>());
      expect(find.text('Open menu'), findsOneWidget);
      expect(find.text('Open menu').hitTestable(), findsNothing);
    }

    await openSettings();
    final blur = surfaceSlider('Local blur');
    expect(tester.widget<CupertinoSlider>(blur).value, 1);
    tester.widget<CupertinoSlider>(blur).onChanged!(2.5);
    final refraction = surfaceSlider('Refraction');
    expect(
      tester.widget<CupertinoSlider>(refraction).value,
      defaults.refraction,
    );
    final size = tester.getSize(refraction);
    await tester.dragFrom(
      tester.getTopLeft(refraction) + Offset(size.width / 3, size.height / 2),
      const Offset(75, 0),
    );
    await tester.pumpAndSettle();
    final editedRefraction = tester.widget<CupertinoSlider>(refraction).value;
    expect(editedRefraction, greaterThan(defaults.refraction));

    final tint = find.byType(CupertinoTextField);
    await tester.ensureVisible(tint);
    int tintRgb() => int.parse(
      tester.widget<CupertinoTextField>(tint).controller!.text,
      radix: 16,
    );
    final defaultTint = SmartContextMenuDefaults.glassTint;
    expect(tintRgb(), defaultTint.color.toARGB32() & 0xFFFFFF);
    tester.platformDispatcher.platformBrightnessTestValue = ui.Brightness.dark;
    await tester.pumpAndSettle();
    expect(tintRgb(), defaultTint.darkColor.toARGB32() & 0xFFFFFF);

    await tester.enterText(tint, '2299CC');
    tester.view.viewInsets = const FakeViewPadding(bottom: 780);
    await tester.pumpAndSettle();
    final apply = find.text('Apply').hitTestable();
    expect(apply, findsOneWidget);
    await tester.tap(apply);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(tester.previewStyle.glassStyle.refraction, editedRefraction);
    expect(tester.previewStyle.glassStyle.blur.sigmaX, 2.5);
    expect(
      tester.previewStyle.glassStyle.color.toARGB32() & 0xFFFFFF,
      0x2299CC,
    );
    expect(
      tester.previewStyle.glassStyle.copyWith(
        blur: defaults.blur,
        color: defaults.color,
        refraction: defaults.refraction,
      ),
      defaults,
    );

    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    expect(find.text('Glass settings'), findsNothing);
    await tester.tap(find.text('Glass'));
    await tester.pumpAndSettle();
    expect(tester.previewStyle.glassStyle.refraction, editedRefraction);

    await openSettings();
    await tester.resetSurfaceSettings();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tester.previewStyle.glassStyle.refraction, editedRefraction);
    expect(
      tester.previewStyle.glassStyle.color.toARGB32() & 0xFFFFFF,
      0x2299CC,
    );

    await openSettings();
    await tester.resetSurfaceSettings();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(tester.previewStyle.glassStyle, defaults);
  });
}
