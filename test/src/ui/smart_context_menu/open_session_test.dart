import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/routes/smart_context_menu_route.dart';

import '../../../helpers/menu_tester.dart';

void main() {
  testWidgets('opening can be retried after a synchronous setup failure', (
    tester,
  ) async {
    final controller = SmartContextMenuController();
    addTearDown(controller.dispose);
    // Move the same menu under a Navigator after the first attempt fails.
    final menu = KeyedSubtree(key: GlobalKey(), child: _menu(controller));
    await tester.pumpWidget(
      Directionality(textDirection: TextDirection.ltr, child: menu),
    );
    final state = tester.state(find.byType(SmartContextMenu));
    await expectLater(controller.open(), throwsFlutterError);

    await tester.pumpWidget(CupertinoApp(home: menu));
    expect(tester.state(find.byType(SmartContextMenu)), same(state));
    await _expectReopens(tester, controller);
  });

  testWidgets('a failed push releases the route and snapshot before retry', (
    tester,
  ) async {
    final controller = SmartContextMenuController();
    addTearDown(controller.dispose);
    final navigatorKey = GlobalKey<_FailingNavigatorState>();

    await tester.pumpWidget(
      CupertinoApp(
        builder: (_, _) => _FailingNavigator(
          key: navigatorKey,
          onGenerateRoute: (_) =>
              CupertinoPageRoute<void>(builder: (_) => _menu(controller)),
        ),
      ),
    );

    final navigator = navigatorKey.currentState!;
    final failure = expectLater(controller.open(), throwsStateError);
    await tester.settleMenu();
    await failure;
    expect(navigator.failedSnapshot?.debugDisposed, isTrue);
    expect(navigator.failedRouteDisposed, isTrue);

    navigator.fail = false;
    await _expectReopens(tester, controller);
  });
}

Widget _menu(SmartContextMenuController controller) => Center(
  child: SmartContextMenu(
    controller: controller,
    items: [SmartContextMenuItem.simple(title: 'Menu action')],
    child: const Text('Anchor'),
  ),
);

Future<void> _expectReopens(
  WidgetTester tester,
  SmartContextMenuController controller,
) async {
  final opening = controller.open();
  await tester.settleMenu();
  expect(find.text('Menu action'), findsOneWidget);
  expect(controller.isOpen, isTrue);

  final closing = controller.close();
  await tester.settleMenu();
  await Future.wait([opening, closing]);
  expect(controller.isClosed, isTrue);
}

class _FailingNavigator extends Navigator {
  const _FailingNavigator({super.key, super.onGenerateRoute});

  @override
  NavigatorState createState() => _FailingNavigatorState();
}

class _FailingNavigatorState extends NavigatorState {
  bool fail = true;
  ui.Image? failedSnapshot;
  bool failedRouteDisposed = false;

  @override
  Future<T?> push<T extends Object?>(Route<T> route) {
    if (fail && route is SmartContextMenuRoute) {
      final menu = route as SmartContextMenuRoute;
      failedSnapshot = menu.snapshot.value;
      menu.completed.then((_) => failedRouteDisposed = true);
      throw StateError('Cannot push menu route');
    }
    return super.push(route);
  }
}
