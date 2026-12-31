import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

void main() {
  testWidgets('a screen reader can choose one reaction by its hidden title', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(_app(chosen.add));
    await _openMenu(tester);

    final like = find.semantics.byLabel('Like');
    final love = find.semantics.byLabel('Love');
    expect(like, findsOne);
    expect(love, findsOne);
    expect(find.text('Love'), findsNothing);
    expect(
      love.evaluate().single,
      matchesSemantics(
        label: 'Love',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasDismissAction: true,
      ),
    );
    tester.semantics.tap(love);
    await tester.pumpAndSettle();
    expect(chosen, ['❤️']);
    expect(find.semantics.byLabel('Message'), findsOne);
  });

  testWidgets('dismiss returns one level even on a disabled item', (
    tester,
  ) async {
    await tester.pumpWidget(_app((_) => fail('Unexpected selection')));
    await _openMenu(tester);
    tester.semantics.tap(find.semantics.byLabel('More'));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Back'), findsOne);
    expect(find.semantics.byLabel('Like'), findsNothing);

    final locked = find.semantics.byLabel('Forward');
    expect(
      locked.evaluate().single,
      matchesSemantics(
        label: 'Forward',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
        hasDismissAction: true,
      ),
    );
    tester.semantics.dismiss(locked);
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Back'), findsNothing);
    expect(find.semantics.byLabel('Like'), findsOne);
    tester.semantics.dismiss(find.semantics.byLabel('More'));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Message'), findsOne);
  });
}

Future<void> _openMenu(WidgetTester tester) async {
  tester.semantics.longPress(find.semantics.byLabel('Message'));
  // Capturing the preview needs real time as well as pumped frames.
  final more = find.semantics.byLabel('More');
  for (var i = 0; i < 20 && more.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
  }
  await tester.pumpAndSettle();
  expect(more, findsOne);
}

// Replace this fixture with the app's own menu and localized strings.
Widget _app(ValueChanged<String> choose) {
  SmartContextMenuSimpleItem reaction(String emoji, String label) {
    return SmartContextMenuItem.simple(
      title: label,
      leading: ExcludeSemantics(child: Text(emoji)),
      onTap: () => choose(emoji),
    );
  }

  return WidgetsApp(
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: Center(
      child: SmartContextMenu(
        config: const SmartContextMenuConfig(enableHaptics: false),
        items: [
          SmartContextMenuItem.row(
            size: SmartContextMenuRowSize.small,
            children: [reaction('👍', 'Like'), reaction('❤️', 'Love')],
          ),
          SmartContextMenuItem.submenu(
            title: 'More',
            children: [
              SmartContextMenuItem.simple(
                title: 'Forward',
                isDisabled: true,
                onTap: () => choose('Forward'),
              ),
            ],
          ),
        ],
        child: const Text('Message'),
      ),
    ),
  );
}
