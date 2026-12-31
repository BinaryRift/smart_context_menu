import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../helpers/header_slivers_tester.dart';
import '../../helpers/menu_tester.dart';

void main() {
  testWidgets('only the current level is traversable during navigation', (
    tester,
  ) async {
    await tester.pumpMenu(
      labels: const SmartContextMenuLabels(menu: 'Контекстное меню'),
      items: [
        SmartContextMenuItem.submenu(
          title: 'Share',
          children: [
            SmartContextMenuItem.submenu(
              title: 'Messages',
              children: [SmartContextMenuItem.simple(title: 'Send')],
            ),
            SmartContextMenuItem.simple(title: 'Mail'),
          ],
        ),
        SmartContextMenuItem.simple(title: 'Save'),
      ],
    );
    await tester.openMenu();
    final root = _expectRoute('Контекстное меню');
    expect(find.semantics.byLabel(menuTargetText), findsNothing);
    _expectOrder(tester, ['Share', 'Save']);

    tester.semantics.tap(find.semantics.byLabel('Share'));
    await tester.pump();
    _expectRoute('Share');
    await tester.pump(const Duration(milliseconds: 75));
    expect(find.text('Save'), findsOneWidget);
    expect(find.semantics.byLabel('Save'), findsNothing);
    _expectRoute('Share');
    await tester.settleMenu();
    _expectOrder(tester, ['Back', 'Messages', 'Mail']);

    tester.semantics.tap(find.semantics.byLabel('Messages'));
    await tester.settleMenu();
    _expectRoute('Messages');
    expect(find.semantics.byLabel('Share'), findsNothing);
    _expectOrder(tester, ['Back', 'Send']);

    tester.semantics.dismiss(find.semantics.byLabel('Send'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.semantics.byLabel('Send'), findsNothing);
    _expectRoute('Share');
    await tester.settleMenu();
    _expectOrder(tester, ['Back', 'Messages', 'Mail']);

    tester.semantics.tap(find.semantics.byLabel('Back'));
    await tester.settleMenu();
    expect(_expectRoute('Контекстное меню'), root);
    _expectOrder(tester, ['Share', 'Save']);
    await tester.binding.handlePopRoute();
    await tester.settleMenu();
    expect(find.semantics.byLabel('Контекстное меню'), findsNothing);
    expect(find.semantics.byLabel(menuTargetText), findsOne);
  });

  testWidgets(
    'enabling semantics in an open submenu exposes only its current actions',
    (tester) async {
      await tester.pumpMenu(
        config: const SmartContextMenuConfig(barrierDismissible: false),
        items: [
          SmartContextMenuItem.submenu(
            title: 'Share',
            children: [SmartContextMenuItem.simple(title: 'Copy link')],
          ),
          SmartContextMenuItem.simple(title: 'Save'),
        ],
      );
      await tester.openMenu();
      await tester.tap(find.text('Share'));
      await tester.settleMenu();

      final handle = tester.ensureSemantics();
      try {
        await tester.pump();
        _expectRoute('Share');
        _expectOrder(tester, ['Back', 'Copy link']);
        tester.semantics.tap(find.semantics.byLabel('Back'));
        await tester.settleMenu();
        _expectRoute('Context menu');
        _expectOrder(tester, ['Share', 'Save']);
      } finally {
        handle.dispose();
      }
    },
    semanticsEnabled: false,
  );

  testWidgets('only the scrollable list offers scrolling in a long submenu', (
    tester,
  ) async {
    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.submenu(
          title: 'More',
          children: [
            for (var i = 0; i < 30; i++)
              SmartContextMenuItem.simple(title: 'Item $i'),
          ],
        ),
      ],
    );
    await tester.openMenu();
    tester.semantics.tap(find.semantics.byLabel('More'));
    await tester.settleMenu();
    final route = _expectRoute('More');
    final forward = find.semantics.byAction(SemanticsAction.scrollUp);
    expect(forward, findsOne);
    expect(find.semantics.byAction(SemanticsAction.scrollLeft), findsNothing);
    expect(find.semantics.byAction(SemanticsAction.scrollRight), findsNothing);
    final before = tester.getTopLeft(find.text('Item 6'));
    tester.semantics.scrollUp(scrollable: forward);
    await tester.settleMenu();
    expect(tester.getTopLeft(find.text('Item 6')).dy, lessThan(before.dy));
    expect(_expectRoute('More'), route);
    expect(find.semantics.byLabel('Back'), findsOne);
  });

  for (final (labels, name) in [
    (null, 'Submenu'),
    (const SmartContextMenuLabels(submenu: 'Подменю'), 'Подменю'),
  ]) {
    testWidgets('a submenu without a title uses the route name "$name"', (
      tester,
    ) async {
      await tester.pumpMenu(
        labels: labels,
        items: [
          SmartContextMenuItem.submenu(
            customBuilder: (_, _) => const Text('Open'),
            children: [],
          ),
        ],
      );
      await tester.openMenu();
      _expectRoute('Context menu');
      tester.semantics.tap(find.semantics.byLabel('Open'));
      await tester.settleMenu();
      _expectRoute(name);
      _expectOrder(tester, ['Back', 'No items']);
    });
  }

  for (final paged in [false, true]) {
    final type = paged ? 'paged' : 'async';
    testWidgets(
      'the $type submenu keeps its name during loading and on reopen',
      (tester) async {
        final load = Completer<List<SmartContextMenuItem>>();
        var loads = 0;
        Future<List<SmartContextMenuItem>> children() {
          loads++;
          return load.future;
        }

        await tester.pumpMenu(
          items: [
            if (paged)
              SmartContextMenuItem.pagingSubmenu(
                title: 'Files',
                initialMetadata: const SmartContextMenuPagingMetadata(
                  limit: 10,
                ),
                asyncPagingChildren: (_) => children(),
              )
            else
              SmartContextMenuItem.asyncSubmenu(
                title: 'Files',
                asyncChildren: children,
              ),
          ],
        );
        await tester.openMenu();
        tester.semantics.tap(find.semantics.byLabel('Files'));
        await tester.settleMenu();
        final route = _expectRoute('Files');
        _expectOrder(tester, ['Back', 'Loading…']);
        load.complete([SmartContextMenuItem.simple(title: 'Report')]);
        await tester.settleMenu();
        expect(_expectRoute('Files'), route);
        _expectOrder(tester, ['Back', 'Report']);
        await tester.binding.handlePopRoute();
        await tester.settleMenu();
        tester.semantics.tap(find.semantics.byLabel('Files'));
        await tester.settleMenu();
        _expectRoute('Files');
        _expectOrder(tester, ['Back', 'Report']);
        expect(loads, 1);
      },
    );
  }

  testWidgets('an unfinished swipe keeps the parent out of semantics', (
    tester,
  ) async {
    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.submenu(
          title: 'More',
          children: [SmartContextMenuItem.simple(title: 'Copy')],
        ),
        SmartContextMenuItem.simple(title: 'Save'),
      ],
    );
    await tester.openMenu();
    tester.semantics.tap(find.semantics.byLabel('More'));
    await tester.settleMenu();
    final route = _expectRoute('More');
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Copy')),
    );
    await gesture.moveBy(const Offset(35, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(find.text('Save'), findsOneWidget);
    expect(find.semantics.byLabel('Save'), findsNothing);
    expect(_expectRoute('More'), route);
    await gesture.cancel();
    await tester.settleMenu();
    expect(_expectRoute('More'), route);
    _expectOrder(tester, ['Back', 'Copy']);
  });

  for (final pinned in [false, true]) {
    testWidgets('header buttons precede preview and menu (pinned: $pinned)', (
      tester,
    ) async {
      var taps = 0;
      final bar = GestureDetector(
        onTap: () => taps++,
        child: const SizedBox(height: 32, child: Text('React')),
      );
      await tester.pumpWidget(
        sliversMenu(
          targetHeight: pinned ? 540 : 40,
          onPreviewTap: () {},
          slivers: () => [
            if (pinned)
              PinnedHeaderSliver(child: bar)
            else
              SliverToBoxAdapter(child: bar),
          ],
        ),
      );
      await tester.openMenu();
      await tester.settleMenu();
      _expectOrder(tester, ['React', 'Preview', 'Copy']);
      tester.semantics.tap(find.semantics.byLabel('React'));
      await tester.pump();
      expect(taps, 1);
      expect(find.text('Copy'), findsOneWidget);
    });
  }

  testWidgets('a delayed header joins traversal when it appears', (
    tester,
  ) async {
    await tester.pumpWidget(
      headerMenu(
        headerSliversDelay: const Duration(seconds: 2),
        onHeaderTap: () {},
      ),
    );
    await tester.openMenu();
    expect(find.semantics.byLabel(headerText), findsNothing);
    _expectOrder(tester, ['Copy']);
    await tester.pump(const Duration(seconds: 2));
    await tester.settleMenu();
    _expectOrder(tester, [headerText, 'Copy']);
  });

  testWidgets('a non-interactive snapshot adds no focus target', (
    tester,
  ) async {
    await tester.pumpMenu(
      previewSemanticLabel: 'Open photo',
      items: [SmartContextMenuItem.simple(title: 'Copy')],
    );
    await tester.openMenu();
    _expectOrder(tester, ['Copy']);
    expect(find.semantics.byLabel('Open photo'), findsNothing);
    expect(find.semantics.byLabel(menuTargetText), findsNothing);
  });

  for (final label in [null, '   ', 'Open photo']) {
    testWidgets('preview action uses the label "$label" or the translation', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpMenu(
        labels: const SmartContextMenuLabels(preview: 'Превью'),
        previewSemanticLabel: label,
        onPreviewTap: () => taps++,
        items: [SmartContextMenuItem.simple(title: 'Copy')],
      );
      await tester.openMenu();
      final title = label == 'Open photo' ? 'Open photo' : 'Превью';
      _expectOrder(tester, [title, 'Copy']);
      final preview = find.semantics.byLabel(title);
      expect(
        preview.evaluate().single,
        matchesSemantics(
          label: title,
          isButton: true,
          hasTapAction: true,
          size: tester.getSize(previewFinder),
        ),
      );
      tester.semantics.tap(preview);
      expect(taps, 0);
      await tester.settleMenu();
      expect(taps, 1);
      expect(find.text('Copy'), findsNothing);
    });
  }
}

int _expectRoute(String label) {
  final node = find.semantics.byLabel(label).evaluate().single;
  expect(
    node,
    matchesSemantics(label: label, scopesRoute: true, namesRoute: true),
  );
  return node.id;
}

void _expectOrder(WidgetTester tester, List<String> expected) {
  final labels = tester.semantics.simulatedAccessibilityTraversal().map(
    (node) => node.label,
  );
  // Platforms differ in whether they expose the background dismissal.
  expect(
    labels,
    anyOf(orderedEquals(expected), orderedEquals([...expected, 'Dismiss'])),
  );
}
