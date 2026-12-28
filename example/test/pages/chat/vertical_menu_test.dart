// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu_example/core/data/demo_loader.dart';
import 'package:smart_context_menu_example/core/ui/reactions_bar.dart';
import 'package:smart_context_menu_example/pages/chat/domain/demo_chat.dart';
import 'package:smart_context_menu_example/pages/chat/ui/widgets/message_activity.dart';

import '../../helpers/chat_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  Future<void> openHikingPlan(WidgetTester tester) async {
    await tester.openChat();
    await tester.openEarlierMessageMenu(find.textContaining('Saturday hike'));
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
}
