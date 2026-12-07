// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_context_menu/smart_context_menu.dart';
import 'package:smart_context_menu/src/ui/widgets/smart_context_menu_preview.dart';

import '../../../helpers/header_slivers_tester.dart';
import '../../../helpers/menu_tester.dart';

void main() {
  testWidgets('opens a tall header without a flash or jump', (tester) async {
    const anchorTop = 210.0;
    const headerOpacityKey = ValueKey('header-opacity');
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
                fadeHeaderSlivers: false,
                items: [
                  for (var index = 0; index < 12; index++)
                    SmartContextMenuItem.simple(title: 'Item $index'),
                ],
                headerSliversBuilder: (_, header) => [
                  const PinnedHeaderSliver(child: SizedBox(height: 46)),
                  SliverToBoxAdapter(
                    child: AnimatedBuilder(
                      animation: header.animation,
                      builder: (_, child) => Opacity(
                        key: headerOpacityKey,
                        opacity: header.animation.value,
                        child: child,
                      ),
                      child: const SizedBox(
                        height: 248,
                        child: Text(headerText),
                      ),
                    ),
                  ),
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

    final preview = find.byType(SmartContextMenuPreview);
    final headerOpacity = find.byKey(headerOpacityKey);
    final previewTops = [anchorTop];
    final earlyHeaderOpacities = <double>[];
    for (var index = 0; index < 25; index++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 8)),
      );
      await tester.pump(const Duration(milliseconds: 16));
      if (preview.evaluate().isNotEmpty) {
        previewTops.add(tester.getTopLeft(previewFinder).dy);
        final route = ModalRoute.of(tester.element(preview))!.animation!;
        if (route.value < 3 / 4) {
          earlyHeaderOpacities.add(
            tester.widget<Opacity>(headerOpacity).opacity,
          );
        }
      }
    }

    final position = tester.menuScrollPosition;
    expect(position.maxScrollExtent, greaterThan(0));
    expect(position.pixels, position.maxScrollExtent);
    expect(previewTops, hasLength(greaterThan(10)));
    expect(previewTops.last, greaterThan(anchorTop));
    expect(earlyHeaderOpacities, isNotEmpty);
    expect(earlyHeaderOpacities, everyElement(0));
    await tester.pumpAndSettle();
    expect(tester.widget<Opacity>(headerOpacity).opacity, 1);
    for (var index = 1; index < previewTops.length; index++) {
      expect(
        previewTops[index],
        greaterThanOrEqualTo(previewTops[index - 1] - 0.01),
        reason: 'The preview reversed direction at frame $index.',
      );
    }
  });
}
