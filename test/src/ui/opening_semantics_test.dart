import 'dart:ui' show SemanticsAction;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../helpers/menu_tester.dart';

void main() {
  final items = [SmartContextMenuItem.simple(title: 'Copy')];

  testWidgets('a semantic long press opens the menu without adding a tap', (
    tester,
  ) async {
    await tester.pumpMenu(items: items);
    final target = find.semantics.byLabel(menuTargetText);
    expect(
      target.evaluate().single,
      matchesSemantics(
        label: menuTargetText,
        hasLongPressAction: true,
        onLongPressHint: 'Show menu',
      ),
    );
    tester.semantics.longPress(target);
    await tester.settleMenu();
    expect(find.text('Copy'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.settleMenu();
    expect(
      target.evaluate().single.hintOverrides?.onLongPressHint,
      'Show menu',
    );
  });

  testWidgets('the translated long press keeps the child tap and its hint', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        SmartContextMenu(
          items: items,
          labels: const SmartContextMenuLabels(showMenuHint: 'Показать меню'),
          child: Semantics(
            label: 'Photo',
            value: '1 of 3',
            hint: 'Summer',
            button: true,
            onTapHint: 'Open photo',
            onTap: () => taps++,
            child: const SizedBox(width: 120, height: 50),
          ),
        ),
      ),
    );
    final photo = find.semantics.byLabel('Photo');
    expect(
      photo.evaluate().single,
      matchesSemantics(
        label: 'Photo',
        value: '1 of 3',
        hint: 'Summer',
        isButton: true,
        hasTapAction: true,
        onTapHint: 'Open photo',
        hasLongPressAction: true,
        onLongPressHint: 'Показать меню',
      ),
    );
    tester.semantics.tap(photo);
    await tester.pump();
    expect(taps, 1);
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('changing the translation updates only the opening hint', (
    tester,
  ) async {
    final target = find.semantics.byLabel(menuTargetText);
    for (final hint in ['Show actions', 'Показать меню', ' ']) {
      await tester.pumpMenu(
        items: items,
        labels: SmartContextMenuLabels(showMenuHint: hint),
      );
      final node = target.evaluate().single;
      expect(
        node.hintOverrides?.onLongPressHint,
        hint.trim().isEmpty ? null : hint,
      );
      expect(find.semantics.byAction(SemanticsAction.longPress), findsOne);
    }
  });

  testWidgets('a child with its own semantic boundary stays independent', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        SmartContextMenu(
          items: items,
          labels: const SmartContextMenuLabels(menu: 'Actions'),
          child: Semantics(
            container: true,
            button: true,
            onTap: () => taps++,
            child: const Text('Save'),
          ),
        ),
      ),
    );
    final menu = find.semantics.byAction(SemanticsAction.longPress);
    expect(menu.evaluate().single.label, 'Actions');
    tester.semantics.tap(find.semantics.byLabel('Save'));
    expect(taps, 1);
  });

  testWidgets('nested targets open only the requested menu', (tester) async {
    await tester.pumpWidget(
      _app(
        SmartContextMenu(
          items: items,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Card'),
              SmartContextMenu(
                items: [SmartContextMenuItem.simple(title: 'Share')],
                child: const Text('Photo'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      find.semantics.byAction(SemanticsAction.longPress),
      findsNWidgets(2),
    );
    tester.semantics.longPress(find.semantics.byLabel('Photo'));
    await tester.settleMenu();
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('manual activation keeps the child long press unchanged', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      _app(
        SmartContextMenu(
          items: items,
          config: const SmartContextMenuConfig(
            activationMode: SmartContextMenuActivationMode.manual,
          ),
          child: Semantics(
            onLongPress: () => presses++,
            onLongPressHint: 'Select photo',
            child: const Text('Photo'),
          ),
        ),
      ),
    );
    final target = find.semantics.byAction(SemanticsAction.longPress);
    expect(
      target.evaluate().single,
      matchesSemantics(
        label: 'Photo',
        hasLongPressAction: true,
        onLongPressHint: 'Select photo',
      ),
    );
    tester.semantics.longPress(target);
    expect(presses, 1);
  });

  testWidgets('switching activation modes keeps the child tap available', (
    tester,
  ) async {
    var taps = 0;
    for (final mode in [
      SmartContextMenuActivationMode.automatic,
      SmartContextMenuActivationMode.manual,
      SmartContextMenuActivationMode.automatic,
    ]) {
      await tester.pumpWidget(
        _app(
          SmartContextMenu(
            items: items,
            config: SmartContextMenuConfig(activationMode: mode),
            child: GestureDetector(
              onTap: () => taps++,
              child: const Text('Photo'),
            ),
          ),
        ),
      );
      final target = find.semantics.byLabel('Photo');
      final automatic = mode == SmartContextMenuActivationMode.automatic;
      if (!automatic) expect(target.evaluate().single.hintOverrides, isNull);
      expect(
        target.evaluate().single,
        matchesSemantics(
          label: 'Photo',
          hasTapAction: true,
          hasLongPressAction: automatic,
          onLongPressHint: automatic ? 'Show menu' : null,
        ),
      );
      tester.semantics.tap(target);
      await tester.pump();
      expect(find.text('Copy'), findsNothing);
    }
    expect(taps, 3);
  });

  testWidgets('an empty menu adds no activation actions', (tester) async {
    await tester.pumpMenu(items: []);
    expect(find.semantics.byAction(SemanticsAction.longPress), findsNothing);
    expect(
      find.semantics.byLabel(menuTargetText).evaluate().single.hintOverrides,
      isNull,
    );
  });
}

Widget _app(Widget child) => CupertinoApp(home: Center(child: child));
