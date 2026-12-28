// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu_example/core/data/demo_loader.dart';
import 'package:smart_context_menu_example/core/ui/reactions_bar.dart';
import 'package:smart_context_menu_example/resources/assets/app_images.dart';

import '../../helpers/chat_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  Future<void> doubleTapAt(WidgetTester tester, Offset position) async {
    await tester.tapAt(position);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(position);
    await tester.settleMenu();
  }

  testWidgets('a double tap left of a message of the user opens its menu', (
    tester,
  ) async {
    await tester.openChat();

    final message = tester.getRect(myMessage);
    await doubleTapAt(tester, Offset(20, message.center.dy));

    expect(find.text('Reply'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
    // Lets the Seen by item finish loading.
    await tester.pump(demoLoadDelay);
  });

  testWidgets('a double tap right of an incoming photo opens its menu', (
    tester,
  ) async {
    await tester.openChat();

    final photoRect = tester.getRect(photo(AppImages.waterfall));
    final screenWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    await doubleTapAt(tester, Offset(screenWidth - 20, photoRect.center.dy));

    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('a message opens its menu with the reactions above it', (
    tester,
  ) async {
    await tester.openChat();

    await tester.openMenu(myMessage);

    expect(find.byType(ReactionsBar), findsOneWidget);
    expect(find.text('Reply'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
    // Lets the Seen by item finish loading.
    await tester.pump(demoLoadDelay);
  });

  testWidgets('Pin pins the message without closing the menu', (tester) async {
    await tester.openChat();
    await tester.openMenu(myMessage);

    await tester.tap(find.text('Pin'));
    await tester.pump();

    expect(find.text('Unpin'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.pin_fill), findsOneWidget);
    // Lets the Seen by item finish loading.
    await tester.pump(demoLoadDelay);
  });
}
