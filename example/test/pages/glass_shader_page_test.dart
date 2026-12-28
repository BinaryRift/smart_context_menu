// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu_example/pages/lab/ui/glass_shader_page.dart';

void main() {
  testWidgets('dragging the glass leaves the page still on a short screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 430);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CupertinoApp(home: GlassShaderPage()));

    final grid = find.byType(FittedBox).first;
    final top = tester.getTopLeft(grid).dy;
    final center = tester.getCenter(grid);
    final panel = find.byType(SmartContextMenuPanel);
    final position = Scrollable.of(tester.element(grid)).position;
    expect(position.maxScrollExtent, greaterThan(0));

    final gesture = await tester.startGesture(center);
    // Slow vertical drags also cross the scroll view's drag threshold.
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 6));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.getTopLeft(grid).dy, top);
    if (!kIsWeb) {
      expect(
        tester.getCenter(panel),
        offsetMoreOrLessEquals(center + const Offset(0, 60)),
      );
    }
    await gesture.moveBy(const Offset(30, -110));
    await tester.pump();
    expect(position.pixels, 0);
    if (!kIsWeb) {
      expect(
        tester.getCenter(panel),
        offsetMoreOrLessEquals(center + const Offset(30, -50)),
      );
    }
    await gesture.up();

    final reset = find.text('Reset');
    expect(reset.hitTestable(), findsNothing);
    await tester.drag(
      find.text('Drag to move the glass'),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
    expect(reset.hitTestable(), findsOneWidget);
  });
}
