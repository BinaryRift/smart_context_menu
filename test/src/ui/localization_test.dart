import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../helpers/menu_tester.dart';

void main() {
  testWidgets('shows the labels supplied to the menu', (tester) async {
    final placeholder = Completer<SmartContextMenuAsyncResult>();
    await tester.pumpMenu(
      labels: const SmartContextMenuLabels(
        back: 'Return',
        retry: 'Again',
        loading: 'Wait',
      ),
      items: [
        SmartContextMenuItem.async(asyncItem: () => placeholder.future),
        SmartContextMenuItem.asyncSubmenu(
          title: 'More',
          asyncChildren: () async => throw Exception('Failed'),
        ),
      ],
    );
    await tester.openMenu();
    expect(find.text('Wait'), findsOneWidget);

    await tester.tap(find.text('More'));
    await tester.settleMenu();
    expect(find.text('Return'), findsWidgets);
    expect(find.text('Again'), findsOneWidget);

    // Completes the load so that its timeout timer does not stay pending.
    placeholder.complete(SmartContextMenuItem.simple(title: 'Loaded'));
    await tester.settleMenu();
  });

  const themeLabels = SmartContextMenuLabels(barrierDismissLabel: 'Close menu');
  const menuLabels = SmartContextMenuLabels(barrierDismissLabel: 'Cerrar menú');
  for (final (source, labels, expected) in [
    ('theme', null, themeLabels.barrierDismissLabel),
    ('menu', menuLabels, menuLabels.barrierDismissLabel),
  ]) {
    testWidgets(
      'the barrier can dismiss the menu using the label from the $source',
      (tester) async {
        await tester.pumpWidget(
          _app(
            SmartContextMenuTheme(
              labels: themeLabels,
              child: SmartContextMenu(
                labels: labels,
                items: [SmartContextMenuItem.simple(title: 'Copy')],
                child: const Text(menuTargetText),
              ),
            ),
          ),
        );
        await tester.openMenu();
        final barrier = find.semantics.byLabel(expected);
        expect(barrier, findsOne);
        tester.semantics.dismiss(barrier);
        await tester.settleMenu();
        expect(find.text('Copy'), findsNothing);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );
  }

  testWidgets('uses the default label in a bare WidgetsApp', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        SmartContextMenu(
          items: [
            SmartContextMenuItem.simple(title: 'Copy', onTap: () => taps++),
          ],
          child: const Text(menuTargetText),
        ),
      ),
    );
    await tester.openMenu();
    final route = ModalRoute.of(tester.element(find.text('Copy')))!;
    expect(route.barrierLabel, 'Dismiss');

    await tester.tap(find.text('Copy'));
    await tester.settleMenu();

    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });
}

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) =>
      PageRouteBuilder<T>(pageBuilder: (context, _, _) => builder(context)),
  home: Center(child: child),
);
