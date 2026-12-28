// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu_example/core/data/demo_loader.dart';
import 'package:smart_context_menu_example/core/ui/reactions_bar.dart';
import 'package:smart_context_menu_example/main.dart';
import 'package:smart_context_menu_example/pages/chat/domain/demo_chat.dart';
import 'package:smart_context_menu_example/pages/chat/ui/widgets/message_activity.dart';
import 'package:smart_context_menu_example/pages/chat/ui/widgets/person_avatar.dart';
import 'package:smart_context_menu_example/pages/detail/ui/detail_page.dart';
import 'package:smart_context_menu_example/resources/assets/app_images.dart';

import '../helpers/menu_tester.dart';

void main() {
  final myMessage = find.text('I am in. I will bring snacks for everyone');

  Finder photo(AppImage image) => find.byWidgetPredicate(
    (widget) =>
        widget is Image &&
        widget.image is AssetImage &&
        (widget.image as AssetImage).assetName == image.path,
  );

  Future<void> openChat(WidgetTester tester) async {
    await tester.pumpPhoneApp();
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
  }

  Future<void> doubleTapAt(WidgetTester tester, Offset position) async {
    await tester.tapAt(position);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(position);
    await tester.settleMenu();
  }

  Future<void> openHikingPlan(WidgetTester tester) async {
    await openChat(tester);
    final plan = find.textContaining('Saturday hike');
    await tester.dragUntilVisible(
      plan,
      find.byType(ListView),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();
    await tester.openMenu(plan);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'the hiking plan stacks the usual actions below a scrollable preview',
    (tester) async {
      await openHikingPlan(tester);
      final labels = ['Reply', 'Copy', 'Forward', 'Pin', 'Reactions', 'Delete'];
      final centers = [
        for (final label in labels) tester.getCenter(find.text(label)),
      ];
      // The narrow toolbar is centered on the lifted message.
      final preview = tester.getRect(find.byType(RawImage).last);
      expect(centers.first.dx, closeTo(preview.center.dx, 1));
      for (final (index, center) in centers.indexed.skip(1)) {
        expect(center.dx, closeTo(centers.first.dx, 1));
        expect(center.dy, greaterThan(centers[index - 1].dy));
      }
      expect(
        tester.getCenter(find.byIcon(CupertinoIcons.reply)).dy,
        lessThan(centers.first.dy),
      );
      await tester.tap(find.text('Pin'));
      await tester.pumpAndSettle();
      expect(find.text('Unpin'), findsOneWidget);

      final bar = find.byType(ReactionsBar);
      final top = tester.getTopLeft(bar).dy;
      final before = tester.getTopLeft(find.text('Reply')).dy;
      await tester.dragFrom(const Offset(140, 240), const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Reply')).dy, greaterThan(before));
      expect(tester.getTopLeft(bar).dy, closeTo(top, 1));
      await tester.tap(find.text('😂'));
      await tester.settleMenu();
      expect(find.text('😂 1'), findsOneWidget);
      expect(bar, findsNothing);
    },
  );

  testWidgets('the vertical chat menu opens Forward and Reactions', (
    tester,
  ) async {
    await openHikingPlan(tester);
    await tester.tap(find.text('Forward'));
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.text('Running club'), findsOneWidget);
    await tester.tap(find.text('Back').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reactions'));
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.byType(MessageActivityTile), findsNothing);
    await tester.tap(find.text(personName(0)));
    await tester.settleMenu();
    expect(find.text('${personName(0)} reacted 👍'), findsOneWidget);
  });

  testWidgets('a double tap left of a message of the user opens its menu', (
    tester,
  ) async {
    await openChat(tester);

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
    await openChat(tester);

    final photoRect = tester.getRect(photo(AppImages.waterfall));
    final screenWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    await doubleTapAt(tester, Offset(screenWidth - 20, photoRect.center.dy));

    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('a message opens its menu with the reactions above it', (
    tester,
  ) async {
    await openChat(tester);

    await tester.openMenu(myMessage);

    expect(find.byType(ReactionsBar), findsOneWidget);
    expect(find.text('Reply'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
    // Lets the Seen by item finish loading.
    await tester.pump(demoLoadDelay);
  });

  testWidgets(
    'the arrow opens and closes more reactions without closing the menu',
    (tester) async {
      await openChat(tester);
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
      await openChat(tester);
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

  testWidgets('the pinned picker expands and collapses over the hiking plan', (
    tester,
  ) async {
    await openHikingPlan(tester);
    final bar = find.byType(ReactionsBar);
    final compact = tester.getRect(bar);
    await tester.drag(bar, const Offset(0, 80));
    await tester.pumpAndSettle();
    expect(tester.getRect(bar).top, closeTo(compact.top, 1));
    expect(find.text('🚀').hitTestable(), findsOneWidget);
    expect(find.text('Delete').hitTestable(), findsOneWidget);

    await tester.drag(find.text('🚀'), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(tester.getRect(bar), compact);
    expect(find.text('🚀'), findsNothing);
    expect(find.text('Reply').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'the waterfall and Reply stay put under the expanding bar mid-scroll',
    (tester) async {
      await openChat(tester);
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
    await openChat(tester);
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
    await openChat(tester);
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
    await openChat(tester);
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

  testWidgets('Seen by turns into a submenu once loaded', (tester) async {
    await openChat(tester);
    await tester.openMenu(myMessage);
    expect(find.text('Seen by'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.eye), findsOneWidget);

    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.text('4'), findsOneWidget);
    await tester.tap(find.text('Seen by'));
    await tester.settleMenu();

    expect(find.byType(MessageActivityTile), findsNothing);
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.byType(MessageActivityTile), findsNWidgets(4));
    expect(find.text('Diana'), findsOneWidget);
    expect(find.text('Today at 10:56'), findsOneWidget);

    await tester.tap(find.text('Diana'));
    await tester.settleMenu();
    expect(find.byType(ReactionsBar), findsNothing);
    expect(find.text('Selected Diana (demo only)'), findsOneWidget);
  });

  testWidgets('a new reaction updates activity on reopening the message', (
    tester,
  ) async {
    await openChat(tester);
    await tester.openMenu(myMessage);
    await tester.tap(find.text('❤️'));
    await tester.settleMenu();
    await tester.openMenu(myMessage);
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.text('1/4 reacted'), findsOneWidget);
    expect(find.text('Reactions'), findsNothing);
    expect(find.text('Seen by'), findsNothing);
  });

  testWidgets('activity shows reactors first and pages through all viewers', (
    tester,
  ) async {
    await openChat(tester);
    final message = find.text('Me! Where do we meet?');
    await tester.dragUntilVisible(
      message,
      find.byType(ListView),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();
    await tester.openMenu(message);
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    expect(find.text('3/24 reacted'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ReactionSummary),
        matching: find.byType(PersonAvatar),
      ),
      findsNWidgets(3),
    );
    await tester.tap(find.text('3/24 reacted'));
    await tester.settleMenu();
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
    final tiles = find.byType(MessageActivityTile);
    final first = tester.widgetList<MessageActivityTile>(tiles).take(4);
    expect(first.map((tile) => tile.name), ['Anna', 'Boris', 'Chris', 'Diana']);
    expect(first.map((tile) => tile.reaction), ['👍', '👍', '❤️', null]);
    final lastViewer = find.text(viewerName(23));
    await tester.dragUntilVisible(
      lastViewer,
      find.ancestor(of: tiles.first, matching: find.byType(Scrollable)).first,
      const Offset(0, -320),
      duration: const Duration(milliseconds: 300),
    );
    await tester.settleMenu();
    expect(lastViewer.hitTestable(), findsOneWidget);

    await tester.tap(lastViewer);
    await tester.settleMenu();
    expect(tiles, findsNothing);
    expect(find.text('Selected ${viewerName(23)} (demo only)'), findsOneWidget);
  });

  testWidgets('Pin pins the message without closing the menu', (tester) async {
    await openChat(tester);
    await tester.openMenu(myMessage);

    await tester.tap(find.text('Pin'));
    await tester.pump();

    expect(find.text('Unpin'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.pin_fill), findsOneWidget);
    // Lets the Seen by item finish loading.
    await tester.pump(demoLoadDelay);
  });

  testWidgets('Reactions lists the people who reacted', (tester) async {
    await openChat(tester);
    final lake = photo(AppImages.lake);
    await tester.dragUntilVisible(
      lake,
      find.byType(ListView),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();
    await tester.openMenu(lake);

    expect(find.text('240'), findsOneWidget);
    expect(find.text('Seen by'), findsNothing);
    await tester.tap(find.text('Reactions'));
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();

    final tiles = find.byType(MessageActivityTile);
    final first = tester.widget<MessageActivityTile>(tiles.first);
    expect(first.name, personName(0));
    expect(first.time, 'Today at 10:59');
    expect(first.reaction, '👍');

    final nextPage = find.text(personName(20));
    expect(nextPage, findsNothing);
    await tester.dragUntilVisible(
      nextPage,
      find.ancestor(of: tiles.first, matching: find.byType(Scrollable)).first,
      const Offset(0, -320),
      duration: const Duration(milliseconds: 300),
    );
    await tester.settleMenu();
    // Keep the row clear of the pinned reaction bar.
    await Scrollable.ensureVisible(tester.element(nextPage), alignment: 0.5);
    await tester.pumpAndSettle();
    expect(nextPage.hitTestable(), findsOneWidget);
    expect(find.text('Today at 10:39'), findsOneWidget);
    await tester.tap(nextPage);
    await tester.settleMenu();
    expect(find.text('${personName(20)} reacted 👍'), findsOneWidget);
  });

  testWidgets('a tap on a photo opens it', (tester) async {
    await openChat(tester);

    await tester.tap(photo(AppImages.waterfall));
    await tester.pumpAndSettle();

    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });

  testWidgets('a tap on the preview of a photo opens it', (tester) async {
    await openChat(tester);
    await tester.openMenu(photo(AppImages.waterfall));
    // The route ignores pointers until its transition ends.
    await tester.settleMenu();

    // The photo is a RawImage too; the preview is above the page.
    await tester.tap(find.byType(RawImage).last);
    await tester.settleMenu();
    await tester.pumpAndSettle();

    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });

  testWidgets('on a tablet the chat is not wider than 640', (tester) async {
    tester.view.physicalSize = const Size(2048, 2732);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ExampleApp());
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(ListView)).width, 640);
  });
}
