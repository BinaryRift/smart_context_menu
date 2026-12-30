import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/state/smart_context_menu_hover_controller.dart';
import 'package:smart_context_menu/src/ui/view/item/smart_context_menu_item_view.dart';

void main() {
  testWidgets('a mounted item follows only its current hover controller', (
    tester,
  ) async {
    final first = SmartContextMenuHoverController();
    final second = SmartContextMenuHoverController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    const key = ValueKey('item');
    var taps = 0;
    final item = SmartContextMenuItem.simple(
      customBuilder: (context, state) =>
          Text(state.isPressed ? 'Pressed' : 'Idle'),
    );

    Future<void> pumpItem(SmartContextMenuHoverController controller) =>
        tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SmartContextMenuItemView(
              key: key,
              item: item,
              theme: const SmartContextMenuThemeData(),
              hoverController: controller,
              onTap: (_) => taps++,
            ),
          ),
        );

    await pumpItem(first);
    first.press(key, isMouse: false);
    await tester.pump();
    expect(find.text('Pressed'), findsOneWidget);

    await pumpItem(second);
    expect(find.text('Idle'), findsOneWidget);
    first.setReleased();
    first.endPress();
    expect(taps, 0);

    second.press(key, isMouse: false);
    second.setReleased();
    second.endPress();
    await tester.pump();
    expect(taps, 1);
    expect(find.text('Pressed'), findsOneWidget);

    // Remove the item while the short-tap highlight is still held.
    await tester.pumpWidget(const SizedBox.shrink());
    second.press(key, isMouse: false);
    second.setReleased();
    await tester.pump(const Duration(seconds: 1));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });
}
