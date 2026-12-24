import 'dart:math' show max;

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/header_slivers_tester.dart';
import '../../../helpers/menu_tester.dart';

Widget _resizingBox(ValueNotifier<double> extent) {
  return ValueListenableBuilder<double>(
    valueListenable: extent,
    builder: (_, value, _) => SizedBox(height: value),
  );
}

void main() {
  for (final height in [40.0, 540.0]) {
    testWidgets(
      'resizing a pinned header keeps a $height-tall preview and its menu steady',
      (tester) async {
        final extent = ValueNotifier(44.0);
        addTearDown(extent.dispose);
        await tester.pumpWidget(
          sliversMenu(
            targetHeight: height,
            slivers: () => [
              PinnedHeaderSliver(child: _resizingBox(extent)),
              boxSliver('gap', 8),
            ],
          ),
        );
        await tester.openMenuForPointers();
        await tester.pumpAndSettle();
        final previewTop = tester.getTopLeft(previewFinder).dy;
        final menuTop = tester.getTopLeft(find.text('Copy')).dy;
        for (final value in [47.25, 68.5, 139.75, 176.0, 102.2, 45.4, 44.0]) {
          extent.value = value;
          await tester.pump(const Duration(milliseconds: 16));
          expect(
            tester.getTopLeft(previewFinder).dy,
            moreOrLessEquals(previewTop),
            reason: 'height $value',
          );
          expect(
            tester.getTopLeft(find.text('Copy')).dy,
            moreOrLessEquals(menuTop),
            reason: 'height $value',
          );
          final position = tester.menuScrollPosition;
          expect(position.pixels, moreOrLessEquals(position.maxScrollExtent));
        }
      },
    );
  }

  testWidgets(
    'uses the available space before scrolling and returns without overshoot',
    (tester) async {
      final extent = ValueNotifier(44.0);
      addTearDown(extent.dispose);
      await tester.pumpWidget(
        sliversMenu(
          targetHeight: 420,
          slivers: () => [
            boxSliver('before', 8),
            SliverToBoxAdapter(child: _resizingBox(extent)),
          ],
        ),
      );
      await tester.openMenuForPointers();
      await tester.pumpAndSettle();
      final previewTop = tester.getTopLeft(previewFinder).dy;
      final position = tester.menuScrollPosition;
      expect(position.maxScrollExtent, 0);
      for (final value in [76.5, 120.25, 176.0, 130.0, 96.5, 44.0]) {
        extent.value = value;
        await tester.pump(const Duration(milliseconds: 16));
        expect(
          position.pixels,
          moreOrLessEquals(position.maxScrollExtent),
          reason: 'height $value',
        );
        if (value == 176) expect(position.maxScrollExtent, greaterThan(0));
        final top = max(previewTop, screenPadding.top + 8 + value);
        expect(
          tester.getTopLeft(previewFinder).dy,
          moreOrLessEquals(top - position.maxScrollExtent),
          reason: 'height $value',
        );
      }
    },
  );

  for (final offset in [0.0, 24.0]) {
    testWidgets('resizing a pinned header at scroll offset $offset', (
      tester,
    ) async {
      final extent = ValueNotifier(44.0);
      addTearDown(extent.dispose);
      await tester.pumpWidget(
        sliversMenu(
          targetHeight: 540,
          slivers: () => [PinnedHeaderSliver(child: _resizingBox(extent))],
        ),
      );
      await tester.openMenuForPointers();
      await tester.pumpAndSettle();
      final position = tester.menuScrollPosition;
      position.jumpTo(offset);
      await tester.pumpAndSettle();
      expect(position.maxScrollExtent, greaterThan(offset));
      final previewTop = tester.getTopLeft(previewFinder).dy;
      for (final height in [60.75, 120.5, 176.0, 68.25, 44.0]) {
        extent.value = height;
        await tester.pump(const Duration(milliseconds: 16));
        // At the top the header pushes the preview down. After scrolling,
        // the pinned header expands over the preview instead.
        final shift = offset == 0 ? height - 44 : 0.0;
        expect(
          tester.getTopLeft(previewFinder).dy,
          moreOrLessEquals(previewTop + shift),
        );
      }
      expect(position.pixels, moreOrLessEquals(offset));
    });
  }

  testWidgets('keeps the preview in place when the slivers fit above it', (
    tester,
  ) async {
    await tester.pumpWidget(headerMenu());
    final targetTop = tester.getTopLeft(find.text(menuTargetText)).dy;
    await tester.openMenu();

    expect(tester.getTopLeft(previewFinder).dy, moreOrLessEquals(targetTop));
    expect(tester.getBottomLeft(headerFinder).dy, moreOrLessEquals(targetTop));
  });

  testWidgets('moves the preview down when the slivers do not fit above it', (
    tester,
  ) async {
    await tester.pumpWidget(
      headerMenu(alignment: Alignment.topCenter, headerHeight: 60),
    );
    final targetTop = tester.getTopLeft(find.text(menuTargetText)).dy;
    await tester.openMenu();

    expect(
      tester.getTopLeft(headerFinder).dy,
      moreOrLessEquals(screenPadding.top),
    );
    expect(
      tester.getTopLeft(previewFinder).dy,
      moreOrLessEquals(screenPadding.top + 60),
    );
    expect(tester.getTopLeft(previewFinder).dy, greaterThan(targetTop));
  });

  // The 420-tall widget and the menu fit on the 600-tall screen alone,
  // but not with a 150-tall header.
  testWidgets('does not scroll a widget that fits without slivers', (
    tester,
  ) async {
    await tester.pumpWidget(headerMenu(targetHeight: 420, headerHeight: null));
    await tester.openMenu();

    expect(tester.menuScrollPosition.maxScrollExtent, 0);
  });

  testWidgets('scrolls the slivers out at the top when they do not fit', (
    tester,
  ) async {
    await tester.pumpWidget(headerMenu(targetHeight: 420, headerHeight: 150));
    await tester.openMenu();

    // The menu is at the bottom edge, the preview right above it.
    final position = tester.menuScrollPosition;
    expect(position.maxScrollExtent, greaterThan(0));
    expect(position.pixels, position.maxScrollExtent);
    expect(tester.getTopLeft(headerFinder).dy, lessThan(screenPadding.top));

    // The route ignores pointers until its transition ends.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.drag(headerFinder, const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(tester.menuScrollPosition.pixels, 0);
    expect(
      tester.getTopLeft(headerFinder).dy,
      moreOrLessEquals(screenPadding.top),
    );
  });

  testWidgets('keeps the menu at the bottom edge for a tall widget', (
    tester,
  ) async {
    // The 530-tall widget and the menu do not fit even without the header.
    await tester.pumpWidget(headerMenu(targetHeight: 530, headerHeight: 60));
    await tester.openMenu();

    final position = tester.menuScrollPosition;
    expect(position.pixels, position.maxScrollExtent);
    expect(tester.getBottomLeft(find.text('Copy')).dy, lessThan(600));
    // Scrolled out of the viewport, so the default finder skips it.
    final header = find.byKey(const ValueKey(headerText), skipOffstage: false);
    expect(tester.getBottomLeft(header).dy, lessThan(0));

    // Both the preview and the menu block drags, so scroll from code.
    position.jumpTo(0);
    await tester.pump();
    expect(
      tester.getTopLeft(headerFinder).dy,
      moreOrLessEquals(screenPadding.top),
    );
  });

  testWidgets('keeps the preview in place below all of them', (tester) async {
    await tester.pumpWidget(
      sliversMenu(slivers: () => [boxSliver('a', 20), boxSliver('b', 30)]),
    );
    final targetTop = tester.getTopLeft(find.text(menuTargetText)).dy;
    await tester.openMenu();

    expect(tester.getTopLeft(previewFinder).dy, moreOrLessEquals(targetTop));
    expect(
      tester.getBottomLeft(find.byKey(const ValueKey('b'))).dy,
      moreOrLessEquals(targetTop),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('a'))).dy,
      moreOrLessEquals(targetTop - 50),
    );
  });

  testWidgets('recounts the height when the builder returns fewer', (
    tester,
  ) async {
    var count = 2;
    await tester.pumpWidget(
      sliversMenu(
        slivers: () => [boxSliver('a', 20), if (count > 1) boxSliver('b', 30)],
      ),
    );
    final targetTop = tester.getTopLeft(find.text(menuTargetText)).dy;
    await tester.openMenu();

    count = 1;
    // A new platform brightness rebuilds the open menu without changing
    // its layout; a new screen size would close it.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.settleMenu();

    expect(find.byKey(const ValueKey('b')), findsNothing);
    expect(
      tester.getBottomLeft(find.byKey(const ValueKey('a'))).dy,
      moreOrLessEquals(tester.getTopLeft(previewFinder).dy),
    );
    expect(tester.getTopLeft(previewFinder).dy, moreOrLessEquals(targetTop));
  });
}
