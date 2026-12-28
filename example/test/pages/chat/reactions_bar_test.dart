// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu_example/core/data/demo_loader.dart';
import 'package:smart_context_menu_example/core/ui/reactions_bar.dart';
import 'package:smart_context_menu_example/resources/assets/app_images.dart';

import '../../helpers/chat_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  testWidgets(
    'the arrow opens and closes more reactions without closing the menu',
    (tester) async {
      await tester.openChat();
      await tester.openMenu(myMessage);
      await tester.pumpAndSettle();
      final bar = find.byType(ReactionsBar);
      final arrow = find.descendant(
        of: bar,
        matching: find.byIcon(CupertinoIcons.chevron_down),
      );
      final compact = tester.getRect(bar);
      final reply = find.text('Reply');
      final menuTop = tester.getTopLeft(reply).dy;

      Future<double> toggle() async {
        await tester.tap(arrow);
        await tester.pump();
        var halfway = 0.0;
        for (var frame = 0; frame < 16; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          if (frame == 6) halfway = tester.getSize(bar).height;
          expect(tester.getRect(bar).bottom, closeTo(compact.bottom, 0.01));
          expect(tester.getTopLeft(reply).dy, closeTo(menuTop, 0.01));
        }
        await tester.pumpAndSettle();
        return halfway;
      }

      expect(find.text('🔥'), findsNothing);
      final halfway = await toggle();
      final expanded = tester.getRect(bar);
      expect(halfway, inExclusiveRange(compact.height, expanded.height));
      expect(expanded.width, compact.width);
      expect(expanded.bottom, closeTo(compact.bottom, 1));
      expect(find.text('🔥').hitTestable(), findsOneWidget);
      expect(find.text('💔').hitTestable(), findsOneWidget);

      await toggle();
      expect(tester.getRect(bar), compact);
      expect(find.text('🔥'), findsNothing);
      expect(find.text('Reply'), findsOneWidget);
    },
  );

  testWidgets(
    'a swipe opens more reactions and selection resets the next menu',
    (tester) async {
      await tester.openChat();
      await tester.openMenu(myMessage);
      await tester.drag(find.text('❤️'), const Offset(0, 80));
      await tester.pumpAndSettle();
      expect(find.text('🔥'), findsOneWidget);
      expect(find.text('Selected reaction ❤️'), findsNothing);

      await tester.tap(find.text('🔥'));
      await tester.settleMenu();
      expect(find.byType(ReactionsBar), findsNothing);
      expect(find.text('🔥 1'), findsOneWidget);
      await tester.openMenu(myMessage);
      await tester.pump(demoLoadDelay);
      await tester.settleMenu();
      expect(find.text('🔥'), findsNothing);
      expect(find.text('1/4 reacted'), findsOneWidget);
    },
  );

  testWidgets(
    'the waterfall and Reply stay put under the expanding bar mid-scroll',
    (tester) async {
      await tester.openChat();
      tester.view.physicalSize = const Size(542, 617) * 2;
      tester.view.devicePixelRatio = 2;
      await tester.pumpAndSettle();
      await tester.openMenu(photo(AppImages.waterfall));
      await tester.pumpAndSettle();
      final bar = find.byType(ReactionsBar);
      final position = Scrollable.of(tester.element(bar)).position;
      final middle = position.maxScrollExtent / 2;
      expect(middle, greaterThan(0));
      position.jumpTo(middle);
      await tester.pumpAndSettle();

      final preview = find.byType(RawImage).last;
      final reply = find.text('Reply');
      final photoTop = tester.getTopLeft(preview).dy;
      final replyTop = tester.getTopLeft(reply).dy;
      final arrow = find.descendant(
        of: bar,
        matching: find.byIcon(CupertinoIcons.chevron_down),
      );
      for (final expanded in [true, false]) {
        await tester.tap(arrow);
        await tester.pump();
        for (var frame = 0; frame < 16; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(tester.getTopLeft(preview).dy, closeTo(photoTop, 0.01));
          expect(tester.getTopLeft(reply).dy, closeTo(replyTop, 0.01));
        }
        await tester.pumpAndSettle();
        expect(find.text('🔥'), expanded ? findsOneWidget : findsNothing);
      }
      expect(position.pixels, closeTo(middle, 0.01));
    },
  );

  testWidgets('a narrow screen moves the last quick reaction into the grid', (
    tester,
  ) async {
    await tester.openChat();
    tester.view.physicalSize = const Size(320, 568) * 3;
    await tester.pumpAndSettle();
    await tester.openMenu(myMessage);
    await tester.pumpAndSettle();
    expect(find.text('🙏'), findsNothing);
    await tester.tap(find.byIcon(CupertinoIcons.chevron_down));
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(ReactionsBar));
    expect(bar.left, greaterThanOrEqualTo(0));
    expect(bar.right, lessThanOrEqualTo(320));
    expect(find.text('🙏').hitTestable(), findsOneWidget);
    await tester.tap(find.text('🙏'));
    await tester.settleMenu();
    expect(find.text('🙏 1'), findsOneWidget);
  });

  testWidgets('the grid scrolls on a short screen and the top row stays put', (
    tester,
  ) async {
    await tester.openChat();
    tester.view.physicalSize = const Size(640, 320) * 3;
    await tester.pumpAndSettle();
    await tester.openMenu(myMessage);
    await tester.pumpAndSettle();
    final arrow = find.byIcon(CupertinoIcons.chevron_down);
    await tester.tap(arrow);
    await tester.pumpAndSettle();
    final top = tester.getCenter(arrow);
    expect(find.text('💔').hitTestable(), findsNothing);
    await tester.drag(find.text('🔥'), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(tester.getCenter(arrow), top);
    expect(find.text('💔').hitTestable(), findsOneWidget);
    await tester.tap(find.text('💔'));
    await tester.settleMenu();
    expect(find.text('💔 1'), findsOneWidget);
  });

  testWidgets('a reaction closes the menu and shows under the message', (
    tester,
  ) async {
    await tester.openChat();
    await tester.openMenu(myMessage);

    await tester.tap(find.text('❤️'));
    await tester.pump();
    expect(find.text('Selected reaction ❤️'), findsOneWidget);
    await tester.settleMenu();

    expect(find.byType(ReactionsBar), findsNothing);
    expect(find.text('❤️ 1'), findsOneWidget);
    final notice = tester.getRect(find.text('Selected reaction ❤️'));
    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(notice.bottom, greaterThan(screenHeight * 0.7));
    expect(notice.bottom, lessThan(screenHeight - 80));
  });
}
