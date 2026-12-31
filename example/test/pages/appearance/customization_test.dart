// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu_example/core/data/demo_loader.dart';
import 'package:smart_context_menu_example/pages/appearance/ui/appearance_styles.dart';

import '../../helpers/appearance_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  testWidgets('Localized uses Russian for menu text and screen readers', (
    tester,
  ) async {
    await tester.openAppearance();
    final card = await tester.revealPreset('Localized');
    expect(
      tester.getSemantics(card).hintOverrides?.onLongPressHint,
      'Показать меню',
    );

    await tester.openMenu(card);
    expect(find.semantics.byLabel('Контекстное меню'), findsOne);
    expect(
      tester.getSemantics(find.text('Поделиться')).hint,
      'Открывает подменю',
    );
    expect(tester.getSemantics(find.text('Удалить')).hint, 'Опасное действие');
    expect(find.text('Загрузка…'), findsOneWidget);
    expect(find.semantics.byLabel('Загрузка…'), findsOne);
    final route = ModalRoute.of(tester.element(find.text('Копировать')))!;
    expect(route.barrierLabel, 'Закрыть');

    // The first load fails.
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.text('Повторить'), findsOneWidget);
    expect(find.semantics.byLabel('Не удалось загрузить\nПовторить'), findsOne);

    await tester.tap(find.text('Архив'));
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.text('Назад'), findsWidgets);
    expect(find.semantics.byLabel('Назад'), findsOne);
    expect(find.text('Пусто'), findsOneWidget);
    expect(find.semantics.byLabel('Пусто'), findsOne);
  });

  testWidgets('Russian labels cover fallbacks and small row cells', (
    tester,
  ) async {
    // The Localized preset has a passive preview and named submenus.
    final statuses = SmartContextMenuItem.row(
      size: SmartContextMenuRowSize.small,
      children: [
        SmartContextMenuItem.loading(),
        SmartContextMenuItem.async(
          asyncItem: () async => throw Exception('Offline'),
        ),
        SmartContextMenuItem.empty(),
      ],
    );
    await tester.pumpWidget(
      CupertinoApp(
        home: Center(
          child: SmartContextMenu(
            labels: russianLabels,
            onPreviewTap: () {},
            items: [
              SmartContextMenuItem.submenu(
                customBuilder: (_, _) => const Text('Ещё'),
                children: [statuses],
              ),
            ],
            child: const Text('Фото'),
          ),
        ),
      ),
    );
    await tester.openMenu(find.text('Фото'));
    expect(find.semantics.byLabel('Превью'), findsOne);
    tester.semantics.tap(find.semantics.byLabel('Ещё'));
    await tester.settleMenu();
    expect(find.semantics.byLabel('Подменю'), findsOne);
    expect(find.semantics.byLabel('Загрузка…'), findsOne);
    expect(find.semantics.byLabel('Ошибка\nПовторить'), findsOne);
    expect(find.semantics.byLabel('Пусто'), findsOne);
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
