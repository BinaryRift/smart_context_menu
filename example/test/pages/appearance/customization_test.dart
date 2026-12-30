// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu_example/core/data/demo_loader.dart';

import '../../helpers/appearance_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  testWidgets('Localized shows the strings of the menu in Russian', (
    tester,
  ) async {
    await tester.openAppearance();
    await tester.openPreset('Localized');
    expect(find.text('Загрузка…'), findsOneWidget);
    final route = ModalRoute.of(tester.element(find.text('Копировать')))!;
    expect(route.barrierLabel, 'Закрыть меню');

    // The first load fails.
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.text('Повторить'), findsOneWidget);

    await tester.tap(find.text('Архив'));
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.text('Назад'), findsWidgets);
    expect(find.text('Пусто'), findsOneWidget);
  });

  testWidgets('a color in Custom content is picked without closing the menu', (
    tester,
  ) async {
    await tester.openAppearance();
    await tester.openPreset('Custom content');

    await tester.tap(find.byKey(const ValueKey(CupertinoColors.systemRed)));
    await tester.pump();

    expect(find.text('Version history'), findsOneWidget);
    final red = tester.widget<Container>(
      find.byKey(const ValueKey(CupertinoColors.systemRed)),
    );
    expect((red.decoration! as BoxDecoration).border, isNotNull);
  });

  testWidgets('a color in Styled rows is picked without closing the menu', (
    tester,
  ) async {
    await tester.openAppearance();
    await tester.openPreset('Styled rows');
    final colors = find.byWidgetPredicate(
      (widget) =>
          widget is Icon &&
          (widget.icon == CupertinoIcons.circle_fill ||
              widget.icon == CupertinoIcons.checkmark_circle_fill),
    );
    IconData? iconAt(int index) => tester.widget<Icon>(colors.at(index)).icon;
    // Blue, the fourth color, is picked at the start.
    expect(iconAt(3), CupertinoIcons.checkmark_circle_fill);

    await tester.tap(colors.first);
    await tester.pump();

    expect(find.text('Inbox'), findsOneWidget);
    expect(iconAt(0), CupertinoIcons.checkmark_circle_fill);
    expect(iconAt(3), CupertinoIcons.circle_fill);
  });
}
