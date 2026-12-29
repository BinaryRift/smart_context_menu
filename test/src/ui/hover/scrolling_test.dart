import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';

import '../../../helpers/appearance_tester.dart';
import '../../../helpers/hover_tester.dart';
import '../../../helpers/menu_tester.dart';

void main() {
  Future<void> openScrollableMenu(WidgetTester tester) async {
    await tester.pumpMenu(
      style: hoverStyle,
      items: [
        for (var i = 1; i <= 20; i++)
          SmartContextMenuItem.simple(title: 'Item $i'),
      ],
    );
    await tester.openMenu();
  }

  testWidgets('updates hover when items scroll under a stationary cursor', (
    tester,
  ) async {
    await openScrollableMenu(tester);

    await tester.mouseAt(find.text('Item 5'));
    expect(tester.backgroundOf('Item 5'), isSameColorAs(hoverColor));

    final itemHeight =
        tester.getCenter(find.text('Item 6')).dy -
        tester.getCenter(find.text('Item 5')).dy;
    final scrollable = tester.state<ScrollableState>(
      find
          .ancestor(of: find.text('Item 5'), matching: find.byType(Scrollable))
          .first,
    );
    scrollable.position.jumpTo(itemHeight);
    await tester.pump();
    await tester.pump();

    expect(tester.backgroundOf('Item 5'), isSameColorAs(transparent));
    expect(tester.backgroundOf('Item 6'), isSameColorAs(hoverColor));
  });

  testWidgets('resumes hover after a touch scroll', (tester) async {
    await openScrollableMenu(tester);

    await tester.drag(find.text('Item 5'), const Offset(0, -100));
    await tester.pumpAndSettle();

    await tester.mouseAt(find.text('Item 6'));
    expect(tester.backgroundOf('Item 6'), isSameColorAs(hoverColor));
  });
}
