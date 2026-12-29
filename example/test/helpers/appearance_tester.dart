import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'menu_tester.dart';

extension AppearanceTester on WidgetTester {
  Future<void> openAppearance({Size? physicalSize}) async {
    await pumpPhoneApp();
    if (physicalSize != null) {
      view.physicalSize = physicalSize;
      await pump();
    }
    await tap(find.text('Appearance'));
    await pumpAndSettle();
  }

  /// Centers the preset card clear of the tab bar and opens its menu.
  Future<void> openPreset(String preset) async {
    final card = find.text(preset);
    await scrollUntilVisible(card, 200);
    await Scrollable.ensureVisible(element(card), alignment: 0.5);
    await pumpAndSettle();
    await openMenu(card);
  }
}
