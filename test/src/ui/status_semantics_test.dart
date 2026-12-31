import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../helpers/menu_tester.dart';

void main() {
  testWidgets('a submenu announces its spinner, failure and retry', (
    tester,
  ) async {
    final load = Completer<List<SmartContextMenuItem>>();
    final retry = Completer<List<SmartContextMenuItem>>();
    var attempts = 0;
    await tester.pumpMenu(
      labels: const SmartContextMenuLabels(
        loading: 'Загрузка',
        error: 'Ошибка загрузки',
        retry: 'Повторить',
      ),
      items: [
        SmartContextMenuItem.asyncSubmenu(
          title: 'More',
          asyncChildren: () => ++attempts == 1 ? load.future : retry.future,
        ),
      ],
    );
    await tester.openMenu();
    tester.semantics.tap(find.semantics.byLabel('More'));
    await tester.settleMenu();

    expect(find.text('Загрузка'), findsNothing);
    _expectStatus('Загрузка');
    load.completeError(Exception('Failed'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.semantics.byLabel('Загрузка'), findsNothing);
    _expectStatus('Ошибка загрузки\nПовторить', retry: true);
    await tester.settleMenu();
    _expectStatus('Ошибка загрузки\nПовторить', retry: true);
    tester.semantics.tap(find.semantics.byLabel('Ошибка загрузки\nПовторить'));
    await tester.pump();
    expect(find.semantics.byLabel('Ошибка загрузки\nПовторить'), findsNothing);
    await tester.settleMenu();
    expect(attempts, 2);
    _expectStatus('Загрузка');
    retry.complete([SmartContextMenuItem.simple(title: 'Loaded')]);
    await tester.settleMenu();
    expect(find.semantics.byLabel('Loaded'), findsOne);
    expect(find.semantics.byLabel('Загрузка'), findsNothing);
  });

  testWidgets('dismiss on a loading or empty status returns to the parent', (
    tester,
  ) async {
    final load = Completer<List<SmartContextMenuItem>>();
    await tester.pumpMenu(
      config: const SmartContextMenuConfig(
        barrierDismissible: false,
        enableSwipeBack: false,
      ),
      items: [
        SmartContextMenuItem.asyncSubmenu(
          title: 'Files',
          asyncChildren: () => load.future,
        ),
        SmartContextMenuItem.submenu(title: 'Archive', children: []),
      ],
    );
    await tester.openMenu();
    for (final (title, status) in [
      ('Files', 'Loading…'),
      ('Archive', 'No items'),
    ]) {
      tester.semantics.tap(find.semantics.byLabel(title));
      await tester.settleMenu();
      tester.semantics.dismiss(find.semantics.byLabel(status));
      await tester.settleMenu();
      expect(find.semantics.byLabel('Back'), findsNothing);
      expect(find.semantics.byLabel('Files'), findsOne);
      expect(find.semantics.byLabel('Archive'), findsOne);
    }
    load.complete([]);
    await tester.settleMenu();
    expect(find.semantics.byLabel('No items'), findsNothing);
  });

  testWidgets('a failed next page retries without reloading earlier pages', (
    tester,
  ) async {
    final pages = <int>[];
    final second = Completer<List<SmartContextMenuItem>>();
    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.pagingSubmenu(
          title: 'More',
          initialMetadata: const SmartContextMenuPagingMetadata(limit: 1),
          error: SmartContextMenuItem.error(title: 'Page unavailable'),
          asyncPagingChildren: (metadata) async {
            pages.add(metadata.page);
            if (metadata.page == 1) {
              return [
                SmartContextMenuItem.simple(
                  title: 'First',
                  pagingMetadata: metadata.copyWith(page: 2),
                ),
              ];
            }
            if (pages.length == 2) return second.future;
            return [SmartContextMenuItem.simple(title: 'Second')];
          },
        ),
      ],
    );
    await tester.openMenu();
    tester.semantics.tap(find.semantics.byLabel('More'));
    await tester.settleMenu();
    _expectStatus('Loading…');
    second.completeError(Exception('Failed'));
    await tester.settleMenu();
    _expectStatus('Page unavailable', retry: true, hint: 'Try again');
    tester.semantics.tap(find.semantics.byLabel('Page unavailable'));
    await tester.settleMenu();
    expect(pages, [1, 2, 2]);
    expect(find.semantics.byLabel('First'), findsOne);
    expect(find.semantics.byLabel('Second'), findsOne);
  });

  testWidgets('a retry cell announces the error and action together', (
    tester,
  ) async {
    final load = Completer<SmartContextMenuAsyncResult>();
    await tester.pumpMenu(
      labels: const SmartContextMenuLabels(
        rowLoading: 'Wait',
        rowError: 'Failed',
        rowRetry: 'Again',
      ),
      items: [
        SmartContextMenuItem.row(
          size: SmartContextMenuRowSize.small,
          children: [SmartContextMenuItem.async(asyncItem: () => load.future)],
        ),
      ],
    );
    await tester.openMenu();
    _expectStatus('Wait');
    load.completeError(Exception('Failed'));
    await tester.pump();
    await tester.pump();
    expect(find.semantics.byLabel('Wait'), findsNothing);
    expect(find.semantics.byLabel('Failed'), findsNothing);
    await tester.pump(const Duration(milliseconds: 100));
    _expectStatus('Failed\nAgain', retry: true);
    expect(find.text('Again'), findsNothing);
    await tester.settleMenu();
    _expectStatus('Failed\nAgain', retry: true);
  });

  for (final customChild in [false, true]) {
    final slot = customChild ? 'child' : 'trailing';
    testWidgets('retry and a button in $slot remain independent', (
      tester,
    ) async {
      var attempts = 0;
      var details = 0;
      final button = GestureDetector(
        onTap: () => details++,
        child: const Text('Details'),
      );
      final label = customChild ? 'Offline' : 'Could not load\nTry again';
      await tester.pumpMenu(
        items: [
          SmartContextMenuItem.async(
            error: customChild
                ? SmartContextMenuItem.error(
                    child: Row(
                      children: [
                        const Expanded(child: Text('Offline')),
                        button,
                      ],
                    ),
                  )
                : SmartContextMenuItem.error(trailing: button),
            asyncItem: () async {
              if (++attempts == 1) throw Exception('Failed');
              return SmartContextMenuItem.simple(title: 'Copy');
            },
          ),
        ],
      );
      await tester.openMenu();
      _expectStatus(label, retry: true, hint: customChild ? 'Try again' : '');
      tester.semantics.tap(find.semantics.byLabel('Details'));
      expect(details, 1);
      expect(attempts, 1);
      tester.semantics.tap(find.semantics.byLabel(label));
      await tester.settleMenu();
      expect(attempts, 2);
      expect(find.semantics.byLabel('Copy'), findsOne);
    });
  }

  testWidgets('only the current status is announced during transitions', (
    tester,
  ) async {
    final state = ValueNotifier<SmartContextMenuListenableResult>(
      SmartContextMenuItem.loading(title: 'Fetching'),
    );
    addTearDown(state.dispose);
    await tester.pumpMenu(
      items: [
        SmartContextMenuItem.listenable(
          listenable: state,
          builder: () => state.value,
        ),
      ],
    );
    await tester.openMenu();
    _expectStatus('Fetching');
    state.value = SmartContextMenuItem.error(
      child: Semantics(
        label: 'Offline',
        child: const SizedBox.square(dimension: 20),
      ),
    );
    await tester.pump();
    expect(find.semantics.byLabel('Fetching'), findsNothing);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Fetching'), findsOneWidget);
    _expectStatus('Offline');
    await tester.settleMenu();
    _expectStatus('Offline');
    state.value = SmartContextMenuItem.empty();
    await tester.settleMenu();
    expect(
      find.semantics.byLabel('No items').evaluate().single,
      matchesSemantics(hasDismissAction: true),
    );
  });
}

void _expectStatus(String label, {bool retry = false, String hint = ''}) {
  final finder = find.semantics.byLabel(label);
  expect(finder, findsOne);
  expect(
    finder.evaluate().single,
    matchesSemantics(
      label: label,
      hint: hint,
      isLiveRegion: true,
      isButton: retry,
      hasEnabledState: retry,
      isEnabled: retry,
      hasTapAction: retry,
      hasDismissAction: true,
    ),
  );
}
