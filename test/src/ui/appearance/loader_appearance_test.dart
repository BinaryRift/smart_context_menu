import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../helpers/menu_tester.dart';

void main() {
  Future<EdgeInsetsGeometry> loaderPaddingOf(
    WidgetTester tester, {
    SmartContextMenuStyle? style,
  }) async {
    final completer = Completer<List<SmartContextMenuItem>>();
    await tester.pumpMenu(
      style: style,
      items: [
        SmartContextMenuItem.asyncSubmenu(
          title: 'More',
          asyncChildren: () => completer.future,
        ),
      ],
    );
    await tester.openMenu();
    await tester.tap(find.text('More'));
    await tester.settleMenu();

    expect(tester.getSize(menuLoadingIndicator), const Size.square(24));
    final padding = tester
        .widget<Padding>(
          find
              .ancestor(
                of: menuLoadingIndicator,
                matching: find.byType(Padding),
              )
              .first,
        )
        .padding;

    // Completes the load so that its timeout timer does not stay pending.
    completer.complete([]);
    await tester.settleMenu();
    return padding;
  }

  testWidgets('uses the default vertical padding', (tester) async {
    expect(
      await loaderPaddingOf(tester),
      const EdgeInsets.symmetric(
        vertical: SmartContextMenuDefaults.loaderVerticalPadding,
      ),
    );
  });

  testWidgets('applies the vertical padding', (tester) async {
    expect(
      await loaderPaddingOf(
        tester,
        style: const SmartContextMenuStyle(
          statusStyle: SmartContextMenuStatusStyle(loaderVerticalPadding: 16),
        ),
      ),
      const EdgeInsets.symmetric(vertical: 16),
    );
  });
}
