import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/gestures.dart'
    show kMiddleMouseButton, kSecondaryMouseButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../helpers/appearance_tester.dart';
import '../../../helpers/hover_tester.dart';
import '../../../helpers/menu_tester.dart';

void main() {
  testWidgets('clicks the hovered item once and keeps hover afterward', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpMenu(
      style: hoverStyle,
      items: [
        SmartContextMenuItem.simple(
          title: 'Copy',
          closeOnTap: false,
          onTap: () => taps++,
        ),
      ],
    );
    await tester.openMenu();

    final mouse = await tester.mouseAt(find.text('Copy'));
    await mouse.down(tester.getCenter(find.text('Copy')));
    await tester.pump();
    await mouse.up();
    await tester.pump();
    await tester.pump();

    expect(taps, 1);
    expect(tester.backgroundOf('Copy'), isSameColorAs(hoverColor));
  });

  for (final (name, buttons) in [
    ('secondary', kSecondaryMouseButton),
    ('middle', kMiddleMouseButton),
  ]) {
    testWidgets('a $name click does not select the hovered item', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpMenu(
        style: hoverStyle,
        items: [
          SmartContextMenuItem.simple(title: 'Copy', onTap: () => taps++),
        ],
      );
      await tester.openMenu();

      final mouse = await tester.mouseAt(find.text('Copy'), buttons: buttons);
      await mouse.down(tester.getCenter(find.text('Copy')));
      await tester.pump();
      await mouse.up();
      await tester.pumpAndSettle();

      expect(taps, 0);
      expect(find.text('Copy'), findsOneWidget);
      expect(tester.backgroundOf('Copy'), isSameColorAs(hoverColor));

      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  }

  testWidgets('hover follows the cursor while a secondary button is held', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpMenu(
      style: hoverStyle,
      items: [
        SmartContextMenuItem.simple(title: 'First', onTap: () => taps++),
        SmartContextMenuItem.simple(title: 'Second', onTap: () => taps++),
      ],
    );
    await tester.openMenu();

    final mouse = await tester.mouseAt(
      find.text('First'),
      buttons: kSecondaryMouseButton,
    );
    await mouse.down(tester.getCenter(find.text('First')));
    await mouse.moveTo(tester.getCenter(find.text('Second')));
    await tester.pump();
    expect(tester.backgroundOf('First'), isSameColorAs(transparent));
    expect(tester.backgroundOf('Second'), isSameColorAs(hoverColor));

    await mouse.up();
    await tester.pumpAndSettle();
    expect(taps, 0);
    expect(tester.backgroundOf('Second'), isSameColorAs(hoverColor));
  });

  testWidgets('a stylus tap selects the item', (tester) async {
    var taps = 0;
    await tester.pumpMenu(
      items: [SmartContextMenuItem.simple(title: 'Copy', onTap: () => taps++)],
    );
    await tester.openMenu();

    await tester.tap(find.text('Copy'), kind: PointerDeviceKind.stylus);
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
