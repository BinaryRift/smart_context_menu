// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart'
    show CupertinoListTile, CupertinoSlider, CupertinoSwitch;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
// ignore: implementation_imports
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_highlight.dart';
import 'package:smart_context_menu_example/pages/lab/ui/surface_settings_sheet.dart';

import 'menu_tester.dart';

Finder optionSwitch(String label) => find.descendant(
  of: find.widgetWithText(CupertinoListTile, label),
  matching: find.byType(CupertinoSwitch),
);

Finder surfaceSlider(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == label,
  ),
  matching: find.byType(CupertinoSlider),
);

final edgeHighlight = find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint &&
      widget.foregroundPainter is SmartContextMenuHighlightPainter,
);

extension LabTester on WidgetTester {
  Future<void> openLab({Size? physicalSize}) async {
    await pumpPhoneApp();
    if (physicalSize != null) view.physicalSize = physicalSize;
    await tap(find.text('Lab'));
    await pumpAndSettle();
  }

  Future<void> openLiquidGlass() async {
    await openLab();
    await tap(find.text('Liquid Glass'));
    await pumpAndSettle();
  }

  SmartContextMenuStyle get previewStyle {
    final preview = element(find.text('Open menu'));
    return preview.findAncestorWidgetOfExactType<SmartContextMenu>()!.style!;
  }

  /// Resets the open settings sheet without applying the changes.
  Future<void> resetSurfaceSettings() async {
    final reset = find.text('Reset');
    final scrollable = find
        .descendant(
          of: find.byType(SurfaceSettingsSheet),
          matching: find.byType(Scrollable),
        )
        .first;
    await scrollUntilVisible(reset, 150, scrollable: scrollable);
    await pumpAndSettle();
    await tap(reset);
    await pumpAndSettle();
  }
}
