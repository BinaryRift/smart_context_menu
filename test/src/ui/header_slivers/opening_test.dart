// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_preview.dart';

import '../../../helpers/header_slivers_tester.dart';
import '../../../helpers/menu_tester.dart';

void main() {
  testWidgets('flies smoothly between a tall header and a long root menu', (
    tester,
  ) async {
    const anchorTop = 210.0;
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      CupertinoApp(
        home: Stack(
          children: [
            Positioned(
              top: anchorTop,
              left: 16,
              right: 16,
              child: SmartContextMenu(
                config: const SmartContextMenuConfig(enableHaptics: false),
                items: [
                  for (var index = 0; index < 12; index++)
                    SmartContextMenuItem.simple(title: 'Item $index'),
                ],
                headerSliversBuilder: (_, _) => [
                  const PinnedHeaderSliver(child: SizedBox(height: 46)),
                  boxSliver(headerText, 248),
                  boxSliver('gap', 8),
                ],
                child: const SizedBox(height: 72, child: Text(menuTargetText)),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.longPress(find.text(menuTargetText));

    final previewTops = [anchorTop];
    for (var index = 0; index < 25; index++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 8)),
      );
      await tester.pump(const Duration(milliseconds: 16));
      if (find.byType(SmartContextMenuPreview).evaluate().isNotEmpty) {
        previewTops.add(tester.getTopLeft(previewFinder).dy);
      }
    }

    final position = tester.menuScrollPosition;
    expect(position.maxScrollExtent, greaterThan(0));
    expect(position.pixels, position.maxScrollExtent);
    expect(previewTops, hasLength(greaterThan(10)));
    expect(previewTops.last, greaterThan(anchorTop));
    for (var index = 1; index < previewTops.length; index++) {
      expect(
        previewTops[index],
        greaterThanOrEqualTo(previewTops[index - 1] - 0.01),
        reason: 'The preview reversed direction at frame $index.',
      );
    }
  });
}
