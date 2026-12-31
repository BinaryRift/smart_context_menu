import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../helpers/menu_tester.dart';

void main() {
  testWidgets('system Back leaves the submenu before closing the menu', (
    tester,
  ) async {
    await tester.pumpMenu(
      config: const SmartContextMenuConfig(
        enableSwipeBack: false,
        barrierDismissible: false,
      ),
      items: [
        SmartContextMenuItem.submenu(
          title: 'Share',
          children: [SmartContextMenuItem.simple(title: 'Copy link')],
        ),
      ],
    );
    await tester.openMenu();
    await tester.tap(find.text('Share'));
    await tester.settleMenu();
    expect(find.text('Copy link'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.settleMenu();
    expect(find.text('Copy link'), findsNothing);
    expect(find.text('Share'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.settleMenu();
    expect(find.text('Share'), findsNothing);
    expect(find.text(menuTargetText), findsOneWidget);
  });

  testWidgets('controller.close closes the entire menu from a submenu', (
    tester,
  ) async {
    final controller = SmartContextMenuController();
    addTearDown(controller.dispose);
    await tester.pumpMenu(
      controller: controller,
      items: [SmartContextMenuItem.submenu(title: 'Share', children: [])],
    );
    await tester.openMenu();
    await tester.tap(find.text('Share'));
    await tester.settleMenu();
    expect(find.text('No items'), findsOneWidget);

    final closed = controller.close();
    await tester.settleMenu();
    await closed;
    expect(controller.isClosed, isTrue);
    expect(find.text('Share'), findsNothing);
    expect(find.text('Back'), findsNothing);
  });

  testWidgets('a loaded submenu combines both localized hints', (tester) async {
    await tester.pumpMenu(
      labels: const SmartContextMenuLabels(
        destructiveHint: 'Опасное действие',
        submenuHint: 'Открывает подменю',
      ),
      items: [
        SmartContextMenuItem.async(
          asyncItem: () async => SmartContextMenuItem.submenu(
            title: 'Remove',
            isDestructive: true,
            children: [SmartContextMenuItem.simple(title: 'Delete')],
          ),
        ),
      ],
    );
    await tester.openMenu();

    expect(
      find.semantics.byLabel('Remove').evaluate().single.hint,
      'Опасное действие\nОткрывает подменю',
    );
  });

  testWidgets('a disabled submenu allows dismissal but has no tap action', (
    tester,
  ) async {
    await tester.pumpMenu(
      labels: const SmartContextMenuLabels(submenuHint: 'Открывает подменю'),
      items: [
        SmartContextMenuItem.submenu(
          title: 'Folders',
          isDisabled: true,
          children: [],
        ),
      ],
    );
    await tester.openMenu();
    final folders = find.semantics.byLabel('Folders');
    expect(
      folders.evaluate().single,
      matchesSemantics(
        label: 'Folders',
        hint: 'Открывает подменю',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
        hasDismissAction: true,
      ),
    );
    tester.semantics.dismiss(folders);
    await tester.settleMenu();
    expect(find.semantics.byLabel(menuTargetText), findsOne);
  });

  testWidgets('dismiss returns one level at a time and closes the root', (
    tester,
  ) async {
    await tester.pumpMenu(
      config: const SmartContextMenuConfig(enableSwipeBack: false),
      items: [
        SmartContextMenuItem.submenu(
          title: 'Share',
          children: [
            SmartContextMenuItem.row(
              children: [
                SmartContextMenuItem.submenu(
                  title: 'Messages',
                  children: [
                    SmartContextMenuItem.simple(
                      title: 'Send',
                      onTap: () => fail('Dismiss must not activate the item'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
    await tester.openMenu();
    tester.semantics.tap(find.semantics.byLabel('Share'));
    await tester.settleMenu();
    tester.semantics.tap(find.semantics.byLabel('Messages'));
    await tester.settleMenu();

    tester.semantics.dismiss(find.semantics.byLabel('Send'));
    await tester.settleMenu();
    expect(find.text('Send'), findsNothing);
    expect(find.text('Messages'), findsOneWidget);
    tester.semantics.dismiss(find.semantics.byLabel('Messages'));
    await tester.settleMenu();
    expect(find.text('Share'), findsOneWidget);
    tester.semantics.dismiss(find.semantics.byLabel('Share'));
    await tester.settleMenu();
    expect(find.text('Share'), findsNothing);
    expect(find.text(menuTargetText), findsOneWidget);
  });

  testWidgets('dismiss on Back ignores a late submenu result', (tester) async {
    final load = Completer<List<SmartContextMenuItem>>();
    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.asyncSubmenu(
          title: 'More',
          asyncChildren: () => load.future,
        ),
      ],
    );
    await tester.openMenu();
    tester.semantics.tap(find.semantics.byLabel('More'));
    await tester.settleMenu();
    tester.semantics.dismiss(find.semantics.byLabel('Back'));
    await tester.settleMenu();
    load.complete([SmartContextMenuItem.simple(title: 'Late')]);
    await tester.settleMenu();

    expect(find.text('More'), findsOneWidget);
    expect(find.text('Late'), findsNothing);
    expect(find.text('Back'), findsNothing);
  });

  testWidgets(
    'dismissing the barrier still closes the entire menu',
    (tester) async {
      await tester.pumpMenu(
        labels: const SmartContextMenuLabels(barrierDismissLabel: 'Close menu'),
        items: [SmartContextMenuItem.submenu(title: 'More', children: [])],
      );
      await tester.openMenu();
      tester.semantics.tap(find.semantics.byLabel('More'));
      await tester.settleMenu();
      expect(find.text('No items'), findsOneWidget);

      tester.semantics.dismiss(find.semantics.byLabel('Close menu'));
      await tester.settleMenu();
      expect(find.text('More'), findsNothing);
      expect(find.text('Back'), findsNothing);
      expect(find.text(menuTargetText), findsOneWidget);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('dismiss leaves a failed submenu without starting a retry', (
    tester,
  ) async {
    var loads = 0;
    await tester.pumpMenu(
      config: const SmartContextMenuConfig(barrierDismissible: false),
      items: [
        SmartContextMenuItem.asyncSubmenu(
          title: 'More',
          asyncChildren: () async {
            loads++;
            throw Exception('Failed');
          },
        ),
      ],
    );
    await tester.openMenu();
    tester.semantics.tap(find.semantics.byLabel('More'));
    await tester.settleMenu();
    tester.semantics.dismiss(
      find.semantics.byLabel('Could not load\nTry again'),
    );
    await tester.settleMenu();
    expect(loads, 1);
    expect(find.text('More'), findsOneWidget);
    expect(find.semantics.byLabel('Dismiss'), findsNothing);
    tester.semantics.dismiss(find.semantics.byLabel('More'));
    await tester.settleMenu();
    expect(find.text('More'), findsNothing);
  });
}
