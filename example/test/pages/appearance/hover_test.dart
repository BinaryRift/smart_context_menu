import 'dart:ui' show PointerDeviceKind;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu_example/pages/appearance/ui/theme_styles.dart';

import '../../helpers/appearance_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  Future<TestGesture> hover(WidgetTester tester, Finder target) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(target));
    addTearDown(mouse.removePointer);
    await tester.pump();
    return mouse;
  }

  testWidgets('Drawing toolbar highlights the capsule and Back separately', (
    tester,
  ) async {
    await tester.openAppearance();
    await tester.openPreset('Drawing toolbar');
    final pen = find.byIcon(CupertinoIcons.pencil);
    final capsule = find.ancestor(
      of: pen,
      matching: find.byWidgetPredicate(
        (widget) => switch (widget) {
          Container(decoration: BoxDecoration(shape: BoxShape.circle)) => true,
          _ => false,
        },
      ),
    );
    BoxDecoration capsuleDecoration() =>
        tester.widget<Container>(capsule).decoration! as BoxDecoration;
    final resting = capsuleDecoration().color;

    final mouse = await hover(tester, pen);

    expect(capsuleDecoration().color, isNot(resting));
    final cell = tester.widget<AnimatedContainer>(
      find.ancestor(of: pen, matching: find.byType(AnimatedContainer)).first,
    );
    expect((cell.decoration as BoxDecoration).color, const Color(0x00000000));

    await tester.tap(find.byIcon(CupertinoIcons.square_on_circle));
    await tester.settleMenu();
    final back = find.text('Back').last;
    await mouse.moveTo(tester.getCenter(back));
    await tester.pump();

    final backRow = tester.widget<AnimatedContainer>(
      find.ancestor(of: back, matching: find.byType(AnimatedContainer)).first,
    );
    expect(
      (backRow.decoration as BoxDecoration).color,
      CupertinoDynamicColor.resolve(
        drawingToolbarStyle.backButtonStyle.highlightColor!,
        tester.element(back),
      ),
    );
  });

  for (final (preset, label, accent, openShapes) in [
    ('Editing rows', 'Cut', editingRowsAccent, false),
    ('Drawing toolbar', 'Hexagon', drawingToolbarAccent, true),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$preset changes the color of $label on hover in ${brightness.name}',
        (tester) async {
          final dispatcher = tester.binding.platformDispatcher;
          dispatcher.platformBrightnessTestValue = brightness;
          addTearDown(dispatcher.clearPlatformBrightnessTestValue);
          await tester.openAppearance();
          await tester.openPreset(preset);
          if (openShapes) {
            await tester.tap(find.byIcon(CupertinoIcons.square_on_circle));
            await tester.settleMenu();
          }

          final text = find.text(label);
          final hoverColor = accent.resolveFrom(tester.element(text));
          Color? colorOfLabel() => tester.widget<Text>(text).style?.color;
          final resting = colorOfLabel();
          expect(resting, isNot(hoverColor));

          final mouse = await hover(tester, text);
          expect(colorOfLabel(), hoverColor);

          await mouse.moveTo(Offset.zero);
          await tester.pump();
          expect(colorOfLabel(), resting);
        },
      );
    }
  }
}
