import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../helpers/menu_tester.dart';
import '../../helpers/row_tester.dart';

void main() {
  testWidgets('a semantic tap follows the closing rule of the item', (
    tester,
  ) async {
    final taps = <String>[];
    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.simple(
          title: 'Copy',
          closeOnTap: false,
          onTap: () => taps.add('Copy'),
        ),
        SmartContextMenuItem.simple(
          title: 'Delete',
          isDestructive: true,
          onTap: () => taps.add('Delete'),
        ),
      ],
    );
    await tester.openMenu();

    _expectButton('Copy');
    _expectButton('Delete', hint: 'Destructive action');
    tester.semantics.tap(find.semantics.byLabel('Copy'));
    await tester.settleMenu();
    expect(taps, ['Copy']);
    tester.semantics.tap(find.semantics.byLabel('Delete'));
    await tester.settleMenu();
    expect(taps, ['Copy', 'Delete']);
    expect(find.text('Delete'), findsNothing);
  });

  for (final size in SmartContextMenuRowSize.values) {
    testWidgets('each $size cell has its own label and tap action', (
      tester,
    ) async {
      final taps = <String>[];
      await tester.pumpMenu(
        labels: const SmartContextMenuLabels(
          destructiveHint: 'Опасное действие',
        ),
        items: [
          SmartContextMenuItem.row(
            size: size,
            children: [
              rowCell('Copy', taps: taps),
              rowCell('Edit', taps: taps, isDisabled: true),
              rowCell('Delete', taps: taps, isDestructive: true),
            ],
          ),
        ],
      );
      await tester.openMenu();

      _expectButton('Copy');
      _expectButton('Edit', enabled: false);
      _expectButton('Delete', hint: 'Опасное действие');
      tester.semantics.tap(find.semantics.byLabel('Delete'));
      tester.semantics.tap(find.semantics.byLabel('Copy'));
      expect(taps, ['Delete', 'Copy']);
    });
  }

  testWidgets('a disabled action has no tap and passive items stay plain', (
    tester,
  ) async {
    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.simple(title: 'Locked', isDisabled: true),
        SmartContextMenuItem.separator(child: const Text('Section')),
        SmartContextMenuItem.simple(title: 'Details', closeOnTap: false),
        SmartContextMenuItem.row(
          children: [
            SmartContextMenuItem.loading(title: 'Waiting'),
            SmartContextMenuItem.error(title: 'Failed'),
            SmartContextMenuItem.empty(title: 'Empty'),
          ],
        ),
      ],
    );
    await tester.openMenu();

    _expectButton('Locked', enabled: false);
    for (final label in ['Section', 'Details', 'Waiting', 'Failed', 'Empty']) {
      expect(
        find.semantics.byLabel(label).evaluate().single,
        matchesSemantics(
          isButton: false,
          hasEnabledState: false,
          hasTapAction: false,
          isLiveRegion: label == 'Waiting' || label == 'Failed',
          hasDismissAction: ['Waiting', 'Failed', 'Empty'].contains(label),
        ),
      );
    }
  });

  testWidgets(
    'custom content keeps its label, state and independent controls',
    (tester) async {
      final taps = <String>[];
      await tester.pumpMenu(
        items: [
          SmartContextMenuItem.simple(
            title: 'Replaced',
            closeOnTap: false,
            onTap: () => taps.add('item'),
            customBuilder: (context, state) => Row(
              children: [
                Semantics(
                  label: 'Option',
                  value: '1 of 3',
                  child: const Icon(copyIcon),
                ),
                GestureDetector(
                  onTap: () => taps.add('child'),
                  child: const Text('Info'),
                ),
              ],
            ),
          ),
        ],
      );
      await tester.openMenu();

      _expectButton('Option', value: '1 of 3');
      expect(find.semantics.byLabel('Replaced'), findsNothing);
      tester.semantics.tap(find.semantics.byLabel('Info'));
      expect(taps, ['child']);
      tester.semantics.tap(find.semantics.byLabel('Option'));
      expect(taps, ['child', 'item']);
    },
  );

  testWidgets('custom controls can act independently of a disabled item', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.simple(
          isDisabled: true,
          customBuilder: (context, state) => Row(
            children: [
              const Text('Locked'),
              Semantics(
                container: true,
                button: true,
                child: GestureDetector(
                  onTap: () => taps++,
                  child: const Text('Help'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    await tester.openMenu();

    _expectButton('Locked', enabled: false);
    tester.semantics.tap(find.semantics.byLabel('Help'));
    expect(taps, 1);
  });

  for (final submenu in [
    SmartContextMenuItem.submenu(
      title: 'More',
      children: [SmartContextMenuItem.simple(title: 'Archive')],
    ),
    SmartContextMenuItem.asyncSubmenu(
      title: 'More',
      asyncChildren: () async => [
        SmartContextMenuItem.simple(title: 'Archive'),
      ],
    ),
    SmartContextMenuItem.pagingSubmenu(
      title: 'More',
      initialMetadata: const SmartContextMenuPagingMetadata(limit: 10),
      asyncPagingChildren: (_) async => [
        SmartContextMenuItem.simple(title: 'Archive'),
      ],
    ),
  ]) {
    testWidgets('a semantic tap opens a ${submenu.runtimeType} cell', (
      tester,
    ) async {
      await tester.pumpMenu(
        items: [
          SmartContextMenuItem.row(children: [submenu]),
        ],
      );
      await tester.openMenu();

      _expectButton('More', hint: 'Opens submenu');
      tester.semantics.tap(find.semantics.byLabel('More'));
      await tester.settleMenu();
      _expectButton('Archive');
      _expectButton('Back');
      tester.semantics.tap(find.semantics.byLabel('Back'));
      await tester.settleMenu();
      _expectButton('More', hint: 'Opens submenu');
      expect(find.semantics.byLabel('Archive'), findsNothing);
    });
  }

  testWidgets('an async cell exposes retry and then the loaded action', (
    tester,
  ) async {
    var attempts = 0;
    var taps = 0;
    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.row(
          size: SmartContextMenuRowSize.small,
          children: [
            SmartContextMenuItem.async(
              asyncItem: () async {
                if (++attempts == 1) throw Exception('Failed');
                return SmartContextMenuItem.simple(
                  title: 'Pin',
                  closeOnTap: false,
                  onTap: () => taps++,
                );
              },
            ),
          ],
        ),
      ],
    );
    await tester.openMenu();

    _expectButton('Error\nRetry', liveRegion: true);
    tester.semantics.tap(find.semantics.byLabel('Error\nRetry'));
    await tester.settleMenu();
    expect(attempts, 2);
    expect(find.semantics.byLabel('Error\nRetry'), findsNothing);
    _expectButton('Pin');
    tester.semantics.tap(find.semantics.byLabel('Pin'));
    expect(taps, 1);
  });

  testWidgets('a listenable updates the label, hint and enabled state', (
    tester,
  ) async {
    final locked = ValueNotifier(false);
    addTearDown(locked.dispose);
    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.listenable(
          listenable: locked,
          builder: () => SmartContextMenuItem.simple(
            title: locked.value ? 'Locked' : 'Remove',
            isDestructive: !locked.value,
            isDisabled: locked.value,
            closeOnTap: false,
            onTap: () => locked.value = true,
          ),
        ),
      ],
    );
    await tester.openMenu();

    _expectButton('Remove', hint: 'Destructive action');
    tester.semantics.tap(find.semantics.byLabel('Remove'));
    await tester.pump();
    expect(find.semantics.byLabel('Remove'), findsNothing);
    _expectButton('Locked', enabled: false);
  });
}

void _expectButton(
  String label, {
  bool enabled = true,
  bool liveRegion = false,
  String hint = '',
  String? value,
}) {
  final finder = find.semantics.byLabel(label);
  expect(finder, findsOne);
  expect(
    finder.evaluate().single,
    matchesSemantics(
      label: label,
      hint: hint,
      value: value,
      isButton: true,
      isLiveRegion: liveRegion,
      hasEnabledState: true,
      isEnabled: enabled,
      hasTapAction: enabled,
      hasDismissAction: true,
    ),
  );
}
