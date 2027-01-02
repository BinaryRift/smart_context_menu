import 'dart:ui' as ui show Brightness;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../../helpers/row_tester.dart';

void main() {
  group('submenu icon', () {
    for (final size in SmartContextMenuRowSize.values) {
      testWidgets('is in the top end corner of a $size cell', (tester) async {
        await tester.pumpCells([
          SmartContextMenuItem.submenu(
            title: 'More',
            leading: const Icon(copyIcon),
            children: [],
          ),
        ], size: size);

        final icon = find.byIcon(defaultStyle.submenuIcon);
        final cell = tester.cellFrameOf(find.byIcon(copyIcon));
        expect(
          tester.getSize(icon),
          Size.square(defaultStyle.defaultIconSize * 0.6),
        );
        expect(tester.getRect(icon).top - cell.top, 4);
        expect(cell.right - tester.getRect(icon).right, 4);
        expect(tester.getRect(find.byIcon(copyIcon)).center.dx, cell.center.dx);
      });
    }

    testWidgets('is in the top left corner in RTL', (tester) async {
      await tester.pumpCells([
        SmartContextMenuItem.asyncSubmenu(
          title: 'More',
          leading: const Icon(copyIcon),
          asyncChildren: () async => [],
        ),
      ], textDirection: TextDirection.rtl);

      final icon = find.byIcon(defaultStyle.submenuIcon);
      final cell = tester.cellFrameOf(find.byIcon(copyIcon));
      expect(tester.getRect(icon).top - cell.top, 4);
      expect(tester.getRect(icon).left - cell.left, 4);
    });

    for (final brightness in ui.Brightness.values) {
      testWidgets('is dimmed on a disabled cell in ${brightness.name} mode', (
        tester,
      ) async {
        final platform = tester.platformDispatcher;
        addTearDown(platform.clearPlatformBrightnessTestValue);
        platform.platformBrightnessTestValue = brightness;
        await tester.pumpCells([
          SmartContextMenuItem.pagingSubmenu(
            title: 'More',
            isDisabled: true,
            asyncPagingChildren: (_) async => [],
            initialMetadata: const SmartContextMenuPagingMetadata(),
          ),
        ]);

        const disabled = SmartContextMenuDefaults.disabledForegroundColor;
        final expected = brightness == ui.Brightness.dark
            ? disabled.darkColor
            : disabled.color;
        expect(
          tester.widget<Icon>(find.byIcon(defaultStyle.submenuIcon)).color,
          isSameColorAs(expected),
        );
      });
    }

    testWidgets('is not shown on an action', (tester) async {
      await tester.pumpCells([SmartContextMenuItem.simple(title: 'Copy')]);

      expect(find.byIcon(defaultStyle.submenuIcon), findsNothing);
    });
  });
}
