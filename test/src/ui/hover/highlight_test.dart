import 'dart:ui' as ui show Brightness;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../helpers/appearance_tester.dart';
import '../../../helpers/hover_tester.dart';
import '../../../helpers/menu_tester.dart';

void main() {
  testWidgets('highlights available items on hover without selecting them', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpMenu(
      style: hoverStyle,
      items: [
        SmartContextMenuItem.simple(
          title: 'First',
          closeOnTap: false,
          onTap: () => taps++,
        ),
        SmartContextMenuItem.simple(
          title: 'Second',
          closeOnTap: false,
          onTap: () => taps++,
        ),
      ],
    );
    await tester.openMenu();

    final mouse = await tester.mouseAt(find.text('First'));
    expect(tester.backgroundOf('First'), isSameColorAs(hoverColor));
    expect(tester.backgroundOf('Second'), isSameColorAs(transparent));
    expect(taps, 0);

    await mouse.moveTo(tester.getCenter(find.text('Second')));
    await tester.pump();
    expect(tester.backgroundOf('First'), isSameColorAs(transparent));
    expect(tester.backgroundOf('Second'), isSameColorAs(hoverColor));

    await mouse.moveTo(const Offset(1, 1));
    await tester.pump();
    expect(tester.backgroundOf('Second'), isSameColorAs(transparent));
    expect(taps, 0);
  });

  testWidgets('uses separate hover and press opacities in the dark theme', (
    tester,
  ) async {
    await tester.pumpMenu(
      items: appearanceItems(),
      brightness: ui.Brightness.dark,
    );
    await tester.openMenu();

    final foreground = SmartContextMenuDefaults.foregroundColor.darkColor;
    final target = find.text('Enabled');
    final mouse = await tester.mouseAt(target);
    expect(
      tester.backgroundOf('Enabled'),
      isSameColorAs(foreground.withValues(alpha: 0.16)),
    );

    await mouse.down(tester.getCenter(target));
    await tester.pump();
    expect(
      tester.backgroundOf('Enabled'),
      isSameColorAs(foreground.withValues(alpha: 0.12)),
    );

    await mouse.moveTo(const Offset(1, 1));
    await mouse.up();
    await tester.pump();
  });

  testWidgets('does not highlight disabled or noninteractive items', (
    tester,
  ) async {
    await tester.pumpMenu(
      style: hoverStyle,
      items: [
        SmartContextMenuItem.simple(title: 'Disabled', isDisabled: true),
        SmartContextMenuItem.simple(title: 'No action', closeOnTap: false),
        SmartContextMenuItem.simple(title: 'Enabled'),
      ],
    );
    await tester.openMenu();

    final mouse = await tester.mouseAt(find.text('Disabled'));
    expect(tester.backgroundOf('Disabled'), isSameColorAs(transparent));

    await mouse.moveTo(tester.getCenter(find.text('No action')));
    await tester.pump();
    expect(tester.backgroundOf('No action'), isSameColorAs(transparent));

    await mouse.moveTo(tester.getCenter(find.text('Enabled')));
    await tester.pump();
    expect(tester.backgroundOf('Enabled'), isSameColorAs(hoverColor));
  });

  testWidgets('leaves an interactive child to handle its own hover', (
    tester,
  ) async {
    await tester.pumpMenu(
      style: hoverStyle,
      items: [
        SmartContextMenuItem.simple(
          title: 'Menu',
          onTap: () {},
          customBuilder: (context, state) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Menu'),
              GestureDetector(
                onTap: () {},
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text('Button'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    await tester.openMenu();

    final mouse = await tester.mouseAt(find.text('Button'));
    expect(tester.backgroundOf('Menu'), isSameColorAs(transparent));

    await mouse.moveTo(tester.getCenter(find.text('Menu')));
    await tester.pump();
    expect(tester.backgroundOf('Menu'), isSameColorAs(hoverColor));
  });

  testWidgets('highlights the back item of a submenu', (tester) async {
    await tester.pumpMenu(items: submenuItems(), style: hoverStyle);
    await tester.openSubmenu();

    await tester.mouseAt(find.text(const SmartContextMenuLabels().back).last);
    expect(
      tester.backgroundAt(find.text(const SmartContextMenuLabels().back).last),
      isSameColorAs(hoverColor),
    );
    expect(find.text('Child'), findsOneWidget);
  });
}
