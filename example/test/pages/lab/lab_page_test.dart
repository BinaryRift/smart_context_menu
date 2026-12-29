import 'dart:ui' as ui show ImageFilter;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart'
    show CupertinoListSection, CupertinoListTile, CupertinoSwitch;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu_example/core/ui/reactions_bar.dart';

import '../../helpers/lab_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  testWidgets('Rendering links directly to the supported shader test', (
    tester,
  ) async {
    await tester.openLab();

    final rendering = find.widgetWithText(CupertinoListSection, 'Rendering');
    final tiles = find.descendant(
      of: rendering,
      matching: find.byType(CupertinoListTile),
    );
    final supported = kIsWeb || ui.ImageFilter.isShaderFilterSupported;
    expect(
      tester
          .widgetList<CupertinoListTile>(tiles)
          .map((tile) => (tile.title as Text).data),
      ['Liquid Glass', if (supported) 'Shader test'],
    );
    if (supported) {
      await tester.tap(find.text('Shader test'));
      // The Web sampler loads the shader and captures its image asynchronously.
      if (kIsWeb) await tester.settleMenu();
      await tester.pumpAndSettle();
      expect(find.text('Drag to move the glass'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(rendering, findsOneWidget);
    }

    await tester.tap(find.text('Liquid Glass'));
    await tester.pumpAndSettle();
    expect(find.text('Preview'), findsOneWidget);
    expect(find.text('Shader test'), findsNothing);
  });

  testWidgets('a reaction in the Lab shows feedback immediately', (
    tester,
  ) async {
    await tester.openLab();
    await tester.tap(find.text('Bar'));
    await tester.pumpAndSettle();
    await tester.openMenu(find.text('All submenu types'));

    await tester.tap(find.text('❤️'));
    await tester.pump();

    expect(
      find.text('Reaction ❤️ on All submenu types (demo only)'),
      findsOneWidget,
    );
    await tester.settleMenu();
    expect(find.byType(ReactionsBar), findsNothing);
  });

  testWidgets('the striped tall header can use the active menu surface', (
    tester,
  ) async {
    await tester.openLab(physicalSize: const Size(1170, 2070));

    final surfaceSwitch = optionSwitch('Use menu surface');
    expect(surfaceSwitch, findsNothing);
    await tester.tap(find.text('Tall'));
    await tester.pumpAndSettle();
    expect(tester.widget<CupertinoSwitch>(surfaceSwitch).value, isFalse);
    await tester.tap(surfaceSwitch);
    await tester.tap(optionSwitch('Pinned header'));
    await tester.pumpAndSettle();

    final preview = find.text('Tall widget');
    await tester.scrollUntilVisible(preview, 240);
    await tester.pumpAndSettle();
    await tester.openMenu(preview);
    await tester.pumpAndSettle();

    final header = find.text('Tall header');
    final panel = find.ancestor(
      of: header,
      matching: find.byType(SmartContextMenuPanel),
    );
    expect(panel, findsOneWidget);
    // The panel inherits the surface resolved for the menu opening.
    expect(tester.widget<SmartContextMenuPanel>(panel).style, isNull);
    final stripes = find.descendant(
      of: panel,
      matching: find.byType(ColoredBox),
    );
    expect(stripes, findsNWidgets(5));

    final reactions = find.descendant(
      of: find.byType(PinnedHeaderSliver),
      matching: find.byType(ReactionsBar),
    );
    expect(reactions, findsOneWidget);
    final reactionsRect = tester.getRect(reactions);
    final stripeRects = List.generate(
      stripes.evaluate().length,
      (index) => tester.getRect(stripes.at(index)),
    );
    expect(
      stripeRects.any(reactionsRect.overlaps),
      isTrue,
      reason: 'Expected one of $stripeRects to overlap $reactionsRect.',
    );
  });

  testWidgets('a long press on the photo opens only its menu', (tester) async {
    await tester.openLab();
    final card = find.text('Menu inside a menu');
    await tester.scrollUntilVisible(card, 200);
    await tester.pumpAndSettle();

    await tester.openMenu(
      find.descendant(
        of: find.ancestor(of: card, matching: find.byType(Row)),
        matching: find.byType(Image),
      ),
    );

    expect(find.text('Save photo'), findsOneWidget);
    expect(find.text('Pin'), findsNothing);
  });
}
