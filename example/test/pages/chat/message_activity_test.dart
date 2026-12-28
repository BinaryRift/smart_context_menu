// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu_example/core/data/demo_loader.dart';
import 'package:smart_context_menu_example/core/ui/reactions_bar.dart';
import 'package:smart_context_menu_example/pages/chat/domain/demo_chat.dart';
import 'package:smart_context_menu_example/pages/chat/ui/widgets/message_activity.dart';
import 'package:smart_context_menu_example/pages/chat/ui/widgets/person_avatar.dart';
import 'package:smart_context_menu_example/resources/assets/app_images.dart';

import '../../helpers/chat_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  Future<void> openReactions(WidgetTester tester) async {
    await tester.tap(find.text('Reactions'));
    await tester.pump(demoLoadDelay);
    await tester.settleMenu();
  }

  Future<void> scrollToActivityRow(WidgetTester tester, Finder row) async {
    final tiles = find.byType(MessageActivityTile);
    await tester.dragUntilVisible(
      row,
      find.ancestor(of: tiles.first, matching: find.byType(Scrollable)).first,
      const Offset(0, -320),
      duration: const Duration(milliseconds: 300),
    );
    await tester.settleMenu();
  }

  testWidgets('Seen by turns into a submenu once loaded', (tester) async {
    await tester.openChat();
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
    await tester.openChat();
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
    await tester.openChat();
    final message = find.text('Me! Where do we meet?');
    await tester.openEarlierMessageMenu(message);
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
    await scrollToActivityRow(tester, lastViewer);
    expect(lastViewer.hitTestable(), findsOneWidget);

    await tester.tap(lastViewer);
    await tester.settleMenu();
    expect(tiles, findsNothing);
    expect(find.text('Selected ${viewerName(23)} (demo only)'), findsOneWidget);
  });

  testWidgets('a small reaction list uses the same activity rows', (
    tester,
  ) async {
    await tester.openChat();
    await tester.openMenu(photo(AppImages.waterfall));
    await tester.ensureVisible(find.text('Reactions'));
    await tester.pumpAndSettle();
    await openReactions(tester);

    final tiles = find.byType(MessageActivityTile);
    final first = tester.widget<MessageActivityTile>(tiles.first);
    expect(first.name, personName(0));
    expect(first.time, 'Today at 10:59');
    expect(first.reaction, '😮');
  });

  testWidgets('the first reaction on incoming text opens an activity row', (
    tester,
  ) async {
    await tester.openChat();
    final text = find.textContaining('Last time we took the trail');
    await tester.openEarlierMessageMenu(text);
    expect(find.text('Reactions'), findsNothing);
    await tester.tap(find.text('❤️'));
    await tester.settleMenu();
    await tester.tap(find.text('Selected reaction ❤️'));
    await tester.pumpAndSettle();
    await tester.openMenu(text);
    await openReactions(tester);

    final tile = tester.widget<MessageActivityTile>(
      find.byType(MessageActivityTile),
    );
    expect(tile.reaction, '❤️');
    expect(tile.time, 'Today at 10:59');
  });

  testWidgets('Reactions lists the people who reacted', (tester) async {
    await tester.openChat();
    final lake = photo(AppImages.lake);
    await tester.openEarlierMessageMenu(lake);

    expect(find.text('240'), findsOneWidget);
    expect(find.text('Seen by'), findsNothing);
    await openReactions(tester);

    final tiles = find.byType(MessageActivityTile);
    final first = tester.widget<MessageActivityTile>(tiles.first);
    expect(first.name, personName(0));
    expect(first.time, 'Today at 10:59');
    expect(first.reaction, '👍');

    final nextPage = find.text(personName(20));
    expect(nextPage, findsNothing);
    await scrollToActivityRow(tester, nextPage);
    // Keep the row clear of the pinned reaction bar.
    await Scrollable.ensureVisible(tester.element(nextPage), alignment: 0.5);
    await tester.pumpAndSettle();
    expect(nextPage.hitTestable(), findsOneWidget);
    expect(find.text('Today at 10:39'), findsOneWidget);
    await tester.tap(nextPage);
    await tester.settleMenu();
    expect(find.text('${personName(20)} reacted 👍'), findsOneWidget);
  });
}
